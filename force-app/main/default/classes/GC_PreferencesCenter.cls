public with sharing class GC_PreferencesCenter {
    
    
    @AuraEnabled 
    public static ResponseWrapper getcontactInfo() {
        ResponseWrapper response = new ResponseWrapper();
        try {
            User u = [
                select id, firstname, lastname, username, email, Portal_Challenge_Question__c,contactId, 
                Contact.PC_Email_Alert_1__c, Contact.PC_Email_Alert_2__c, Contact.PC_Email_Alert_3__c, Contact.PC_Email_Alert_4__c, 
                Contact.PC_Email_Alert_5__c, Contact.PC_Email_Alert_6__c, Contact.PC_Email_Alert_7__c, Contact.PC_Email_Alert_8__c,
                Contact.PC_Email_Alert_9__c, Contact.PC_Email_Alert_10__c, Contact.PC_Email_Alert_11__c, Contact.PC_Email_Alert_12__c,Contact.PC_Email_Alert_13__c,
                Contact.PC_Text_Alert_1__c, Contact.PC_Text_Alert_2__c, Contact.PC_Text_Alert_3__c, Contact.PC_Text_Alert_4__c, 
                Contact.PC_Text_Alert_5__c, Contact.PC_Text_Alert_6__c, Contact.PC_Text_Alert_7__c, Contact.PC_Text_Alert_8__c,
                Contact.PC_Text_Alert_9__c, Contact.PC_Text_Alert_10__c, Contact.PC_Text_Alert_11__c, Contact.PC_Text_Alert_12__c,
                Portal_Locale__c, Contact.Unsubscribe__c, Contact.Dealer_Unsubscribe__c, Contact.Email, Contact.Phone, Contact.MobilePhone, 
                LocaleSidKey, LanguageLocaleKey, Contact.Role__c, Contact.Mobile_Country_Code__c, Portal_Country__c	
                from User
                where id = :UserInfo.getUserId() WITH USER_MODE];
            
            //response.navigateToContactUs = GP_Properties__c.getInstance('PC_ContactSpptURL').Long_Value__c;
            response.user = u;
            response.Email = u.Contact.Email;
            response.phone = u.Contact.MobilePhone;            
            response.Unsubscribe = u.Contact.Unsubscribe__c;            
            response.isDealerUser = GC_Utility.isDealerPortalUser();
            response.isInternalUser = GC_Utility.isInternalPortalUser();
            response.countrySetting = getSettings();
            //get language code
            String langcode = GP_Utility.getLangCode(u.LanguageLocaleKey);
            string[] langcode1 = langcode.split('_');
            String language = langcode1[0];

            system.debug('response.countrySetting ' + response.countrySetting);
            
			// Response block for email alerts
            response.AlertsEmail1 = u.Contact.PC_Email_Alert_1__c;
            response.AlertsEmail2 = u.Contact.PC_Email_Alert_2__c;
            response.AlertsEmail3 = u.Contact.PC_Email_Alert_3__c;
            response.AlertsEmail4 = u.Contact.PC_Email_Alert_4__c;
            response.AlertsEmail5 = u.Contact.PC_Email_Alert_5__c;
            response.AlertsEmail6 = u.Contact.PC_Email_Alert_6__c;
            response.AlertsEmail7 = u.Contact.PC_Email_Alert_7__c;
            response.AlertsEmail8 = u.Contact.PC_Email_Alert_8__c;            
            response.AlertsEmail9 = u.Contact.PC_Email_Alert_9__c;
            response.AlertsEmail10 = u.Contact.PC_Email_Alert_10__c;
            response.AlertsEmail11 = u.Contact.PC_Email_Alert_11__c;
            response.AlertsEmail12 = u.Contact.PC_Email_Alert_12__c;
			response.AlertsEmail13 = u.Contact.PC_Email_Alert_13__c;
            
			// Response Block for text alert
            response.AlertsText1 = u.Contact.PC_Text_Alert_1__c; 
            response.AlertsText2 = u.Contact.PC_Text_Alert_2__c;
            response.AlertsText3 = u.Contact.PC_Text_Alert_3__c;
            response.AlertsText4 = u.Contact.PC_Text_Alert_4__c;
            response.AlertsText5 = u.Contact.PC_Text_Alert_5__c;
            response.AlertsText6 = u.Contact.PC_Text_Alert_6__c;
            response.AlertsText7 = u.Contact.PC_Text_Alert_7__c;
            response.AlertsText8 = u.Contact.PC_Text_Alert_8__c;            
            response.AlertsText9 = u.Contact.PC_Text_Alert_9__c;
            response.AlertsText10 = u.Contact.PC_Text_Alert_10__c;
            response.AlertsText11 = u.Contact.PC_Text_Alert_11__c;
            response.AlertsText12 = u.Contact.PC_Text_Alert_12__c;
            
            response.role = u.Contact.Role__c; //Start added to get Selected value on role Dependent Picklist Value  By Amol Oct 20 US 9590
            response.MobileCountryCode= u.Contact.Mobile_Country_Code__c; // Added by Amit Amol to get login user contact's mobile country code
            response.PortalCountry= u.Portal_Country__c; // Added by Amit Amol to get login user portal country code
            response.isSuccess = true;
        }
        catch (Exception ex) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }
        
        return response;
    }
    
    @AuraEnabled
    public static TA_Country__c getSettings() {
        return GC_Utility.getCountrySettings();
    }
    
    /*@AuraEnabled
    public static String navigateToContactUs() {
        return GP_Properties__c.getInstance('PC_ContactSpptURL').Long_Value__c;
    }*/ // remove this since we can use relative path from the component instead.
    
    public class ResponseWrapper implements GC_Aattributeable {
        @AuraEnabled public Boolean isSuccess { get; set; }
        
        //@AuraEnabled public string navigateToContactUs { get; set; }
		//@AuraEnabled public string ContractAlerts { get; set; }
        @AuraEnabled public User user { get; set; }
        @AuraEnabled public string Email { get; set; }
        @AuraEnabled public string phone { get; set; }
        @AuraEnabled public boolean Unsubscribe { get; set; }
        @AuraEnabled public Boolean isDealerUser {get; set;}
        
        @AuraEnabled public string confirmEmail { get; set; }
        @AuraEnabled public string errorMessage { get; set; }
        
        @AuraEnabled public Boolean AlertsEmail1 { get; set; }
        @AuraEnabled public Boolean AlertsEmail2 { get; set; }
        @AuraEnabled public Boolean AlertsEmail3 { get; set; }
        @AuraEnabled public Boolean AlertsEmail4 { get; set; }
        @AuraEnabled public Boolean AlertsEmail5 { get; set; }
        @AuraEnabled public Boolean AlertsEmail6 { get; set; }
        @AuraEnabled public Boolean AlertsEmail7 { get; set; }
        @AuraEnabled public Boolean AlertsEmail8 { get; set; }
        @AuraEnabled public Boolean AlertsEmail9 { get; set; }
        @AuraEnabled public Boolean AlertsEmail10 { get; set; }
        @AuraEnabled public Boolean AlertsEmail11 { get; set; }
        @AuraEnabled public Boolean AlertsEmail12 { get; set; }     
        @AuraEnabled public Boolean AlertsEmail13 { get; set; }   
        
        @AuraEnabled public Boolean AlertsText1 { get; set; }
        @AuraEnabled public Boolean AlertsText2 { get; set; }
        @AuraEnabled public Boolean AlertsText3 { get; set; }
        @AuraEnabled public Boolean AlertsText4 { get; set; }
        @AuraEnabled public Boolean AlertsText5 { get; set; }
        @AuraEnabled public Boolean AlertsText6 { get; set; }
        @AuraEnabled public Boolean AlertsText7 { get; set; }
        @AuraEnabled public Boolean AlertsText8 { get; set; }
        @AuraEnabled public Boolean AlertsText9 { get; set; }
        @AuraEnabled public Boolean AlertsText10 { get; set; }
        @AuraEnabled public Boolean AlertsText11 { get; set; }
        @AuraEnabled public Boolean AlertsText12 { get; set; }  
        @AuraEnabled public Boolean AlertsText13 { get; set; } 
        
        @AuraEnabled public TA_Country__c countrySetting {get; set;}
        @AuraEnabled public Boolean isInternalUser{get;set;}
        
        @AuraEnabled public string role { get; set; } //Start added to get Selected value on role Dependent Picklist Value  By Amol Oct 20 US 9590
        @AuraEnabled public String MobileCountryCode { get; set; }    //Added by Amit Amol for Getting Mobile Country Code of login user from contact 26 OCT 2021
        @AuraEnabled public String PortalCountry { get; set; }    //Added by Amit Amol for Getting portal country of login user 26 OCT 2021
    }


    @AuraEnabled
    public static GC_Utility.DetailedResponse updateUserData(String jsonStr){
        jsonStr = string.escapeSingleQuotes(jsonStr);
        GC_Utility.DetailedResponse dResp = new GC_Utility.DetailedResponse();
        System.debug(jsonStr);
        
        try {
			TA_Country__c userCountryDetails = GC_Utility.getCountrySettings();
            system.debug('userCountryDetails'+ userCountryDetails);
            
            PreferencesObject result = (PreferencesObject)JSON.deserialize(jsonStr, PreferencesObject.class);
            System.debug('exampleJSON result: ' + result);
			
			Contact contact = [SELECT Id, PC_Email_Alert_4__c,PC_Email_Alert_9__c,Role__c FROM Contact WHERE id =: result.usrRec.ContactId WITH USER_MODE LIMIT 1];
            User usr  = result.usrRec;
            usr.Email = result.userEmail;
            usr.MobilePhone = result.userPhone;
			
            usr.AlertsEmail1__c  = result.AlertsEmail1;
            usr.AlertsEmail2__c  = result.AlertsEmail2;
            usr.AlertsEmail3__c  = result.AlertsEmail3;
            
            usr.AlertsEmail4__c  = contact.PC_Email_Alert_4__c; //#Digivay# #ALM2838# Need to sync User and Contact instead of using out-of-sync User value //result.AlertsEmail4;
            
            usr.AlertsEmail5__c  = result.AlertsEmail5;
            usr.AlertsEmail6__c  = result.AlertsEmail6;
            usr.AlertsEmail7__c  = result.AlertsEmail7;
            usr.AlertsEmail8__c  = result.AlertsEmail8;
            usr.AlertsEmail9__c  = contact.PC_Email_Alert_9__c;//#Digivay# #ALM2838# Need to sync User and Contact instead of using out-of-sync User value //result.AlertsEmail4;
            usr.AlertsEmail10__c = result.AlertsEmail10;
            usr.AlertsEmail11__c = result.AlertsEmail11;
            usr.AlertsEmail12__c = result.AlertsEmail12;
            usr.AlertsEmail13__c = result.AlertsEmail13;
            
            usr.AlertsText1__c  = result.AlertsText1;
            usr.AlertsText2__c  = result.AlertsText2;
            usr.AlertsText3__c  = result.AlertsText3;
            usr.AlertsText4__c  = result.AlertsText4;
            usr.AlertsText5__c  = result.AlertsText5;
            usr.AlertsText6__c  = result.AlertsText6;
            usr.AlertsText7__c  = result.AlertsText7;
            usr.AlertsText8__c  = result.AlertsText8;
            usr.AlertsText9__c  = result.AlertsText9;
            usr.AlertsText10__c = result.AlertsText10;
            usr.AlertsText11__c = result.AlertsText11;
            usr.AlertsText12__c = result.AlertsText12;
            // Using SYSTEM MODE to update user details since profiles dont have update access on User object.
            Database.SaveResult sr = Database.Update(usr,System.AccessLevel.SYSTEM_MODE);
            GC_CA_Utility.updateContactRole(result.usrRec.ContactId,result.role);//Start added to save role Dependent Picklist selected Value  By Amol Oct 20 US 9590

            system.debug('### sr '+sr);
            for(Database.Error e : sr.getErrors()){
                system.debug('### e '+e);
                dResp.message += e.getMessage();
            }
        } catch(Exception e) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }

        return dResp;
    }
    
  
    public with sharing class PreferencesObject {
        public User    usrRec;
        public String  userEmail;
        public String  userPhone;
        public Boolean AlertsEmail1;
        public Boolean AlertsEmail2;
        public Boolean AlertsEmail3;
        public Boolean AlertsEmail4;
        public Boolean AlertsEmail5;
        public Boolean AlertsEmail6;
        public Boolean AlertsEmail7;
        public Boolean AlertsEmail8;
        public Boolean AlertsEmail9;
        public Boolean AlertsEmail10;
        public Boolean AlertsEmail11;
        public Boolean AlertsEmail12;
        public Boolean AlertsEmail13;
        public Boolean AlertsText1;
        public Boolean AlertsText2;
        public Boolean AlertsText3;
        public Boolean AlertsText4;
        public Boolean AlertsText5;
        public Boolean AlertsText6;
        public Boolean AlertsText7;
        public Boolean AlertsText8;
        public Boolean AlertsText9;        
        public Boolean AlertsText10;
        public Boolean AlertsText11;
        public Boolean AlertsText12;
        
        public String role; //Start added to save role Dependent Picklist selected Value  By Amol Oct 20 US 9590
        
        public PreferencesObject(){}
    }
    
    @AuraEnabled
    public static UsrAcctTypesItem getAccountTypes(){
        UsrAcctTypesItem ati = new UsrAcctTypesItem();
        Integer commAcctCount = GC_Utility.getCommercialAccountCount();
        Integer retailAcctCount = GC_Utility.getRetailAccountCount();
        ati.hasCatCard = commAcctCount > 0 ? true : false;
        ati.hasContract = retailAcctCount > 0 ? true : false;
        return ati;
    }
    
    public class UsrAcctTypesItem{
        @AuraEnabled public Boolean hasContract;
        @AuraEnabled public Boolean hasCatCard;
        public UsrAcctTypesItem(){}
    }
    // Start o get dependent piclist value US- 9590
    @AuraEnabled
    public static Map<String, List<String>> getDependentPicklist() {
       return GC_CA_Utility.getDependentPicklistValues(Contact.Role__c);
    }
   @AuraEnabled
   public static Map<String, List<GC_CA_Utility.RolePick>> getDependentPicklistValues() {
       return GC_CA_Utility.getDependentPicklistLabelandValues(Contact.Role__c);
   }
}