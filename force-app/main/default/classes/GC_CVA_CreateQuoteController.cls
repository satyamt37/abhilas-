public with sharing class GC_CVA_CreateQuoteController {
    public static Boolean isDealerUser = GC_Utility.isDealerPortalUser();
    public static Boolean isInternalUser = GC_Utility.isInternalPortalUser();
    
    @AuraEnabled(cacheable=true)
    public static List<Account> getCustomerSearchResults(String searchString){
        List<Account> customerResults = new List<Account>();
        if(isDealerUser || isInternalUser){ 
            GC_CVA_CreateQuoteController.saveUtility su = new GC_CVA_CreateQuoteController.saveUtility();
            customerResults = su.searchByCustomerName(searchString);
        }
        return customerResults;
    }

    @AuraEnabled 
    public static Map<String, CVA_EBS_Address__c> getPrimaryEBSAddresses(String acctId, List<String> contexts){
        acctId = String.escapeSingleQuotes(acctId);
            list<sobject> accRec = AccessControllUtil.AccessCheck(acctId);
            if (accRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
        if(isDealerUser || isInternalUser){ 
            GC_CVA_CreateQuoteController.saveUtility su = new GC_CVA_CreateQuoteController.saveUtility();
            return su.getPrimaryEbsAddresses(accRec[0].Id, contexts);
        }
        else{
            return new Map<String, CVA_EBS_Address__c>();
        }
    }

    /*Creating case for Address Change request */
    @AuraEnabled(cacheable = false) 
    public static String createCaseForAddressChangeRequest(String caseRecord, String accid, String dId){
        String ADDRESS_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Address Change', null);
        String ADDRESS_CHANGE_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Address Change', null);
        
        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
        
        String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
       
        String ownerName = settings.GC_CVA_Quotes_Queue__c;
        
        /* create a CVACaseRecord object */
        GC_CVA_Utilities.CVACaseRecord caseDetails = new GC_CVA_Utilities.CVACaseRecord();
        caseDetails.owner = ownerName;
        caseDetails.caseType = ADDRESS_CHANGE_CASETYPE;
        caseDetails.description = caseRecord;
        caseDetails.origin = 'Online';
        caseDetails.priority = 'Medium';
        caseDetails.recordTypeId = customerServicesRecordTypeId;
        caseDetails.subject = ADDRESS_CHANGE_SUBJECT;
        caseDetails.status ='Open'; 
        caseDetails.reason= 'New';
        caseDetails.dealerId = dId;
        caseDetails.accountId = accid;
        
        system.debug('caseDetails:'+caseDetails);
        /* create our case */
        String result = GC_CVA_Utilities.createNewCase(caseDetails);
        return result;
    }
    @AuraEnabled(cacheable=true)
    public static Boolean getCaseStatus(Id accid){
        // look for open address change requests for this account
        accid = String.escapeSingleQuotes(accid);
            list<sobject> accRec = AccessControllUtil.AccessCheck(accid);
            if (accRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
        if(isDealerUser || isInternalUser){ 
            GC_CVA_CreateQuoteController.saveUtility su = new GC_CVA_CreateQuoteController.saveUtility();
            return su.checkForOpenAddressChangeRequests(accRec[0].Id);
        }
        else
        {
            return false;
        }
    }

    @AuraEnabled(cacheable=false)
    public static List<Contact> getCustomerContacts(Id accID){
    accID = String.escapeSingleQuotes(accID);
            list<sobject> accRec = AccessControllUtil.AccessCheck(accID);
            if (accRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
        List<Contact> contactList = new List<Contact>();
        if(isDealerUser || isInternalUser){ 
            GC_CVA_CreateQuoteController.saveUtility su = new GC_CVA_CreateQuoteController.saveUtility();
            contactList = su.getCustomerContacts(accRec[0].Id);
        }
        return contactList;
    }
    
    public inherited sharing class DocusignDoc{
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String label {get;set;}
        @AuraEnabled public String code {get;set;}
        @AuraEnabled public Boolean selected {get;set;}
        @AuraEnabled public Boolean required {get;set;}
    }

    @AuraEnabled
    public static QuoteStepsWrapper getQuoteStepperItems(){
        try {
            List<GC_CVA_QuoteStepperStep__mdt> steps = [
                SELECT Id, Slug__c, Custom_Label__c, Sort__c, 
                        ( SELECT Id, Slug__c, Custom_Label__c, Sort__c, Step__r.Slug__c 
                          FROM GC_CVA_QuoteStepperSections__r ORDER BY Sort__c )
                FROM GC_CVA_QuoteStepperStep__mdt WITH USER_MODE
                ORDER BY Sort__c
            ];
            List<QuoteStepsStep> quoteSteps = new List<QuoteStepsStep>();
            List<QuoteStepsSection> quoteStepSections = new List<QuoteStepsSection>();
            for(GC_CVA_QuoteStepperStep__mdt step : steps){
                quoteSteps.add(new QuoteStepsStep(step));
                if(!step.GC_CVA_QuoteStepperSections__r.isEmpty()){
                    for(GC_CVA_QuoteStepperSection__mdt section : step.GC_CVA_QuoteStepperSections__r){
                        quoteStepSections.add(new QuoteStepsSection(section));
                    }
                }
            }
            quoteSteps.sort();
            quoteStepSections.sort();
            QuoteStepsWrapper returnObj = new QuoteStepsWrapper();
            returnObj.steps = quoteSteps;
            returnObj.sections = quoteStepSections;
            return returnObj;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    private without sharing class saveUtility{
        private Boolean checkForOpenAddressChangeRequests(Id accId){
            String ADDRESS_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Address Change', null);
            List<Case> changeAddressCases = [
                SELECT Id, AccountId, Type, Status 
                FROM Case WHERE AccountId = :accId AND Type = :ADDRESS_CHANGE_CASETYPE
                AND Status = 'Open'
                with system_mode
            ];
            return changeAddressCases.size()>0;
        }

        /* run without sharing because aftermarket prospect accounts are not visible to dealers and should only be in this context */
        private List<Account> searchByCustomerName(String searchString){
            List<Account> customerList = new List<Account>();
            String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
            String unisonCustomerRecType = GC_CVA_Utilities.getSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController');
            List<String> sourceDBs = GC_CVA_Utilities.getSettingList('Source Database', 'Unison_Customer_Account_Type', 'GC_CVA_CreateQuoteController');
            GC_CVA_Utilities.TemporaryShare ts = GC_CVA_Utilities.getTemporaryShare('Account', aftermarketProspect);
            Set<String> countries = ts.countries;

            String searchQuery =  'FIND \'' + String.escapeSingleQuotes(searchString) + '\'' + ' IN NAME FIELDS RETURNING Account(' +
                                  'Name, Id, RecordType.DeveloperName, Phone, BillingStreet, BillingCity, BillingState, ' + 
                                  'BillingPostalCode, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, ' + 
                                  'Account_Ship_To_City__c, Account_Ship_To_State_Province__c, SOURCE__c, ' +  
                                  'Account_Ship_To_Zip_Postal_Code__c WHERE ' + 
                                  '( RecordType.DeveloperName = :unisonCustomerRecType AND SOURCE__c IN :sourceDBs ) OR ' + 
                                  '( RecordType.DeveloperName = :aftermarketProspect AND Account_Country__c IN :countries ) ' + 
                                  'ORDER BY Name, SOURCE__c ASC NULLS LAST' + 
            ')';
            try {
                List<List<SObject>> searchlist = search.query(searchQuery);
                customerList = ((List<Account>)searchList[0]);
            } catch( System.Exception e) {  
                System.debug('ERROR: '+ e);  
                throw e; 
            } 

            return customerList;
        }

        private Map<String, CVA_EBS_Address__c> getPrimaryEbsAddresses(String acctId, List<String> contexts){
            Map<String, CVA_EBS_Address__c> addresses = new Map<String, CVA_EBS_Address__c>();
            acctId = String.escapeSingleQuotes(acctId);
            
            try{
                Id unisonCustomerAccountTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
                Account acc = [
                    SELECT Id, SOURCE__c, Account_Ship_To_Country__c
                    FROM Account
                    WHERE RecordTypeId = :unisonCustomerAccountTypeId AND Id = :acctId with system_mode
                ];
                String BILLTO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Bill', null);
                String SHIPTO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
                String INSTALLAT = GC_CVA_Utilities.getSetting('Field', 'Site Use - Install', null);
                List<String> validSoureDBs = GC_CVA_Utilities.getSettingList('Source Database', 'CVA EBS Address', null, acc.Account_Ship_To_Country__c);
                Set<String> siteUses = new Set<String>{
                    SHIPTO
                };
                
                String searchQuery = 'SELECT Id, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Zip_Postal_Code__c, Site_Use__c, Location_ID__c, ' + 
                                    ' Location_Ext_ID__c FROM CVA_EBS_Address__c WHERE Account__c =\''+acctId+'\' AND Primary__c = true AND Site_Use__c IN :siteUses ';
                if(validSoureDBs!=null && !validSoureDBs.isEmpty()){
                    searchQuery += ' AND Source_Database__c IN :validSoureDBs';
                }
                for(String context : contexts){
                    if(context==BILLTO || context==INSTALLAT){
                        siteUses.add(context);
                    }
                }
                for(CVA_EBS_Address__c address : (List<CVA_EBS_Address__c>) Database.query(searchQuery, System.AccessLevel.SYSTEM_MODE)){
                    if(address.Site_Use__c==SHIPTO && addresses.get(SHIPTO)==null){
                        addresses.put(SHIPTO, address);
                    }
                    if(address.Site_Use__c==BILLTO && addresses.get(BILLTO)==null){
                        addresses.put(BILLTO, address);
                    } 
                    if(address.Site_Use__c==INSTALLAT && addresses.get(INSTALLAT)==null){
                        addresses.put(INSTALLAT, address);
                    }
                }
                if(siteUses.contains(INSTALLAT) && addresses.get(INSTALLAT)==null && acc.SOURCE__c=='US_CFAS_OU'){
                    addresses.put(INSTALLAT, addresses.get(SHIPTO));
                }
            } catch(Exception e){
                System.debug(e.getMessage()); // not a valid account Id for this method
            }
            return addresses;
        }

        /* run without sharing because aftermarket prospect account contacts are not visible to dealers and should only be in this context */
        private List<Contact> getCustomerContacts(Id accID){
            return [
                SELECT Id, FirstName, LastName, Email, MobilePhone, Phone, Contact_Type__c
                FROM Contact WHERE AccountId = :accID
                WITH SYSTEM_MODE Order By LastName
            ];
        }
    }

    public inherited sharing class QuoteStepsWrapper{
        @AuraEnabled public List<QuoteStepsStep> steps {get;set;}
        @AuraEnabled public List<QuoteStepsSection> sections {get;set;}
    }

    public inherited sharing class QuoteStepsStep implements Comparable{
        @AuraEnabled public string id{get;set;}
        @AuraEnabled public string label{get;set;}
        @AuraEnabled public string step{get;set;}
        @AuraEnabled public integer order{get;set;}

        public QuoteStepsStep(){}

        public QuoteStepsStep(GC_CVA_QuoteStepperStep__mdt step){
            this.id = step.Id;
            this.label = System.Label.get('', step.Custom_Label__c, '');
            this.step = step.Slug__c;
            this.order = integer.valueOf(step.Sort__c);
        }
        
        public Integer compareTo(Object objToCompare) {
            QuoteStepsStep compareToDetail = (QuoteStepsStep)objToCompare;
            Integer returnValue = 0;
            if(order > compareToDetail.order){
                returnValue = 1;
            } else if(order < compareToDetail.order){
                returnValue = -1;
            }
            return returnValue; 
        }
    }

    public inherited sharing class QuoteStepsSection implements Comparable{
        @AuraEnabled public string id{get;set;}
        @AuraEnabled public string label{get;set;}
        @AuraEnabled public string step{get;set;}
        @AuraEnabled public string section{get;set;}
        @AuraEnabled public integer order{get;set;}

        public QuoteStepsSection(){}

        public QuoteStepsSection(GC_CVA_QuoteStepperSection__mdt section){
            this.id = section.Id;
            this.label = System.Label.get('', section.Custom_Label__c, '');
            this.step = section.Step__r.Slug__c;
            this.section = section.Slug__c;
            this.order = integer.valueOf(section.Sort__c);
        }
        
        public Integer compareTo(Object objToCompare) {
            QuoteStepsSection compareToDetail = (QuoteStepsSection)objToCompare;
            Integer returnValue = 0;
            if(order > compareToDetail.order){
                returnValue = 1;
            } else if(order < compareToDetail.order){
                returnValue = -1;
            }
            return returnValue; 
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<String> getContactTypes() {
        List<String> contactTypes = new List<String>();
        Schema.DescribeFieldResult picklistValues = Opportunity.CVA_Contact_1_Type__c.getDescribe();
        for(Schema.PicklistEntry obj : picklistValues.getPicklistValues()) {
            contactTypes.add(obj.getValue());
        }
        return contactTypes;
    }
   
}