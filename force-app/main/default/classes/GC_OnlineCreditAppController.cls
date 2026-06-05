/**
 * @author  dbacher, salesforce.com
 * @date7/10/18
 * @group   
 *
 * @description
 * Summary:  Controller class for the Online Credit App pages
 * Test Class:   GC_OnlineCreditAppControllerTest
 *
 * @changes
 * ----------------------------------------------------------------------------
 * Date     Developer   Description
 * -----------------------------------------------------------------------------
 * 7/10/18  dbacher     US432 - add get settings functions
 * 9/12/18   saravs2     Adding Aus fields
 */

 public without sharing class GC_OnlineCreditAppController {

    public static final string OCA_STATUS_PRIMARY_APPLICATION = 'Primary Application';
    public static final string OCA_STATUS_PRELIMINARY_QUESTION = 'Preliminary Questions';
    public static final String SECTION_BUSINESS_BACKGROUND_NAME = 'GC_OCA_Business_Background';
    public static final string OCA_STATUS_WAITING_COAPPLICANTS = 'Waiting on Co-Applicants';
    public static final string OCA_STATUS_SUBMITTED = 'Submitted';
    public static final string OCA_STATUS_IN_REVIEW = 'In Review';
    public static final string OCA_STATUS_APPROVED = 'Approved';
    public static final string OCA_STATUS_APPROVED_CONDITIONS = 'Approved with Conditions';
    public static final string OCA_STATUS_DECLINED = 'Declined';
    public static final string OCA_STATUS_EXPIRED = 'Expired';
    public static final string OCA_STATUS_CANCELLED = 'Cancelled';
    public static final string OCA_STATUS_ABANDONED = 'AbANDoned';
    public static final string OCA_STATUS_DELETE = 'To be Deleted';
    public static final string OCA_STATUS_DOCUSIGN_PENDING = 'DocuSign Pending';
    public static final string OCA_STATUS_DOCUSIGN_Submitted = 'DocuSign Submitted';
    public static final string OCA_STATUS_DOCUSIGN_Completed = 'DocuSign Completed';
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_RETAIL = 'OCA Retail Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_DUAL = 'OCA Dual Record Type';
    public static final string[] DEALER_VIEW_OCA_STATUSES = new String[]{'Submitted','Approved','Declined'};
    public static final string US_Cat_Card_Queue = 'US Cat Card';
    private static final string RECORD_TYPE_NAME = 'Origination';
    private static final string CASE_TYPE = 'OCA Non-Standard Business Type';
    private static final string CASE_SUBJECT= 'OCA customer has a non-standard business type';
    private static final string CASE_DESCRIPTION = 'A customer in your country attempted to start an Online Credit Application, but was unable to move forward due to having a non-standard business type. Please contact them as soon as possible at the email address below to discuss their financing needs.';
    public static final string EIDCALL = 'EID Call';
    public static final String CatCard = 'CatCard';
    public static final String Dual = 'dual';
    public static final String Retail = 'Retail';
    public static final String CountryCode = 'CA';
    public static final String NONEFOUND = 'None found';
    public static final String CALLOUT_FAILED = 'Callout Failed';
    public static final String eIDFIRSTCALL = 'eID First Call';
    public static final String eIDSECONDCALL = 'eID Second Call';
    public static final String newOwner = 'Owner1';
    public static final String realPropreitator = 'Real Propreitator';
    public static final String resourceProvider = 'Resource Provider';
    public static final String relatedPartyType;
    public static final String Owner2 = 'Owner2';
    public static final String Owner3 = 'Owner3';
    public static final String Owner4 = 'Owner4';
    public static final string OCA_STATUS_OldOCA = 'Old OCA';

    public static final List<String> totalOwner = new List<String>{
        'Real Propreitator','Resource Provider','Owner2','Owner3','Owner4'
    };

    public static final List<String> ACTIVE_OCA_STATUS_VALUES = new List<String>{
            OCA_STATUS_PRIMARY_APPLICATION, OCA_STATUS_WAITING_COAPPLICANTS, OCA_STATUS_SUBMITTED, OCA_STATUS_IN_REVIEW,OCA_STATUS_DOCUSIGN_PENDING,OCA_STATUS_DOCUSIGN_Submitted,OCA_STATUS_DOCUSIGN_Completed
    };
    public static final List<String> INACTIVE_OCA_STATUS_VALUES = new List<String>{
            OCA_STATUS_APPROVED, OCA_STATUS_APPROVED_CONDITIONS, OCA_STATUS_DECLINED, OCA_STATUS_EXPIRED, OCA_STATUS_CANCELLED, OCA_STATUS_ABANDONED
    };
    public static final List<String> HIDDEN_OCA_STATUS_VALUES = new List<String>{
            OCA_STATUS_ABANDONED, OCA_STATUS_CANCELLED, OCA_STATUS_DELETE, OCA_STATUS_OldOCA
    };

    public static final List<String> HIDDEN_OCA_STATUS_VALUES_REDESIGN = new List<String>{
            // OCA_STATUS_PRIMARY_APPLICATION,OCA_STATUS_WAITING_COAPPLICANTS
            'Submitted','In Review','Approved with Conditions','Approved','Declined','Expired',
            'Abandoned','Cancelled','DocuSign Pending','DocuSign Submitted','DocuSign Completed',
            'Old OCA','Approved for Cat Commercial Account and Pended for Equipment', 'To be Deleted', 'Callout Failed'
    };


    public static final string DEFAULT_OPPORTUNITY_STAGENAME = 'Online Credit Application';
    public static final string DEFAULT_OPPORTUNITY_FORECAST = 'Omitted';
    public static final string DEFAULT_OPPORTUNITY_LEADSOURCE = 'Online Credit App';
    public static final String SECTION_BUSINESS_CONTACT_NAME = 'GC_OCA_Business_Contact';
    public static final String SECTION_OWNERSHIP_NAME = 'GC_OCA_Ownership';
    public static final String SECTION_REFERENCES_NAME = 'GC_OCA_References';
    public static final string SECTION_PRIMARY_NAME = 'GC_OCA_Primary_Applicant';   
    public static final string SECTION_COAPP_NAME = 'GC_OCA_CoApplicants';
    public static final string SECTION_MODEL_NAME = 'GC_OCA_Model';
    public static final String APPROVED = 'Approved';
    public static final String DECLINED = 'Declined';
  //  public static final String CatCard = 'CatCard';
    public static final string BRIDGER = 'Bridger';    

    private static final string OWNER_TYPE = 'Owner';
    private static final string PRINCIPAL_TYPE = 'Principal';    
    
    /**
    * @author  dbacher, salesforce.com
    * @date 7/10/18
    *
    * @description Get the general OCA settings
    * @param countryCode user's country
    *
    * @return GC_Credit_App_Setting__mdt, OCA settings for specific country
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date       Developer   Description
    * -----------------------------------------------------------------------------
    * 07/10/18   dbacher     Initial Creation (US432)
    * 10/25/18   dbacher     Custom Metadata Model Update
    */
    @AuraEnabled
    public static GC_Credit_App_Setting__mdt getCreditApplicationSetting(){
        Boolean isCatCard = GC_Utility.currentUser.Portal_Country__c =='US'||GC_Utility.currentUser.Portal_Country__c =='CA';
        
        GC_Credit_App_Setting__mdt setting = new GC_Credit_App_Setting__mdt();
        try {

            setting = [
                    SELECT Id, Label, Country_Code__c, DeveloperName,Available_Functionality__c,
                            Display_Business_Background__c, Display_Business_Contact__c,
                            Display_Ownership__c, Display_Preliminary_Questions__c,
                            Display_References__c, Display_Sign_and_Submit__c, Display_Review__c,
                            Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c,
                            Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c, Min_Credit_Limit_Value__c
                    FROM GC_Credit_App_Setting__mdt
                    WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c 
                    AND default__c = true
                    AND CatCard__c = :isCatCard
                    WITH USER_MODE LIMIT 1]; // user mode added (Security changes)

/*
            if(!isCatCard){
                setting = [
                    SELECT Id, Label, Country_Code__c, DeveloperName, 
                            Display_Business_Background__c, Display_Business_Contact__c,
                            Display_Ownership__c, Display_Preliminary_Questions__c,
                            Display_References__c, Display_Sign_and_Submit__c, Display_Review__c,
                            Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c,
                            Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c
                    FROM GC_Credit_App_Setting__mdt
                    WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c 
                    AND default__c = true
                    LIMIT 1
            ];
            } else {
                setting = [
                        SELECT Id, Label, Country_Code__c, DeveloperName, 
                                Display_Business_Background__c, Display_Business_Contact__c,
                                Display_Ownership__c, Display_Preliminary_Questions__c,
                                Display_References__c, Display_Sign_and_Submit__c, Display_Review__c,
                                Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c,
                                Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c
                        FROM GC_Credit_App_Setting__mdt
                        WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c 
                        AND default__c = true
                        AND CatCard__c = :isCatCard
                        LIMIT 1
                ];
            }     
*/      
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Setting__mdt failed ' + e);
        }
        // System.debug('==>getCreditApplicationSetting=' + setting);
        return setting;
    }
    
     /*   public class OCAWrapper{
        @AuraEnabled public string customerName {get; set;}
        @AuraEnabled public string ocaName {get; set;}
        @AuraEnabled public string status {get; set;}
        @AuraEnabled public Date submittedOn {get; set;}
         @AuraEnabled public string cssClassName{get;set;}
          @AuraEnabled public string ID{get;set;}

    }
    
    @AuraEnabled
    public static List<OCAWrapper> getApplicationsByDealerAccountId(){
        List<OCAWrapper> response = new List<OCAWrapper>();
        User loginUserObj=GC_Utility.currentUser;
        Id dealerAccountId=loginUserObj.AccountId;
        List<Online_Credit_Application__c> applications = [
            SELECT ID, owner.name, name,Status__c, OCA_Submitted_Date__c
            FROM Online_Credit_Application__c 
            WHERE status__c in :DEALER_VIEW_OCA_STATUSES
                 and Opportunity__r.ID <> null
               and isJointApp__c = true   
             and Dealer_Name__c = :dealerAccountId
              order by OCA_Submitted_Date__c  desc  NULLS LAST
              ];

        for(Online_Credit_Application__c app:applications){
            OCAWrapper record = new OCAWrapper();
              record.ID = app.ID; 
            record.customerName = app.owner.name;
            record.ocaName= app.name;
            record.status=app.Status__c;
            record.submittedOn=app.OCA_Submitted_Date__c;
            response.add(record);
            record.cssClassName=app.Status__c==APPROVED? 'rowGreen':(app.Status__c==DECLINED?'rowRed':'rowBlack');
        }
        
        return response;          
    }*/
    
    

  @AuraEnabled
    public static GC_Credit_App_Setting__mdt getCreditApplicationSettingByBusinessType(string businessType,boolean isCatCard){

        GC_Credit_App_Setting__mdt setting = new GC_Credit_App_Setting__mdt();
        try {
            // system.debug('business type = ' + businessType);
            // system.debug('isCatCard = ' + isCatCard);

            string strSOQL = 'SELECT ' + queryAllFields('GC_Credit_App_Setting__mdt');
            strSOQL  += ' FROM GC_Credit_App_Setting__mdt';
            strSOQL  += ' WHERE Country_Code__c = \'' +   String.escapeSingleQuotes(GC_Utility.currentUser.Portal_Country__c) + '\'';
            if (businessType!= '' && businessType!= null){
                strSOQL += ' and Business_Type__c =  \'' +   String.escapeSingleQuotes(businessType) + '\'';
            }else {
                strSOQL += ' and default__c = true';
            }
            if(isCatCard){
                strSOQL += ' and CatCard__c =' + isCatCard;
            }
            else
            {
                strSOQL += ' and OCA_Retail__c = true';
            }
            strSOQL += ' LIMIT 1';
            
            setting = database.query(strSOQL); // Need to revisit for security changes
            // system.debug('result setting = '+ setting);

            /*setting = [
                    SELECT Id, Label, Country_Code__c, DeveloperName, 
                            Display_Business_Background__c, Display_Business_Contact__c,
                            Display_Ownership__c, Display_Preliminary_Questions__c,
                            Display_References__c, Display_Sign_and_Submit__c, Display_Review__c,
                            Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c,
                            Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c
                    FROM GC_Credit_App_Setting__mdt
                    WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c and Business_Type__c =: businessType
                    LIMIT 1
            ];*/
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Setting__mdt failed ' + e);
        }
        return setting;
    }
    
    
    @AuraEnabled
    public static List<OCA_Preliminary_Questions_Business_Type__mdt> getOCABusinessTypeSettings(Boolean isCatCard){

        List<OCA_Preliminary_Questions_Business_Type__mdt> BusinessTypeSettings = new List<OCA_Preliminary_Questions_Business_Type__mdt> ();
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        // system.debug('countryCode 246'+CountryCode);
      //  try {
            BusinessTypeSettings = [
                    SELECT Id, Label, DeveloperName, Customer_Classification__c,Country_Code__c,
                            Is_Principal__c,Business_type_message__c, Order__c, Business_Type__c,
                            toLabel(Business_Type__c) BusinessTypeLabel
                    FROM OCA_Preliminary_Questions_Business_Type__mdt
                    WHERE Country_Code__c = :CountryCode  
                    AND Credit_App_Setting__r.CatCard__c= :isCatCard    
                    WITH USER_MODE ORDER BY Order__c //user mode added (Security changes) 
            ];
       // }
       // catch (Exception e) {
       //     System.debug('OCA_Preliminary_Questions_Business_Type__mdt failed ' + e);
       // }
       // system.debug('BusinessTypeSettings 261'+BusinessTypeSettings);
        return BusinessTypeSettings;
    }
    
    //switch default homepage back to home
    @AuraEnabled
    public static string resetUser(){
        String result = 'success';
        try{
            Id userid = UserInfo.getUserId();
            list<user> currentUser = [select id, MCF_Home__c from User where id =: userid WITH SECURITY_ENFORCED 
            limit 1];
            if  (currentUser.size()>0 && currentUser[0].MCF_Home__c != 'Home'){                
                if(Schema.sObjectType.User.fields.MCF_Home__c.isAccessible()){
                    currentUser[0].MCF_Home__c = 'Home';
                }
                // Checkmarx changes for US21809 -- START
                if(Schema.sObjectType.User.isUpdateable()){
                    SObjectAccessDecision securityDecisionUserUpdate = Security.stripInaccessible(AccessType.UPDATABLE, currentUser);
                    update securityDecisionUserUpdate.getRecords();
                    //Confirm Before and After results are the same
                    // System.debug('Before Security Strip');
                    // System.debug(currentUser);
                    // System.debug('After Security Strip');
                    // System.debug(securityDecisionUserUpdate.getRecords());
                }
                // Checkmarx changes for US21809 -- END
                //update currentUser;
                               
            }
            
        }catch (Exception e){
            return e.getMessage();
        }
        return result;
        
    }
    
    @AuraEnabled
    public static GC_Credit_App_Prelim_Questions_Setting__mdt getPrelimQuestionsSetting(Id creditAppSettingId) {

        creditAppSettingId = String.escapeSingleQuotes(creditAppSettingId);
        GC_Credit_App_Prelim_Questions_Setting__mdt setting = new GC_Credit_App_Prelim_Questions_Setting__mdt();
        try{
           //Not adding USER_MODE on metadata
           string strSOQL = 'SELECT ' + queryAllFields('GC_Credit_App_Prelim_Questions_Setting__mdt');
            strSOQL  += ', Credit_App_Setting__r.Country_Code__c';
            strSOQL  += ' FROM GC_Credit_App_Prelim_Questions_Setting__mdt';
            strSOQL  += ' WHERE Credit_App_Setting__c = :creditAppSettingId ';
            
            setting = database.query(strSOQL); //False Positive*/
            
                      
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Prelim_Questions_Setting__mdt failed ' + e);
        }
        return setting;
    }

    @AuraEnabled
    public static Credit_App_Co_Applicant_Setting__mdt getCoApplicantSetting(Id creditAppSettingId) {

        creditAppSettingId = String.escapeSingleQuotes(creditAppSettingId);
        Credit_App_Co_Applicant_Setting__mdt setting = new Credit_App_Co_Applicant_Setting__mdt();
        try{
           //Not adding USER_MODE on metadata
            string strSOQL = 'SELECT ' + queryAllFields('Credit_App_Co_Applicant_Setting__mdt');
            strSOQL  += ' FROM Credit_App_Co_Applicant_Setting__mdt';
            strSOQL  += ' WHERE Credit_App_Setting__c = :creditAppSettingId'; 
            
            setting = database.query(strSOQL); ////False Positive 
                                
        }
        catch (Exception e) {
            // System.debug('Credit_App_Co_Applicant_Setting__mdt failed ' + e);
        }
        return setting;
    }

    @AuraEnabled
    public static List<Credit_App_Model_Setting__mdt> getOCAModelSettings(){
        List<Credit_App_Model_Setting__mdt> ModelSettings = new List<Credit_App_Model_Setting__mdt> ();
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        try {
            ModelSettings = [
                    SELECT Id, DeveloperName, toLabel(Product_Family__c) productFamilyLabel,Product_Family__c,Financial_Disclosure_Checkbox__c
                    FROM Credit_App_Model_Setting__mdt
                    WHERE Country_Code__c = :CountryCode WITH USER_MODE order by DeveloperName
            ];
            ModelSettings = GC_OnlineCreditAppController.sortModelFamilyByLabel(ModelSettings);
        }
        catch (Exception e) {
            // System.debug('Credit_App_Model_Setting__mdt failed ' + e);
        }
        return ModelSettings;
    }

    public static list<Credit_App_Model_Setting__mdt> sortModelFamilyByLabel(list<Credit_App_Model_Setting__mdt> familyList) {
        
        list<Credit_App_Model_Setting__mdt> result = familyList;
        Integer n = familyList.size();
        Credit_App_Model_Setting__mdt temp = new Credit_App_Model_Setting__mdt();                   
        
        for (Integer i = 0; i < n; i++) {
            for (Integer j = 1; j < (n-i); j++) {                    
                if ((String)result[j-1].get('productFamilyLabel') > (String)result[j].get('productFamilyLabel')) {   
                     temp = result[j-1];
                     result[j-1] = result[j];
                     result[j] = temp;
                }            
            }
        }

        return result;



    }  

    @AuraEnabled
    public static Credit_App_Model_Price_Setting__mdt getOCAPriceSettings(){
        Credit_App_Model_Price_Setting__mdt priceSettings = new Credit_App_Model_Price_Setting__mdt ();
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        try {
               //Not adding USER_MODE on metadata
            string strSOQL = 'SELECT ' + queryAllFields('Credit_App_Model_Price_Setting__mdt');
            strSOQL  += ' FROM Credit_App_Model_Price_Setting__mdt';
            strSOQL  += ' WHERE country_code__c = :CountryCode';
            
            priceSettings = database.query(strSOQL); ////False Positive 
            
                     
        }
        catch (Exception e) {
            // System.debug('Credit_App_Model_Price_Setting__mdt failed ' + e);
        }
        
        return priceSettings;
    }
    
    @AuraEnabled 
    public static modelSettingWrapper getModelSettings (){
        modelSettingWrapper result = new modelSettingWrapper();
        result.familyList = getOCAModelSettings();
        result.priceSetting = getOCAPriceSettings();
        return result;
    }
    
    public class modelSettingWrapper {
        @AuraEnabled public List<Credit_App_Model_Setting__mdt> familyList {get;set;}
        @AuraEnabled public Credit_App_Model_Price_Setting__mdt priceSetting {get; set;}
    }
    
    @AuraEnabled
    public static List<Product2> getOCAModelList(String family){
        // system.debug('you have hit the server');
        List<Product2> modelList = new List<Product2> ();
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        // User mode cannot be added as it will impact product display at MCF 6/6/2024
        try {
            modelList = [
                    SELECT Id, name, VMT_Asset_Id__c
                    FROM product2
                    WHERE family = :family and VMT_Asset_Id__c != null and isActive = true WITH SYSTEM_MODE order by name
            ]; //added SYTEM_MODE for 60648
        }
        catch (Exception e) {
            // System.debug('Credit_App_Model_Setting__mdt failed ' + e);
        }
        return modelList;
    }
    
    @AuraEnabled
    public static Credit_App_Primary_Applicant_Setting__mdt getPrimaryApplicantSettings(Id creditAppSettingId){

        creditAppSettingId = String.escapeSingleQuotes(creditAppSettingId);
        Credit_App_Primary_Applicant_Setting__mdt setting = new Credit_App_Primary_Applicant_Setting__mdt ();
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        try {
             //Not adding USER_MODE on metadata
            string strSOQL = 'SELECT ' + queryAllFields('Credit_App_Primary_Applicant_Setting__mdt');
            strSOQL  += ' FROM Credit_App_Primary_Applicant_Setting__mdt ';
            strSOQL  += ' WHERE Credit_App_Setting__c = :creditAppSettingId';
            
            setting = database.query(strSOQL); //False Positive
            
            
        }
        catch (Exception e) {
            // System.debug('Credit_App_Primary_Applicant_Setting__mdt failed ' + e);
        }
        return setting;
    }
    
    @AuraEnabled
    public static GC_Credit_App_Business_Contact_Setting__mdt getBusinessContactSetting(Id creditAppSettingId) {

        creditAppSettingId = String.escapeSingleQuotes(creditAppSettingId);
        GC_Credit_App_Business_Contact_Setting__mdt setting = new GC_Credit_App_Business_Contact_Setting__mdt();
        try{
            setting =setting = [
                SELECT Id, Label, DeveloperName, Credit_App_Setting__c,
                        Display_Business_Billing_Addr_Section__c, Display_Business_Physical_Addr_Section__c,
                        Display_Primary_Business_Contact_Section__c, 
                        Billing_Address_Display__c, Billing_Address_Required__c,
                        Billing_City_Display__c, Billing_City_Required__c,
                        Billing_Country_Display__c, Billing_Country_Required__c,
                        Billing_County_Display__c, Billing_State_Province_Display__c, Billing_State_Province_Required__c,
                        Billing_Zip_Postal_Code_Display__c, Billing_Zip_Postal_Code_Required__c,
                        Physical_Address_Display__c, Physical_Address_Required__c,
                        Physical_City_Display__c, Physical_City_Required__c,
                        Physical_Country_Display__c, Physical_Country_Required__c,
                        Physical_County_Display__c, Physical_State_Province_Display__c, Physical_State_Province_Required__c,
                        Physical_Zip_Postal_Code_Display__c, Physical_Zip_Postal_Code_Required__c,
                        Primary_Contact_Email_Display__c, Primary_Contact_Email_Required__c,
                        Primary_Contact_Fax_Display__c, Primary_Contact_Fax_Required__c,House_Number_Internal_required__c,House_Number_External_required__c,Neighborhood_required__c,
                        Billing_House_Number_External__c,Billing_House_Number_Internal__c,Billing_Neighborhood__c,Billing_Neighborhood_required__c,
                        Billing_House_Number_Internal_required__c,Billing_House_Number_External_required__c,
                        Primary_Contact_First_Name_Display__c, Primary_Contact_First_Name_Required__c,
                        Primary_Contact_Last_Name_Display__c, Primary_Contact_Last_Name_Required__c,Primary_Contact_Second_Last_Name_Display__c,
                        Primary_Contact_Second_LastName_Required__c,Display_House_Number_External__c,Display_Neighborhood__c,
                        Primary_Contact_Phone_Display__c, Primary_Contact_Phone_Required__c,Display_House_Number_Internal__c,
                        Primary_Contact_Title_Display__c, Primary_Contact_Title_Required__c,Display_Final_Disclosure_Note__c,Hide_Buttons__c
                FROM GC_Credit_App_Business_Contact_Setting__mdt
                WHERE Credit_App_Setting__c = :creditAppSettingId
        ];
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Business_Contact_Setting__mdt failed ' + e);
        }
        
        return setting;
    }

    @AuraEnabled
    public static GC_Credit_App_Business_Bkgrd_Setting__mdt getBusinessBackgroundSetting(Id creditAppSettingId) {
        creditAppSettingId = String.escapeSingleQuotes(creditAppSettingId);
        GC_Credit_App_Business_Bkgrd_Setting__mdt setting = new GC_Credit_App_Business_Bkgrd_Setting__mdt();
        try{
            //Not adding USER_MODE on metadata
            string strSOQL = 'SELECT ' + queryAllFields('GC_Credit_App_Business_Bkgrd_Setting__mdt');
            strSOQL  += ' FROM GC_Credit_App_Business_Bkgrd_Setting__mdt';
            strSOQL  += ' WHERE Credit_App_Setting__c = :creditAppSettingId'; 
            
            setting = database.query(strSOQL); //False Positive 
            
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Business_Bkgrd_Setting__mdt failed ' + e);
        }
        return setting;
    }
 @AuraEnabled
    public static GC_Credit_App_Ownership_Setting__mdt getOwnershipSetting(Id creditAppSettingId, String businessType) {
    
          User currentUser = [
                SELECT Id, ContactId, Contact.Account.RecordType.Name,
                        Contact.AccountId,Contact.Account.Customer_Classification__c FROM User
                WHERE Id = :Userinfo.getUserId() WITH SECURITY_ENFORCED
        ];
                  // system.debug('*****currentUser ID ****' +currentUser);
                                    // system.debug('*****Contact.Account.Customer_Classification__c ****' +currentUser.Contact.Account.Customer_Classification__c);


        if(businessType == null){
        businessType = currentUser.Contact.Account.Customer_Classification__c;
                        // system.debug('*****businessType ****' +businessType);

        }

        // system.debug('*****Account ID ****' + currentUser.Contact.AccountId);

        if (creditAppSettingId == null) {
            GC_Credit_App_Setting__mdt creditApplicationSetting = getCreditApplicationSetting();
            creditAppSettingId = creditApplicationSetting.Id;
        }

    // system.debug (businessType + 'businessType');
    // system.debug (creditAppSettingId+ 'creditAppSettingId');
        
        GC_Credit_App_Ownership_Setting__mdt setting = new GC_Credit_App_Ownership_Setting__mdt();
        try{
            setting = [
                    SELECT Id, Label, DeveloperName, Credit_App_Setting__c,
                            Display_Add_an_Owner_Section__c, Display_Are_You_an_Owner_Section__c, Display_Owner_Section__c,
                            Owner_Address_Display__c, Owner_Address_Required__c,
                            Owner_Annual_Income_Display__c, Owner_Annual_Income_Required__c,Owner_Country_Of_Birth_Display__c,Owner_Country_Of_Birth_Required__c,
                            Owner_City_Display__c, Owner_City_Required__c,Owner_CURP_ID_Display__c,
                            Owner_Date_of_Birth_Display__c, Owner_Date_of_Birth_Required__c,Owner_CURP_ID_Required__c,
                            Owner_Drivers_Licence_Number_Display__c, Owner_Drivers_Licence_Number_Required__c,
                            Owner_Drivers_License_State_Display__c, Owner_Drivers_License_State_Required__c,
                            Owner_Email_Address_Display__c, Owner_Email_Address_Required__c,Owner_Gender_Display__c,Owner_Home_Owner_Display__c,Owner_Home_Owner_Required__c,
                            Owner_First_Name_Display__c, Owner_First_Name_Required__c,
                            Owner_Last_Name_Display__c, Owner_Last_Name_Required__c,GC_Business_Type_Select__c,
                            Owner_Net_Worth_Display__c, Owner_Net_Worth_Required__c,Owner_Mortgage_Display__c,Owner_Mortgage_Required__c,Owner_Nationality_Display__c,Owner_Nationality_Required__c,
                            Owner_of_Ownership_Display__c, Owner_of_Ownership_Required__c,Owner_Position_of_occupation_Display__c,Owner_Position_of_occupation_Required__c,Owner_Previous_address_City__c,
                            Owner_Phone_Number_Display__c, Owner_Phone_Number_Required__c,Owner_Previous_address_Country__c,Owner_Previous_address_PostalCode__c,Owner_Previous_address_State__c,
                            Owner_Social_Security_Number_Display__c, Owner_Social_Security_Number_Required__c,Owner_Previous_address_Street__c,Owner_Previous_Home_address_display__c,
                            Owner_State_Province_Display__c, Owner_State_Province_Required__c,Owner_Previous_Home_address_Required__c,Owner_Property_Value_Display__c,Owner_Property_Value_Required__c,
                            Owner_Total_Net_Liabilities_Display__c, Owner_Total_Net_Liabilities_Required__c,Owner_Second_Last_Name_Display__c,Owner_Second_Last_Name_Required__c,
                            Owner_Total_Net_Personal_Assets_Display__c, Owner_Total_Net_Personal_Assets_Required__c,Owner_State_Of_Birth_Display__c,Owner_State_Of_Birth_Required__c,
                            Owner_Zip_Postal_Code_Display__c, Owner_Zip_Postal_Code_Required__c, Owner_Years_as_Owner_Display__c
                    FROM GC_Credit_App_Ownership_Setting__mdt
                    WHERE GC_Business_Type_Select__c = :businessType and Credit_App_Setting__c = :creditAppSettingId WITH USER_MODE  //user mode added (Security changes)
            ];
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Ownership_Setting__mdt failed ' + e);
        }
        return setting;
    }

    @AuraEnabled
    public static GC_Credit_App_References_Setting__mdt getReferencesSetting(Id creditAppSettingId) {
        GC_Credit_App_References_Setting__mdt setting = new GC_Credit_App_References_Setting__mdt();
        try{
            setting = [
                    SELECT Id, Label, DeveloperName, Credit_App_Setting__c,
                            Display_Primary_Bank_Deposit_Section__c, Display_Prm_Bank_Credit_Facility_Section__c,
                            Primary_Bank_Credit_Account_Display__c, Primary_Bank_Credit_Account_Required__c,
                            Primary_Bank_Credit_Avg_Bal_Display__c, Primary_Bank_Credit_Avg_Bal_Required__c,
                            Primary_Bank_Credit_Contact_Display__c, Primary_Bank_Credit_Contact_Required__c,
                            Primary_Bank_Credit_Info_Display__c, Primary_Bank_Credit_Info_Required__c,
                            Primary_Bank_Credit_Phone_Display__c, Primary_Bank_Credit_Phone_Required__c,
                            Primary_Bank_Deposit_Account_Display__c, Primary_Bank_Deposit_Account_Required__c,
                            Primary_Bank_Deposit_Avg_Bal_Display__c, Primary_Bank_Deposit_Avg_Bal_Required__c,
                            Primary_Bank_Deposit_Contact_Display__c, Primary_Bank_Deposit_Contact_Required__c,
                            Primary_Bank_Deposit_Info_Display__c, Primary_Bank_Deposit_Info_Required__c,
                            Primary_Bank_Deposit_Phone_Display__c, Primary_Bank_Deposit_Phone_Required__c,Second_Last_Name_Display__c,Second_Last_Name_Required__c
                    FROM GC_Credit_App_References_Setting__mdt
                    WHERE Credit_App_Setting__c = :creditAppSettingId WITH USER_MODE  //user mode added (Security changes)
            ];
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_References_Setting__mdt failed ' + e);
        }
        return setting;
    }

    @AuraEnabled
    public static GC_Credit_App_Sign_Submit_Setting__mdt getSignSubmitSetting() {
        GC_Credit_App_Sign_Submit_Setting__mdt setting = new GC_Credit_App_Sign_Submit_Setting__mdt();
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        try{
            setting = [
                SELECT Id, Label, DeveloperName, Credit_App_Setting__c,FIEL_Serial_Number_Display__c,I_agree_checkbox_display__c,I_agree_checkbox_required__c,I_agree_to_share_my_basic_app__c, I_agree_to_share_my_basic_app_required__c, FIEL_Serial_Number_Required__c,I_agree_checkbox_part1_MX__c,I_agree_checkbox_part3_MX__c,I_agree_checkbox_part4_MX__c,
                    sign_name_to_submit_display__c,Display_Translation_Tabs__c,Locale__c,Financial_Disclosure__c, sign_name_to_submit_required__c, Display_Joint_App__c, Joint_App_Required__c,GC_OCA_Financial_Disclosure_California__c,GC_OCA_Financial_Disclosure_NewYork__c,I_agree_checkbox_part2_MX__c,I_agree_checkbox_part5_MX__c,Marketing_Authorization__c,
                    User_acting_own_name_required__c,Display_user_acting_in_own_name__c,Display_Politically_Exposed__c,Politically_exposed_required__c,Display_have_one_or_more_credit__c,Have_one_or_more_credit_required__c,Last_four_digits_required__c,Third_party_name_required__c,Display_Mortage_Loan__c,Mortage_loan_required__c,Auto_loan_required__c,Display_Auto_Loan__c
                    FROM GC_Credit_App_Sign_Submit_Setting__mdt
                    WHERE Country_Code__c = :CountryCode WITH USER_MODE //user mode added (Security changes)
            ];
        }
        catch (Exception e) {
            // System.debug('GC_Credit_App_Sign_Submit_Setting__mdt failed ' + e);
        }
        return setting;
    }
    
    @AuraEnabled // Modified by SM to add catCard check
    public static ReviewWrapper getReviewSetting (Id creditAppSettingId, string businessType, boolean isCatCard ){

        ReviewWrapper result = new ReviewWrapper();
        result.backgroundSetting = getBusinessBackgroundSetting(creditAppSettingId);
        result.contactSetting = getBusinessContactSetting(creditAppSettingId);
        result.coApplicantSetting = getCoApplicantSetting(creditAppSettingId);
        result.prelimSetting = getPrelimQuestionsSetting(creditAppSettingId);
        result.primeApplicantSetting = getPrimaryApplicantSettings(creditAppSettingId);
        result.appSetting = getCreditApplicationSettingByBusinessType(businessType,isCatCard);
        result.modelSetting = getOCAPriceSettings();
        return result;
    }
    
    public class ReviewWrapper{
        @AuraEnabled public GC_Credit_App_Business_Bkgrd_Setting__mdt backgroundSetting {get; set;}
        @AuraEnabled public GC_Credit_App_Business_Contact_Setting__mdt contactSetting {get; set;}
        @AuraEnabled public Credit_App_Co_Applicant_Setting__mdt coApplicantSetting {get; set;}
        @AuraEnabled public GC_Credit_App_Prelim_Questions_Setting__mdt prelimSetting {get; set;}
        @AuraEnabled public Credit_App_Primary_Applicant_Setting__mdt primeApplicantSetting {get; set;}
        @AuraEnabled public GC_Credit_App_Setting__mdt appSetting {get; set;}
        @AuraEnabled public Credit_App_Model_Price_Setting__mdt modelSetting {get; set;}
    }
     
    // Added by Santoshi to query status to display the confirmation message.
    @AuraEnabled
     public static GC_OCA_DetailController.OCAInformationWrapper getApplicationConfirmation() {
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        User currentUser = GetUserByID(Userinfo.getUserId());
        //system.debug('current user= ' + currentUser + 'ContactID='+ currentUser.ContactId);
        List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
        if (currentUser.ContactId != null && currentUser.Contact.AccountId != null) {
            // system.debug('querying currentocaData');

            List<Online_Credit_Application__c> currentocaData = [
                    SELECT Id, OwnerId, Name, Account__c, Retail_Account__c, ACN__c,
                          // Work_on_Hand_Amount__c,Work_On_Hand_Information__c,
                          //  Bankruptcy_Description__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c, Federal_Tax_ID_Number__c, Current_Work_on_Hand__c,Ca_Id_Initiated__c,
                            Additional_Authorized_User_Name_2__c,Credit_Amount__c,Auto_Decision_Approval_Amount__c, Mexico_Business_type__c,
                      //  FIEL_Serial_Number__c,Number_of_Employees__c,Total_Net_Asset_Position__c,Total_Revenues_Turnover__c,Website__c,Are_you_the_rewards_contact__c, Prior_Bankruptcy__c,
                             Status__c, 
                             //Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, Owner_Type__c,Fiscal_Code__c,Years_of_Experience__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
                            isJointApp__c, Dealer_Name__c, Dealer_Salesperson__c, Dealer_Name__r.Name, Are_you_oca_owner__c,Years_as_owner_of_the_business__c,Financial_Disclosure_label__c,User_acting_in_own_name__c,
                           // Business_Type__c, toLabel(Business_Type__c) businessTypeLabel, Product_Family__c, toLabel(product_family__c) familyLabel,Clear_ID_eID_Number__c,Mexico_Business_type__c,Third_Party_Name__c,Mortgage_Loan__c,
                           // Product_Price__c, CurrencyIsoCode, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel, Marketing_Authorization__c,
                            Application_ID__c,Callouts_Completed__c,ID_Check_Complete__c, Application_Method__c,
                            Screening__c,Screening_Primary_Contact__c,Auto_Decision__c,Retail_Status__c,Retail_Registry_ID__c,OCA_Locale__c,
                            //Account__r.Registry_ID__c,Financial_Disclosure__c,CA_BillingState__c,Cat_Card_Promo_Code__c,
                            Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,
                            //business contact attributes //san add
                         /*   Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
                            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
                            Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.Mobile_Country_Code__c,Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,
                            Business_Contact__r.MailingPostalCode,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c, */
                            //account attributes
                          /*  Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
                            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
                            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,
                            Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet,
                            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,
                            Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name, Account__r.DCN__c,
                            Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c, */
                            // opportunity dealer fields
                            /*Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c,
                            Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
                            Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c,*/ 
                           // OCA_Saved_State_Index_Number__c, last_saved_step__c,
                           // Equipment_Model__c, product__c, product__r.Name, Machine_Operator__c,
                            RecordType.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Business_Phone__c,Invoice_Requested__c, Business_Phone_Country_Code__c,
                            Additional_Authorized_User_Name__c, Conditional_Approval_Accepted__c
                    FROM Online_Credit_Application__c
                    WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset)
                     AND Business_Contact__c = :currentUser.ContactId
                    AND (Status__c in:ACTIVE_OCA_STATUS_VALUES Or Status__c = :OCA_STATUS_APPROVED) WITH USER_MODE
                    ORDER BY createddate Desc
                    LIMIT 1
            ];
            if(!currentocaData.isEmpty()){
                responseWrapper.oca = currentocaData[0];
                responseWrapper.ocaOwners = getOwnersByOCAId(responseWrapper.oca.Id);
            }

            // system.debug('currentocaData=== ' + currentocaData);
    }
    return responseWrapper;
}

 //Added by Navneet for Dual Design
 @AuraEnabled
 public static Boolean getDualDesignDetails() {
     TA_Country__c taCountry = getCountrySettingvalue();
     GC_OCA_DetailController.OCAInformationWrapper responseWrapper = getApplicationConfirmation();
     // system.debug('responseWrapper.oca.Dealer_Name__c :' + responseWrapper.oca.Dealer_Name__c );
     Account userAccount = [Select id, Name,Country__c,Enrolled_in_Pilot_Program__c from Account where Id =:responseWrapper.oca.Dealer_Name__c WITH SYSTEM_MODE]; //Added SYTEM_MODE for 60648
     //system.debug('userAccount.Enrolled_in_Pilot_Program__c :' + userAccount.Enrolled_in_Pilot_Program__c + 'taCountry.Enable_Dual_Design__c:' +taCountry.Enable_Dual_Design__c);
     //user mode removed as it not redirecting to dual confirmation page
     if(userAccount.Enrolled_in_Pilot_Program__c && taCountry.Enable_Dual_Design__c){
     return true;
     }else{
      return false;
     }
 }

