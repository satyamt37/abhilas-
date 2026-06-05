/*<!--
- @author  CAT FI Perficient
- @date    12 JUlY 2021
- @group 
-
- @description
- This Controller is used for Manage Payment Mandates components
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 12 JUlY 2021     CAT FI Perficient(Amit Behere, Amol Gawali)          Initial Creation 
- 10/1524 Shankar : 51638 Security fix
-->*/
public with sharing class GC_CA_ManagePaymentMandatesController extends GC_CA_DomainLayer{
    public static final string ENROLLED = 'Enrolled';
    public static final string PENDING = 'Pending';
    public static final string QUEUE  ='Queue';
	public static final string INDIA_CUSTOMER_SERVICE ='India_Customer_Service';    
    public static final string CASE_RECORDTYPE ='Standard Case Record Type';  
    public static final string CASE_API ='Case';  
     public static final string MANAGE_MANDATE = 'Manage Mandate';
    /* It gets the current user information and contact details*/
    @AuraEnabled
    public static ManagePaymentMandatesWrapper getUserInfo() {
        ManagePaymentMandatesWrapper response = new ManagePaymentMandatesWrapper();
        try {
            List<User> lstUser=new List<User>();
            String queryFields = ' Name, Id, email, contactId, Portal_Locale__c, Contact.MobilePhone, Portal_Country__c,Contact.Mobile_Country_Code__c, Contact.Contact_Type__c, Contact.Role__c, Contact.Complete_Mobile_Number__c ';
            //QueryEditor queryAccResult = new QueryEditor('User', 'where Id=\''+UserInfo.getUserId()+'\'','Select ', queryFields);
            //Shankar : 51638 Security fix
            lstUser= [Select Name, Id, email, contactId, Portal_Locale__c, Contact.MobilePhone, Portal_Country__c,Contact.Mobile_Country_Code__c, Contact.Contact_Type__c, Contact.Role__c, Contact.Complete_Mobile_Number__c 
                     from User where Id =: UserInfo.getUserId() WITH USER_MODE ];//(List<User> ) queryAccResult.ResultSet;
            
            response.user = lstUser[0];
            response.confirmEmail = lstUser[0].email;
            response.mobilePhone = lstUser[0].Contact.MobilePhone;
            response.portalCountry = lstUser[0].Portal_Country__c;
            response.mobileCountryCode = lstUser[0].Contact.Mobile_Country_Code__c;
            response.primaryLocSelect = UserInfo.getLocale();
            response.completeMobileNumber = lstUser[0].Contact.Complete_Mobile_Number__c;
            response.contactId = lstUser[0].contactId;
            
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getUserInfo','');
            throw new AuraHandledException(e.getMessage());
        }
        
        return response;
    }
    
    //to get Manage Payment Mandates from contracts  //Contract_c__c   //Added By Amit Behere
    @AuraEnabled
    public static List<Contract_c__c> getManagePaymentMandates() {
        List<Contract_c__c> contractPaymentMandatesList =new List<Contract_c__c>();
        try {
            Boolean isDealer = GC_Utility.isDealerPortalUser();
            Boolean isInternal = GC_Utility.isInternalPortalUser();
            String queryLimit = (isDealer || isInternal) ? 'LIMIT 1000' : '';
            
            String queryFields = ' Id, Name, Next_Invoice_Date__c, Commencement_Date__c, Mandate_Number__c, Mandate_Status__c ';
            //QueryEditor queryAccResult = new QueryEditor('Contract_c__c', ' WHERE Mandate_Number__c!=null AND (Mandate_Status__c=\''+ENROLLED+'\'OR Mandate_Status__c=\''+PENDING+'\') AND Active_Assets__c > 0 '+queryLimit);
           //Shankar : 51638 Security fix Added WITH USER_MODE
           
            QueryEditor queryAccResult = new QueryEditor('Contract_c__c', ' WHERE Mandate_Number__c!=null AND Active_Assets__c > 0 WITH USER_MODE '+queryLimit,'Select ',queryFields);
            contractPaymentMandatesList=(List<Contract_c__c> ) queryAccResult.ResultSet;
            return contractPaymentMandatesList;
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getManagePaymentMandates','');
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    //used to update the Cancel Mandeats staus to Pending
    @AuraEnabled
    public static Boolean updateCancelPaymentMandatesStatus(List<Contract_c__c> contractPaymentMandatesList, String contactDetails) {
        try {
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(contactDetails);
           // Shankar :Start 51638 Security fix
            String conId = String.valueOf(paramMap.get('contactId'));
            list<contact> lstCon = [Select ID from contact where Id =: conId WITH USER_MODE];
            if(lstCon.isEmpty()){
                return false;
            }
            list<Contract_c__c> lstContract = [select Id from Contract_c__c where Id IN:contractPaymentMandatesList WITH USER_MODE] ;
            if(lstContract.isEmpty()){
                return false;
            }
            // Shankar : End 51638 Security fix
            //Boolean isContractUpdateSuccess=GC_CA_Utility.updateMandatesStatusToPending(contractPaymentMandatesList);
            //51647 - RM moved from GC_CA_Utility to this class to execute the method logic in with sharing mode at class level.
            withoutSharingWrapper wsWrapper = new withoutSharingWrapper();
            Boolean isContractUpdateSuccess=wsWrapper.updateMandatesStatusToPending(contractPaymentMandatesList);
            Boolean isContactUpdateSuccess=GC_CA_Utility.updateContactMobileNumberAndCode(String.valueOf(paramMap.get('contactId'))  ,String.valueOf(paramMap.get('mobileNumber')) , String.valueOf(paramMap.get('mobileCode')));
            if(isContractUpdateSuccess && isContactUpdateSuccess){
                //this is uesed to create case for cancel mandates
                GC_CA_Utility.createMandateNumberCase(contractPaymentMandatesList);
                return true;
            }
            else{
                return false;
            }
            
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateCancelPaymentMandatesStatus',''); 
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    @TestVisible
    private without sharing class withoutSharingWrapper{
    //51647 - RM moved from GC_CA_Utility to this class to execute the method logic in with sharing mode at class level.
    @TestVisible private Boolean updateMandatesStatusToPending(List<Contract_c__c> contractPaymentMandatesList) {
        try {
            List<Contract_c__c> contPayMandatesList =new List<Contract_c__c>();
            for(Contract_c__c contractObj:contractPaymentMandatesList){
                contractObj.Mandate_Status__c = PENDING;
                contPayMandatesList.add(contractObj);
            }
            //update contPayMandatesList; 51647 commented to enforce dml check
            //commented secure updated because contract object has only ready access to customer & internal  profile
          //  SObjectAccessDecision updateContract = Security.stripInaccessible(AccessType.UPDATABLE, contPayMandatesList);
           // update updateContract.getRecords();
           update contPayMandatesList;
            return true;
        }
        catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateCancelPaymentMandatesStatus','');
            throw new AuraHandledException(Label.GP_Unable_to_process);//51647 - Returning generic error.
        }
        
  	  }
    }
  
    // It is used to create case for cancel Mandates      //Added by Krishna
    @AuraEnabled        
    public static string createMandateCase(List<Contract_c__c> contracts){
        try {
            User loginUserObj=GC_Utility.currentUser;
            String locale='';
            String userlocal = String.isNotBlank(loginUserObj.Portal_Locale__c) ? loginUserObj.Portal_Locale__c : loginUserObj.LocaleSidKey;
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            if(String.isNotBlank(userlocal)){
                locale=userlocal;
            }
            else{
                locale=currentLocale;
            }
            // Shankar : 51638 Security fix
            list<Contract_c__c> lstContract = [select Id from Contract_c__c where Id IN:contracts WITH USER_MODE ] ;
            if(lstContract.isEmpty()){
               throw new AuraHandledException('No Data');
            }
            System.debug('locale>>> ' +locale);
            String countryCode = GC_Utility.getCountryCode(locale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            
            //TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            //Because it's Set up object, we are not adding WITH USER_MODE 10/14/24
            List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: settings.GP_Customer_Relations_Queue__c ];
          
            ///Amit Start
            //Mandate Number mapping is not availabel still
            ////Amit End
            
            Case caseObj = new Case(
                AccountId = loginUserObj.AccountId,
                ContactId = loginUserObj.ContactId,//users[0]?.ContactId,
                Customer_Request_Open_Date__c = System.now(), //requestDate,
                OwnerId = queues[0]?.Id,
                Type = MANAGE_MANDATE,
                recordTypeId = getSobjectsRecordtypeId(CASE_API,CASE_RECORDTYPE)
            );
            List<Case> caseObjRecord= new List<Case>();
            caseObjRecord.add(caseObj);
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE,caseObjRecord);
            caseObjRecord = securityDecision.getRecords();
           List< Database.SaveResult> caseRec = New List< Database.SaveResult>();  
           caseRec = Database.insert(caseObjRecord, false);
            // insert caseObj;
            List<CaseContract__c> caseContToInsert = new List<CaseContract__c>(); 
            for(Contract_c__c contrct : contracts){
                CaseContract__c caseContObj = new CaseContract__c(
                    Case__c = caseObj.Id,
                    Contract__c = contrct.Id,
                    GC_CA_Mandate_Number__c = contrct.Mandate_Number__c
                );
                caseContToInsert.add(caseContObj);
            }

            if(!caseContToInsert.isEmpty()){
                SObjectAccessDecision securityDecisionrec = Security.stripInaccessible(AccessType.CREATABLE,caseContToInsert);
                caseContToInsert = securityDecisionrec.getRecords();
               List< Database.SaveResult> caseontactRec = New List< Database.SaveResult>();  
               caseontactRec = Database.insert(caseContToInsert, false);
                // insert caseContToInsert;
            }
            return 'Case Creation Successfull';
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'createMandateCase','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    //Wrapper Class
    public class ManagePaymentMandatesWrapper {
        
        @AuraEnabled public User user { get; set; }
        @AuraEnabled public string confirmEmail { get; set; }
        @AuraEnabled public string mobilePhone { get; set; }
        @AuraEnabled public string portalCountry { get; set; }
        @AuraEnabled public string mobileCountryCode { get; set; }
        @AuraEnabled public string primaryLocSelect { get; set; }
        @AuraEnabled public string completeMobileNumber { get; set; }
        @AuraEnabled public string contactId { get; set; }
        
        
    }
}