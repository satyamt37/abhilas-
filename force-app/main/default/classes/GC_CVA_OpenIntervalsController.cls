public with sharing class GC_CVA_OpenIntervalsController {
	public static final Id unisonDealerRecordTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
	public static final List<String> DIVISIONS = GC_CVA_Utilities.getSettingList('Field', 'Customer Division', null);

    @AuraEnabled
	public static List<CaseDetail> getOpenIntervals(SearchParams params){
		if(params==null){
			params = new SearchParams();
		}
		system.debug('incoming search param = ' + params);
		User curUser = [SELECT Id, IsPortalEnabled, AccountId, Account.IsPartner FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
		String customerId, dealerId, interval, preventMaint, serialNumber, type;
		Integer aged;
		Boolean isDealer = curUser.IsPortalEnabled && curUser.AccountId!=null && curUser.Account.IsPartner;
		String STATUS = GC_CVA_Utilities.getSetting('Field', 'Status', 'GC_CVA_OpenIntervalsController');
		String CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
		String SOURCE_DATABASE = GC_CVA_Utilities.getSetting('Source Database', null, 'GC_CVA_OpenIntervalsController');
		Date convertedStartDate;
		Date convertedEndDate;
		String State;
        List<Case> results = new List<Case>();
		List<CaseDetail> details = new List<CaseDetail>();
		Set<Id> accountIds = new Set<Id>();
		Set<String> dealerCodes = new Set<String>();
		String queryString = ' SELECT Id, Status, Type, CVA_Case_Status__c, RecordTypeId, Dealer_Name__c, CVA_Interval_Expiration_Date__c, CVA_Dealer_Code__c, Case_Age_Days__c, ' +
							 ' AccountId, Account.Name, Account.Account_Ship_To_Address1__c, Account.Account_Ship_To_City__c, Account.Account_Ship_To_State_Province__c, Account.Account_Ship_To_Zip_Postal_Code__c, Sub_Type_1__c, CreatedDate, Dealer_Name__r.Name, CVA_Reimbursement_Status__c, Fulfilled__c, CVA_Interval__c, Case.Contract__r.Dealer_Labor__c, Preventative_Maintenance__r.Cost__c, ' + 
							 ' (SELECT Asset__r.Model__c, Asset__r.SerialNumber__c, Asset__r.Preventative_Maintenance__c, Asset__r.Current_Hours__c, Asset__r.Digital_Services__c, Asset__r.Agreement_Type__c FROM CaseAssets__r), ' +
							 ' (SELECT Id, Contract__c, Contract__r.Dealer_Labor__c FROM CaseContracts__r), ' +
							 ' (SELECT ID, Name, Comments__c FROM Public_Notes__r) ' +
							 ' FROM Case WHERE (Status = :STATUS AND Type = :CASETYPE AND Source_Database__c = :SOURCE_DATABASE AND CVA_Reimbursement_Status__c = NULL ) ';
         
		Boolean runQuery = true;
		if(! isDealer){
			// runQuery = false; - US 43054 : no longer requiring a dealerId for internal users
			if(params.dealerId!=null){
				dealerId = String.escapeSingleQuotes(params.dealerId);
				try{
					// US 26325 Code Change Starts
                    if(dealerId=='CORP'){
		                runQuery = true;
						queryString += ' AND Account.Customer_Division__c IN :DIVISIONS ';
                    } else {
						// US 26325 Code Change Ends
						List<SObject> accessCheck = AccessControllUtil.AccessCheck(dealerId);
						if(accessCheck.size() > 0) {
							dealerId = accessCheck[0].Id;
						}
						Account acc = [SELECT Id, Dealer_Code_del__c 
						FROM Account WHERE Id = :dealerId AND RecordTypeId = :unisonDealerRecordTypeId WITH USER_MODE];
						String dealerCode = acc.Dealer_Code_del__c;
						if(dealerCode!=null){
							dealerCodes = GC_CVA_DealerCodeGroupController.getDealerCodeMap().get(dealerCode);
						}
						if(dealerCodes!=null && !dealerCodes.isEmpty()){
							runQuery = true;
							queryString += ' AND CVA_Dealer_Code__c IN :dealerCodes ';
						} else {
							runQuery = true;
							queryString += ' AND Dealer_Name__c = :dealerId ';
						}
					}
				} catch(Exception e){
					System.debug(e.getMessage());
                    System.debug(e.getLineNumber());
				}
			}
		}
		if(runQuery){
			if(params.customerId!=null){
				try {
					List<SObject> accessCheck = AccessControllUtil.AccessCheck(params.customerId);
					if(accessCheck.size() > 0) {
						customerId = accessCheck[0].Id;
					}
					queryString += ' AND AccountId = :customerId ';
				} catch(Exception e){
					System.debug(e.getMessage());
                    System.debug(e.getLineNumber());
				}
			}
			if(params.dealerLabor == 'included'){
				queryString += ' AND Id IN (SELECT Case__c FROM CaseContract__c WHERE Case__r.Status = :STATUS AND Case__r.Type = :CASETYPE ' + 
							' AND Case__r.Source_Database__c = :SOURCE_DATABASE AND Case__r.CVA_Reimbursement_Status__c = NULL ' + 
							' AND Contract__r.Dealer_Labor__c = true) ';
			} else if(params.dealerLabor == 'not included'){
				queryString += ' AND Id IN (SELECT Case__c FROM CaseContract__c WHERE Case__r.Status = :STATUS AND Case__r.Type = :CASETYPE ' + 
							' AND Case__r.Source_Database__c = :SOURCE_DATABASE AND Case__r.CVA_Reimbursement_Status__c = NULL ' + 
							' AND Contract__r.Dealer_Labor__c = false) ';
			}
			if(params.startDate != null){
				convertedStartDate = Date.valueOf(params.startDate);
				queryString += ' AND CreatedDate >= :convertedStartDate ';
			}
			if(params.endDate != null){
				convertedEndDate = Date.valueOf(params.endDate).addDays(1); // since datetime will treat date as midnight on that day
				queryString += ' AND CreatedDate < :convertedEndDate '; // so we treat this as less than the next day
			}
			if(params.interval != null){
				interval = params.interval;
				queryString += ' AND Sub_Type_1__c = :interval ';
			}
			if(params.preventMaint != null && params.preventMaint != 'all'){
				preventMaint = params.preventMaint;
				queryString += ' AND Id IN (SELECT Case__c FROM CaseAssets__c WHERE Case__r.Status = :STATUS AND Case__r.Type = :CASETYPE ' + 
						' AND Case__r.Source_Database__c = :SOURCE_DATABASE AND Case__r.CVA_Reimbursement_Status__c = NULL ' + 
						' AND Asset__r.Preventative_Maintenance__c = :preventMaint) ';
			}
			if(params.serialNumber != null && params.serialNumber != ''){
				serialNumber = '%' + params.serialNumber + '%';
				queryString += ' AND Subject LIKE :serialNumber ';
			}
			if(params.type != null && params.type != 'all'){
				type = params.type;
				queryString += ' AND CVA_Interval__c = :type ';
			}
			if(params.aged != null){
				aged = params.aged;
				queryString += ' AND Case_Age_Days__c >= :aged ';
			}
			if(params.state != null && params.state != 'all'){
				state = params.state;
				queryString += ' AND Account.Account_Ship_To_State_Province__c = :state ';
			}
			results = (List<Case>) Database.query(queryString + ' WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC ');
			set<string> stateSet = new set<string>();
			list<string> stateList = new list<string>();
			for(Case c : results){
				details.add(new CaseDetail(c));
				accountIds.add(c.AccountId);
				stateSet.add(c.Account.Account_Ship_To_State_Province__c);
			}
			stateList.addall(stateSet);
			stateList.sort();
			Map<Id, Contact> contactMap = GC_CVA_ManageContractsController.getAccountContactMap(accountIds);
			for(Id acctId : contactMap.keySet()){
				Contact acctContact = contactMap.get(acctId);
				if(acctContact!=null){
					for(CaseDetail detail : details){
						if(detail.Record.AccountId==acctId){
							detail.FirstName = acctContact.FirstName;
							detail.LastName = acctContact.LastName;
							detail.Email = acctContact.Email;
							detail.Phone = (acctContact.MobilePhone!=null) ? acctContact.MobilePhone : acctContact.Phone;
							detail.stateList = stateList;
						}
					}
				}
			}
		}
        System.debug('Results: '+ details);
        return details;
    }


	public inherited sharing class CaseDetail{
		@AuraEnabled public Case Record {get;set;}
		@AuraEnabled public String FirstName{get;set;}
		@AuraEnabled public String LastName{get;set;}
		@AuraEnabled public String Email{get;set;}
		@AuraEnabled public String Phone{get;set;}
		@AuraEnabled public list<String> stateList{get;set;}

		public CaseDetail(Case record){
			this.Record = record;
			this.FirstName = '';
			this.LastName = '';
			this.Email = '';
			this.Phone = '';
			this.stateList = new list<string>();
		}
	}

	public inherited sharing class SearchParams{
		@AuraEnabled public String customerId{get;set;}
		@AuraEnabled public String dealerId{get;set;}
		@AuraEnabled public String serialNumber{get;set;}
		@AuraEnabled public String preventMaint{get;set;}
		@AuraEnabled public String dealerLabor{get;set;}
		@AuraEnabled public String type{get;set;}
		@AuraEnabled public String interval{get;set;}
		@AuraEnabled public String startDate{get;set;}
		@AuraEnabled public String endDate{get;set;}
		@AuraEnabled public Integer aged{get;set;}
		@AuraEnabled public String state{get;set;}
	}
}