// Added by Ashwini to query status to display confirmation message for paper app.
@AuraEnabled
public static GC_OCA_DetailController.OCAInformationWrapper getApplicationConfirmationForPaperApp(String ocaId) {
    GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
    // User currentUser = GetUserByID(Userinfo.getUserId());
    // system.debug('current user= ' + currentUser + 'ContactID='+ currentUser.ContactId);
    // List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
    // if (currentUser.ContactId != null && currentUser.Contact.AccountId != null) {
        List<Online_Credit_Application__c> currentocaData = [
                SELECT Id, OwnerId, Name, Account__c, Retail_Account__c, ACN__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c,Financial_Disclosure_label__c,Mexico_Business_type__c,
                        Bankruptcy_Description__c,Additional_Authorized_User_Name_2__c,Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Current_Work_on_Hand__c,Ca_Id_Initiated__c,
                        Total_Revenues_Turnover__c,Prior_Bankruptcy__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, Owner_Type__c,Third_Party_Name__c,Mortgage_Loan__c,
                        isJointApp__c, Dealer_Name__c, Dealer_Salesperson__c, Dealer_Name__r.Name, Are_you_oca_owner__c,Years_as_owner_of_the_business__c,Fiscal_Code__c,Years_of_Experience__c,
                        Business_Type__c, toLabel(Business_Type__c) businessTypeLabel, Product_Family__c, toLabel(product_family__c) familyLabel,Clear_ID_eID_Number__c,Application_Method__c,
                        Product_Price__c, CurrencyIsoCode, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,Application_ID__c,Callouts_Completed__c,ID_Check_Complete__c, Marketing_Authorization__c,
                        Screening__c,Auto_Decision__c,Retail_Registry_ID__c,OCA_Locale__c,Account__r.Registry_ID__c,Financial_Disclosure__c,CA_BillingState__c,Cat_Card_Promo_Code__c,
                        APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c,Are_you_the_rewards_contact__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c,
                        //business contact attributes //san add
                        Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,
                        Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
                        Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,
                        Business_Contact__r.MailingPostalCode,Business_Contact__r.Mobile_Country_Code__c,
                        //account attributes
                        Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
                        Account__r.State_Incorporated__c, Account__r.ShippingCountry, Account__r.ShippingStreet,Account__r.Account_AR_Address__c,
                        Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.DCN__c,
                        Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet,
                        Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                        Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,
                        Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,
                        Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
                        // opportunity dealer fields
                        Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c,
                        Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
                        Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c, OCA_Saved_State_Index_Number__c, last_saved_step__c,
                        Equipment_Model__c, product__c, product__r.Name, Machine_Operator__c,
                        RecordType.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Business_Phone__c,Invoice_Requested__c, Business_Phone_Country_Code__c,
                        Additional_Authorized_User_Name__c
                FROM Online_Credit_Application__c
                // WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset)
                WHERE Id =: ocaId WITH USER_MODE

        ];
        if(!currentocaData.isEmpty()){
            responseWrapper.oca = currentocaData[0];
            responseWrapper.ocaOwners = getOwnersByOCAId(responseWrapper.oca.Id);
        }

        // system.debug('currentocaData= ' + currentocaData);
 
//}
return responseWrapper;
}
@AuraEnabled
public static GC_OCA_DetailController.OCAInformationWrapper getApplications(String recTypeName) {
    GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
    TA_Country__c taCountry = getCountrySettingvalue();
    // system.debug('taCountry= ' + taCountry.Enable_Dual_Design__c);

    if(recTypeName != 'dual' && taCountry.Enable_Dual_Design__c == false){ 
        // This will handle both retail and catcard so existing code will work.
        // Added by SM 11/20/2023
        if(recTypeName == 'catcard') {
            responseWrapper = getApplication(true);
        } else {
            responseWrapper = getApplication(false);
        }
    }  else {
        responseWrapper =  getApplicationRecord(recTypeName);

    }
    return responseWrapper;
}
// Added by SM 11/17/2023 to make a generic and modular method to retrieve OCA on page initialization for any use case.
@AuraEnabled
public static GC_OCA_DetailController.OCAInformationWrapper getApplicationRecord(String recTypeName) {
    GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
    User currentUser = GetUserByID(Userinfo.getUserId());
    List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
    List<Online_Credit_Application__c> currentocaData = new List<Online_Credit_Application__c>();
    // system.debug('currentUser.ContactId  =='+currentUser.ContactId);
    // system.debug('currentUser.Contact.AccountId =='+currentUser.Contact.AccountId);
    String cartId='';
    if (currentUser.ContactId != null && currentUser.Contact.AccountId != null) {
        currentocaData = getOcaDataWithRelations(currentUser,accIdset);
        // system.debug('currentocaData 783 =='+currentocaData);
        if(currentocaData.isEmpty()){ // IF OCA is empty this one creates a new OCA 
            // if(recTypeName.equalsIgnoreCase(CatCard) || recTypeName.equalsIgnoreCase(Dual)){
                GC_OCA_DetailController.OCAInformationWrapper respWrapper = createOCA(recTypeName,false);
                responseWrapper.ocaOwners =  respWrapper.ocaOwners;
                 responseWrapper.oca = respWrapper.oca;
            // } else {
            //     system.debug('initializeNewOCA == ');
            //     // Online_Credit_Application__c newocaApplication = initializeNewOCA(currentUser,accIdset,responseWrapper);
            //     GC_OCA_DetailController.OCAInformationWrapper respWrapper = createOCA(recTypeName);
            //     responseWrapper.ocaOwners =  respWrapper.ocaOwners;
            //     responseWrapper.oca = respWrapper.oca;
            // }
        } else {
             // Find the country code for the shipping address from the saved full name
             currentocaData[0].Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(currentocaData[0].Account__r.ShippingCountry));
             if (currentocaData[0].OwnerId == currentUser.Id) {
                 //if business contact on existing record is not initialized, create a default new contact with logged in users info
                 if (currentocaData[0].Business_Contact__c == null) {
                     Contact defaultBusinessContact = currentUser.Contact.clone(false, true);
                     currentocaData[0].Business_Contact__r = defaultBusinessContact;
                 }
                 responseWrapper.oca = currentocaData[0];
                 responseWrapper.ocaOwners = getOwnersByOCAId(responseWrapper.oca.Id);
                 responseWrapper.ocaBankReferences = getBankReferencesByOCAId(responseWrapper.oca.Id);
             }
             else {
                 throw new GC_Exception('An OCA already exists for this Customer');
             }
        }
    } else {
        throw new GC_Exception('No Customer Account found for current User');
    }

    return responseWrapper;
}



// Added by SM to query oca
public static List<Online_Credit_Application__c>  getOcaDataWithRelations(User currentUser, List<String> accIdset ){
    List<Online_Credit_Application__c> currentocaData = [
                    SELECT Id, OwnerId, Name, Account__c, Retail_Account__c, ACN__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c,Ca_Id_Initiated__c,
                            Bankruptcy_Description__c,Additional_Authorized_User_Name_2__c,Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Current_Work_on_Hand__c,Are_you_the_rewards_contact__c,
                        FIEL_Serial_Number__c,Number_of_Employees__c,Total_Net_Asset_Position__c,Total_Revenues_Turnover__c,Website__c,Financial_Disclosure_label__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c,User_acting_in_own_name__c,
                            Prior_Bankruptcy__c,PO_Required__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, Owner_Type__c,Years_as_owner_of_the_business__c,Sent_to_eDocs_for_eSignature__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
                            isJointApp__c,Dealer_Name__c, Dealer_Salesperson__c, Are_you_oca_owner__c,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c,Third_Party_Name__c,Mortgage_Loan__c, Marketing_Authorization__c,
                            Business_Type__c, toLabel(Business_Type__c) businessTypeLabel, Product_Family__c, toLabel(product_family__c) familyLabel,Clear_ID_eID_Number__c,IsReviewed__c,Fiscal_Code__c,Years_of_Experience__c,Application_Method__c,Cat_Card_Customer_Agreement_Acceptance__c,
                            Product_Price__c, CurrencyIsoCode, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,Application_ID__c,Callouts_Completed__c,ID_Check_Complete__c,Mexico_Business_type__c, Display_Dodd_Frank__c,PD__c,CRR__c,Blaze_Classification__c,Unsupported_Business_Types_Coapp__c,
                            Screening__c,Screening_Primary_Contact__c,Auto_Decision__c,Retail_Registry_ID__c,Account__r.Registry_ID__c,SoS_Status__c,Financial_Disclosure__c,CA_BillingState__c,Reason_for_Cat_Card__c,toLabel(Reason_for_Cat_Card__c) reasonforcatcardLabel,OCA_Locale__c,Cat_Card_Promo_Code__c,
                            Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,Agree_to_terms__c,
                            //business contact attributes //san add
                            Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Middle_Name__c,Business_Contact__r.Second_Last_Name__c,
                            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
                            Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,
                            Business_Contact__r.MailingPostalCode,Business_Contact__r.Portal_Locale__c,Business_Contact__r.Mobile_Country_Code__c,
                            //account attributes
                            Retail_Account__r.RecordType.Name,
                            Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
                            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
                            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,Account__r.Account_AR_Address__c,
                            Account__r.Shipping_County__c,  Account__r.BillingAddress,Account__r.BillingCountry, Account__r.BillingStreet,
                            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c, Account__r.DCN__c,
                            Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,
                            Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
                            //oca dealer fields 
                            Dealer_Name__r.Name,Dealer_Name__r.BillingCountry,Dealer_Name__r.BillingStreet,Dealer_Name__r.BillingCity,Dealer_Name__r.BillingState,Dealer_Name__r.BillingPostalCode,Dealer_Name__r.Dealer_Email__c,
                            // opportunity dealer fields
                            /*Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c,
                            Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
                            Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c, */
                            OCA_Saved_State_Index_Number__c, last_saved_step__c,
                            Equipment_Model__c, product__c, product__r.Name, Machine_Operator__c,
                            RecordType.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Business_Phone__c,Invoice_Requested__c, Business_Phone_Country_Code__c,
                            Additional_Authorized_User_Name__c,
                            // Added 'Business_Purpose_Declaration_Agreement__c' under story 65175 
                            Business_Purpose_Declaration_Agreement__c, //09-06-2025
                            Account__r.Sub_CIC_Code__c // Added for 66110
                    FROM Online_Credit_Application__c
                    WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset)
                    AND Business_Contact__c = :currentUser.ContactId
                    AND Status__c in:ACTIVE_OCA_STATUS_VALUES
                    WITH  USER_MODE
                    ORDER BY createddate Desc
                    LIMIT 1
            ];
             return currentocaData;
}

// Added by SM to query oca
 
