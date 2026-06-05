public with sharing class gc_PhoneAndEmailSupportController {
    @AuraEnabled(cacheable=true) 
    public static List<Phonenumber> getPhoneNumbers(String currentPage) {
        system.debug('currentPage --> ' + currentPage);
        List<String> phoneFields = new List<String>{
            'GC_CA_Commercial_Account_Phone__c', 
            'GC_CAT_Credits_Support_Phone__c',
            'GC_CVA_Support_Phone__c'
        };
        List<Phonenumber> phoneNumbers = new List<Phonenumber>();
        //try grabbing country
        try{
            // get the settings for the current country			
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey; 
            system.debug('Phone Email support locale---->'+locale);
            String countryCode = GC_Utility.getCountryCode(locale);
			TA_Country__c userCountry = [SELECT GC_CA_Commercial_Account_Phone__c,GC_RR_Cat_Vantage_Support_Phone_Number__c,GC_OCA_Cat_Insurance__c,GC_CVA_Customer_Value_Agreement__c,GC_CVA_Support_Phone__c, GC_CAT_Credits_Support_Phone__c,GP_SupportPhone__c,GC_Ins_CAT_Insurance_Inquires__c  FROM TA_Country__c
                WHERE country_Code__c = :String.escapeSingleQuotes(countryCode) OR Name = :String.escapeSingleQuotes(countryCode) with User_Mode
                LIMIT 1];
            
			// get fields from breadcrumb
            GC_Breadcrumb_Navigation__mdt bcCurrentPage = [SELECT Community_Page__c, Contact_Numbers__c FROM GC_Breadcrumb_Navigation__mdt 
                WHERE Community_Page__c = :currentPage with User_Mode LIMIT 1];
            
            if(bcCurrentPage.Contact_Numbers__c != null) {
                phoneFields = bcCurrentPage.Contact_Numbers__c.split(';');
            system.debug('phoneFields --> ' + phoneFields);

             // get support numbers from country object
                for(String field : phoneFields) {
                    system.debug('phoneFields --> ' + field);
                    if(field == 'GC_CVA_Support_Phone__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GC_CVA_Support_Phone__c, Schema.TA_Country__c.fields.GC_CVA_Support_Phone__c.getDescribe().getLabel() + ':'));
                    } else if(field == 'GC_CA_Commercial_Account_Phone__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GC_CA_Commercial_Account_Phone__c, Schema.TA_Country__c.fields.GC_CA_Commercial_Account_Phone__c.getDescribe().getLabel() + ':'));
                    } else if(field == 'GC_CAT_Credits_Support_Phone__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GC_CAT_Credits_Support_Phone__c, Schema.TA_Country__c.fields.GC_CAT_Credits_Support_Phone__c.getDescribe().getLabel() + ':'));
                    } else if(field == 'GC_Ins_CAT_Insurance_Inquires__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GC_Ins_CAT_Insurance_Inquires__c, Schema.TA_Country__c.fields.GC_Ins_CAT_Insurance_Inquires__c.getDescribe().getLabel() + ':'));
                    }  else  if(field == 'GP_SupportPhone__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GP_SupportPhone__c,Label.GC_LeaseLoanInquiries));
                    } else  if(field == 'GC_CA_Commercial_Account_Phone__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GC_CA_Commercial_Account_Phone__c, Schema.TA_Country__c.fields.GC_CA_Commercial_Account_Phone__c.getDescribe().getLabel() + ':'));
                    }
                    else if(field == 'GC_CVA_Customer_Value_Agreement__c'){
                        if(countryCode == 'US'&& userCountry.GC_CVA_Customer_Value_Agreement__c != Null){
                            phonenumbers.add(new Phonenumber(userCountry.GC_CVA_Customer_Value_Agreement__c, Schema.TA_Country__c.fields.GC_CVA_Customer_Value_Agreement__c.getDescribe().getLabel() + ':'));
                        }
                    }
                    else if(field == 'GC_OCA_Cat_Insurance__c'){
                        if(countryCode == 'US' && userCountry.GC_OCA_Cat_Insurance__c != Null){
                            phonenumbers.add(new Phonenumber(userCountry.GC_OCA_Cat_Insurance__c, Schema.TA_Country__c.fields.GC_OCA_Cat_Insurance__c.getDescribe().getLabel() + ':'));
                        }
                    } 
                    else  if(field == 'GC_RR_Cat_Vantage_Support_Phone_Number__c'){
                        phonenumbers.add(new Phonenumber(userCountry.GC_RR_Cat_Vantage_Support_Phone_Number__c, Schema.TA_Country__c.fields.GC_RR_Cat_Vantage_Support_Phone_Number__c.getDescribe().getLabel() + ':'));
                    } 
                   
                }
            }
            else if(bcCurrentPage.Contact_Numbers__c == null){
                if(userCountry.GC_CA_Commercial_Account_Phone__c!=null)
                {
                    phonenumbers.add(new Phonenumber(userCountry.GC_CA_Commercial_Account_Phone__c, Schema.TA_Country__c.fields.GC_CA_Commercial_Account_Phone__c.getDescribe().getLabel() + ':'));
                }
                if(userCountry.GP_SupportPhone__c!=null)
                {
                    phonenumbers.add(new Phonenumber(userCountry.GP_SupportPhone__c,Label.GC_LeaseLoanInquiries));
                }
                if(userCountry.GC_CVA_Support_Phone__c!=null)
                {
                    phonenumbers.add(new Phonenumber(userCountry.GC_CVA_Support_Phone__c, Schema.TA_Country__c.fields.GC_CVA_Support_Phone__c.getDescribe().getLabel() + ':'));
                }
                if(userCountry.GC_CAT_Credits_Support_Phone__c!=null)
                {
                    phonenumbers.add(new Phonenumber(userCountry.GC_CAT_Credits_Support_Phone__c, Schema.TA_Country__c.fields.GC_CAT_Credits_Support_Phone__c.getDescribe().getLabel() + ':'));
                }
                
                if(userCountry.GC_Ins_CAT_Insurance_Inquires__c!=null)
                {
                    phonenumbers.add(new Phonenumber(userCountry.GC_Ins_CAT_Insurance_Inquires__c, Schema.TA_Country__c.fields.GC_Ins_CAT_Insurance_Inquires__c.getDescribe().getLabel() + ':'));
                }
                //US41756 Added Vantage support number
                 if(userCountry.GC_RR_Cat_Vantage_Support_Phone_Number__c!=null)
                {
                    phonenumbers.add(new Phonenumber(userCountry.GC_RR_Cat_Vantage_Support_Phone_Number__c, Schema.TA_Country__c.fields.GC_RR_Cat_Vantage_Support_Phone_Number__c.getDescribe().getLabel() + ':'));
                }
                    
           }
		}
		catch(Exception e){
			System.debug(e.getMessage());
			System.debug(e.getStackTraceString());
		}
        return phoneNumbers;
    }

    public class Phonenumber {
		@AuraEnabled
		public String phoneNumber { get; set; }

		@AuraEnabled
		public String displayLabel { get; set; }

		public Phonenumber(String phoneNumber, String displayLabel) {
			this.phoneNumber = phoneNumber;
			this.displayLabel = displayLabel;
		}
	}
    /**Us:76809 Starts */
    @AuraEnabled
    public static Boolean getCatCreditEmailVisiblity(){
        Boolean emailVisiblity=false;
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        try{
            TA_Country__c countryList=[Select Id,Name,Disable_CatCredit_emailUs_Link__c,Country_Code__c from TA_Country__c where Country_Code__c =: currentusercountry with User_Mode] ;
            if(countryList!= null)
            {
                emailVisiblity = countryList.Disable_CatCredit_emailUs_Link__c;
            }
            return emailVisiblity;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            // logError(e,'emailVisiblityError','');
            throw e;
        }
    }

    @AuraEnabled
    public static Boolean getCatCardEmailVisiblity(){
        Boolean emailVisiblity=false;
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        try{
            TA_Country__c countryList=[Select Id,Name,Disable_CatCard_emailUs_Link__c,Country_Code__c from TA_Country__c where Country_Code__c =: currentusercountry with User_Mode] ;
            if(countryList!= null)
            {
                emailVisiblity = countryList.Disable_CatCard_emailUs_Link__c;
            }
            return emailVisiblity;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            // logError(e,'emailVisiblityError','');
            throw e;
        }
        
    }
     /**Us:76809 Ends */
}