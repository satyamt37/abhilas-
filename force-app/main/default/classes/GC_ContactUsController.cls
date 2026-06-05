/*This is a controller class for GC_ContactUs Lightning component. The component is used in the MyCATFinancial community 
to present a form where users can fill in and submit to create support cases in salesforce.*/
public with sharing class GC_ContactUsController {
    public static final String CVA_SOURCEDB =GC_CVA_Setting__mdt.getInstance('CVA_Source_Database').Value__c;
    @AuraEnabled 
    public static InitializationWrapper getInitializationData(string browserLanguage, string localeCookie, string purpose){
        InitializationWrapper wrapper = new InitializationWrapper();
        wrapper.message = '';
        
        try{
            wrapper.CATCARD_INQTYPE = GC_Utility.CATCARD_INQTYPE;
            wrapper.RETAIL_INQTYPE = GC_Utility.RETAIL_INQTYPE;
            wrapper.CVA_INQTYPE = GC_Utility.CVA_INQTYPE;
            wrapper.CATVANTAGE_INQTYPE = GC_Utility.CATVANTAGE_INQTYPE;
            string locale = GC_Utility.getLocale(browserLanguage, localeCookie);
            string country = GC_Utility.getCountryFromCookie(localeCookie);
            Profile userProfile = [SELECT Name FROM Profile WHERE ID = :UserInfo.getProfileId()];
            wrapper.country = country;
            
            //if it is not guest user, pull country from user record
            if (!UserInfo.getUserType().equalsIgnoreCase(GC_Utility.GUEST_USER_TYPE)) {
                if(GC_Utility.currentUser.Portal_country__c != null){
                    country = GC_Utility.currentUser.Portal_country__c;
                    wrapper.country = country;
                }
            }        
            
            wrapper.supportPhone = GC_Utility.getSupportPhone(country); 
            TA_Country__c settings = GC_Utility.getCountrySettings();           
            
            //get values for purpose picklists
            wrapper.retailPurposeList = new List<GC_Utility.PicklistOption>();
            wrapper.catCardPurposeList = new List<GC_Utility.PicklistOption>();
            wrapper.cvaPurposeList = new List<GC_Utility.PicklistOption>();
            wrapper.catVantagePurposeList = new List<GC_Utility.PicklistOption>();
            wrapper.inquiryTypeList = new List<GC_Utility.PicklistOption>();
            wrapper.retailAccountList = new List<GC_Utility.PicklistOption>();
            wrapper.catcardAccountList = new List<GC_Utility.PicklistOption>();
            wrapper.catVantageAccountList = new List<GC_Utility.PicklistOption>();
            Integer commAcctCount = GC_Utility.getCommercialAccountCount();
            Integer retailAcctCount = GC_Utility.getRetailAccountCount();
            Integer loyaltyAcctCount = GC_Utility.getLoyaltyAccountCount();
            wrapper.hasCatCard = commAcctCount > 0 ? true : false;
            wrapper.hasContract = retailAcctCount > 0 ? true : false;
            wrapper.hasCatVantage = loyaltyAcctCount > 0 ? true : false;
            wrapper.isInternalUser = GC_Utility.isInternalPortalUser();
            Boolean isDealerUser = GC_Utility.isDealerPortalUser();
            System.debug('commAcctCount: ' + String.valueOf(commAcctCount) + '. ' + 'retailAcctCount: ' + String.valueOf(retailAcctCount) + 'loyaltyAcctCount:' + String.valueof(loyaltyAcctCount));
            
            List<Account> contractAccList = getRetailAccounts();
            for(Account acc : contractAccList){
                wrapper.retailAccountList.add(new GC_Utility.PicklistOption(acc.Id, acc.Name)); 
            }
            
            List<Account> accountList = GC_CA_List_CatCardController.executeAccountQuery();
            for(Account acc : accountList){
                wrapper.catcardAccountList.add(new GC_Utility.PicklistOption(acc.Id, acc.Name)); 
            }

            List<Account> catVantageAccList = getLoyaltyAccountCounts();
            for(Account acc : catVantageAccList){
                wrapper.catVantageAccountList.add(new GC_Utility.PicklistOption(acc.Id, acc.Name));
            }
            
            if(settings.GP_Contact_US_Purpose__c != null){
                String[] picklistEntries = settings.GP_Contact_US_Purpose__c.split(';');
                for (string ple: picklistEntries){
                    wrapper.retailPurposeList.add(new GC_Utility.PicklistOption(ple, ple));            
                }
                System.debug(wrapper.retailPurposeList);
            } 
            if(settings.GC_CA_ContactUsPurpose__c != null){
                String[] picklistEntries = settings.GC_CA_ContactUsPurpose__c.split(';');
                for (string ple: picklistEntries){
                    wrapper.catCardPurposeList.add(new GC_Utility.PicklistOption(ple, ple));
                }
                System.debug(wrapper.catCardPurposeList);
            }
            if(settings.GC_CVA_ContactUsPurpose__c != null){
                String[] picklistEntries = settings.GC_CVA_ContactUsPurpose__c.split(';');
                for (string ple: picklistEntries){
                    wrapper.cvaPurposeList.add(new GC_Utility.PicklistOption(ple, ple));
                }
                System.debug(wrapper.cvaPurposeList);
            }
            if(settings.Cat_Vantage_Rewards_ContactUsPurpose__c != null){
                String[] picklistEntries = settings.Cat_Vantage_Rewards_ContactUsPurpose__c.split(';');
                for (string ple: picklistEntries){
                    wrapper.catVantagePurposeList.add(new GC_Utility.PicklistOption(ple, ple));
                }
                System.debug(wrapper.catVantagePurposeList);
            }
            if(settings.GC_InquiryTypes__c != null){
                String[] picklistEntries = settings.GC_InquiryTypes__c.split(';');
                ////for (string ple: picklistEntries){// hard code for now to work around ALM 3119
                if((isDealerUser || wrapper.hasContract) && picklistEntries.size() >= 1){
                    wrapper.inquiryTypeList.add(new GC_Utility.PicklistOption(GC_Utility.RETAIL_INQTYPE, picklistEntries[0]));
                }
                
                if(!wrapper.isInternalUser && (isDealerUser || wrapper.hasCatCard) && picklistEntries.size() >= 2 ){
                    //continue; // dont add that one
                    wrapper.inquiryTypeList.add(new GC_Utility.PicklistOption(GC_Utility.CATCARD_INQTYPE, picklistEntries[1]));
                }

                if(picklistEntries.size() >= 3 && (isDealerUser || GC_CVA_Utilities.isCvaUser())){
                    wrapper.inquiryTypeList.add(new GC_Utility.PicklistOption(GC_Utility.CVA_INQTYPE, picklistEntries[2]));
                }

                if(!wrapper.isInternalUser && (isDealerUser || wrapper.hasCatVantage) && picklistEntries.size() >= 4){
                    wrapper.inquiryTypeList.add(new GC_Utility.PicklistOption(GC_Utility.CATVANTAGE_INQTYPE, picklistEntries[3]));
                }
                    
                ////}
                System.debug(wrapper.inquiryTypeList);
            }
            
            wrapper.dealerLocatorURL = GC_Utility.getLocatorLink(country, locale);    
            
            if (!UserInfo.getUserType().equalsIgnoreCase(GC_Utility.GUEST_USER_TYPE)) {
                wrapper.supportRequest.SuppliedName = UserInfo.getFirstName() + ' ' + UserInfo.getLastName();
                
                if(GC_Utility.currentUser.ContactID != null){
                    wrapper.supportRequest.SuppliedPhone = GC_Utility.currentUser.Contact.Phone;
                    wrapper.supportRequest.SuppliedEmail = GC_Utility.currentUser.Contact.Email;
                }                
            }
            
            //initialize subject if passed as url parameter
            if(String.isNotBlank(purpose)){
                wrapper.supportRequest.Subject = purpose;
            }
            
            wrapper.isSuccess = true;
        }
        catch(Exception ex){
            System.debug(ex);
            wrapper.isSuccess = false;
            wrapper.message = System.Label.GP_Unable_to_process;  
        }
        return wrapper;
    }

    @AuraEnabled
    public static ContactUs_data getUserInfo() {
        Boolean isDealerUser = GC_Utility.isDealerPortalUser();
        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
        //Boolean isCustomerUser = GC_Utility.isCustomerPortalUser();
        Boolean isCustomerUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;       
        ContactUs_data userData = new ContactUs_data(isDealerUser, isInternalUser, isCustomerUser);
        return userData;
    }    
    /*method saves information filled by community users into a customer support case.*/
    /*@AuraEnabled 
    public static GC_Utility.DetailedResponse createSupportCase(Case sr, String country, String selectedInqType){
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
            //validate user is a portal user
            if(!GP_Utility.isCustomerPortalUser() && !GP_Utility.isDealerPortalUser()) {              
                response.isSuccess = false;
                response.message = system.Label.GP_Internal_user_Error; 
                return response;
            }
            
            //validate email is in the correct format
            if (!GP_Utility.validateEmail(sr.SuppliedEmail)) {
                response.isSuccess = false;
                response.message = system.Label.GP_Enter_Valid_Email_ID; 
                return response;
            }                           
            
            //get the latest contract for the user
            string cont;
            if (GP_Session_Data__c.getInstance().Last_Contract__c != null) {
                cont = GP_Session_Data__c.getInstance().Last_Contract__c;
            }
            
            string ccan;
            if(GC_Utility.currentUser.AccountId != null){
                ccan = GC_Utility.currentUserAccount.CCAN__c;
            }
            
            System.debug('ccan: '+ccan);
            
			GC_CA_Utility sSR = new GC_CA_Utility(); 
			//sSR.contactSR(sr.SuppliedName, sr.SuppliedEmail, sr.SuppliedPhone, sr.Subject, sr.Description, country, ccan, cont);
			sSR.contactSR_GCCA(sr, selectedInqType, country, ccan, cont);
            response.isSuccess = true;
            response.message = Label.GP_Request_sent_to_Customer_Service;
        }
        catch(Exception ex){
			System.debug(ex.getMessage());
            response.isSuccess = false;
            response.message = system.Label.GP_Unable_to_process;  
        }
        
        return response;
    } */
    
    //Added for US 18957
    @AuraEnabled 
    public static GC_Utility.DetailedResponse createSupportCase(Case sr, String country, String selectedInqType, String selectedAcc){
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
            //validate user is a portal user
            if(!GP_Utility.isCustomerPortalUser() && !GP_Utility.isDealerPortalUser()) {              
                response.isSuccess = false;
                response.message = system.Label.GP_Internal_user_Error; 
                return response;
            }
            
            //validate email is in the correct format
            if (!GP_Utility.validateEmail(sr.SuppliedEmail)) {
                response.isSuccess = false;
                response.message = system.Label.GP_Enter_Valid_Email_ID; 
                return response;
            }                           
            
            //get the latest contract for the user
            string cont;
            if (GP_Session_Data__c.getInstance().Last_Contract__c != null) {
                cont = GP_Session_Data__c.getInstance().Last_Contract__c;
            }
            
            string ccan;
            ccan = selectedAcc;
            
            /*if(GC_Utility.currentUser.AccountId != null){
                ccan = GC_Utility.currentUserAccount.CCAN__c;
            }*/
            
			GC_CA_Utility sSR = new GC_CA_Utility(); 
			//sSR.contactSR(sr.SuppliedName, sr.SuppliedEmail, sr.SuppliedPhone, sr.Subject, sr.Description, country, ccan, cont);
			sSR.contactSR_GCCA(sr, selectedInqType, country, ccan, cont);
            response.isSuccess = true;
            response.message = Label.GP_Request_sent_to_Customer_Service;
        }
        catch(Exception ex){
			System.debug(ex.getMessage());
            response.isSuccess = false;
            response.message = system.Label.GP_Unable_to_process;  
        }
        
        return response;
    } 
    
    public static List<Account> getRetailAccounts() {
        //List<Contract_c__c> accNameFromContracts = [select Id,Account__c,Account__r.Name from Contract_c__c ORDER BY Account__r.Name LIMIT 10000];
        List<Account> accNameList = [Select Id, Name from Account 
                                    Where (recordTypeId =: AdminUtility.getAccountRecordTypeId('Unison_Customer_Account_Type') 
                                        OR recordTypeId =: AdminUtility.getAccountRecordTypeId('OffSystem_Customer_Account_Type'))
                                    AND (NOT Source__c LIKE :CVA_SOURCEDB) WITH USER_MODE LIMIT 10000 ];
        Map<String, Account> mapStrByAcctName = new Map<String, Account>();
        
        // Map unique Account Names
        for (Account acctName:accNameList) {
            mapStrByAcctName.put(acctName.Name, acctName);
        }

        system.debug('map values are: ' + mapStrByAcctName.values());
        return mapStrByAcctName.values();
    }

    public static List<Account> getLoyaltyAccountCounts() {
        List<Account> accNameList = [Select Id, Name from Account Where recordTypeId =: AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type') WITH USER_MODE LIMIT 10000];
        Map<String, Account> mapStrByAcctName = new Map<String, Account>();
        
        // Map unique Account Names
        for (Account acctName:accNameList) {
            mapStrByAcctName.put(acctName.Name, acctName);
        }

        system.debug('map values are: ' + mapStrByAcctName.values());
        return mapStrByAcctName.values();
    }

    
    
    public class InitializationWrapper implements GC_Aattributeable{
        @AuraEnabled public string dealerLocatorURL {get;set;}
        @AuraEnabled public Case supportRequest {get;set;}
        //@AuraEnabled public List<GC_Utility.PicklistOption> purposeList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> retailPurposeList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> catCardPurposeList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> cvaPurposeList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> catVantagePurposeList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> inquiryTypeList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> retailAccountList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> catcardAccountList {get;set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> catVantageAccountList {get;set;}
        @AuraEnabled public string supportPhone {get;set;}
        @AuraEnabled public boolean isSuccess {get;set;}
        @AuraEnabled public boolean hasCatCard {get;set;}
        @AuraEnabled public boolean hasContract {get;set;}
        @AuraEnabled public boolean hasCatVantage {get;set;}
        @AuraEnabled public boolean isInternalUser {get;set;}
        @AuraEnabled public string message {get;set;}
        @AuraEnabled public string country {get;set;}
        @AuraEnabled public string RETAIL_INQTYPE {get;set;}
        @AuraEnabled public string CATCARD_INQTYPE {get;set;}
       @AuraEnabled public string CATVANTAGE_INQTYPE {get;set;}
        @AuraEnabled public string CVA_INQTYPE {get;set;}
        
        public InitializationWrapper(){
            supportRequest = new Case();
            //purposeList = new List<GC_Utility.PicklistOption>();
            retailPurposeList = new List<GC_Utility.PicklistOption>();
        }
    }
    
    public class ContactUs_data { 
        
        @AuraEnabled
        public Boolean isDealerUser {get;set;}
        @AuraEnabled
        public Boolean isInternalUser {get;set;}
        @AuraEnabled
        public Boolean isCustomerUser {get;set;}
        
        public ContactUs_data(Boolean isDealerUser, Boolean isInternalUser, Boolean isCustomerUser){
            this.isDealerUser = isDealerUser;
            this.isInternalUser = isInternalUser;
            this.isCustomerUser = isCustomerUser;
        }
    }
}