public static Online_Credit_Application__c initializeNewOCA(User currentUser, List<String> accIdset,GC_OCA_DetailController.OCAInformationWrapper responseWrapper ){
    Online_Credit_Application__c newocaApplication = new Online_Credit_Application__c();
    newocaApplication.Account__r = currentUser.Contact.Account;
    if(Schema.sObjectType.Online_Credit_Application__c.fields.Account__c.isAccessible()) 
        newocaApplication.Account__c = currentUser.Contact.AccountId;
        Account userAccount = [Select id, Name, Cust_DBA__C, Account_Country__c, Billing_Country_OCA__c, BillingCountry,Registry_ID__c, ShippingCountry from Account where id =: currentUser.Contact.AccountId WITH USER_MODE]; //user mode added (Security changes)
        userAccount.Cust_DBA__c = userAccount.Name; 
         userAccount.Billing_Country_OCA__c = userAccount.Account_Country__c;
         userAccount.ShippingCountry = userAccount.Account_Country__c;
        if(Schema.sObjectType.Account.fields.BillingCountry.isAccessible())
             userAccount.BillingCountry = userAccount.Account_Country__c;
        
        List<Account> listaccUpdate = new List<Account>{ userAccount };
        SObjectAccessDecision securityDecisionAccUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listaccUpdate);
        update securityDecisionAccUpdate.getRecords();
        // System.debug('Before Security Strip');
        // System.debug('User Account:'+ userAccount);
        // System.debug('After Security Strip');
        // System.debug(securityDecisionAccUpdate.getRecords());
                // Checkmarx changes for US21809 -- END
         newocaApplication.Business_Contact__c = currentUser.ContactId;
         // System.debug('current user locale '+currentUser.Contact.Portal_Locale__c);
         newocaApplication.OCA_Locale__c = currentUser.Contact.Portal_Locale__c;
        contact currentContact = [select id, MailingCountry from contact where id =: currentUser.ContactId WITH USER_MODE]; //user mode added (Security changes)
        // Assigning value to contact's mailing country from user's account country
        if(userAccount.Account_Country__c != ''  && userAccount.Account_Country__c != null){
             if(Schema.sObjectType.Contact.fields.MailingCountry.isAccessible()) currentContact.MailingCountry = userAccount.Account_Country__c;
            }else{
                currentContact.MailingCountry = userAccount.Billing_Country_OCA__c;
            }
                             
                // Checkmarx changes for US21809 -- START
                //Remove inaccesible fields
             List<Contact> listconUpdate = new List<Contact>{ currentContact };
             SObjectAccessDecision securityDecisionConUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listconUpdate);
            update securityDecisionConUpdate.getRecords();
                //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(currentContact);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionConUpdate.getRecords());
            // Checkmarx changes for US21809 -- END
            // Find the country code for the shipping address from the saved full name           
             //Here assigning billing & shipping country to new application
           // system.debug('in line 948 country');
            newocaApplication.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(userAccount.ShippingCountry));
            newocaApplication.Account__r.BillingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(userAccount.BillingCountry));
            responseWrapper.ocaOwners = updateOCAWithPreviousOCAInfo(newocaApplication);                 
             responseWrapper.oca = newocaApplication;
            // system.debug('After processAccountUpdate '+newocaApplication);   
    return newocaApplication;
}
    @AuraEnabled
    public static GC_OCA_DetailController.OCAInformationWrapper getApplication(boolean isCatCard) {
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        String cartId='';
        User currentUser = GetUserByID(Userinfo.getUserId());
        List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
         User  userRec = [select id,Portal_Locale__c  from User where id =:currentUser.Id  WITH USER_MODE ]; //user mode added (Security changes)

     //   system.debug('==>GC_OnlineCreditAppController->getApplication:Userinfo.getUserId()= ' + Userinfo.getUserId());
     //   system.debug('==>GC_OnlineCreditAppController->getApplication:currentUser= ' + currentUser);
     //   system.debug('current user id= ' + currentUser.ContactId);
     //   system.debug('current user account= ' + currentUser.Contact.AccountId);
     //    system.debug('isCatCard in getApplication'+isCatCard);
      // Added by Rohit
        //if(OCA_OBJECT_RECORDTYPE_CATCARD!=null)
        //{
            // we can execute the below code for CATCARD here
           
        //}
        // This is for OCA Retail Record Type
        if (currentUser.ContactId != null && currentUser.Contact.AccountId != null) {
            List<Online_Credit_Application__c> currentocaData = [
                    SELECT Id, OwnerId, Name, Account__c, Retail_Account__c, ACN__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c,Ca_Id_Initiated__c, Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c,
                            Bankruptcy_Description__c,Additional_Authorized_User_Name_2__c,Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Current_Work_on_Hand__c,Are_you_the_rewards_contact__c,
                        FIEL_Serial_Number__c,Number_of_Employees__c,Total_Net_Asset_Position__c,Total_Revenues_Turnover__c,Website__c,Financial_Disclosure_label__c,Sent_to_eDocs_for_eSignature__c,User_acting_in_own_name__c,
                            Prior_Bankruptcy__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, Owner_Type__c,Years_as_owner_of_the_business__c,Third_Party_Name__c,Mortgage_Loan__c,PD__c,CRR__c,Blaze_Classification__c,
                            isJointApp__c,Dealer_Name__c, Dealer_Salesperson__c, Dealer_Name__r.Name, Are_you_oca_owner__c,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c,Application_Method__c,Cat_Card_Customer_Agreement_Acceptance__c,
                            Business_Type__c, toLabel(Business_Type__c) businessTypeLabel, Product_Family__c, toLabel(product_family__c) familyLabel,Clear_ID_eID_Number__c,IsReviewed__c,Fiscal_Code__c,Years_of_Experience__c, Marketing_Authorization__c,
                            Product_Price__c, CurrencyIsoCode, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,Application_ID__c,Callouts_Completed__c,ID_Check_Complete__c,Mexico_Business_type__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
                            Screening__c,Screening_Primary_Contact__c,Auto_Decision__c,Retail_Registry_ID__c,Account__r.Registry_ID__c,SoS_Status__c,Financial_Disclosure__c,CA_BillingState__c,Reason_for_Cat_Card__c,toLabel(Reason_for_Cat_Card__c) reasonforcatcardLabel,OCA_Locale__c,Cat_Card_Promo_Code__c,
                            Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,
                            //business contact attributes //san add
                            Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
                            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
                            Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,
                            Business_Contact__r.MailingPostalCode,Business_Contact__r.Portal_Locale__c,Business_Contact__r.Mobile_Country_Code__c,
                            //account attributes
                            Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
                            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
                            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,Account__r.Account_AR_Address__c,
                            Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet,
                            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c, Account__r.DCN__c,
                            Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,
                            Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c, Account__r.Sub_CIC_Code__c, Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
                            // opportunity dealer fields
                          /*  Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c,
                            Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
                            Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c,*/
                             OCA_Saved_State_Index_Number__c, last_saved_step__c,
                            Equipment_Model__c, product__c, product__r.Name, Machine_Operator__c,
                            RecordType.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Business_Phone__c,Invoice_Requested__c, Business_Phone_Country_Code__c,
                            Additional_Authorized_User_Name__c
                    FROM Online_Credit_Application__c
                    WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset)
                     AND Business_Contact__c = :currentUser.ContactId
                    AND Status__c in:ACTIVE_OCA_STATUS_VALUES WITH USER_MODE
                    //WITH  SECURITY_ENFORCED 
                    ORDER BY createddate Desc
                    LIMIT 1
            ];
          // system.debug('currentocaData 814'+currentocaData);
            if (currentocaData.isEmpty()) {
                //initilize a new OCA record
              
                if(isCatCard){
                    GC_OCA_DetailController.OCAInformationWrapper respWrapper = createOCA(CatCard,false);
                   responseWrapper.ocaOwners =  respWrapper.ocaOwners;
                    
                    responseWrapper.oca = respWrapper.oca;
                }else{
                Online_Credit_Application__c newocaApplication = new Online_Credit_Application__c();
               // if (String.isNotBlank(){}
                //set account on application as Account associated to logged in user
                newocaApplication.Account__r = currentUser.Contact.Account;
                
                if(Schema.sObjectType.Online_Credit_Application__c.fields.Account__c.isAccessible()) newocaApplication.Account__c = currentUser.Contact.AccountId;
                // if((currentocaData != null && !currentocaData.isEmpty()) && GC_OCA_Utils.isThisOCAOfCatCardType(AdminUtility.getAccountRecordTypeId(currentocaData[0].Account__r.RecordType.Name))){
                // GC_OCA_Utils.processAccountUpdate(currentocaData[0]);//krishna's method
                // system.debug('In a processAccountUpdate');
                // }
                Account userAccount = [select id, Name, Cust_DBA__C, Account_Country__c, Billing_Country_OCA__c, BillingCountry,Registry_ID__c, ShippingCountry from Account where id =: currentUser.Contact.AccountId //WITH SECURITY_ENFORCED
                ];
                userAccount.Cust_DBA__c = userAccount.Name; 
            //    System.debug('Shipping Country OCA 222' +currentocaData[0].Account__r.ShippingCountry);
             //   System.debug('Billing Country OCA 222' +currentocaData[0].Account__r.BillingCountry);


                // Here assigning value to Acounts's Billing & Shipping country from same user's account country
                userAccount.Billing_Country_OCA__c = userAccount.Account_Country__c;
                userAccount.ShippingCountry = userAccount.Account_Country__c;
                if(Schema.sObjectType.Account.fields.BillingCountry.isAccessible()) userAccount.BillingCountry = userAccount.Account_Country__c;
                //update userAccount;

         
                // Checkmarx changes for US21809 -- START
                
                List<Account> listaccUpdate = new List<Account>{ userAccount };
                SObjectAccessDecision securityDecisionAccUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listaccUpdate);
                update securityDecisionAccUpdate.getRecords();
                
                // newocaApplication = getOCAById(newocaApplication.Id); // added by ashwini for testing

                //after account update
                // System.debug('Before Security Strip');
                // System.debug('User Account:'+ userAccount);
               
                // System.debug('After Security Strip');
                // System.debug(securityDecisionAccUpdate.getRecords());
                // Checkmarx changes for US21809 -- END
                
                //Initilize business contact with logged in user contact
                //Contact defaultBusinessContact = currentUser.Contact.clone(false, true);
            
                newocaApplication.Business_Contact__c = currentUser.ContactId;
                // System.debug('current user locale '+currentUser.Contact.Portal_Locale__c);
               // newocaApplication.OCA_Locale__c = currentUser.Contact.Portal_Locale__c;
                newocaApplication.OCA_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;

                contact currentContact = [select id, MailingCountry,Portal_Locale__c from contact where id =: currentUser.ContactId WITH USER_MODE]; //user mode added (Security changes)
                 currentContact.Portal_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;

                // Assigning value to contact's mailing country from user's account country
                if(userAccount.Account_Country__c != ''  && userAccount.Account_Country__c != null){
                if(Schema.sObjectType.Contact.fields.MailingCountry.isAccessible()) currentContact.MailingCountry = userAccount.Account_Country__c;
                }else{
                    currentContact.MailingCountry = userAccount.Billing_Country_OCA__c;
                }
                             
                // Checkmarx changes for US21809 -- START
                //Remove inaccesible fields
                List<Contact> listconUpdate = new List<Contact>{ currentContact };
                SObjectAccessDecision securityDecisionConUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listconUpdate);
                update securityDecisionConUpdate.getRecords();
                //Confirm Before and After results are the same
                // System.debug('Before Security Strip');
                // System.debug(currentContact);
                // System.debug('After Security Strip');
                // System.debug(securityDecisionConUpdate.getRecords());
                // update currentContact;
                // Checkmarx changes for US21809 -- END

                // Find the country code for the shipping address from the saved full name

                //newocaApplication.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(newocaApplication.Account__r.ShippingCountry)); //existin code 
               
                //Here assigning billing & shipping country to new application
                newocaApplication.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(userAccount.ShippingCountry));
                newocaApplication.Account__r.BillingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(userAccount.BillingCountry));
               //insert oca here
                      
                
                   
                responseWrapper.ocaOwners = updateOCAWithPreviousOCAInfo(newocaApplication);
                    
                responseWrapper.oca = newocaApplication;
                // system.debug('After processAccountUpdate '+newocaApplication);   
                }
              
            }
            //an active record exists, return existing record if owner is current user
            else {
                // Find the country code for the shipping address from the saved full name
                currentocaData[0].Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(currentocaData[0].Account__r.ShippingCountry));
                
                           


                if (currentocaData[0].OwnerId == currentUser.Id) {
                    //if business contact on existing record is not initialized, create a default new contact with logged in users info
                    if (currentocaData[0].Business_Contact__c == null) {
                        Contact defaultBusinessContact = currentUser.Contact.clone(false, true);
                        currentocaData[0].Business_Contact__r = defaultBusinessContact;
                    }
                    responseWrapper.oca = currentocaData[0];
                    responseWrapper.ocaOwners = getOwnersByOCAId(responseWrapper.oca.Id);
                    responseWrapper.ocaBankReferences = getBankReferencesByOCAId(responseWrapper.oca.Id);
                }
                else {
                    throw new GC_Exception('An OCA already exists for this Customer');
                }
            }
        }
        else {
            throw new GC_Exception('No Customer Account found for current User');
        }

        return responseWrapper;
    }

    

    @AuraEnabled
    // NOTE: passing owners as a JSON String due to an error "Unable to read SObject" when new OCA Owners present in the list
    public static GC_OCA_DetailController.OCAInformationWrapper saveApplication(String ocaDataJSONString, String currentComponent, String ocaOwnersJSONString, String ocaBankRefsJSONString, boolean isCatCard, boolean calledFromSave) {
                
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();

        Online_Credit_Application__c ocaData;
        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Bank_Reference__c> ocaBankReferences = new List<Online_Credit_Application_Bank_Reference__c>();
        Account DealerInfo = null;
       
        // System.debug('GC_OnlineCreditAppController->saveApplication: Parameters ');
        // System.debug('ocaDataJSONString:  '+ ocaDataJSONString);
        // System.debug('currentComponent:  '+ currentComponent);
        // System.debug('ocaOwnersJSONString:  '+ ocaOwnersJSONString);
        // System.debug('ocaBankRefsJSONString:  '+ ocaBankRefsJSONString);
        // System.debug('isCatCard:  '+ isCatCard);
        

        try{
            ocaData = (Online_Credit_Application__c)JSON.deserialize(ocaDataJSONString, Online_Credit_Application__c.Class);
            ocaOwners = (List<Online_Credit_Application_Owner__c>)JSON.deserialize(ocaOwnersJSONString, List<Online_Credit_Application_Owner__c>.class);
            ocaBankReferences = (List<Online_Credit_Application_Bank_Reference__c>)JSON.deserialize(ocaBankRefsJSONString, List<Online_Credit_Application_Bank_Reference__c>.class);
            // System.debug('AccountOCA0:  '+ ocaData.Account__r.ShippingCountry); 
            // When OCADAta has id this will work in other use case when we insert we have another check that will work. 10/17/2024
           if(ocaData != null && !String.isblank(ocaData.Id)) {
            Boolean hasAccess = accessChecks(ocaData);
            if(hasAccess == false){
                // System.debug('no access to records-');
                      return null;
                } 
             }
             List<Account>dealerNewList =getDealerInfo(ocaData.Dealer_Name__c); 
            if(!dealerNewList.isempty()) {
                DealerInfo = dealerNewList[0];
            }
           
        }
        catch (Exception e) {
            // System.debug('Error '+e.getMessage()+ 'at line '+e.getStackTraceString());
            throw e;
        }
       
        //  ocaData = GC_OCA_Utils.updateOCABackendValues(ocaData, ocaOwners);
        // System.debug('isCatCard:  '+ ocaData);
        // if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)){
            // system.debug('before processAccountUpdate');
            if(!String.isblank(ocaData.Name)){
                     //  ocaData = GC_OCA_Utils.processAccountUpdate(ocaData); //krishna's method 4/24/2024 commenting this because we dont need it as for saveapplication we dont need to create a prospect account.
            // system.debug('After processAccountUpdate '+ocaData);   
            // }
        
          // Added by Santoshi to assign backend fields updated by call out.
           ocaData = GC_OCA_Utils.updateOCABackendValues(ocaData, ocaOwners);
           // System.debug('OCADATA 11 = ' + ocaData);
           // System.debug('OCAOWNERS 11 = ' + ocaOwners);

       
}

        // System.debug('OCADATA = ' + ocaData);
        //System.debug('OCADATA = ' + ocaData.Business_Contact__r.Email);
        // System.debug('OCAOWNERS = ' + ocaOwners);
        // System.debug('OCABANKREFS = ' + ocaBankReferences);
        // System.debug('isCatCard = ' + iscatCard);
        // System.debug('AccountOCA1:  '+ ocaData.Account__r.ShippingCountry); 

        Savepoint sp = Database.setSavepoint();
        try{

            // Save recordtype as per the isCatCard flag
            if(isCatCard && ocaData.recordtypeId == null){
                   
                ocaData.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_CATCARD);
            }
            else if(!iscatCard){
                ocaData.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_RETAIL);
            }
            
           
            // System.debug(' ocaData.recordtypeId = ' +  ocaData.recordtypeId);
            //System.debug('AccountOCA2:  '+ ocaData.Account__r.ShippingCountry); 

        //     if(isCatCard){
        //         Account acc = GC_OCA_Utils.getAccountByID(ocaData.Account__c);
        //   if(ocaData.Account__r.BillingCountry == null){
          //  System.debug('in accData 973'+ocaData.Account__r.BillingCountry);
        //     ocaData.Account__r.BillingCountry = acc.Account_Country__c;

        //   }
        //  if( ocaData.Account__r.ShippingCountry == null){
        //     ocaData.Account__r.ShippingCountry = acc.Account_Country__c;

        //  }
        // update ocaData.Account__r;
    // }
            // Convert the value saved in Account.BillingCountry to an appropriate value to display to the end user
            ocaData.Account__r.BillingCountry = convertBillingCountryForValidation(ocaData.Account__r.BillingCountry);
           
            ocaData.Account__r.ShippingCountry = convertBillingCountryForValidation(getBillingCountryFullName(ocaData.Account__r.ShippingCountry));
            ocaData.Account__r.Customer_Classification__c = ocaData.Business_Type__c;
            ocaData.Account__r.Business_Type__c = ocaData.Business_Type__c;

            ocaData.CurrencyIsoCode = UserInfo.getDefaultCurrency();
            ocaData.Dealer_Email__c = ocaData.Dealer_Name__r.Dealer_Email__c;
            ocaData.Dealer__c = ocaData.Dealer_Name__r.Name;
            ocaData.Secondary_Dealer_Email__c = ocaData.Dealer_Name__r.Secondary_Dealer_Email__c;
            ocaData.TM_Email__c = ocaData.Dealer_Name__r.TM_Email__c;
             if(DealerInfo != null && !String.isblank(DealerInfo.TM_Email__c)){
                                         ocaData.TM_Email__c = DealerInfo.TM_Email__c;
                                     }
                if(DealerInfo != null && !String.isblank(DealerInfo.Dealer_Email__c)){
                              ocaData.Dealer_Email__c = DealerInfo.Dealer_Email__c;
                  }
                 if(DealerInfo != null && !String.isblank(DealerInfo.Secondary_Dealer_Email__c)){
                         ocaData.Secondary_Dealer_Email__c = DealerInfo.Secondary_Dealer_Email__c;
                  }
                  if(DealerInfo != null && !String.isblank(DealerInfo.Name)){
                         ocaData.Dealer__c = DealerInfo.Name;
                 }
            // on the owner ship page, if business type is "Sole Trader" or "Sole Proprietor" set the account customer name
            if(currentComponent == SECTION_OWNERSHIP_NAME && !ocaOwners.isEmpty() && ocaOwners[0] != null && ocaOwners[0].Contact__r != null
                    && ocaData.Account__r != null && String.isNotBlank(ocaData.Account__r.Customer_Classification__c)
                    && (ocaData.Account__r.Customer_Classification__c.equalsIgnoreCase('Sole Trader')
                    || ocaData.Account__r.Customer_Classification__c.equalsIgnoreCase('Sole Proprietor'))){
                ocaData.Account__r.Customer_Contact_Name__c = ocaOwners[0].Contact__r.FirstName + ' ' + ocaOwners[0].Contact__r.LastName;
            }

            //update Account associated to OCA
            update ocaData.Account__r;
           // Checkmarx changes for US21809 -- START
 
            List<Account> listaccUpdate = new List<Account>{ ocaData.Account__r };
            SObjectAccessDecision securityDecisionAccUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listaccUpdate);
            update securityDecisionAccUpdate.getRecords();

            // System.debug('Before Security Strip');
            // System.debug(ocaData.Account__r);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionAccUpdate.getRecords());
            // Checkmarx changes for US21809 -- END 
            

            //get all contact associated to current account
            List<Contact> contacts = [
                    Select Id, Email
                    FROM Contact
                    WHERE AccountId = :ocaData.Account__c AND Email != null WITH SECURITY_ENFORCED
                    ORDER BY lastmodifieddate
            ];
            Map<String, Id> contactByEmailMap = new Map<String, Id>();
            for (Contact c : contacts) {
                contactByEmailMap.put(c.email.ToUpperCase(), c.Id);
            }

            if(currentComponent == SECTION_MODEL_NAME ){
                if (ocaData.Product__c != null){
                    list<Product2> products = [select name from Product2 where id =: ocaData.Product__c WITH SECURITY_ENFORCED
                    ];
                    if (products.size()>0){
                        ocaData.Equipment_Model__c = products[0].Name;
                    }
                }

                if(ocaData.Business_Contact__c != null){
                    // system.debug('in contact primeContact'+ocaData.Business_Contact__r.MobilePhone);
                    // system.debug('in contact primeContact'+ocaData.Business_Contact__r.Phone);
                    Contact primeContact = new Contact (Id = ocaData.Business_Contact__c,
                                                        Email = ocaData.Business_Contact__r.Email,
                                                        FirstName = ocaData.Business_Contact__r.FirstName,
                                                        Second_Last_Name__c = ocaData.Business_Contact__r.Second_Last_Name__c,
                                                        LastName = ocaData.Business_Contact__r.LastName,
                                                        MobilePhone = ocaData.Business_Contact__r.MobilePhone);
                                                         
                    if(Schema.sObjectType.Contact.isCreateable() || Schema.sObjectType.Contact.isUpdateable()) 
                        upsert primeContact;

                }
            }
             // Added to update the contact on Business Background component US:41110
            if(currentComponent == SECTION_BUSINESS_BACKGROUND_NAME && ocaData.Business_Contact__r != null && ocaData.Mexico_Business_type__c == true)
            {            
                update ocaData.Business_Contact__r;     
            }

            //Insert/Update Business contact associated to OCA
            if(currentComponent == SECTION_BUSINESS_CONTACT_NAME && ocaData.Business_Contact__r != null) {
                if (ocaData.Business_Contact__c == null && ocaData.Business_Contact__r.Email != null
                        && contactByEmailMap.containsKey(ocaData.Business_Contact__r.Email.ToUpperCase())) {
                    ocaData.Business_Contact__r.Id = contactByEmailMap.get(ocaData.Business_Contact__r.Email.ToUpperCase());
                }
                upsert ocaData.Business_Contact__r;
                ocaData.Business_Contact__c = ocaData.Business_Contact__r.Id;
            }
            // system.debug('in 1335'+currentComponent);
            if (currentComponent == SECTION_PRIMARY_NAME) {

                
                // system.debug('in 1335'+ocaData.Business_Contact__r.Email);
                //system.debug('in 1335'+ocaData.Business_Contact__c);
                // system.debug('in 1335'+ocaData.Business_Contact__r.Name);
                // system.debug('in 1335'+ocaData.Business_Contact__r.FirstName);
                // system.debug('in 1335'+ocaData.Business_Contact__r.LastName);
               
                if (ocaData.Business_Contact__r.Email!= null && ocaData.Business_Contact__r.FirstName != null &&
                    ocaData.Business_Contact__r.lastname != null)
                    {
                // system.debug('entered email = '+ ocaData.Business_Contact__r.Email);
                // system.debug('contains key? ' + contactByEmailMap.containsKey(ocaData.Business_Contact__r.Email.ToUpperCase()));
                // system.debug('contact id from map = ' + contactByEmailMap.get(ocaData.Business_Contact__r.Email.ToUpperCase()));
                // System.debug('MobileCheck - above if 1095' + ocaData.Business_Contact__r.MobilePhone); 

                if (ocaData.Business_Contact__c == null && ocaData.Business_Contact__r.Email != null
                        && contactByEmailMap.containsKey(ocaData.Business_Contact__r.Email.ToUpperCase())) {
                    ocaData.Business_Contact__r.Id = contactByEmailMap.get(ocaData.Business_Contact__r.Email.ToUpperCase());
                }
                Account ocaAccount = [select id, BillingState, ShippingState, ShippingCountry, BillingCountry, BillingPostalCode, ShippingPostalCode, account_country__c, Billing_Country_OCA__c 
                                            from account where id =: ocaData.Account__c WITH USER_MODE
                                            ];  //user mode added (Security changes)
                if (ocaAccount.ShippingCountry == null || ocaAccount.ShippingCountry == ''){
                        ocaAccount.ShippingCountry = ocaAccount.account_country__c;
                }
                if (ocaAccount.BillingCountry == null || ocaAccount.BillingCountry == ''){
                    ocaAccount.BillingCountry = ocaAccount.account_country__c;
                }
                if (ocaAccount.Billing_Country_OCA__c == null || ocaAccount.Billing_Country_OCA__c == ''){
                    ocaAccount.Billing_Country_OCA__c = ocaAccount.account_country__c;
                }          
                decimal yearsAsOwner ;
                GC_Credit_App_Setting__mdt credit_app_setting = getCreditApplicationSettingByBusinessType(ocaData.Business_Type__c,isCatCard);
                List<Credit_App_Primary_Applicant_Setting__mdt> primary_app_setting = [Select CS_Relationship_Type__c, Physical_Zip_Code_Default_Value_Blank__c from Credit_App_Primary_Applicant_Setting__mdt where Credit_App_Setting__c =: credit_app_setting.id WITH SECURITY_ENFORCED
                 Limit 1];
                    // system.debug('==primary_app_setting'+primary_app_setting);
                 if (ocaData.Are_you_oca_owner__c == true){
                    for(Online_Credit_Application_Owner__c o: ocaOwners){
                       
                        if (o.Is_Primary__c == true && o.Contact__r != null){
                            yearsAsOwner = o.Contact__r.Years_As_Owner__c;
                        }
                    }
                    
                      
                    if (ocaAccount.BillingState == null || ocaAccount.BillingState == ''){
                       
                        if(Schema.sObjectType.Account.fields.BillingState.isUpdateable()) ocaAccount.BillingState = ocaData.Business_Contact__r.MailingState;
                    }
                         
                    if (ocaAccount.ShippingState == null || ocaAccount.ShippingState == ''){
                        ocaAccount.ShippingState = ocaData.Business_Contact__r.MailingState;
                      
                    }
                    
                    
                    if( (primary_app_setting.size() > 0) && (primary_app_setting[0].Physical_Zip_Code_Default_Value_Blank__c == false) ){
                        
                        if ( ocaAccount.ShippingPostalCode == null || ocaAccount.ShippingPostalCode == '' ) {
                            ocaAccount.ShippingPostalCode = ocaData.Business_Contact__r.MailingPostalCode;
                        }  
                        
                        if (ocaAccount.BillingPostalCode == null || ocaAccount.BillingPostalCode == ''){
                            
                            ocaAccount.BillingPostalCode = ocaData.Business_Contact__r.MailingPostalCode;
                        }
                        
                    }
                    
                 }
                  //update ocaAccount;
                 // Checkmarx changes for US21809 -- START
                
                 List<Account> listaccUpdate1 = new List<Account>{ ocaAccount };
                 SObjectAccessDecision securityDecisionAccUpdate1 = Security.stripInaccessible(AccessType.UPDATABLE, listaccUpdate1);
                 update securityDecisionAccUpdate1.getRecords();
               
                 // System.debug('Before Security Strip');
                 // System.debug(ocaAccount);
                 // System.debug('After Security Strip');
                 // System.debug(securityDecisionAccUpdate1.getRecords());
                 // Checkmarx changes for US21809 -- END 
                 // System.debug('business contact 1334'+ocaData.Business_Contact__r.FirstName);
                 // System.debug('business contact 1335'+ocaData.Business_Contact__r.LastName);
                 // System.debug('business contact 1336'+ocaData.Business_Contact__r.Middle_Name__c);
                 //added by ankita if contact locale is blank
               //  User currentUser = GetUserByID(Userinfo.getUserId());

                // User  userRec = [select id,Portal_Locale__c  from User where id =:currentUser.Id  WITH USER_MODE ]; //user mode added (Security changes)

               //  ocaData.OCA_Locale__c = String.isNotBlank(ocaData.Business_Contact__r.Portal_Locale__c) ? ocaData.Business_Contact__r.Portal_Locale__c : userRec.Portal_Locale__c;

                // ocaData.OCA_Locale__c = ocaData.Business_Contact__r.Portal_locale__c;
                 ocaData.Business_Contact__c = ocaData.Business_Contact__r.Id;
                  Contact primeContact = new Contact (Id = ocaData.Business_Contact__c,
                                                    Email = ocaData.Business_Contact__r.Email,
                                                    FirstName = ocaData.Business_Contact__r.FirstName,
                                                    LastName = ocaData.Business_Contact__r.LastName,
                                                    Middle_Name__c = ocaData.Business_Contact__r.Middle_Name__c,
                                                    Phone = ocaData.Business_Contact__r.Phone,
                                                    Fax = ocaData.Business_Contact__r.Fax,
                                                    Years_As_Owner__c = yearsAsOwner,
                                                    Second_Last_Name__c = ocaData.Business_Contact__r.Second_Last_Name__c,
                                                    Title = ocaData.Business_Contact__r.Title,
                                                    MailingCountry = ocaData.Business_Contact__r.MailingCountry,
                                                    MailingStreet = ocaData.Business_Contact__r.MailingStreet,
                                                    MailingCity = ocaData.Business_Contact__r.MailingCity,
                                                    MailingState = ocaData.Business_Contact__r.MailingState,
                                                    MailingPostalCode = ocaData.Business_Contact__r.MailingPostalCode,
                                                    Mobile_Country_Code__c = ocaData.Business_Contact__r.Mobile_Country_Code__c);
                                                    // System.debug('business contact 1375'+ocaData.Business_Contact__r.Second_Last_Name__c);
                                                    // System.debug('business contact 1356'+ocaData.Business_Contact__r.Middle_Name__c);
                                                    // System.debug('business contact 1357'+primeContact.Middle_Name__c);
                                                    // System.debug('business contact 1378'+primeContact.Second_Last_Name__c);
                                                    // system.debug('checking portal locale 1111' +ocaData.Business_Contact__r.Portal_locale__c);
                     if (ocaData.OCA_Locale__c == 'fr_FR'){
                     primeContact.MailingState = 'FRILE';
                     primeContact.MailingCountry = 'FR';
                     }
                        if (ocaOwners != null && ocaOwners.size()>0){
                            // System.debug('MobileCheck - ocaOwner'+ocaOwners[0].Is_this_a_mobile_phone__c);
                            // System.debug('MobileCheck - above if' + ocaData.Business_Contact__r.MobilePhone); 
                            for(Online_Credit_Application_Owner__c o: ocaOwners){
                                if (o.Is_Primary__c == true || (ocaData.Mexico_Business_type__c == true && (o.Is_Primary__c == true || o.Related_Party_Type__c == 'Primary' ))){
                                    if (o.Is_this_a_mobile_phone__c == 'Yes'){
                                        // System.debug('MobileCheck - inside if');    
                                        primeContact.MobilePhone = ocaData.Business_Contact__r.MobilePhone;
                                        primeContact.Phone = '';
                                        // System.debug('MobileCheck in mobile'+ primeContact.MobilePhone);
                                        
                                    }else{
                                        // System.debug('MobileCheck - inside else if');    
                                        primeContact.MobilePhone = '';
                                        primeContact.Phone = ocaData.Business_Contact__r.Phone;
                                        // System.debug('MobileCheck in phone'+ primeContact.Phone);
                                    }
                                }
                                
                            }
                




                    // //if (ocaOwners[0].Is_this_a_mobile_phone__c == 'Yes'){
                    //     primeContact.MobilePhone = ocaData.Business_Contact__r.MobilePhone;
                    // //}else{
                    //     primeContact.Phone = ocaData.Business_Contact__r.Phone;
                    // //}
                 }

                 // System.debug('MobileCheck -1'); 
                 primeContact.Contact_Type__c = 'Customer'; 
                 primeContact.Role__c = 'Guarantor (Decision Maker/Influencer)'; 
                 primeContact.Title = 'Guarantor'; 
                 // System.debug('MobileCheck primeContact'+primeContact); 
                
                 if(Schema.sObjectType.Contact.isCreateable() || Schema.sObjectType.Contact.isUpdateable()) upsert primeContact;

                 // System.debug('MobileCheck -2'); 
                 if (ocaData.Business_Contact__c == null){
                    Contact insertedPrime = [select id,Name from Contact where Email =: primeContact.Email WITH SECURITY_ENFORCED
                    limit 1];
                    ocaData.Business_Contact__r = null;
                    ocaData.Business_Contact__c = insertedPrime.Id;                    
                 }
                 ocaData.Primary_Contact_Name__c = primeContact.FirstName + ' ' + primeContact.LastName;
                         
                 // System.debug('MobileCheck -3'); 
                 List<Online_Credit_Application_Owner__c> ownersToInsert = new List<Online_Credit_Application_Owner__c>();
                 list<Contact> ownerContact = new list<Contact>();
                    if ((ocaData.Are_you_oca_owner__c == true)||(ocaData.Mexico_Business_type__c== true)){
                                        // System.debug('MobileCheck -4'); 

                        Id ownerRecordTypeId;
                        Id principalRecordTypeId;
                        Online_Credit_Application_Owner__c existingOwner;                        
                        for (Online_Credit_Application_Owner__c owner : ocaOwners) {
                            //added by ankita for MX when primary record 
                          if(ocaData.Mexico_Business_type__c == true){ 
                             existingOwner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Related_Party_Type__c = :owner.Related_Party_Type__c WITH SECURITY_ENFORCED LIMIT 1];
                          }
                            if (owner.Is_Primary__c == true || owner.Related_Party_Type__c == 'Primary'){                        
                                                // System.debug('MobileCheck -5'); 
                                if(ocaData.Mexico_Business_type__c == true){                
                                  if(existingOwner != null){
                                    owner.Id = existingOwner.Id;
                                   }else{
                                    owner.Id = null;
                                  }
                              }
                                // system.debug('social security no = ' + owner.Social_Security_Number__c);
                                owner.Contact__c = ocaData.Business_Contact__c;
                                owner.Online_Credit_Application__c = ocaData.Id;                        
                                owner.Contact__r = null;
                                owner.Contact__c = ocaData.Business_Contact__c;
                                owner.Individual_Tax_Id__c = owner.Individual_Tax_Id__c;
                                
                                if(ocaData.Owner_Type__c == OWNER_TYPE){
                                    // We had to comment below lines as it was giving wrong ID value for one of the record types  
                                    //owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Owner').getRecordTypeId();                                       
                                    if (ownerRecordTypeId==null){
                                        ownerRecordTypeId = GC_OnlineCreditAppController.getOCAOwnerRecordTypeId(OWNER_TYPE);
                                    }
                                    owner.RecordTypeId = ownerRecordTypeId; 
                                    if(ocaData.Mexico_Business_type__c != true) {
                                    owner.Co_Applicant_Type__c = OWNER_TYPE;
                                }
                                }else if(ocaData.Owner_Type__c == PRINCIPAL_TYPE){
                                    // We had to comment below lines as it was giving wrong ID value for one of the record types  
                                    // owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Principal').getRecordTypeId();
                                    if (principalRecordTypeId==null){
                                        principalRecordTypeId = GC_OnlineCreditAppController.getOCAOwnerRecordTypeId(PRINCIPAL_TYPE);
                                    }
                                    owner.RecordTypeId = principalRecordTypeId;   
                                    if(ocaData.Mexico_Business_type__c != true) {
                                    owner.Co_Applicant_Type__c = PRINCIPAL_TYPE;    
                                    }                                    
                                }
                                if (primary_app_setting.size()>0){
                                    owner.CS_Relationship_Type__c = primary_app_setting[0].CS_Relationship_Type__c;
                                }
                                ownersToInsert.add(owner);
                            }
                        
                    }
                   

                    
                   if( ocaData.Mexico_Business_type__c == true){
                    List<Online_Credit_Application_Owner__c> ownersToUpdate = new List<Online_Credit_Application_Owner__c>();
                    if (ownersToUpdate.size()>0 && ownersToUpdate != null){
                    for(Online_Credit_Application_Owner__c updateOwner:ownersToInsert){
                        // System.debug('updateOwner 1474' +updateOwner.Id);
                            if(updateOwner.Id != null){
                                ownersToUpdate.add(updateOwner);
                            }
                        }
                        if (ownersToUpdate.size()>0 && ownersToUpdate != null){
                            SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, ownersToUpdate);
                            update securityDecisionUpdate.getRecords();
                        }
                      }
                    }else{
                    // System.debug('MobileCheck - ownersToInsert != null' + (ownersToInsert != null));
                    // System.debug('MobileCheck - ownersToInsert.size' +  ownersToInsert.size()); 
                    // system.debug('save application owners:'+ownersToInsert);
                    // upsert update owner records
                    if (ownersToInsert.size()>0 && ownersToInsert != null){
                        if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                             // Checkmarx changes for US21809 -- START
                             //Remove inaccesible fields
                           
                             SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, ownersToInsert);
                             SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
                             upsert securityDecisionUpdate.getRecords();
                             //Confirm Before and After results are the same
                             // System.debug('Before Security Strip');
                             // System.debug(ownersToInsert);
                             // System.debug('After Security Strip');
                             // System.debug(securityDecisionUpdate.getRecords());
                              
                             // upsert ownersToInsert;
                             // System.debug('MobileCheck - upsert ownersToInsert' +  ownersToInsert[0].Is_this_a_mobile_phone__c); 
                             // Checkmarx changes for US21809 -- END
                        }
                    }           
                  }
                }
                 // Remove inaccesible fields -- START
                List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
                SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
                update securityDecisionocaData.getRecords();
                 //Confirm Before and After results are the same
                 // System.debug('Before Security Strip');
                 // System.debug(ocaData);
                 // System.debug('After Security Strip');
                 // System.debug(securityDecisionocaData.getRecords());      
                 // update ocaData;
                 // Remove inaccesible fields -- END
                    }
            }
            if (currentComponent == SECTION_COAPP_NAME){
                // Remove inaccesible fields -- START
                List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
                SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
                update securityDecisionocaData.getRecords();
                 //Confirm Before and After results are the same
                 // System.debug('Before Security Strip');
                 // System.debug(ocaData);
                 // System.debug('After Security Strip');
                 // System.debug(securityDecisionocaData.getRecords());      
                 // update ocaData;
                 // Remove inaccesible fields -- END
                 

                /*if (!ocaOwners.isEmpty()){
                    list<Online_Credit_Application_Owner__c> ownerUpsertList = new list<Online_Credit_Application_Owner__c>();
                    for (Online_Credit_Application_Owner__c o: ownerUpsertList){
                        if (o.Co_Applicant_Type__c == 'Owner'){
                            o.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Owner').getRecordTypeId();                            
                        }else if (o.Co_Applicant_Type__c == 'Principal'){
                            o.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Principal').getRecordTypeId();                            
                        }else if (o.Co_Signer_Type__c == 'Business'){
                            o.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Business Co-Signer').getRecordTypeId();  
                        }else if (o.Co_Signer_Type__c == 'Individual'){
                            o.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Individual Co-Signer').getRecordTypeId();
                        }
                        ownerUpsertList.add(o);
                    }
                    if (ownerUpsertList.size()>0){
                        upsert ownerUpsertList;
                    }
                    
                }*/
                //Insert/update owner
            }

            //Insert/Update owner contacts associated to OCA
            if (currentComponent == SECTION_OWNERSHIP_NAME) {
                // delete existing owner records
                if (Schema.sObjectType.Online_Credit_Application_Owner__c.isDeletable()){
                    // Checkmarx changes for US21809 -- START
                    //delete [SELECT Id From Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :ocaData.Id];                    
                    //Remove inaccesible fields
                    List<Online_Credit_Application_Owner__c> lstOCAO = [SELECT Id From Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :ocaData.Id];
                    SObjectAccessDecision securityDecisionOCAO = Security.stripInaccessible(AccessType.UPDATABLE, lstOCAO);                    
                    delete securityDecisionOCAO.getRecords();
                    //Confirm Before and After results are the same
                    // System.debug('Before Security Strip');
                    // System.debug(lstOCAO);
                    // System.debug('After Security Strip');
                    // System.debug(securityDecisionOCAO.getRecords());
                    // Checkmarx changes for US21809 -- END
                }
                List<Contact> ownerContacts = new List<Contact>();
                for(Online_Credit_Application_Owner__c owner : ocaOwners){
                    if (owner.Contact__r != null && String.isNotBlank(owner.Contact__r.LastName)) {
                        if (owner.Contact__c == null && String.isNotBlank(owner.Contact__r.Email) &&
                                contactByEmailMap.containsKey(owner.Contact__r.Email.ToUpperCase())) {
                            owner.Contact__r.Id = contactByEmailMap.get(owner.Contact__r.Email.ToUpperCase());
                        }
                        owner.Contact__r.AccountId = ocaData.Account__c;

                        ownerContacts.add(owner.Contact__r);
                    }
                }
                // Checkmarx changes for US21809 -- START
                if (ownerContacts.size()>0 && ownerContacts != null){
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){                        
                        
                        SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, ownerContacts);
                        SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
                        upsert securityDecisionUpdate.getRecords();
                        
                        // System.debug('Before Security Strip');
                        // System.debug(ownerContacts);
                        // System.debug('After Security Strip');
                        // System.debug(securityDecisionUpdate.getRecords());                       
                    }  
                }
                // Checkmarx changes for US21809 -- END
               // upsert ownerContacts;
            }

            //update OCA
            //remove Business contact if it is not already saved to Database
            // system.debug('ocaData 1400'+ocaData.Id);
            Contact tempBusinessContact;
             //added for 60648 Iscreatable and isupdatable below
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Business_Contact__c.isCreateable() == null && Schema.sObjectType.Online_Credit_Application__c.fields.Business_Contact__c.isUpdateable() != null) {
                              tempBusinessContact = ocaData.Business_Contact__r.clone(false, true);
                ocaData.Business_Contact__r = null;
            }
            // system.debug('@@@ Is New : '+ocaData.Id == null);
            upsert ocaData; 
            //(Security changes) CRUD - commented these security changes as they are breaking AU next button on preliminary page for the save application method
             //   List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ ocaData };                        
             //   SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, listOCAUpdate);
             //   SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
             //   upsert securityDecisionUpdate.getRecords(); //changes end
            
            // SM 19Sep2024 REPORT NUMBER: BC-918
            // Added check to identify if the logged in user has access to Contact and Account.
            // In Certain Use Cases like Retail, Ocadata may not have id as OCA gets created after first page so we had to put the access check method here, not starting of this Save Application method.
            Boolean hasAccess = accessChecks(ocaData);
            if(hasAccess == false){
                // System.debug('no access to records-');
                // There is some update/upsert statements above so this rollback will take care of it if there is no access to OCA. BC-1006 Oct 10, 2024
                Database.rollback(sp);
                return null;
            }             
            
            // system.debug('ocaData 1408'+ocaData.Id);
            // insert the oca owners
            if (currentComponent == SECTION_OWNERSHIP_NAME) {
                List<Online_Credit_Application_Owner__c> ownersToInsert = new List<Online_Credit_Application_Owner__c>();

                for (Online_Credit_Application_Owner__c owner : ocaOwners) {
                    if (Schema.sObjectType.Online_Credit_Application_Owner__c.fields.Contact__c.isCreateable()) {
                        owner.Contact__c = owner.Contact__r.Id;
                    }
                    if (Schema.sObjectType.Online_Credit_Application_Owner__c.fields.Online_Credit_Application__c.isCreateable()) {
                        owner.Online_Credit_Application__c = ocaData.Id;
                    }                  
                    ownersToInsert.add(owner.clone(false, true));
                }
                // insert update owner records
                
                //if (Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable()) insert ownersToInsert;
                
                if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable()) 
                {
                    //Remove inaccesible fields 
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, ownersToInsert); 
                    insert securityDecision.getRecords(); 
                    //Confirm Before and After results are the same 
                    // System.debug('Before Security Strip'); 
                    // System.debug(ownersToInsert); 
                    // System.debug('After Security Strip'); 
                    // System.debug(securityDecision.getRecords()); 
                    //Reapply the ID to the List 
                    ownersToInsert = securityDecision.getRecords(); 
                }

            }

            // upsert the oca bank references
            if(currentComponent == SECTION_REFERENCES_NAME && ocaBankReferences != null && !ocaBankReferences.isEmpty()){
                for(Online_Credit_Application_Bank_Reference__c bankRef : ocaBankReferences){
                    if(bankRef.Online_Credit_Application__c == null) {
                        bankRef.Online_Credit_Application__c = ocaData.Id;
                    }
                }
                // upsert ocaBankReferences;
                // Checkmarx changes for US21809 -- START
                if (ocaBankReferences.size()>0 && ocaBankReferences != null){
                    if(Schema.sObjectType.Online_Credit_Application_Bank_Reference__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Bank_Reference__c.isUpdateable()){

                        SObjectAccessDecision securityDecisionBRInsert = Security.stripInaccessible(AccessType.CREATABLE, ocaBankReferences);
                        SObjectAccessDecision securityDecisionBRUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionBRInsert.getRecords());
                        upsert securityDecisionBRUpdate.getRecords();
                        //Confirm Before and After results are the same
                        // System.debug('Before Security Strip');
                        // System.debug(ocaBankReferences);
                        // System.debug('After Security Strip');
                        // System.debug(securityDecisionBRUpdate.getRecords());
                    }
                } 
                 // Checkmarx changes for US21809 -- END
            }

            responseWrapper.oca = getOCAById(ocaData.Id);
            responseWrapper.ocaOwners = getOwnersByOCAId(ocaData.Id);
            responseWrapper.ocaBankReferences = getBankReferencesByOCAId(ocaData.Id);

            if (responseWrapper.oca.Business_Contact__c == null && tempBusinessContact != null) {
                responseWrapper.oca.Business_Contact__r = tempBusinessContact;
            }
            
             String CountryCode = GC_Utility.currentUser.Portal_Country__c;
            
             // Added by Santoshi to invoke different callouts based on the settings configured.
            // Fire a query on custom metadata where screen name is current component type catcard country curreny user 
            // if the list is not empty that means current component has a call out. Call invoke callout pass settings and ocadata.
            // in invoke callout if type is Bridger Call that string method.
         //    List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName(CountryCode,CatCard,currentComponent);
            // System.debug('ocaData3344 '+ocaData);
         // System.debug('check save param--'+calledFromSave);

        // Added by Ashwini K - passing the dynamic record type to get the correct mdt settings for the callout,
        // If needed to enable the callouts in future for retail the create the mdt records in global callout mdt. Currently callouts are not needed for retail OCA's
        String type;
        if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.RecordTypeId)){
            type = CatCard;
        } 
        else {
            type = Retail;
        }   
         if(calledFromSave != null && calledFromSave == false){
            List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName(type,CountryCode,currentComponent); 
               if(!settings.isEmpty()){
                   // If there is a match that means there is a callout.
                    
                    // System.debug('settings3344 '+settings);
            GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,settings,currentComponent,ocaOwners); 
                    
            //Note for Screening logic : User story no.10222
           
            }
            }
        }
        catch (DmlException e) {
            // System.debug('Exception '+e);
            // System.debug('Exception '+e.getStackTraceString());
            Database.rollback(sp);
            throw e;
        }

        return responseWrapper;
    }

    public static Id getOCAOwnerRecordTypeId(String recordTypeDevName){
        RecordType theRecordType = [select Id from RecordType where sObjectType='Online_Credit_Application_Owner__c' 
                                    and DeveloperName = :recordTypeDevName WITH SECURITY_ENFORCED
                                     LIMIT 1];  
        return theRecordType.Id;
    }   
    
    @AuraEnabled
    public static GC_OCA_DetailController.OCAInformationWrapper submitApplication(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> ocaOwners) {
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        Account DealerInfo = null;

        Boolean hasAccess = accessChecks(ocaData);
        if(hasAccess == false){
                // System.debug('no access to records-');
                return null;
         }             

       // System.debug('submitApplication=>ocaData' + ocaData);
       // System.debug('submitApplication=>ocaOwners' + ocaOwners);
        List<Account>dealerNewList =getDealerInfo(ocaData.Dealer_Name__c); 
       // if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)){
               // Added by Santoshi to assign backend fields updated by call out.
        try{
               ocaData = GC_OCA_Utils.updateOCABackendValues(ocaData, ocaOwners);
            
                if(!dealerNewList.isempty()) {
                    DealerInfo = dealerNewList[0];
                }
                // System.debug('OCADATA 11 = ' + ocaData);
                // System.debug('OCAOWNERS 11 = ' + ocaOwners);
        }
        catch(Exception e){
            // System.debug('getMessage = >' + e.getMessage()); 
        }
        
       // }

        //Account dealerAccount = locateDealerAccount(ocaData.Account__r.BillingPostalCode);
        //system.debug('****dealerAccount: '+ dealerAccount);
        Savepoint sp = Database.setSavepoint();
        try {
            List<Pricebook2> stdPBL =  [select id from Pricebook2 where IsStandard = TRUE WITH SECURITY_ENFORCED
            ];
            // create new opportunity
            Opportunity opp = new Opportunity();
             if (Schema.sObjectType.Opportunity.isCreateable()) {  //added for 60648 
            opp.Name = ocaData.Account__r.Name + ' - OCA';
            opp.CloseDate = Date.today().addMonths(1);
            opp.AccountId = GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) ? ocaData.Retail_Account__c : ocaData.Account__c;
            //opp.Dealer__c = dealerAccount.Id;
            opp.Dealer__c = ocaData.Dealer_Name__c;
            opp.StageName = DEFAULT_OPPORTUNITY_STAGENAME;
            opp.ForecastCategoryName = DEFAULT_OPPORTUNITY_FORECAST;
            opp.LeadSource = DEFAULT_OPPORTUNITY_LEADSOURCE;
            opp.CurrencyIsoCode = ocaData.CurrencyIsoCode;
            if(!stdPBL.isEmpty()){                
                opp.PriceBook2Id = stdPBL[0].id;
            }
            
            insert opp; 
            // System.debug('Opportunity ==' +opp);
             }else {
            // System.debug('User does not have create access to Opportunity.');
            throw new SecurityException('Insufficient permissions to create Opportunity.');
        }
            //added (Security changes) CRUD //Need create permission 11/10/2024
           // Checkmarx changes for US21809 -- START
            // List<Opportunity> lstOpp = new List<Opportunity>();
            // lstOpp.add(opp);
            // SObjectAccessDecision securityDecisionOppInsert = Security.stripInaccessible(AccessType.CREATABLE, lstOpp);
            // insert securityDecisionOppInsert.getRecords();
           
            // System.debug('Before Security Strip');
            // System.debug(opp);
            // System.debug('After Security Strip opp');
            // System.debug(securityDecisionOppInsert.getRecords());
            // lstOpp = securityDecisionOppInsert.getRecords();
            // Checkmarx changes for US21809 -- END 
            
            //list<Product2> products = [select id, family from Product2 where family =: ocaData.Product_Family__c and Name = 'NONE' and IS_OCA__C = true];
            //if (products.size() > 0){
            if (ocaData.Product__c != null) {
                //system.debug ('all the data = ' + opp.PriceBook2Id + ' '+ products[0].id + ' ' + opp.CurrencyIsoCode);
                pricebookEntry pbe = [select id from PricebookEntry where PriceBook2Id =: opp.PriceBook2Id and Product2Id =: ocaData.Product__c and CurrencyIsoCode =: opp.CurrencyIsoCode WITH SECURITY_ENFORCED
                ];
                if (pbe != null){
                    OpportunityLineItem oppProd = new OpportunityLineItem();
                    oppProd.PricebookEntryId = pbe.Id;
                    oppProd.OpportunityId = opp.Id;
                    oppProd.UnitPrice = ocaData.Product_Price__c;
                    oppProd.Quantity = 1;
                    if(Schema.sObjectType.OpportunityLineItem.fields.Equipment_Status__c.isAccessible()){
                        oppProd.Equipment_Status__c = ocaData.Used_or_New__c;
                    }
                    //insert oppProd; 
                    //added (Security changes) CRUD
                    // Checkmarx changes for US21809 -- START
                    
                    List<OpportunityLineItem> lstOLI = new List<OpportunityLineItem>{ oppProd };
                    SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, lstOLI);
                    insert securityDecisionInsert.getRecords();
                    //Confirm Before and After results are the same
                    // System.debug('Before Security Strip');
                    // System.debug(oppProd);
                    // System.debug('After Security Strip');
                    // System.debug(securityDecisionInsert.getRecords()); 
                    
                    //insert opp;
                    // Checkmarx changes for US21809 -- END 
                }
                
            }
            
            // set the opportunity id on the OCA
            // System.debug('Opportunity ==' +opp.Id);
            ocaData.Opportunity__c = opp.Id;
            // System.debug('Opportunity ocaData ==' +ocaData.Opportunity__c);

            updateEncryptStringToOwner(ocaOwners, ocaData);
            
            // if submitter is the first owner, mark owner as signed before updating oca status to prevent additional email
         /*   if(!ocaOwners.isEmpty()){
                list<Online_Credit_Application_Owner__c> updatedOwner = new list<Online_Credit_Application_Owner__c>();
                for (Online_Credit_Application_Owner__c o: ocaOwners){
                    string primeName = '';
                    if (o.Is_Primary__c == true){
                        o.Signed__c = true;
                        primeName = o.Contact__r.Name;
                        updatedOwner.add(o);
                    }
                     // added condition for mx so that additional owner can be signed before submitted.
                     else 
                     if((o.Is_Primary__c == false && o.Related_Party_Type__c != '' 
                     && (o.Co_Applicant_Type__c == '' || o.Co_Applicant_Type__c == null)) 
                     && ocaData.Mexico_Business_type__c == true)
                     {
                        o.Signed__c = true;
                        updatedOwner.add(o); 
                    }
                    else{
                        o.Encrypted_String__c = encryptString(o);
                        o.Primary_Applicant_Name__c =  primeName;
                        o.User_Locale__c = GC_Utility.currentUser.Portal_locale__c;
                        updatedOwner.add(o);
                    }
                }
                //update updatedOwner;
                // Checkmarx changes for US21809 -- START
               
                SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updatedOwner);
                update securityDecisionOwnerUpdate.getRecords();
                //Confirm Before and After results are the same
                // System.debug('Before Security Strip');
                // System.debug(updatedOwner);
                // System.debug('After Security Strip');
                // System.debug(securityDecisionOwnerUpdate.getRecords());
                // Checkmarx changes for US21809 -- END
            } */
            /*
            if(ocaData.Submitter_is_Owner__c && !ocaOwners.isEmpty() && GC_Utility.currentUser.ContactId == ocaOwners[0].Contact__c){
                ocaOwners[0].Signed__c = true;
            }*/
            //update ocaOwners;
            
            //update ocaData;
            // only set the status to pending, if its not already submitted
            // the trigger on oca owners will update the status to submitted if all owners have signed
            String currentStatus = [SELECT Id, Status__c FROM Online_Credit_Application__c WHERE Id = :ocaData.Id WITH SECURITY_ENFORCED
            ].Status__c;
            
         //   Boolean hasCoApp;
                    if(!GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){   
                        List<GC_Credit_App_Setting__mdt> hasCoAppAvailableFunc = new List<GC_Credit_App_Setting__mdt>();
                        // system.debug('in hasCoAppAvailableFunc 1955:'+ hasCoAppAvailableFunc);
                            if(hasCoAppAvailableFunc.isEmpty()){
                                hasCoAppAvailableFunc = [select Available_Functionality__c from GC_Credit_App_Setting__mdt where Business_Type__c =: ocaData.Business_Type__c 
                                                        AND Country_Code__c =: GC_Utility.currentUser.Portal_Country__c WITH USER_MODE LIMIT 1 ]; //user mode added (Security changes)

                                    if((!hasCoAppAvailableFunc.isEmpty()) && hasCoAppAvailableFunc[0].Available_Functionality__c.contains('GC_OCA_CoApplicants')){
                                        ocaData.Expiration_Timestamp__c = system.now().addhours(48);
                                        ocaData.Status__c = currentStatus != OCA_STATUS_SUBMITTED ? OCA_STATUS_WAITING_COAPPLICANTS : currentStatus;
                                    }else{
                                        // system.debug('in Submitted 1833');
                                        //US: 27124  if it is mexico status should be updated to DS Pending else submitted
                                        if(ocaData.Mexico_Business_type__c ==  true){
                                            ocaData.Status__c = OCA_STATUS_DOCUSIGN_PENDING;
                                        }
                                        else{
                                            ocaData.Status__c = OCA_STATUS_SUBMITTED;
                                        }
                                    }

                                }else if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
                                ocaData.Status__c = OCA_STATUS_SUBMITTED;
                                }
                                    //ocaData.Dealer_Email__c = ocaData.Dealer_Name__r.Dealer_Email__c;
                                    //ocaData.Dealer__c = ocaData.Dealer_Name__r.Name;
                                    //ocaData.Secondary_Dealer_Email__c = ocaData.Dealer_Name__r.Secondary_Dealer_Email__c;
                                    //ocaData.TM_Email__c = ocaData.Dealer_Name__r.TM_Email__c;
                             if(DealerInfo != null && !String.isblank(DealerInfo.TM_Email__c)){
                                         ocaData.TM_Email__c = DealerInfo.TM_Email__c;
                                     }
                                      if(DealerInfo != null && !String.isblank(DealerInfo.Dealer_Email__c)){
                                         ocaData.Dealer_Email__c = DealerInfo.Dealer_Email__c;
                                     }
                                      if(DealerInfo != null && !String.isblank(DealerInfo.Secondary_Dealer_Email__c)){
                                         ocaData.Secondary_Dealer_Email__c = DealerInfo.Secondary_Dealer_Email__c;
                                     }
                                      if(DealerInfo != null && !String.isblank(DealerInfo.Name)){
                                         ocaData.Dealer__c = DealerInfo.Name;
                                     }
                            }
                    // ocaData.IsReviewed__c = true;
                   
                    //update ocaData; 
            //added (Security changes) CRUD
           // Checkmarx changes for US21809 -- START            
            List<Online_Credit_Application__c> lstOCAUpdate = new List<Online_Credit_Application__c>{ ocaData };
            SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, lstOCAUpdate);
            update securityDecisionOCAUpdate.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(ocaData);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionOCAUpdate.getRecords());
            // Checkmarx changes for US21809 -- END       

            responseWrapper.oca = getOCAById(ocaData.Id);
            responseWrapper.ocaOwners = ocaOwners;
            
            if((GC_OCA_Utils.isThisOCAOfCatCardType(ocaData))||(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID))){
                // System.debug('Callout for catCard:isThisOCAOfCatCardType');
            //if(GC_OCA_Utils.isThisOCASubmitted((ocaData))){
                    // System.debug('Callout for catCard:isThisOCASubmitted');
                // if it is mexico create a new method to call edocs. and docu sign later on else performcatcardcalllout async
                // GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                if(ocaData.Mexico_Business_type__c ==  true && ocaData.Status__c == OCA_STATUS_DOCUSIGN_PENDING){
                    GC_OCA_Utils.performSignatureProcess(ocaData.id, true);
                    //GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true); // Remove later if needed - added for testing to help desi to test tysy
                }
                else{
                    if(GC_OCA_Utils.isThisOCASubmitted((ocaData)) && (!ocaData.OCA_Locale__c.contains('_CA') || GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID))){
                        GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                    }
                }
            //}
            }
            else if(GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)){
                // System.debug('Callout for Dual:');
                GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                SF2CSService(opp.Id, ocaData.id);
            }
            else{
                 // System.debug('Callout for Retail:');
                 SF2CSService(opp.Id, ocaData.id);
            }
        }
        catch (DmlException e) {
            Database.rollback(sp);
            responseWrapper.oca = getOCAById(ocaData.Id);
            String errorMessage =e.getStackTraceString();
           createSubmitAppFailErrorCase(ocaData,errorMessage);
           // System.debug('getMessage====>' + e.getMessage()); 
           // System.debug('errorMessage====>' + errorMessage); 
            // // throw e;
        }
        return responseWrapper;
    }

    //without sharing so that Encrypted_String__c which is not allowed to the customer user can be written for oca co applicant
    private static void updateEncryptStringToOwner(list<Online_Credit_Application_Owner__c> ocaOwners, Online_Credit_Application__c ocaData )
    { 
        
           // if submitter is the first owner, mark owner as signed before updating oca status to prevent additional email
            if(!ocaOwners.isEmpty()){
                list<Online_Credit_Application_Owner__c> updatedOwner = new list<Online_Credit_Application_Owner__c>();
                    for (Online_Credit_Application_Owner__c o: ocaOwners){
                        string primeName = '';
                        if (o.Is_Primary__c == true){
                            o.Signed__c = true;
                            primeName = o.Contact__r.Name;
                            updatedOwner.add(o);
                        }
                        // added condition for mx so that additional owner can be signed before submitted.
                        else 
                        if((o.Is_Primary__c == false && o.Related_Party_Type__c != '' 
                        && (o.Co_Applicant_Type__c == '' || o.Co_Applicant_Type__c == null)) 
                        && ocaData.Mexico_Business_type__c == true)
                        {
                            o.Signed__c = true;
                            updatedOwner.add(o); 
                        }
                        else{
                            o.Encrypted_String__c = GC_OnlineCreditAppController.encryptString(o);
                            o.Primary_Applicant_Name__c =  primeName;
                            o.User_Locale__c = GC_Utility.currentUser.Portal_locale__c;
                            updatedOwner.add(o);
                        }
                    }
                //update updatedOwner;
                // Checkmarx changes for US21809 -- START
                
                //SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updatedOwner);
                //update securityDecisionOwnerUpdate.getRecords();
                Database.update(updatedOwner, true, AccessLevel.SYSTEM_MODE); //without sharing so that Encrypted_String__c which is not allowed to the customer user can be written for oca co applicant
          
                // Checkmarx changes for US21809 -- END
            }
    }     

    @AuraEnabled
    public static List<PicklistOption> getBusinessTypesList() {
        List<PicklistOption> options = new List<PicklistOption>();
        Schema.DescribeFieldResult fieldResult = Account.Business_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            options.add(new PicklistOption(p.getValue(), p.getLabel()));
        }
        return options;
    }

    @AuraEnabled
    public static List<PicklistOption> getCountryList() {
        List<PicklistOption> options = new List<PicklistOption>();
        Schema.DescribeFieldResult fieldResult = Contact.Country_of_Residence_Global_Picklist__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            options.add(new PicklistOption(p.getValue(), p.getLabel()));
        }

        return options;
    }
    
    @AuraEnabled
    public static list<State_or_Territory__c> getDLStateList() {
        String countryName = GC_Utility.currentUser.Portal_Country__c;
        
        TA_Country__c country =  GC_Utility.getCountrySettings(countryName);
        list<State_or_Territory__c> statelist = [select id, name,
        Abbreviation__c from State_or_Territory__c  where country__r.country_code__c =: countryName WITH USER_MODE order by name ]; //user mode added (Security changes)
        // system.debug('state list = ' + statelist);
       
        return statelist;
    }
    
    
    @AuraEnabled
    public static countrySettingsWrapper getCountrySettings (String countryName) {
        // system.debug('countryName*/*/*/*/*/*/*/*/*' + countryName);
        
        TA_Country__c country =  GC_Utility.getCountrySettings(countryName);
        list<State_or_Territory__c> statelist = [select id, name, Abbreviation__c from State_or_Territory__c  where country__r.country_code__c =: countryName WITH SECURITY_ENFORCED
         order by name];
        // system.debug('state list = ' + statelist);
        countrySettingsWrapper resultwrapper = new countrySettingsWrapper();
        resultwrapper.country = country;
        resultwrapper.states = statelist;
        //result.State_or_Territory__r = statelist;
        return resultwrapper;
    }
    
    public class countrySettingsWrapper{
        @AuraEnabled public TA_Country__c country {get; set;}
        @AuraEnabled public list<State_or_Territory__c> states {get; set;}
    }

    @AuraEnabled
    public static List<PicklistOption> getAccountIndustryList() {
        List<PicklistOption> options = new List<PicklistOption>();
        Schema.DescribeFieldResult fieldResult = Account.CIC_Code__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            options.add(new PicklistOption(p.getValue(), p.getLabel()));
        }
        // system.debug('options indus'+options);
        return options;
    }
     @AuraEnabled
    public static List <PicklistOption> getOCAIndustrycountry(){
        // system.debug('GC_Utility.currentUser.Portal_Country__c' + GC_Utility.currentUser.Portal_Country__c);
        return GC_OnlineCreditAppController.getOCAIndustry(GC_Utility.currentUser.Portal_Country__c);
    }
    
    public static List <PicklistOption> getOCAIndustry(String countryName) {
        // System.debug('countryName:' + countryName);

        TA_Country__c settings = GC_Utility.getCountrySettings(countryName);
        // system.debug('>>>>> settings' + settings);
        // system.debug('>>>>> settings.OCA_Industry__c' + settings.OCA_Industry__c);
        List <PicklistOption> options = new List <PicklistOption>();  
        String[] ple = settings.OCA_Industry__c.split(';');
        // system.debug('ple'+ple);
        Integer i = 0;
        for (i = 0; i < ple.size(); i++)
            options.add(new PicklistOption(ple[i], ple[i]));      
            // system.debug('options'+options);

        return options;
  }

    @AuraEnabled
    public static List<PicklistOption> getStateList() {
        List<PicklistOption> options = new List<PicklistOption>();
        Schema.DescribeFieldResult fieldResult = Asset__c.Auction_State__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            options.add(new PicklistOption(p.getValue(), p.getLabel()));
        }
        return options;
    }

    @AuraEnabled
    public static String getDealerLocatorLink(){
        return GC_Utility.getLocatorLink(GC_Utility.currentUser.Portal_Country__c, GC_Utility.currentUser.LanguageLocaleKey);
    }
     
     public static Online_Credit_Application__c getOCAById(Id ocaId) {
         // This is used for internal and dealer user PDF generation so contact filter check can not be added here  Sep 20, 2024
         Online_Credit_Application__c currOCA = new  Online_Credit_Application__c();
         List<Online_Credit_Application__c> currOCAList = [ Select Id,Name FROM Online_Credit_Application__c WHERE Id = :ocaId WITH USER_MODE];
         
         if(!currOCAList.isEmpty()){
             currOCA=  getOCAById(ocaId,true);
         }
         return currOCA;
     }






    private static Online_Credit_Application__c getOCAById(Id ocaId, boolean param) {
        Online_Credit_Application__c currOCA = [
                Select Id,OwnerId, Name, Account__c, ACN__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c, CurrencyIsoCode,Are_you_the_rewards_contact__c,Disable_addressField_Checkbox__c,Opportunity__c,Opportunity__r.SHOP_Order_Number__c,
                        FIEL_Serial_Number__c,Number_of_Employees__c,Total_Revenues_Turnover__c,Website__c, Are_you_oca_owner__c, Owner_type__c,Years_as_owner_of_the_business__c,Sent_to_eDocs_for_eSignature__c,Existing_Account__c,
                        Bankruptcy_Description__c,Ca_Id_Initiated__c, Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Total_Net_Asset_Position__c,Invoice_Requested__c,PD__c,CRR__c,Blaze_Classification__c,
                        Prior_Bankruptcy__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, PO_Required__c, Business_Type__c, toLabel(Business_Type__c) businessTypeLabel,Fiscal_Code__c,Years_of_Experience__c,
                        Dealer_Name__r.Name, Dealer_Name__r.BillingStreet, Dealer_Name__r.BillingCity, Dealer_Name__r.BillingState, What_is_the_machine_to_be_used_for__c,Screening_Primary_Contact__c,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c, 
                        Dealer_Name__r.BillingCountry, Dealer_Name__r.BillingPostalCode,Dealer_Name__r.Dealer_Main_Phone__c, Dealer_Name__r.Dealer_Email__c, Dealer_Name__r.Secondary_Dealer_Email__c, Dealer_Name__r.TM_Email__c,Dealer_Name__r.Dealer_MTSA_Signed__c, Dealer_Email__c, IsReviewed__c, last_saved_step__c, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,
                        Dealer__c,Primary_Contact_Name__c, OCA_Submitted_Date__c, OCA_Locale__c,Primary_Applicant_Email__c,Application_ID__c,Clear_ID_eID_Number__c,ID_Check_Complete__c,Mexico_Business_type__c,Application_Method__c, Marketing_Authorization__c,Cat_Card_Customer_Agreement_Acceptance__c,
                        Screening__c,Auto_Decision__c,Retail_Registry_ID__c,Account__r.Registry_ID__c,SoS_Status__c, Conditional_Approval_accepted__c,Original_Requested_Credit_Amount__c,Callouts_Completed__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
                        Pend_Reason_2__c,Pend_Reason_3__c,Commercial_Evidence_of_Bankruptcy__c,Commercial_Evidence_of_Collection__c,Pend_Reason_1__c,PayNet_High_Credit_on_File__c,Financial_Disclosure__c,Cat_Card_Promo_Code__c,Display_Dodd_Frank__c,Unsupported_Business_Types_Coapp__c,Conditional_Required__c,
                        PayNet_Number_of_Contracts_on_File__c,PayNet_MasterScore__c,Pay_History_Passed_Due__c,Retail_Pay_History__c,Commercial_Years_on_File_in_Bureau__c,Pend_Reason_4__c,Pend_Reason_5__c,Commercial_Evidence__c,Reason_for_Cat_Card__c,toLabel(Reason_for_Cat_Card__c) reasonforcatcardLabel,State_Incorporated__c,Business_Fax_Number_PaperApp__c,PayNet_Time_on_File__c,Additional_Authorized_User_Name_2__c , Additional_Authorized_User_Name_3__c ,
                        Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,Agree_to_terms__c,Retail_Account__c,LastModifiedById,
                        //Additional_Authorized_User_Name_2__c,Additional_Authorized_User_Name_3__c,
                        Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.Name, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
                        Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
                        Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,Third_Party_Name__c,Mortgage_Loan__c,
                        Business_Contact__r.MailingPostalCode, Dealer_Contact__c, Business_Contact__r.Middle_Name__c, Business_Contact__r.Portal_locale__c,CA_BillingState__c,
                        Business_Contact__r.Mobile_Country_Code__c,Financial_Disclosure_label__c,User_acting_in_own_name__c,Callouts_Incomplete__c,Business_Contact__r.AccountId,
                        Authorize_Application_Sharing__c,Dealer_T_Cs_Agreement__c,Dealer_T_Cs_Signature__c,Dealer_Sharing_Form_Submitted__c,
                       
                        Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
                        Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
                        Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,Account__r.Account_AR_Address__c,
                        Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet, Account__r.DCN__c,
                        Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                        Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,Account__r.Contact_Phone_3__c,
                        Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,Owner_1_Signed__c,
                        Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
                         /*** Date June 5, 2024, Commented by Anup for Security fix   **/
                       /* Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c, 
                        Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
                        Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c,*/
                        OCA_Saved_State_Index_Number__c,Dealer_Name__r.Phone,
                        
                        product_family__c, toLabel(product_family__c) familyLabel, Product_Price__c, dealer_name__c, isJointApp__c, Dealer_Terms_Accepted__c , Dealer_Salesperson__c, Equipment_Model__c, Machine_Operator__c,
                        product__r.Name, product__r.family, Recordtype.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Additional_Authorized_User_Name__c,
                        Business_Phone__c, Business_Phone_Country_Code__c,Retail_Account_Number__c,Active_Retail_Contract_Status__c,PastDueInvcP31Past24Months__c,PastDueInvcP61Past24Months__c,PastDueInvcP91Past24Months__c,TotalCtrctInvcPast36Months__c,PastDueRatePast36Months__c, PastDueRatePast12Months__c,
                        TotalCtrctInvcPast24Months__c,LastPastDueDate30__c,LastPastDueDate60__c,LastPastDueDate90__c,PastDueInvcP31Past12Months__c,PastDueInvcP61Past12Months__c,PastDueInvcP91Past12Months__c,PastDueInvcP91Past36Months__c,PastDueInvcP31Past36Months__c,PastDueInvcP61Past36Months__c,TotalCtrctInvcPast12Months__c,
                        // Added 'Business_Purpose_Declaration_Agreement__c' under story 65175 
                        Business_Purpose_Declaration_Agreement__c, //09-06-2025 //71917
                        Account__r.Sub_CIC_Code__c // Added for 66110
                FROM Online_Credit_Application__c 
                WHERE Id = :ocaId 
        ];

        // Find the country code for the shipping address from the saved full name
        currOCA.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(currOCA.Account__r.ShippingCountry));
        // system.debug('Screening field value'+currOCA.Screening__c);
        // system.debug('Retail_Pay_History__c field value'+currOCA.Retail_Pay_History__c);
        return currOCA;
    }

    public static List<Online_Credit_Application_Owner__c> getOwnersByOCAId(String ocaId) {
        List<Online_Credit_Application_Owner__c> allOwners = [
                SELECT Id, Name,Online_Credit_Application__c,Signed_Disclosure__c,Submitter_has_Owner_Information__c, Middle_Name__c,Occupation__c,
                        of_Ownership__c,Second_Last_Name__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,PrimaryApp_Date_Signed__c,PrimaryApp_IP_Address__c,
                        Drivers_Licence_Number__c, Medicare_ID__c, Drivers_License_Country__c, Drivers_License_State__c,Drivers_License_Card_Number__c,Country_of_Birth__c,Gender__c,Applicant_Serial_Number__c,
                        Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,National_ID_Passport__c,Track_Maximum_Number_of_Attempts__c,
                        Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,Related_Party_Type__c,
                        Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Screening__c,Consumer_Score__c,IDV_Mobile_Number__c,Document_Verification_Trust_Status__c,
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Email,Individual_Tax_Id__c,Title__c,
                        Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Consumer_Evidence_of_Bankruptcy__c,Consumer_Total_Revolving_Accounts__c,
                        Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c,Contact__r.MobilePhone, is_Primary__c,Consumer_Suits_Tax_Liens_Judgments__c,Contact__r.MailingAddress,
                      //  Encrypted_String__c, 
                        Primary_Applicant_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, User_Locale__c, Contact__r.Mobile_Country_Code__c,
                        Business_Email__c, CS_Relationship_Type__c,Co_Applicant_Type__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c,First_Name__c,Last_Name__c,Contact__r.Middle_Name__c
                FROM Online_Credit_Application_Owner__c
                WHERE Online_Credit_Application__c = :ocaId WITH USER_MODE
        ];
        return allOwners;
    }
    @AuraEnabled
    public static UpdatedOCAWrapper getUpdatedOCAInfo(Id ocaId, string child) {
        // system.debug('oca id = ' + ocaId);
        // system.debug('child = ' + child);
        UpdatedOCAWrapper result = new UpdatedOCAWrapper();
        Online_Credit_Application__c oca = getOCAById (ocaId);        
        result.updatedOCA = oca;
        list<Online_Credit_Application_Owner__c> ownerlist = getUpdatedOwnerList(oca, child);
        if (oca.Are_you_oca_owner__c == true){
         
            result.ownerList = ownerlist;
            // System.debug('in 1889'+ownerlist);
        
            //added by ankita to delete owner record if are you owner is true
            if(oca.Mexico_Business_type__c == true){
                list<Online_Credit_Application_Owner__c> deletePrimeOwner = [select id from Online_Credit_Application_Owner__c 
                where Online_Credit_Application__c = :oca.Id and is_Primary__c = false and Related_Party_Type__c ='Primary' WITH SECURITY_ENFORCED
                ];
               if(deletePrimeOwner.size() > 0){
                SObjectAccessDecision securityDecisionPO = Security.stripInaccessible(AccessType.UPDATABLE, deletePrimeOwner);                    
                delete securityDecisionPO.getRecords();
                //Confirm Before and After results are the same
                // System.debug('Before Security Strip');
                // System.debug(securityDecisionPO);
                // System.debug('After Security Strip');
                // System.debug(securityDecisionPO.getRecords());
               }
           
            }
        }else{
            // System.debug('in 1890');
            if(oca.Mexico_Business_type__c == true){
                list<Online_Credit_Application_Owner__c> updateOwnerlist = new  list<Online_Credit_Application_Owner__c>();
              for(Online_Credit_Application_Owner__c o:ownerlist){
              
                if(o.Related_Party_Type__c == 'Owner1' && o.is_Primary__c == true){
                o.Is_Primary__c = false;
                updateOwnerlist.add(o);
                }
                SObjectAccessDecision securityDecisionownerToUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updateOwnerlist);
                update securityDecisionownerToUpdate.getRecords();
              }
            }else{
            list<Online_Credit_Application_Owner__c> deletePrimeOwner = [select id from Online_Credit_Application_Owner__c 
                                                                   where Online_Credit_Application__c = :oca.Id and is_Primary__c = true WITH SECURITY_ENFORCED
                                                                   ];
            if(deletePrimeOwner.size() > 0){
            
                // delete deletePrimeOwner;
                // Checkmarx changes for US21809 -- START
                //delete [SELECT Id From Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :ocaData.Id];                    
                //Remove inaccesible fields
                SObjectAccessDecision securityDecisionPO = Security.stripInaccessible(AccessType.UPDATABLE, deletePrimeOwner);                    
                delete securityDecisionPO.getRecords();
                //Confirm Before and After results are the same
                // System.debug('Before Security Strip');
                // System.debug(securityDecisionPO);
                // System.debug('After Security Strip');
                // System.debug(securityDecisionPO.getRecords());
                // Checkmarx changes for US21809 -- END
            }
             }
            list<Online_Credit_Application_Owner__c> ownerlistToReturn;
            //added by ankita to get all owner data for MX
            if(oca.Mexico_Business_type__c == true){
                ownerlistToReturn  = getOwnerlistForMx(oca);
            }else{
                ownerlistToReturn = getUpdatedOwnerList(oca, child);
            }
            // System.debug('in 1910'+ownerlistToReturn);
            result.ownerList = ownerlistToReturn;
        }
        string country = '';
        if (oca.Business_Contact__r.MailingCountry!= null && oca.Business_Contact__r.MailingCountry!=''){
            country = oca.Business_Contact__r.MailingCountry;
        }
        else if (oca.Account__r.BillingCountry != null){
            country = oca.Account__r.BillingCountry;
        }else{
            list<User> UserCountry = [select portal_country__c from User where id =:userinfo.getUserId() WITH SECURITY_ENFORCED
            ];
            
            if (UserCountry.size()>0){
                country = UserCountry[0].portal_country__c;
            }
        }
        list <State_or_Territory__c> stateList = [select Name, Abbreviation__c FROM State_or_Territory__c 
                                                      where Country__r.Country_Code__c =: country WITH USER_MODE //user mode added (Security changes)
                                                      ORDER BY Name];
            result.stateList = stateList;        
        return result;
    }

    @AuraEnabled
    public static list<Online_Credit_Application_Owner__c> queryOwnerList (Id ocaId, boolean isPrimary){
        list<Online_Credit_Application_Owner__c> result = new list<Online_Credit_Application_Owner__c>();
        
        //GC_OCA_Primary_Applicant owner query list
        string query = 'SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c, Middle_Name__c,';
        query = query + 'of_Ownership__c,Title__c,Second_Last_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,';
        query = query + 'Drivers_Licence_Number__c, Medicare_ID__c, Drivers_License_Country__c, Drivers_License_State__c,Drivers_License_Card_Number__c,Country_of_Birth__c,Gender__c,Occupation__c,Applicant_Serial_Number__c,';
        query = query + 'Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,';
        query = query + 'Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,';
        query = query + 'Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,PrimaryApp_Date_Signed__c,PrimaryApp_IP_Address__c,';
        query = query + 'Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Middle_Name__c, Contact__r.Email,';
        query = query + 'Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Individual_Tax_Id__c, Contact__r.Title,';
        query = query + 'Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c, is_Primary__c,contact__r.Mobile_Country_Code__c, contact__r.mobilePhone, ';
        query = query + 'recordtype.Name, Business_Email__c, Business_Name__c, Co_Signer_Type__c, Co_Applicant_Type__c, First_Name__c, Last_Name__c,Related_Party_Type__c,National_ID_Passport__c, ';
        query = query + 'Primary_Applicant_Name__c,Signed_Disclosure__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c, User_Locale__c, ToLabel(Co_Applicant_Type__c) coAppLabel, isJointAppCoapp__c ';
        query = query + 'FROM Online_Credit_Application_Owner__c ';
        query = query + 'WHERE Online_Credit_Application__c = ';
        query = query + '\''+   String.escapeSingleQuotes(ocaId) +'\'';
        if (isPrimary){
            query = query + ' and is_Primary__c = true ';
        }
        query = query + 'WITH USER_MODE order by is_Primary__c desc, Co_Applicant_Type__c asc';
        if (isPrimary){
            query = query + ' limit 1';
        }
        
        
        result = database.query(query);
        //  Map<String,Online_Credit_Application_Owner__c> resultMap= new Map<String,Online_Credit_Application_Owner__c> {};
        List<Online_Credit_Application_Owner__c>  newList = new List<Online_Credit_Application_Owner__c> ();
         if(!result.isEmpty()){
            List<Online_Credit_Application_Owner__c>  updatedOwnerList = getUpdatedOwnerLists(ocaId,isPrimary);
          // for(Online_Credit_Application_Owner__c oca : updatedOwnerList){
            //    Online_Credit_Application_Owner__c ocaOwner = resultMap.get(oca.Id);
               // ocaOwner.of_Ownership__c = oca.of_Ownership__c;
              //  newList.add(oca);
          //  }
               newList = updatedOwnerList;
         }
       
        
        return newList;
    }
    private static List<Online_Credit_Application_Owner__c> getUpdatedOwnerLists(Id ocaId, boolean isPrimary){
         //GC_OCA_Primary_Applicant owner query list
         list<Online_Credit_Application_Owner__c> result = new list<Online_Credit_Application_Owner__c>();
         string query = 'SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c, Middle_Name__c, Occupation__c, Applicant_Serial_Number__c,';
         query = query + 'of_Ownership__c,IDV_Mobile_Number__c,Document_Verification_Trust_Status__c,Track_Maximum_Number_of_Attempts__c,Title__c,Second_Last_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,';
         query = query + 'Drivers_Licence_Number__c, Medicare_ID__c, Drivers_License_Country__c, Drivers_License_State__c,Drivers_License_Card_Number__c,Country_of_Birth__c,Gender__c,';
         query = query + 'Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,PrimaryApp_Date_Signed__c,PrimaryApp_IP_Address__c,';
         query = query + 'Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,';
         query = query + 'Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,';
         query = query + 'Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Middle_Name__c, Contact__r.Email,';
         query = query + 'Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Individual_Tax_Id__c, Contact__r.Title,';
         query = query + 'Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c, is_Primary__c,contact__r.Mobile_Country_Code__c, contact__r.mobilePhone, ';
         query = query + 'recordtype.Name, Business_Email__c, Business_Name__c, Co_Signer_Type__c, Co_Applicant_Type__c, First_Name__c, Last_Name__c,Related_Party_Type__c,National_ID_Passport__c, ';
         query = query + 'Primary_Applicant_Name__c,Signed_Disclosure__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c, User_Locale__c, ToLabel(Co_Applicant_Type__c) coAppLabel, isJointAppCoapp__c ';
         query = query + 'FROM Online_Credit_Application_Owner__c ';
         query = query + 'WHERE Online_Credit_Application__c = ';
         query = query + '\''+   String.escapeSingleQuotes(ocaId) +'\'';
         if (isPrimary){
             query = query + ' and is_Primary__c = true';
         }
         query = query + '  order by is_Primary__c desc, Co_Applicant_Type__c asc';
         if (isPrimary){
             query = query + ' limit 1';
         }
         
         
         result = database.query(query);
         return result;
    }
        
    
    
    @AuraEnabled
    public static list<Online_Credit_Application_Owner__c> getUpdatedOwnerList(Online_Credit_Application__c oca, string child) {
       
        if([select count() from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: oca.Id and is_Primary__c = true]==1){
           
        }
        if (oca.Are_you_oca_owner__c == true && child == 'GC_OCA_Primary_Applicant' && [select count() from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: oca.Id and is_Primary__c = true]<1){
            Online_Credit_Application_Owner__c newOwner = new Online_Credit_Application_Owner__c();
            /*if (Schema.sObjectType.Online_Credit_Application_Owner__c.fields.Online_Credit_Application__c.isAccessible()) */newOwner.Online_Credit_Application__c = oca.Id;
            newOwner.Is_Primary__c = true;
            newOwner.Contact__c = oca.Business_Contact__c;
            /*
            
            if(oca.Owner_Type__c == 'Owner'){
                //newOwner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Owner').getRecordTypeId();
                //newOwner.Co_Applicant_Type__c = 'Owner';
            }else if(oca.Owner_Type__c == 'Principal'){
                //newOwner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Principal').getRecordTypeId();
                //newOwner.Co_Applicant_Type__c = 'Principal';
            }*/
            
            // Checkmarx changes for US21809 -- START
            //Remove inaccesible fields
            List<Online_Credit_Application_Owner__c> lstOCA = new List<Online_Credit_Application_Owner__c>{ newOwner };
            SObjectAccessDecision securityDecisionOCAInsert = Security.stripInaccessible(AccessType.CREATABLE, lstOCA);
            insert securityDecisionOCAInsert.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(newOwner);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionOCAInsert.getRecords());
            //insert newOwner;
            // Checkmarx changes for US21809 -- END
            
        }
        boolean isPrimary = false;
        if (child == 'GC_OCA_Primary_Applicant'){
            isPrimary = true;
        }
        list<Online_Credit_Application_Owner__c> ownerList = queryOwnerList(oca.id, isPrimary);
        
        list<Online_Credit_Application_Owner__c> updatedOwnerList = new List<Online_Credit_Application_Owner__c> ();
        
        for(Online_Credit_Application_Owner__c owner : ownerList){

            // if (owner.get('coAppLabel') != null){
            //     owner.Co_Applicant_Type__c = (String) owner.get('coAppLabel');
            // }

            if(oca.Owner_Type__c != owner.Co_Applicant_Type__c){
                
                if(oca.Owner_Type__c == 'Owner'){
                    //owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Owner').getRecordTypeId();
                    //owner.Co_Applicant_Type__c = 'Owner';
                }else if(oca.Owner_Type__c == 'Principal'){
                    //owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Principal').getRecordTypeId();
                    //owner.Co_Applicant_Type__c = 'Principal';
                }
                updatedOwnerList.add(owner);
                
            }
        }
        
        if(updatedOwnerList.size() > 0){
            // Checkmarx changes for US21809 -- START
            //Remove inaccesible fields
            SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updatedOwnerList);
            update securityDecisionOwnerUpdate.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(updatedOwnerList);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionOwnerUpdate.getRecords());
            //update updatedOwnerList;
            // Checkmarx changes for US21809 -- END
            ownerList = queryOwnerList(oca.id, isPrimary);
        }
        // system.debug('owner list = ' + ownerList);
        
        return ownerList;
    }
    @AuraEnabled
    public static list <CoApplicantWrapper> getApplicantList (Online_Credit_Application__c oca, boolean isPrimary){
        list <CoApplicantWrapper> result = new list <CoApplicantWrapper>();
        list <Online_Credit_Application_Owner__c> ownerList = queryOwnerList(oca.id, isPrimary);
        for (Online_Credit_Application_Owner__c o: ownerList){
            CoApplicantWrapper wrapper = new CoApplicantWrapper();
            wrapper.id = o.id;
            // system.debug('owner  id = ' + o.Id);
            // system.debug('owner contact id = ' + o.contact__c);
            // 85787: Remove Is Primary Check
            // if (o.Is_Primary__c == true && o.contact__C != null){
            if (o.contact__C != null){
                wrapper.Name = o.Contact__r.Name;
                // system.debug('i am here');
            }else if (o.contact__c == null){
                if (o.Co_Signer_Type__c == 'Individual' || o.Co_Applicant_Type__c == 'Individual' || o.Co_Applicant_Type__c == 'Owner' || o.Co_Applicant_Type__c == 'Principal'){
                    wrapper.Name = o.First_Name__c + ' ' + o.Last_Name__c;
                }else{
                    wrapper.Name = o.Business_Name__c;
                }
            }         
            wrapper.TypeAndPrecentage = (String)o.get('coAppLabel');
            if (o.Co_Applicant_Type__c == 'Owner'){
                string ownership = '-';
                if (o.of_Ownership__c != '' && o.of_Ownership__c != null){
                    ownership = o.of_Ownership__c;
                }
                wrapper.TypeAndPrecentage =  wrapper.TypeAndPrecentage + ' | ' + ownership + '%';
            }
            wrapper.isPrimary = String.valueof(o.is_Primary__c);
            wrapper.owner = o;
            result.add(wrapper);            
        }
        // system.debug('applicants result is:'+result);
        return result;
    }
    @AuraEnabled
    public static string deleteApplicant (Online_Credit_Application_Owner__c owner){
        string result;
        try {            
            if (owner.id != null){
                User currentUser = GC_Utility.currentUser;
                Online_Credit_Application__c allowedOCA = [SELECT Id, Business_Contact__c FROM Online_Credit_Application__c 
                                                           WHERE id = :owner.Online_Credit_Application__c 
                                                           AND Business_Contact__c = :currentUser.ContactId
                                                           WITH USER_MODE 
                                                           LIMIT 1];
                // check OCA sharing first. Only allow delete action on owners where the user does have share to the OCA of that owner. CSIRT #895
                // Checkmarx changes for US21809 -- START
                //Remove inaccesible fields
                if(allowedOCA != null){
                    List<Online_Credit_Application_Owner__c> lstOCAO = new List<Online_Credit_Application_Owner__c>{owner};
                        SObjectAccessDecision securityDecisionOCAO = Security.stripInaccessible(AccessType.UPDATABLE, lstOCAO);                    
                    delete securityDecisionOCAO.getRecords();
                    //Confirm Before and After results are the same
                    // System.debug('Before Security Strip');
                    // System.debug(lstOCAO);
                    // System.debug('After Security Strip');
                    // System.debug(securityDecisionOCAO.getRecords());
                    // delete owner;
                    // Checkmarx changes for US21809 -- END
                }
            }
            result = 'success';
        }catch (exception e){
            result = e.getMessage();
            throw e;
        }
        return result;        
    }
    @AuraEnabled
    public static string upsertApplicant (Online_Credit_Application_Owner__c owner, Id ocaId){
        string result;
        try {
            Online_Credit_Application__c allowedOCA = [SELECT ID FROM Online_Credit_Application__c
                                                       WHERE id =: ocaId
                                                       WITH USER_MODE
                                                       LIMIT 1];
            
            
            // only allow when allowedOCA is shared to the user CSIRT #895
            if (owner!= null && allowedOCA != null){
                owner.Online_Credit_Application__c = ocaId;
                if (owner.Co_Applicant_Type__c == 'Owner'){
                    owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Owner').getRecordTypeId();                            
                }else if (owner.Co_Applicant_Type__c == 'Principal'){
                    /*if(Schema.sObjectType.Online_Credit_Application_Owner__c.fields.RecordTypeId.isAccessible()) */owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Principal').getRecordTypeId();                            
                }else if (owner.Co_Signer_Type__c == 'Business'){
                    owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Business Co-Signer').getRecordTypeId();  
                }else if (owner.Co_Signer_Type__c == 'Individual'){
                    owner.RecordTypeId = Schema.SObjectType.Online_Credit_Application_Owner__c.getRecordTypeInfosByName().get('Individual Co-Signer').getRecordTypeId();
                }
                //upsert owner;
                // Checkmarx changes for US21809 -- START
                List<Online_Credit_Application_Owner__c> lstOwner = new List<Online_Credit_Application_Owner__c>{ owner };
                if (lstOwner.size()>0 && lstOwner != null){
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                        
                        SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, lstOwner);
                        SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
                       // upsert securityDecisionUpdate.getRecords();
                       //Confirm Before and After results are the same
                        // System.debug('Before Security Strip');
                        // System.debug(owner);
                        // System.debug('After Security Strip');
                        // System.debug(securityDecisionUpdate.getRecords());
                        
                        
                       // Insert new contact as part of MC  
                        
                database.upsertresult[] results = database.upsert(securityDecisionUpdate.getRecords(),false);
                // system.debug('Check Result Return Value' + results);
                  List<Contact> ContacttoInsert = new list<Contact>();
         List<Online_Credit_Application_Owner__c> ownerstoupdate = new list<Online_Credit_Application_Owner__c>();
         map<Id,Id> AccountId = new Map<Id,Id>();
          List<id> OwnerIds = new list<id>();
         NoSharingDML dml = new NoSharingDML();
        Id contactownerid = dml.getDefaultWorkflowUserId();
         for(Online_Credit_Application__c oca: [Select Id,account__c From Online_Credit_Application__c where Id = : ocaId                                                                                                 
                                                                                                         with user_mode]){if(oca.Account__c!=null) AccountId.put(oca.id,oca.Account__c);}
            for(Integer i=0;i<results.size();i++)
                 {      
                  
                 if(results[i].isSuccess()) OwnerIds.add(results[i].getId());
                 Online_Credit_Application_Owner__c o = lstOwner[i];
                id acctid = AccountId.get(o.Online_Credit_Application__c);
                contact newcontact = new contact();
                if (o.Co_Applicant_Type__c == 'Business'){
                    newcontact.FirstName =  o.Business_Name__c;
                    newcontact.AccountId = acctid;
                    newcontact.LastName = 'Co-Signer';                    
                   } else{
                       newcontact.AccountId =acctid;
                  newcontact.FirstName =  o.First_Name__c;
                  newcontact.LastName = o.Last_Name__c; 
   				newcontact.Middle_Name__c = o.Middle_Name__c;
                }
                //newcontact.OwnerId = GP_Properties__c.getInstance('Caterpillar Financial User').Value__c ;
                newcontact.ownerid = contactownerid;
                newcontact.Email = o.Business_Email__c;
                newcontact.Contact_Type__c = 'Customer'; 
                newcontact.Role__c = 'Guarantor (Decision Maker/Influencer)'; 
                newcontact.Title = 'Guarantor'; 
               ContacttoInsert.add(newcontact);
               // OwnerIds.add(o.id);
             }
            if(!ContacttoInsert.isEmpty() && OwnerIds.size() > 0){
                
                  dml.insertcontacts(contacttoinsert);
                 //insert ContacttoInsert;
                
                for(Integer j=0;j<ContacttoInsert.size();j++){
                    ownerstoupdate.add(new Online_Credit_Application_Owner__c(
                       Id= OwnerIds[j],
                      Contact__c = ContacttoInsert[j].Id));
                   
                }
                if(!ownerstoupdate.isEmpty()) //update ownerstoupdate;
                     dml.updateOwners(ownerstoupdate);
               
              
            	}    
                    }
                }
                // Checkmarx changes for US21809 -- END 
               
              
                
 
                
                
            }
            result = 'success';
        }catch (exception e){
            result = e.getMessage();
            throw e;
        }
        return result;        
    }
    
    
    public class UpdatedOCAWrapper{
        @AuraEnabled public Online_Credit_Application__c updatedOCA {get; set;}
        @AuraEnabled public list<Online_Credit_Application_Owner__c> ownerList {get; set;}
        @AuraEnabled public list<State_or_Territory__c> stateList {get; set;}
    }

    public class CoApplicantWrapper{
        @AuraEnabled public Id id {get;set;}
        @AuraEnabled public String Name {get;set;}
        @AuraEnabled public String TypeAndPrecentage {get;set;}   
        @AuraEnabled public String isPrimary {get;set;}
        @AuraEnabled public Online_Credit_Application_Owner__c owner {get; set;}
    }
    private static List<Account> getDealerInfo(Id accId) {
            List<Account> dealerList = [Select Id,Dealer_Email__c,TM_Email__c,Secondary_Dealer_Email__c,Name from Account where  id = :accId];
            // system.debug('check v11'+accId +'--'+dealerList);
            return dealerList;
        }

    public static List<Online_Credit_Application_Owner__c> getOwnerByContactOCAId(Id ocaId, Id contactId) {
        List<Online_Credit_Application_Owner__c> owners = [
                SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c,Second_Last_Name__c,Applicant_Serial_Number__c,
                        of_Ownership__c, Title__c,Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,
                        Drivers_Licence_Number__c,Medicare_ID__c,Drivers_License_Card_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,
                        Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,PrimaryApp_Date_Signed__c,PrimaryApp_IP_Address__c,
                        Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,
                        Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Individual_Tax_Id__c,
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName, Contact__r.Email,Contact__r.Second_Last_Name__c,
                        Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,
                        Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c,contact__r.mobilePhone,is_Primary__c, contact__r.Mobile_Country_Code__c,
                        Primary_Applicant_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, 
                        User_Locale__c, Co_Applicant_Type__c,Politically_Exposed__c
                FROM Online_Credit_Application_Owner__c
                WHERE Online_Credit_Application__c = :ocaId
                AND Contact__c = :contactId WITH USER_MODE
        ];
        return owners;
    }

    // function returns minimum information on an oca owner... no secure fields
    public static List<Online_Credit_Application_Owner__c> getOwnersByOCAId_Minimal(Id ocaId) {
        List<Online_Credit_Application_Owner__c> allOwners = [
                SELECT Id, Name, Online_Credit_Application__c, Signed__c, Business_Email__c, Is_Primary__c, 
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c,
                        Contact__r.Email, Contact__r.Phone
                FROM Online_Credit_Application_Owner__c
                WHERE Online_Credit_Application__c = :ocaId
        ];
        return allOwners;
    }

    // function returns all the bank references for the specified OCA
    public static List<Online_Credit_Application_Bank_Reference__c> getBankReferencesByOCAId(Id ocaId){
        List<Online_Credit_Application_Bank_Reference__c> allBankReferences = [
                SELECT Id, Name, Online_Credit_Application__c, Bank_Name__c, Account_Number__c, Average_Balance__c,
                        Contact_First_Name__c, Contact_Last_Name__c, Contact_Number__c,Second_Last_Name__c
                FROM Online_Credit_Application_Bank_Reference__c
                WHERE Online_Credit_Application__c = :ocaId
        ];
        return allBankReferences;
    }

    @Future(callout=true)
    private static void SF2CSService(string oppid, string ocaid){
        //Deserialize the list and cast it to Service__c list.
        // System.debug('in 2862:');
        // Checkmarx changes for US21809 -- START
        String ocastatus;
        //if (Schema.sObjectType.Online_Credit_Application__c.isAccessible() ){
          // && Schema.sObjectType.Online_Credit_Application__c.fields.Status__c.isAccessible()) {
            ocastatus = [Select Status__c from Online_Credit_Application__c where Id = :ocaid WITH SECURITY_ENFORCED
                        ].Status__c;
        //}
        // Checkmarx changes for US21809 -- END
        // String ocastatus = [Select Status__c from Online_Credit_Application__c where Id = :ocaid].Status__c;
        // system.debug(ocastatus  + 'ocastatus ');
        if(ocastatus == OCA_STATUS_SUBMITTED){
            try {
                string webserviceResult = CS_SF2CS_Create.SFtoCSOpp(oppid, 'SFDC_OCA', '');
                // system.debug ('service call result = ' + webserviceResult);
            }
            catch (exception e) {
                throw e;    //update the Service__c
            }
        }
    }

    private static List<Online_Credit_Application_Owner__c> updateOCAWithPreviousOCAInfo(Online_Credit_Application__c oca) {
        List<Online_Credit_Application_Owner__c> copiedOwners = new List<Online_Credit_Application_Owner__c>();

        List<Online_Credit_Application__c> priorOCA = [
                SELECT Id, Bankruptcy_Description__c, Prior_Bankruptcy__c, Sales_Tax_Exempt__c, Recordtype.name
                FROM Online_Credit_Application__c
                WHERE Account__c = :OCA.Account__c
                AND Status__c IN :INACTIVE_OCA_STATUS_VALUES
                AND OwnerId = :Userinfo.getUserId() WITH SECURITY_ENFORCED
                ORDER BY LastModifiedDate DESC
                LIMIT 1
        ];

        if (!priorOCA.isEmpty()) {
            oca.Bankruptcy_Description__c = priorOCA[0].Bankruptcy_Description__c;
            oca.Prior_Bankruptcy__c = priorOCA[0].Prior_Bankruptcy__c;
            oca.Sales_Tax_Exempt__c = priorOCA[0].Sales_Tax_Exempt__c;

            List<Online_Credit_Application_Owner__c> priorOwners = getOwnerByContactOCAId(priorOCA[0].Id, GC_Utility.currentUser.ContactId);
            if(!priorOwners.isEmpty()){
                Online_Credit_Application_Owner__c newOwner = priorOwners[0].clone(false, true);
                newOwner.Signed__c = false;
                newOwner.Online_Credit_Application__c = null;
                copiedOwners.add(newOwner);
            }
        }

        return copiedOwners;
    }
     @testvisible
     private static String getSecretKey() {
        MCF_Secret_Key__mdt   settings = MCF_Secret_Key__mdt.getInstance('Coapp_Secret_key');
        return settings.SecretKey__c;
    }
    
    public static string encryptString (Online_Credit_Application_Owner__c owner){
                // system.debug('owner  owner' + owner);

        string result = '';
        string cryptoKeyString = getSecretKey();
        blob cryptoKey = blob.valueOf(cryptoKeyString);
        string dataString = owner.Business_Email__c+';'+owner.Id+';'+ system.now();
        Blob data = Blob.valueOf(dataString);
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, data); //Apex classes should use random IV/key - Security error
        result = EncodingUtil.base64Encode(encryptedData);
        return result;
    }

    /**
    * @author  dbacher, salesforce.com
    * @date 8/10/18
    *
    * @description Retrieve the Dealer Account for the Opporutnity
    * @param postalCode user's postal code
    *
    * @return Account, Dealer Account
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date       Developer   Description
    * -----------------------------------------------------------------------------
    * 8/10/18    dbacher     Initial Creation (US244)
    */
    public static String getSalesforceInstanceUrl() {  
       return URL.getSalesforceBaseUrl().toExternalForm();
    }
    // Does not contain PII and adding user_mode will break the Dealer Search and  Selection functionality 6/6/2024
    @AuraEnabled public static string getOCATabURL(){
        return GP_Properties__c.getInstance('OCA_Tab_Sublink').Long_Value__c;
    }

    // WARDISE_US_ENCRYPT_03/17/26: Proxy to MCF_EncryptionUtility for dealer search token signing
    @AuraEnabled
    public static String getsignedEncryption(String token) {
        return MCF_EncryptionUtility.getsignedEncryption(token);
    }

    @AuraEnabled
