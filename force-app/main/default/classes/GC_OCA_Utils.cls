/**
* @description       :
* @author            : Perficient
* @group             :
* @last modified on  : 
* @last modified by  : Perficient
****/
// Added without sharing US: 105822
public without sharing class GC_OCA_Utils extends GC_CA_DomainLayer {
    
    public static final string OCA_STATUS_SUBMITTED = 'Submitted';
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_PaperAppCATCARD = 'Paper App Cat Card';
    public static final string OCA_OBJECT_RECORDTYPE_DUAL ='OCA Dual Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_Retail = 'OCA Retail Record Type';
    public static final string ACCOUNT_OBJECT_RECORDTYPE = 'Prospect Account Type';
    //Change it to Developer Name as in the FR context, it does not proper translaton for Record Type Label
    public static final string UNISON_ACCOUNT_RECORD_TYPE = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Unison_Customer_Account_Type').getRecordTypeId(); 
    public static final string PROSPECT_ACCOUNT_RECORD_TYPE = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId();
    
    public static final string SUBMIT_APP_ERROR_CASE_CREATION = 'SubmitApp_CS_Error_Case_Creation';
    public static final string OCA_SUBMIT_APP_CASE_SUBJECT = 'OCA Submit Application Error case in the queue';
    private static final string CALLOUT_CASE_SUBJECT = 'Bridger Callout Error case in the queue';
    public static final string DATA_WAREHOUSE = 'DataWarehouse';
    public static final string EIS = 'EIS';
    public static final string ID_Check_Complete = 'ID check Complete';
    public static final string CALLOUT_FAILED = 'Callout Failed';
    public static final string APPROVED_WITH_CONDITIONS = 'Approved with Conditions';
    public static final string[] OCA_TRACKER_STATUS = new String[]{'Started','Completed'};// added by ankita 
        //added by ankita
        public static final string TYPE = 'CatCard';
    public static final string BRIDGER = 'Bridger';
    public static final string EIDCALL = 'EID Call';
    
    public static final string CLEARID = 'ClearID';
    public static final string ESC = 'ESC';
    public static string COUNTRYCODE = GC_Utility.currentUser.Portal_Country__c;
    // public static Boolean DUAL_DESIGN_ENABLED = GC_Utility.getCountrySettings().Enable_Dual_Design__c;
    public static Boolean updateRequired = false;
    public static final string MXDocSign = 'MW DocuSign';
    public static final String Business_KYB_Verification_Complete = 'Business_KYB_Verification';
    public static final String DIT_Kount_User_Verification_Complete = 'Idv kount'; //
    public static final String Doc_Verification_Complete = 'Document_SMS_Verification';
    public static final String Doc_Verification_Status_Complete = 'Document_Status_Verification';
    
    
  // Query fields OCA Owner;
  // used  by the external guest user : mycatfinancial guest user so it is without user mode.
  //"FALSE POSITIVE - Required for application functionality"
  public static String ocaOwnerRelationshipField = 'Select Online_Credit_Application__r.Business_Type__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,' + //Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
  ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,' +
  ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, ' +
  ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r)';


