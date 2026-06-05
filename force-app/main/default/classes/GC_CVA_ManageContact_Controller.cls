public with sharing class GC_CVA_ManageContact_Controller {
    @AuraEnabled
    public static AssetWrapper getAsset(Id assetId){ 
        try {
            asset__c asset = [SELECT Id, Account__r.name, Contract_Number__r.Id, Contract_Number__r.Name, Contract_Number__r.CVA_Status__c, Equipment_Configuration__c,
                                Preventative_Maintenance__c, Model__c, SerialNumber__c, Product_Family__c, Description__c, Generation__c,
                                (SELECT id, Interval_Sequence__c, Completed__c, Completion_Date__c from Preventative_Maintenances__r order by Interval_Sequence__c asc)
                                from Asset__c where Id =: String.escapeSingleQuotes(assetId) WITH USER_MODE];
            
            AssetWrapper result = new AssetWrapper(asset.Account__r.Name, asset.Contract_Number__r.Id, asset.Contract_Number__r.Name, asset.Contract_Number__r.CVA_Status__c,
                                                    asset.Preventative_Maintenance__c, asset.Model__c, asset.SerialNumber__c, asset.Product_Family__c, asset.generation__c,
                                                    asset.Equipment_Configuration__c, asset.Description__c);
            
            if(asset.Contract_Number__r.Id!= null){
                result.conList =  getContacts(asset.Contract_Number__r.Id);
             }
            system.debug('result = ' + result);
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
	@AuraEnabled
    public static String createCaseForAddContact(String caseRecord, String id){
		try{
		String CONTACT_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Contact Change', null);
		String CONTACT_CHANGE_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Contact Change', null);
        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
 
		String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
		TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
		String ownerName = settings.GC_CVA_Fulfillment_Queue__c;
		Contract_c__c con = [SELECT Id, Account__c, Dealer_Name__c FROM Contract_c__c WHERE Id = :id WITH USER_MODE];
 
		/* create a CVACaseRecord object */
		GC_CVA_Utilities.CVACaseRecord caseDetails = new GC_CVA_Utilities.CVACaseRecord();
		caseDetails.owner = ownerName;
		caseDetails.caseType = CONTACT_CHANGE_CASETYPE;
		caseDetails.description = caseRecord;
		caseDetails.origin = 'Online';
		caseDetails.priority = 'Medium';
		caseDetails.recordTypeId = customerServicesRecordTypeId;
		caseDetails.subject = CONTACT_CHANGE_SUBJECT;
        caseDetails.status ='Open'; 
        caseDetails.reason= 'New';
		caseDetails.accountId = con.Account__c;
        caseDetails.dealerId =con.Dealer_Name__c;
		/* create our case */
		String result = GC_CVA_Utilities.createNewCase(caseDetails);
		return result;
        }catch(Exception e){
             System.debug(e);
            throw new AuraHandledException(e.getMessage());}
    }
	public static List<Contact> getContacts(Id contractId){
		List<Contact> returnList = new List<Contact>();
		GC_CVA_ManageContact_Controller.conInfo con = new GC_CVA_ManageContact_Controller.conInfo();

		try{
			Id acctId = [SELECT Id, Account__c FROM Contract_c__c WHERE Id = :String.escapeSingleQuotes(contractId) WITH USER_MODE LIMIT 1].Account__c;
			if(acctId!=null){
                returnList = con.getCvaContacts(acctId);
            }
		}
        catch(Exception e){
			System.debug(e.getMessage());
		}
        return returnList;
    }
/*Added this private class*/ 
    private without sharing class conInfo{
		private List<Contact> getCvaContacts(String acctId){
			String cvaContactType = GC_CVA_Utilities.getSetting('Field', 'Contact_Type__c', null);
			String maintenanceContactType = GC_CVA_Utilities.getSetting('Field','Contact-Type-Maintenance', null);
			// use system mode here because USER_MODE enforces sharing
			return [
				SELECT Id, FirstName, LastName, Name, Email, MobilePhone, Phone, Contact_Type__c
                FROM Contact 
                WHERE AccountId = :String.escapeSingleQuotes(acctId) 
					AND (Contact_Type__c = :cvaContactType OR Contact_Type__c = : maintenanceContactType)  
                	WITH SYSTEM_MODE 
			];
		}
	}
	
    public class AssetWrapper {
        @AuraEnabled 
        public string accountName;
        @AuraEnabled 
        public string contractId;
        @AuraEnabled
        public string contractNumber;
        @AuraEnabled
        public string cvaStatus;
        @AuraEnabled
        public string preventativeMaintenance;
        @AuraEnabled
        public string model;
        @AuraEnabled
        public string serialNumber;
        @AuraEnabled
        public string productFamily;
        @AuraEnabled
        public string description;
        @AuraEnabled
        public string generation;
        @AuraEnabled
        public string config;
        @AuraEnabled
        public string currentInterval;
        @AuraEnabled
        public List<Contact> conList;
        public AssetWrapper(String accName, String conId, String conNumber, String status, String pm, String model, String serialNo, string family, string generation, string config, string description) {
            this.accountName = accName;
            this.contractId = conId;
            this.contractNumber = conNumber;
            this.cvaStatus = status;
            this.preventativeMaintenance = pm;
            this.model = model;
            this.serialNumber = serialNo;
            this.productFamily = family;
            this.description = description;
            this.config = config;
            this.generation = generation;
            this.conList = conList;
        }
    }
}