public static List<Account> dealerSearch (String token){
    List<Account> dealerAccountSearchResp = new List<Account> ();
    
    // Decrypt and validate the token
    String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
    
    // Parse the JSON payload
    Map<String, Object> payloadMap;
    payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
    
    // Extract values from payload
    String SearchText = (String) payloadMap.get('SearchText');
    String countryCode = (String) payloadMap.get('countryCode');
    
    if (countryCode == 'GB'){
        countryCode = 'UK';
    }
    countryCode = countryCode + '%';
    try {
        String searchTextStr = String.escapeSingleQuotes(SearchText);
        String countryCodeStr = String.escapeSingleQuotes(countryCode);     
        list<list<SObject>> searchlist = [FIND :searchTextStr IN NAME FIELDS
                        RETURNING Account(name, id, dealer_code_del__c, Dealer_Main_Phone__c, Dealer_Email__c, Enrolled_in_Pilot_Program__c,
                                           dealer_code_short__c, Billingstreet, billingcity, billingstate, Billingpostalcode, Country__c, Phone where recordtype.name like'%dealer%'
                                           and supplier_number__c != null and source__c like :countryCodeStr and (dealer_code_del__c like '____'
                                                 or dealer_code_short__c like '____') and Enabled_for_OCA__c = true)];
        dealerAccountSearchResp = ((List<Account>)searchList[0]);
        
    } catch( System.Exception e) {  
         // System.debug('ERROR: '+ e);  
         throw e;  
   }  
    return dealerAccountSearchResp;
}
   
    
    public class dealerSearchWrapper{
        @AuraEnabled public list<searchedItem> autoSuggestResults = new list<searchedItem>();
        public dealerSearchWrapper() {
            
        }
    }
    public class searchedItem{
        @AuraEnabled public string name {get;set;}
        @AuraEnabled public string Id {get; set;}
        @AuraEnabled public string BillingCity {get; set;}
        @AuraEnabled public string BillingState {get; set;}
    }
    
    public class dealerAccountWrapper{
        @AuraEnabled public list<dealerWrapper> dealerAccounts {get; set;}
        @AuraEnabled public Boolean dealerAccountResult {get; set;}
    }
    public class dealerWrapper{
        @AuraEnabled public Account dealer {get;set;}
        @AuraEnabled public string dealerAddress {get; set;}
        @AuraEnabled public string dealerCity {get; set;}
        @AuraEnabled public string dealerState {get; set;}
        @AuraEnabled public string dealerCountry {get; set;}
        @AuraEnabled public string dealerCountryCode {get; set;}
        @AuraEnabled public string dealerPostal {get; set;}
        @AuraEnabled public string distance {get; set;}
        @AuraEnabled public string phone {get; set;}
        @AuraEnabled public string unit {get; set;}
        @AuraEnabled public string dealerSFDCAddress {get; set;}
    }
    @Testvisible @AuraEnabled
    public static dealerAccountWrapper locateDealerAccount(String postalCode) {
        dealerAccountWrapper wrapper = new dealerAccountWrapper ();
        //Account dealerAccount = new Account();
        wrapper.dealerAccounts = new list<dealerWrapper>();
        wrapper.dealerAccountResult = false;
        Set<ID> addedAccounts = new Set<ID>();
       

        //System.debug('Postal Code: ' + postalCode);

        //try {
            OCA_DealerLocatorAPI.Response response = OCA_DealerLocatorAPI.getDealerData(postalCode);
            // System.debug('###response'+response.dealers);
            String country = GC_Utility.currentUser.Portal_Country__c+ '%';
            // system.debug('dealer Portal_Country__c = ' + country);
            list<string> dealerCodes = new list<string>();
            //list<string> ParentDealerCodes = new list<string>();
            for (OCA_DealerLocatorAPI.responseDealer d: response.dealers){
                string dealerCode = d.dealerCode;
                string parentDealerCode = d.parentDealerCode;
                dealerCodes.add(dealerCode);
                dealerCodes.add(parentDealerCode);
            }
            // system.debug('dealer codes = ' + dealerCodes);
        
            //dealerCode = response.dealerCode;
            //string parentDealerCode = response.parentDealerCode;
            string query = '';
            list<Account> accounts = new list<Account>();
            //system.debug('dealer code ********' + response.dealerCode);
            //system.debug('parent dealer code ********' + response.parentDealerCode);
            //system.debug('country ********' + country);
            if (country == 'GB%'){
                country = 'UK%';
            }
            String safeCountry = String.escapeSingleQuotes(country); // US: 105822
            if (dealerCodes.size()>0){
                query = 'SELECT Id, Name, Dealer_Code_del__c, Dealer_Main_Phone__c, Dealer_Email__c,Dealer_Code_Short__c, Supplier_Number__c, BillingStreet, BillingCity, BillingState, BillingCountry, Billing_Country_OCA__c, BillingPostalCode';
                query = query + ' FROM Account WHERE Dealer_Code_del__c IN: dealerCodes';
                query = query + ' AND Enabled_for_OCA__c = TRUE AND Supplier_Number__c != null';
                query = query + ' AND SOURCE__c LIKE :safeCountry '; 
                accounts = Database.query(query);
            }         
            /*if (accounts.size()<1 && String.isNotBlank(response.parentDealerCode)){
                query = 'SELECT Id, Name, Dealer_Code_del__c, Dealer_Code_Short__c, Supplier_Number__c, BillingStreet, BillingCity, BillingState, BillingCountry, Billing_Country_OCA__c, BillingPostalCode';
                query = query + ' FROM Account WHERE Dealer_Code_del__c = : parentDealerCode';
                query = query + ' AND Enabled_for_OCA__c = TRUE AND Supplier_Number__c != null';
                query = query + ' AND SOURCE__c LIKE :country limit 1'; 
                accounts = Database.query(query);
            }*/
            // system.debug('dealer account list = ' + accounts);
            if (accounts.size() > 0) {
                map<string, Account> dealerMap = new map<String, Account>();
                for (Account a: accounts){
                    dealerMap.put(a.Dealer_Code_del__c, a);
                }
                // system.debug('dealer account map = ' + dealerMap);
                Account acct = new Account();
                for (OCA_DealerLocatorAPI.responseDealer d: response.dealers){
                    // system.debug('response dealer code = ' + d.dealerCode);
                    // system.debug('response parent dealer code = ' + d.parentDealerCode);
                    dealerWrapper dealWrap = new dealerWrapper();
                    // system.debug('dealer map lookup:  ' + d.dealerCode + ' -> ' + dealerMap.get(d.dealerCode));
                    // system.debug('parentdealer map lookup:  ' + d.parentDealerCode + ' -> '+ dealerMap.get(d.parentDealerCode));
                    if (dealerMap.get(d.dealerCode) != null){
                        // system.debug('got dealer code');
                        acct = dealerMap.get(d.dealerCode);                        
                    }else if (dealerMap.get(d.parentDealerCode) != null){
                        // system.debug('got parent dealer code');
                        // system.debug(dealerMap.get(d.parentDealerCode));
                        acct = dealerMap.get(d.parentDealerCode);
                    }
                    
                    if (acct.name != null){
                        dealWrap.dealer = acct;
                        dealWrap.dealerAddress = d.siteAddress;
                        dealWrap.dealerCity = d.siteCity;
                        dealWrap.dealerState = d.siteState;
                        dealWrap.dealerCountry = d.countryCode;
                        dealWrap.dealerCountryCode = d.countryCode;
                        dealWrap.dealerPostal = d.sitePostal;
                        dealWrap.phone = d.phone;
                        dealWrap.distance = d.distance;
                        dealWrap.unit = d.unit;
                        
                        string strAddress = '';
                        if(acct.Billingstreet != null){
                            strAddress = acct.Billingstreet;
                        }
                        if(acct.Billingcity != null){
                            if(strAddress == ''){
                                strAddress = acct.Billingcity;                                
                            }else{
                                strAddress += ', ' + acct.Billingcity;
                            }
                        }
                        if(acct.Billingstate != null){
                            if(strAddress == ''){
                                strAddress = acct.Billingstate;                                
                            }else{
                                strAddress += ', ' + acct.Billingstate;
                            }
                        }
                        if(acct.Billingcountry != null){
                            if(strAddress == ''){
                                strAddress = acct.Billingcountry;                                
                            }else{
                                strAddress += ', ' + acct.Billingcountry;
                            }
                        }
                        if(acct.Billingpostalcode != null){
                            if(strAddress == ''){
                                strAddress = acct.Billingpostalcode;                                
                            }else{
                                strAddress += ', ' + acct.Billingpostalcode;
                            }
                        }
                        dealWrap.dealerSFDCAddress = strAddress;
                        wrapper.dealerAccounts.add(dealWrap);
                    }
                    // System.debug('****dealerAccount: '+ wrapper.dealerAccounts);

                }
                /*dealerAccount = accounts[0];
                wrapper.dealerAccount = dealerAccount;
                dealerAccount.BillingStreet = response.siteAddress;
                dealerAccount.BillingCity = response.siteCity;
                dealerAccount.BillingState = response.siteState;
                dealerAccount.billingCountry = response.countryCode;
                dealerAccount.Billing_Country_OCA__c = response.countryCode;
                dealerAccount.BillingPostalCode = response.sitePostal;*/
                wrapper.dealerAccountResult = true;
            }
            // Fallback: v4 API returns dealers without dealerCode/parentDealerCode fields.
            // When no Account records match but the API returned valid dealer data, use API data directly.
            else if (response.dealers != null && response.dealers.size() > 0 && response.message == 'SUCCESS') {
                // system.debug('No Account match found — using API dealer data directly (v4 fallback)');
                for (OCA_DealerLocatorAPI.responseDealer d : response.dealers) {
                    dealerWrapper dealWrap = new dealerWrapper();
                    Account apiAccount = new Account();
                    apiAccount.Name = d.dealerName;
                    dealWrap.dealer = apiAccount;
                    dealWrap.dealerAddress = d.siteAddress;
                    dealWrap.dealerCity = d.siteCity;
                    dealWrap.dealerState = d.siteState;
                    dealWrap.dealerCountry = d.countryCode;
                    dealWrap.dealerCountryCode = d.countryCode;
                    dealWrap.dealerPostal = d.sitePostal;
                    dealWrap.phone = d.phone;
                    dealWrap.distance = d.distance;
                    dealWrap.unit = d.unit;

                    string strAddress = '';
                    if (d.siteAddress != null) strAddress = d.siteAddress;
                    if (d.siteCity != null) strAddress += (strAddress == '' ? '' : ', ') + d.siteCity;
                    if (d.siteState != null) strAddress += (strAddress == '' ? '' : ', ') + d.siteState;
                    if (d.countryCode != null) strAddress += (strAddress == '' ? '' : ', ') + d.countryCode;
                    if (d.sitePostal != null) strAddress += (strAddress == '' ? '' : ', ') + d.sitePostal;
                    dealWrap.dealerSFDCAddress = strAddress;
                    wrapper.dealerAccounts.add(dealWrap);
                }
                wrapper.dealerAccountResult = true;
                // System.debug('v4 fallback: returned ' + wrapper.dealerAccounts.size() + ' dealers from API data');
            }
            /*
            if (String.isNotBlank(response.dealerCode) && (country == 'GB%')) {
            // system.debug('I am here');
                List<Account> accounts = [
                        SELECT Id, Name, Dealer_Code_del__c, Dealer_Code_Short__c, Supplier_Number__c, BillingStreet, BillingCity, BillingState, BillingCountry, Billing_Country_OCA__c, BillingPostalCode
                        FROM Account
                        WHERE Dealer_Code_del__c = :response.dealerCode AND Enabled_for_OCA__c = TRUE
                        AND Supplier_Number__c != null AND SOURCE__c LIKE 'UK%' 
                        LIMIT 1
                ];

                if (accounts.size() > 0) {
                    dealerAccount = accounts[0];
                    wrapper.dealerAccount = dealerAccount;
                    dealerAccount.BillingStreet = response.siteAddress;
                    dealerAccount.BillingCity = response.siteCity;
                    dealerAccount.BillingState = response.siteState;
                    dealerAccount.billingCountry = response.countryCode;
                    dealerAccount.Billing_Country_OCA__c = response.countryCode;
                    dealerAccount.BillingPostalCode = response.sitePostal;
                    wrapper.dealerAccountResult = true;
                }
            }
            else if (String.isNotBlank(response.dealerCode)) {                
                List<Account> accounts = [
                        SELECT Id, Name, Dealer_Code_del__c, Dealer_Code_Short__c, Supplier_Number__c, BillingStreet, BillingCity, BillingState, BillingCountry, Billing_Country_OCA__c, BillingPostalCode
                        FROM Account
                        WHERE Dealer_Code_del__c = :response.dealerCode AND Enabled_for_OCA__c = TRUE
                        AND Supplier_Number__c != null AND SOURCE__c LIKE :country  
                        LIMIT 1
                ];

                if (accounts.size() > 0) {
                    dealerAccount = accounts[0];
                    wrapper.dealerAccount = dealerAccount;
                    wrapper.dealerAccountResult = true;
                }
            }          
            else if (String.isNotBlank(response.parentDealerCode)) {
                List<Account> accounts = [
                    SELECT Id, Name, Dealer_Code_del__c, Dealer_Code_Short__c, Supplier_Number__c, BillingStreet, BillingCity, BillingState, BillingCountry, Billing_Country_OCA__c, BillingPostalCode
                    FROM Account
                    WHERE Dealer_Code_del__c = :response.dealerCode AND Enabled_for_OCA__c = TRUE
                    AND Supplier_Number__c != null AND SOURCE__c LIKE :country 
                    LIMIT 1
                ];

                if (accounts.size() > 0) {
                    dealerAccount = accounts[0];
                    wrapper.dealerAccount = dealerAccount;
                    wrapper.dealerAccountResult = true;
                }
            }*/
        //}
        //catch (Exception e) {
            //System.debug('DealerLocatorAPI failed!');
            //System.debug(e.getMessage());
            //System.debug(e.getStackTraceString());
        //}
        // System.debug('****>>>>dealerAccount: '+ wrapper.dealerAccounts);
        return wrapper;
    }

    public static String getBillingCountryFullName(String billingCountryCode){
        String billingCountryFullName;
            // system.debug('billingCountryFullName' + billingCountryFullName);
            // system.debug('billingCountryCode' + billingCountryCode);


       /* Schema.DescribeFieldResult fieldResult = Contact.Country_of_Residence_Global_Picklist__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            // if the code matches the value from the picklist, set that as the full country name and break the loop
            if(p.getValue().equalsIgnoreCase(billingCountryCode)){
                billingCountryFullName = p.getLabel().toUpperCase();
                break;
            }
        }*/ 
        
     billingCountryFullName = billingCountryCode;
        
            // system.debug('billingCountryFullName++++++++++++++' + billingCountryFullName);

        return billingCountryFullName;
    }

    public static String getBillingCountryCode(String billingCountryFullName){
        String billingCountryCode;
            // system.debug('billingCountryCode*************' + billingCountryCode);
            // system.debug('billingCountryFullName*********' + billingCountryFullName);

     /*   Schema.DescribeFieldResult fieldResult = Contact.Country_of_Residence_Global_Picklist__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for (Schema.PicklistEntry p : ple) {
            // if the code matches the value from the picklist, set that as the full country name and break the loop
            if(p.getLabel().equalsIgnoreCase(billingCountryFullName)){
                billingCountryCode = p.getValue().toUpperCase();
                break;
            }
        }*/
             billingCountryCode = billingCountryFullName;
                         // system.debug('billingCountryCode ++++++++++++++' + billingCountryCode);

        return billingCountryCode;
    }

    public static String convertBillingCountryForValidation(String billingCountry){
        // system.debug('billingCountry' + billingCountry );
        
        if(String.isNotBlank(billingCountry)) {
            billingCountry = billingCountry.toUpperCase();

            if (billingCountry.equalsIgnoreCase('Virgin Islands, British')) {
                billingCountry = 'BVI';
            }
            else if (billingCountry.equalsIgnoreCase('United Arab Emirates')) {
                billingCountry = 'UAE';
            }
            else if (billingCountry.equalsIgnoreCase('United Kingdom')) {
                billingCountry = 'GB';
            }
            else if (billingCountry.equalsIgnoreCase('United States')) {
                billingCountry = 'US';
            }
            else if (billingCountry.equalsIgnoreCase('Virgin Islands, US')) {
                billingCountry = 'USVI';
            }
            else if (billingCountry.equalsIgnoreCase('Japan')) {
                billingCountry = 'JP';
            }
            else if(billingCountry.equalsIgnoreCase('Saint Vincent and the Grenadines')){
                billingCountry = 'SVG';
            }
        }
        return billingCountry;
    }

    public static String unconvertBillingCountryForValidation(String billingCountry){
    // system.debug('billingCountry' + billingCountry );
        if(String.isNotBlank(billingCountry)) {
            if (billingCountry.equalsIgnoreCase('BVI')) { 
                billingCountry = 'BVI'; //Virgin Islands, British
            }
            else if (billingCountry.equalsIgnoreCase('UAE')) {
                billingCountry = 'UAE';
            }
            else if (billingCountry.equalsIgnoreCase('GB') || billingCountry.equalsIgnoreCase('UK')) {
                billingCountry = 'GB';
            }
            else if (billingCountry.equalsIgnoreCase('US')) {
                billingCountry = 'US';
            }
            else if (billingCountry.equalsIgnoreCase('USVI')) {
                billingCountry = 'USVI';
            }
            else if (billingCountry.equalsIgnoreCase('JP')) {
                billingCountry = 'JP';
            }
            else if(billingCountry.equalsIgnoreCase('SVG')){
                billingCountry = 'SVG';
            }
            else{
                //billingCountry = toTitleCase(billingCountry);
                billingCountry = billingCountry;
            }
        }
        return billingCountry;
    }

    private static Pattern wordPattern = Pattern.compile('\\w+');
    @TestVisible
    private static String toTitleCase(String s) {
        if (String.isBlank(s)) {
            return null;
        }

        Set<String> forceLower = new Set<String>{'of', 'the', 'for', 'and', 'a', 'to', 'at' ,'an', 'but', 'if', 'or', 'nor', 's'};
        Set<String> forceUpper = new Set<String>{'us'};
        String result = '';
        Integer i = 0;
        Matcher m = wordPattern.matcher(s);

        while (m.find()) {
            result += s.substring(i, m.start());
            String temp = m.group().toLowerCase();
            if(forceLower.contains(temp)){
                result += temp;
            }
            else if(forceUpper.contains(temp)){
                result += temp.toUpperCase();
            }
            else{
                result += temp.toLowerCase().capitalize();
            }
            i = m.end();
        }

        result += s.substring(i, s.length());

        return result;
    }

    public class PicklistOption implements GC_Aattributeable {
        @AuraEnabled
        public string label { get; set; }
        @AuraEnabled
        public string value { get; set; }

        public PicklistOption(string value, string label) {
            this.label = label;
            this.value = value;
        }
    }
    
    /*
        Method Name: createNewCase
        Description: This method is used to Create a new case
        Parameter  : 
    */
    @AuraEnabled
    Public static void createNewCase(String ocaDataJSONString){
        
     try{ 
        Online_Credit_Application__c objOCA = (Online_Credit_Application__c)JSON.deserialize(ocaDataJSONString, Online_Credit_Application__c.Class);
        // system.debug('objOCA==' +objOCA);
        // 10/17/2024  There are use cases where someone may want to create case without creating OCA hence adding blank check
        if(objOCA != null && !String.isblank(objOCA.Id)) {
            Boolean hasAccess = accessChecks(objOCA);
            if(hasAccess == false){
                // System.debug('no access to records-');
                return ;
            } 
        }
       
        String country = GC_Utility.currentUser.Portal_Country__c;
        // system.debug('country==' +country);

       /* list<CS_Error_Case_Creation__mdt> errorCase = [select Case_Queue__c, Case_Type__c,Country__c from CS_Error_Case_Creation__mdt 
                                                        where DeveloperName =:errorClause and
                                                         Country__c =: country];*/
     
        
        Set<String> queueNameSet = new Set<String>();
        
        queueNameSet.add('Australia CCC');
        queueNameSet.add('NEAME Sales Support');
        queueNameSet.add('France Credit Queue');
        queueNameSet.add('Canada CCC');
        queueNameSet.add(US_Cat_Card_Queue);
     
        Map<String, ID> mapCountryNameWithQueueId = new Map<String, ID>();
            
        List<Group> queueList = [ SELECT Id, Name from Group where Type = 'QUEUE' and NAME IN: queueNameSet WITH USER_MODE] ;//user mode added (Security changes)
        // system.debug('queueList==' +queueList);

        for(Group grp: queueList){
            if(grp.Name == 'Australia CCC'){
                mapCountryNameWithQueueId.put('AU', grp.Id);
            }
            if(grp.Name == 'NEAME Sales Support'){
                mapCountryNameWithQueueId.put('GB', grp.Id);
            }
            if(grp.Name == 'France Credit Queue'){
                mapCountryNameWithQueueId.put('FR', grp.Id);
            }
            if(grp.Name == 'Canada CCC'){
                mapCountryNameWithQueueId.put('CA', grp.Id);
            }
            if(grp.Name == US_Cat_Card_Queue){
                mapCountryNameWithQueueId.put('US', grp.Id);
            }
        }
        
        USER objUser = [SELECT ID, Contact.email from User where Id =: userinfo.getUserId() WITH SECURITY_ENFORCED
        ] ;
        // system.debug('objUser==' +objUser);

        Case objCase = new Case();
        objCase.RecordtypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(RECORD_TYPE_NAME).getRecordTypeId();
        objCase.Type = CASE_TYPE;
        objCase.Subject = CASE_SUBJECT;
        objCase.Country__c = objOCA.OCA_Locale__c;
        objCase.Description = CASE_DESCRIPTION;
        objCase.ContactId = objOCA.Business_Contact__c;
        objCase.OCA_Contact_Name__c = objOCA.Business_Contact__c;
        
        if(objUser.Contact.email != null){
            objCase.SuppliedEmail = objUser.Contact.email;
        }
        objCase.OCA_Number__c = objOCA.Id;
        
        if(mapCountryNameWithQueueId != null && mapCountryNameWithQueueId.containsKey(country)){
            objCase.OwnerId = mapCountryNameWithQueueId.get(country);
        }
       // insert objCase;
       // Checkmarx changes for US21809 -- START
        
        List<Case> lstCase = new List<Case>{ objCase };
        SObjectAccessDecision securityDecisionCaseInsert = Security.stripInaccessible(AccessType.CREATABLE, lstCase);
        insert securityDecisionCaseInsert.getRecords();
        
        // System.debug('Before Security Strip');
        // System.debug(objCase);
        // System.debug('After Security Strip');
        // System.debug(securityDecisionCaseInsert.getRecords());

        // Checkmarx changes for US21809 -- END
     }
     catch (Exception e) {
        // System.debug('check error case = '+e.getStackTraceString());
     }
    }// END OF METHOD - queryAllFields
    
    
    /*
        Method Name: queryAllFields
        Description: This method is used to return all fields of sObject 
        Parameter  : sObject API Name
    */
    Public static string queryAllFields(String strObjectAPIName){
        DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get(strObjectAPIName).getDescribe();
        List<String> fieldNames = new List<String>( describeResult.fields.getMap().keySet() );
        String queryFields = String.join( fieldNames, ',' );
        return queryFields;
    }// END OF METHOD - queryAllFields