// Query fields OCA Credit Application;
public static String ocaRelationshipField = 'Select Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c, Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet, Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c, Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c, Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name, Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c, Business_Contact__r.FirstName, Business_Contact__r.LastName, Business_Contact__r.Name, Business_Contact__r.Second_Last_Name__c, Business_Contact__r.Middle_Name__c, Business_Contact__r.MailingStreet,Business_Contact__r.MailingCity,Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode, Account__r.Registry_ID__c, Business_Contact__r.MailingCountry, Business_Contact__r.Phone, Business_Contact__r.MobilePhone,Business_Contact__r.Mobile_Country_Code__c,Business_Contact__r.Email,';
    public static Online_Credit_Application__c getOcaApplication(String ocaID) {
        //ocaID = String.escapeSingleQuotes(ocaID);
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        GC_CA_DomainLayer.QueryEditor userActivityQuery = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application__c', 'where id=\'' + String.escapeSingleQuotes(ocaID) + '\'');
        List < Online_Credit_Application__c > ocaList = (List < Online_Credit_Application__c > ) userActivityQuery.ResultSet;
        if (!ocaList.isempty()) {
            ocaData = ocaList[0];
        }
        
        return ocaData;
    }
    
   public static Online_Credit_Application__c getOcaApplicationWithRelations(String ocaID) {
    Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
    try {
        System.debug('ocaRelationshipField ocaID: ' + ocaID);
        GC_CA_DomainLayer.QueryEditor userActivityQuery = new GC_CA_DomainLayer.QueryEditor(
            'Online_Credit_Application__c',
            'where id=\'' + String.escapeSingleQuotes(ocaID) + '\'',
            ocaRelationshipField,
            true
        );
        System.debug('ocaRelationshipField userActivityQuery: ' + userActivityQuery);
        List<Online_Credit_Application__c> ocaList = (List<Online_Credit_Application__c>) userActivityQuery.ResultSet;
        System.debug('ocaRelationshipField ocaList: ' + ocaList);
        if (!ocaList.isEmpty()) {
            ocaData = ocaList[0];
        }
    } catch (Exception e) {
        System.debug('Exception in getOcaApplicationWithRelations: ' + e);
        System.debug(Logginglevel.ERROR, e.getMessage());
        logError(e, 'getOcaApplicationWithRelations', '');
        throw new AuraHandledException(e.getMessage());
    }
    return ocaData;
}
 
    public static Online_Credit_Application__c getOcaApplicationByOpportunity(String OpportunityId) {
        //OpportunityId = String.escapeSingleQuotes(OpportunityId);
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        GC_CA_DomainLayer.QueryEditor userActivityQuery = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application__c', 'where Opportunity__c =\'' + String.escapeSingleQuotes(OpportunityId) + '\'');
        List < Online_Credit_Application__c > ocaList = (List < Online_Credit_Application__c > ) userActivityQuery.ResultSet;
        if (!ocaList.isempty()) {
            ocaData = ocaList[0];
        }
        
        return ocaData;
    }
    
    public static ContentDocumentLink createContentDocumentLink(String conDoc, Opportunity_Letter__c letterObj,
                                                                Online_Credit_Application__c oca, String oppId) {
                                                                    //Create ContentDocumentLink
                                                                    ContentDocumentLink cDe = new ContentDocumentLink();
                                                                    cDe.ContentDocumentId = conDoc;
                                                                    if (letterObj.Letter_Type__c.contains('OCA')) {
                                                                        cDe.LinkedEntityId = oca.Id;
                                                                    } else {
                                                                        cDe.LinkedEntityId = Oppid; // you can use objectId,GroupId etc
                                                                    }
                                                                    
                                                                    cDe.ShareType = 'I';
                                                                    insert cDe;
                                                                    // No Checkmarx Changes as dont have access to this object
                                                                    return cDe;
                                                                }
    
    
    public static GC_CA_Web_SC_OCA_ReqWrapper constructRequestForCatCardOCASubmission(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > owners) {
        
        GC_CA_OCA_TYSERequestConstructor rc = new GC_CA_OCA_TYSERequestConstructor(ocaData, owners);
        return rc.constructRequestForCatCardOCASubmission();
        /*




// ocaData = GC_OnlineCreditAppController.getOCAById(ocaData.Id);

System.debug('<-><-><-><-><-> inside constructRequestForCatCardOCASubmission: Parameters->OcaData' + ocaData);
System.debug('<-><-><-><-><-> inside constructRequestForCatCardOCASubmission: Parameters->owners' + owners);

GC_CA_Web_SC_OCA_ReqWrapper reqWrapper = new GC_CA_Web_SC_OCA_ReqWrapper();
reqWrapper.application = new GC_CA_Web_SC_OCA_ReqWrapper.application();

//====================== Name =====================================================================
GC_CA_Web_SC_OCA_ReqWrapper.name name = getName(ocaData);
System.debug('<-><-><-><-><-> inside constructRequestForCatCardOCASubmission: name=' + name);

//====================== applicant and addresses =====================================================================
constructApplicants(reqWrapper,ocaData,owners);

System.debug('<-><-><-><-><-> inside constructRequestForCatCardOCASubmission: applicant=' + reqWrapper.applicant);

//===================== Owner Information
GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation ownerInformation = getOwnerInformation(ocaData);
System.debug('<-><-><-><-><-> inside constructRequestForCatCardOCASubmission: ownerInformation=' + ownerInformation);

System.debug('<-><-><-><-><-> inside constructRequestForCatCardOCASubmission: reqWrapper=' + reqWrapper);
return reqWrapper;
*/
    }
    
    
    public static GC_CA_Web_SC_OCA_ReqWrapper.name getName(Online_Credit_Application__c ocaData) {
        
        GC_CA_Web_SC_OCA_ReqWrapper.name name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
        name.first = ocaData.Business_Contact__r.FirstName;
        name.middle = ocaData.Business_Contact__r.Middle_Name__c;
        name.last = ocaData.Business_Contact__r.LastName;
        return name;
    }
    
    public static void constructApplicants(GC_CA_Web_SC_OCA_ReqWrapper reqWrapper, Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > owners) {
        
        System.debug(' inside getApplicants Parameters OcaData' + ocaData);
        System.debug(' inside getApplicants Parameters owners' + owners);
        
        reqWrapper.applicant = new List < GC_CA_Web_SC_OCA_ReqWrapper.applicant > ();
        
        for (Online_Credit_Application_Owner__c owner: owners) {
            reqWrapper.applicant.add(getApplicant(ocaData, owner));
        }
    }
    
    public static GC_CA_Web_SC_OCA_ReqWrapper.applicant getApplicant(Online_Credit_Application__c ocaData, Online_Credit_Application_Owner__c owner) {
        
        System.debug(' inside getApplicant: Parameters OcaData' + ocaData);
        System.debug(' inside getApplicant: Parameters owner' + owner);
        
        GC_CA_Web_SC_OCA_ReqWrapper.applicant applicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        
        applicant.dateOfBirth = owner.Date_of_Birth__c;
        applicant.ssn = owner.Social_Security_Number__c;
        applicant.emailAddress = owner.Business_Email__c;
        applicant.nationality = owner.Nationality__c;
        if (applicant.name == null) {
            applicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
        }
        applicant.name.fullName = owner.Name;
        applicant.type = owner.Co_Applicant_Type__c;
        if (applicant.phoneNumber == null) {
            applicant.phoneNumber = new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();
        }
        applicant.phoneNumber.cell = owner.Contact__r.Phone;
        
        applicant.address = new list < GC_CA_Web_SC_OCA_ReqWrapper.Address > ();
        applicant.address.add(getBusinessAddress(ocaData, owner));
        applicant.address.add(getShippingAddress(ocaData, owner));
        
        // I did not find the mapping
        
        //applicant.relationship = owner.
        //applicant.applicantId = owner.
        //applicant.language = owner.langu
        //applicant.requestedLimit = ocadata.
        //applicant.deliveryType = owner.
        
        return applicant;
    }
    
    private static GC_CA_Web_SC_OCA_ReqWrapper.Address getBusinessAddress(Online_Credit_Application__c ocaData, Online_Credit_Application_Owner__c owner) {
        
        System.debug(' inside getBusinessAddress: Parameters OcaData' + ocaData);
        System.debug(' inside getBusinessAddress: Parameters owner' + owner);
        
        GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.Address();
        
        theAddress.line1 = ocaData.Account__r.BillingStreet;
        theAddress.city = ocaData.Account__r.BillingCity;
        theAddress.postalcode = ocaData.Account__r.BillingPostalCode;
        theAddress.stateProvince = ocaData.Account__r.BillingState;
        // theAddress.country= ocaData.Account__r.Billing_Country_OCA__c;
        theAddress.addressId = '01';
        
        // I did not find the mapping
        
        //theAddress .description= ocaData.Account__r.
        //theAddress .line3= ocaData.Account__r.
        //theAddress .overrideAddressValidation=
        //theAddress .line2= ocaData.Account__r.
        //theAddress .countryCode= ocaData.Account__r.
        
        return theAddress;
    }
    
    private static GC_CA_Web_SC_OCA_ReqWrapper.Address getShippingAddress(Online_Credit_Application__c ocaData, Online_Credit_Application_Owner__c owner) {
        
        System.debug(' inside getShippingAddress ParametersOcaData' + ocaData);
        System.debug(' inside getShippingAddress Parametersowner' + owner);
        
        GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.address();
        
        theAddress.line1 = ocaData.Account__r.ShippingStreet;
        theAddress.city = ocaData.Account__r.ShippingCity;
        theAddress.postalcode = ocaData.Account__r.ShippingPostalCode;
        theAddress.stateProvince = ocaData.Account__r.ShippingState;
        //theAddress.county= ocaData.Account__r.ShippingCountry;
        theAddress.addressId = '02';
        
        // I did not find the mapping
        
        //theAddress.description= ocaData.Account__r.
        //theAddress.line3= ocaData.Account__r.
        //theAddress.overrideAddressValidation=
        //theAddress.line2= ocaData.Account__r.
        //theAddress.countryCode= ocaData.Account__r.
        
        
        return theAddress;
    }
    
    public static GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation getOwnerInformation(Online_Credit_Application__c ocaData) {
        
        System.debug(' inside getShippingAddress Parameters OcaData' + ocaData);
        
        GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation ownerInformation = new GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation();
        ownerInformation.line1 = ocaData.Business_Contact__r.MailingStreet;
        ownerInformation.city = ocaData.Business_Contact__r.MailingCity;
        ownerInformation.postalCode = ocaData.Business_Contact__r.MailingPostalCode;
        ownerInformation.stateProvince = ocaData.Business_Contact__r.MailingState;
        Date birthDate = ocaData.Business_Contact__r.Birthdate;
        if (birthDate != null) {
            ownerInformation.dateOfBirth = birthDate.year() + '/' + birthDate.month() + '/' + birthDate.day();
        }
        
        // I did not find the mapping for below fields
        
        //ownerInformation.countryCode= ocaData.Business_Contact__r.co
        //ownerInformation.nationality= ocaData.Business_Contact__r.n
        //ownerInformation.line2= ocaData.Business_Contact__r.
        //ownerInformation.line3= ocaData.Business_Contact__r.
        //ownerInformation.line4= ocaData.Business_Contact__r.
        
        return ownerInformation;
    }
    
    public static GC_CA_Web_SC_OCA_ReqWrapper.application getRequestApplication(Online_Credit_Application__c ocaData) {
        GC_CA_Web_SC_OCA_ReqWrapper.application application = new GC_CA_Web_SC_OCA_ReqWrapper.application();
        
        return application;
    }
    
    //============================
    // This method will determine if a new prospect Account should be created and linked with catcard OCA for various scenarios.
    public static Online_Credit_Application__c processAccountUpdate(Online_Credit_Application__c ocaRecord) {
        // right now this OCARecord is linked to loggedd in user's account remove it later
        system.debug('ocaRecord.Account__c'+ocaRecord.Account__c);
        if (!String.isblank(ocaRecord.Account__c)) {
            //Calling New process accound update method here 
            proccessAccountFlowUpdate(ocaRecord);
            
            //Below is existing code and can be removed once all new changes are done // commented by Ashwini
            
            // Query Account and it's record type
            // reference below
            // List < Account > accountList = new List < Account > ();
            // GC_CA_DomainLayer.QueryEditor accountQueryResult = new GC_CA_DomainLayer.QueryEditor('Account', ' WHERE Id = \'' + String.escapeSingleQuotes(ocaRecord.Account__c) + '\' AND RecordType.Name = \'Prospect Account Type\'');
            // accountList = (List < Account > ) accountQueryResult.ResultSet;
            // System.debug('ocaRecord.Account__c' + ocaRecord.Account__c);
            // System.debug('accountQueryResult' + accountQueryResult);
            // System.debug('accountList size'+accountList.size() + 'accountList' + accountList); 
            // if ((accountList == null || accountList.isEmpty())) {
            //     ocaRecord.Account__c = createProspectAccount(ocaRecord);
            //     // createAccountContactRole(ocaRecord.Account__c);
            //     system.debug('account '+ ocaRecord.Account__c);
            //     createAccountContactRelation(ocaRecord.Account__c);
            // }
        }
        // Notes SM 10/24/2023
        //All the above conditions should be remove and new conditions should be as follows-
        // if(Recordtype is Catcard or Dual)
        // { ocaRecord.Account__c = createProspectAccount(ocaRecord);
        // createAccountContactRole(ocaRecord.Account__c);
        //     system.debug('account '+ ocaRecord.Account__c);
        //     createAccountContactRelation(ocaRecord.Account__c);}
        
        
        
        // if(Recordtype is Retail or Dual)
        //Check if Contact.Account is Unison Customer Type or Any account in Account contact Relationship is Unison
        // for retail populate Account__c and Retail_Account__c with Account retrieved above
        // for Dual only populaate Retail_Account__c with Account Retrieved above
        // if no Unison Customer is linked to the contact then look for prospect Account in contact.Account or AccountContactRelationship
        // for retail populate Account__c and Retail_Account__c with Account retrieved above
        // for Dual only populaate Retail_Account__c with Account Retrieved above
        // if neither Retail Account nor Prospect Account is retrieved
        // ocaRecord.Retail_Account__c = createProspectAccount(ocaRecord) and ocaRecord.Account__c = createProspectAccount(ocaRecord) for Retail
        // ocaRecord.Retail_Account__c = createProspectAccount(ocaRecord) for Dual       
        // createAccountContactRole(ocaRecord.Account__c);
        //     system.debug('account '+ ocaRecord.Account__c);
        // 
        return ocaRecord;
    }
    
    public static void proccessAccountFlowUpdate(Online_Credit_Application__c ocaRecord) {
        Boolean DUAL_DESIGN_ENABLED = GC_Utility.getCountrySettings().Enable_Dual_Design__c;
        
        //if(DUAL_DESIGN_ENABLED){
        
        
        if(isThisOCAOfCatCardType(ocaRecord.RecordTypeId)|| isThisOCAOfDualType(ocaRecord.RecordTypeId)){
            proccessAccountFlowCatCard(ocaRecord);
        }
        if(isThisOCAOfRetailType(ocaRecord.RecordTypeId) || isThisOCAOfDualType(ocaRecord.RecordTypeId)){
            proccessAccounFlowRetail(ocaRecord);
        }
        //}
    }    
    public static Id proccessAccountFlowDual(Online_Credit_Application__c ocaRecord) {
        ocaRecord.Retail_Account__c = createProspectAccount(ocaRecord);
        createAccountContactRelation(ocaRecord.Retail_Account__c);
        return ocaRecord.Retail_Account__c;
    }
    public static Online_Credit_Application__c proccessAccountFlowCatCard(Online_Credit_Application__c ocaRecord) {
        ocaRecord.Account__c = createProspectAccount(ocaRecord);
        createAccountContactRelation(ocaRecord.Account__c);
        return ocaRecord;
    }
    
    public static Online_Credit_Application__c proccessAccounFlowRetail(Online_Credit_Application__c ocaRecord) {
        Account conAcc;
        Account acrAcc;
        Boolean hasRetail = false;
        String prospectId = '';
        
        for(AccountContactRelation acr : [SELECT Id,AccountId,Account.RecordType.Name FROM AccountContactRelation WHERE ContactId =:ocaRecord.Business_Contact__c ]){ //removed system/user mode   for security change 60647 as guest user desn't have access to data for reference object
            
            if(acr.Account.RecordTypeId == UNISON_ACCOUNT_RECORD_TYPE){
                conAcc = acr.Account;
                hasRetail = true;
                acrAcc = null;
                prospectId = '';
                break;
                
            } else if(acr.Account.RecordTypeId == PROSPECT_ACCOUNT_RECORD_TYPE && hasRetail == false){ 
                acrAcc = acr.Account;
                prospectId = acr.Account.Id;
            }
            
        }
        //added if condition for user story 67503 
        String recordId = ocaRecord.Retail_Account__c;
        if(hasRetail == true && recordId !=''){
            ocaRecord.Retail_Account__c = ocaRecord.Retail_Account__c;
        }else if(hasRetail == true){
            ocaRecord.Retail_Account__c = conAcc.Id;
        }
        else if(String.isNotBlank(prospectId)){
            ocaRecord.Retail_Account__c = prospectId;
        }
        
        if(acrAcc == null && conAcc == null && hasRetail == false){
            
            ocaRecord.Retail_Account__c = createProspectAccount(ocaRecord);  
            createAccountContactRelation(ocaRecord.Retail_Account__c);
        }
        
        if(isThisOCAOfRetailType(ocaRecord.RecordTypeId)){
            ocaRecord.Account__c = ocaRecord.Retail_Account__c;
            
        }
        
        
        
        //}
        return ocaRecord;
    }
    
    public static void performCatCardCalloutAsync(String ocaId, Boolean fromSubmit) {
        
        Online_Credit_Application__c ocaData = [
        SELECT Id, RecordTypeId
        FROM Online_Credit_Application__c
        WHERE Id = :ocaId
        LIMIT 1
    ];
        Boolean bypassCallHistoryCheck = GP_Properties__c.getInstance('Bypass_Call_History_Check').	Checkbox_value__c;
        
        List<OCA_Call_History_Tracker__c> trackerList = getOcaTrackerList(ocaId);
        if(trackerList.isEmpty() || (isThisOCAOfPaperAppCatCardType(ocaData.RecordTypeID) && bypassCallHistoryCheck)){
            performCatCardCalloutAsync(ocaId);
        } else {
            system.debug('in else trackerList');
            Online_Credit_Application__c newobj = new Online_Credit_Application__c(id = ocaId,Callouts_Incomplete__c = true);
            //Checkmarx changes for US21805 -- START
            //List<Online_Credit_Application__c> lstnewobjUpdate = new List<Online_Credit_Application__c>{ newobj };
            // SObjectAccessDecision securityDecisionnewobj= Security.stripInaccessible(AccessType.UPDATABLE, lstnewobjUpdate);
            // update securityDecisionnewobj.getRecords();
            //Confirm Before and After results are the same
            //System.debug('Before Security Strip');
            //System.debug(newobj);
            //System.debug('After Security Strip');
            //System.debug(securityDecisionnewobj.getRecords());
            //Checkmarx changes for US21805 -- END 
            update newobj; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
        }
    }
    
    public static void performSignatureProcess(String ocaId, Boolean fromSubmit) {
        Online_Credit_Application__c oca = new Online_Credit_Application__c(id = ocaId);
        oca.Sent_to_eDocs_for_eSignature__c = true;
        update oca; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
        GC_OCALandingController.performeDocsProcess(ocaId, fromSubmit);
    }
    
    @future(callout = true)
    public static void performCatCardCalloutAsync(String ocaId) {
        
        // Online_Credit_Application__c ocaData = GC_OnlineCreditAppController.getOCAById(ocaId);
        // if(ocaData.Mexico_Business_type__c == true){
        // List<Online_Credit_Application_Owner__c> ocaOwners = getUpdatedOwnerLists(ocaData.Id,false);
        //  if condition added for MX ,need to remove once blaze callout is enable for MX in future
        //  GC_OCA_Utils.performCatCardCallout(ocaData, ocaOwners);
        //  }else{
        performCatCardBlazeCallout(ocaId);
        //  }
    }
    
    public static void performCatCardBlazeCallout(String ocaId) {
        Online_Credit_Application__c ocaData = GC_OCA_Utils.getOCAById(ocaId);
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c,First_Name__c,Last_Name__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,' + //Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
            ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,' +
            ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, ' +
            ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' order by Is_Primary__c DESC', ocaOwnerRelationshipField, true);
        List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
        
        // String Country = getLanguageLocale(ocaData.OCA_Locale__c);
        // System.debug('Country'+Country);
        
        
        GC_OCA_BlazeResponseWrapper blazeResponse = performBlazeCallout(ocaData, ocaOwners); 
        System.debug('blazeResponse'+blazeResponse);       
        Online_Credit_Application__c updatedOCA = performDatabaseUpdate(ocaData, ocaOwners, blazeResponse); 
        ocaOwners = getUpdatedOwnerLists(updatedOCA.Id,false);
        // paper app cat card record type updated ded by shravani
        // Also handle OCA Global + Paper + Submitted as Paper App for TSYS chaining
        if ((GC_OCA_Utils.isPaperAppForCallouts(ocaData)) && ocaData.OCA_Locale__c!='en_AU'){
            System.enqueueJob(new GC_OCA_Schedule_Callout(updatedOCA,ocaOwners )); 
        }else if( ocaData.Auto_Decision__c != APPROVED_WITH_CONDITIONS && ocaData.OCA_Locale__c!='en_AU'){
            // GC_OCA_Utils.trackCalloutComplete('ADM',ocaId);
            System.enqueueJob(new GC_OCA_Schedule_Callout(updatedOCA,ocaOwners )); 
        }
        
    }
    
    // Processes Blaze response
    public static Online_Credit_Application__c performDatabaseUpdate(Online_Credit_Application__c ocaData,  List < Online_Credit_Application_Owner__c > ocaOwners, GC_OCA_BlazeResponseWrapper blazeResponse){
        
        if(blazeResponse == null){
            return ocaData;
        }
        List<OCA_Decision__c> ocaDecisionList = new List<OCA_Decision__c>();
        OCA_Decision__c ocaDecision ;
        if(ocaData.OCA_Locale__c == 'en_AU' && isThisOCAOfDualType(ocaData.recordTypeID )){
            ocaDecisionList = [SELECT Id,OCA__c FROM OCA_Decision__c WHERE OCA__c =: ocaData.Id WITH SYSTEM_MODE LIMIT 1];
            ocaDecision = !ocaDecisionList.isEmpty() ? ocaDecisionList[0] : null;
           // system.debug('OCA Decision: ' + ocaDecisionList[0]);
        }
        GC_OCA_Callout_Mapping__mdt BlazeSettings =[ Select Id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c 
                                                    from GC_OCA_Callout_Mapping__mdt where CallOut__c =:EIS AND Inactive__c = false];  // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class //Added inactive field by navaneeth for configuring metadata 64482
        // Requires the Metadata permission for Guest User Profile if added security Check to Query
        try{
            System.debug('In a performDatabaseUpdate US'+blazeResponse); 
            if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.paynet != null){
                
                ocaData.PayNet_MasterScore__c = blazeResponse.bureau_data.paynet.master_score; // number - number  
                ocaData.PayNet_Time_on_File__c = blazeResponse.bureau_data.paynet.time_on_file_mos;
                ocaData.PayNet_Number_of_Contracts_on_File__c = blazeResponse.bureau_data.paynet.open_contracts_cnt + blazeResponse.bureau_data.paynet.closed_contracts_cnt;
                ocaData.PayNet_High_Credit_on_File__c = blazeResponse.bureau_data.paynet.high_credit_amt;
                
            }
            
            
            if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.experian_commercial != null){
                ocaData.Commercial_Years_on_File_in_Bureau__c= blazeResponse.bureau_data.experian_commercial.time_on_file_mos;  
                ocaData.Commercial_Evidence_of_Bankruptcy__c= blazeResponse.bureau_data.experian_commercial.bankruptcy_indicator;
                ocaData.Commercial_Evidence_of_Collection__c = blazeResponse.bureau_data.experian_commercial.collections_count; 
                if(blazeResponse.bureau_data.experian_commercial != null ){
                    ocadata.Commercial_Evidence__c = blazeResponse.bureau_data.experian_commercial.public_records_consolidated;    
                }
            }
            
            else if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.equifax_commercial != null){
                ocaData.Commercial_Years_on_File_in_Bureau__c= blazeResponse.bureau_data.equifax_commercial.time_on_file_mos;  
                ocaData.Commercial_Evidence_of_Bankruptcy__c= blazeResponse.bureau_data.equifax_commercial.bankruptcy_indicator;
                ocaData.Commercial_Evidence_of_Collection__c = blazeResponse.bureau_data.equifax_commercial.collections_count; 
                if(blazeResponse.bureau_data.equifax_commercial != null ){
                    ocadata.Commercial_Evidence__c = blazeResponse.bureau_data.equifax_commercial.public_records_consolidated;    
                }
            }
            // if(ocaData.Mexico_Business_type__c == true){
            if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.buroDeCredito_commercial != null){
                ocaData.CodigoRazon__c = blazeResponse.bureau_data.buroDeCredito_commercial.bureauReasonCode1;  
                ocaData.CodigoRazon2__c= blazeResponse.bureau_data.buroDeCredito_commercial.bureauReasonCode2;  
                ocaData.CodigoRazon3__c= blazeResponse.bureau_data.buroDeCredito_commercial.bureauReasonCode3;
                ocaData.CodigoRazon4__c= blazeResponse.bureau_data.buroDeCredito_commercial.bureauReasonCode4; 
            }
            // added by harshdeep for US:48474
            if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.buroDeCredito_consumer != null)
            {
                ocaData.CodigoRazon__c = blazeResponse.bureau_data.buroDeCredito_consumer.bureauReasonCode1;  
                ocaData.CodigoRazon2__c= blazeResponse.bureau_data.buroDeCredito_consumer.bureauReasonCode2;  
                ocaData.CodigoRazon3__c= blazeResponse.bureau_data.buroDeCredito_consumer.bureauReasonCode3;
                ocaData.CodigoRazon4__c= blazeResponse.bureau_data.buroDeCredito_consumer.bureauReasonCode4; 
            }
            
            if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.dnbCommercial != null)
            {
                ocaDecision.Court_Collections_Defaults_Counts__c = blazeResponse.bureau_data.dnbCommercial.courtActionsCount+', '+blazeResponse.bureau_data.dnbCommercial.collectionsCount+', '+blazeResponse.bureau_data.dnbCommercial.defaultsCount;  
                ocaDecision.Trade_Director_Counts__c = blazeResponse.bureau_data.dnbCommercial.tradeReferencesCount+', '+blazeResponse.bureau_data.dnbCommercial.directorCourtActionCount+', '+blazeResponse.bureau_data.dnbCommercial.directorFailedBusinessesCount;
                ocaDecision.Company_Status__c= blazeResponse.bureau_data.dnbCommercial.companyStatus; 
            }
            
            if(blazeResponse.scoringResult != null && blazeResponse.scoringResult.scoredCharacteristics != null){    
                for(integer i = 0; i < blazeResponse.scoringResult.scoredCharacteristics.size(); i++){
                    if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'PD'){
                        ocaData.PD__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                    } else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'CRR' && ocaData.OCA_Locale__c != 'en_AU'){
                        ocaData.CRR__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                    }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'Classification'&& ocaData.OCA_Locale__c != 'en_AU'){
                        ocaData.Blaze_Classification__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                    }else if(ocaDecision != null){
                        if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'Failure_Risk_Score'){
                            ocaDecision.Illion_Failure_Score__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        } else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'Late_Payment_Risk_Score'){
                            ocaDecision.Illion_Delinquency_Score__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'Time_In_Business'){
                            ocaDecision.Time_in_Business__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'Geography'){
                            ocaDecision.Geography__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'PayHistory'){
                            ocaDecision.Pay_History__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'PD_1YR'){
                            ocaDecision.Probability_of_Default__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'CRR'){
                            ocaDecision.Credit_Risk_Rating__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }else if(blazeResponse.scoringResult.scoredCharacteristics[i].characteristicName == 'Classification'){
                            ocaDecision.Classification__c = blazeResponse.scoringResult.scoredCharacteristics[i].partialScore;
                        }
                    }
                }
            }
            //}
            if(blazeResponse.scoringResult != null && blazeResponse.scoringResult.conditionalApprovalTerms != null){
                ocaData.Original_Requested_Credit_Amount__c = blazeResponse.scoringResult.conditionalApprovalTerms.requestedCreditAmount;
                ocaData.Auto_Decision_Approval_Amount__c = blazeResponse.scoringResult.conditionalApprovalTerms.approvedCreditAmount;
            }
            
            if(ocaDecision != null && blazeResponse.scoringResult?.conservativeCreditTerms?.financedAmount != null){
                ocaDecision.Credit_Limit__c = blazeResponse.scoringResult.conservativeCreditTerms.financedAmount;
            }
            ocaData.Blaze_Callout_Complete__c = TRUE;
            if(blazeResponse.bureau_data != null){
                if(ocaData.OCA_Locale__c != 'en_AU' || !isThisOCAOfDualType(ocaData.recordTypeID )){
                	ocaData.Auto_Decision__c=blazeResponse.scoringResult.decision;
                    system.debug('Decision status from blaze: ' + blazeResponse.scoringResult.decision);

                }
                if(ocaDecision != null){
                    if(ocaData.Equipment__c && blazeResponse.scoringResult.decision.contains('Approved')){
                        ocaDecision.Status__c = 'Approved for Cat Commercial Account and Pended for Equipment';
                        ocaData.Status__c = ocaDecision.Status__c;
                    }else{
                        ocaDecision.Status__c = blazeResponse.scoringResult.decision;
                    }
                    
                    //system.debug('Decision status from blaze: ' + blazeResponse.scoringResult.decision);
                    //system.debug('Decision status from blaze: ' + ocaDecision.Status__c);
                    ocaDecision.AML_Risk_Rating__c = blazeResponse.scoringResult.decision.contains('Approved') ? 'Low' : 'Null' ;
                }
                // ocaData.Auto_Decision__c = 'Approved with Conditions';
            }
            
           if(blazeResponse.scoringResult != null && blazeResponse.scoringResult.scoringRuleReason != null && !blazeResponse.scoringResult.scoringRuleReason.isEmpty()){
                Map<Integer,GC_CA_OCA_Callout_Dynamic_Value__mdt> sequenceDynamicValue = new Map<Integer,GC_CA_OCA_Callout_Dynamic_Value__mdt>();
                List<GC_CA_OCA_Callout_Dynamic_Value__mdt> dynamicValues = [select Id,Code__c,Object_API__c,Record_Type__c,developerName,Salesforce_Field__c,Sequence_Number__c,GC_OCA_Callout_Mapping__c,
                                                                            User_Attributes__c,Value__c,Business_References__c,Is_Primary__c 
                                                                            from GC_CA_OCA_Callout_Dynamic_Value__mdt where GC_OCA_Callout_Mapping__r.developerName = 'Blaze_Pending_Reasons'  order by Sequence_Number__c ];// 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
                // giving error for site guest user profile & not allowed to provide permision for site guest user profile 
                for(GC_CA_OCA_Callout_Dynamic_Value__mdt dv : dynamicValues){
                    sequenceDynamicValue.put(Integer.valueOf(dv.Sequence_Number__c),dv);
                }
                for(integer i = 0; i < blazeResponse.scoringResult.scoringRuleReason.size(); i++){
                    if(sequenceDynamicValue.containsKey(i)){
                        ocaData.put(sequenceDynamicValue.get(i).Salesforce_Field__c,blazeResponse.scoringResult.scoringRuleReason[i].description);
                    }
                }
            }
            
            
            List <Online_Credit_Application_Owner__c> ownerList=new List <Online_Credit_Application_Owner__c>();    
            
            for(Online_Credit_Application_Owner__c ocao:ocaOwners)
            {
                if(ocao.Is_Primary__c == true) {
                    Online_Credit_Application_Owner__c newOwner = new Online_Credit_Application_Owner__c(id = ocao.Id);
                    // /// Blaze parameters mapping and owners update
                    
                    if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.experian_consumer != null) {
                        newOwner.Consumer_Score__c = blazeResponse.bureau_data.experian_consumer.master_score;
                        newOwner.Consumer_Total_Revolving_Accounts__c = blazeResponse.bureau_data.experian_consumer.total_revolving_accounts;
                        newOwner.Consumer_Suits_Tax_Liens_Judgments__c = blazeResponse.bureau_data.experian_consumer.public_records_count;
                        newOwner.Consumer_Evidence_of_Bankruptcy__c = blazeResponse.bureau_data.experian_consumer.bankruptcy_indicator;
                        ownerList.add(newOwner);
                    }
                    
                    else if(blazeResponse.bureau_data != null && blazeResponse.bureau_data.equifax_consumer != null) {
                        newOwner.Consumer_Score__c = blazeResponse.bureau_data.equifax_consumer.master_score;
                        newOwner.Consumer_Total_Revolving_Accounts__c = blazeResponse.bureau_data.equifax_consumer.total_revolving_accounts;
                        newOwner.Consumer_Suits_Tax_Liens_Judgments__c = blazeResponse.bureau_data.equifax_consumer.public_records_count;
                        newOwner.Consumer_Evidence_of_Bankruptcy__c = blazeResponse.bureau_data.equifax_consumer.bankruptcy_indicator;
                        ownerList.add(newOwner);
                    }
                    // System.debug('Owner update before--'+newOwner.Consumer_Suits_Tax_Liens_Judgments__c);
                }   
                
            }
            //Checkmarx changes for US21805 -- START
            //    List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
            //    SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
            //    update securityDecisionocaData.getRecords();
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            //  System.debug(ocaData);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionocaData.getRecords());
            //Checkmarx changes for US21805 -- END      
            ocaData.Callouts_Incomplete__c = false;
            update ocaData; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
            if(ocaDecision != null) Database.update(ocaDecision,System.AccessLevel.SYSTEM_MODE);
            //system.debug('Decision Update: ' + ocaDecision);
            if(!ownerList.isempty() && Online_Credit_Application_Owner__c.sObjectType.getDescribe().isUpdateable()){
                //Checkmarx changes for US21805 -- START
                //  List<Online_Credit_Application_Owner__c> lstownerListUpdate = new List<Online_Credit_Application_Owner__c>{ownerList};
                //    SObjectAccessDecision securityDecisionownerList = Security.stripInaccessible(AccessType.UPDATABLE, ownerList);
                //    update securityDecisionownerList.getRecords();
                //Confirm Before and After results are the same
                // System.debug('Before Security Strip');
                // System.debug(ownerList);
                // System.debug('After Security Strip');
                // System.debug(securityDecisionownerList.getRecords());
                //Checkmarx changes for US21805 -- END    
                update ownerList; 
                
                System.debug('Owner update--'+ownerList);
            }
            
        } catch (Exception ex) {
            system.debug('Blaze Error at '+ex.getMessage()+' at line '+ex.getStackTraceString());
            logCalloutException('callout:GISDataPower_FPDMiddleware_BLAZE','',ex.getMessage(),'',BlazeSettings.CallOut__c, ocaData, BlazeSettings);
            ocaData.Auto_Decision__c= CALLOUT_FAILED;
            if(ocaDecision != null){
                ocaDecision.Status__c = CALLOUT_FAILED;
            	Database.update(ocaDecision,System.AccessLevel.SYSTEM_MODE);
            }
            //     //Checkmarx changes for US21805 -- START
            //   List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
            //   SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
            //  update securityDecisionocaData.getRecords();
            //Confirm Before and After results are the same
            //  System.debug('Before Security Strip');
            //  System.debug(ocaData);
            //  System.debug('After Security Strip');
            //  System.debug(securityDecisionocaData.getRecords());
            //Checkmarx changes for US21805 -- END    
            update ocaData; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
        }
        return ocaData;
        // Chekmarx Changes here working fine for OCA Without Coapp but with coapp Blaze causing issue (Required too many fields permission)
    }
    
    //======================
    // Added for Blaze integration
    public static GC_OCA_BlazeResponseWrapper performBlazeCallout(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ocaOwners) {
        GC_OCA_BlazeResponseWrapper respWrap ;
        GC_OCA_Callout_Mapping__mdt BlazeSettings =[ Select Id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c 
                                                    from GC_OCA_Callout_Mapping__mdt where CallOut__c =:EIS AND Inactive__c = false]; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class //Added inactive field by navaneeth for configuring metadata 64482
        // Requires Metadata Permission for Guest User Profile Here
        // System.Debug('BlazeSettings   ' + BlazeSettings);
        
        try {
            //   System.debug('check record type id' + ocaData.recordTypeID);
            //    System.debug('isThisOCAOfCatCardType record type id' +isThisOCAOfCatCardType(ocaData.recordTypeID));
            //   System.debug('isThisOCAOfPaperAppCatCardType record type id' +isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID));
            if ((!isThisOCAOfCatCardType(ocaData.recordTypeID)) && (!isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)) && (!isThisOCAOfDualType(ocaData.recordTypeID)) && (!isPaperAppForCallouts(ocaData))) {
                return respWrap;
            }
            
            System.Debug('Inside performBlazeCallout OCA  ' + ocaData);
            respWrap  = GC_OCA_BlazeCalloutWrapper.makeBlazeCall(ocaData,ocaOwners);
            System.Debug('performBlazeCallout respWrap  ' + respWrap);
            if (respWrap == null) {
                
                logCalloutException ('callout:GISDataPower_FPDMiddleware_BLAZE','', 'Webservice returned null',
                                     '',BlazeSettings.callout__c,ocaData,BlazeSettings) ; 
                ocaData.Auto_Decision__c= CALLOUT_FAILED;
                //Checkmarx changes for US21805 -- START
                List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
                    SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
                update securityDecisionocaData.getRecords();
                //Confirm Before and After results are the same
                System.debug('Before Security Strip');
                System.debug(ocaData);
                System.debug('After Security Strip');
                System.debug(securityDecisionocaData.getRecords());
                //Checkmarx changes for US21805 -- END    
                //  update ocaData;
            }
        } catch (Exception ex) {
            system.debug('Blaze Error at '+ex.getMessage()+' at line '+ex.getStackTraceString());
            logCalloutException('callout:GISDataPower_FPDMiddleware_BLAZE','',ex.getMessage(),'',BlazeSettings.CallOut__c, ocaData, BlazeSettings);
            ocaData.Auto_Decision__c= CALLOUT_FAILED;
            //Checkmarx changes for US21805 -- START
            List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
                SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
            update securityDecisionocaData.getRecords();
            //Confirm Before and After results are the same
            //  System.debug('Before Security Strip');
            //  System.debug(ocaData);
            //  System.debug('After Security Strip');
            //  System.debug(securityDecisionocaData.getRecords());
            //Checkmarx changes for US21805 -- END    
            //  update ocaData;
        }
        
        return respWrap;
    }
    
    
    // Added for ADM integration
    public static GC_CA_Web_SubmitCatCard_OCA.WebResponse performCatCardCallout(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ocaOwners) {
        Online_Credit_Application__c ocaRecord = [
            SELECT Id, Application_ID__c,OCA_Locale__c
            FROM Online_Credit_Application__c
            WHERE Id =: ocaData.id  LIMIT 1 
        ];// 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
        
        //System.debug('check record type id' + ocaData.recordTypeID);
        if ((!isThisOCAOfCatCardType(ocaData.recordTypeID)) && (!isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)) && (!isThisOCAOfDualType(ocaData.recordTypeID)) && (!isPaperAppForCallouts(ocaData))) {
            return null;
        }
        
        GC_CA_Web_SubmitCatCard_OCA.WebResponse theWebResponse = null;
        
        //  System.debug('  The web reqWrapper is ' + reqWrapper);
        try {
            GC_CA_Web_SC_OCA_ReqWrapper reqWrapper = GC_OCA_Utils.constructRequestForCatCardOCASubmission(ocaData, ocaOwners);
            System.debug('  The web reqWrapper is ' + reqWrapper);
            String countryName = ocaRecord.OCA_Locale__c;
            theWebResponse = GC_CA_Web_SubmitCatCard_OCA.submitCatCardOCA(reqWrapper, countryName);
            System.debug('  The web response is ' + theWebResponse);
           
            if (theWebResponse == null || !theWebResponse.isSuccess) {
                createErrorCase(ocaData, GC_OCA_Utils.getErrorMessage(theWebResponse));
                return theWebResponse;
            }
            
            
            processTheResponse(ocaData, theWebResponse);

            update ocaRecord; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
            return theWebResponse;
        } catch (Exception ex) {
            System.debug('trace error' + ex.getStackTraceString());
            System.debug('the Web Response111 ' +theWebResponse);
            system.debug('cat card Error at '+ex.getMessage()+' at line '+ex.getStackTraceString());
            // creaet case here and throw exception
            createErrorCase(ocaData, GC_OCA_Utils.getErrorMessage(theWebResponse));
            ocaRecord.Application_ID__c = CALLOUT_FAILED;
            //Checkmarx changes for US21805 -- END    
            update ocaRecord;// 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
            return theWebResponse;
            
        }
        
        
        
    }
    
    public static void createErrorCase(Online_Credit_Application__c ocaData, String errorMessage) {
        Account acc = getAccountByID(ocaData.Account__c);
        list<Online_Credit_Application__c> oppIds = [select Opportunity__c from Online_Credit_Application__c where Id =: ocaData.Id  limit 1]; //For Security Review 60647 removed system mode/user mode as guest user desn't have access to data of reference object
        Opportunity opp = new Opportunity();
        if(oppIds.size()>0)
        {
            opp = getOpportynityByID(oppIds[0].Id);
        }
        CS_SF2CS_Create.createErrorCase(acc, opp, ocaData, errorMessage);
    }
    
    public static String getErrorMessage(GC_CA_Web_SubmitCatCard_OCA.WebResponse theWebResponse) {
        if (theWebResponse == null) {
            return 'An error has occured. theWebResponse is null';
        }
        return theWebResponse.message;
    }
    @TestVisible
    private static boolean processTheResponse(Online_Credit_Application__c ocaData, GC_CA_Web_SubmitCatCard_OCA.WebResponse theWebResponse) {
        
        boolean result = false;
        // fill Application id of OCA record
        // take the test response for time being to check the further logic
        String jsonResponse = theWebResponse.JSONResponse;
        system.debug('checkwebresponse' + jsonResponse);
        String applicationId = getApplicationIdFromTheResponse(ocaData, jsonResponse);
        //  System.debug('572 ocaRecord' +ocaData.Status__c);
        
        // if (String.isNotEmpty(applicationId)) {
        // Make changes in database
        result = updateApplicationIdinOCARecord(ocaData.Id, applicationId);
        // set this id in OCA instance too.
        ocaData.Application_ID__c = applicationId;
        // System.debug('579 ocaRecord' +ocaData.Status__c);
        
        // }
        // else {
        //     result = updateApplicationIdinOCARecord(ocaData.Id, );
        //         system.debug('application id 598' +ocaData.Application_ID__c);
        // }
        return result;
    }
    
    public static String getApplicationIdFromTheResponse(Online_Credit_Application__c ocaData, String jsonResponse) {
        //Online_Credit_Application__c ocaData = new Online_Credit_Application__c ();
        String applicationId = '';
        String errorMessage = 'An error occured while retriving applicationId';
        //Online_Credit_Application__c OCA = ID ;
        //object demo =  createErrorCase(Online_Credit_Application__c ocaData,errorMessage);
        //Id ocaId = ocaData.Id;
        
        try {
            Map < String, Object > resultMap = (Map < String, Object > ) JSON.deserializeUntyped(jsonResponse);
            Map < String, Object > identifiersNode = (Map < String, Object > ) resultMap.get('identifiers');
            applicationId = (String) identifiersNode.get('applicationId');
        } catch (Exception ex) {
            createErrorCase(ocaData, errorMessage);
            System.debug('An error occured while retriving applicationId. Details' + ex.getMessage() + ex.getStackTraceString());
        }
        return applicationId;
    }
    
    public static boolean updateApplicationIdinOCARecord(ID ocaId, String applicationId) {
        Online_Credit_Application__c ocaRecord = [
            SELECT Id, Application_ID__c
            FROM Online_Credit_Application__c
            WHERE Id =: ocaId 
            LIMIT 1
        ];// 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
        // Adding Security Check to query causes the Tsys Failure for guest user profile
        // System.debug('updateApplicationIdinOCARecord ocaRecord' +ocaRecord);
        
        if (ocaRecord == null) {
            // System.debug('unexpected situation');
            return false;
        }
        
        try {
            
            if(String.isBlank(applicationid) || applicationId == null){
                ocaRecord.Application_ID__c = CALLOUT_FAILED;
                system.debug('application id1' +ocaRecord.Application_ID__c);
            }else{
                ocaRecord.Application_ID__c = applicationId;
                system.debug('application id2' +ocaRecord.Application_ID__c);
            }
            
            //  Checkmarx changes for US21805 -- START
            //    List<Online_Credit_Application__c> lstocaRecord = new List<Online_Credit_Application__c>{ ocaRecord };
            //    SObjectAccessDecision securityDecisionocaRecord = Security.stripInaccessible(AccessType.UPDATABLE, lstocaRecord);
            //     update securityDecisionocaRecord.getRecords();
            // //Confirm Before and After results are the same
            //  System.debug('Before Security Strip');
            //  System.debug(ocaRecord);
            //  System.debug('After Security Strip');
            //  System.debug(securityDecisionocaRecord.getRecords());
            //Checkmarx changes for US21805 -- END    
            update ocaRecord; // 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
            // Checkmarx changes causing error while adding coapp ( app id is not getting updated)
            return true;
        } catch (Exception ex) {
            System.debug('An error occured while saving applicationId. Details' + ex.getMessage() + ex.getStackTraceString());
        }
        return false;
    }
    
    public static Account getAccountByID(ID accID) {
        QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\'' + String.escapeSingleQuotes(accID) + '\'');
        List < Account > lstAccount = (List < Account > ) queryAccResult.ResultSet;
        return lstAccount[0];
    }
    
    public static Opportunity getOpportynityByID(ID oppID) {
        QueryEditor queryoppResult = new QueryEditor('Opportunity', 'where Id=\'' + String.escapeSingleQuotes(oppID) + '\'');
        List < Opportunity > lstOpp = (List < Opportunity > ) queryoppResult.ResultSet;
        opportunity opp = new opportunity();
        if (lstOpp.size()>0)
        {
            return lstOpp[0];
        }else{
            return opp;
        }
    }
    
    public static string getTestJSONResponse() {
        return '{\n' +
            '"transactionId": "",\n' +
            '"identifiers": {\n' +
            '                 "applicationId": "000001170"\n' +
            '               },\n' +
            '"application": {\n' +
            '                 "currentStatus": "PENDED",\n' +
            '                 "queue": "EDITERRO"\n' +
            '                }\n' +
            '}\n';
    }
    
    public static boolean isThisOCASubmitted(ID ocaID) {
        try {
            String ocastatus = [SELECT Status__c FROM Online_Credit_Application__c WHERE Id = :ocaID].Status__c; // WITH SECURITY_ENFORCED
            // Adding the Security Check in Query Requires permission for Guest User Profile   
            system.debug(ocastatus + ' ocastatus ');
            
            if (ocastatus == OCA_STATUS_SUBMITTED) {
                return true;
            }
        } catch (Exception e) {
            system.debug('Exception in isThisOCASubmitted: ' + e.getMessage());
        }
        // Return false if any error occurs or status is not submitted
        return false;
    }
    
    public static boolean isThisOCASubmitted(Online_Credit_Application__c oca) {
        return isThisOCASubmitted(oca.Id);
    }
    
    public static boolean isThisOCAOfCatCardType(ID ocaRecordTypeID) {
        ID catRecordTypeId = getSobjectsRecordtypeId(OCA_OBJECT_NAME, OCA_OBJECT_RECORDTYPE_CATCARD);
        return catRecordTypeId == ocaRecordTypeID;
    }
    public static boolean isThisOCAOfPaperAppCatCardType(ID ocaRecordTypeID) {
        ID paperAppCatRecordTypeId = getSobjectsRecordtypeId(OCA_OBJECT_NAME, OCA_OBJECT_RECORDTYPE_PaperAppCATCARD);
        return paperAppCatRecordTypeId == ocaRecordTypeID;
    }

    /**
     * @description Determines whether an OCA record should be treated as a Paper App
     *              for callout purposes. Returns true if:
     *                - Legacy "Paper App Cat Card" record type, OR
     *                - OCA Global record type with Application_Method__c = 'Paper'
     *                  and Status__c = 'Submitted'
     * @param ocaData The OCA record (must have RecordTypeId, Application_Method__c, Status__c populated)
     * @return Boolean true if this should follow the Paper App callout path
     */
    public static Boolean isPaperAppForCallouts(Online_Credit_Application__c ocaData) {
        // Legacy Paper App Cat Card record type
        if (isThisOCAOfPaperAppCatCardType(ocaData.RecordTypeId)) {
            return true;
        }
        // OCA Global record type with Paper method and Submitted status
        Map<Id, Schema.RecordTypeInfo> rtInfosById = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById();
        Schema.RecordTypeInfo rtInfo = rtInfosById.get(ocaData.RecordTypeId);
        String devName = (rtInfo != null) ? rtInfo.getDeveloperName() : '';
        return (devName == 'OCA_Global_Record_Type'
                && ocaData.Application_Method__c == 'Paper'
                && String.valueOf(ocaData.Status__c) == 'Submitted');
    }

    //Added by Ashwini to get dual Record Type
    public static boolean isThisOCAOfDualType(ID ocaRecordTypeID) {
        ID catRecordTypeId = getSobjectsRecordtypeId(OCA_OBJECT_NAME, OCA_OBJECT_RECORDTYPE_DUAL);
        return catRecordTypeId == ocaRecordTypeID;
    }
    
    //Added by Ashwini to get Retail Record Type
    public static boolean isThisOCAOfRetailType(ID ocaRecordTypeID) {
        ID catRecordTypeId = getSobjectsRecordtypeId(OCA_OBJECT_NAME, OCA_OBJECT_RECORDTYPE_Retail);
        return catRecordTypeId == ocaRecordTypeID;
    }
    
    // Added by Santoshi 12/21 to enable this method to check paper app as well.
    public static boolean isThisOCAOfCatCardType(Online_Credit_Application__c oca) {
        Boolean catRecordType = false;
        //return isThisOCAOfCatCardType(oca.RecordTypeId);
        system.debug('in 674'+oca.RecordTypeId);
        if(isThisOCAOfCatCardType (oca.RecordTypeId)|| isThisOCAOfPaperAppCatCardType(oca.RecordTypeId)){
            return true;
            
        }
        return catRecordType;
    }
    
    public static GC_CA_Web_SC_OCA_ReqWrapper.applicant getCompanyInformation(GC_CA_Web_SC_OCA_ReqWrapper reqWrapper, Online_Credit_Application__c ocaData, Online_Credit_Application_Owner__c owner) {
        
        //  System.debug(' inside getCompanyInformation ParametersOcaData' + ocaData);
        //   System.debug(' inside getCompanyInformation Parametersowner' + owner);
        reqWrapper.customerInformation = new list < GC_CA_Web_SC_OCA_ReqWrapper.customerInformation > ();
        GC_CA_Web_SC_OCA_ReqWrapper.customerInformation customerInformation = new GC_CA_Web_SC_OCA_ReqWrapper.customerInformation();
        customerInformation.account = new GC_CA_Web_SC_OCA_ReqWrapper.account();
        //customerInformation.account.owner = 'The Owner';
        
        GC_CA_Web_SC_OCA_ReqWrapper.applicant applicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        
        applicant.dateOfBirth = owner.Date_of_Birth__c;
        applicant.ssn = owner.Social_Security_Number__c;
        applicant.emailAddress = owner.Business_Email__c;
        applicant.nationality = owner.Nationality__c;
        if (applicant.name == null) {
            applicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
        }
        applicant.name.fullName = owner.Name;
        applicant.type = owner.Co_Applicant_Type__c;
        if (applicant.phoneNumber == null) {
            applicant.phoneNumber = new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();
        }
        applicant.phoneNumber.cell = owner.Contact__r.Phone;
        
        applicant.address = new list < GC_CA_Web_SC_OCA_ReqWrapper.Address > ();
        applicant.address.add(getBusinessAddress(ocaData, owner));
        applicant.address.add(getShippingAddress(ocaData, owner));
        
        return applicant;
    }
    
    private static Id createProspectAccount(Online_Credit_Application__c ocaRecord) {
        TA_Country__c taCountry = GC_Utility.getCountrySettings(); 
        String userCountryCode = GC_Utility.currentUser.Portal_Country__c;
        String countryCode = (ocaRecord.Account__r.Billing_Country_OCA__c != '' && ocaRecord.Account__r.Billing_Country_OCA__c != null) ? 
            ocaRecord.Account__r.Billing_Country_OCA__c : userCountryCode;
        Account acc = new Account();
        acc.Name = ocaRecord.Account__r.Name;
        acc.Cust_DBA__C = ocaRecord.Account__r.Cust_DBA__C;
        //User Story Start: 50312
        if(taCountry.Enable_Dealer_Account_Model__c == true){
            acc.Description = ocaRecord.Account__r.Description;
            acc.OCA_Industry__c = ocaRecord.Account__r.OCA_Industry__c;
            acc.Sub_CIC_Code__c = ocaRecord.Account__r.OCA_Industry__c != null ? ocaRecord.Account__r.Sub_CIC_Code__c : null; // Added mapping for Bug 80014
            acc.Cust_Business_Start_Date__c = ocaRecord.Account__r.Cust_Business_Start_Date__c;
            acc.Customer_Classification__c = ocaRecord.Account__r.Customer_Classification__c;
            acc.Account_AR_Address__c = ocaRecord.Account__r.Account_AR_Address__c;
            acc.SOURCE__c = userCountryCode + '_Prospect';
            acc.BillingStreet = ocaRecord.Account__r.BillingStreet;
            acc.BillingCity = ocaRecord.Account__r.BillingCity;
            acc.BillingState = ocaRecord.Account__r.BillingState;
            acc.BillingPostalCode = ocaRecord.Account__r.BillingPostalCode;
            acc.BillingCountry = ocaRecord.Account__r.BillingCountry;
            acc.ShippingStreet = ocaRecord.Account__r.ShippingStreet;
            acc.ShippingCity = ocaRecord.Account__r.ShippingCity;
            acc.ShippingState = ocaRecord.Account__r.ShippingState;
            acc.ShippingPostalCode = ocaRecord.Account__r.ShippingPostalCode;
            acc.ShippingCountry = ocaRecord.Account__r.ShippingCountry;
            // acc.BillingLatitude = ocaRecord.Account__r.BillingLatitude;
            //acc.BillingLongitude = ocaRecord.Account__r.BillingLongitude;
        } else {
            acc.BillingCountry = CountryCode; 
        }
        //User Story End: 50312
        acc.CurrencyIsoCode = ocaRecord.CurrencyIsoCode;
        acc.RecordTypeId = getSobjectsRecordtypeId('Account', ACCOUNT_OBJECT_RECORDTYPE);
        acc.Registry_ID__c = ocaRecord.Account__r.Registry_ID__c;
        acc.Account_Country__c = CountryCode;
        acc.ShippingCountry = CountryCode;
        acc.Billing_Country_OCA__c = CountryCode;
        acc.My_Account__c = true; //Aishwarya : Added as part of 85089
        insert acc;  // do not have access to siteguest user
        // No Checkmarx Changes here because  this was throwing error while creating user for the first time through MCF.
        //  system.debug('acc 1026'+acc);
        system.debug('Creating Prospect Account: '+ acc);
        
        return acc.id;
    }
    
    @TestVisible
    private static void createAccountContactRole(Id accountId) {
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        //   System.debug('CurrentUserInfo' + CurrentUserInfo.ContactID);
        AccountContactRole acr = new AccountContactRole(
            AccountId = accountId,
            ContactId = currentUserInfo.ContactId,
            Role = 'Influencer'
        );
        insert acr;
        // No checkmarx Change here as this method is not in used anywhere as per @Ashwini Khobragade
        //  System.debug('AccountContactRole' + acr);
    }
    
    
    private static void createAccountContactRelation(Id accountId) {
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        AccountContactRelation accContRel = new AccountContactRelation(
            AccountId = accountId,
            ContactId = currentUserInfo.ContactId
            //Role = 'Influencer' //role needs to confirm
        );
        // Checkmarx changes for US21805 -- START
        List<AccountContactRelation> lstaccContRel = new List<AccountContactRelation>{accContRel};
            SObjectAccessDecision securityDecisionaccContRel = Security.stripInaccessible(AccessType.CREATABLE, lstaccContRel);
        insert securityDecisionaccContRel.getRecords();
        //Confirm Before and After results are the same
        //  System.debug('Before Security Strip 839');
        //  System.debug(accContRel);
        //   System.debug('After Security Strip 841');
        //  System.debug(securityDecisionaccContRel.getRecords());
        // Checkmarx changes for US21805 -- END
        
        //insert accContRel;
        System.debug('AccountContactRelation' + accContRel);
    }
    
    public static list < String > getAccContactRelation(String ContactId) {
        GC_CA_DomainLayer.QueryEditor accountQueryResult = new GC_CA_DomainLayer.QueryEditor('AccountContactRelation', ' WHERE ContactId = \'' + String.escapeSingleQuotes(ContactId) + '\'');
        List < AccountContactRelation > accountContactRelList = (List < AccountContactRelation > ) accountQueryResult.ResultSet;
        List < String > accIds = new List < String > ();
        for (AccountContactRelation acr: accountContactRelList) {
            accIds.add(acr.AccountId);
        }
        return accIds;
    }
    
    //Error Case for Bridger Exception
    public static void logCalloutException(String endpointURL, String request, String errorMessage,
                                           String response, String errorType, Online_Credit_Application__c oca, GC_OCA_Callout_Mapping__mdt calloutMappingSetting) {
                                               try {
                                                   System.debug('In ');
                                                   
                                                   String QueueName = calloutMappingSetting.Error_Queue_Name__c;
                                                   Group caseQueue = getQueueId(QueueName); //
                                                   String functionalityName = calloutMappingSetting.Functionality_Name__c;
                                                   System.debug('endpointURL ' + endpointURL + 'request ' + request +'errorMessage: ' +errorMessage+'response: ' +response+'errorType: ' +errorType+'functionalityName: ' +functionalityName+'caseQueue.Id: ' +caseQueue.Id+'oca: ' +oca);
                                                   ErrorHandler errhandler = new ErrorHandler(endpointURL, request, errorMessage, response, errorType, functionalityName, true, oca, caseQueue.Id);
                                                   System.debug('errhandler 123' + errhandler + 'caseQueue.Id' + caseQueue.Id +'QueueName:' +QueueName);
                                                   string emailId = [select Id, email from Group where Type = 'Queue'
                                                                     AND NAME =: QueueName //WITH SECURITY_ENFORCED
                                                                    ].email;
                                                   //String Subject = CALLOUT_CASE_SUBJECT;
                                                   String Subject = calloutMappingSetting.CaseSubject__c;
                                                   string bodyStr = Subject + '<br/>' +
                                                       'Case Details: <br/>' +
                                                       'Description: ' + calloutMappingSetting.Functionality_Name__c + '<br/>' +
                                                       'Subject: ' + Subject + '<br/><br/>' +
                                                       'Error Message: ' + errorMessage;
                                                   
                                                   sendEmailToCaseOwner(emailId, Subject, bodyStr);
                                                   
                                               } catch(exception e) {
                                                   System.debug('e message '+e.getMessage());
                                                   System.debug('e line '+e.getLineNumber());
                                               }
                                           }
    
    //Error Case for Submit Application Fail
    public static void createSubmitAppFailErrorCase(Account acct, Online_Credit_Application__c oca, string errorMessage) {
        system.debug('oca  ' + oca);
        try {
            if (oca != null) {
                string errorClause = '';
                
                system.debug('In createSubmitAppFailErrorCase Method ');
                
                errorClause = SUBMIT_APP_ERROR_CASE_CREATION;
                list < CS_Error_Case_Creation__mdt > errorCase = [select Case_Queue__c, Case_Type__c, Country__c from CS_Error_Case_Creation__mdt where DeveloperName =: errorClause ];// For Security Review 60647
                
                system.debug('error case mdt  ' + errorCase);
                if (errorCase.size() > 0) {
                    system.debug('Creating Case ');
                    list < Group > queue = [select id from Group where name =: errorCase[0].Case_Queue__c and type = 'Queue']; //WITH SECURITY_ENFORCED];
                    Case newCase = new Case();
                    recordtype caseRT = [select Id from RecordType where DeveloperName = 'Origination'];// WITH SECURITY_ENFORCED];
                    newCase.OCA_Number__c = oca.Id;
                    newCase.OCA_Contact_Name__c = oca.Business_Contact__c;
                    newCase.AccountId = acct.Id;
                    newCase.Country__c = acct.account_country__c;
                    newCase.RecordtypeId = caseRT.Id;
                    newCase.Type = errorCase[0].Case_Type__c;
                    if (queue.size() > 0) {
                        newCase.OwnerId = queue[0].Id;
                    }
                    newCase.OCA_Error_Message__c = errorMessage;
                    
                    // Checkmarx changes for US21805 -- START
                    List<Case> lstCaseRecord = new List<Case>{newCase};
                        SObjectAccessDecision securityDecisioncaseRecord = Security.stripInaccessible(AccessType.CREATABLE, lstCaseRecord);
                    insert securityDecisioncaseRecord.getRecords();
                    //Confirm Before and After results are the same
                    //  System.debug('Before Security Strip 839');
                    //  System.debug(newCase);
                    //  System.debug('After Security Strip 841');
                    // System.debug(securityDecisioncaseRecord.getRecords());
                    // Checkmarx changes for US21805 -- END
                    //insert newCase;
                    // System.debug('newCase' + newCase.Id);
                    String subArea;
                    system.debug('Sending email');
                    //   System.debug('Select statement= select Id,email from Group where  Type  AND NAME =' + errorCase[0].Case_Queue__c);
                    string emailId = [select Id, email from Group where Type = 'Queue'
                                      AND NAME =: errorCase[0].Case_Queue__c //WITH SECURITY_ENFORCED
                                     ].email;
                    
                    system.debug(' emailId ' + emailId);
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    String[] toAddresses = new String[] {
                        emailId
                            };
                                mail.setToAddresses(toAddresses);
                    mail.setSubject(OCA_SUBMIT_APP_CASE_SUBJECT);
                    string body = OCA_SUBMIT_APP_CASE_SUBJECT + '<br/>' +
                        'Case Details: <br/>' +
                        'Case Type: ' + errorCase[0].Case_Type__c + '<br/>' +
                        //'Case Sub Type: ' + ((string.isEmpty(subArea)) ? '' : subArea) + '<br/>' +
                        'Subject: ' + '<br/><br/>' +
                        'Error Message: ' + errorMessage;
                    mail.setHtmlBody(body);
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
                        mail
                            });
                }
            }
        } catch (Exception e) {
            //   System.debug('Error ' + e.getMessage() + 'at line ' + e.getStackTraceString());
            throw e;
        }
        
        
    }
    
    public static List < GC_OCA_Callout_Mapping__mdt > getCallOutSetting(String Type, String callout) {
        // Type catcard
        //callout Bridger
        // Country GC_Utils get country
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        // String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        List < GC_OCA_Callout_Mapping__mdt > setting = new List < GC_OCA_Callout_Mapping__mdt > ();
        try {
            string whereClause = ' WHERE Country_Name__c = :CountryCode AND Inactive__c = false And Type__c =' + '\'' + String.escapeSingleQuotes(Type) + '\'' + ' And CallOut__c =' + '\'' + String.escapeSingleQuotes(callout) + '\''; //Added inactive field by navaneeth for configuring metadata 64482
            GC_CA_DomainLayer.QueryEditor settingsQuery = new GC_CA_DomainLayer.QueryEditor('GC_OCA_Callout_Mapping__mdt', whereClause);
            setting = (List < GC_OCA_Callout_Mapping__mdt > ) settingsQuery.ResultSet;
            //  system.debug('setting' + setting);
        } catch (Exception e) {
            //   System.debug('GC_OCA_Callout_Mapping__mdt failed ' + e);
        }
        return setting;
    }
    
    public static List < GC_OCA_Callout_Mapping__mdt > getCallOutSettingByScreenName(String Type, String CountryCode, String screenName) {
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        //String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        system.debug('COUNTRYCODE==' + CountryCode);
        system.debug('Type==' + Type);
        system.debug('screenName==' + screenName);
        List < GC_OCA_Callout_Mapping__mdt > setting = new List < GC_OCA_Callout_Mapping__mdt > ();
        try {
            string whereClause = ' WHERE Inactive__c = false AND Country_Name__c = ' + '\'' + String.escapeSingleQuotes(CountryCode) + '\'' + ' and Type__c =' + '\'' + String.escapeSingleQuotes(Type) + '\'' + ' and Screens_Custom_Metadata_Name__c =' + '\'' + screenName + '\''; //Added inactive field by navaneeth for configuring metadata 64482
            GC_CA_DomainLayer.QueryEditor settingsQuery = new GC_CA_DomainLayer.QueryEditor('GC_OCA_Callout_Mapping__mdt', whereClause);
            setting = (List < GC_OCA_Callout_Mapping__mdt > ) settingsQuery.ResultSet;
           // system.debug('whereClause' + whereClause);
           // system.debug('setting' + setting);
        } catch (Exception e) {
            //  System.debug('GC_OCA_Callout_Mapping__mdt failed ' + e);
        }
        return setting;
    }
    
    public static Group getQueueId(String queueName) {
        list < Group > queue = [select id from Group where name =: queueName ];// 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class
        if (!queue.isempty()) {
            return queue[0];
        }
        return null;
    }
    
    
    public static GC_OCA_Callout_Mapping__mdt getCalloutSettingById(String settingId) {
        //ocaID = String.escapeSingleQuotes(ocaID);
        GC_OCA_Callout_Mapping__mdt setting = new GC_OCA_Callout_Mapping__mdt();
        GC_CA_DomainLayer.QueryEditor settingQuery = new GC_CA_DomainLayer.QueryEditor('GC_OCA_Callout_Mapping__mdt', 'where Inactive__c = false AND id=\'' + String.escapeSingleQuotes(settingId) + '\''); //Added inactive field by navaneeth for configuring metadata 64482
        List < GC_OCA_Callout_Mapping__mdt > settingList = (List < GC_OCA_Callout_Mapping__mdt > ) settingQuery.ResultSet;
        if (!settingList.isempty()) {
            setting = settingList[0];
        }
        return setting;
    }
    
    public static void sendEmailToCaseOwner(String emailId, String Subject, String bodyStr) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        system.debug('emailId::' + emailId);
        system.debug('Subject::' + Subject);
        system.debug('bodyStr::' + emailId);
        
        try{
            String[] toAddresses = new String[] {emailId};
                
                mail.setToAddresses(toAddresses);
            mail.setSubject(Subject);
            string body = bodyStr;
            mail.setHtmlBody(body);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
            system.debug('Email sent successfully to ' + emailId);
            // Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            // system.debug('Email results' + results);
            // // Check the send result
            // if (results != null && results[0].isSuccess()) {
            //     system.debug('Email sent successfully to ' + emailId);
            // } else {
            //     system.debug('Failed to send email. Errors: ' + results[0].getErrors());
            // }
            
        }catch(exception e){
            system.debug('Error while sending mail:: '+e.getMessage()+' at line:: '+e.getStackTraceString());
        }
        
    }
    
    
    public static void invokeCreditCheckCallOuts(Online_Credit_Application__c ocaData,
                                                 List < GC_OCA_Callout_Mapping__mdt > settings, String currentComponent, List < Online_Credit_Application_Owner__c > ocaOwners) {
                                                     //Note for Screening logic : User story no.10222
                                                     // Boolean updateRequired = false;
                                                     
                                                     system.debug('invokeCreditCheckCallOuts');
                                                     Map < String, GC_OCA_Callout_Mapping__mdt > settingMap = new Map < String, GC_OCA_Callout_Mapping__mdt > ();
                                                     for (GC_OCA_Callout_Mapping__mdt singleSetting: settings) {
                                                         system.debug('singleSetting' + singleSetting);
                                                         settingMap.put(singleSetting.Callout__c, singleSetting);
                                                     }
                                                     
                                                     /* START 65064 */
                                                    //  TA_Country__c taCountry = GC_Utility.getCountrySettings();
                                                    //  if(taCountry.GC_OCA_Enable_SKYC_Call__c){
                                                    //     if((ocaData.Business_Type__c == 'Company') || (ocaData.Business_Type__c == 'Trust')){
                                                    //         String ocaId = ocaData.Id;
                                                    //         String ocaName = ocaData.Name;
                                                    //         String ownerId = ocaData.OwnerId;
                                                                
                                                    //         /* Making SKYC callout */   
                                                    //         GC_OCA_SKYC_SearchCreateWrapper.skycCalloutAsync(ocaId,ocaName,ownerId);
                                                    //  	} 
                                                    //  }
                                                     /* END 65064 */
                                                     
                                                     // System.debug('[#] ocaData <<< '+ocaData);
                                                     // System.debug('ocaDataScreeninf'+ocaData.Screening__c);
                                                     //  // Calls Bridger API
                                                     if(String.isBlank(ocaData.Screening__c) && (getOcaCalloutTrackerList(BRIDGER,ocaData.Id) == true)){
                                                         if (settingMap != null && settingMap.containsKey(BRIDGER)) {
                                                             GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(BRIDGER);
                                                             trackCalloutStart(BRIDGER, ocaData.Id,false);
                                                             //GC_OCA_GlobalCallout.sleep(60);
                                                             invokeBridgerAsync(ocaData.Id, calloutSetting.Id, currentComponent);
                                                             system.debug('calloutSetting' + calloutSetting);
                                                             
                                                         }
                                                     }
                                                     
                                                     
                                                     // if(String.isBlank(ocaData.Retail_Pay_History__c)){// We need one DW field where the value will be set from Integration.
                                                     // need add another if condition for Data Warehouse
                                                     System.debug('ocaDataRetail_Registry_ID__c'+ocaData.Retail_Registry_ID__c);
                                                     if(String.isBlank(ocaData.Retail_Registry_ID__c) && (getOcaCalloutTrackerList(DATA_WAREHOUSE,ocaData.Id) == true)){
                                                         if (settingMap != null && settingMap.containsKey(DATA_WAREHOUSE)) {
                                                             GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(DATA_WAREHOUSE);
                                                             trackCalloutStart(DATA_WAREHOUSE, ocaData.Id,false);
                                                             invokeDWAsync(ocaData.Id, calloutSetting.Id, currentComponent); // add a new method
                                                             system.debug('calloutSetting DW' + calloutSetting);
                                                         }
                                                     }
                                                     
                                                     // added by ankita
                                                     system.debug('settingMap A ' + settingMap);
                                                     if (settingMap != null && settingMap.containsKey(ID_Check_Complete)){ //id check complete start
                                                         // Id Check Complete callout
                                                         for(Online_Credit_Application_Owner__c owners:ocaOwners){  
                                                             system.debug('owners  ' + owners);
                                                             if(String.isBlank(owners.ID_Check_Complete__c) && (owners.Is_Primary__c == true) && (getOcaCalloutTrackerList(ID_Check_Complete,ocaData.Id) == true)){
                                                                 system.debug('owners.ID_Check_Complete__c  ' + owners.ID_Check_Complete__c);
                                                                 if (settingMap != null && settingMap.containsKey(ID_Check_Complete)) {
                                                                     system.debug('settingMap  ' + settingMap);
                                                                     GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(ID_Check_Complete);
                                                                     if(!isThisOCAOfPaperAppCatCardType(ocaData.RecordTypeId)){ // Added this to prevent create record in tracker for paper app.
                                                                         trackCalloutStart(ID_Check_Complete, ocaData.Id,false);
                                                                     }
                                                                     system.debug('calloutSetting A ' + calloutSetting);
                                                                     invokeIdAsync(ocaData.Id, calloutSetting.Id, currentComponent); // add a new method
                                                                     system.debug('calloutSettingALESSA ' + calloutSetting);                
                                                                 }
                                                             }
                                                         }
                                                     } 
                                                     
                                                     // Added by Rohit for ClearID
                                                     system.debug('outside ClearIdCallout'+getOcaCalloutTrackerList(CLEARID,ocaData.Id));
                                                     system.debug('clearidcallout' +ocaData.ID_Check_Complete__c);
                                                     if((String.isBlank(ocaData.ID_Check_Complete__c)) && (getOcaCalloutTrackerList(CLEARID,ocaData.Id) == true)){
                                                         system.debug('ClearIdCallout '+ocaData.ID_Check_Complete__c);
                                                         if (settingMap != null && settingMap.containsKey(CLEARID)) {
                                                             system.debug('before ClearIdCallout');
                                                             GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(CLEARID);
                                                             trackCalloutStart(CLEARID, ocaData.Id,false);
                                                             
                                                             clearIdAsync(ocaData.Id, calloutSetting.Id, currentComponent);
                                                             system.debug('after  ClearIdCallout'); // add a new method
                                                         }
                                                     }
                                                     
                                                     //Added by Ashwini for CA ESC business search callout
                                                     
                                                     //  system.debug('CA ESC id check' +ocaData.ID_Check_Complete__c);
                                                     if((String.isBlank(ocaData.ID_Check_Complete__c)) && (getOcaCalloutTrackerList(ESC,ocaData.Id) == true)){
                                                         // system.debug('ESC id check  '+ocaData.ID_Check_Complete__c);
                                                         if (settingMap != null && settingMap.containsKey(ESC)) {
                                                             GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(ESC);
                                                             trackCalloutStart(ESC, ocaData.Id,false);
                                                             caESCAsync(ocaData.Id, calloutSetting.Id, currentComponent);
                                                         }
                                                     }        
                                                     
                                                     
                                                     
                                                 }
    
    
    public static void invokeCreditCheckCallOuts(Online_Credit_Application__c ocaData, List < GC_OCA_Callout_Mapping__mdt > settings, String currentComponent, boolean fromtrigger) {
        //Note for Screening logic : User story no.10222
        //   removeCalloutValue('oca data;test data','test data','a2b0R00000194QVQAY');
        // System.debug('ocaData'+ocaData);
        system.debug('In invokeCreditCheckCallOuts');
        Map < String, GC_OCA_Callout_Mapping__mdt > settingMap = new Map < String, GC_OCA_Callout_Mapping__mdt > ();
        //  system.debug('settingMap' + settingMap);
        for (GC_OCA_Callout_Mapping__mdt singleSetting: settings) {
            // system.debug('singleSetting' + singleSetting);
            settingMap.put(singleSetting.Callout__c, singleSetting);
            settingMap.put(singleSetting.Screens_Custom_Metadata_Name__c, singleSetting);
            // system.debug('settingMap1' + settingMap);
        }
        
        
        // if(!String.isBlank(ocaData.Screening__c)){
        Online_Credit_Application__c ocaRecord = new Online_Credit_Application__c(Id=ocaData.Id);
        system.debug('screening field value 1111' +ocaData.Screening__c);
        if(fromtrigger && !String.isBlank(ocaData.Screening__c) || (fromtrigger == false && String.isBlank(ocaData.Screening__c))){
            //{ // check in system.debug
            if((ocaData.Is_Contact_fields_Changed__c != null && ocaData.Is_Contact_fields_Changed__c) ||
               (ocaData.Is_OCA_fields_Changed__c != null && ocaData.Is_OCA_fields_Changed__c) ||
               (ocaData.Is_RelatedPartyFieldsChanged__c != null && ocaData.Is_RelatedPartyFieldsChanged__c) ||
               // (ocaData.Is_Co_applicant_Changed__c != null && ocaData.Is_Co_applicant_Changed__c)  ||
               (ocaData.Is_Account_fields_Changed__c != null && ocaData.Is_Account_fields_Changed__c)) {
                   if (settingMap != null && settingMap.containsKey(BRIDGER)) {
                       trackCalloutStart(BRIDGER, ocaRecord.Id,fromtrigger);
                       GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(BRIDGER);
                       currentComponent = calloutSetting.Screens_Custom_Metadata_Name__c;
                       system.debug('before invokeBridgerAsync');
                       invokeBridgerAsync(ocaData.Id, calloutSetting.Id, currentComponent);
                       system.debug('calloutSetting' + calloutSetting);
                       
                   }
               }
        }
        system.debug('oca Retail_Registry_ID__c-- '+settingMap);
        if(fromtrigger && !String.isBlank(ocaData.Retail_Registry_ID__c) || (fromtrigger == false && String.isBlank(ocaData.Retail_Registry_ID__c))){
            //{ // check in system.debug
            system.debug('From Trigger ');
            if((ocaData.Is_Account_fields_Changed__c != null && ocaData.Is_Account_fields_Changed__c) ||
               (ocaData.Is_OCA_fields_Changed__c != null && ocaData.Is_OCA_fields_Changed__c) ) {
                   if (settingMap != null && settingMap.containsKey(DATA_WAREHOUSE)) {
                       trackCalloutStart(DATA_WAREHOUSE, ocaRecord.Id,fromtrigger);
                       GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(DATA_WAREHOUSE);
                       currentComponent = calloutSetting.Screens_Custom_Metadata_Name__c;
                       invokeDWAsync(ocaData.Id, calloutSetting.Id, currentComponent); // add a new method
                       system.debug('calloutSetting DW' + calloutSetting);
                   }
               }
        }
        //how to handle ocaRelated party  here
        List < Online_Credit_Application_Owner__c > ocaOwners = [Select ID,ID_Check_Complete__c,Online_Credit_Application__c,Is_Primary__c From Online_Credit_Application_Owner__c where Online_Credit_Application__c =:ocaData.Id AND Is_Primary__c = True  WITH SECURITY_ENFORCED LIMIT 1];
        system.debug('ocaOwners '+ocaOwners);
        if(!ocaOwners.isEmpty()){
            if(fromtrigger && !String.isBlank(ocaOwners[0].ID_Check_Complete__c) || (fromtrigger == false && String.isBlank(ocaOwners[0].ID_Check_Complete__c))){
                //{ // check in system.debug
                system.debug('From Trigger '+ocaData.recordtypeId);
                if(!isThisOCAOfPaperAppCatCardType(ocaData.recordtypeId)){
                    if((ocaData.Is_Contact_fields_Changed__c != null && ocaData.Is_Contact_fields_Changed__c) ||
                       (ocaData.Is_RelatedPartyFieldsChanged__c != null && ocaData.Is_RelatedPartyFieldsChanged__c)) {
                           if (settingMap != null && settingMap.containsKey(ID_Check_Complete)) {
                               GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(ID_Check_Complete);
                               currentComponent = calloutSetting.Screens_Custom_Metadata_Name__c;
                               if(!isThisOCAOfPaperAppCatCardType(ocaData.RecordTypeId)){   // Added this to prevent create record in tracker for paper app.
                                   
                                   trackCalloutStart(ID_Check_Complete, ocaRecord.Id,fromtrigger);
                               }
                               invokeIdAsync(ocaData.Id, calloutSetting.Id, currentComponent); // add a new method
                               system.debug('calloutSettingALESSA ' + calloutSetting);
                               
                           }
                       }
                }
            }
            
        }
        if(fromtrigger && !String.isBlank(ocaData.ID_Check_Complete__c) || (fromtrigger == false && String.isBlank(ocaData.ID_Check_Complete__c))){
            if(isThisOCAOfPaperAppCatCardType(ocaData.recordtypeId)){
            if (settingMap != null && settingMap.containsKey(CLEARID)) {
                system.debug('ClearId from trigger');
                if((ocaData.Is_Account_fields_Changed__c != null && ocaData.Is_Account_fields_Changed__c) ){ // Business Id check call out Only for Account name and address changes
                    GC_OCA_Callout_Mapping__mdt calloutSetting = settingMap.get(CLEARID);
                    trackCalloutStart(CLEARID, ocaRecord.Id,fromtrigger);
                    currentComponent = calloutSetting.Screens_Custom_Metadata_Name__c;
                    system.debug(' in trigger ClearId setting' + calloutSetting);
                    clearIdAsync(ocaData.Id, calloutSetting.Id, currentComponent); // add a new method
                }
            }
        }   
    } 
    }
    @future(callout = true)
    public static void invokeBridgerAsync(String ocaId, String bridgerSetttingId, String currentComponent) {  //boolean fromtrigger) {
        // ocaData is declared outside the try block to ensure it remains accessible in the catch block - 69209 story
        Online_Credit_Application__c ocaData;
        // Added try-catch block to catch and handle any failures for Bridger callout - 69209 story
        try{
            system.debug('invokeBridgerAsync');
            ocaData = getOcaApplicationWithRelations(ocaId);// Added by Santoshi to query field including relationship fields.
            system.debug('invokeBridgerAsync ocaData'+ocaData);
            GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\'order by Is_Primary__c DESC' , ocaOwnerRelationshipField , true);
            List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
            // add logic to retrieve settting based on id
            GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(bridgerSetttingId);
            system.debug('Bridger setting' + setting);
            // system.debug('ID_Check_Complete__c 1329' + ocaOwners[0].ID_Check_Complete__c);
            GC_OCA_GlobalCallout.invokeBridger(ocaData, setting, currentComponent, ocaOwners);
        }catch (Exception ex) {
            System.debug('Exception in invokeBridgerAsync: ' + ex.getMessage());
            if (ocaData != null) {
                trackCalloutComplete(BRIDGER, ocaData.Id);
            }
            
        }
    }
    
    @future(callout = true)
    public static void invokeDWAsync(String ocaId, String DWSetttingId, String currentComponent) {
        Online_Credit_Application__c ocaData = getOcaApplicationWithRelations(ocaId);
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' order by Is_Primary__c DESC ', ocaOwnerRelationshipField, true);
        List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
        GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(DWSetttingId);
        system.debug('DW setting' + setting);
        GC_OCA_GlobalCallout.invokegetPayHistory(ocaData, setting, currentComponent, ocaOwners);
        
    }
    
    //added by ankita 
    @future(callout = true)
    public static void invokeIdAsync(String ocaId, String SetttingId, String currentComponent) {
        // ocaData is declared outside the try block to ensure it remains accessible in the catch block -69209 story 
        Online_Credit_Application__c ocaData;
        // Added try-catch block to catch and handle any failures for IdCheck callout - 69209 story
        try{
            ocaData = getOcaApplicationWithRelations(ocaId);// Added by Santoshi to query field including relationship fields.
            system.debug('ocaData id check complete   ' + ocaData);
            // Added this to prevent callout for paper app.
            if(isThisOCAOfPaperAppCatCardType(ocaData.recordtypeId)){
                return;
            } 
            GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' AND Is_Primary__c = true order by Is_Primary__c DESC', ocaOwnerRelationshipField, true);
            system.debug('ownerQueryResult    ' + ownerQueryResult);
            List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
            system.debug('ocaOwners    ' + ocaOwners);
            // add logic to retrieve settting based on id
            GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(SetttingId);
            system.debug('settingALESSA' + setting);
            // added by Rohit
            User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
            if(setting.Country_Name__c != null && currentUserInfo.Portal_Country__c == setting.Country_Name__c)
            {
                GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification(ocaData, setting, currentComponent, ocaOwners);
            } 
        }catch (Exception ex) {
            System.debug('Exception in invokeIdAsync: ' + ex.getMessage());
            if (ocaData != null) {
                trackCalloutComplete(ID_Check_Complete, ocaData.Id);
            }
            
        }
        
    }
    // added for Business Verification api call story of financing page US:72716 Start 
    @future(callout = true)
    public static void invokeBusinessVerificationAsync(Id ocaId, Id ownerId,Id SetttingId, String currentComponent) {
        // ocaData is declared outside the try block to ensure it remains accessible in the catch block -69209 story 
        Online_Credit_Application__c ocaData;
        try{
            ocaData = getOcaApplicationWithRelations(ocaId);
            if(ownerId != null)
            {
                GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor(
                    'Online_Credit_Application_Owner__c',
                    ' WHERE Id = \'' + String.escapeSingleQuotes(ownerId) + '\'',
                    ocaOwnerRelationshipField,
                    true
                );
                
           // system.debug('ownerQueryResult    ' + ownerQueryResult);
            
            List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
            GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(SetttingId);
            //system.debug('settingALESSA' + setting);
            
            String currentUserInfo = GC_Utility.currentUserCountry;
            if(setting.Country_Name__c != null && currentUserInfo == setting.Country_Name__c) {
             GC_OCA_GlobalCallout.invokeBusinessVerification(ocaData,ocaOwners, setting, currentComponent);
            }
        }
            else
            {
                List < Online_Credit_Application_Owner__c > ocaOwners =   new List<Online_Credit_Application_Owner__c>();
                GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(SetttingId);
                //system.debug('settingALESSA' + setting);
                //system.debug('ownerQueryResult    ' + ocaOwners);
                String currentUserInfo = GC_Utility.currentUserCountry;
                if(setting.Country_Name__c != null && currentUserInfo == setting.Country_Name__c) {
                 GC_OCA_GlobalCallout.invokeBusinessVerification(ocaData,ocaOwners, setting, currentComponent);
            }
        }
    }catch (Exception ex) {
            System.debug('Exception in invokeIdAsync: ' + ex.getMessage());
            if (ocaData != null && currentComponent != 'GC_OCA_EQF_CoappBusiness_Verification') {
                trackCalloutComplete(Business_KYB_Verification_Complete, ocaData.Id);
            }
        }
    }
 /*
 // added by Navneeth  
    //@future(callout = true)
    	public static void invokeDITKountVerificationAsync(Id ocaId, Id SetttingId, String currentComponent, String sessionId, Boolean skipCallhistorytracker, String OwnerEmail, String ownerDob, String ownerSsn, String ownerFirstname, String ownerLastname, String ownermailingCountry, String ownermailingStreet, String ownermailingCity, String ownermailingState, String ownermailingPostal) {
        	Online_Credit_Application__c ocaData;
            try{
           // Set<String> unsupportedBusinessTypes = new Set<String> {'Municipality (Government-Local)','Tribal Government or Instrumentality','Trust or Foundation','Publicly Traded Company','Joint Venture','ESOP Corporation (Employee Stock Ownership Plan)'};
            ocaData = getOcaApplicationWithRelations(ocaId);
            if(isThisOCAOfCatCardType(ocaData.RecordTypeId) || isThisOCAOfDualType(ocaData.RecordTypeId) || isThisOCAOfRetailType(ocaData.RecordTypeId)){
                //if(!unsupportedBusinessTypes.contains(ocaData.Business_Type__c) && (isThisOCAOfCatCardType(ocaData.RecordTypeId) || isThisOCAOfDualType(ocaData.RecordTypeId) || isThisOCAOfRetailType(ocaData.RecordTypeId))){  
                GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' order by Is_Primary__c DESC', ocaOwnerRelationshipField, true);
                List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
    
                GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(SetttingId);
    
                //User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
                  String currentUserInfo = GC_Utility.currentUserCountry;
                if(setting.Country_Name__c != null && currentUserInfo == setting.Country_Name__c) {
                    List < Online_Credit_Application_Owner__c > FinalOwnerlist = new List < Online_Credit_Application_Owner__c >();
                    for(Online_Credit_Application_Owner__c Ownerobj: ocaOwners){
                        if(Ownerobj.Is_Primary__c && !skipCallhistorytracker){
                            FinalOwnerlist.add(Ownerobj);
                        } else if(!Ownerobj.Is_Primary__c && skipCallhistorytracker && Ownerobj.Business_Email__c == OwnerEmail) {
                            FinalOwnerlist.add(Ownerobj);
                        }
                    }
                    GC_OCA_GlobalCallout.invokeDITKountVerificationCallout(ocaData, setting, currentComponent, FinalOwnerlist, sessionId,skipCallhistorytracker, ownerDob, ownerSsn,ownerFirstname, ownerLastname, ownermailingCountry, ownermailingStreet, ownermailingCity, ownermailingState, ownermailingPostal);
                }
            }
        }catch (Exception ex) {
            System.debug('Exception in invokeIdAsync: ' + ex.getMessage());
            if (ocaData != null && !skipCallhistorytracker) {
                trackCalloutComplete(DIT_Kount_User_Verification_Complete, ocaData.Id);
            }
        }
    } */
    // Aishwarya: added for document Verification api call story of financing page US:65046 START
    //@future(callout = true)
    public static Boolean invokeDocVerificationAsync( Id ocaId, Id settingId, Id ownerId,String referenceTransactionId, Boolean isPrimary) {
        Online_Credit_Application__c ocaData;
          Boolean isCalloutSuccessful = false;
        try {
            // Fetch OCA data including related fields
            ocaData = getOcaApplicationWithRelations(ocaId);
    
            // Fetch related party owner
            Online_Credit_Application_Owner__c owner = [
                SELECT Id, IDV_Mobile_Number__c, IDV_Mobile_Number_Country_Code__c, Is_Primary__c,ID_Check_Complete__c,Track_Maximum_Number_of_Attempts__c
                FROM Online_Credit_Application_Owner__c
                WHERE Id = :ownerId
                LIMIT 1
            ]; // WITH USER_MODE will not be feasible when we call this for coapplicant
   
            GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(settingId);
    
            String countryCode = GC_Utility.currentUserCountry;
    
            if (setting.Country_Name__c != null && countryCode == setting.Country_Name__c) {
                 isCalloutSuccessful  = GC_OCA_GlobalCallout.invokeDocVerification(
                    ocaData, setting, owner, referenceTransactionId, isPrimary
                );
            }
    
        } catch (Exception ex) {
           // System.debug('Exception in invokeDocVerificationAsync: ' + ex.getMessage());
              // if(isPrimary){
               //    trackCalloutComplete(Doc_Verification_Complete, ocaData != null ? ocaData.Id : null);
               //}        
        }
           //System.debug('isCalloutSuccessful 166:' + isCalloutSuccessful );
          return isCalloutSuccessful ;
    }

   // @future(callout = true)
    public static Map<String, String> invokeDocVerificationStatusAsync(
        Id ocaId, Id settingId, Id ownerId, String referenceTransactionId,Boolean isPrimary ) {
        Online_Credit_Application__c ocaData; 
         Map<String, String> result = new Map<String, String>(); 
        try {
            // Fetch OCA data
            ocaData = getOcaApplicationWithRelations(ocaId);
    
            // Fetch the specific owner record
            Online_Credit_Application_Owner__c ocaOwner = [
                SELECT Id, IDV_Mobile_Number__c, IDV_Mobile_Number_Country_Code__c, is_Primary__c,ID_Check_Complete__c,
                Document_Verification_Trust_Status__c,Driver_s_License_First_Name__c,Driver_s_License_Last_Name__c,
                Document_State_of_issuance__c,Date_of_Birth__c,Document_number__c,Document_Address__c,Legal_Name__c,
                Document_Issuance_Date__c,Document_Expiration_Date__c,Track_Maximum_Number_of_Attempts__c
                FROM Online_Credit_Application_Owner__c
                WHERE Id = :ownerId
                LIMIT 1
            ];// WITH USER_MODE will not be feasible when we call this for coapplicant

            GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(settingId);
    
            // Match on user country
            String countryCode = GC_Utility.currentUserCountry;
            if (setting.Country_Name__c != null && countryCode == setting.Country_Name__c) {
              result = GC_OCA_GlobalCallout.invokeDocVerificationStatus(
                    ocaData,setting, ocaOwner,referenceTransactionId, isPrimary );
            }
    
        } catch (Exception ex) {
          //  System.debug('Exception in invokeDocVerificationStatusAsync: ' + ex.getMessage());
            // if (ocaData != null) {
              //   if(isPrimary){
                  //   trackCalloutComplete(Doc_Verification_Status_Complete, ocaData.Id);
                 //}
                
            // }
        }
        return result;
     }

	// Aishwarya: added for document Verification api call story of financing page US:65046 END
    
    // Added by Rohit
    @future(callout = true)
    public static void clearIdAsync(String ocaId, String clearSetttingId, String currentComponent) {
        system.debug('in api ClearId setting');
        Online_Credit_Application__c ocaData = getOcaApplicationWithRelations(ocaId);// Added by Santoshi to query field including relationship fields.
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' order by Is_Primary__c DESC', ocaOwnerRelationshipField, true);
        List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
        // add logic to retrieve settting based on id
        GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(clearSetttingId);
        system.debug('ClearId setting' + setting);    
        
        if(setting.Inactive__c == false) { //Added inactive field by navaneeth for configuring metadata 64482
            if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
                String delayTime = GC_OCA_Callout_Static_Value__mdt.getInstance('Callout_Delay_Time_ClearID').Attribute_Value__c;
                system.debug('Before time clearId'+datetime.Now().getTime());
                AdminUtility.wait(Integer.valueOf(delayTime));
                system.debug('after time ClearId'+datetime.Now().getTime());
                 GC_OCA_GlobalCallout.invokeClearIdBusinessVerification(ocaData, setting, currentComponent, ocaOwners);
            }
           
        }
        
    }   
    
    // Added by ashwini for ESC business call
    @future(callout = true)
    public static void caESCAsync(String ocaId, String ESCSetttingId, String currentComponent) {
        //   system.debug('in api ESC setting');
        //   system.debug('11 ESC calloutSetting' + ocaId + ' ' + ESCSetttingId + ' '+currentComponent );
        Online_Credit_Application__c ocaData = getOcaApplicationWithRelations(ocaId);// Added by Santoshi to query field including relationship fields.
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' order by Is_Primary__c DESC', ocaOwnerRelationshipField, true);
        List < Online_Credit_Application_Owner__c > ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
        GC_OCA_Callout_Mapping__mdt setting = getCalloutSettingById(ESCSetttingId);
        String delayTime = GC_OCA_Callout_Static_Value__mdt.getInstance('Callout_Delay_Time_ESC').Attribute_Value__c;
        
        system.debug('ESC setting' + setting); 
        system.debug('Before time ESC'+datetime.Now().getTime());
        AdminUtility.wait(Integer.valueOf(delayTime));
        system.debug('After time ESC'+datetime.Now().getTime());
        GC_OCA_GlobalCallout.invokeCAESCBusinessSearch(ocaData, setting, currentComponent, ocaOwners);
    } 
    
    // Added by Rohit
    public static list<Online_Credit_Application__c> getOCADatabaseUpdate(String ocaId){
        list<Online_Credit_Application__c> result = new list<Online_Credit_Application__c>();
        try{
            result  = [Select Id,Screening__c,(Select Id, Screening__c,ID_Check_Complete__c,Clear_ID_eID_Number__c from Online_Credit_Application_Owners__r), 
                       Active_Retail_Contract_Status__c, Retail_Pay_History__c,Screening_Primary_Contact__c,Retail_Account_Number__c, SoS_Status__c,Callouts_Completed__c,
                       Retail_Registry_ID__c, Is_OCA_fields_Changed__c,Status__c, Pay_History_Passed_Due__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Account__r.Registry_ID__c,Account__r.RecordType.Name
                       from Online_Credit_Application__c  
                       Where Id=:ocaId  WITH SECURITY_ENFORCED
                       order by Screening__c desc];
            system.debug('result' + result);
        }catch (Exception e){
            system.debug(e.getMessage());
        }
        return result;
    }
    
    // Method to query to get Screening or any newly created database fields for OCA and ocaOwners. Pass ocaData.Id
    public static Online_Credit_Application__c updateOCABackendValues(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> ocaOwners){
        List < Online_Credit_Application__c> ocaResult= getOCADatabaseUpdate(ocaData.Id);
        system.debug('ocaResult '+ ocaResult);
        system.debug(' before ocaResult[0].Screening__c '+ ocaResult[0].Screening__c);
        system.debug(' before ocaResult[0].Screening__c '+ ocaResult[0].Active_Retail_Contract_Status__c);
        system.debug(' before ocaResult[0].Screening__c '+ ocaResult[0].Retail_Account_Number__c);
        system.debug(' before ocaResult[0].Screening__c '+ ocaResult[0].Pay_History_Passed_Due__c);
        system.debug(' before ocaResult[0].Screening__c '+ ocaResult[0].Retail_Pay_History__c); 
        if(ocaResult != null && !ocaResult.isEmpty() ){
            if(!String.isBlank(ocaData.Screening__c)){
                ocaData.Screening__c= ocaResult[0].Screening__c;
            }
            
            if(!String.isBlank(ocaData.Retail_Pay_History__c)){
                ocaData.Retail_Pay_History__c= ocaResult[0].Retail_Pay_History__c;
            }
            if(!String.isBlank(ocaData.Active_Retail_Contract_Status__c)){
                ocaData.Active_Retail_Contract_Status__c= ocaResult[0].Active_Retail_Contract_Status__c;
            }
            if(!String.isBlank(ocaData.Retail_Account_Number__c)){
                ocaData.Retail_Account_Number__c= ocaResult[0].Retail_Account_Number__c;
            }
            if(!String.isBlank(ocaData.Retail_Registry_ID__c)){
                ocaData.Retail_Registry_ID__c= ocaResult[0].Retail_Registry_ID__c;
            } 
            if(!String.isBlank(ocaData.Pay_History_Passed_Due__c)){
                ocaData.Pay_History_Passed_Due__c= ocaResult[0].Pay_History_Passed_Due__c;
            } 
            if(!String.isBlank(ocaData.Clear_ID_eID_Number__c)){
                ocaData.Clear_ID_eID_Number__c= ocaResult[0].Clear_ID_eID_Number__c;
            } 
            if(!String.isBlank(ocaData.ID_Check_Complete__c)){
                ocaData.ID_Check_Complete__c= ocaResult[0].ID_Check_Complete__c;
            } 
            if(!String.isBlank(ocaData.Status__c)){
                ocaData.Status__c= ocaResult[0].Status__c;
            } 
            //added by ankita  
            if(!String.isBlank(ocaData.Screening_Primary_Contact__c)){
                ocaData.Screening_Primary_Contact__c= ocaResult[0].Screening_Primary_Contact__c;
            }
            ocaData.Is_OCA_fields_Changed__c = ocaResult[0].Is_OCA_fields_Changed__c;
            system.debug('Is_OCA_fields_Changed__c' +ocaResult[0].Is_OCA_fields_Changed__c);
            Map<Id,Online_Credit_Application_Owner__c> ocaOwnerResultMap = 
                new Map<Id,Online_Credit_Application_Owner__c> (ocaResult[0].Online_Credit_Application_Owners__r);
            system.debug('ocaocaOwnerResultResult '+ ocaOwnerResultMap); 
            if(ocaOwnerResultMap != null && ! ocaOwnerResultMap.isempty() && ocaOwners != null){
                //ocaOwners.Screening__c= ocaOwnerResult.Screening__c;
                for(Online_Credit_Application_Owner__c ownerRec :ocaOwners ){
                    if(ocaOwnerResultMap.containsKey(ownerRec.Id)) {
                        if(!String.isBlank(ocaOwnerResultMap.get(ownerRec.Id).Screening__c)) {
                            ownerRec.Screening__c = ocaOwnerResultMap.get(ownerRec.Id).Screening__c;
                        }
                        if(!String.isBlank(ocaOwnerResultMap.get(ownerRec.Id).ID_Check_Complete__c)) {
                            ownerRec.ID_Check_Complete__c = ocaOwnerResultMap.get(ownerRec.Id).ID_Check_Complete__c;
                        }
                        if(!String.isBlank(ocaOwnerResultMap.get(ownerRec.Id).Clear_ID_eID_Number__c)) {
                            ownerRec.Clear_ID_eID_Number__c = ocaOwnerResultMap.get(ownerRec.Id).Clear_ID_eID_Number__c;
                        }
                        
                    }
                    
                }
                
            } 
            system.debug(' after ocaResult[0].Screening__c '+ ocaResult[0].Screening__c);
            system.debug(' after ocaResult[0].Screening__c '+ ocaResult[0].Active_Retail_Contract_Status__c);
            system.debug(' after ocaResult[0].Screening__c '+ ocaResult[0].Retail_Account_Number__c);
            system.debug(' after ocaResult[0].Screening__c '+ ocaResult[0].Pay_History_Passed_Due__c);
            system.debug(' after ocaResult[0].Screening__c '+ ocaResult[0].Retail_Pay_History__c); 
        }   
        return ocaData;
    }
    
    // Added by Rohit to retrieve the country name from locale.
    public static String getLanguageLocale(String ocaLocale) {
        system.debug('ocaLocale -1' +ocaLocale);
        String languageCode = '';
        if (!String.isblank(ocaLocale) && ocaLocale.contains('_')) {
            String[] locale1 = ocaLocale.split('_'); 
            languageCode = locale1[1].toUpperCase();
            system.debug('languageCode -1' +languageCode);
        }
        return languageCode;
    }
    
    public static OCA_Call_History_Tracker__c trackCalloutStart (String valueToBeAdded, String ocaId, Boolean recordEdited){
        OCA_Call_History_Tracker__c tracker = new OCA_Call_History_Tracker__c();
        tracker.Online_Credit_Application__c = ocaId;
        tracker.Callout_Name__c = valueToBeAdded;
        tracker.Edit_Mode__c = recordEdited;
        valueToBeAdded = valueToBeAdded.ReplaceAll(';','');
        system.debug('valuetobeadded -1' +valueToBeAdded);
        // Checkmarx changes for US21805 -- START
        List<OCA_Call_History_Tracker__c> lsttrackerRecord = new List<OCA_Call_History_Tracker__c>{tracker};
        //     SObjectAccessDecision securityDecisiontrackerRecord = Security.stripInaccessible(AccessType.CREATABLE, lsttrackerRecord);
        // insert securityDecisiontrackerRecord.getRecords();
        Database.insert(lsttrackerRecord, false, System.AccessLevel.SYSTEM_MODE);
        //Confirm Before and After results are the same
        // System.debug('Before Security Strip 839');
        // System.debug(tracker);
        // System.debug('After Security Strip 841');
        // System.debug(securityDecisiontrackerRecord.getRecords());
        // Checkmarx changes for US21805 -- END
        // insert tracker;
        
        return tracker;
        
    }
    
    public static void trackCalloutComplete (String valueToBeAdded, String ocaId){
        List<OCA_Call_History_Tracker__c> tracker = new List<OCA_Call_History_Tracker__c> ([Select Id,Status__c From OCA_Call_History_Tracker__c where Callout_Name__c = :valueToBeAdded and Status__c = 'Started' 
                                                                                            and Online_Credit_Application__c = :ocaId WITH SYSTEM_MODE order by lastmodifieddate desc]);
        if(!tracker.isEmpty()){
            OCA_Call_History_Tracker__c trackRec = tracker[0];
            trackRec.Status__c = 'Completed';
            system.debug('trackreacord' +trackRec);
            //Checkmarx changes for US21805 -- START
            List<OCA_Call_History_Tracker__c> lsttrackRec = new List<OCA_Call_History_Tracker__c>{ trackRec };
            //     SObjectAccessDecision securityDecisiontrackRec = Security.stripInaccessible(AccessType.UPDATABLE, lsttrackRec);
            // update securityDecisiontrackRec.getRecords();
            Database.update(lsttrackRec, false, System.AccessLevel.SYSTEM_MODE);
            // Confirm Before and After results are the same
            //  System.debug('Before Security Strip');
            //  System.debug(trackRec);
            //  System.debug('After Security Strip');
            //  System.debug(securityDecisiontrackRec.getRecords());
            //  Checkmarx changes for US21805 -- END    
            //  update trackRec;
            
        }
        
        
        //  return tracker;
        
    }
    
    public static String addCalloutValue (String currentValue, String valueToBeAdded, String ocaId){
        Online_Credit_Application__c ocaData = getLatestCalloutCompleted(ocaId); 
        // System.debug('check current value--'+currentValue);
        // System.debug('check valueToBeAdded value--'+valueToBeAdded);
        currentValue = ocaData.Callouts_Completed__c;
        trackCalloutComplete(valueToBeAdded,ocaId);
        if(String.isblank(currentValue)){
            currentValue = valueToBeAdded;
            return currentValue;
        } else {
            currentValue = currentValue+';'+valueToBeAdded;
            //  System.debug('check currentValue --'+currentValue);
            currentValue = currentValue.replaceAll(';;', ';');
        }
        
        
        return currentValue;
    }
    
    public static Online_Credit_Application__c getLatestCalloutCompleted(String ocaId){
        List<Online_Credit_Application__c> ocaList = [SELECT Callouts_Completed__c from Online_Credit_Application__c WHERE Id=: ocaId  WITH SECURITY_ENFORCED];
        if(!ocaList.isEmpty()){
            return ocaList[0];
        }
        
        return new Online_Credit_Application__c() ;
    }
    public static List<OCA_Call_History_Tracker__c> getOcaTrackerList(String ocaId){
        List<OCA_Call_History_Tracker__c> ocaTrackerList =[Select Id ,Online_Credit_Application__r.Id,
                                                           Online_Credit_Application__r.Status__c 
                                                           FROM OCA_Call_History_Tracker__c 
                                                           WHERE Online_Credit_Application__r.Id =: ocaId
                                                           AND Status__c != 'Completed']; //Removed  USER Mode as site guest doesn't have access
        // Requires permission for Guest user profile if added security check to query                                              
        // System.debug('check ocaTrackerList --'+ocaTrackerList);
        // System.debug('check ocaTrackerList size --'+ocaTrackerList.size());
        return ocaTrackerList;
    }
    public static boolean getOcaCalloutTrackerList(String valueToBeAdded, String ocaId){
        List<OCA_Call_History_Tracker__c> trackerList =[Select Id ,Status__c,Callout_Name__c
                                                        FROM OCA_Call_History_Tracker__c 
                                                        WHERE Online_Credit_Application__r.Id =: ocaId
                                                        AND Status__c =:OCA_TRACKER_STATUS AND Callout_Name__c =:valueToBeAdded];
        // Requires permission for Guest user profile if added security check to query                                              
        // System.debug('check ocaTrackerList --'+trackerList);
        // System.debug('check ocaTrackerList size --'+trackerList.size());
        if(trackerList.size() > 0){
            return false;
        }else{
            return true;
        }
    }
    
    // Method is called in UI upload File LWC to display the list of attachments.
    
    @TestVisible
    private static Set<String> getAttachedFileNames(String recordId, String uploadSection) {
        Set<String> fileNames = new Set<String>();
        // Query ContentDocument and ContentVersion objects to fetch files
        List<ContentVersion> versionList = getContentVersionList(recordId, uploadSection);
        for(ContentVersion version : versionList){
            fileNames.add( version.Title);
            //  System.debug('check filenames added--'+version.Title);
        }
        return fileNames;
    }
    
    private static void updateAttachedFileVersions(Set<Id> contentVersionIdSet, String uploadSection) {
        // Query ContentDocument and ContentVersion objects to fetch files
        List<ContentVersion> updateVersionList = new List<ContentVersion>();
        for(Id versionId : contentVersionIdSet){
            updateVersionList.add(new ContentVersion(Id=versionId, OCA_Category__c = uploadSection));
        }
        update updateVersionList;
    }
    
    // Method is called in UI upload File LWC to display the list of attachments.
    //removed aura enable as part of security change
    public static List<GC_OCA_Global_FileUploadController.FileWrapper> getFiles(String recordId, String uploadSection) {
        List<GC_OCA_Global_FileUploadController.FileWrapper> fileWrappers = new List<GC_OCA_Global_FileUploadController.FileWrapper>();
        List<String> contentIds = new List<String>();
        // Query ContentDocument and ContentVersion objects to fetch files
        List<ContentVersion> versionList = getContentVersionList(recordId, uploadSection);
        for(ContentVersion version : versionList){
            if(!version.FileType.containsIgnorecase('text')){
                fileWrappers.add(new GC_OCA_Global_FileUploadController.FileWrapper(version.ContentDocumentId, version.Id, version.Title, version.FileType,'Success'));
            }
            
            // System.debug('check filenames added--'+version.Title);
        }
        return fileWrappers;
    }
    
    // Query get files to get attachment from related ParentRecord (OCA)
    private static List<ContentVersion> getContentVersionList(String recordId, String uploadSection){
        //  List<GC_OCA_Global_FileUploadController.FileWrapper> fileWrappers = new List<GC_OCA_Global_FileUploadController.FileWrapper>();
        List<String> contentIds = new List<String>();
        List<ContentVersion> versionList =  new  List<ContentVersion>();
        // Query ContentDocument and ContentVersion objects to fetch files
        List<ContentDocumentLink> documentLinks = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordId WITH SECURITY_ENFORCED
        ];
        
        for (ContentDocumentLink link : documentLinks) {
            contentIds.add(link.ContentDocumentId);
        }
        if(!contentIds.isEmpty()){
            
            versionList = [
                SELECT Id, Title, FileExtension, FileType, ContentSize,ContentDocumentId, OCA_Category__c
                FROM ContentVersion
                WHERE ContentDocumentId in :contentIds AND OCA_Category__c =: uploadSection
                WITH SECURITY_ENFORCED
                ORDER BY CreatedDate DESC ];
        }
        return versionList;
    }
    
    public static Boolean validateFile(GC_OCA_Global_FileUploadController.FileUploadWrapper fileUploadObj,
                                       GC_OCA_Global_FileUploadController.FileUploadWrapper  currentFileUploadObj, String uploadSection){
                                           Boolean error = false;
                                           if (fileUploadObj != null && fileUploadObj.ocaId != null) {
                                               // System.debug('check getAttachedFileNames--'+attchedFiles);
                                               
                                               if(currentFileUploadObj != null){
                                                   Set<Id> uploadedFileVersionIdSet = new Set<Id>();
                                                   for(GC_OCA_Global_FileUploadController.File fileObj : currentFileUploadObj.files){
                                                       uploadedFileVersionIdSet.add(fileObj.ContentVersionId);
                                                   }
                                                   if(!uploadedFileVersionIdSet.isEmpty()) {
                                                       List<ContentVersion> contentVersionList = [SELECT Id FROM ContentVersion WHERE Id IN: uploadedFileVersionIdSet WITH SECURITY_ENFORCED];
                                                       if(!contentVersionList.isEmpty()){
                                                           uploadedFileVersionIdSet.clear();
                                                           for(ContentVersion cv : contentVersionList){
                                                               uploadedFileVersionIdSet.add(cv.Id);
                                                           }
                                                           updateAttachedFileVersions(uploadedFileVersionIdSet, uploadSection);
                                                       }
                                                       else{
                                                           error = true;
                                                       }
                                                   }
                                                   
                                                   Set<String> attchedFiles = getAttachedFileNames(fileUploadObj.ocaId, uploadSection); 
                                                   for(GC_OCA_Global_FileUploadController.File fileObj : currentFileUploadObj.files){  
                                                       if(fileObj != null && !String.isblank(fileObj.name)){
                                                           // System.debug('check current fileObj name--'+fileObj.name);
                                                           // System.debug('check current contain--'+attchedFiles.contains(fileObj.name));
                                                           
                                                           String fileName = fileObj.name.trim();
                                                           // Remove the file extension
                                                           fileName = fileName.substringBeforeLast('.'); 
                                                           if(!attchedFiles.contains(fileName)){
                                                               // if(!attchedFiles.contains(fileObj.name)){
                                                               error = true;
                                                               //throw new AuraHandledException(GC_OCA_Global_FileUploadController.Harmful_File_Error_Message);
                                                               ///return error;
                                                           }
                                                       }
                                                   }
                                                   if(!uploadedFileVersionIdSet.isEmpty()) {
                                                       // updateAttachedFileVersions(uploadedFileVersionIdSet, uploadSection);
                                                   }
                                               } 
                                           }
                                           return error;
                                       }
    
    public static void deleteFile(String cvId){
        ID docId = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id =: cvId WITH USER_MODE].ContentDocumentId;
        delete new ContentDocument(Id=docId);//cannot add validation as site guest user doesn't have delete access
    }
    
    public static Online_Credit_Application__c getOCAById(Id ocaId) {
        Online_Credit_Application__c currOCA = [
            Select Id, OwnerId, Name, Account__c, ACN__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c, CurrencyIsoCode,Are_you_the_rewards_contact__c,
            FIEL_Serial_Number__c,Number_of_Employees__c,Total_Revenues_Turnover__c,Website__c, Are_you_oca_owner__c, Owner_type__c,Years_as_owner_of_the_business__c,Sent_to_eDocs_for_eSignature__c,
            Bankruptcy_Description__c,Ca_Id_Initiated__c, Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Total_Net_Asset_Position__c,Invoice_Requested__c,
            Prior_Bankruptcy__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, PO_Required__c, Business_Type__c, toLabel(Business_Type__c) businessTypeLabel,Fiscal_Code__c,Years_of_Experience__c,
            Dealer_Name__r.Name, Dealer_Name__r.BillingStreet, Dealer_Name__r.BillingCity, Dealer_Name__r.BillingState, What_is_the_machine_to_be_used_for__c,Screening_Primary_Contact__c,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c, 
            Dealer_Name__r.BillingCountry, Dealer_Name__r.BillingPostalCode,Dealer_Name__r.Dealer_Main_Phone__c, Dealer_Name__r.Dealer_Email__c, Dealer_Name__r.Secondary_Dealer_Email__c, Dealer_Name__r.TM_Email__c, Dealer_Email__c, IsReviewed__c, last_saved_step__c, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,
            Dealer__c,Primary_Contact_Name__c, OCA_Submitted_Date__c, OCA_Locale__c,Primary_Applicant_Email__c,Application_ID__c,Clear_ID_eID_Number__c,ID_Check_Complete__c,Mexico_Business_type__c,Account_Name__c,
            Screening__c,Auto_Decision__c,Retail_Registry_ID__c,Account__r.Registry_ID__c,SoS_Status__c, Conditional_Approval_accepted__c,Original_Requested_Credit_Amount__c,Callouts_Completed__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
            Pend_Reason_2__c,Pend_Reason_3__c,Commercial_Evidence_of_Bankruptcy__c,Commercial_Evidence_of_Collection__c,Pend_Reason_1__c,PayNet_High_Credit_on_File__c,Financial_Disclosure__c,Cat_Card_Promo_Code__c,
            PayNet_Number_of_Contracts_on_File__c,PayNet_MasterScore__c,Pay_History_Passed_Due__c,Retail_Pay_History__c,Commercial_Years_on_File_in_Bureau__c,Pend_Reason_4__c,Pend_Reason_5__c,Commercial_Evidence__c,Reason_for_Cat_Card__c,toLabel(Reason_for_Cat_Card__c) reasonforcatcardLabel,State_Incorporated__c,Business_Fax_Number_PaperApp__c,PayNet_Time_on_File__c,Additional_Authorized_User_Name_2__c , Additional_Authorized_User_Name_3__c ,
            Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,Agree_to_terms__c,Retail_Account__c,LastModifiedById,
            CodigoRazon__c,CodigoRazon2__c,CodigoRazon3__c,CodigoRazon4__c,PD__c,Blaze_Classification__c,CRR__c,Do_not_pull_business_bureaus__c,Equipment__c,
            //Additional_Authorized_User_Name_2__c,Additional_Authorized_User_Name_3__c,
            Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.Name, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
            Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,Third_Party_Name__c,Mortgage_Loan__c,
            Business_Contact__r.MailingPostalCode, Dealer_Contact__c, Business_Contact__r.Middle_Name__c, Business_Contact__r.Portal_locale__c,CA_BillingState__c,
            Business_Contact__r.Mobile_Country_Code__c,Financial_Disclosure_label__c,User_acting_in_own_name__c,Callouts_Incomplete__c,Business_Contact__r.AccountId,MX_Economic_Activity_Code__c,
            
            Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.Provider_ID__c,
            Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet, Account__r.DCN__c,
            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,Account__r.Contact_Phone_3__c,
            Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,Owner_1_Signed__c,
            Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
            /*** Date June 5, 2024, Commented by Anup for Security fix   **/
            /* Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c, 
Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c,*/
            OCA_Saved_State_Index_Number__c,
            
            product_family__c, toLabel(product_family__c) familyLabel, Product_Price__c, dealer_name__c, isJointApp__c, Dealer_Salesperson__c, Equipment_Model__c, Machine_Operator__c,
            product__r.Name, product__r.family, Recordtype.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Additional_Authorized_User_Name__c,
            Business_Phone__c, Business_Phone_Country_Code__c,Retail_Account_Number__c,Active_Retail_Contract_Status__c,PastDueInvcP31Past24Months__c,PastDueInvcP61Past24Months__c,PastDueInvcP91Past24Months__c,TotalCtrctInvcPast36Months__c,PastDueRatePast36Months__c, PastDueRatePast12Months__c,
            TotalCtrctInvcPast24Months__c,LastPastDueDate30__c,LastPastDueDate60__c,LastPastDueDate90__c,PastDueInvcP31Past12Months__c,PastDueInvcP61Past12Months__c,PastDueInvcP91Past12Months__c,PastDueInvcP91Past36Months__c,PastDueInvcP31Past36Months__c,PastDueInvcP61Past36Months__c,TotalCtrctInvcPast12Months__c,
            Application_Method__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId 
        ];// guest user desn't have access to data of Account so security can't be added
        
        // Find the country code for the shipping address from the saved full name
        //currOCA.Account__r.ShippingCountry = getBillingCountryCode(unconvertBillingCountryForValidation(currOCA.Account__r.ShippingCountry));
        system.debug('Screening field value'+currOCA.Screening__c);
        system.debug('Retail_Pay_History__c field value'+currOCA.Retail_Pay_History__c);
        return currOCA;
    }
    @TestVisible
    private static List<Online_Credit_Application_Owner__c> getOwnersByOCAId(String ocaId) {
        List<Online_Credit_Application_Owner__c> allOwners = [
            SELECT Id, Name,Online_Credit_Application__c,Signed_Disclosure__c,Submitter_has_Owner_Information__c, Middle_Name__c, 
            of_Ownership__c,Title__c,Second_Last_Name__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,
            Drivers_Licence_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,
            Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,National_ID_Passport__c,
            Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,Related_Party_Type__c,
            Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Screening__c,Consumer_Score__c,
            Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Email,Individual_Tax_Id__c,
            Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Consumer_Evidence_of_Bankruptcy__c,Consumer_Total_Revolving_Accounts__c,
            Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c,Contact__r.MobilePhone, is_Primary__c,Consumer_Suits_Tax_Liens_Judgments__c,Contact__r.MailingAddress,
            //  Encrypted_String__c, 
            Primary_Applicant_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, User_Locale__c, Contact__r.Mobile_Country_Code__c,
            Business_Email__c, CS_Relationship_Type__c,Co_Applicant_Type__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c,First_Name__c,Last_Name__c,Contact__r.Middle_Name__c
            FROM Online_Credit_Application_Owner__c
            WHERE Online_Credit_Application__c = :ocaId 
        ];//For security review 60647 removed system mode/ user mode as guest user desn't have access to data for reference object
        return allOwners;
    }
    private static List<Online_Credit_Application_Owner__c> getUpdatedOwnerLists(Id ocaId, boolean isPrimary){
        //GC_OCA_Primary_Applicant owner query list
        list<Online_Credit_Application_Owner__c> result = new list<Online_Credit_Application_Owner__c>();
        string query = 'SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c, Middle_Name__c,Screening__c,';
        query = query + 'of_Ownership__c,Title__c,Second_Last_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,';
        query = query + 'Drivers_Licence_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,';
        query = query + 'Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,Consumer_Total_Revolving_Accounts__c,';
        query = query + 'Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,Consumer_Evidence_of_Bankruptcy__c,';
        query = query + 'Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Consumer_Score__c,Consumer_Suits_Tax_Liens_Judgments__c,';
        query = query + 'Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Middle_Name__c, Contact__r.Email,';
        query = query + 'Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Individual_Tax_Id__c, Contact__r.Title,';
        query = query + 'Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c, is_Primary__c,contact__r.Mobile_Country_Code__c, contact__r.mobilePhone, ';
        query = query + 'recordtype.Name, Business_Email__c, Business_Name__c, Co_Signer_Type__c, Co_Applicant_Type__c, First_Name__c, Last_Name__c,Related_Party_Type__c,National_ID_Passport__c, ';
        query = query + 'Primary_Applicant_Name__c,Signed_Disclosure__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c, User_Locale__c, ToLabel(Co_Applicant_Type__c) coAppLabel, isJointAppCoapp__c ';
        query = query + 'FROM Online_Credit_Application_Owner__c ';
        // query = query + 'WHERE Online_Credit_Application__c = ';
        // query = query + '\''+   String.escapeSingleQuotes(ocaId) +'\'';
        String escapedOCAId = String.escapeSingleQuotes(ocaId);
        query = query + 'WHERE Online_Credit_Application__c =: escapedOCAId ';
        if (isPrimary){
            query = query + ' and is_Primary__c = true';
        }
        query = query + '  order by is_Primary__c desc, Co_Applicant_Type__c asc';
        if (isPrimary){
            query = query + ' limit 1';
        }
        
        
        result = database.query(String.escapeSingleQuotes(query));
        return result;
    }    
    // initiate docusigns
    public static void performDocuSignCallout(Online_Credit_Application__c ocaData,GC_OCALandingController.downloadedDocWrapper docWrap) {
        // list<Online_Credit_Application_Owner__c> ownerList = getUpdatedOwnerLists(ocaData.ID,false);
        //Added By Ashwini - To handle exception part and create case if any error occures during callout.
        GC_OCA_Callout_Mapping__mdt MX_DocuSignSettings =[ Select Id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c 
                                                          from GC_OCA_Callout_Mapping__mdt where CallOut__c =:MXDocSign AND Inactive__c = false];// 28/3/25 Site guest Doesn't have access , story 60647 and this class call from multiple places including sharing and without sharing class //Added inactive field by navaneeth for configuring metadata 64482
        try{
            
            // trackCalloutStart(MXDocSign, ocaData.Id,false);
            // String processResponse = 
            GC_OCA_MW_DocuSignWrapper.submitDocuSign(ocaData,docWrap,MX_DocuSignSettings);
            
        }catch(exception ex){
            system.debug('MX_DocuSign Error at utils'+ex.getMessage()+' at line '+ex.getStackTraceString());
            trackCalloutComplete(MXDocSign, ocaData.Id);
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Screening__c.isUpdateable()) {
                ocaData.Status__c = GC_OnlineCreditAppController.OCA_STATUS_DOCUSIGN_PENDING;
            }
            
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                update ocaData;
                // System.debug('ocaData 11 === ' + ocaData);
            } 
            logCalloutException('callout:GISDataPower_FPDMiddleware_MX_DocuSign','',ex.getMessage(),'',MX_DocuSignSettings.CallOut__c, ocaData, MX_DocuSignSettings);
        }
        //    return processResponse;
    }
}