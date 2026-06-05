public with sharing class GC_CVA_ManageContractsController {
    private static String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
    private static String CONTRACT_TERMINATION_REASON = GC_CVA_Utilities.getSetting('Field', 'CVA_Termination_Reason__c', 'GC_CVA_ManageContractsController');
    private static String UNISON_DEALER_RECORD_TYPE = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE;
	private static String UNISON_CUSTOMER_RECORD_TYPE = FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE;
    private static List<String> SOURCE_DB = GC_CVA_Utilities.getSettingList('Source Database', AFTERMARKET_CONTRACT_RECORD_TYPE, null);
    private static List<String> ACTIVE_STATUS = GC_CVA_Utilities.getSettingList('Field', 'CVA_Status__c', 'GC_CVA_ManageContractsController');
    public static final List<String> DIVISIONS = GC_CVA_Utilities.getSettingList('Field', 'Customer Division', null);

    @AuraEnabled
	public static List<ContractDetail> getContracts(SearchParams params){
        Map<string,Object> mapValues = new Map<string,Object>();
		String limitString = '';
		if(params==null){
            params = new SearchParams();
		}
		if(isInteger(params.queryLimit)){
			limitString = ' LIMIT ' + params.queryLimit.replaceAll('[^0-9]', '') + ' ';
		}
		String customerName, dealerName, serialNumber, preventMaint, term, state;
		Date convertedStartDate;
		Date convertedEndDate;
		Set<String> dealerCodes;
		Map<Id, ContractDetail> detailMap = new Map<Id, ContractDetail>();
		Map<Id, List<Id>> accountToContractMap = new Map<Id, List<Id>>();
		Set<Id> contractIds = new Set<Id>();
		List<Asset__c> assets = new List<Asset__c>();
        Map<Id, List<Asset__c>> contractToAssetMap = new Map<Id, List<Asset__c>>();
		List<String> assetFieldsToQuery = new List<String>{
			'Id',
			'Contract_Number__c',
			'SerialNumber__c',
			'Preventative_Maintenance__c',
			'CVA_Years__c',
			'Current_Hours__c',
			'Model__C',
			'Agreement_Type__c',
			'CVA_Hours__c',
			'CVA_Starting_Hours__c',
			'Digital_Services__c',
			'CVA_Connectivity_Device_Formula__c',
			'Location__c',
			'Remaining_Intervals__c'
		};
		List<String> assetConditions = new List<String>();
		List<String> fieldsToQuery = new List<String>{
			'Id',
			'Account__c',
			'Account__r.Name',
			'Account__r.Account_Ship_To_Address1__c',
			'Account__r.Account_Ship_To_City__c',
            'Account__r.Account_Ship_To_State_Province__c',
			'Account__r.Account_Ship_To_Zip_Postal_Code__c',
			'Name',
            'SOURCE__c',
			'Dealer_Name__c',
			'Dealer_Name__r.Name',
			'CVA_Booking_Date__c',
			'CVA_Dealer_Code__c',
			'CVA_Effective_Date__c',
			'CVA_Expected_Termination_Date__c',
			'CVA_Status__c',
			'CVA_Termination_Reason__c'
		};

		GC_CVA_Utilities.GC_CVA_UserInfo userInfo = GC_CVA_Utilities.getUserInfo();
		List<String> conditions = new List<String>{
            'RecordType.DeveloperName = :AFTERMARKET_CONTRACT_RECORD_TYPE',
			'SOURCE__c IN :SOURCE_DB'
		};
            mapValues.put('AFTERMARKET_CONTRACT_RECORD_TYPE' , AFTERMARKET_CONTRACT_RECORD_TYPE);
        mapValues.put('SOURCE_DB' , SOURCE_DB);

        //add condition to filter out inactive CVAs
		if(params.includeTerminatedAndExpired!=true){
			assetConditions.add('CVA_Status__c IN :ACTIVE_STATUS');
			conditions.add('CVA_Status__c != \'TERMINATED\'');
            mapValues.put('ACTIVE_STATUS' , ACTIVE_STATUS);
			}
		else{
            conditions.add('CVA_Termination_Reason__c!= :CONTRACT_TERMINATION_REASON');
            mapValues.put('CONTRACT_TERMINATION_REASON' , CONTRACT_TERMINATION_REASON);
        }

		if(params.customerName != null){
			customerName = params.customerName;
			conditions.add('Account__c = :customerName');
            mapValues.put('customerName' , customerName);
		}
		if(params.dealerName != null && !userInfo.isDealer){
			try{
                // if Customer Division is Corporate Account
                if (params.dealerName == System.label.GC_CVA_Corporate_Accounts || params.dealerName == System.label.GC_CVA_National_Accounts) {
                    conditions.add('Account__r.Customer_Division__c IN :DIVISIONS');
                    mapValues.put('DIVISIONS' , DIVISIONS);
                } else {
                    dealerName = params.dealerName;
                    Account dealer = [SELECT Id, Name, Dealer_Code_del__c FROM Account WHERE Id = :dealerName WITH USER_MODE];
                    if(dealer.Dealer_Code_del__c!=null){
                        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
                        dealerCodes = dealerCodeMap.get(dealer.Dealer_Code_del__c);
                    }
                    if(dealerCodes!=null && !dealerCodes.isEmpty()){
                        conditions.add('Dealer_Code__c IN :dealerCodes');
                        mapValues.put('dealerCodes' , dealerCodes);
                    } else {
                        conditions.add('Dealer_Name__c = :dealerName');
                        mapValues.put('dealerName' , dealerName);
                    }
                }
			} catch(Exception e){
				System.debug(e.getMessage());
			}
		}
		//add conditions based on filters set by user
		if(params.serialNumber != null && params.serialNumber != ''){
			serialNumber = String.escapeSingleQuotes('%' + params.serialNumber + '%');
			assetConditions.add('SerialNumber__c LIKE :serialNumber');
            mapValues.put('serialNumber' , serialNumber);
		}
		if(params.preventMaint != null){
			preventMaint = String.escapeSingleQuotes(params.preventMaint);
			assetConditions.add('Preventative_Maintenance__c = :preventMaint');
            mapValues.put('preventMaint' , preventMaint);
		}
		if(params.startDate != null){
			convertedStartDate = Date.valueOf(params.startDate);
			conditions.add('CVA_Booking_Date__c >= :convertedStartDate');
            mapValues.put('convertedStartDate' , convertedStartDate);
		}
		if(params.endDate != null){
			convertedEndDate = Date.valueOf(params.endDate);
			conditions.add('CVA_Booking_Date__c <= :convertedEndDate');
            mapValues.put('convertedEndDate' , convertedEndDate);
		}
        if(params.term != null){
			term = String.escapeSingleQuotes(params.term);
			assetConditions.add('CVA_Years__c = :term');
            mapValues.put('term' , term);
			}
		if(params.state != null && params.state != 'all'){
			state = String.escapeSingleQuotes(params.state);
			assetConditions.add('Account__r.Account_Ship_To_State_Province__c = :state');
			}
		try{
			if(!assetConditions.isEmpty()){
				for(String condition : conditions){
					assetConditions.add('Contract_Number__r.' + condition);
				}
				String assetQuery = 'SELECT ' + String.join(assetFieldsToQuery, ', ') + ' FROM Asset__c WHERE ' + String.join(assetConditions, ' AND ') ;
				assets = (List<Asset__c>) Database.queryWithBinds(assetQuery,mapValues, System.AccessLevel.USER_MODE);
				for(Asset__c record : assets){
					contractIds.add(record.Contract_Number__c);
				}
				if(!contractIds.isEmpty()) {
					conditions.add('Id IN :contractIds');
					mapValues.put('contractIds' , contractIds);
				}
			}
			String query = 'SELECT ' + String.join(fieldsToQuery, ', ') + ' FROM Contract_c__c WHERE ' + String.join(conditions, ' AND ') +
					' ORDER BY CVA_Booking_Date__c DESC '+ limitString;
					
			for(Contract_c__c contract : (List<Contract_c__c>) Database.queryWithBinds(query,mapValues, System.AccessLevel.USER_MODE)){
				if(assetConditions.isEmpty() || contractIds.contains(contract.Id)){
					detailMap.put(contract.Id, new ContractDetail(contract));
                    List<Id> contractIdList = accountToContractMap.get(contract.Account__c);
                    if(contractIdList==null){
                        contractIdList = new List<Id>();
					}
                    contractIdList.add(contract.Id);
                    accountToContractMap.put(contract.Account__c, contractIdList);
					if(assetConditions.isEmpty()){
						contractIds.add(contract.Id);
					}
				}
			}
			if(assetConditions.isEmpty() && !contractIds.isEmpty()){
                 Map<string,Object> mapValue = new Map<string,Object>();
				String assetQuery = 'SELECT ' + String.escapeSingleQuotes(String.join(assetFieldsToQuery, ', ')) + ' FROM Asset__c WHERE Contract_Number__c IN :contractIds ' ;
                mapValue.put('contractIds' ,contractIds);

				assets = (List<Asset__c>)  Database.queryWithBinds(assetQuery,mapValue, System.AccessLevel.USER_MODE);
			}
			if(!assets.isEmpty()){
				for(Asset__c record : assets){
					List<Asset__c> assetList = contractToAssetMap.get(record.Contract_Number__c);
					if(assetList==null){
						assetList = new List<Asset__c>();
					}
					assetList.add(record);
					contractToAssetMap.put(record.Contract_Number__c, assetList);
				}
			}
			for(Id contractId : detailMap.keySet()){
				ContractDetail detail = detailMap.get(contractId);
                detail.Assets = contractToAssetMap.get(contractId);
                detailMap.put(contractId, detail);
			}
			Map<Id, Contact> contactMap = getAccountContactMap(accountToContractMap.keySet());
            System.debug('Contact Map:');
            System.debug(contactMap);
			for(Id acctId : contactMap.keySet()){
				Contact acctContact = contactMap.get(acctId);
				if(acctContact!=null){
                    for(Id contractId : accountToContractMap.get(acctId)){
                        ContractDetail detail = detailMap.get(contractId);
							detail.FirstName = acctContact.FirstName;
							detail.LastName = acctContact.LastName;
							detail.Email = acctContact.Email;
							detail.Phone = (acctContact.MobilePhone!=null) ? acctContact.MobilePhone : acctContact.Phone;
                        	detailMap.put(contractId, detail);
						}
					}
				}
			List<ContractDetail> returnList = detailMap.values();
            returnList.sort();
            System.debug('return:');
            System.debug(JSON.serializePretty(returnList));
            return returnList;
		} catch(Exception e){
			System.debug(e.getMessage());
			throw new AuraHandledException(e.getMessage());
		}
	}

	@AuraEnabled(cacheable=true)
	public static List<Account> searchByCustomer(String searchString){
		List<Account> custList = new List<Account>();
		if(String.isNotBlank(searchString)){
            searchString = '%' + String.escapeSingleQuotes(searchString) + '%';
			try{
				custList = [
					SELECT Id, Name, Account_Ship_To_City__c, Account_Ship_To_State_Province__c, BillingPostalCode, Phone, SOURCE__c
					FROM Account
					WHERE RecordType.DeveloperName = :UNISON_CUSTOMER_RECORD_TYPE
					AND SOURCE__c = :SOURCE_DB
					AND (Name LIKE :searchString OR Account_Ship_To_City__c LIKE :searchString OR Account_Ship_To_State_Province__c LIKE :searchString OR BillingPostalCode LIKE :searchString OR Phone LIKE :searchString)
					WITH USER_MODE
				];
			} catch(Exception e){
				System.debug(e.getMessage());
				throw new AuraHandledException(e.getMessage());
			}
		}
		return custList;
	}

	@AuraEnabled(cacheable=true)
	public static List<Account> searchByDealer(String searchString){
		List<Account> dealerList = new List<Account>();
		if(String.isNotBlank(searchString)){
			searchString = '%' + String.escapeSingleQuotes(searchString) + '%';
			try{
				dealerList = [
					SELECT Id, Name, Dealer_Code_del__c, Phone,
						BillingStreet, BillingCity, BillingState, BillingPostalCode, SOURCE__c
					FROM Account
					WHERE RecordType.DeveloperName = :UNISON_DEALER_RECORD_TYPE
					AND SOURCE__c = :SOURCE_DB
					AND (Name LIKE :searchString OR Dealer_Code_del__c LIKE :searchString OR BillingCity LIKE :searchString OR BillingState LIKE :searchString)
					WITH USER_MODE
				];
			} catch(Exception e){
				System.debug(e.getMessage());
				throw new AuraHandledException(e.getMessage());
			}
		}
		return dealerList;
	}

	@AuraEnabled(cacheable=true)
	public static List<Asset__c> searchBySerialNumber(String searchString){
		List<Asset__c> assetList = new List<Asset__c>();
		if(String.isNotBlank(searchString)){
			searchString = '%' + String.escapeSingleQuotes(searchString) + '%';
			try{
				assetList = [
					SELECT Id, SerialNumber__c
					FROM Asset__c
					WHERE Contract_Number__r.RecordType.DeveloperName = :AFTERMARKET_CONTRACT_RECORD_TYPE
                    AND SerialNumber__c LIKE :searchString
					WITH USER_MODE
				];
			} catch(Exception e){
				System.debug(e.getMessage());
				throw new AuraHandledException(e.getMessage());
			}
		}
		return assetList;
	}

	public static Map<Id, Contact> getAccountContactMap(Set<Id> accountIds){
		Map<Id, Contact> returnMap = new Map<Id, Contact>();
		Map<Id, Map<String, Contact>> accountEmailMap = new Map<Id, Map<String, Contact>>();
		String cvaContactType = GC_CVA_Utilities.getSetting('Field', 'Contact_Type__c', null);
		for(Contact c : [
			SELECT Id, AccountId, FirstName, LastName, Name, Email, MobilePhone, Phone
			FROM Contact
			WHERE AccountId IN :accountIds AND Contact_Type__c = :cvaContactType AND Email!=null
			WITH USER_MODE
			ORDER BY AccountId, Email
		]){
			Map<String, Contact> emailMap = accountEmailMap.get(c.AccountId);
			if(emailMap==null){
				emailMap = new Map<String, Contact>();
			}
			Contact currentContact = emailMap.get(c.Email);
			if(currentContact==null){
				currentContact = c;
			} else if(currentContact.MobilePhone==null && currentContact.Phone!=null){
				if(c.MobilePhone!=null || c.Phone!=null){
					currentContact = c;
				}
			}
			emailMap.put(c.Email, currentContact);
			accountEmailMap.put(c.AccountId, emailMap);
		}
		for(Id acctId : accountEmailMap.keySet()){
			Map<String, Contact> emailMap = accountEmailMap.get(acctId);
			for(String email : emailMap.keySet()){
				if(returnMap.get(acctId)==null && emailMap.get(email)!=null){
					returnMap.put(acctId, emailMap.get(email));
				}
			}
		}
		return returnMap;
	}
    private static Boolean isInteger(String str){
		if(String.isBlank(str)){
			return false;
		}
		try {
			Integer.valueOf(str);
			return true;
		} catch(Exception e){
			return false;
		}
	}
	public inherited sharing class ContractDetail implements Comparable{
		@AuraEnabled public Contract_c__c Record{get;set;}
		@AuraEnabled public List<Asset__c> Assets{get;set;}
		@AuraEnabled public String FirstName{get;set;}
		@AuraEnabled public String LastName{get;set;}
		@AuraEnabled public String Email{get;set;}
		@AuraEnabled public String Phone{get;set;}

		public ContractDetail(Contract_c__c record){
			this.Record = record;
			this.FirstName = '';
			this.LastName = '';
			this.Email = '';
			this.Phone = '';
		}
        public Integer compareTo(Object compareTo) {
            ContractDetail compareToDetail = (ContractDetail)compareTo;
            Integer returnValue = 0;
            if(Record.CVA_Booking_Date__c==null){
                returnValue = 1;
            } else if(compareToDetail.Record.CVA_Booking_Date__c==null){
                returnValue = -1;
            } else if (Record.CVA_Booking_Date__c > compareToDetail.Record.CVA_Booking_Date__c) {
                returnValue = -1;
            } else if (Record.CVA_Booking_Date__c < compareToDetail.Record.CVA_Booking_Date__c) {
                returnValue = 1;
            }

            return returnValue;
        }
	}

	public inherited sharing class SearchParams{
		@AuraEnabled public String customerName {get;set;}
		@AuraEnabled public String dealerName {get;set;}
		@AuraEnabled public String serialNumber {get;set;}
		@AuraEnabled public String preventMaint {get;set;}
		@AuraEnabled public String startDate {get;set;}
		@AuraEnabled public String endDate {get;set;}
		@AuraEnabled public String term {get;set;}
		@AuraEnabled public String state {get;set;}
		@AuraEnabled public String queryLimit {get;set;}
		@AuraEnabled public Boolean includeTerminatedAndExpired{get;set;}

		public SearchParams(){
			this.includeTerminatedAndExpired = true;// Setting it to true for US 33442
		}
	}
}