// For Dealer PDF


    public static GC_OCA_DetailController.OCAInformationWrapper getApplicationByID(ID ocaID) {

        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();

        Online_Credit_Application__c ocaData = getOCAbyID(ocaID);

        // Find the country code for the shipping address from the saved full name
        ocaData.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(ocaData.Account__r.ShippingCountry));
        // system.debug(' ocaData.Account__r.ShippingCountry' +  ocaData.Account__r.ShippingCountry);

        //if business contact on existing record is not initialized, create a default new contact with logged in users info
        if (ocaData.Business_Contact__c == null) {
            User currentUser = GetUserByID(Userinfo.getUserId());
            Contact defaultBusinessContact = currentUser.Contact.clone(false, true);
            ocaData.Business_Contact__r = defaultBusinessContact;
        }
        responseWrapper.oca = ocaData;
        responseWrapper.ocaOwners = getOwnersByOCAId(responseWrapper.oca.Id);
        responseWrapper.ocaBankReferences = getBankReferencesByOCAId(responseWrapper.oca.Id);

        return responseWrapper ;
    }


    @AuraEnabled
    public static GC_OCALandingController.userResponse getRunningUser() {
       
       return GC_OCALandingController.getRunningUser();
    }

    public static User GetUserByID(ID userID){
    
        User theUser = [
                SELECT Id, ContactId, Contact.FirstName, Contact.LastName, Contact.Title, Contact.Email,
                        Contact.Phone, Contact.Fax, Contact.Account.RecordType.Name,Contact.Account.Account_AR_Address__c,
                        Contact.AccountId, Contact.Account.Industry, Contact.Account.Cust_Business_Start_Date__c,
                        Contact.Account.State_Incorporated__c,Contact.Account.Country_of_incorporation__c, Contact.Account.ShippingCountry, Contact.Account.ShippingStreet,
                        Contact.Account.ShippingCity, Contact.Account.ShippingState, Contact.Account.ShippingPostalCode,
                        Contact.Account.Shipping_County__c, Contact.Account.BillingCountry, Contact.Account.BillingStreet,Contact.Account.Registry_ID__c,
                        Contact.Account.BillingCity, Contact.Account.BillingState, Contact.Account.BillingPostalCode, Contact.Account.Billing_Country_OCA__c,
                        Contact.Account.Billing_County__c, Contact.Account.Name, Contact.Account.Doing_Business_As_if_any__c,
                        Contact.Account.Description, Contact.Account.Business_Type__c, Contact.Account.Customer_Classification__c, Contact.Account.Cust_DBA__c,
                        Contact.Account.CIC_Code__c, Contact.Account.OCA_Industry__c, Contact.Portal_Locale__c,Contact.Account.Sub_CIC_Code__c, Portal_Country__c
                FROM User
                WHERE Id = :userID //WITH SECURITY_ENFORCED
        ];

        return theUser;
    }

    @AuraEnabled
    public static string userPortalCountry(){
        try {
            return GC_Utility.currentUserCountry;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static void createSubmitAppFailErrorCase(Online_Credit_Application__c ocaData, String errorMessage) {
        Account acc =  GC_OCA_Utils.getAccountByID(ocaData.Account__c);
        GC_OCA_Utils.createSubmitAppFailErrorCase(acc,ocaData,errorMessage);
    }
    
     public static String callOutResponse(){
        
      String response ='abc';
         
        return  response;
     }

     //Added by ashwini for conditional approval database update.
     @AuraEnabled
     public static Online_Credit_Application__c conditionalApprovalDatabaseUpdate(Id ocaId, Boolean acceptLimitButtonPressed) {
        // System.debug('acceptLimitButtonPressed'+acceptLimitButtonPressed);
       // Online_Credit_Application__c ocaRec = (Online_Credit_Application__c)JSON.deserialize(ocaDataJSONString, Online_Credit_Application__c.Class);
        Online_Credit_Application__c ocaRec = GC_OnlineCreditAppController.getOCAById(ocaId);
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaRec.Id) + '\' order by Is_Primary__c DESC', GC_OCA_Utils.ocaOwnerRelationshipField, true);
        List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;

        if (acceptLimitButtonPressed == true){
            // System.debug('accespt limt button pressed'+acceptLimitButtonPressed);
            ocaRec.Conditional_Approval_accepted__c = 'Yes';
            // ocaRec.Original_Requested_Credit_Amount__c = ocaRec.Auto_Decision_Approval_Amount__c ;
            ocaRec.Original_Requested_Credit_Amount__c = ocaRec.Credit_Amount__c ;
            ocaRec.Credit_Amount__c = ocaRec.Auto_Decision_Approval_Amount__c ;
            // Checkmarx changes for US21809 -- START
            //Remove inaccesible fields
            List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ ocaRec };
            SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
            update securityDecisionOCAUpdate.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(ocaRec);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionOCAUpdate.getRecords());
            // update ocaRec;
            // Checkmarx changes for US21809 -- END
            }
            else{
            // System.debug('WAIT FOR APPROVAL button is pressed'+acceptLimitButtonPressed);
            ocaRec.Conditional_Approval_accepted__c = 'No';
            ocaRec.Original_Requested_Credit_Amount__c = ocaRec.Credit_Amount__c ;
            // Checkmarx changes for US21809 -- START
            //Remove inaccesible fields
            List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ ocaRec };
            SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
            update securityDecisionOCAUpdate.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(ocaRec);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionOCAUpdate.getRecords());
            // update ocaRec;
            // Checkmarx changes for US21809 -- END
            }
            // System.debug('ocaRec123'+ ocaRec);
        System.enqueueJob(new GC_OCA_Schedule_Callout(ocaRec,ocaOwners )); 

           return ocaRec;

      }
      
      @AuraEnabled
      public static GC_OCA_CA_EIDFirstCallout_RespWrap EIDCallout(String ocaRecord,String owner) {
    
        // system.debug('ClearIdCallout vv');
        Online_Credit_Application__c  ocaData = (Online_Credit_Application__c)JSON.deserialize(ocaRecord, Online_Credit_Application__c.Class);
        Boolean hasAccess = accessChecks(ocaData);
        if(hasAccess == false){
            // System.debug('no access to records-');
            // There is some update/upsert statements above so this rollback will take care of it if there is no access to OCA. BC-1006 Oct 10, 2024
            return null;
        } 
        List<Online_Credit_Application_Owner__c> ocaOwners = (List<Online_Credit_Application_Owner__c>)JSON.deserialize(owner, List<Online_Credit_Application_Owner__c>.class);
         GC_OCA_Callout_Mapping__mdt eIDFirstSettingsmdt= ([SELECT Id,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c, Screens_Custom_Metadata_Name__c,Country_Name__c,Type__c,CallOut__c 
        FROM GC_OCA_Callout_Mapping__mdt where CallOut__c =: eIDFIRSTCALL AND Inactive__c = false WITH USER_MODE]);
        // system.debug('ocaData vv'+ocaData);
        // system.debug('ocaOwners vv'+ocaOwners);
       // system.debug('ClearIdCallout   '+ocaData.Clear_ID_eID_Number__c);
       String ocaRec = json.serialize(ocaData);
       String ocaOwner = json.serialize(ocaOwners);
       GC_OCA_CA_EIDFirstCallout_RespWrap  respWrap;
       try{
          respWrap = GC_OCA_CA_EIDFirstCallout.EIDCallout(ocaRec,ocaOwner);
          // system.debug('after  ClearIdCallout--'+respWrap);
        //   if(respWrap == null){

        //   }
          
      }catch(Exception e){
        // system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        // GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID_First_Call','',e.getMessage(),'',eIDFirstSettingsmdt.callout__c,ocaData,eIDFirstSettingsmdt);
        // ocaData.Ca_Id_Initiated__c=CALLOUT_FAILED;
        // update ocaData;
        }
        
    return respWrap;
    }

   @AuraEnabled
    public static GC_OCA_CA_EIDSecondCallout.ID_Check_Results EIDSecondCallout(String ocaId,String questionlist) {
        // system.debug('questionAnswerId vv'+questionlist);
        // system.debug('ocaId vv'+ocaId);
        
         GC_OCA_Callout_Mapping__mdt eIDSecondSettingsmdt= ([SELECT Id,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c, Screens_Custom_Metadata_Name__c,Country_Name__c,Type__c,CallOut__c 
        FROM GC_OCA_Callout_Mapping__mdt where CallOut__c =: eIDSECONDCALL AND Inactive__c = false WITH USER_MODE ]); //user mode added (Security changes)
        GC_OCA_CA_EIDSecondCallout.ID_Check_Results respWrap;
        Online_Credit_Application__c ocaRec = GC_OnlineCreditAppController.getOCAById(ocaId);
        Boolean hasAccess = accessChecks(ocaRec);
        if(hasAccess == false){
            // System.debug('no access to records-');
            // There is some update/upsert statements above so this rollback will take care of it if there is no access to OCA. BC-1006 Oct 10, 2024
            return null;
        } 
        List<Online_Credit_Application_Owner__c> ocaOwner = GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
        try{
        respWrap = GC_OCA_CA_EIDSecondCallout.EIDSecondCallout(ocaId,questionlist);
        // system.debug('Second call respWrap  '+respWrap);
        
        }catch (Exception e){
        // system.debug(e.getMessage());
        // system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        
 
    }
        return respWrap;
    }
    @AuraEnabled
    public static Online_Credit_Application__c UpdateOCAFromFlow(String ocaId){
     //  system.debug('in the class');
        Online_Credit_Application__c ocaRec = GC_OnlineCreditAppController.getOCAById(ocaId);
        ocaRec.Status__c = OCA_STATUS_SUBMITTED;
     //   system.debug('status'+ ocaRec.Status__c);
        // Checkmarx changes for US21809 -- START
        //Remove inaccesible fields
        List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ ocaRec };
        SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
        update securityDecisionOCAUpdate.getRecords();
        //Confirm Before and After results are the same
        // System.debug('Before Security Strip');
        // System.debug(ocaRec);
        // System.debug('After Security Strip');
        // System.debug(securityDecisionOCAUpdate.getRecords());
        // update ocaRec;
        // Checkmarx changes for US21809 -- END

        List<Online_Credit_Application_Owner__c> ocaOwners=GC_OnlineCreditAppController.getOwnersByOCAId(ocaRec.Id);
        for( Online_Credit_Application_Owner__c owner  : ocaOwners){
            owner.Signed__c = True;
            // Checkmarx changes for US21809 -- START
            //Remove inaccesible fields
            List<Online_Credit_Application_Owner__c> listOCAUpdate1 = new List<Online_Credit_Application_Owner__c>{ owner };
            SObjectAccessDecision securityDecisionOCAUpdate1 = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate1);
            update securityDecisionOCAUpdate1.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(owner);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionOCAUpdate1.getRecords());
            // update owner;
            // Checkmarx changes for US21809 -- END
        }
       GC_OCA_Utils.performCatCardCalloutAsync(ocaRec.id, true);
        return ocaRec;
    }

    // Added By Harshdeep For OCA Bill 96 Story to get translations of labels
    @AuraEnabled
    public static List<GC_OCA_TermsAndConditionsController.LabelTranslations> getLabelTranslation(List<string> sfdclabels,string locale){
    // System.debug('getLabelTranslation in OnlineCreditApp');  
    List<GC_OCA_TermsAndConditionsController.LabelTranslations> labelTranslations = GC_OCA_TermsAndConditionsController.getLabelTranslation(sfdclabels, locale);
    // System.debug('getLabelTranslation in OnlineCreditApp==' + labelTranslations);  

    return labelTranslations;       
} 

    public static GC_OCA_DetailController.OCAInformationWrapper createOCA( String recordTypeName,boolean dual){
       //system.debug('Cart ID in OnlineCredit App class' + cartId);
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        User currentUser = GetUserByID(Userinfo.getUserId());
        Online_Credit_Application__c newocaApplication = new Online_Credit_Application__c();
         newocaApplication.Account__r = currentUser.Contact.Account;
         // system.debug('currentUser 3601'+currentUser.Contact.Account);
         User  userRec = [select id,Portal_Locale__c  from User where id =:currentUser.Id  WITH USER_MODE ]; //user mode added (Security changes)
         newocaApplication.Dual_Design_OCA__c = dual;
     //    if(Schema.sObjectType.Online_Credit_Application__c.fields.Account__c.isAccessible()) 
        newocaApplication.Account__c = currentUser.Contact.AccountId;
         Account userAccount = [ SELECT Id, Name, Cust_DBA__C, Account_Country__c, Billing_Country_OCA__c, Cust_Business_Start_Date__c,
                Registry_ID__c, ShippingCountry,Customer_Classification__c, Description, OCA_Industry__c,
                Account_AR_Address__c, BillingStreet, BillingCity, BillingState, BillingPostalCode,BillingCountry, BillingLatitude, BillingLongitude
                FROM Account 
                where id =:currentUser.Contact.AccountId //WITH SECURITY_ENFORCED
          ];
       // system.debug('Cart ID in OnlineCredit App class' + userAccount);
     //  newocaApplication.Account__r =userAccount;

         userAccount.Billing_Country_OCA__c = userAccount.Account_Country__c;
         userAccount.ShippingCountry = userAccount.Account_Country__c;
         if(Schema.sObjectType.Account.fields.BillingCountry.isAccessible()) userAccount.BillingCountry = userAccount.Account_Country__c;
         List<Account> listaccUpdate = new List<Account>{ userAccount };
         SObjectAccessDecision securityDecisionAccUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listaccUpdate);
         update securityDecisionAccUpdate.getRecords();
         // System.debug('Before Security Strip');
         // System.debug('User Account:'+ userAccount);
         // System.debug('After Security Strip');
        // newocaApplication.Card_ID__c=cartId;
          
         newocaApplication.Business_Contact__c = currentUser.ContactId;
         // System.debug('current user locale '+currentUser.Contact.Portal_Locale__c);
          //added by ankita for 53280
         newocaApplication.OCA_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;
        // System.debug('application 2='+newocaApplication.OCA_Locale__c);

         contact currentContact = [select id, MailingCountry,Portal_Locale__c from contact where id =: currentUser.ContactId WITH USER_MODE]; //user mode added (Security changes)
         // System.debug('locale 2='+currentContact.Portal_Locale__c);
         currentContact.Portal_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;

        
         // Assigning value to contact's mailing country from user's account country
         if(userAccount.Account_Country__c != ''  && userAccount.Account_Country__c != null){
         if(Schema.sObjectType.Contact.fields.MailingCountry.isAccessible()) currentContact.MailingCountry = userAccount.Account_Country__c;
         }else{
             currentContact.MailingCountry = userAccount.Billing_Country_OCA__c;
         }
         List<Contact> listconUpdate = new List<Contact>{ currentContact };
         SObjectAccessDecision securityDecisionConUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listconUpdate);
         update securityDecisionConUpdate.getRecords();
         //Confirm Before and After results are the same
         // System.debug('Before Security Strip');
         // System.debug(currentContact);
         // System.debug('After Security Strip');
         // System.debug(securityDecisionConUpdate.getRecords());
         newocaApplication.recordtypeId = getRecTypeId(recordTypeName);     
         newocaApplication.Last_Saved_Step__c = OCA_STATUS_PRELIMINARY_QUESTION;
         //added by ankita for 53280
         newocaApplication.OCA_Locale__c = String.isNotBlank(currentUser.Contact.Portal_Locale__c) ? currentUser.Contact.Portal_Locale__c : userRec.Portal_Locale__c;
        // System.debug('application 123'+newocaApplication);

         newocaApplication = GC_OCA_Utils.processAccountUpdate(newocaApplication); //krishna's method
       
        insert newocaApplication; 
        //After adding security changes it was giving is in UI- UI elements were not proper business info page old cat card  
        //1. Business Type was not displaying any options. 
        //2. phone contry code was not showinng defalt value
        //3. for field "Is purchase order number required" Yes and No options was missing
        //added (Security changes) CRUD
        // List<Online_Credit_Application__c> newocaApplicationList = new List<Online_Credit_Application__c>{ newocaApplication };
        // SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, newocaApplicationList);
        // insert securityDecisionInsert.getRecords(); //changes end
        newocaApplication.Account__r.clear();
        newocaApplication.Account__r  = new Account(Id=newocaApplication.Account__c);

       newocaApplication.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(userAccount.ShippingCountry));
        newocaApplication.Account__r.BillingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(userAccount.BillingCountry));
        newocaApplication.Account__r.Billing_Country_OCA__c = userAccount.Account_Country__c;
        newocaApplication.Account__r.Cust_DBA__c = userAccount.Name;
      
        update newocaApplication.Account__r;
    
        // system.debug('After processAccountUpdate  3131 '+newocaApplication.Account__r);
         responseWrapper.ocaOwners = updateOCAWithPreviousOCAInfo(newocaApplication);
             
      responseWrapper.oca = newocaApplication;
      resetUser();
      return responseWrapper;
    
     }

     // Added by SM 11/17/2023
     private static String getRecTypeId (String recordTypeName){
        String rectypeId = '';
        if(recordTypeName.equalsIgnoreCase(CatCard)){
            rectypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_CATCARD);
         } else if(recordTypeName.equalsIgnoreCase(Dual)){
            rectypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_DUAL);

         } else {
            rectypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_RETAIL);
         }

         return rectypeId;
     }


     @AuraEnabled
     public static void createOwner(Id ocaId, string child,boolean areYouOwnerVal){ 
        Online_Credit_Application__c oca = getOCAById (ocaId);
        oca.Are_you_oca_owner__c = areYouOwnerVal;
        // update oca;  
        //added (Security changes) CRUD
        List<Online_Credit_Application__c> lstOCAUpdate = new List<Online_Credit_Application__c>{ oca };
        SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, lstOCAUpdate);
        update securityDecisionOCAUpdate.getRecords(); //changes end

        UpdatedOCAWrapper result = getUpdatedOCAInfo(oca.Id,child);
        List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Owner__c> ocaOwnersList=GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);

        for (Online_Credit_Application_Owner__c owner : ocaOwnersList) {
            
           if(owner.Related_Party_Type__c == 'Owner1'&& owner.Is_Primary__c == false ){
           ownerList.add(owner);
           }
          
          }
          if(ownerList.size()>0){
          SObjectAccessDecision securityDecisionownergrp= Security.stripInaccessible(AccessType.UPDATABLE, ownerList);
           delete securityDecisionownergrp.getRecords();
          }

     }
      @AuraEnabled
     public static TA_Country__c getCountrySettingvalue(){
         return GC_Utility.getCountrySettings();
     }
    //  @AuraEnabled
    //  public static Sobject getOCAScreenSettings(String metadataAPIName,String ocaType, String screenName){
    //     string strSOQL = 'SELECT ' + queryAllFields(metadataAPIName);
    //         strSOQL  += ' FROM ' + metadataAPIName;
    //         strSOQL  += ' WHERE Country_Code__c = \'' +   String.escapeSingleQuotes(GC_Utility.currentUser.Portal_Country__c) + '\'';
    //         strSOQL  += ' and Screen_Name__c = \'' +   String.escapeSingleQuotes(screenName) + '\'';
    //         if(ocaType.containsIgnoreCase('catcard')){
    //             strSOQL += ' and isCatCard__c =' + true;
    //         }
    //         else if(!ocaType.containsIgnoreCase('catcard'))
    //         {
    //             strSOQL += ' and OCA_Retail__c = true';
    //         }
    //         strSOQL += ' LIMIT 1';
    //         Sobject settings = database.query(strSOQL);
    //         system.debug('setting in 3345'+settings);
    //         return settings;
            
    // }
    @AuraEnabled
    public static void additionalOwnerData(String recordId,String fields) {
        // Fetch the record to update
        additionalOwnerCreation(recordId,fields);
    }
    public static void additionalOwnerCreation(String recordId,String fields){
        //system.debug('fields 3356'+fields);
        Map<String, Object> ownerSectionData = (Map<String, Object>)JSON.deserializeUntyped(fields);
       // system.debug('fields 3361'+ownerSectionData); 
        Map<String, Object> ownerMap = (Map<String, Object>)ownerSectionData.get('owner');//for owner section
        Map<String, Object> realPropreitatorMap = (Map<String, Object>)ownerSectionData.get('realPropreitator');//for realPropreitator
        Map<String, Object> resourcesProviderMap = (Map<String, Object>)ownerSectionData.get('resourcesProvider');//for realPropreitator
        Map<String, Object> ownersecMap = (Map<String, Object>) ownerSectionData.get('ownersec');
        String relatedParty;
        //get all oca owner
        List<Online_Credit_Application_Owner__c> ocaOwners=GC_OnlineCreditAppController.getOwnersByOCAId(recordId);
        List<Online_Credit_Application_Owner__c> ocaOwnerList1 = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Owner__c> ocaOwnerList2 = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Owner__c> ocaOwnerList3 = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Owner__c> ocaOwnerList4 = new List<Online_Credit_Application_Owner__c>();

        for(Online_Credit_Application_Owner__c owner:ocaOwners){
           
            if(ocaOwnerList1.size()== 0 && (owner.Related_Party_Type__c != '' && owner.Related_Party_Type__c== newOwner && owner.Is_Primary__c == false) || (owner.Is_Primary__c == true)){
                ocaOwnerList1.add(owner);
                //system.debug('ocaOwnerList1 3420'+ocaOwnerList1);
            }
            else if(ocaOwnerList2.size()== 0 && owner.Related_Party_Type__c != '' && owner.Related_Party_Type__c== realPropreitator){
                    ocaOwnerList2.add(owner);
                }
                else if(ocaOwnerList3.size()== 0 && owner.Related_Party_Type__c != '' && owner.Related_Party_Type__c== resourceProvider){
                    ocaOwnerList3.add(owner);
                }
                else if(owner.Related_Party_Type__c != '' && owner.Related_Party_Type__c !='Primary' && owner.Related_Party_Type__c !='Owner1'){
                    ocaOwnerList4.add(owner);
                }

            }
            Online_Credit_Application__c ocaData = getOCAbyID(recordId);
            additionalOwnerInsertion(ownerMap,ocaOwnerList1,ocaData);
            additionalOwnerRealPropreitatorInsertion(realPropreitatorMap,ocaOwnerList2,ocaData);
            additionalOwnerResourcesProviderInsertion(resourcesProviderMap,ocaOwnerList3,ocaData);
            additionalMultipleOwnerSecInsertion(ownersecMap, ocaOwnerList4, ocaData);
        
    }
            public static void additionalOwnerInsertion(Map<String, Object> ownerMap,List<Online_Credit_Application_Owner__c> ocaOwnerList1,Online_Credit_Application__c ocaData){
                Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
               // system.debug('fields 3381'+ocaOwnerList1);
              
                Contact primeContact1 ;
                User currentUser = GetUserByID(Userinfo.getUserId());

                try{
                if(ownerMap != null){
                    //system.debug('ocaOwnerList1 3420'+ocaOwnerList1);
                    if((ocaData.Are_you_oca_owner__c  == true && ocaOwnerList1.size()>0 && ocaOwnerList1[0].Is_Primary__c == true)){
                        objOCAOwner.Contact__c = ocaData.Business_Contact__c;
                       }else{
                    //create contact for owner section 
                     primeContact1 = new Contact (
                    FirstName = String.valueOf(ownerMap.get('ownerFirstName')),
                    Middle_Name__c = String.valueOf(ownerMap.get('ownerMiddleName')),
                    LastName = String.valueOf(ownerMap.get('ownerLastName')),
                    Portal_Locale__c = ocaData.Business_Contact__r.Portal_Locale__c,
                    AccountId = ocaData.Business_Contact__r.AccountId
                    );
                  
                    if(ocaOwnerList1.size() == 0){
                        //system.debug('in if 3482'+primeContact1);
                        insert primeContact1;
                     }else{
                    //system.debug('in else 3404'+primeContact1);
                    primeContact1.Id = ocaOwnerList1[0].Contact__c;
                    update primeContact1;
                     }
                 //system.debug('in 3404'+primeContact1);
                  objOCAOwner.Contact__c = primeContact1.Id;
                    }
                  objOCAOwner.Second_Last_Name__c = String.valueOf(ownerMap.get('ownerSecondLastName'));
                  objOCAOwner.Online_Credit_Application__c = ocaData.Id;
                  objOCAOwner.Individual_Tax_Id__c =String.valueOf(ownerMap.get('ownerRFC'));
                  objOCAOwner.of_Ownership__c =String.valueOf(ownerMap.get('owenerPercentage'));
                  objOCAOwner.Politically_Exposed__c = Boolean.valueOf(ownerMap.get('owenerPoliticalyExpose'));
                  objOCAOwner.Related_Party_Type__c = newOwner;
                  if(ocaOwnerList1.size()==0){
                    List<Online_Credit_Application_Owner__c> lstobjOCAOwner= new List<Online_Credit_Application_Owner__c>{objOCAOwner};
                    SObjectAccessDecision securityDecisionobjOCAOwner = Security.stripInaccessible(AccessType.CREATABLE, lstobjOCAOwner);
                    insert securityDecisionobjOCAOwner.getRecords();
                    //Confirm Before and After results are the same
                    // System.debug('Before Security Strip 839'+objOCAOwner.Contact__r.Middle_Name__c);
                    // System.debug(objOCAOwner);
                    // System.debug('After Security Strip 841');
                    // System.debug(securityDecisionobjOCAOwner.getRecords());
                  // insert objOCAOwner; 
                  }else{
                   // system.debug('fields 3419'+ocaOwnerList1[0]);
                   objOCAOwner.Id = ocaOwnerList1[0].Id;
                   List<Online_Credit_Application_Owner__c> lstobjOCAOwnerUpdate = new List<Online_Credit_Application_Owner__c>{ objOCAOwner };
                   SObjectAccessDecision securityDecisionobjOCAOwner= Security.stripInaccessible(AccessType.UPDATABLE, lstobjOCAOwnerUpdate);
                   update securityDecisionobjOCAOwner.getRecords();
                   //Confirm Before and After results are the same
                   // System.debug('Before Security Strip update'+ocaOwnerList1);
                   // System.debug(objOCAOwner);
                   // System.debug('After Security Strip');
                   // System.debug(securityDecisionobjOCAOwner.getRecords());
                  // update objOCAOwner;
                  
                  }
                }
            }
            catch(Exception e){
                // system.debug('error in new owner'+e);
            }
        }

