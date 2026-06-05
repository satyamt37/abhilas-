/* This is the controller for GC_OCA_Detail Lighting component that provides a read-only view of 
the online credit application. The fields displayed are controlled by settings in 3 Custom Meta data types
which handle diffrent sections of the online application.
*/
public with sharing class GC_OCA_DetailController {
 
    public static final string ACCOUNT_NUMBER_MASKING_STRING = '******';
    public static final integer ACCOUNT_NUMBER_UNMASKED_STRING_LENGTH = 4;
    public static final integer SOCIAL_SECURITY_NUMBER_UNMASKED_STRING_LENGTH = 4;
    public static final string SOCIAL_SECURITY_NUMBER_MASKING_STRING = 'XXX-XX-';

 /************
    As per security review we have commented the following methods as not being used anywhere.  Oct 7, 2024. 
 
    @AuraEnabled
    public static VisibilityControlSettings getVisibilityControlSettings() {
        VisibilityControlSettings settings = new VisibilityControlSettings();
        settings.formSettings = GC_OnlineCreditAppController.getCreditApplicationSetting();
                        string businesstype;

        if(settings.formSettings.Display_Preliminary_Questions__c) {
            settings.prelimQuestionsSettings = GC_OnlineCreditAppController.getPrelimQuestionsSetting(settings.formSettings.Id);
        }
        if(settings.formSettings.Display_Business_Contact__c) {
            settings.businessContactSettings = GC_OnlineCreditAppController.getBusinessContactSetting(settings.formSettings.Id);
        }
        if(settings.formSettings.Display_Business_Background__c) {
            settings.businessBackgroundSettings = GC_OnlineCreditAppController.getBusinessBackgroundSetting(settings.formSettings.Id);
        }
        if(settings.formSettings.Display_Ownership__c) {
            settings.ownershipSettings = GC_OnlineCreditAppController.getOwnershipSetting(settings.formSettings.Id, businessType);
        }
        if(settings.formSettings.Display_References__c) {
            settings.referenceSettings = GC_OnlineCreditAppController.getReferencesSetting(settings.formSettings.Id);
        }
        if(settings.formSettings.Display_Sign_and_Submit__c) {
            settings.signSubmitSettings = GC_OnlineCreditAppController.getSignSubmitSetting();
        }

        return settings;
    }

    @AuraEnabled
    public static OCAInformationWrapper getApplication(string ocaSFDCId){
        OCAInformationWrapper wrapperResponse = new OCAInformationWrapper();

        wrapperResponse.oca = [
                Select Id, OwnerId, Name, Account__c, ACN__c,
                        Bankruptcy_Description__c, Credit_Amount__c, Federal_Tax_ID_Number__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c,
                        FIEL_Serial_Number__c,Number_of_Employees__c,Total_Net_Asset_Position__c,Total_Revenues_Turnover__c,Website__c,
                        Prior_Bankruptcy__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c,
                        //business contact attributes
                        Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
                        Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.Fax,
                        //account attributes
                        Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c, Account__r.OCA_Industry__c,
                        Account__r.State_Incorporated__c, Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
                        Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,
                        Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet,
                        Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                        Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c, 
                        Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name, Account__r.Customer_Classification__c,
                        // opportunity dealer fields
                        Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c,
                        Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
                        Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c

                FROM Online_Credit_Application__c
                WHERE Id = :ocaSFDCId
        ];

        wrapperResponse.ocaOwners = GC_OnlineCreditAppController.getOwnersByOCAId_Minimal(wrapperResponse.oca.Id);
        wrapperResponse.ocaBankReferences = GC_OnlineCreditAppController.getBankReferencesByOCAId(wrapperResponse.oca.Id);

        // Find the full name for the country code from the Account.Billing_Country_OCA__c, and then run it through the converter
        // to bypass the validation rule on Account.BillingCountry
        wrapperResponse.oca.Account__r.BillingCountry = GC_OnlineCreditAppController.unconvertBillingCountryForValidation(wrapperResponse.oca.Account__r.BillingCountry);
        wrapperResponse.oca.Account__r.ShippingCountry = GC_OnlineCreditAppController.unconvertBillingCountryForValidation(wrapperResponse.oca.Account__r.ShippingCountry);

        maskBankAccountNumbers(wrapperResponse.ocaBankReferences);
        return wrapperResponse;
    }


    public static void maskBankAccountNumbers(List<Online_Credit_Application_Bank_Reference__c> bankReferences){
        for(Online_Credit_Application_Bank_Reference__c bankRef : bankReferences){
            if(String.isNotBlank(bankRef.Account_Number__c)){
                bankRef.Account_Number__c = ACCOUNT_NUMBER_MASKING_STRING + bankRef.Account_Number__c.right(ACCOUNT_NUMBER_UNMASKED_STRING_LENGTH);
            }
        }
    }

**********/

    public class VisibilityControlSettings implements GC_Aattributeable{
        @AuraEnabled public GC_Credit_App_Setting__mdt formSettings {get;set;}
        @AuraEnabled public GC_Credit_App_Prelim_Questions_Setting__mdt prelimQuestionsSettings {get;set;}
        @AuraEnabled public GC_Credit_App_Business_Contact_Setting__mdt businessContactSettings {get;set;}
        @AuraEnabled public GC_Credit_App_Business_Bkgrd_Setting__mdt businessBackgroundSettings {get;set;}
        @AuraEnabled public GC_Credit_App_Ownership_Setting__mdt ownershipSettings {get;set;}
        @AuraEnabled public GC_Credit_App_References_Setting__mdt referenceSettings {get;set;}
        @AuraEnabled public GC_Credit_App_Sign_Submit_Setting__mdt signSubmitSettings {get;set;}
    }

    public class OCAInformationWrapper{
        @AuraEnabled
        public Online_Credit_Application__c oca {get;set;}

        @AuraEnabled
        public List<Online_Credit_Application_Owner__c> ocaOwners {get;set;}

        @AuraEnabled
        public List<Online_Credit_Application_Bank_Reference__c> ocaBankReferences {get;set;}
        public OCAInformationWrapper(){
            ocaOwners = new List<Online_Credit_Application_Owner__c>();
            ocaBankReferences = new List<Online_Credit_Application_Bank_Reference__c>();
        }
    }

}