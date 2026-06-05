/* utility class for Cat Insurance */

public with sharing class GC_INS_Utility {
	public static final String validationError = System.Label.GC_INS_Validation_Error;

	// source dbs
	public static final String dealerSearchSourceDB = GC_INS_Utility.getSetting('Source Database', 'Dealer_Search_Source_DB');
	public static final String customerSearchSourceDB = GC_INS_Utility.getSetting('Source Database', 'Customer_Search_Source_DB');
	
	// record type developer names
  public static final String insReqRecType = GC_INS_Utility.getSetting('Record Type', 'Request__c');      
	public static final String insProspectRT = GC_INS_Utility.getSetting('Record Type', 'Account');
	public static final String insuranceEquipRT = GC_INS_Utility.getSetting('Record Type', 'Asset__c');
	public static final String custAgreeRTName = GC_INS_Utility.getSetting('Record Type', 'Terms_And_Agreement__c');
	public static final String insEquipLossRT = GC_INS_Utility.getSetting('Record Type', 'Loss__c');

	// record type Ids
	public static final Id insReqRecTypeId = Schema.SObjectType.Request__c.getRecordTypeInfosByDeveloperName()
	.get(insReqRecType).getRecordTypeId();
	public static final Id insProspectRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
	.get(insProspectRT).getRecordTypeId();
	public static final Id insuranceEquipRTId = Schema.SObjectType.Asset__c.getRecordTypeInfosByDeveloperName()
	.get(insuranceEquipRT).getRecordTypeId();
	public static final Id unisonDealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
	.get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
	public static final Id unisonCustomerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
	.get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
	public static final Id custAgreementRT = Schema.SObjectType.Terms_And_Agreement__c.getRecordTypeInfosByDeveloperName()
		.get(custAgreeRTName).getRecordTypeId();	
	public static final Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
		.get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
	public static final Id insEquipLossRTId = Schema.SObjectType.Loss__c.getRecordTypeInfosByDeveloperName()
		.get(insEquipLossRT).getRecordTypeId();


    @AuraEnabled
	public static Boolean isFeatureActive(String featureName){
		Boolean returnValue = false;
		try {
			GC_INS_Feature_Active__c setting = GC_INS_Feature_Active__c.getInstance(featureName);
			returnValue = setting!=null && setting.Active__c==true && (setting.Effective_Date__c <= Date.today() || setting.Effective_Date__c == null);
		} catch (Exception e) {
			System.debug(e.getMessage());
			System.debug(e.getLineNumber());
		}
		return returnValue;
	}

    /**
	 * method used to get a list of related settings stored as GC_INS_Setting__mdt custom metadata
	 * 
	 * @param type - string representing the value of Type__c
	 * @param subType = string representing the value of SubType__c
	 * @param apexClass - string representing the value of ApexClass__c
	 * @param countryCode - string - defaults to user country
	 * 
	 * @return List<String> - a list of Value__c values matching the type/class
	 * 
	*/
    public static List<String> getSettingList(String type, String subType, String apexClass){
		String countryCode = GC_Utility.getCountry();
		return getSettingList(type, subType, apexClass, countryCode);
	}

	@AuraEnabled(cacheable=true)
    public static List<String> getSettingList(String type, String subType, String apexClass, String countryCode){
		List<String> settingList = new List<String>();
		if(Test.isRunningTest()){
			countryCode = GC_INS_UtilityTest.testCountry;
		}
		if(type!=null){
			for(GC_INS_Setting__mdt setting : [
				SELECT Id, Type__c, SubType__c, ApexClass__c, CountryCode__c, Value__c
				FROM GC_INS_Setting__mdt WITH USER_MODE
			]){
				if(setting.Type__c==type){
					if(setting.SubType__c==subType || (String.isBlank(subType) && String.isBlank(setting.SubType__c))){
						if(setting.ApexClass__c==apexClass || (String.isBlank(apexClass) && String.isBlank(setting.ApexClass__c))){
							if(setting.Type__c!='Source Database' || setting.CountryCode__c==countryCode){
								settingList.add(setting.Value__c);
							}
						}
					}
				}
			}
		}
		return settingList;
	}

	/**
	 * method used to get a single setting stored as GC_INS_Setting__mdt custom metadata
	 * 
	 * @param type - string representing the value of Type__c
	 * @param subType = string representing the value of SubType__c
	 * @param apexClass - string representing the value of ApexClass__c
	 * @param countryCode - string - defaults to user country
	 * 
	 * @return String - the first instance of Value__c matching the type/class
	 * 
	*/
	public static String getSetting(String type, String subType){
		return getSetting(type, subType, null);
	}
	public static String getSetting(String type, String subType, String apexClass){
		String countryCode = GC_Utility.getCountry();
		return getSetting(type, subType, apexClass, countryCode);
	}
	@AuraEnabled(cacheable=true) 
    public static String getSetting(String type, String subType, String apexClass, String countryCode){
		if(countryCode==null){
			countryCode = GC_Utility.getCountry();
		}
		String setting;
		if(type!=null){
			List<String> settingList = getSettingList(type, subType, apexClass, countryCode);
			if(settingList!=null && !settingList.isEmpty()){
				setting = settingList[0];
			}
		}
		return setting;
	}

	/**
	 * method used to get multiple settings stored as GC_CA_Setting__mdt custom metadata
	 * 
	 * @param customSettings - map of labels to GC_INS_Utilities.CustomSetting objects
	 * 
	 * @return Map<String, List<String>> - a map of passed in labels to a list of custom setting values that match the criteria
	 *  
	 */

	@AuraEnabled(cacheable=true)
	public static Map<String, List<String>> getSettings(Map<String, GC_INS_Utility.CustomSetting> customSettings){
		Map<String, List<String>> returnMap = new Map<String, List<String>>();
		String countryCode = GC_Utility.getCountry();
		for(GC_INS_Setting__mdt setting : GC_INS_Setting__mdt.getAll().values()){
			for(String label : customSettings.keySet()){
				GC_INS_Utility.CustomSetting cs = customSettings.get(label);
				if(cs!=null){
					List<String> values = returnMap.get(label);
					if(values==null){
						values = new List<String>();
					}
					if(setting.Type__c==cs.type){
						if(setting.SubType__c==cs.subType || (String.isBlank(cs.subType) && String.isBlank(setting.SubType__c))){
							if(setting.ApexClass__c==cs.apexClass || (String.isBlank(cs.apexClass) && String.isBlank(setting.ApexClass__c))){
								if(setting.Type__c!='Source Database' || setting.CountryCode__c==countryCode){
									values.add(setting.Value__c);
								}
							}
						}
					}
					returnMap.put(label, values);
				}
			}
		}
		return returnMap;
	}
    
	public inherited sharing class CustomSetting{
		@AuraEnabled public String type{get;set;}
		@AuraEnabled public String subType{get;set;}
		@AuraEnabled public String apexClass{get;set;}
		@AuraEnabled public String countryCode{get;set;}

		public CustomSetting(){}
		public CustomSetting(String type, String subType, String apexClass){
			this.type = type;
			this.subType = subType;
			this.apexClass = apexClass;
		}
	}

	
/********************************************************
*   search utility to retrieve dealer accounts that are not shared with customer users
*/
	private without sharing class searchUtility {
		private Account getDealer(Id dealerId) {
			Account result;
			try {
				result = [
					SELECT Id, Name FROM Account 
					WHERE Id = :String.escapeSingleQuotes(dealerId) AND RecordTypeId = :GC_INS_Utility.unisonDealerRecordTypeId 
					AND SOURCE__c = :GC_INS_Utility.dealerSearchSourceDB
					WITH SECURITY_ENFORCED LIMIT 1
				]; 
			} catch(Exception e){
				System.debug(e.getMessage());
			}
			return result;
		}
		private Contact getContact(Id contId, Id accId){
			Contact cont;
			try {
				cont = [	
					SELECT Id, FirstName, LastName, Phone, Email, AccountId FROM Contact WHERE Id = :String.escapeSingleQuotes(contId) 
					AND AccountId = :String.escapeSingleQuotes(accId) AND Account.RecordTypeID = :GC_INS_Utility.insProspectRecTypeId
					WITH SECURITY_ENFORCED LIMIT 1 
				];
			} catch(Exception e){
				System.debug(e.getMessage());
			}
			return cont;
		}
	}
	
  public with sharing class validateIds{
    GC_INS_Utility.searchUtility su = new GC_INS_Utility.searchUtility();
    public Id accId;
    public Id reqId;
    public Id dealerId;
    public Id contactId;

    public validateIds(Id requestId, Id dealerId, Id accountId, Id contactId){
      if(accountId != null){
        List<Account> acc = [SELECT Id FROM Account WHERE Id = :String.escapeSingleQuotes(accountId) WITH USER_MODE];
        if(acc.isEmpty()){
          throw new GC_INS_Utility.GC_INS_Exception(validationError);
        } else {
          this.accId = acc[0].Id;
        }
      }
      if(requestId != null){
				String insReqRecType = GC_INS_Utility.getSetting('Record Type', 'Request__c');
        List<Request__c> req = [SELECT Id FROM Request__c WHERE RecordTypeId = :insReqRecTypeId AND Id = :String.escapeSingleQuotes(requestId) WITH USER_MODE];
        if(req.isEmpty()){
          throw new GC_INS_Utility.GC_INS_Exception(validationError);
        } else {
          this.reqId = req[0].Id;
        }
      }
      if(dealerId != null){
        Account dealer = su.getDealer(dealerId);
        if(dealer==null){
          throw new GC_INS_Utility.GC_INS_Exception(validationError);
        } else {
          this.dealerId = dealer.Id;
        }
      }
      if(contactId != null && this.accId != null){
				Contact con = su.getContact(contactId, this.accId);
        if(con==null){
          throw new GC_INS_Utility.GC_INS_Exception(validationError);
        } else {
          this.contactId = con.Id;
        }
      }
    }
  }
	
	// class for handling insert, update, and upsert DML operations securely 
	// with enforcement of user field-level access and CRUD
	// but with the option to also save in system mode for instances where that's deemed necessary

	public inherited sharing class SecureSave{
		private System.AccessLevel level = System.AccessLevel.USER_MODE;
		private System.SObjectAccessDecision securityDecision;

		public SecureSave(){}

		public SecureSave(System.AccessLevel level){
			if(level==System.AccessLevel.SYSTEM_MODE){
				this.level = level;
			}
		}

		public List<Database.SaveResult> doInsert(Object obj){
			List<Database.SaveResult> results;
			List<sObject> records = this.getRecords(obj);
			if(records!=null && !records.isEmpty()){
				if(this.level==System.AccessLevel.USER_MODE){
					System.debug('this.level'+ this.level);
					this.securityDecision = Security.stripInaccessible(System.AccessType.CREATABLE, records);
					records = this.securityDecision.getRecords();
					System.debug('stripped fields ::: ' + this.securityDecision.getRemovedFields());
				}
				System.debug('records'+ records);
				System.debug('this.level'+ this.level);
				results = Database.insert(records, this.level);
			}
			return results;
		}

		public List<Database.SaveResult> doUpdate(Object obj){
			List<Database.SaveResult> results;
			List<sObject> records = this.getRecords(obj);
			System.debug('records ::: ' + records);
			for(sObject obj1 : records) {
				System.debug(obj1);
			}

			if(records!=null && !records.isEmpty()){
				if(this.level==System.AccessLevel.USER_MODE){
					this.securityDecision = Security.stripInaccessible(System.AccessType.UPDATABLE, records);
					records = this.securityDecision.getRecords();
					System.debug('stripped fields ::: ' + this.securityDecision.getRemovedFields());
				}
				results = Database.update(records, this.level);
			}
			return results;
		}

		public List<Database.UpsertResult> doUpsert(Object obj){
			List<Database.UpsertResult> results;
			List<sObject> records = this.getRecords(obj);
			if(records!=null && !records.isEmpty()){
				if(this.level==System.AccessLevel.USER_MODE){
					this.securityDecision = Security.stripInaccessible(System.AccessType.UPSERTABLE, records);
					records = this.securityDecision.getRecords();
					System.debug('stripped fields ::: ' + this.securityDecision.getRemovedFields());
				}
				results = Database.upsert(records, this.level);
			}
			return results;
		}

		private List<sObject> getRecords(Object obj){
			List<sObject> records;
			try{
				records = (List<sObject>) obj;
			} catch(Exception e){
				try{
					records = new List<sObject>{(sObject) obj};
				} catch(Exception ex){
					// obj is not a valid sObject or sObject list
				}
			}
			return records;
		}
	}
	public inherited sharing class GC_INS_Exception extends Exception{}
}