// Added to add multiple owners  on MX 2 applicant page based on owner number US:28580
        public static void additionalMultipleOwnerSecInsertion(Map<String, Object> ownersecMap, List<Online_Credit_Application_Owner__c> ocaOwnerList4, Online_Credit_Application__c ocaData) {
            try {
                List<Online_Credit_Application_Owner__c> ownerToUpdate = new List<Online_Credit_Application_Owner__c>();
                //system.debug('ocaOwnerList4 3479' + ocaOwnerList4);
        
                if (ownersecMap != null) {
                    //system.debug('ocaOwnerList4 3481' + ocaOwnerList4);
        
                    // Created a map to store owners by Related_Party_Type__c
                    Map<String, Online_Credit_Application_Owner__c> ownersByRelatedPartyType = new Map<String, Online_Credit_Application_Owner__c>();
        
                    for (Online_Credit_Application_Owner__c owner : ocaOwnerList4) {
                        ownersByRelatedPartyType.put(owner.Related_Party_Type__c, owner);
                        //system.debug('ocaOwnerList4 3464' + ocaOwnerList4);
                    }
        
                    for (String ownerNumber : ownersecMap.keySet()) {
                        Map<String, Object> ownerSecFields = (Map<String, Object>) ownersecMap.get(ownerNumber);
                        String relatedPartyType = 'Owner' + ownerNumber;
                        //system.debug('relatedPartyType 3460' + relatedPartyType);
        
                        // Check if an owner with the same ownerNumber exists in the 'owner' group
                        Online_Credit_Application_Owner__c matchingOwner = ownersByRelatedPartyType.get(relatedPartyType);
                        // system.debug('matchingOwner 3460' + matchingOwner);
                        // If no matching owner found, create a new one
                        if (matchingOwner == null) {
                            // system.debug('no matching owner found ');
                            matchingOwner = new Online_Credit_Application_Owner__c();
                            matchingOwner.Related_Party_Type__c = relatedPartyType;
                            matchingOwner.Online_Credit_Application__c = ocaData.Id;
                        }
                        // Set fields from ownersecMap
                        matchingOwner.Contact__c = createOrUpdateContact(ownerSecFields,ocaData, matchingOwner.Contact__c, ocaData.Business_Contact__r.AccountId);
                        //system.debug('no matching owner found 3610'+matchingOwner.Contact__c);
                        matchingOwner.Second_Last_Name__c = String.valueOf(ownerSecFields.get('ownerSecondLastName'));
                        matchingOwner.Individual_Tax_Id__c = String.valueOf(ownerSecFields.get('ownerRFC'));
                        matchingOwner.of_Ownership__c = String.valueOf(ownerSecFields.get('owenerPercentage'));
                        matchingOwner.Politically_Exposed__c = Boolean.valueOf(ownerSecFields.get('owenerPoliticalyExpose'));
        
                        if (matchingOwner.Id == null) {
                            // Insert matchingOwner;
                            ownerToUpdate.add(matchingOwner);
                            //system.debug('multipleowners inserting' + matchingOwner);
                        } else {
                            ownerToUpdate.add(matchingOwner);
                            // Update matchingOwner;    
                            //system.debug('multipleowners updating' + matchingOwner);
                        }
                    }
                    if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                        // Checkmarx changes for US21809 -- START
                        //Remove inaccesible fields
                        SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, ownerToUpdate);
                        SObjectAccessDecision securityDecisionownerToUpdate= Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
                        upsert securityDecisionownerToUpdate.getRecords();
                        //Confirm Before and After results are the same
                        // System.debug('Before Security Strip');
                        // System.debug(ownerToUpdate);
                        // System.debug('After Security Strip');
                        // System.debug(securityDecisionownerToUpdate.getRecords());
                    //upsert ownerToUpdate;
                    //system.debug('multipleowners updating 3491' + ownerToUpdate);
                    }
                }
            } catch (Exception e) {
                // system.debug('error in ownersec insertion: ' + e);
            }
        }
        
        public static Id createOrUpdateContact(Map<String, Object> ownerSecFields,Online_Credit_Application__c ocaData, Id existingContactId, Id accountId) {
            Contact primeContact = existingContactId != null ? [SELECT Id FROM Contact WHERE Id = :existingContactId WITH SECURITY_ENFORCED LIMIT 1] : new Contact();
            
            primeContact.FirstName = String.valueOf(ownerSecFields.get('ownerFirstName'));
            primeContact.Middle_Name__c = String.valueOf(ownerSecFields.get('ownerMiddleName'));
            primeContact.LastName = String.valueOf(ownerSecFields.get('ownerLastName'));
            primeContact.AccountId = accountId;
            primeContact.Portal_Locale__c = ocaData.Business_Contact__r.Portal_Locale__c;
            if (existingContactId == null) {
                insert primeContact;
               // system.debug('multipleowners primeContact inserting' + primeContact); 
            } else {
                update primeContact;
                //system.debug('multipleowners primeContact updating' + primeContact); 
            }
        
            return primeContact.Id;
        }        
       
        public static void additionalOwnerRealPropreitatorInsertion(Map<String, Object> realPropreitatorMap,List<Online_Credit_Application_Owner__c> ocaOwnerList2,Online_Credit_Application__c ocaData){
            Online_Credit_Application_Owner__c objOCAOwner1 = new Online_Credit_Application_Owner__c();
            //Contact primeContact1 ;
           // system.debug('label 3431'+system.Label.GC_OCA_Field_Label_First_Name);
            try{
               if(realPropreitatorMap != null){
               Contact primeContact2 = new Contact (
                FirstName = String.valueOf(realPropreitatorMap.get('realFirstName')),
                LastName = String.valueOf(realPropreitatorMap.get('realLastName')),
                Middle_Name__c = String.valueOf(realPropreitatorMap.get('realMiddleName')),
                Portal_Locale__c = ocaData.Business_Contact__r.Portal_Locale__c,
                AccountId = ocaData.Business_Contact__r.AccountId,
                Phone = String.valueOf(realPropreitatorMap.get('realPhoneNum')),
                MailingCountry = String.valueOf(realPropreitatorMap.get('realCountry')),
                MailingCity = String.valueOf(realPropreitatorMap.get('realCity')),
                MailingState = String.valueOf(realPropreitatorMap.get('realState')),
                MailingStreet = String.valueOf(realPropreitatorMap.get('realStreet')+';'+realPropreitatorMap.get('realhouseNumberExternal') + ';' + realPropreitatorMap.get('realhouseNumberInternal')+';'+realPropreitatorMap.get('realNeighbourhood')),
                MailingPostalCode = String.valueOf(realPropreitatorMap.get('realZipcode')),
                Mobile_Country_Code__c = String.valueOf(realPropreitatorMap.get('realphoneCountry'))
                );
               if(ocaOwnerList2.size() == 0){
                insert primeContact2;
               }else{
                primeContact2.Id = ocaOwnerList2[0].Contact__c;
               update primeContact2;
            }
        //         insert primeContact2;
             objOCAOwner1.Contact__c = primeContact2.Id;
             objOCAOwner1.Online_Credit_Application__c = ocaData.Id;
             objOCAOwner1.Second_Last_Name__c = String.valueOf(realPropreitatorMap.get('realSecondLastName'));
             objOCAOwner1.Nationality__c = String.valueOf(realPropreitatorMap.get('realNationality'));
             objOCAOwner1.Country_of_Birth__c =String.valueOf(realPropreitatorMap.get('realcountryOfBirth'));
             objOCAOwner1.State_of_Birth__c =String.valueOf(realPropreitatorMap.get('realstateOfBirth'));
             objOCAOwner1.National_ID_Passport__c=String.valueOf(realPropreitatorMap.get('realnationalId'));
             objOCAOwner1.Gender__c= String.valueOf(realPropreitatorMap.get('realGender'));
             objOCAOwner1.Politically_Exposed__c  =(Boolean)realPropreitatorMap.get('realPoliticalyExpose');
             objOCAOwner1.Related_Party_Type__c = realPropreitator;
               if(ocaOwnerList2.size()==0){
                  List<Online_Credit_Application_Owner__c> lstobjOCAOwner1= new List<Online_Credit_Application_Owner__c>{objOCAOwner1};
                        SObjectAccessDecision securityDecisionobjOCAOwner1 = Security.stripInaccessible(AccessType.CREATABLE, lstobjOCAOwner1);
                        insert securityDecisionobjOCAOwner1.getRecords();
                        //Confirm Before and After results are the same
                        // System.debug('Before Security Strip 839');
                        // System.debug(objOCAOwner1);
                        // System.debug('After Security Strip 841');
                        // System.debug(securityDecisionobjOCAOwner1.getRecords());
                        //insert objOCAOwner1;
               }else{
               // system.debug('fields 3462'+ocaOwnerList2[0].Contact__c);
                objOCAOwner1.Id = ocaOwnerList2[0].Id;
                List<Online_Credit_Application_Owner__c> lstobjOCAOwnerUpdate = new List<Online_Credit_Application_Owner__c>{ objOCAOwner1 };
                   SObjectAccessDecision securityDecisionobjOCAOwner= Security.stripInaccessible(AccessType.UPDATABLE, lstobjOCAOwnerUpdate);
                   update securityDecisionobjOCAOwner.getRecords();
                   //Confirm Before and After results are the same
                   // System.debug('Before Security Strip');
                   // System.debug(objOCAOwner1);
                   // System.debug('After Security Strip');
                   // System.debug(securityDecisionobjOCAOwner.getRecords());
                //update objOCAOwner1;
             }
            }
        }
        catch(Exception e){
            // system.debug('error in real propreiator'+e);
        }
        }
        public static void additionalOwnerResourcesProviderInsertion(Map<String, Object> resourcesProviderMap,List<Online_Credit_Application_Owner__c> ocaOwnerList3,Online_Credit_Application__c ocaData){
            Online_Credit_Application_Owner__c objOCAOwner2 = new Online_Credit_Application_Owner__c();
            //Contact primeContact1 ;
            try{
            if(resourcesProviderMap != null && String.valueOf(resourcesProviderMap.get('resourceProviderVerbiage')) == 'Yes'){
               // system.debug('in if 3493');
                Contact primeContact3 = new Contact (
                    FirstName = String.valueOf(resourcesProviderMap.get('resourcesFirstName')),
                    Middle_Name__c = String.valueOf(resourcesProviderMap.get('resourcesMiddleName')),
                    LastName = String.valueOf(resourcesProviderMap.get('resourcesLastName')),
                    Portal_Locale__c = ocaData.Business_Contact__r.Portal_Locale__c,
                    AccountId = ocaData.Business_Contact__r.AccountId,
                    Phone = String.valueOf(resourcesProviderMap.get('resourcesphoneNum')),
                    Email = String.valueOf(resourcesProviderMap.get('resourcesEmail')),
                    MailingCountry = String.valueOf(resourcesProviderMap.get('resourcesCountry')),
                    MailingCity = String.valueOf(resourcesProviderMap.get('resourcesCity')),
                    MailingState = String.valueOf(resourcesProviderMap.get('resourcesState')),
                    
                    MailingStreet = String.valueOf(resourcesProviderMap.get('resourcesStreet')+';'+String.valueOf(resourcesProviderMap.get('resourceshouseNumberExternal')) + ';' +(resourcesProviderMap.get('resourceshouseNumberInternal') != '' ? 
                   String.valueOf(resourcesProviderMap.get('resourceshouseNumberInternal')) : '#NA') + ';'+resourcesProviderMap.get('resourcesNeighbourhood')),
                    MailingPostalCode = String.valueOf(resourcesProviderMap.get('resourcesZipcode')),
                    Mobile_Country_Code__c = String.valueOf(resourcesProviderMap.get('resourcephoneCountry'))
                    );
            //         //upsert primeContact3;
                      if(ocaOwnerList3.size() == 0){
                      insert primeContact3;
                      }else{
                     primeContact3.Id = ocaOwnerList3[0].Contact__c;
                      update primeContact3;
                     }
                 objOCAOwner2.Contact__c = primeContact3.Id;
                 objOCAOwner2.Online_Credit_Application__c = ocaData.Id;
                 objOCAOwner2.Second_Last_Name__c = String.valueOf(resourcesProviderMap.get('resourcesSecondLastName'));
                 objOCAOwner2.Nationality__c = String.valueOf(resourcesProviderMap.get('resourcesNationality'));
                 objOCAOwner2.Country_of_Birth__c =String.valueOf(resourcesProviderMap.get('resourcescountryOfBirth'));
                 objOCAOwner2.State_of_Birth__c =String.valueOf(resourcesProviderMap.get('resourcesStateOfBirth'));
                 objOCAOwner2.National_ID_Passport__c=String.valueOf(resourcesProviderMap.get('resourcesNationalId'));
                 objOCAOwner2.Gender__c= String.valueOf(resourcesProviderMap.get('resourcesGender'));
                 objOCAOwner2.Occupation__c= String.valueOf(resourcesProviderMap.get('resourcesOccupation'));
                 objOCAOwner2.Date_of_Birth__c= String.valueOf(resourcesProviderMap.get('resourcesDateOfBirth'));
                 objOCAOwner2.Politically_Exposed__c = (Boolean)resourcesProviderMap.get('resourcesPoliticalyExpose');
                 objOCAOwner2.Related_Party_Type__c = resourceProvider;
                 objOCAOwner2.Individual_Tax_Id__c = String.valueOf(resourcesProviderMap.get('resourcesRFC'));
                 objOCAOwner2.Applicant_Serial_Number__c = String.valueOf(resourcesProviderMap.get('resourcesSerialNumber'));

                 if(ocaOwnerList3.size()==0){
                    List<Online_Credit_Application_Owner__c> lstobjOCAOwner2= new List<Online_Credit_Application_Owner__c>{objOCAOwner2};
                    SObjectAccessDecision securityDecisionobjOCAOwner2 = Security.stripInaccessible(AccessType.CREATABLE, lstobjOCAOwner2);
                    insert securityDecisionobjOCAOwner2.getRecords();
                    //Confirm Before and After results are the same
                    // System.debug('Before Security Strip 839');
                    // System.debug(objOCAOwner2);
                    // System.debug('After Security Strip 841');
                    // System.debug(securityDecisionobjOCAOwner2.getRecords());
                   //insert objOCAOwner2;
                  }else{
                 //  system.debug('fields 3502'+ocaOwnerList3[0].Contact__c);
                 objOCAOwner2.Id = ocaOwnerList3[0].Id;
                 List<Online_Credit_Application_Owner__c> lstobjOCAOwnerUpdate = new List<Online_Credit_Application_Owner__c>{ objOCAOwner2 };
                   SObjectAccessDecision securityDecisionobjOCAOwner= Security.stripInaccessible(AccessType.UPDATABLE, lstobjOCAOwnerUpdate);
                   update securityDecisionobjOCAOwner.getRecords();
                   //Confirm Before and After results are the same
                   // System.debug('Before Security Strip');
                   // System.debug(objOCAOwner2);
                   // System.debug('After Security Strip');
                   // System.debug(securityDecisionobjOCAOwner.getRecords());
                  // update objOCAOwner2;
        
                  }
             }
             else{
                if(String.valueOf(resourcesProviderMap.get('resourceProviderVerbiage')) == 'No' && ocaOwnerList3.size()>0){
                    //system.debug('ocaOwnerList3 3673'+ocaOwnerList3);
                SObjectAccessDecision ocaOwnerList3securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, ocaOwnerList3);  
                  //system.debug('ocaOwnerList3securityDecision'+ocaOwnerList3securityDecision);
                delete ocaOwnerList3securityDecision.getRecords();
                    //delete ocaOwnerList3;
                }
             }
            }
            catch(Exception e){
                // system.debug('error in resource provider'+e);
            }
        }
        
    @AuraEnabled
    public static DataWrapper getAdditionalOwners(String recordId) {
        Online_Credit_Application__c oca = getOCAById (recordId);   
        DataWrapper dataWrap = new DataWrapper();
        List<Online_Credit_Application_Owner__c> ocaOwnersList=GC_OnlineCreditAppController.queryOwnerList(recordId,false);
        List<Online_Credit_Application_Owner__c> primaryOwner= new List<Online_Credit_Application_Owner__c>();
        // for(Online_Credit_Application_Owner__c owner:ocaOwnersList){
        //     if(owner.Related_Party_Type__c == 'Primary' ){
        //         primaryOwner.add(owner);
        //         system.debug('primaryOwner 3737'+primaryOwner );
        //     }
        // }
         //system.debug('ocaOwners 3472'+ocaOwnersList);
         for(Online_Credit_Application_Owner__c owner:ocaOwnersList){
            //system.debug('ocaOwners 3726'+owner );
            if(owner.Related_Party_Type__c == newOwner || owner.Is_Primary__c == true){
            //   if(primaryOwner.size()>0){
                //dataWrap.owner = owner;  // need to uncomment once start displaying owner
                //system.debug('primaryOwner 3746'+dataWrap.owner );
           //}
           }
            // else if((owner.Related_Party_Type__c == newOwner && owner.Is_Primary__c == true && primaryOwner.size()==0)||(owner.Is_Primary__c == true && primaryOwner.size()==0)){
            //     dataWrap.owner = owner;
            //    system.debug('ocaOwners 3478'+dataWrap.owner );
            // }
            else if(owner.Related_Party_Type__c == realPropreitator)
            {
                dataWrap.realPropreitorOwner = owner;
                //system.debug('ocaOwners 3739'+dataWrap.realPropreitorOwner );
            //    system.debug('ocaOwners 3482'+dataWrap.realPropreitorOwner );
            //    system.debug('ocaOwners contact 3482'+owner.contact__r );
            }
            else if(owner.Related_Party_Type__c == resourceProvider){
                dataWrap.resourcesProviderOwner = owner;
                //system.debug('ocaOwners 3487'+dataWrap.resourcesProviderOwner );
             }
             else if (owner.Related_Party_Type__c == Owner2 ||owner.Related_Party_Type__c == Owner3 || owner.Related_Party_Type__c == Owner4) {
                // Assuming 'ownersec' group starts with 'Owner'
                String ownerNumber = owner.Related_Party_Type__c.substringAfter('Owner');
              //  system.debug('ownerNumber 3643:'+ownerNumber );
                dataWrap.ownersecOwners.put(ownerNumber, owner);
                //system.debug('ocaOwners 3645:' + dataWrap.ownersecOwners);
            }
             }
            return dataWrap;
         }
      
    
    public class DataWrapper{
        @AuraEnabled public Online_Credit_Application_Owner__c owner { get; set; }
        @AuraEnabled public Online_Credit_Application_Owner__c realPropreitorOwner { get; set; }
        @AuraEnabled public Online_Credit_Application_Owner__c resourcesProviderOwner { get; set; }
        @AuraEnabled public Map<String, Online_Credit_Application_Owner__c> ownersecOwners { get; set; }
        public DataWrapper() {
            ownersecOwners = new Map<String, Online_Credit_Application_Owner__c>();
        }
    }

    // Added delete owner method so that multiple owners can be deleted on MX 2 applicant page based on owner num US: 28580
    @AuraEnabled
    public static void deleteOwnerRecord(String relatedPartyType, String ownerNumber, String recordId) {
        // Combine related party type and owner number to get the full related party type
        String fullRelatedPartyType = relatedPartyType + ownerNumber;
        //system.debug('fullRelatedPartyType:' + fullRelatedPartyType);
        try {
            List<Online_Credit_Application_Owner__c> ownerRecords=GC_OnlineCreditAppController.getOwnersByOCAId(recordId);
            List<Online_Credit_Application_Owner__c> deleteOwner = new List<Online_Credit_Application_Owner__c>(); 
            List<Online_Credit_Application_Owner__c> updateOwner = new List<Online_Credit_Application_Owner__c>(); 
            //system.debug('ownerRecords 3875:' + ownerRecords);
            if (ownerRecords.size()>0) {
            for(Online_Credit_Application_Owner__c owner:ownerRecords)
            {
                if(owner.Related_Party_Type__c == fullRelatedPartyType){ 
                    deleteOwner.add(owner);
                }
              //  system.debug('deleteOwnerRecord'+ownerRecords);
            }
           SObjectAccessDecision deleteOwnersecurityDecision = Security.stripInaccessible(AccessType.UPDATABLE, deleteOwner);                    
            delete deleteOwnersecurityDecision.getRecords();
           //delete deleteOwner;
           //system.debug('deleteOwnerRecord 3676'+deleteOwner);
           Integer OwnerNmber =  Integer.valueOf(ownerNumber)+1 ;
           Integer nextOwnerNmber =  Integer.valueOf(ownerNumber)+2 ;
           String ownertext = 'Owner';
           
        String updatedOwnerNmber =  ownertext + OwnerNmber;
        String updatedOwnerNmbernxt = ownertext + nextOwnerNmber;
           for(Online_Credit_Application_Owner__c owner:ownerRecords)
           {

            if(owner.Related_Party_Type__c == updatedOwnerNmber){ 
                //system.debug('I came here in delete updation');
                  owner.Related_Party_Type__c =  relatedPartyType + ownerNumber;
                  updateOwner.add(owner);
            }
            else if(owner.Related_Party_Type__c == updatedOwnerNmbernxt)
            {
                owner.Related_Party_Type__c =  relatedPartyType + OwnerNmber;
                updateOwner.add(owner);
            }
           
        }
       // Online_Credit_Application_Owner__c lstobjOCAOwnerUpdate = new Online_Credit_Application_Owner__c { updateOwner };
        SObjectAccessDecision securityDecisionobjOCAOwner= Security.stripInaccessible(AccessType.UPDATABLE, updateOwner);
        update securityDecisionobjOCAOwner.getRecords();
        //Confirm Before and After results are the same
        // System.debug('Before Security Strip');
        // System.debug(updateOwner);
        // System.debug('After Security Strip');
        // System.debug(securityDecisionobjOCAOwner.getRecords());
        //update updateOwner;
        }
     } catch(Exception e){
            // system.debug('error in deleteOwnerRecord'+e);
        }
    } 

    public static void setMXOwnerFields(Online_Credit_Application_Owner__c owner, Online_Credit_Application__c oca, Online_Credit_Application_Owner__c ownerData,boolean areyouowner) {
        // system.debug('inside the common fields owners method');
        owner.Is_Primary__c = ownerData.Is_Primary__c;
        owner.Date_of_Birth__c = ownerData.Date_of_Birth__c;
        owner.Social_Security_Number__c = ownerData.Social_Security_Number__c;
        owner.Nationality__c = ownerData.Nationality__c;
        owner.Previous_Home_Country__c = ownerData.Previous_Home_Country__c;
        owner.Is_this_a_mobile_phone__c = ownerData.Is_this_a_mobile_phone__c;
        owner.State_of_Birth__c = ownerData.State_of_Birth__c;
        owner.Country_of_Birth__c = ownerData.Country_of_Birth__c;
        owner.Second_Last_Name__c = ownerData.Second_Last_Name__c;
        owner.Occupation__c = ownerData.Occupation__c;
        owner.Gender__c = ownerData.Gender__c;
        owner.Politically_Exposed__c = ownerData.Politically_Exposed__c;
        owner.Applicant_Serial_Number__c = ownerData.Applicant_Serial_Number__c;
        if(ownerData.Related_Party_Type__c =='' || ownerData.Related_Party_Type__c == null || ownerData.Related_Party_Type__c == 'undefined'){
           if(areyouowner == true){
            owner.Related_Party_Type__c = 'Owner1';
           }else{
            owner.Related_Party_Type__c = 'Primary';
           }
        }else{
             owner.Related_Party_Type__c = ownerData.Related_Party_Type__c;
        }
        if (oca.Business_Type__c == 'Corporation') {
            owner.Individual_Tax_Id__c = ownerData.Individual_Tax_Id__c;
        }
        owner.Contact__c = oca.Business_Contact__c;
       // owner.Contact__r.MobilePhone = ownerData.Contact__r.MobilePhone;
    }

    // Added method so that owner list can be updated for MX in first applicant page.
    @AuraEnabled
    public static void updateOwnerForMx (Id ocaId, string ownerList, Boolean areyouowner, List<Contact> contactLists,String buttonSelection){ 
    //system.debug('ownerList in updateownermx '+ownerList);
    List<Online_Credit_Application_Owner__c> ocaOwnersList=GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
 
    try {
       Online_Credit_Application__c oca = getOCAById (ocaId);
       oca.Are_you_oca_owner__c = areyouowner;
     
       List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
       SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
       update securityDecisionOCAUpdate.getRecords();
       //update oca;
     
       List<Online_Credit_Application_Owner__c> ownerData = (List<Online_Credit_Application_Owner__c>)JSON.deserialize(ownerList, List<Online_Credit_Application_Owner__c>.class);
       List<Online_Credit_Application_Owner__c> ownerListForUpsert = new List<Online_Credit_Application_Owner__c>();
       List<Online_Credit_Application_Owner__c> primaryOwnerToUpdate = new List<Online_Credit_Application_Owner__c>();
    
       if(areyouowner == false ){
        if(!contactLists.isEmpty()){
            for (Contact contact : contactLists) {
             oca.Business_Contact__r.FirstName = contact.FirstName;
             oca.Business_Contact__r.LastName =  contact.LastName;
             //oca.Business_Contact__r.Second_Last_Name__c = contact.Second_Last_Name__c;
             oca.Business_Contact__r.Middle_Name__c = contact.Middle_Name__c;
             }
           }
             update oca.Business_Contact__r;
             //system.debug('oca contact  '+oca.Business_Contact__r);
   
       for (Online_Credit_Application_Owner__c owner : ocaOwnersList) {
        if((owner.Related_Party_Type__c == 'Owner1' && owner.Is_Primary__c == true)||
        (owner.Related_Party_Type__c == 'Primary' && owner.Is_Primary__c == false)){
            //|| owner.Related_Party_Type__c == 'Primary' || owner.Is_Primary__c == false)
            for(Online_Credit_Application_Owner__c ownerToUpdate : ownerData){
            if((ownerToUpdate.Is_Primary__c == true)||
                (!totalOwner.contains(ownerToUpdate.Related_Party_Type__c))){
            setMXOwnerFields(owner, oca, ownerToUpdate,areyouowner);
            ownerListForUpsert.add(owner);
            //system.debug('oca ownerToUpdate'+ownerListForUpsert );
        }
       }
      }
     }
        if(ownerListForUpsert.size()==0 ){
            Online_Credit_Application_Owner__c insertPrimaryOwner = new Online_Credit_Application_Owner__c();
            insertPrimaryOwner.Id = null;
            insertPrimaryOwner.Online_Credit_Application__c = oca.Id;
            for(Online_Credit_Application_Owner__c ownerToUpdate : ownerData){
            if((ownerToUpdate.Is_Primary__c == true)||
                (!totalOwner.contains(ownerToUpdate.Related_Party_Type__c))){
            setMXOwnerFields(insertPrimaryOwner, oca, ownerToUpdate,areyouowner);
            ownerListForUpsert.add(insertPrimaryOwner);
         //   ownerToInsert.add(insertPrimaryOwner);
                }
        }
       }
      
     
        if (ownerListForUpsert.size()>0) {
           // system.debug('owner to update '+ownerToUpdate);
            SObjectAccessDecision securityDecisionownerToUpdate = Security.stripInaccessible(AccessType.UPDATABLE, ownerListForUpsert);
            upsert securityDecisionownerToUpdate.getRecords();
         }   
       }else{
        if(!contactLists.isEmpty()){
            for (Contact contact : contactLists) {
            oca.Business_Contact__r.FirstName = contact.FirstName;
            oca.Business_Contact__r.LastName =  contact.LastName;
            oca.Business_Contact__r.Middle_Name__c = contact.Middle_Name__c;
            oca.Business_Contact__r.MobilePhone = contact.MobilePhone;
            oca.Business_Contact__r.Second_Last_Name__c = contact.Second_Last_Name__c;

            }
            update oca.Business_Contact__r;
            // system.debug('Im here in else' + oca.Business_Contact__r);
          }
          if(buttonSelection == 'next'){
            oca.Account__r.Name = oca.Business_Contact__r.FirstName+' '+(String.isBlank(oca.Business_Contact__r.Middle_Name__c) ? '' :oca.Business_Contact__r.Middle_Name__c)+' '+oca.Business_Contact__r.LastName+' '+oca.Business_Contact__r.Second_Last_Name__c;
            update oca.Account__r;

            List<Account> listaccUpdate = new List<Account>{oca.Account__r};
            SObjectAccessDecision securityDecisionAccUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listaccUpdate);
            update securityDecisionAccUpdate.getRecords();
        }
        //system.debug('Im here in else' + ownerData);
        // SObjectAccessDecision securityDecisionownergrp= Security.stripInaccessible(AccessType.UPDATABLE, ownerData);
        // update securityDecisionownergrp.getRecords();
    
        for (Online_Credit_Application_Owner__c owner : ocaOwnersList) {
            if((owner.Related_Party_Type__c == 'Owner1' && owner.Is_Primary__c == true)||
            (owner.Related_Party_Type__c == 'Primary' && owner.Is_Primary__c == false)){
             for(Online_Credit_Application_Owner__c ownerToUpdate : ownerData){
               if((ownerToUpdate.Is_Primary__c == true)||
                        (!totalOwner.contains(ownerToUpdate.Related_Party_Type__c))){
                setMXOwnerFields(owner, oca, ownerToUpdate,areyouowner);
                ownerListForUpsert.add(owner);
                //system.debug('oca ownerToUpdate 89'+ownerListForUpsert );
            }
           }
          }
        }
            if(ownerListForUpsert.size()==0 ){
                Online_Credit_Application_Owner__c insertPrimaryOwner = new Online_Credit_Application_Owner__c();
                insertPrimaryOwner.Id = null;
                insertPrimaryOwner.Online_Credit_Application__c = oca.Id;
                for(Online_Credit_Application_Owner__c ownerToUpdate : ownerData){
                    if((ownerToUpdate.Is_Primary__c == true)||
                 (!totalOwner.contains(ownerToUpdate.Related_Party_Type__c))){
                setMXOwnerFields(insertPrimaryOwner, oca, ownerToUpdate,areyouowner);
                ownerListForUpsert.add(insertPrimaryOwner);
          }
        }
     }
            if (ownerListForUpsert.size()>0) {
               //system.debug('owner to update 13 '+ownerListForUpsert);
                SObjectAccessDecision securityDecisionownerToUpdate = Security.stripInaccessible(AccessType.UPDATABLE, ownerListForUpsert);
                upsert securityDecisionownerToUpdate.getRecords();
             }   
   }
  }
    catch(Exception e)
    {
        // system.debug('error in updateownermx '+e);
    }
 }

