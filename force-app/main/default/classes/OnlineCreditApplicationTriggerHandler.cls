/**
* @author  dbacher, salesforce.com
* @date    7/18/18
* @group   
*
* @description
* Summary:      Functions to handle Online Credit Application Triggers
* Test Class:   OnlineCreditAppTriggerHandlerTest
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/18/18      dbacher             Initial Creation (US416)
*/
public without sharing class OnlineCreditApplicationTriggerHandler{
    
    // Static variable to define the 'Active' OCA statuses
    public static final List<String> ACTIVE_OCA_STATUS = new List<String>{'Primary Application', 'Submitted', 'Waiting on Co-Applicants'};
    public static final string OCA_SHARE_ACCESS_LEVEL = 'Edit';
    public static final string OCA_CAT_CARD_RECORD_TYPE_NAME = 'Cat Card Record Type';
    public static final string OCA_PAPER_RECORD_TYPE_NAME = 'Paper App Cat Card';
    public static final String RETAIL_RECORD_TYPE_DEVELOPER_NAME = 'OCA Retail Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_DUAL ='OCA Dual Record Type';
    public static final string Submit_Email_CatCard = 'Submit_Email_CatCard_';
    public static final string Dealer_Email_CatCard = 'Dealer_Email_CatCard_';
    public static final string Dealer_Email_DF = 'Dealer_Email_DF_';
    public static final string Submit_Email = 'Submit_Email_';
    public static final string Dealer_Email = 'Dealer_Email_';
    public static final string Sales_Support_Email = 'Sales_Support_Submission_Email_';
    public static final string Shared = '_Shared';
    public static final string Started = '_Started';
    public static final string NonShared = '_NonShared';
    public static final string ENGLISH = 'English';
    public static final String CAT_CARD_RECORD_TYPE_DEVELOPER_NAME = 'Cat_Card_Record_Type';
    public static final string FRANCAIS_CANADIEN = 'Français (Canadien)';
    //added by rohit 
    public static final String APPROVED = 'Approved';
    public static final String APPROVED_WITH_CONDITION = 'Approved with Conditions';
    public static final String CONDITIONAL_APPROVAL_NO ='No';
    public static final String OTHER = 'Other';
    public static final String REWARDS = 'Rewards';
   // public static final String CAT_CARD_RECORD_TYPE_DEVELOPER_NAME = 'Cat_Card_Record_Type';
    public static Final String EXECUTE_DECISION = 'EnableTriggerToCreateContactOnOCA';
    public static final String CatCard = 'CatCard';
   // public static final String  currentComponent = 'GC_OCA_CoApplicants';
    public static final String EN_CA = 'en_CA';
     public static final String FR_CA = 'fr_CA';
     public static final String EN_US = 'en_US';
     public static Boolean EXECUTE_AUTO_APPROVAL_CALLOUT_ONCE = false;
     public static final String US = 'US';  
     public static Boolean EXECUTE_REMOVE_CALLOUT_ONCE = false;
     public static final String OTHERS = 'Others';
     public static final String DUAL = 'Equipment Financing & Cat Commercial Account'; // updated US:82567
     public static final String CAT_CARD = 'Cat Commercial Account';
     public static final String RETAIL = 'Equipment Financing';
    
    /**
* @author  dbacher, salesforce.com
* @date    7/18/18
*
* @description Check that there are no Active OCAs associated to the current OCA's Account
* @param newOnlineCreditApplications list of new Online Credit Applications to be inserted
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/18/18      dbacher             Initial Creation (US416)
*/
//add for currency $ prefix
public static String getFormattedcurrency(Decimal amount,String locale){
    
    if(amount == null && locale == 'en_AU'){ // Added for AU-74874 story
        return '';
    }
    
    if(locale == 'en_US' ){
        if(amount != null){
       List<String> args = new String[]{'0','number','###,###,##0'};
       return '$'+ String.format(amount.format(), args);
        }
        else {
            return '';
        }
    }
    if(locale == 'en_CA' ){
        List<String> args = new String[]{'0','number','###,###,##0'};
        return '$'+ String.format(amount.format(), args);
     }
        if(locale == 'fr_CA' ){
            List<String> args = new String[]{'0','number','###,###,##0'};
            return String.format(amount.format(), args) + ' $';
         }
     return String.valueOf(amount);
}
    public static void checkForActiveOCA(List<Online_Credit_Application__c> newOnlineCreditApplications){
        Set<Id> accountIds = new Set<Id>();
        Map<Id, List<Online_Credit_Application__c>> accountToOCAs = new Map<Id, List<Online_Credit_Application__c>>();
        Map<Id, Account> accounts;
        
        // compile a list of accounts
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){
            // only look at OCA that are Active
            if(ACTIVE_OCA_STATUS.contains(oca.Status__c)) {
                accountIds.add(oca.Account__c);
                
                // add OCAs by Account to a Map, we will use this to ensure more than one active OCA is not being inserted for an Account
                if (!accountToOCAs.containsKey(oca.Account__c)) {
                    accountToOCAs.put(oca.Account__c, new List<Online_Credit_Application__c>());
                }
                accountToOCAs.get(oca.Account__c).add(oca);
            }
        }
        
        // query the accounts and get the number of active child OCA
        System.debug('ACTIVE_OCA_STATUS=' + ACTIVE_OCA_STATUS + ', accountIds=' + accountIds);
        accounts = new Map<Id, Account>([
            SELECT Id, (SELECT Id, Status__c FROM Online_Credit_Applications__r WHERE Status__c IN :ACTIVE_OCA_STATUS)
            FROM Account
            WHERE Id IN :accountIds
        ]);
        
        // loop through the OCA, if there are any Active OCA related to the Account, throw an error
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){
            Account a = accounts.get(oca.Account__c);
            List<Online_Credit_Application__c> otherOCAs = accountToOCAs.containsKey(oca.Account__c) ?
                accountToOCAs.get(oca.Account__c) : new List<Online_Credit_Application__c>();
            
            if((a != null && a.Online_Credit_Applications__r != null && a.Online_Credit_Applications__r.size() > 0) || (otherOCAs != null && otherOCAs.size() > 1)){
                oca.addError(Label.GC_ExistingOCAError);
            }
        }
    }
    
    /**
* @author  dbacher, salesforce.com
* @date    7/18/18
*
* @description Copies the status of the OCA to the Account while the OCA is active or was recently active
* @param newOnlineCreditApplications list of new Online Credit Application values
* @param oldOnlineCreditApplications map of new Online Credit Application values
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/18/18      dbacher             Initial Creation (US416)
*/
    public static void copyOCAStatusToAccount(List<Online_Credit_Application__c> newOnlineCreditApplications, Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        Map<Id, Account> accounts = new Map<Id, Account>();
        Map<Id,Id> dealerAcctsMapProspect = new Map<Id,Id>();
        // determine which OCA are still active
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){
            // get the old value from the map
            // on insert there will not be an old value so create an empty dummy
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ?
                oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();
            
            // if the new status is active OR the old status was active AND the old and new status are not the same
            // copy the new status value to the Account
            if((ACTIVE_OCA_STATUS.contains(oca.Status__c) || ACTIVE_OCA_STATUS.contains(oldOCA.Status__c))
               && oca.Status__c != oldOCA.Status__c)
            {
                Account a = new Account(
                    Id = oca.Account__c,
                    Active_OCA_Status__c = oca.Status__c
                );
                system.debug('account status = ' + a.Active_OCA_Status__c);
                system.debug('account status = ' + a.ShippingCountry);
                accounts.put(oca.Account__c, a);
                 
            }
            if(oca.Dealer_Name__c != oldOCA.Dealer_Name__c && oca.Dealer_Name__c != null && oca.OCA_Locale__c != null && oca.OCA_Locale__c.contains('en_AU') && oca.Account__c != null){
               
                dealerAcctsMapProspect.put(oca.Dealer_Name__c,oca.Account__c);
            }
            // Account a = new Account(
            //     Id = oca.Account__c);
            //     system.debug('account status = ' + a.ShippingCountry);
            //     system.debug('account street = ' + a.ShippingStreet);
        }
        Map<Id,Account> dealerMap = new Map<Id,Account>([SELECT Id,Dealer_Code_del__c,Name FROM Account WHERE Id IN: dealerAcctsMapProspect.keySet() WITH SYSTEM_MODE]);
        for(Account acct : dealerMap.values()){
            Account a = new Account(
                Id = dealerAcctsMapProspect.get(acct.Id),
                Dealer_Code_del__c = acct.Dealer_Code_del__c,
                 
                Dealer_Name__c = acct.name
            );
            accounts.put(dealerAcctsMapProspect.get(acct.Id), a); 
        }
         
      
        // update the accounts
        update accounts.values();
        

    }
    
    /**
*
* @description Creats shares for Additional Owners so that thy have access to the online credit aplication
* @param newOnlineCreditApplications map of new Online Credit Application values
* @param oldOnlineCreditApplications map of new Online Credit Application values
*
*/
    public static void copyOCAStatusToOCAOwners(Map<Id, Online_Credit_Application__c> newOnlineCreditApplications, Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        Set<Id> ocaStatusChangeIds = new Set<Id>();
        List<Online_Credit_Application_Owner__c> allOwners = new List<Online_Credit_Application_Owner__c>();
        
        for(Online_Credit_Application__c oca : newOnlineCreditApplications.values()){
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ?
                oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();
            
            if(oca.Status__c != oldOCA.Status__c){
                ocaStatusChangeIds.add(oca.Id);
            }
        }
        
        System.debug('ocaStatusChangeIds=' + ocaStatusChangeIds);
        if(Online_Credit_Application_Owner__c.SObjectType.getDescribe().isAccessible() && Online_Credit_Application_Owner__c.SObjectType.getDescribe().isUpdateable()){
            allOwners = [
                SELECT Id, Application_Status__c, Online_Credit_Application__c
                FROM Online_Credit_Application_Owner__c
                WHERE Online_Credit_Application__c IN: ocaStatusChangeIds WITH USER_MODE
            ];
            for(Online_Credit_Application_Owner__c ocaOwner : allOwners){
                ocaOwner.Application_Status__c = newOnlineCreditApplications.get(ocaOwner.Online_Credit_Application__c).Status__c;
            }
            update allOwners;
        }
    }
    
    /**
*
* @description Creats shares for Additional Owners so that thy have access to the online credit aplication
* @param newOnlineCreditApplications map of new Online Credit Application values
* @param oldOnlineCreditApplications map of new Online Credit Application values
*
*/
/*    public static void shareOCAWithAdditionalOwners(Map<Id, Online_Credit_Application__c> newOnlineCreditApplications, Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        Set<Id> allContactIds = new Set<Id>();
        Set<Id> ocasForPotentialShare = new Set<Id>();
        
        for(Online_Credit_Application__c oca : newOnlineCreditApplications.values()){
            //perform record sharing the first time the status is set to pending validation
            Online_Credit_Application__c oldOCa = oldOnlineCreditApplications.get(oca.Id);
            if(oca.Status__c != oldOCa.Status__C && GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS.equalsIgnoreCase(oca.Status__c)){
                ocasForPotentialShare.add(oca.Id);
            }
        }
        
        //query the related OCA Owner records
        System.debug('ocasForPotentialShare='+ocasForPotentialShare);
        List<Online_Credit_Application_Owner__c> ocaOwners = [SELECT Id, Contact__c, Online_Credit_Application__c, OwnerId FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c IN :ocasForPotentialShare];
        for(Online_Credit_Application_Owner__c ocaOwner : ocaOwners){
            if (ocaOwner.Contact__c != null){
                allContactIds.add(ocaOwner.Contact__c);
            }
        }
        
        System.debug('allContactIds='+allContactIds);
        if(!allContactIds.isEmpty()){
            Map<Id,Id> contactIdToUserIdMap = new Map<Id,Id>();
            for(User u: [SELECT Id, ContactId FROM User WHERE ContactId IN :allContactIds AND IsActive = true]){
                contactIdToUserIdMap.put(u.ContactId, u.Id);
            }
            
            List<Online_Credit_Application__Share> sharesToCreate = new List<Online_Credit_Application__Share>();
            List<Online_Credit_Application_Owner__c> ownersToUpdate = new List<Online_Credit_Application_Owner__c>();
            
            for(Online_Credit_Application_Owner__c owner : ocaOwners){
                if (owner.Contact__c !=null){               
                    
                    Id contactUserId = contactIdToUserIdMap.get(owner.Contact__c);
                    Online_Credit_Application__c oca = newOnlineCreditApplications.get(owner.Online_Credit_Application__c);
                    
                    if(contactUserId != null){
                        // if the contact's user isn't the owner, share the oca with the contact's user
                        if(oca.OwnerId != contactUserId){
                            sharesToCreate.add(new Online_Credit_Application__Share(
                                ParentId = oca.ID,
                                UserOrGroupId = contactUserId,
                                AccessLevel = OCA_SHARE_ACCESS_LEVEL
                            ));
                        }
                        
                        // change the ownership of the owner record to the contact's user
                        if(owner.OwnerId != contactUserId){
                            owner.OwnerId = contactUserId;
                            ownersToUpdate.add(owner);
                        }
                    }
                }
                
                else {
                    Online_Credit_Application__c oca = newOnlineCreditApplications.get(owner.Online_Credit_Application__c);
                    
                }
            }
            
            if(!sharesToCreate.isEmpty()){
                insert sharesToCreate;
            }
            
            if(!ownersToUpdate.isEmpty()) {
                update ownersToUpdate;
            }
        }
    }
    
*/
    public static void sendOCAEmails(Map<Id, Online_Credit_Application__c> newOnlineCreditApplications, Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        String ocaCatCardPhoneEmail = GC_OCA_Callout_Static_Value__mdt.getInstance('ocaCatCardPhoneEmail').Attribute_Value__c;
        Set < Id > accountIdSet = new Set < Id > ();
        //ocaList =newOnlineCreditApplications.values();
        for(Online_Credit_Application__c ocaObj :newOnlineCreditApplications.values()){
                accountIdSet.add(ocaObj.Account__c);
        }
        Map<Id, Account> accountMap = new Map<Id, Account>();
        accountMap = new Map<Id, Account>([
            SELECT Id,BillingStreet,BillingCity,BillingState,BillingCountry,
                   BillingPostalCode,Billing_Country_OCA__c 
            FROM Account
            WHERE Id IN :accountIdSet
        ]);
         // System.debug('>>>ocaList'+ocaList);
        System.debug('accountMap'+accountMap);
        System.debug('in OnlineCreditApplicationTriggerHandler=>sendOCAEmails method');
        list<Online_Credit_Application__c> submittedOCA = new list<Online_Credit_Application__c>();
        list<Online_Credit_Application__c> startedOCA = new list<Online_Credit_Application__c>();
        
        //String countryContactPhNo = '877-373-9510';
        String countryContactPhNo = GC_OCA_Callout_Static_Value__mdt.getInstance('countryphonesendocaemail').Attribute_Value__c;
        set<id> sBusinessContactId = new set<id>();
        
        for(Online_Credit_Application__c oca : newOnlineCreditApplications.values()){
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ?
                oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();
            system.debug('old status = ' + oldOCA.Status__c);
            system.debug('new status = ' + oca.Status__c);
            String CatCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById().get(oca.RecordTypeId).getName();
            String Country = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);

            if((CatCardRecordType == OCA_CAT_CARD_RECORD_TYPE_NAME || CatCardRecordType == OCA_OBJECT_RECORDTYPE_DUAL) 
             && oca.Mexico_Business_type__c == false && oca.OCA_Locale__c != 'en_AU'){ 
             if (trigger.isUpdate) {
                system.debug('inside trigger update '+ GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED);  
                 if(oldOCA.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED && oca.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED 
                  && (!String.isblank(oca.Auto_Decision__c) && ((oldOCA.Auto_Decision__c != oca.Auto_Decision__c && oca.Auto_Decision__c != APPROVED_WITH_CONDITION) 
                      || (oca.Auto_Decision__c == APPROVED_WITH_CONDITION && oca.Conditional_Approval_Accepted__c != oldOCA.Conditional_Approval_Accepted__c ) 
                      || (oca.Auto_Decision__c == APPROVED_WITH_CONDITION && oldOCA.Auto_Decision__c != null && oldOCA.Auto_Decision__c != oca.Auto_Decision__c)
                                                              ))){
                    sBusinessContactId.add(oca.Business_Contact__c);
                    submittedOCA.add(oca);
                    system.debug('submittedOCA'+submittedOCA);
                } 
              }
            }
            else if((CatCardRecordType == RETAIL_RECORD_TYPE_DEVELOPER_NAME && Country == US)){
                if(trigger.isUpdate && oldOCA.Status__c != GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED && oca.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED){
                   // if(oldOCA.Dealer_Email__c != oca.Dealer_Email__c){ 
                        sBusinessContactId.add(oca.Business_Contact__c);
                        submittedOCA.add(oca);
                   // }
                }
            } 
            else if(CatCardRecordType != OCA_PAPER_RECORD_TYPE_NAME && oldOCA.Status__c != GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED && oca.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED ){
                system.debug('else other');
                sBusinessContactId.add(oca.Business_Contact__c);
                submittedOCA.add(oca);
                system.debug('else other submittedOCA '+submittedOCA);
            }
            
            /** This is added for early Dealer Email for Dual Design and US only.
             *  Email gets sent at Next button on Applicant Info Page as all the needed info in email gets available bt that time.
             *  Notify_Dealer__c is new field on OCA which gets true on Next button click on applicant info page in saveInformation method of GC_OCA_ApplicantInformationController class.
             *  oldOCA.Notify_Dealer__c != oca.Notify_Dealer__c condition makes sure that email gets sent onetime only.
             *  Story # 41543, Anup Garg
             *  dealer emails will still continue to happen here so keep this code and don't migrate those to MC emails
             */
            if(oldOCA.Dual_Design_OCA__c 
                && CatCardRecordType != OCA_PAPER_RECORD_TYPE_NAME 
                && oldOCA.Status__c == GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION 
                && oca.Status__c == GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION
                && oldOCA.Notify_Dealer__c != oca.Notify_Dealer__c
                ){
                system.debug('else startedOCA');
                sBusinessContactId.add(oca.Business_Contact__c);
                startedOCA.add(oca);
                system.debug('else other startedOCA '+ startedOCA);
            }            
        }
        system.debug('submittedOCA size = ' + submittedOCA.size() +'submittedOCA list ='+  submittedOCA);
        system.debug('startedOCA size = ' + startedOCA.size() +'startedOCA list ='+  startedOCA);
        //system.debug('submittedOCA list size = ' + submittedOCA.size());
        if (submittedOCA.size()>0 || startedOCA.size()>0){
            
            System.debug('sBusinessContactId='+sBusinessContactId);
            map<id, contact> mapBusinessContact = new map<id, contact>( [SELECT Id, Phone, MobilePhone from CONTACT WHERE Id in: sBusinessContactId] );
                
            string year = String.valueof(System.Today().year());
            GP_Properties__c propInstance = GP_Properties__c.getInstance('Global_CWS_LoginMCF_URL');
            string mcfLink = 'https://mycatfinancial.cat.com/';
            if (propInstance != null) {
            mcfLink = propInstance.Long_Value__c;
            }
            list<Email_Label_Translation__mdt> emailList= [select id, MasterLabel, Subject__c, Body__c, Recipients__c from Email_Label_Translation__mdt With USER_MODE LIMIT 10000 ];
            map<string, Email_Label_Translation__mdt> emailMap = new map<string, Email_Label_Translation__mdt>();
            getLocaleToDateTimeFmtMap();
            getYesNoTranslationMap();
            system.debug('email list = ' + emailList);
            for (Email_Label_Translation__mdt e: emailList){
                emailMap.put(e.MasterLabel, e);
            }
            Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
            OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'fpdnoreply@cat.com']; //WITH USER_MODE]; can't be added as permission is not possible to add in profile
            
            //Application Started emails
            for(Online_Credit_Application__c oca: startedOCA){

                Email_Label_Translation__mdt dealerStartedEmailObj;

                String strStartedOCARecordTypeName = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById().get(oca.RecordTypeId).getName();
                
                System.debug('started oca.RecordType.Name =' + strStartedOCARecordTypeName );
                String Country = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);

                if((strStartedOCARecordTypeName == OCA_CAT_CARD_RECORD_TYPE_NAME) 
                    || (strStartedOCARecordTypeName == OCA_OBJECT_RECORDTYPE_DUAL)
                    || (strStartedOCARecordTypeName == RETAIL_RECORD_TYPE_DEVELOPER_NAME)
                    ){

                    if(Country == US){
                        dealerStartedEmailObj = emailMap.get(Dealer_Email_DF + oca.OCA_Locale__c + Started);
                        system.debug('dealer started email = '+ dealerStartedEmailObj);
                    }

                }

                if (oca.Dealer_Email__c != null && oca.Dealer_Email__c != '' && dealerStartedEmailObj != null && oca.Notify_Dealer__c){                    
                    Account accObj = accountMap.get( oca.Account__c); 
                    string BusinessAddresses =accObj.BillingStreet +', '+ accObj.BillingCity +', '+ accObj.BillingState +', '+accObj.BillingPostalCode +', '+ accObj.Billing_Country_OCA__c;
                    System.debug('BusinessAddresses==========='+ BusinessAddresses ); 

                    string DealerEmailbody = dealerStartedEmailObj.Body__c;
                    string DealerSubject = dealerStartedEmailObj.Subject__c;

                    DealerEmailbody = DealerEmailbody.replace('{0}', oca.Dealer__c);
                    DealerEmailbody = DealerEmailbody.replace('{1}', oca.Account_Name__c);
                    DealerEmailbody = DealerEmailbody.replace('{2}', oca.Account_Name__c);
                    DealerEmailbody = DealerEmailbody.replace('{3}', oca.Primary_Contact_Name__c);   
                    DealerEmailbody = DealerEmailbody.replace('{10}', oca.Primary_Applicant_Email__c);   
                  //  DealerEmailbody = DealerEmailbody.replace('{11}', PrimaryContactPhone);   
                  //  DealerEmailbody = DealerEmailbody.replace('{4}', isPrimary);
                    DealerEmailbody = DealerEmailbody.replace('{13}', mcfLink);
                    DealerEmailbody = DealerEmailbody.replace('{12}', BusinessAddresses);
                    DealerEmailbody = DealerEmailbody.replace('{14}', oca.Business_Phone__c);

                    if (oca.Dealer_Salesperson__c!= null){
                        DealerEmailbody = DealerEmailbody.replace('{7}', oca.Dealer_Salesperson__c);
                    }else{
                        DealerEmailbody = DealerEmailbody.replace('{7}', '');
                    }

                    if (strStartedOCARecordTypeName == OCA_CAT_CARD_RECORD_TYPE_NAME){
                        DealerEmailbody = DealerEmailbody.replace('{15}', CAT_CARD);
                    }else if(strStartedOCARecordTypeName == OCA_OBJECT_RECORDTYPE_DUAL){
                        DealerEmailbody = DealerEmailbody.replace('{15}', DUAL);
                    }else if(strStartedOCARecordTypeName == RETAIL_RECORD_TYPE_DEVELOPER_NAME){
                        DealerEmailbody = DealerEmailbody.replace('{15}', RETAIL);
                    }

                    Messaging.SingleEmailMessage dealerEmail = new Messaging.SingleEmailMessage();

                    System.debug('Userinfo.getProfileId()='+Userinfo.getProfileId());
                        Profile userProfile = [select id, name from Profile where id =: Userinfo.getProfileId()]; //WITH USER_MODE];can't be added as permission is not possible to add in profile
                        if (userProfile.name.contains('Portal')){
                            if ( owea.size() > 0 ) {
                                dealerEmail.setOrgWideEmailAddressId(owea.get(0).Id);
                            }else{
                                dealerEmail.setSenderDisplayName('FPD No Reply');
                            }
                        }else{
                            dealerEmail.setSenderDisplayName('FPD No Reply');
                        }
                        dealerEmail.setUseSignature(false); 
                        dealerEmail.setBccSender(false); 
                        dealerEmail.setSaveAsActivity(false);
                        dealerEmail.setHtmlBody(DealerEmailbody);
                        dealerEmail.setSubject(DealerSubject);

                        List <String> bccAddressList = new List<String> ();
                         
                        bccAddressList.add(oca.Dealer_Email__c);
                        if(oca.Secondary_Dealer_Email__c != null && oca.Secondary_Dealer_Email__c != ''){ 
                            bccAddressList.add(oca.Secondary_Dealer_Email__c );
                        }
                        if((oca.TM_Email__c != null && oca.TM_Email__c != '')){
                            bccAddressList.add(oca.TM_Email__c );
                        }
                        dealerEmail.setBccAddresses(bccAddressList);
                        System.debug('>>> dealerEmail:' + dealerEmail);    
                        messages.add(dealerEmail);
                        System.debug('messages dealerEmail ========'+ messages );
                        
                       // oca.Notify_Dealer__c = false;
                }

            }
            
            //Application Submitted Emails
            //Marketing Cloud Email changes
            //Submitted emails should not go out to Primary Applicants in the US
            //If the type of email is a dealer or Sales Support, let it go through
            //If the type of email is 'Submit_Email_CatCard_en_US' or 'Submit_Email_en_US', block it
            for(Online_Credit_Application__c oca: submittedOCA){
                system.debug('oca1'+oca);
                Email_Label_Translation__mdt submitEmailObj;
                Email_Label_Translation__mdt dealerEmailObj;
                Email_Label_Translation__mdt salesSupportEmailObj;
                //
                String strOCARecordTypeName = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById().get(oca.RecordTypeId).getName();
                
                System.debug('oca.RecordType.Name =' + strOCARecordTypeName );
                String Country = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);
                if((strOCARecordTypeName == OCA_CAT_CARD_RECORD_TYPE_NAME) || (strOCARecordTypeName == OCA_OBJECT_RECORDTYPE_DUAL) || ((strOCARecordTypeName == RETAIL_RECORD_TYPE_DEVELOPER_NAME && Country == US))){
                    if(Country == US){
                     system.debug('US recordType='+strOCARecordTypeName);
                     if(oca.Auto_Decision__c != APPROVED && oca.Auto_Decision__c != APPROVED_WITH_CONDITION){
                     submitEmailObj = emailMap.get(Submit_Email_CatCard + oca.OCA_Locale__c);
                    system.debug('If US submitEmailObj' + submitEmailObj);
                    }
                        else if(oca.Auto_Decision__c == APPROVED_WITH_CONDITION && oca.Conditional_Approval_Accepted__c == CONDITIONAL_APPROVAL_NO ){
                            submitEmailObj = emailMap.get(Submit_Email_CatCard + oca.OCA_Locale__c);
                        }
                    }else{
                        system.debug('recordType in else='+strOCARecordTypeName);
                     
                        submitEmailObj = emailMap.get(Submit_Email_CatCard + oca.OCA_Locale__c);
                        system.debug('submitEmailObj' + submitEmailObj);
                    }
                    //dealerEmailObj = emailMap.get('Dealer_Email_CatCard_' + oca.OCA_Locale__c);
                    if(oca.isJointApp__c==true){   
                        system.debug('oca1'+oca);
                        dealerEmailObj = emailMap.get(Dealer_Email_CatCard + oca.OCA_Locale__c + Shared);
                        
                    }else{                        
                        dealerEmailObj = emailMap.get(Dealer_Email_CatCard + oca.OCA_Locale__c + NonShared);
                    }
                    
                }
                else {
                    submitEmailObj = emailMap.get(Submit_Email + oca.OCA_Locale__c);
                    dealerEmailObj = emailMap.get(Dealer_Email + oca.OCA_Locale__c);
                }
                
                salesSupportEmailObj = emailMap.get(Sales_Support_Email + oca.OCA_Locale__c);

                system.debug('submit email = '+ submitEmailObj);
                system.debug('dealer email = '+ dealerEmailObj);
                string dateFormat;
                if (!localeToDateTimeFmtMap.containsKey(oca.OCA_Locale__c)){
                    dateFormat = 'yyyy-mm-dd';
                }else{
                    dateFormat = localeToDateTimeFmtMap.get(oca.OCA_Locale__c).substringBefore(' ');
                }
                Date d = Date.today();
                Datetime dt = Datetime.newInstance(d.year(), d.month(),d.day());
                String dateString = dt.format(dateFormat);
                string translatedYes = 'Yes';
                string translatedNo = 'No';
               /* List<String> BusinessAddress = new List<String>{
                    oca.Account__r.BillingStreet,oca.Account__r.BillingCity,oca.Account__r.BillingState,
                    oca.Account__r.BillingPostalCode,oca.Account__r.Billing_Country_OCA__c
                };
                 string allstring = string.join(BusinessAddress,',');*/
                if (YesNoTranslationMap.containsKey(oca.OCA_Locale__c)){
                    translatedYes = YesNoTranslationMap.get(oca.OCA_Locale__c).substringBefore(';');
                    translatedNo = YesNoTranslationMap.get(oca.OCA_Locale__c).substringAfter(';');
                }
                if (oca.Primary_Applicant_Email__c != null && oca.Primary_Applicant_Email__c != '' && submitEmailObj!= null && (submitEmailObj.MasterLabel != 'Submit_Email_CatCard_en_US' && submitEmailObj.MasterLabel != 'Submit_Email_en_US')){ //Marketing Cloud Email changes for US: exclude two email templates for US
                    string SubmitEmailbody = submitEmailObj.Body__c;
                    string SubmitSubject = submitEmailObj.Subject__c;
                    System.debug('oca === '+oca);
                    System.debug('oca.Primary_Contact_Name__c === '+oca.Primary_Contact_Name__c);

                    SubmitEmailbody = SubmitEmailbody.replace('{0}', oca.Primary_Contact_Name__c);
                    SubmitEmailbody = SubmitEmailbody.replace('{1}', oca.Account_Name__c);
                    SubmitEmailbody = SubmitEmailbody.replace('{2}', oca.Name);
                    SubmitEmailbody = SubmitEmailbody.replace('{3}', mcfLink);
                    SubmitEmailbody = SubmitEmailbody.replace('{4}', year);
                    SubmitEmailbody = SubmitEmailbody.replace('{5}', countryContactPhNo);
                    SubmitEmailbody = SubmitEmailbody.replace('{6}', ocaCatCardPhoneEmail);
                    SubmitSubject = SubmitSubject.replace('{0}', oca.Name);
                    
                    Messaging.SingleEmailMessage submittedEmail = new Messaging.SingleEmailMessage();
                    //submittedEmail.setTargetObjectId(oca.Business_Contact__c); 
                    //submittedEmail.setSenderDisplayName('FPD No Reply'); 
                    //submittedEmail.setInReplyTo('fpdnoreply@cat.com');
                    System.debug('Userinfo.getProfileId()='+Userinfo.getProfileId());
                    Profile userProfile = [select id, name from Profile where id =: Userinfo.getProfileId()]; //WITH USER_MODE];can't be added as permission is not possible to add in profile
                    if (userProfile.name.contains('Portal')){                        
                        if ( owea.size() > 0 ) {
                            submittedEmail.setOrgWideEmailAddressId(owea.get(0).Id);
                        }else{
                            submittedEmail.setSenderDisplayName('FPD No Reply');
                        }
                    }else{
                        submittedEmail.setSenderDisplayName('FPD No Reply');
                    }
                    submittedEmail.setUseSignature(false); 
                    submittedEmail.setBccSender(false); 
                    submittedEmail.setSaveAsActivity(false);
                    submittedEmail.setHtmlBody(SubmitEmailbody);
                    submittedEmail.setSubject(SubmitSubject);
                    //submittedEmail.setTemplateID(SubmittedEmailTemplate.Id); 
                    //submittedEmail.setWhatId(oca.Id);
                    submittedEmail.toAddresses = new String[] { oca.Primary_Applicant_Email__c};    
                    System.debug('toAddresses='+ submittedEmail.toAddresses );            
                    messages.add(submittedEmail);
                    System.debug('messages SUBMITTEDEmail ========'+ messages );
                }
                System.debug('oca.Dealer_Email__c==========='+ oca.Dealer_Email__c ); 
                System.debug('dealerEmailObj==========='+ dealerEmailObj ); 
                if (oca.Dealer_Email__c != null && oca.Dealer_Email__c != '' && dealerEmailObj != null){                  
                    Account accObj = accountMap.get( oca.Account__c); 
                    string BusinessAddresses =accObj.BillingStreet +', '+ accObj.BillingCity +', '+ accObj.BillingState +', '+accObj.BillingPostalCode +', '+ accObj.Billing_Country_OCA__c;
                //    System.debug('BusinessAddresses==========='+ BusinessAddresses ); 
               
                    if( oca.OCA_Locale__c.contains('GB') == false || (oca.OCA_Locale__c.contains('GB') && oca.Share_Co_App_info_with_dealer__c == true) ){
                        System.debug('inside if OCA_Locale__c.contains(GB)----' ); 
                        string DealerEmailbody = dealerEmailObj.Body__c;
                        string DealerSubject = dealerEmailObj.Subject__c;
                        string isPrimary = translatedNo;
                        string isDealerContact = translatedNo;
                        string PrimaryContactPhone = '';
                      
                        if( mapBusinessContact != null && mapBusinessContact.get(oca.Business_Contact__c).Phone != null){
                            PrimaryContactPhone = mapBusinessContact.get(oca.Business_Contact__c).Phone;
                        }
                        else if(mapBusinessContact != null && mapBusinessContact.get(oca.Business_Contact__c).MobilePhone != null){
                            PrimaryContactPhone = mapBusinessContact.get(oca.Business_Contact__c).MobilePhone;
                        }
                            
                        if (oca.Are_you_oca_owner__c == true){
                            isPrimary = translatedYes;
                        }
                        if (oca.Dealer_Contact__c == true){
                            isDealerContact = translatedYes;
                        }
                        DealerEmailbody = DealerEmailbody.replace('{0}', oca.Dealer__c);
                        DealerEmailbody = DealerEmailbody.replace('{1}', oca.Account_Name__c);
                        DealerEmailbody = DealerEmailbody.replace('{2}', oca.Account_Name__c);
                        DealerEmailbody = DealerEmailbody.replace('{3}', oca.Primary_Contact_Name__c);   
                        DealerEmailbody = DealerEmailbody.replace('{10}', oca.Primary_Applicant_Email__c);   
                        DealerEmailbody = DealerEmailbody.replace('{11}', PrimaryContactPhone);   
                        DealerEmailbody = DealerEmailbody.replace('{4}', isPrimary);
                        DealerEmailbody = DealerEmailbody.replace('{13}', mcfLink);
                        //DealerEmailbody = DealerEmailbody.replace('{12}', allstring); 
                        DealerEmailbody = DealerEmailbody.replace('{12}', BusinessAddresses);
                        System.debug('>>> locale:' + oca.OCA_Locale__c);
                        //System.debug('>>> Amount:' + getFormattedcurrency(oca.Credit_Amount__c,oca.OCA_Locale__c));
                        if(strOCARecordTypeName == OCA_CAT_CARD_RECORD_TYPE_NAME || strOCARecordTypeName == OCA_OBJECT_RECORDTYPE_DUAL){
                            DealerEmailbody = DealerEmailbody.replace( '{5}',getFormattedcurrency(oca.Credit_Amount__c,oca.OCA_Locale__c) );
                            DealerEmailbody = DealerEmailbody.replace('{14}', oca.Business_Phone__c);
                            DealerEmailbody = DealerEmailbody.replace('{16}','<li>' + System.Label.GC_OCA_Dealer_Email_OCAId + ': ' + oca.Name + '</li>');
                           //Added as part of UserStory#60775
                            if(oca.Cart_ID__c != null){
                                // System.debug('in If loop:' + oca.Cart_ID__c);
                                DealerEmailbody = DealerEmailbody.replace('{15}','<li>' + System.Label.GC_OCA_Dealer_Email_CartId + ': ' + oca.Cart_ID__c + '</li>');
                                //DealerEmailbody = DealerEmailbody.replace('{16}','<li>' + System.Label.GC_OCA_Dealer_Email_OCAId + ': ' + oca.Name + '</li>');
                            }
                            else if(oca.Cart_ID__c == null){
                                // System.debug('in If loop Null:' + oca.Cart_ID__c);
                                DealerEmailbody = DealerEmailbody.replace('{15}',' ');
                                //DealerEmailbody = DealerEmailbody.replace('{16}',' ');
                            }
                        }
                        else if(strOCARecordTypeName == RETAIL_RECORD_TYPE_DEVELOPER_NAME && Country == US){
                            DealerEmailbody = DealerEmailbody.replace('{5}', '' );
                            DealerEmailbody = DealerEmailbody.replace('{14}', oca.Business_Phone__c);
                            DealerEmailbody = DealerEmailbody.replace('{16}','<li>' + System.Label.GC_OCA_Dealer_Email_OCAId + ': ' + oca.Name + '</li>');
                            DealerEmailbody = DealerEmailbody.replace('{15}',' ');
                        }
                        else {
                            string equipment = '';
                            if (oca.Product_Family__c != null){
                                equipment = oca.Product_Family__c;
                            }                
                            if (oca.Equipment_Model__c!= null){
                                equipment = equipment + ' ' + oca.Equipment_Model__c;                    
                            }
                            DealerEmailbody = DealerEmailbody.replace('{5}', equipment);
                        }
                        
                        DealerEmailbody = DealerEmailbody.replace('{6}', isDealerContact);
                        if (oca.Dealer_Salesperson__c!= null){
                            DealerEmailbody = DealerEmailbody.replace('{7}', oca.Dealer_Salesperson__c);
                        }else{
                            DealerEmailbody = DealerEmailbody.replace('{7}', '');
                        }
                        DealerEmailbody = DealerEmailbody.replace('{8}', dateString);
                        DealerEmailbody = DealerEmailbody.replace('{9}', year);
                        /*Story 70809 to add OCA type:*/
                        if (strOCARecordTypeName == OCA_CAT_CARD_RECORD_TYPE_NAME){
                            DealerEmailbody = DealerEmailbody.replace('{17}', CAT_CARD);
                        }else if(strOCARecordTypeName == OCA_OBJECT_RECORDTYPE_DUAL){
                            DealerEmailbody = DealerEmailbody.replace('{17}', DUAL);
                        }else if(strOCARecordTypeName == RETAIL_RECORD_TYPE_DEVELOPER_NAME){
                            DealerEmailbody = DealerEmailbody.replace('{17}', RETAIL);
                        }
                        /*Story 70809 to add OCA type: till here*/
                        Messaging.SingleEmailMessage dealerEmail = new Messaging.SingleEmailMessage();
                        //dealerEmail.setTargetObjectId(oca.Business_Contact__c); 
                        //dealerEmail.setSenderDisplayName('FPD No Reply'); 
                        //dealerEmail.setReplyTo('fpdnoreply@cat.com');
                        System.debug('Userinfo.getProfileId()='+Userinfo.getProfileId());
                        Profile userProfile = [select id, name from Profile where id =: Userinfo.getProfileId()]; //WITH USER_MODE];can't be added as permission is not possible to add in profile
                        if (userProfile.name.contains('Portal')){
                            if ( owea.size() > 0 ) {
                                dealerEmail.setOrgWideEmailAddressId(owea.get(0).Id);
                            }else{
                                dealerEmail.setSenderDisplayName('FPD No Reply');
                            }
                        }else{
                            dealerEmail.setSenderDisplayName('FPD No Reply');
                        }
                        dealerEmail.setUseSignature(false); 
                        dealerEmail.setBccSender(false); 
                        dealerEmail.setSaveAsActivity(false);
                        dealerEmail.setHtmlBody(DealerEmailbody);
                        dealerEmail.setSubject(DealerSubject);
                        //dealerEmail.setTemplateID(DealerEmailTemplate.Id); 
                        //dealerEmail.setWhatId(oca.Id);
                        
                       //dealerEmail.bccAddresses = new  String[] { oca.Dealer_Email__c};
                        List <String> bccAddressList = new List<String> ();
                         
                          bccAddressList.add(oca.Dealer_Email__c);
                           if(oca.Secondary_Dealer_Email__c != null && oca.Secondary_Dealer_Email__c != ''){ 
                               bccAddressList.add(oca.Secondary_Dealer_Email__c );
                           }
                            if((oca.TM_Email__c != null && oca.TM_Email__c != '')){
                                 bccAddressList.add(oca.TM_Email__c );
                            }
                            dealerEmail.setBccAddresses(bccAddressList);
                             
                           //dealerEmail.bccAddresses = new  String[] { oca.Dealer_Email__c};
                           // if((oca.Secondary_Dealer_Email__c != null && oca.Secondary_Dealer_Email__c != '') || (oca.TM_Email__c != null && oca.TM_Email__c != '')){
                             //   dealerEmail.bccAddresses = new String[] { oca.Dealer_Email__c, oca.Secondary_Dealer_Email__c,oca.TM_Email__c };
                             //   
                        //   dealerEmail.bccAddresss=new String[]{bccAddressList}
                            //}
                            System.debug('>>> dealerEmail:' + dealerEmail);    
                        messages.add(dealerEmail);
                        System.debug('messages dealerEmail ========'+ messages );
                    }
                }
                if(oca.Cart_ID__c != null && salesSupportEmailObj != null){
                    string SalesSupportEmailbody = salesSupportEmailObj.Body__c;
                    string SalesSupportSubject = salesSupportEmailObj.Subject__c;
                    string SalesSupportRecipients = salesSupportEmailObj.Recipients__c;
                    string isDealerContact =  oca.Dealer_Contact__c == true ? translatedYes : translatedNo;
                    String dealerSalesPerson = oca.Dealer_Salesperson__c!= null? oca.Dealer_Salesperson__c : '';
                    string primaryContactPhone = '';
                    Account accountObj = accountMap.get( oca.Account__c); 
                    string businessAddresses =accountObj.BillingStreet +', '+ accountObj.BillingCity +', '+ accountObj.BillingState +', '+accountObj.BillingPostalCode +', '+ accountObj.Billing_Country_OCA__c;
                      
                        if( mapBusinessContact != null && mapBusinessContact.get(oca.Business_Contact__c).Phone != null){
                            primaryContactPhone = mapBusinessContact.get(oca.Business_Contact__c).Phone;
                        }
                        else if(mapBusinessContact != null && mapBusinessContact.get(oca.Business_Contact__c).MobilePhone != null){
                            primaryContactPhone = mapBusinessContact.get(oca.Business_Contact__c).MobilePhone;
                        }
                    
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{0}', oca.Dealer__c);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{1}', oca.Account_Name__c);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{2}', oca.Account_Name__c);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{3}', oca.Primary_Contact_Name__c);
                    if(strOCARecordTypeName == OCA_CAT_CARD_RECORD_TYPE_NAME || strOCARecordTypeName == OCA_OBJECT_RECORDTYPE_DUAL){
                        SalesSupportEmailbody = SalesSupportEmailbody.replace('{5}', getFormattedcurrency(oca.Credit_Amount__c,oca.OCA_Locale__c) );
                    }
                    else{
                        SalesSupportEmailbody = SalesSupportEmailbody.replace('{5}', '');
                    }
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{6}', isDealerContact);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{7}', dealerSalesPerson);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{8}', dateString);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{9}', year);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{10}', oca.Primary_Applicant_Email__c);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{11}', primaryContactPhone); 
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{12}', businessAddresses);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{13}', mcfLink);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{14}', oca.Business_Phone__c);      
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{15}', oca.Cart_ID__c);
                    SalesSupportEmailbody = SalesSupportEmailbody.replace('{16}', oca.Name);

                    Messaging.SingleEmailMessage salesSupportEmail = new Messaging.SingleEmailMessage();

                    Profile userProfile = [select id, name from Profile where id =: Userinfo.getProfileId()];// WITH USER_MODE];can't be added as permission is not possible to add in profile
                    if (userProfile.name.contains('Portal')){
                        if ( owea.size() > 0 ) {
                            salesSupportEmail.setOrgWideEmailAddressId(owea.get(0).Id);
                        }else{
                            salesSupportEmail.setSenderDisplayName('FPD No Reply');
                        }
                    }else{
                        salesSupportEmail.setSenderDisplayName('FPD No Reply');
                    }
                    salesSupportEmail.setUseSignature(false); 
                    salesSupportEmail.setBccSender(false); 
                    salesSupportEmail.setSaveAsActivity(false);
                    salesSupportEmail.setHtmlBody(SalesSupportEmailbody);
                    salesSupportEmail.setSubject(SalesSupportSubject);
                    salesSupportEmail.toAddresses = new String[] { SalesSupportRecipients };
                    messages.add(salesSupportEmail);
                }
                
            }
            if (messages.size()>0 && Test.isRunningTest() == false){
                System.debug('messages to be sent in email : ' + messages);
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                if (results[0].success) 
                {
                    System.debug('The email was sent successfully.');
                } else {
                    System.debug('The email failed to send: ' +  results[0].errors[0].message);
                }
            }
        }
    }
    private static Map<String,String> localeToDateTimeFmtMap;  
    public static Map<String,String> getLocaleToDateTimeFmtMap () {
        if (localeToDateTimeFmtMap == null){
            localeToDateTimeFmtMap = new Map<String,String>();
            list<Email_Field_Translations__mdt> timeformat = [select Locale__c, Value__c from Email_Field_Translations__mdt where DeveloperName like 'Time_Format%' WITH USER_MODE];
            for (Email_Field_Translations__mdt t: timeformat){
                localeToDateTimeFmtMap.put(t.Locale__c, t.Value__c);
            }
        }
       
            /*localeToDateTimeFmtMap  = new Map<String,String> {
                'ar'            => 'dd/MM/yyyy hh:mm a',
                'ar_AE'         => 'dd/MM/yyyy hh:mm a',
                'ar_BH'         => 'dd/MM/yyyy hh:mm a',
                'ar_JO'         => 'dd/MM/yyyy hh:mm a',
                'ar_KW'         => 'dd/MM/yyyy hh:mm a',
                'ar_LB'         => 'dd/MM/yyyy hh:mm a',
                'ar_SA'         => 'dd/MM/yyyy hh:mm a',
                'bg_BG'         => 'yyyy-M-d H:mm',
                'ca'            => 'dd/MM/yyyy HH:mm',
                'ca_ES'         => 'dd/MM/yyyy HH:mm',
                'ca_ES_EURO'    => 'dd/MM/yyyy HH:mm',
                'cs'            => 'd.M.yyyy H:mm',
                'cs_CZ'         => 'd.M.yyyy H:mm',
                'da'            => 'dd-MM-yyyy HH:mm',
                'da_DK'         => 'dd-MM-yyyy HH:mm',
                'de'            => 'dd.MM.yyyy HH:mm',
                'de_AT'         => 'dd.MM.yyyy HH:mm',
                'de_AT_EURO'    => 'dd.MM.yyyy HH:mm',
                'de_CH'         => 'dd.MM.yyyy HH:mm',
                'de_DE'         => 'dd.MM.yyyy HH:mm',
                'de_DE_EURO'    => 'dd.MM.yyyy HH:mm',
                'de_LU'         => 'dd.MM.yyyy HH:mm',
                'de_LU_EURO'    => 'dd.MM.yyyy HH:mm',
                'el_GR'         => 'd/M/yyyy h:mm a',
                'en_AU'         => 'd/MM/yyyy HH:mm',
                'en_B'          => 'M/d/yyyy h:mm a',
                'en_BM'         => 'M/d/yyyy h:mm a',
                'en_CA'         => 'dd/MM/yyyy h:mm a',
                'en_GB'         => 'dd/MM/yyyy HH:mm',
                'en_GH'         => 'M/d/yyyy h:mm a',
                'en_ID'         => 'M/d/yyyy h:mm a',
                'en_IE'         => 'dd/MM/yyyy HH:mm',
                'en_IE_EURO'    => 'dd/MM/yyyy HH:mm',
                'en_NZ'         => 'd/MM/yyyy HH:mm',
                'en_SG'         => 'M/d/yyyy h:mm a',
                'en_US'         => 'M/d/yyyy h:mm a',
                'en_ZA'         => 'yyyy/MM/dd hh:mm a',
                'es'            => 'd/MM/yyyy H:mm',
                'es_AR'         => 'dd/MM/yyyy HH:mm',
                'es_BO'         => 'dd-MM-yyyy hh:mm a',
                'es_CL'         => 'dd-MM-yyyy hh:mm a',
                'es_CO'         => 'd/MM/yyyy hh:mm a',
                'es_CR'         => 'dd/MM/yyyy hh:mm a',
                'es_EC'         => 'dd/MM/yyyy hh:mm a',
                'es_ES'         => 'd/MM/yyyy H:mm',
                'es_ES_EURO'    => 'd/MM/yyyy H:mm',
                'es_GT'         => 'd/MM/yyyy hh:mm a',
                'es_HN'         => 'MM-dd-yyyy hh:mm a',
                'es_MX'         => 'd/MM/yyyy hh:mm a',
                'es_PE'         => 'dd/MM/yyyy hh:mm a',
                'es_PR'         => 'MM-dd-yyyy hh:mm a',
                'es_PY'         => 'dd/MM/yyyy hh:mm a',
                'es_SV'         => 'MM-dd-yyyy hh:mm a',
                'es_UY'         => 'dd/MM/yyyy hh:mm a',
                'es_VE'         => 'dd/MM/yyyy hh:mm a',
                'et_EE'         => 'd.MM.yyyy H:mm',
                'fi'            => 'd.M.yyyy H:mm',
                'fi_FI'         => 'd.M.yyyy H:mm',
                'fi_FI_EURO'    => 'd.M.yyyy H:mm',
                'fr'            => 'dd/MM/yyyy HH:mm',
                'fr_BE'         => 'd/MM/yyyy H:mm',
                'fr_CA'         => 'yyyy-MM-dd HH:mm',
                'fr_CH'         => 'dd.MM.yyyy HH:mm',
                'fr_FR'         => 'dd/MM/yyyy HH:mm',
                'fr_FR_EURO'    => 'dd/MM/yyyy HH:mm',
                'fr_LU'         => 'dd/MM/yyyy HH:mm',
                'fr_MC'         => 'dd/MM/yyyy HH:mm',
                'hr_HR'         => 'yyyy.MM.dd HH:mm',
                'hu'            => 'yyyy.MM.dd. H:mm',
                'hy_AM'         => 'M/d/yyyy h:mm a',
                'is_IS'         => 'd.M.yyyy HH:mm',
                'it'            => 'dd/MM/yyyy H.mm',
                'it_CH'         => 'dd.MM.yyyy HH:mm',
                'it_IT'         => 'dd/MM/yyyy H.mm',
                'iw'            => 'HH:mm dd/MM/yyyy',
                'iw_IL'         => 'HH:mm dd/MM/yyyy',
                'ja'            => 'yyyy/MM/dd H:mm',
                'ja_JP'         => 'yyyy/MM/dd H:mm',
                'kk_KZ'         => 'M/d/yyyy h:mm a',
                'km_KH'         => 'M/d/yyyy h:mm a',
                'ko'            => 'yyyy. M. d a h:mm',
                'ko_KR'         => 'yyyy. M. d a h:mm',
                'lt_LT'         => 'yyyy.M.d HH.mm',
                'lv_LV'         => 'yyyy.d.M HH:mm',
                'ms_MY'         => 'dd/MM/yyyy h:mm a',
                'nl'            => 'd-M-yyyy H:mm',
                'nl_BE'         => 'd/MM/yyyy H:mm',
                'nl_NL'         => 'd-M-yyyy H:mm',
                'nl_SR'         => 'd-M-yyyy H:mm',
                'no'            => 'dd.MM.yyyy HH:mm',
                'no_NO'         => 'dd.MM.yyyy HH:mm',
                'pl'            => 'yyyy-MM-dd HH:mm',
                'pt'            => 'dd-MM-yyyy H:mm',
                'pt_AO'         => 'dd-MM-yyyy H:mm',
                'pt_BR'         => 'dd/MM/yyyy HH:mm',
                'pt_PT'         => 'dd-MM-yyyy H:mm',
                'ro_RO'         => 'dd.MM.yyyy HH:mm',
                'ru'            => 'dd.MM.yyyy H:mm',
                'sk_SK'         => 'd.M.yyyy H:mm',
                'sl_SI'         => 'd.M.y H:mm',
                'sv'            => 'yyyy-MM-dd HH:mm',
                'sv_SE'         => 'yyyy-MM-dd HH:mm',
                'th'            => 'M/d/yyyy h:mm a',
                'th_TH'         => 'd/M/yyyy, H:mm ?.',
                'tr'            => 'dd.MM.yyyy HH:mm',
                'ur_PK'         => 'M/d/yyyy h:mm a',
                'vi_VN'         => 'HH:mm dd/MM/yyyy',
                'zh'            => 'yyyy-M-d ah:mm',
                'zh_CN'         => 'yyyy-M-d ah:mm',
                'zh_HK'         => 'yyyy-M-d ah:mm',
                'zh_TW'         => 'yyyy/M/d a h:mm'
            };*/
            return localeToDateTimeFmtMap;
    }
    private static Map<String,String> YesNoTranslationMap;  
    public static Map<String,String> getYesNoTranslationMap () {
        if (YesNoTranslationMap == null){
            YesNoTranslationMap = new Map<String,String>();
            list<Email_Field_Translations__mdt> translatedYesNo = [select Locale__c, Value__c from Email_Field_Translations__mdt where DeveloperName like 'Yes_No%' WITH USER_MODE];
            for (Email_Field_Translations__mdt t: translatedYesNo){
                YesNoTranslationMap.put(t.Locale__c, t.Value__c);
            }
        }
        /*YesNoTranslationMap  = new Map<String,String> {
            'en_AU'         => 'Yes;No',
            'en_B'          => 'Yes;No',
            'en_BM'         => 'Yes;No',
            'en_CA'         => 'Yes;No',
            'en_GB'         => 'Yes;No',
            'en_GH'         => 'Yes;No',
            'en_ID'         => 'Yes;No',
            'en_IE'         => 'Yes;No',
            'en_IE_EURO'    => 'Yes;No',
            'en_NZ'         => 'Yes;No',
            'en_SG'         => 'Yes;No',
            'en_US'         => 'Yes;No',
            'en_ZA'         => 'Yes;No',
            'fr_BE'         => 'Oui;Non',
            'fr_CA'         => 'Oui;Non',
            'fr_CH'         => 'Oui;Non',
            'fr_FR'         => 'Oui;Non',
            'fr_FR_EURO'    => 'Oui;Non',
            'fr_LU'         => 'Oui;Non',
            'fr_MC'         => 'Oui;Non',
            'fr'            => 'Oui;Non'
        };*/
        return YesNoTranslationMap;
    }
    /**
* @author  Anup Garg
* @date    5/8/20
*
* @description
* Summary:   If Co-applicant is Guest Uesr and complete the application, it does not submit the application due to guset user does not have access of OCA record
which is getting used in the email template. So providing the temporary access of OCA record to guest user. When workflow gets triggered to send email 
then make delete_sharing__c flag true for OCA record and delete the sharing again.
*/
    
    /*public static void OCASubmitNotification(List<Online_Credit_Application__c> newOnlineCreditApplications, Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        
        set<Id> sOCRSubmitted = new set<Id>();
        List<User> lstSiteUser = [SELECT id, name FROM user WHERE name = 'MyCatFinancial Site Guest User' AND Id =: Userinfo.getuserid()];
        
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ? oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();
            if(oca.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED && oca.Status__c != oldOCA.Status__c){
                sOCRSubmitted.add(oca.Id);
            }
        }
        
        if( !sOCRSubmitted.isEmpty() && !lstSiteUser.isEmpty() ){
            
            List<Online_Credit_Application__Share> lstOCAShare = new List<Online_Credit_Application__Share>();
            for(Id recId: sOCRSubmitted){
                Online_Credit_Application__Share objOCAShare = new Online_Credit_Application__Share();
                objOCAShare.UserorGroupId = lstSiteUser[0].Id;
                objOCAShare.AccessLevel = 'Read';
                objOCAShare.ParentId = recId;
                objOCAShare.RowCause = Schema.Online_Credit_Application__Share.RowCause.Manual;
                lstOCAShare.add(objOCAShare);
            }
            if(!lstOCAShare.isEmpty()){
                insert lstOCAShare;
            }           
            
        }
        
        set<Id> sOCRDelete = new set<Id>(); 
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){    
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ? oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();   
            if(oca.Delete_Sharing__c == TRUE && oca.Delete_Sharing__c != oldOCA.Delete_Sharing__c){ 
                sOCRDelete.add(oca.Id); 
            }   
        }   
        if( !sOCRDelete.isEmpty() && !lstSiteUser.isEmpty() ){  
            
            if(!lstSiteUser.isEmpty()){ 
                List<Online_Credit_Application__Share> lstOCAOwnerShareDel = [SELECT Id FROM Online_Credit_Application__Share WHERE ParentId IN: sOCRDelete AND UserorGroupId =: lstSiteUser[0].Id];    
                if(!lstOCAOwnerShareDel.isEmpty()){ 
                    delete lstOCAOwnerShareDel; 
                }   
            }   
            
            // Once Sharing deleted - Reset Checkbox - Delete_Sharing__c    
            List<Online_Credit_Application__c> lstOCAUpdate = new List<Online_Credit_Application__c>(); 
            for(Id ocaId: sOCRDelete){  
                Online_Credit_Application__c objOCA = new Online_Credit_Application__c(id=ocaId);   
                objOCA.Delete_Sharing__c = FALSE;   
                lstOCAUpdate.add(objOCA);   
            }   
            if(!lstOCAUpdate.isEmpty()){    
                update lstOCAUpdate;    
            }   
        }
        
    }*/
    public static void setSubmittedDate(List<Online_Credit_Application__c> newOnlineCreditApplications, map<Id, Online_Credit_Application__c> oldOnlineCreditApplicationsMap){
   
      for(Online_Credit_Application__c oca : newOnlineCreditApplications){
          if(oldOnlineCreditApplicationsMap.get(oca.Id).Status__c != oca.Status__c && oca.Status__c == 'Submitted'){
                oca.OCA_Submitted_Date__c = Date.today();
                system.debug('User DateTime  oca.OCA_Submitted_Date__c is ' +  oca.OCA_Submitted_Date__c);
                
                system.debug('User DateTime date today ' + Date.today());
                system.debug('User DateTime local is ' + System.now().format());
                system.debug('User DateTime 11 local is ' + DateTime.now().format());
                system.debug('User DateTime 11 gmt is ' + DateTime.now());
          }
      }
      }
    
    
      //added by rohit 
       public static void getOnlineCreditApplicationList(List < Online_Credit_Application__c > onlineCreditApplicationList, Map < Id, Online_Credit_Application__c > triggerOldMap) {
        Boolean DO_NOTEXECUTE_LOGIC = UtilityCRMService.isTriggerEnabled(EXECUTE_DECISION);
        try {
            Set<Id> ocaIdSet = new Set<Id> ();
           // List<Id> conIds = new List<Id>();
            
           // for(Online_Credit_Application__c ocaData: onlineCreditApplicationList) {
           //     conIds.add(ocaData.Business_Contact__c);
           // }
          //  Map<Id, Contact> mapIdVsContact = new Map<Id, Contact>([select email, phone, accountid, Contact_Type__c, Role__c, PC_Email_Alert_6__c, Preferred_Language__c from contact WHERE Id IN: conIds]);
           // System.debug('mapIdVsContact '+mapIdVsContact);
           if(!Contact.SObjectType.getDescribe().isAccessible() || !Contact.SObjectType.getDescribe().isUpdateable()){
                return;
           }
            for (Online_Credit_Application__c ocaData: onlineCreditApplicationList) {
                system.debug('onlineCreditApplicationList==' + onlineCreditApplicationList);
                Contact conData = [select email, phone, accountid, Contact_Type__c, Role__c, PC_Email_Alert_6__c, Preferred_Language__c from contact where id = :ocaData.Business_Contact__c WITH USER_MODE];
               // Contact conData = mapIdVsContact.get(ocaData.Business_Contact__c);
                String RecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById().get(ocaData.RecordTypeId).getName();
               
                 if (trigger.isUpdate) {
                    if (!String.isblank(ocaData.Status__c) &&
                        ((ocaData.Status__c != triggerOldMap.get(ocaData.Id).Status__c) || !DO_NOTEXECUTE_LOGIC) &&
                        (ocaData.Status__c.contains(APPROVED))) {
                            ocaIdSet.add(ocaData.Id);
                            //  creditAppIdSet.add(ocaData.Credit_App__c);
                            //   system.debug('Credit_App_Number__c=='+cd.Credit_App__r.Credit_App_Number__c);
                        }
                    if(!String.isblank(ocaData.Status__c) &&
                      (((ocaData.Status__c != triggerOldMap.get(ocaData.Id).Status__c) || !DO_NOTEXECUTE_LOGIC) &&
                      (ocaData.Status__c == APPROVED))&&(RecordType == OCA_CAT_CARD_RECORD_TYPE_NAME || RecordType == OCA_PAPER_RECORD_TYPE_NAME) &&
                      (conData.Email != '' && conData.Email != null) && (ocaData.OCA_Locale__c != 'en_AU')){
                            conData.Contact_Type__c = OTHER;
                            conData.Role__c = REWARDS;
                            conData.PC_Email_Alert_6__c = true;
                            conData.Preferred_Language__c = ocaData.Language_Check__c;
                       update conData; 
                    }
                }
            }
            
        } catch (exception e) {
            system.debug('I am catch ==');
            //  system.debug('creditDeicsionId==' + e);
        }
    }
   

    public static void sendEditedFieldsBridgerCallout(List < Online_Credit_Application__c > onlineCreditApplicationList, Map < Id, Online_Credit_Application__c > triggerOldMap) {
        
        if(onlineCreditApplicationList.size()>1 || EXECUTE_AUTO_APPROVAL_CALLOUT_ONCE == true) { // Adding flag to stop recursion
            return; 
        }
        GC_CA_DomainLayer.QueryEditor MappingEditor = new GC_CA_DomainLayer.QueryEditor('GC_OCA_Edit_CalloutField_Mapping__mdt', 'where Callout__c =\'' + String.escapeSingleQuotes('Bridger') + '\'');
        List <GC_OCA_Edit_CalloutField_Mapping__mdt> EditCalloutFieldMapping = (List <GC_OCA_Edit_CalloutField_Mapping__mdt> ) MappingEditor.ResultSet;
        // Map < String, String > quoteVsQuoteSync = new Map < String, String > ();
        System.debug('EditCalloutFieldMapping:'+ EditCalloutFieldMapping);
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
      
   
        Set<Id> ocaIdSet = new Set<Id> ();
        
        Boolean executeFlag = false;
        
        for (SObject newOcaObj: onlineCreditApplicationList) {
            Sobject oldOCAObj = triggerOldMap.get(newOcaObj.Id);
            for (GC_OCA_Edit_CalloutField_Mapping__mdt mapping: EditCalloutFieldMapping) {
                
                if(mapping.Object_API__c == 'Online_Credit_Application__c') {
                    System.debug('check old new flag-122--' + String.Valueof(newOcaObj.get(mapping.Field_API_Name__c)));
                    if (String.Valueof(newOcaObj.get(mapping.Field_API_Name__c)) !=
                        String.Valueof(oldOCAObj.get(mapping.Field_API_Name__c)) && String.Valueof(newOcaObj.get(mapping.Field_API_Name__c)) == 'true') {
                            executeFlag = true;
                            System.debug('check old new flag-1--' + newOcaObj.get(mapping.Field_API_Name__c));
                            System.debug('check  new flag1---' + oldOCAObj.get(mapping.Field_API_Name__c));
                            ocaData = (Online_Credit_Application__c) newOcaObj;
                            System.debug('ocaData in trigger:'+ ocaData);
                        }
                }
                
            }
            
        }
      //  String CountryCode = GC_Utility.currentUser.Portal_Country__c; //create method in utils====>pass  OCA Locale /do string op/ return US
        String CountryCode = GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c);
        //System.debug('CountryCode---' +CountryCode);
        if(GC_OCA_Callout_Mapping__mdt.getSObjectType().getDescribe().isAccessible()){
        List<GC_OCA_Callout_Mapping__mdt> settingsmdt= new List < GC_OCA_Callout_Mapping__mdt > ([SELECT Id, Screens_Custom_Metadata_Name__c,Country_Name__c,Type__c,CallOut__c 
                                                                FROM GC_OCA_Callout_Mapping__mdt where Type__c =: CatCard
                                                                AND Country_Name__c =: CountryCode AND Inactive__c = false //Added by navaneeth for configuring metadata 64482
                                                                ]);
        System.debug('settingsmdt---' +settingsmdt);// medata is correct getting vakues for all current component name.
       if(settingsmdt != null && ! settingsmdt.isempty()){
        System.debug('setting---');
                    if(executeFlag && !System.isFuture() && !System.isBatch()){
                     System.debug('In if ---');
                        //invokeCreditCheckCallOuts(ocaData,);
                        EXECUTE_AUTO_APPROVAL_CALLOUT_ONCE = true;
                        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,settingsmdt,null,executeFlag);
                    }
        }
        } 
        // if (trigger.isUpdate) {
        
        // //     for (SObject newOCAObj: newOnlineCreditApplications) {
        // //     for (GC_OCA_Edit_CalloutField_Mapping__mdt mapping: EditCalloutFieldMapping) {}
        // //     }
    }

    public static void checkFederalTaxIDCount(List<Online_Credit_Application__c> newOnlineCreditApplications, 
        Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){
            // get the old value from the map
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ?
                oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();
            System.debug('oca.Federal_Tax_ID_Number__c====' +oca.Federal_Tax_ID_Number__c);
            System.debug('oldOCA.Federal_Tax_ID_Number__c====' +oldOCA.Federal_Tax_ID_Number__c);
          if((String.IsNotBlank(oca.Retail_Registry_ID__c)) && (oca.Federal_Tax_ID_Number__c!= oldOCA.Federal_Tax_ID_Number__c)){
                System.debug('Before ====' +oca.Is_OCA_fields_Changed__c);
                System.debug('After====' + oca.Federal_Tax_ID_Changed_Count__c);
                oca.Federal_Tax_ID_Changed_Count__c = oca.Federal_Tax_ID_Changed_Count__c == null ? 0 : oca.Federal_Tax_ID_Changed_Count__c  ;
                oca.Federal_Tax_ID_Changed_Count__c ++;
                System.debug('After====' + oca.Federal_Tax_ID_Changed_Count__c);
               // System.debug('after ====' +oca.Is_OCA_fields_Changed__c);
            }
        }}
    public static void checkAutoDecisionUpdation(List<Online_Credit_Application__c> newOnlineCreditApplications, 
        Map<Id, Online_Credit_Application__c> oldOnlineCreditApplications){
        for(Online_Credit_Application__c oca : newOnlineCreditApplications){
            // get the old value from the map
            Online_Credit_Application__c oldOCA = oldOnlineCreditApplications != null ?
                oldOnlineCreditApplications.get(oca.Id) : new Online_Credit_Application__c();
          if((String.isBlank(oca.Auto_Decision__c)) && (oca.Auto_Decision__c!= oldOCA.Auto_Decision__c) && (oca.OCA_Locale__c =='en_CA' || oca.OCA_Locale__c == 'en_US')){
             // call  sendOCAEmails method;
            }
        }}
    
       
}