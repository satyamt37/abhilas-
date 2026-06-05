/**
 * @author  dbacher, salesforce.com
 * @date    7/27/18
 * @group   
 *
 * @description
 * Summary:      Controller for the functions on the OCA Landing community page (gc-oca-tab)
 * Test Class:   GC_OCALandingControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 7/27/18      dbacher     
 */

 // 11/4/2024 - Add user mode in all the queries and release maximum by Jan- (Reviewer Santhosh)
 public with sharing class GC_OCALandingController {

    private static final string CLASS_NAME = 'GC_OCALandingController';
    private static final string CUSTOMER_LETTER = 'OCA_CustomerLetter_';
    public static final string DEALER_LETTER = 'OCA_DealerCatLetter_';
    private static final string OCA_CUSTOMER_LETTER_MX = 'OCA_CustomerLetter_es_MX';
    private static final string OCA_Customer_letter = 'OCA Customer Letter';
    public static final string MXDocSign = 'MW DocuSign';
    public static final string OLDOCA = 'Old OCA';
    public static final string DEALER_PILOT = 'PIO_';

    /**
    * @author  dbacher, salesforce.com
    * @date    7/30/18
    *
    * @description Get the running user, we use this to determine if they are the guest, and also their role in regard to the OCA
    *
    * @return User
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date         Developer           Description
    * -----------------------------------------------------------------------------
    * 7/30/18      dbacher             Initial Creation
    */
    @AuraEnabled
    public static userResponse getRunningUser() {
        userResponse result = new userResponse(); 
        result.loginURL = GP_Properties__c.getInstance('Global_CWS_LoginMCF_URL').Long_Value__c;
        result.sublink = GP_Properties__c.getInstance('OCA_Sublink').Long_Value__c;
        result.returnedUser = GC_Utility.currentUser;
        
        return result;
    }
    
    public class userResponse{
        @AuraEnabled
        public User returnedUser {get; set;}
        
        @AuraEnabled
        public string loginURL {get;set;} 
        
        @AuraEnabled
        public string sublink {get;set;} 
    }

    /** Added By Santoshi to check if OCA/CatCard functionality is enabled or not*/
    public class applicationAccessWrapper{
        @AuraEnabled
        public Boolean hasCatCard {get; set;}
        
        @AuraEnabled
        public Boolean enableDual {get; set;}
        
    
        @AuraEnabled
        public Boolean hasOCA {get;set;} 
        
        @AuraEnabled
        public Boolean hasCatCardOrOCA {get;set;} 
		
        @AuraEnabled
        public Boolean pilotProgram {get;set;}
        applicationAccessWrapper(){
            hasCatCard = false;
            hasOCA = false;
            hasCatCardOrOCA = false;
            enableDual = false;
            pilotProgram = false;
        }

    }

    /*
    Method   : fetchB2CLoginURL
    Parameter: None
    Description: Used to fetch Login URL 
    */
    @AuraEnabled
    Public Static String fetchB2CLoginURL(){
        B2C_Login__mdt objB2CLogin = [SELECT Id,value__c FROM B2C_Login__mdt WHERE DeveloperName = 'applynow' WITH SECURITY_ENFORCED];
        return objB2CLogin.value__c;
    }
    
    /*
    Method   : fetchB2CopenregisterURL
    Parameter: None
    Description: Used to fetch Register URL 
    */
    @AuraEnabled(cacheable=true)
    Public Static String fetchB2CopenregisterURL(){
        B2C_Login__mdt objB2CLogin = [SELECT Id, value__c FROM B2C_Login__mdt WHERE DeveloperName = 'openregisterURL' WITH SECURITY_ENFORCED];
        return objB2CLogin.value__c;
    }        
 
 //66658 Added by Navaneeth to get usercountry
    @AuraEnabled(Cacheable=true)
    public static TA_Country__c getCurrentUserCountryData(){
        return GC_Utility.getCountrySettings();
    }
    /**
    * @author  dbacher, salesforce.com
    * @date    7/30/18
    *
    * @description Get the Online Credit Applications the running user has access to
    *
    * @return Online_Credit_Application__c
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date         Developer           Description
    * -----------------------------------------------------------------------------
    * 7/30/18      dbacher             Initial Creation
    * 12/09/18     saravs2             Adding additonal fields for AUS ACN__c and Driver's license number, State, Total Net assets and liabilities.                                    
    * 6/21/2020 - Santoshi ----- Added method to retrieve OCA or CatCard functionality access.
    */

      /** Added By Santoshi to check if OCA/CatCard functionality is enabled or not*/
    @AuraEnabled
    public static applicationAccessWrapper getApplicationAccessInformation() {
        String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Country__c) ? GC_Utility.currentUser.Portal_Country__c : GC_Utility.currentUser.LocaleSidKey;
        Boolean hasCatCard = false;
        Boolean hasCatCardOrOCA = false;
        Boolean hasOCA = false;
        List < GC_Credit_App_Setting__mdt > configList = new List < GC_Credit_App_Setting__mdt > ();
        TA_Country__c country = GC_Utility.getCountrySettings();
        Boolean DUAL_DESIGN_ENABLED = country.Enable_Dual_Design__c;
        Boolean DUAL_PILOT_PROGRAM = country.OCA_Pilot_Program__c;
        System.Debug('dualenabled@@--'+DUAL_DESIGN_ENABLED); 
        GC_CA_DomainLayer.QueryEditor qrSet = new GC_CA_DomainLayer.QueryEditor('GC_Credit_App_Setting__mdt', ' where Country_Code__c =  \'' + locale + '\'');
        configList = (List < GC_Credit_App_Setting__mdt > ) qrSet.ResultSet;
        System.Debug('checking locale value---'+locale);
        System.Debug('checking locale configQueryResult---'+configList); 
        for(GC_Credit_App_Setting__mdt configItem :configList ){
            if(!hasCatCard && (configItem.CatCard__c != null) && configItem.CatCard__c == true){
                hasCatCard = true;
            } else if(!hasOCA && (configItem.OCA_Retail__c != null) && configItem.OCA_Retail__c == true) {
                hasOCA = true;
                
            }
        } 

        hasCatCardOrOCA = hasCatCard || hasOCA;
        applicationAccessWrapper acw = new applicationAccessWrapper();
        acw.hasCatCard = hasCatCard;
        acw.enableDual = DUAL_DESIGN_ENABLED;
        acw.hasCatCardOrOCA= hasCatCardOrOCA;
        acw.hasOCA = hasOCA;
        acw.pilotProgram = DUAL_PILOT_PROGRAM;
        return acw;
    }
    //End of getApplicationAccessInformation Method 
    
   /* @AuraEnabled(cacheable=true)
     public static List<Dealer_Location__c> getPilotDealerName(){
         DealerInfo dealerInfos = new DealerInfo();
         return dealerInfos.getPilotDealerNames();
     }
     
     private without sharing class DealerInfo {
         private List<Dealer_Location__c> getPilotDealerNames(){ 
             return [SELECT Dealer_Name__c FROM Dealer_Location__c WHERE Dual_Design__c = true AND Country__c =: GC_Utility.currentUserCountry ];
         }
     }  */
    @AuraEnabled
    public static GC_OCA_DetailController.OCAInformationWrapper getApplication() {
        GC_OCA_DetailController.OCAInformationWrapper wrapperResponse = new GC_OCA_DetailController.OCAInformationWrapper();
        User currentUser = GetUserByID(userinfo.getUserId());
        List<String> accIdset = GC_OCA_Utils.getAccContactRelation(GetUserByID(userinfo.getUserId()).ContactId);
        
        AdminUtility.wait(5000);

        list<string> statusList = (currentUser.Portal_Country__c == 'US' && Credit_App_Screen_Setting__mdt.getInstance('Landing_Page_Dual_US').Display_Submitted_Application__c == true) ?  
                                        GC_OnlineCreditAppController.HIDDEN_OCA_STATUS_VALUES_REDESIGN : GC_OnlineCreditAppController.HIDDEN_OCA_STATUS_VALUES;
    
        List<Online_Credit_Application__c> creditApplications = [
                Select Id, OwnerId,Dual_Design_OCA__c, Name, Account__c, ACN__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c,
                        FIEL_Serial_Number__c,Number_of_Employees__c,Total_Revenues_Turnover__c,Website__c,Mexico_Business_type__c,
                        Bankruptcy_Description__c, Credit_Amount__c, Federal_Tax_ID_Number__c,Total_Net_Asset_Position__c,
                        Prior_Bankruptcy__c, Status__c,Retail_Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c,Clear_ID_eID_Number__c,
                        LastModifiedDate, CreatedDate,OCA_Saved_State_Index_Number__c, toLabel(Last_Saved_Step__c), Opportunity__c, Expiration_Timestamp__c,
                        Primary_Applicant_Email__c,Is_Account_fields_Changed__c,Auto_Decision__c,Conditional_Approval_Accepted__c,
                        /* START 88540: Updated logic for AU dual record type */
                        OCA_Locale__c,Equipment__c,Work_Tools__c,Parts_Sevices__c,Rental__c,
                        /* END 88540: Updated logic for AU dual record type */
                        //business contact attributes //san add
                        Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
                        Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.Fax,

                        //account attributes
                        Account__r.Industry, Account__r.Cust_Business_Start_Date__c,
                        Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
                        Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,
                        Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet,
                        Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
                        Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,
                        Account__r.Description, Account__r.Business_Type__c,RecordtypeId,RecordType.Name,

                //all owners
                (SELECT Id, Name, Online_Credit_Application__c, Online_Credit_Application__r.Expiration_Timestamp__c, Business_Email__c, Activated_Flag__c, Activated_Timestamp__c, 
                 Signed__c, Contact__c, Contact__r.Name, Is_Primary__c, Business_Name__c, First_Name__c, Last_Name__c, Co_Signer_Type__c, Co_Applicant_Type__c 
               
                 FROM Online_Credit_Application_Owners__r where Is_Primary__c = false and  Co_Applicant_Type__c != '')
                //added Co_Applicant_Type__c != '' condition for MX 
                FROM Online_Credit_Application__c
                WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset) //TODO remove this if cross account OCA are ever allowed
                AND Status__c NOT IN :statusList
            WITH USER_MODE 
            ORDER BY CreatedDate DESC              
            LIMIT 1
        ];
       // System.Debug('###'+JSON.serialize(creditApplications));
         
        if(creditApplications.size() > 0){
            wrapperResponse.oca = creditApplications[0];
            wrapperResponse.ocaOwners = GC_OnlineCreditAppController.getOwnersByOCAId_Minimal(creditApplications[0].Id);

           // System.Debug(JSON.serialize(wrapperResponse.ocaOwners));
        }
        
        return wrapperResponse;
          
    }

    @AuraEnabled
    public static Boolean hasCoApp(string locale){
        Boolean result = true;
        list<GC_Credit_App_Setting__mdt> creditAppSettings = [select Display_Co_Applicants__c from GC_Credit_App_Setting__mdt where Country_Code__c =: locale WITH SECURITY_ENFORCED];
        for (GC_Credit_App_Setting__mdt ca: creditAppSettings){
            if(ca.Display_Co_Applicants__c == true){
                result = true;
                break;
            }else{
                result = false;
            }
        }
        return result;
    }

    /**
    * @author  dbacher, salesforce.com
    * @date    7/31/18
    *
    * @description Cancel the current OCA, from the UI only an In Progress OCA can be canceled by the record owner
    *
    * @return GC_Utility.DetailedResponse
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date         Developer           Description
    * -----------------------------------------------------------------------------
    * 7/31/18      dbacher             Initial Creation
    */
    @AuraEnabled
    public static GC_Utility.DetailedResponse cancelApplication(Id ocaId) {

        list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return null;
        }

        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
            Online_Credit_Application__c oca = new Online_Credit_Application__c(
                    Id = ocaId,
                    Status__c = GC_OnlineCreditAppController.OCA_STATUS_CANCELLED
            );

            //Added Security changes - US :51639
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
                update securityDecisionOCAUpdate.getRecords(); 
                System.debug('check securityDecisionUpdate.getRecords -'+oca);
            }

            // update oca;
            response.isSuccess = true;
        }
        catch (Exception e){
            System.Debug(e.getMessage());
            System.Debug(e.getStackTraceString());

            response.isSuccess = false;
            response.message = Label.GC_CancelOCAError;
        }

        return response;
    }

    @AuraEnabled
    public static GC_Utility.DetailedResponse deleteApplication(Id ocaId) {

        list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return null;
        }

        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        Boolean DUAL_DESIGN_ENABLED = GC_Utility.getCountrySettings().Enable_Dual_Design__c;
        System.Debug('dualenabled@@--'+DUAL_DESIGN_ENABLED); 
           
        try{
            Online_Credit_Application__c oca;
           
             oca = new Online_Credit_Application__c(
                    Id = ocaId,
                    Status__c = GC_OnlineCreditAppController.OCA_STATUS_DELETE
               );
            
            //Added Security changes - US :51639
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
                update securityDecisionOCAUpdate.getRecords(); 
                System.debug('check securityDecisionUpdate.getRecords -'+oca);
            }

            // update oca;
            response.isSuccess = true;
        }
        catch (Exception e){
            System.Debug(e.getMessage());
            System.Debug(e.getStackTraceString());

            response.isSuccess = false;
            response.message = Label.GC_CancelOCAError;
        }

        return response;
    }

    @AuraEnabled
    public static GC_Utility.DetailedResponse changeStatusOldOca(Id ocaId) {

        list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return null;
        }

        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
       // Boolean DUAL_DESIGN_ENABLED = GC_Utility.getCountrySettings().Enable_Dual_Design__c;
      //  System.Debug('dualenabled@@--'+DUAL_DESIGN_ENABLED); 
        try{
             
         Online_Credit_Application__c   oca = new Online_Credit_Application__c(
                    Id = ocaId,
                    Status__c = OLDOCA,
                    Retail_Status__c = OLDOCA
            );

            //Added Security changes - US :51639
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
                update securityDecisionOCAUpdate.getRecords(); 
                System.debug('check securityDecisionUpdate.getRecords -'+oca);
            }
            
            // update oca;
            response.isSuccess = true;
           }
           catch (Exception e){
            System.Debug(e.getMessage());
            response.isSuccess = false;
            response.message = Label.GC_CancelOCAError;
            }
            return response;
    }

    @AuraEnabled
    public static string updateEmail (list<Online_Credit_Application_Owner__c> ownerList){

        Set<Id> ocaIds = new Set<Id>();
        for(Online_Credit_Application_Owner__c applicant: ownerList){
            System.debug('check oca id--'+applicant.Online_Credit_Application__c);
            if(!String.isBlank(applicant.Online_Credit_Application__c)){
                ocaIds.add(applicant.Online_Credit_Application__c);
            }
        }

        List<Online_Credit_Application__c> accessCheckRecords = new List<Online_Credit_Application__c>([Select Id From Online_Credit_Application__c where Id in : ocaIds with user_mode]);
        if(accessCheckRecords.isEmpty()){
            return null;
        }

        string result = '';
        try{
            //Added Security changes - US :51639
            if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, ownerList);
                update securityDecisionOCAUpdate.getRecords(); 
                System.debug('check securityDecisionUpdate.getRecords -'+ownerList);
            }
            // update ownerList;
            result = 'success';
        }
        catch (Exception e){
            result = 'update failed';
        }
        return result;
    }

    @AuraEnabled
    public static string resendCoApEmail (Online_Credit_Application_Owner__c owner){
       // System.Debug('owner  owner' + owner);
        string result = '';
        Online_Credit_Application__c oca = [select id, Expiration_Timestamp__c, Mexico_Business_type__c from Online_Credit_Application__c where id IN (select Online_Credit_Application__c from Online_Credit_Application_Owner__c where id =:owner.Id)
                                            with USER_MODE
                                           ];
        list<Online_Credit_Application_Owner__c> owners =  new list<Online_Credit_Application_Owner__c>();
        owners.add(owner);
        
        //System.debug('oca'+oca);
        try{            
            // update the encrypted string so the email link expiration date is reset
            GC_OCA_ApplicantInformationController.updateEncryptStringToOwner(owners, oca);     
            
            owner.Activated_Flag__c = true;
            owner.Activated_Timestamp__c = system.now();
           // System.debug('owner.id'+owner.id);
            //update owner;
            
                // Checkmarx changes for US21808 -- START               
                List<Online_Credit_Application_Owner__c> listOwnerUpdate = new List<Online_Credit_Application_Owner__c>{ owner };
                SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOwnerUpdate);
                update securityDecisionOwnerUpdate.getRecords();                
                // Checkmarx changes for US21808 -- END            
            
            owner.Activated_Flag__c = false;  
            //update owner;
            securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOwnerUpdate);
            update securityDecisionOwnerUpdate.getRecords();                            
            oca.Expiration_Timestamp__c = null;
            //update oca;
            
                // Checkmarx changes for US21808 -- START               
                List<Online_Credit_Application__c> listOCAUpdate = new List<Online_Credit_Application__c>{ oca };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
                update securityDecisionOCAUpdate.getRecords();   
                     
                // Checkmarx changes for US21808 -- END               
            
            oca.Expiration_Timestamp__c = system.now().addhours(48);
           // update oca;
            securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listOCAUpdate);
            update securityDecisionOCAUpdate.getRecords();             
            result = 'success';
        }
        catch (Exception e){
            result = 'update failed';
        }
        return result;
    }

    //this method resets the timestamp token so the coapplicant can open the landing page from a newly sent email
    private static void updateOwnerEncryptedString(id ownerId){
        Online_Credit_Application_Owner__c owner = [select id, Business_Email__c, Encrypted_String__c,Encrypted_String_Link__c from Online_Credit_Application_Owner__c where id = :ownerId WITH SYSTEM_MODE LIMIT 1];
        owner.Encrypted_String__c = GC_OnlineCreditAppController.encryptString(owner);
        owner.Encrypted_String_Link__c = GC_OCA_ApplicantInformationController.getEncryptedStringLink(owner.Encrypted_String__c, owner.User_Locale__c);
        Database.update(owner, true, AccessLevel.SYSTEM_MODE);
    }
    
    @AuraEnabled
    public static string saveCoApEmail(Online_Credit_Application_Owner__c owner){

        list<sObject> sObj = AccessControllUtil.AccessCheck(owner.Online_Credit_Application__c);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return null;
        }

        string result = '';
        try{
            //Added Security changes - US :51639
            if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>{ owner };
                SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, ownerList);
                update securityDecisionOCAUpdate.getRecords(); 
                System.debug('check securityDecisionUpdate.getRecords -'+ownerList);
            }
            // update owner;
            result = 'success';
        }
        catch (Exception e){
            result = 'update failed';
        }
        return result;
    }
    
    
    /*@AuraEnabled
    public static GC_Utility.DetailedResponse printApplication (Online_Credit_Application__c oca, string countryLocale, string LetterType){
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();        
        List<QuoteLineItem> QI = new List<QuoteLineItem>();
        SB_Ref_Table__c refClass = new SB_Ref_Table__c();
        //response = generateOpportunityLetter(letterType, oca.Opportunity__c, '', QI, refClass);
        return response;
    }*/
    
    public class downloadedDocWrapper{
        @AuraEnabled public String docPublicUrl {get;set;}
        @AuraEnabled public Boolean isSuccess {get;set;}
    }
    
    @AuraEnabled
    public static downloadedDocWrapper generateOCALetter (Online_Credit_Application__c oca,string locale){
        
        Online_Credit_Application__c allowedOCA = [SELECT Id FROM Online_Credit_Application__c 
                                                   WHERE id = :oca.id 
                                                   WITH USER_MODE 
                                                   LIMIT 1];
        if( allowedOCA == null ){
            System.Debug(' No Access ');
            return null;
        }
        
        // Access check is taken care in GenerateOppController class Oct 9, 2024
        System.Debug('OCA ID = '+ oca.id);
        // System.Debug('Opp id = ' + String.valueOf(oca));
        string letterName = CUSTOMER_LETTER;//'OCA_CustomerLetter_'; //+ pdfLanguage;
        downloadedDocWrapper docWrap = new downloadedDocWrapper ();
        docWrap = generateOCALetterGeneric( oca, locale, letterName);
        return docWrap;
         
    } 

    @future (callout=true)
    public static void performeDocsProcess(String ocaId, Boolean fromSubmit) {

        list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return ;
        }

        //  List<OCA_Call_History_Tracker__c> trackerList = getOcaTrackerList(ocaId);
        Online_Credit_Application__c   oca = GC_OCA_Utils.getOcaApplication(ocaId);
        //   oca.Sent_to_eDocs_for_eSignature__c = true;
        //   update oca;
          String locale = GC_Utility.currentUser.Portal_locale__c;
          string letterName = CUSTOMER_LETTER;//'OCA_CustomerLetter_'; //+ pdfLanguage;
          downloadedDocWrapper docWrap = new downloadedDocWrapper ();
          docWrap = generateOCALetterGeneric( oca, locale, letterName);
          Online_Credit_Application__c oca1 = new Online_Credit_Application__c(id =ocaId, Account__c = oca.Account__c);
          oca1.Sent_to_eDocs_for_eSignature__c = false;
           update oca1;
          
        //   SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP WSDoc = new SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP ();
        //   SFWSSFrequestOppletter.OpportunityLetterRequestType  request1 = new OppLetterQueryUtil().populateToClass('OCA DocuSign Customer Letter',oca.Opportunity__c,null,QLI,ocaLetter,OpportunityLetter);
        //   string WSResponse =  WSDoc.getOpportunityLetter(request1);
        //   SB_Utility toolkit = new SB_Utility();
        //   String error = toolkit.getError(WSResponse);
        //   String att = toolkit.getAttachment(WSResponse);
        //   system.debug('att 399'+att);
        //    add system.enqueuejob here and make docusignbackend callout.
        //   Get the response and send it to Docusign callout.
        //  return docWrap;
        GC_OCA_Utils.trackCalloutStart(MXDocSign, ocaId,false);
        System.enqueueJob(new GC_OCA_Schedule_docusign_Callout(oca1,docWrap));
      }

    @AuraEnabled
    public static void createCookie(String cookieType){
        Cookie buttonTypeCookie = new Cookie('buttonType', cookieType, null, -1, true, 'Secure');
        // Set the new cookie for the page
        ApexPages.currentPage().setCookies(new Cookie[] {
            buttonTypeCookie
        });
    }

    public static  downloadedDocWrapper generateOCALetterGeneric (Online_Credit_Application__c oca,string locale, String letterNameDescription){
        string result = '';
        User currentUser = GetUserByID(userinfo.getUserId());
        if(oca == null || (oca != null && (!String.isBlank(oca.opportunity__c) || !String.isBlank(oca.ownerId)))){
            oca = GC_OCA_Utils.getOcaApplication(oca.id);
         //   System.Debug('check Owner id'+oca.ownerId + 'opp'+oca.opportunity__c);
            
            //[select id, opportunity__c, ownerId from Online_Credit_Application__c where id =: oca.id];
        }
       // User userlang = [select id, Portal_Language__c from User where Id =: userinfo.getUserId()];
       //  System.Debug('userlang== ' + userlang);
        //User userlang = [select id, Portal_Language__c from User where Id =: oca.ownerId];
      //  User userObject = new User();
        User userlang = GC_Utility.currentUser;
        system.debug('userlang=='+userlang);
       // userObject = userlang;
        System.Debug('Opp id = ' + oca.Opportunity__c);
        downloadedDocWrapper docWrap = new downloadedDocWrapper ();
        list<QuoteLineItem> QLI = new list<QuoteLineItem>();//[select id from QuoteLineItem where quoteId =: q.id];
        string pdfLanguage = 'en_AU';
        //  if(userlang != null)
        //  {pdfLanguage = userlang.Portal_Language__c;
        //  }
        if (userlang != null && userlang.Portal_Language__c != null & userlang.Portal_Language__c != ''){
          
            pdfLanguage = userlang.Portal_Language__c;
           // System.debug('pdfLanguage '+pdfLanguage);
            //  System.debug('test1');
        }
        else if( userlang != null && userlang.Portal_Locale__c != null & userlang.Portal_Locale__c != '') {
           //   System.debug('test2');
            pdfLanguage = userlang.Portal_Locale__c;
        }
        
              //  System.Debug('==> pdfLanguage' + pdfLanguage);
                        System.Debug('==> letterNameDescription' + letterNameDescription);

        string letterName = '';
        if(oca.Dealer_Name__c != null){
           oca = [SELECT id,Opportunity__c,Dealer_Name__r.Enrolled_in_Pilot_Program__c
                   FROM Online_Credit_Application__c where id = :oca.id
                    WITH USER_MODE 
                   limit 1 ];
            
            list<Account> accounts = new list<Account>();
            string query = '';
            Id dealerId = oca.Dealer_Name__c;
                   
            query = 'SELECT Id, Enrolled_in_Pilot_Program__c';
            query = query + ' FROM Account WHERE Id =: dealerId';
                   
            accounts = GC_OCA_ApplicantInformation_SytemContext.executeDealerPilotQuery(query, dealerId);     
                   
            if (accounts.size() > 0) {              
                if(accounts[0].Enrolled_in_Pilot_Program__c == true){
                    string dealerPilot = GC_OCALandingController.DEALER_PILOT;
                    letterName = letterNameDescription + dealerPilot + pdfLanguage;
                }
                else{
                        letterName = letterNameDescription + pdfLanguage;
                    }
                }	        
            }
            else{
                letterName = letterNameDescription + pdfLanguage;
        }
        
      //  System.Debug(' ==> letterName' + letterName);
        List<SB_Ref_Table__c> ocaLetters = new List<SB_Ref_Table__c>();
        ocaLetters = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                        Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c =: letterName WITH SECURITY_ENFORCED];
     //  System.Debug('letter ref = ' + ocaLetters[0]);
        try{
            if( ocaLetters.size() > 0 )
            {
                GC_Utility.DetailedResponse response = generateOppController.generateOpportunityLetter('OCA Customer Letter', oca.Opportunity__c, null, QLI, ocaLetters[0]);
                System.Debug(' generate CVA response:'+response);
                result = response.message;
            }
        }catch(Exception e){
            System.Debug('checkk 111'+e.getStackTraceString());
            System.Debug('getMessage '+e.getMessage()); System.Debug('getLineNumber '+e.getLineNumber());
        }

        if(result !='' ){
             List<ContentDocument> documents;
             documents = [SELECT Id, Title FROM ContentDocument WHERE Id =:result WITH USER_MODE];
        
            if(documents != null && documents.size()>0 ){
			ContentDistribution cd = [SELECT Id, ContentDownloadURL, DistributionPublicUrl FROM ContentDistribution WHERE ContentDocumentId =:documents[0].Id WITH USER_MODE LIMIT 1];
                if (cd != null) {
                    if (cd.DistributionPublicUrl != null) {
                        docWrap.docPublicUrl = cd.DistributionPublicUrl;
                    } else if (cd.ContentDownloadURL != null) {
                        docWrap.docPublicUrl = cd.ContentDownloadURL;
                    }
                }
                docWrap.isSuccess = true;
                
               // System.Debug(' docWrap.docPublicUrl' + docWrap.docPublicUrl+ '&type=invoice_pdf');
            } 
        }  
        return docWrap;

    }

    public static User GetUserByID(ID userID){
    
        User theUser = [
                SELECT Id, ContactId, Contact.FirstName, Contact.LastName, Contact.Title, Contact.Email,
                        Contact.Phone, Contact.Fax, Contact.Account.RecordType.Name,
                        Contact.AccountId, Contact.Account.Industry, Contact.Account.Cust_Business_Start_Date__c,
                        Contact.Account.State_Incorporated__c,Contact.Account.Country_of_incorporation__c, Contact.Account.ShippingCountry, Contact.Account.ShippingStreet,
                        Contact.Account.ShippingCity, Contact.Account.ShippingState, Contact.Account.ShippingPostalCode,
                        Contact.Account.Shipping_County__c, Contact.Account.BillingCountry, Contact.Account.BillingStreet,
                        Contact.Account.BillingCity, Contact.Account.BillingState, Contact.Account.BillingPostalCode, Contact.Account.Billing_Country_OCA__c,
                        Contact.Account.Billing_County__c, Contact.Account.Name, Contact.Account.Doing_Business_As_if_any__c,
                        Contact.Account.Description, Contact.Account.Business_Type__c, Contact.Account.Customer_Classification__c, Contact.Account.Cust_DBA__c,
                        Contact.Account.CIC_Code__c, Contact.Account.OCA_Industry__c, Portal_Country__c
                FROM User
                WHERE Id = :userID
            WITH SECURITY_ENFORCED
        ];

        return theUser;
    }
         @AuraEnabled
        public static ocaUrlResult getFieldAccountChange(String ocaId){

            list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
            if(sObj == null || sObj.isEmpty() ){
                system.debug('No access');
                return null;
            }

            String sitePrefix = Site.getPathPrefix(); // Added by SM for path prefix
            ocaUrlResult resultWrapper = new ocaUrlResult();
            resultWrapper.nonDualUrl 
                = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_NonDual_App_URL').Long_Value__c :GP_Properties__c.getInstance('GC_OCA_NonDual_App_URL').Long_Value__c ;
            resultWrapper.nonDualRetailUrl 
                = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_NonDual_Retail_App_URL').Long_Value__c:GP_Properties__c.getInstance('GC_OCA_NonDual_Retail_App_URL').Long_Value__c;
            resultWrapper.nonDualCatCardUrl 
                = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_NonDual_CatCard_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_NonDual_CatCard_App_URL').Long_Value__c;
            resultWrapper.dualUrl 
                = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_App_URL').Long_Value__c;
            resultWrapper.dualRetailUrl 
                = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_Retail_App_URL').Long_Value__c : GP_Properties__c.getInstance('GC_OCA_Dual_Retail_App_URL').Long_Value__c ;
            resultWrapper.dualCatCardUrl 
                = !String.isblank(sitePrefix)? sitePrefix + GP_Properties__c.getInstance('GC_OCA_Dual_CatCard_App_URL').Long_Value__c:GP_Properties__c.getInstance('GC_OCA_Dual_CatCard_App_URL').Long_Value__c;
           
            if(String.isblank(ocaId)){
                resultWrapper.dualEnabled = false;
                return resultWrapper;
            }
            try{
                Online_Credit_Application__c oca = new Online_Credit_Application__c(id = ocaId,is_Account_fields_Changed__c = true );
                update oca;
                system.debug('called==='+oca); 
               //  GC_OCA_DetailController.OCAInformationWrapper ocaRec = GC_OnlineCreditAppController.getApplicationByID(ocaId);
                 //system.debug('ocaRec 683'+ocaRec);
                 Online_Credit_Application__c creditApplications = [Select Id,Dual_Design_OCA__c from Online_Credit_Application__c where Id =:ocaId WITH USER_MODE];
               
                 TA_Country__c taCountry = GC_OnlineCreditAppController.getCountrySettingvalue();
                resultWrapper.dualEnrolledPillotEnabled = taCountry.OCA_pilot_program__c; 
                resultWrapper.ocaStartedAsDual =creditApplications.Dual_Design_OCA__c;
                resultWrapper.dualEnabled = GC_Utility.getCountrySettings().Enable_Dual_Design__c;
                return resultWrapper;
            }
            catch(Exception e){
                system.debug('Limit exception---'+e.getMessage());
            //    result = 'update failed';
          

            }
            resultWrapper.dualEnabled = false;
            return resultWrapper;
        }

       //US 11273
        @AuraEnabled
        public static CardInfoWrapper getCardInfo(Id ocaId){

            list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
            if(sObj == null || sObj.isEmpty() ){
                system.debug('No access');
                return null;
            }

            CardInfoWrapper cardWrap = new CardInfoWrapper();
            Id ocaIdValue = ocaId;
            List<Online_Credit_Application__c> oca = [ select id,Dual_Design_OCA__c, Status__c,Application_ID__c,Account__r.Enrolled_in_Pilot_Program__c,Account__r.BillingPostalCode,
            Business_Contact__r.Name,OCA_Locale__c,CardNumber__c,CardExpDate__c,Decision_Date__c,Card_Info_Decision_Date__c,Account__r.AccountNumber
            from Online_Credit_Application__c where id = :ocaIdValue  and Status__c  <> 'To be Deleted' 
                                                     WITH USER_MODE 
                                                      limit 1 ];
            if(oca.size()>0)
            {
                //Configure Card view button from country setting - start 
                cardWrap.ocaLocale =oca[0].OCA_Locale__c;
                String cnty = TA_Cls_GenericUtility.getCountry(oca[0].OCA_Locale__c);
                if(cnty !=null)
                {
                    List<TA_Country__c> ta=[select id ,OCA_Pilot_Program__c, OCA_View_Card_Info_Button__c from TA_Country__c where 
                                      name =: cnty 
                                           WITH USER_MODE
                                           limit 1];
                    if(ta.size()==1){
                        cardWrap.isVisible = ta[0].OCA_View_Card_Info_Button__c;
                        cardWrap.dualEnrolledPillotEnabled = ta[0].OCA_Pilot_Program__c;
                    }
                }
                if(oca[0].OCA_Locale__c != 'en_AU')
                {
                //Configure Card view button from country setting - end
                cardWrap.status =oca[0].Status__c;
                if(oca[0].Account__r.BillingPostalCode != null)
               // system.debug('597'+ oca[0].Account__r.BillingPostalCode);
                    cardWrap.postalCodeValue =oca[0].Account__r.BillingPostalCode;
                cardWrap.ocaStartedAsDual =oca[0].Dual_Design_OCA__c;
                   // system.debug('599'+ cardWrap.postalCodeValue);
                if(oca[0].Business_Contact__r != null)
                    cardWrap.applicantNameValue =oca[0].Business_Contact__r.Name ;
                if(oca[0].CardExpDate__c != null && oca[0].CardExpDate__c != '')
                {   
                    String expDate = oca[0].CardExpDate__c;
                    cardWrap.cardExpDateValue =expDate.substring(0,2) + '/' +expDate.substring(2,6);
                }
                if(oca[0].CardNumber__c != null){
                    cardWrap.cardNameValue =oca[0].CardNumber__c;
                    cardWrap.cardDecisionDate = oca[0].Decision_Date__c;
                    cardWrap.cardInfoDecisionDate = oca[0].Card_Info_Decision_Date__c; // US: 56119
                } 
            }
            // Seperated for AU as part of story 75737
            else if(oca[0].OCA_Locale__c == 'en_AU')
            {  
                //system.debug('=oca[0].Status__c: '+ oca[0].Status__c); 
                 cardWrap.status =oca[0].Status__c;
                if(oca[0].Account__r.BillingPostalCode != null )
                {
                   // system.debug('597'+ oca[0].Account__r.BillingPostalCode);
                    cardWrap.postalCodeValue =oca[0].Account__r.BillingPostalCode;
                    system.debug('599'+ cardWrap.postalCodeValue);
                }
                //system.debug('859'+ oca[0].Account__r.AccountNumber);
                if(oca[0].Account__r.AccountNumber != null)
                {
                    cardWrap.cardNameValue =oca[0].Account__r.AccountNumber;
                }
            }
            }
            System.debug('cardWrap values' + cardWrap);
            return cardWrap;
        }
        
        public class CardInfoWrapper{
            @AuraEnabled
            public String cardNameValue {get; set;}
            @AuraEnabled
            public String ocaLocale {get; set;}
            @AuraEnabled
            public String applicantNameValue {get; set;}
            @AuraEnabled
            public String cardExpDateValue {get;set;} 
            @AuraEnabled
            public String postalCodeValue {get;set;} 
            @AuraEnabled
            public DateTime cardDecisionDate {get;set;}
            @AuraEnabled
            public DateTime cardInfoDecisionDate {get;set;} // US: 56119
            @AuraEnabled
            public Boolean isVisible {get;set;} 
            @AuraEnabled
            public String status {get;set;} 
            @AuraEnabled
            public Boolean ocaStartedAsDual {get;set;}
            @AuraEnabled
            public Boolean dualEnrolledPillotEnabled {get;set;}
            
            //
            public CardInfoWrapper(){
                this.cardNameValue = '';
                this.applicantNameValue = '';
                this.cardExpDateValue = '';
                this.postalCodeValue = '';
                this.status ='';
                this.ocaLocale='';
                this.isVisible = false;
            }
    }

     public class ocaUrlResult {
        @AuraEnabled
        public String nonDualUrl { get; set; }
    
        @AuraEnabled
        public String nonDualRetailUrl { get; set; }

        @AuraEnabled
        public String nonDualCatCardUrl { get; set; }
         
        @AuraEnabled
        public String dualUrl { get; set; }
    
        @AuraEnabled
        public String dualRetailUrl { get; set; }
         
        @AuraEnabled
        public String dualCatCardUrl { get; set; }

        @AuraEnabled
        public Boolean dualEnabled { get; set; }
          @AuraEnabled
            public Boolean ocaStartedAsDual {get;set;}
            @AuraEnabled
            public Boolean dualEnrolledPillotEnabled {get;set;}
       
    }

     @AuraEnabled
     public static boolean enableDealerTermAgreement(Online_Credit_Application__c ocaRec){
         try {
             
             list<sObject> sObj = AccessControllUtil.AccessCheck(ocaRec.ID);
             if(sObj == null || sObj.isEmpty() ){
                 //   system.debug('No access');
                 return null;
             }
             Online_Credit_Application__c ocaData =  GC_OnlineCreditAppController.getOCAById(ocaRec.ID);
             TA_Country__c taCountry = GC_OnlineCreditAppController.getCountrySettingvalue();
             // Sobject accountObj = new Account(Id=ocaData.dealer_name__c);
             
             // Removed user mode as the query was not working.
             // Attempted to use Flow to avoid a dynamic query, but due to the sequence of execution, the necessary data is not being passed correctly. 
             list<Terms_and_Agreement__c> termsAgreement = new list<Terms_and_Agreement__c>();
             string query = '';
             Id dealerId = ocaData.dealer_name__c;      
             query = 'SELECT Id, Account__c';
             query = query + ' FROM Terms_and_Agreement__c WHERE Account__c =:dealerId and is_active__c =true';     
             termsAgreement = GC_OCA_ApplicantInformation_SytemContext.executeDealerPilotQuery(query, dealerId);   
             
             if (termsAgreement.size() > 0) {   
                 List<ContentDocumentLink> conDoc = new List<ContentDocumentLink>();
                 query = '';
                 ID termId = termsAgreement[0].Id;            
                 query = 'SELECT Id, ContentDocumentId';
                 query = query + ' FROM ContentDocumentLink WHERE LinkedEntityId =:termId LIMIT 1';    
                 conDoc = GC_OCA_ApplicantInformation_SytemContext.executeContentDocument(query,termId);  
                 system.debug('in 884'+ocaData.Dealer_Name__r.Dealer_MTSA_Signed__c);
                 system.debug('in 885'+taCountry.Enable_OCA_Dealer_TNC__c);
                 system.debug('in 886'+conDoc.size());

                 if(ocaData.Dealer_Name__r.Dealer_MTSA_Signed__c && taCountry.Enable_OCA_Dealer_TNC__c && !conDoc.isEmpty()){
                     return true;                   
                 }else{
                     return false;
                 }
             }
             else{
                 return false;
             }
             
         } catch (Exception e) {
             System.debug('Error in query: ' + e.getMessage());
             return false;
         }
     }

    @AuraEnabled
    public static Online_Credit_Application__c sendOCAdetail(Online_Credit_Application__c ocaRec){
        list<sObject> sObj = AccessControllUtil.AccessCheck(ocaRec.ID);
        if(sObj == null || sObj.isEmpty() ){
         //   system.debug('No access');
            return null;
        }
        Online_Credit_Application__c ocaData =  GC_OnlineCreditAppController.getOCAById(ocaRec.ID);
        return ocaData;
    }
    
    /* START 75730: Get the information from OCA Decision obj */
     @AuraEnabled
     public static OCA_Decision__c getDecision(Id ocaId){
         OCA_Decision__c ocad = new ocaDecision().ocaDecisionInfo(ocaId);
         return ocad;
     }
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class ocaDecision{
        private OCA_Decision__c ocaDecisionInfo(Id ocaId){
            OCA_Decision__c ocadInfo = [SELECT Id, OCA__r.Id, OCA__r.Equipment__c, OCA__r.Work_Tools__c, OCA__r.Parts_Sevices__c, Status__c FROM OCA_Decision__c WHERE OCA__r.Id =:ocaId WITH SYSTEM_MODE LIMIT 1];
            return ocadInfo;
        }
    }
    /* END 75730: Get the information from OCA Decision obj */

    @AuraEnabled
    public static GC_OCA_SubmittedApplicationController.uiDesignCheckWrapper checkForSubmittedApplication(){
        return GC_OCA_SubmittedApplicationController.checkForSubmittedApplication();
    }

}