// return the all the owner data for MX 
     public static List<Online_Credit_Application_Owner__c> getOwnerlistForMx(Online_Credit_Application__c oca){
         List<Online_Credit_Application_Owner__c> ownerList = getOwnersByOCAId(oca.Id);
         //system.debug('ownerList in updateownermx '+ownerList);
         List<Online_Credit_Application_Owner__c> ownersToReturn = new List<Online_Credit_Application_Owner__c>();
         List<Online_Credit_Application_Owner__c> ownerToReturnPrime = new List<Online_Credit_Application_Owner__c>();
         List<Online_Credit_Application_Owner__c> ownerToReturnOther = new List<Online_Credit_Application_Owner__c>();
         for (Online_Credit_Application_Owner__c owner : ownerList) {
             if(owner.Related_Party_Type__c == 'Primary'|| owner.Is_Primary__c == true){
                 ownerToReturnPrime.add(owner);
             }
           
             else{
                 ownerToReturnOther.add(owner);
             }
         }
      if(ownerToReturnPrime.size()>0) ownersToReturn.addAll(ownerToReturnPrime);
         if(ownerToReturnOther.size()>0) ownersToReturn.addAll(ownerToReturnOther);
         return ownersToReturn;
     } 

     // Added by SM to find out related access 
     //  SM 19Sep2024 REPORT NUMBER: BC-918
     private static Boolean accessChecks(Online_Credit_Application__c ocaDataRec){
         // SM 19Sep2024 BC-918, 
         User currentUser = GetUserByID(Userinfo.getUserId());
         Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
         if(ocaDataRec != null && !string.isblank(ocaDataRec.Id)) {
             String ocaDataId = String.escapeSingleQuotes(ocaDataRec.Id);
             
             List<String> accIdset = new List<String>();
             if(!String.isblank(currentUser.ContactId) ) {
                 
                 
                 accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
                 
                 List<Online_Credit_Application__c> ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :ocaDataId and Business_Contact__c = :currentUser.ContactId 
                                                                   and Account__c in :accIdset with user_mode];
                 if(ocaDataList.isEmpty()){
                     // System.debug('no access  OCA-'+ocaDataList);
                     return false;
                 } else {
                     ocaData = ocaDataList[0];
                 }
                 // Added check to identify if the logged in user has access to Contact and Account.
                 String contactId = String.escapeSingleQuotes(ocaData.Business_Contact__c );
                 List<Contact> allowedContacts = [Select Id From Contact where Id = :ocaData.Business_Contact__c and 
                                                  AccountId in:accIdset WITH user_mode];
                 if(allowedContacts.isEmpty()){ 
                     // System.debug('checking contactlist-'+allowedContacts);
                     return false;
                 } else {
                     return true;
                 }
             }
          /* Added for the paper App - LogedIn user and the application getting created behalf of other user will be different.
            Check for Current user's contact not needed here  Date - 15/10/2024 **/
            else if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaDataRec.recordTypeID) ){
                List<Online_Credit_Application__c> ocaList = [SELECT Id FROM Online_Credit_Application__c WHERE CreatedById = :currentUser.Id 
                    AND Business_Contact__r.CreatedById = :currentUser.Id AND Account__r.CreatedById = :currentUser.Id WITH USER_MODE];
                    if(ocaList.isEmpty()){
                        // System.debug('no access OCA');
                        return false;
                    } else {
                        // System.debug('Has access OCA');
                        return true;
                    }
             } else{
                 return false;
             }
         }
         //else if(ocaDataRec != null && string.isblank(ocaDataRec.Id)){
         //   return true;
        // }
         
         return false;
     }

    // this method is called in gc_oca_confirmation.helper and this class is controller of that cmp so it is added here  
     @AuraEnabled
     public static Boolean getenableDealerTermAgreement(Online_Credit_Application__c ocaRec) {
           // system.debug('No access in 4507');

        list<sObject> sObj = AccessControllUtil.AccessCheck(ocaRec.ID);
        if(sObj == null || sObj.isEmpty() ){
            // system.debug('No access');
            return null;
        }
        Boolean enableDealerModel =  GC_OCALandingController.enableDealerTermAgreement(ocaRec);
        return enableDealerModel;
     }

    @AuraEnabled(cacheable=true)
    public static List<Director__c> getDirectors(Id parentId) {
        if (parentId == null) return new List<Director__c>();
        return [
            SELECT Id, FirstName__c, LastName__c, Country__c, DateOfBirth__c, 
            PoliticallyExposed__c, Online_Credit_Application__c
            FROM Director__c
            WHERE Online_Credit_Application__c = :parentId
            WITH user_mode
        ];
    }

    @AuraEnabled
    public static Director__c upsertDirector(Director__c director, Id parentId) {
        if (director == null) throw new AuraHandledException('No data to save.');
        if (director.Online_Credit_Application__c == null) director.Online_Credit_Application__c = parentId;
        director.Trigger_Bridger_Callout__c = true;
        upsert director;
        return [
            SELECT Id, FirstName__c, LastName__c, Country__c, DateOfBirth__c, PoliticallyExposed__c, Online_Credit_Application__c
            FROM Director__c
            WHERE Id = :director.Id
            WITH user_mode
        ];
    }

    @AuraEnabled
    public static void deleteDirectors(Id id) {
        if (id == null) return;
        delete [SELECT Id FROM Director__c WHERE Id =:id WITH user_mode limit 1] ;
    }
     
      private without sharing class NoSharingDML{
        public void insertcontacts(list<contact> contacts){  
            insert as system contacts;            
        }

        public id getDefaultWorkflowUserId(){
            return [select id from user where firstname = 'Caterpillar' and lastname = 'Financial' with SYSTEM_MODE limit 1].id;
        }

        public void updateOwners(List<Online_Credit_Application_Owner__c> owners){
            update as system owners;
        }
    }
    }

//---------------------------------------------------------------------------------------------------------------------