/**
*  Created By      :   Sanfiya Begum
*  Created Date    :   2024-05
*  @description    :   This class handles the data for Transaction Receipt  Modal on performing auth/sale
******************************************************************************
* Date             Developer                               Description       
******************************************************************************
*  MAY 2024       CAT FI Perficient (Sanfiya Begum)     31809      Initial Creation
* 15 July 2024    CAT FI Perficient (Sanfiya Begum)     43171      Adding declined status condition.
* 5 July 2024      CAT FI Perficient (Niraj Baghele)    31783      Added Method for send email
* 14 Aug 2024	   CAT FI Perficient (Dimpy Rangari)     45448		Added method to get Org info
* 27 May 2024	   CAT FI Perficient (Sanfiya Begum)    69294	   Added checks for valid email addresses.
**/
public with sharing class gc_POS_ProcessTransactionModalController {
    public static final string TRANSACTION_LETTER = 'MCF_POSTrxLetter_';
    /**us - 43171 starts */
    public static  string redclr = 'redclr';
    public static  string yellowclr = 'yellowclr';
    public static  string greenclr = 'greenclr';
    /**us - 43171 ends */
    public class UnifiedDataWrapper {
        @AuraEnabled
        public Map<String, Object> fieldsMap { get; set; }
        public UnifiedDataWrapper() {
            fieldsMap = new Map<String, Object>();
        }
    }
    public static List<UnifiedDataWrapper> unifiedWrapperList = new List<UnifiedDataWrapper>();
    
    @AuraEnabled
    public static List<UnifiedDataWrapper> getTransactionStatus(List<String> trxId) {
        string currentuserEmailAddress = GC_Utility.currentUser.Email;
        list<string> lstposId =  new list<string>();
        List<Id> lstposIdNew = new List<Id>();
        if(!trxId.isEmpty()){
            lstposId = trxId[0].split(',');
        }
        // US: 69294 - Converted List<String> to List<Id> to continue the logic.
        for (String s : lstposId) {
                lstposIdNew.add(Id.valueOf(s.trim()));
        }
        List<POS_Transaction_Details__c> posTrxLst = new List<POS_Transaction_Details__c>();
        List<POS_Transaction_Details__c> posTrxDeclineLst = new List<POS_Transaction_Details__c>();
        string statusResult ='';
        
        posTrxLst=[Select id,Name,Transaction_Status__c from POS_Transaction_Details__c
                   where Id IN:lstposIdNew WITH USER_MODE]; // AND Transaction_Status__c =: 'Declined'
        System.debug('pos trx status '+posTrxLst.size());
        /**us - 43171 starts */
        try{
            if(posTrxLst.size()>0)
            {
                for(POS_Transaction_Details__c post:posTrxLst)
                {
                    if(post.Transaction_Status__c == 'Declined')
                    {
                        posTrxDeclineLst.add(post);
                    }
                }
                System.debug('pos trx status '+posTrxDeclineLst.size());
                /*  if(posTrxLst.size()==posTrxDeclineLst.size())
                        {
                        statusResult=redclr;
                        }
                        else{
                        statusResult = yellowclr;
                        }
                        }
                        else{
                        statusResult=greenclr;
                    }*/
                
                if(posTrxDeclineLst.isEmpty()){                      //if none of trx DECLINE
                    statusResult=greenclr;
                }else if(posTrxLst.size()==posTrxDeclineLst.size()){ //if all trx are DECLINE
                    statusResult=redclr;
                }else{                                               // if few trx are decline and few are approved
                    statusResult = yellowclr;
                }
                
            }
            /**us - 43171 ends */
            
            UnifiedDataWrapper wrapper = new UnifiedDataWrapper();
            wrapper.fieldsMap.put('CurrentUserMail',currentuserEmailAddress);
            wrapper.fieldsMap.put('Status',statusResult);
            unifiedWrapperList.add(wrapper);	
        }
        catch(Exception e){
            System.debug('***Message: ' + e.getMessage());    
            System.debug('***Cause: ' + e.getCause());    
            System.debug('****Line number: ' + e.getLineNumber());    
            System.debug('****Stack trace: ' + e.getStackTraceString());
        }
        return unifiedWrapperList;
    }
    
    /*@description
    - This class is used for POS Transaction receipt component  : 31803
    - Mehod called from lwc on click of print button from the modal
      * User story:69294
    - Keep the trxId as List<String> since it's required by a method in another controller in line no. 118
    */
    @AuraEnabled
    public static String getTransactionLetter(List<String> trxId){
        try{
            String letterName= '';
            String docIdResponse = '';
            Id UserId = UserInfo.getUserId();
            String usercountry = GC_CVA_Utilities.getUserCountry(UserId);
            User user = [SELECT Id,LanguageLocaleKey FROM User WHERE Id = :UserId WITH USER_MODE];
            String letterType= usercountry + '_'+ TRANSACTION_LETTER + user.LanguageLocaleKey;
            system.debug('***letterType**'+letterType);
            list<string> lstposId =  new list<string>();
            if(!trxId.isEmpty()){
                lstposId = trxId[0].split(',');
            }
            List<Account> lstAccount=new List<Account>();
            GC_POS_TransactionReceiptHandler posLetter = new GC_POS_TransactionReceiptHandler();
            docIdResponse = posLetter.getTransactionLetter(letterType,lstposId);
            return docIdResponse;
        }catch(exception e){
            return e.getMessage();
        }
    }
    
    /*
    * @description - This is use to send email with attachment
    * @param - 'documentId' is generated from getTransactionLetter passing this id from 'gc_POS_ProcessTransactionModalEmail' LWC component 
    * @param - 'toAddreses' is email id provided by user from 'gc_POS_ProcessTransactionModalEmail' LWC component
    */
    @AuraEnabled
    public static String toSendEmail(Id documentId, List<String> toAddreses){
        //System.debug('[#] documentId >>> ' + documentId);
        //System.debug('[#] toAddreses >>> ' + toAddreses);
        String returnVal =  'failed';
        String subVal = System.Label.GC_POS_EmailSubject;
        String currentYear = String.valueOf(Date.today().year()); //passing year dynamically in email body
        String textBodyVal = String.format(Label.GC_POS_EmailTextBody, new List<String>{currentYear});
        /**US:69294 Starts */
        Boolean allEmailsValid = false;
        Boolean hasInvalidEmail = false;
        /**US: 69294 Ends */
        
        // String textBodyVal = System.Label.GC_POS_EmailTextBody;
        Messaging.reserveSingleEmailCapacity(1);
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'fpdnoreply@cat.com' WITH SYSTEM_MODE];
        //System.debug('[#] owea >>> ' + owea);
        try{
            Document doc = [SELECT Id, Name FROM Document WHERE Id =: documentId WITH USER_MODE];
            //System.debug('[#] doc >>> ' + doc);
            if(doc != null){
                List<ID> docid = new list<ID>();
                docid.add(doc.Id);
                
                list<Messaging.SingleEmailMessage> mailList = new list<Messaging.SingleEmailMessage>();
                //string[] toAddreses2 = new String[] {'niraj.baghele@cat.com'};
                //System.debug('[#] toAddreses2 >>> ' + toAddreses2);
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                Profile userProfile = [select id, name from Profile where id =: Userinfo.getProfileId() WITH SYSTEM_MODE];
                //System.debug('[#] userProfile >>> ' + userProfile);
                /*if (userProfile.name.contains('Portal')){
                if ( owea.size() > 0 ) {
                mail.setOrgWideEmailAddressId(owea.get(0).Id);
                }else{
                mail.setSenderDisplayName('FPD No Reply');
                }
                }else{
                mail.setSenderDisplayName('FPD No Reply');
                }*/
                 /**US:69294 Starts */
                for(String s:toAddreses){
                    if (!GC_Utility.isValidEmail(s)) {
                        hasInvalidEmail = true;
                        break;
                    }
                }
                if (!hasInvalidEmail) {
                    allEmailsValid = true;
                }
                if(allEmailsValid ==true)
                {
                    mail.setToAddresses(toAddreses); 
                }
                else{
                    returnVal='failed';
                }
                 /**US:69294 Ends */
                mail.setOrgWideEmailAddressId(owea.get(0).Id);
                mail.setEntityAttachments(docid);
                mail.setSubject(subVal);
                mail.setHtmlBody(textBodyVal);
                //mail.setToAddresses(toAddreses);
                //mail.setReplyTo('fpdnoreply@cat.com');
                //mail.setSenderDisplayName('Caterpillar Financial'); 
                //mail.setPlainTextBody(textBodyVal);
                mailList.add(mail);
                
                if(!mailList.isEmpty()){
                    
                    returnVal= getEmailAddressDetails(mailList);
                }
            }
              /**US:69294 Ends */
            return returnVal;
        }
        catch(Exception e){
            return returnVal;
        }
    }
      /**US:69294 Starts */
    private static String getEmailAddressDetails( list<Messaging.SingleEmailMessage> mailList){
        String ResultVal='failed';
        //System.debug('[#] mailList >>> ' + mailList);
        List<Messaging.SendEmailResult> emailSent = Messaging.sendEmail(mailList);
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
        //System.debug('[#] emailSent >>> ' + emailSent);
        if(emailSent[0].isSuccess() == TRUE){
            ResultVal = 'success';
        }
        return ResultVal;
    }
      /**US:69294 Ends */
    //Start:  US 45448
    @AuraEnabled
    public static Boolean getSandboxDetails(){
        
        Organization orginfo = [SELECT ID, Name, OrganizationType, isSandbox, InstanceName FROM Organization WITH SYSTEM_MODE];
        return orginfo.isSandbox;
    }
    //End:  US 45448
}