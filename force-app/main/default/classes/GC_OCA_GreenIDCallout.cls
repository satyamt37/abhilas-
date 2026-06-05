/*
***********************************************************************
Apex Class Name    : GC_OCA_GreenIDCallout
Created Date       : Sep 30, 2025
@description       : US-65062
@author            : Spandana Shekar
Modification Log:
Ver   Date            Author                                  Modification
1.0   09-30-2025   Spandana Shekar                        Initial Version
***********************************************************************
*/
public WITH SHARING class GC_OCA_GreenIDCallout implements Queueable, Database.AllowsCallouts{
    Id ocaId;
    Id ownerId;
    public GC_OCA_GreenIDCallout (Id ocaId, Id ownerId){
        this.ocaId = ocaId;
        this.ownerId = ownerId;
    }
    public void execute(QueueableContext context) {
        if(![SELECT Id, Inactive__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = 'GreenID' WITH USER_MODE LIMIT 1].Inactive__c)
        	new makeCall().makeCallGreenId(ocaId, ownerId);
    }
    
    /*@future (callout=true)
    public static void greenIdCalloutAsync(Id ocaId, Id ownerId) {
        if(![SELECT Id, Inactive__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = 'GreenID' WITH USER_MODE LIMIT 1].Inactive__c)
        	new makeCall().makeCallGreenId(ocaId, ownerId);
    }*/
    //Without Sharing Class as this will used by CoApplicant-does not have access to OCA and OCA Owner Records
    private without sharing class makeCall {
        private void makeCallGreenId(Id ocaId, Id ownerId){
            //System.debug('~~~ GreenID Callout: '+ocaId + '~~~ OWner Id: '+ownerId);
            Online_Credit_Application_Owner__c ocaData = [SELECT Id, Online_Credit_Application__r.Name, 
                                                          First_Name__c, Last_Name__c, Middle_Name__c, Date_of_Birth__c, Liveness_Status_Ref_Transaction_Id__c,
                                                          Verification_Status_Reason__c, Document_Verification_Trust_Status__c,Drivers_License_Card_Number__c,Drivers_Licence_Number__c,
                                                          Contact__r.MailingState,Contact__r.MailingCity, Contact__r.MailingStreet, Contact__r.MailingCountry, Contact__r.MailingPostalCode,
                                                          Online_Credit_Application__r.Account__r.Account_AR_State__c 
                                                          FROM Online_Credit_Application_Owner__c WHERE Id =:ownerId WITH SYSTEM_MODE];
            //System.debug('~~~ oca owner query: '+ocaData);
            GC_OCA_GreenIDResponseWrapper respWrap = null;
            String namedCred = 'callout:GISDataPower_FPDMiddleware_GreenID';  
            String addEnv = GP_Properties__c.getInstance('GC_OCA_Web_GreenID_PRE').long_value__c;
            String addUri = GP_Properties__c.getInstance('GC_OCA_Web_GreenID_URL').long_value__c;
            String endpoint = namedCred + addEnv + addUri;
            
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(endpoint);
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(120000); 
            req.setBody(getGreenIdCalloutBody(ocaId, ownerId, ocaData));
            //Initialize HTTP
            Http http1 = new Http();
            HttpResponse res = new HttpResponse();
            try {
                res = http1.send(req); //will enable this line
                if(res.getStatusCode() == 200){
                    String jsonStr=res.getBody();
                    respWrap = (GC_OCA_GreenIDResponseWrapper) System.JSON.deserialize(jsonStr, GC_OCA_GreenIDResponseWrapper.class);
                    Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(Id=ocaData.Id);
                    ocaOwner.Liveness_Status_Ref_Transaction_Id__c = respWrap.verificationId;
                    ocaOwner.Document_Verification_Trust_Status__c = respWrap.overallVerificationStatus == 'VERIFIED' ? 'Y' : 'N';
                    ocaOwner.Verification_Status_Reason__c = respWrap.overallVerificationStatusReason;
                    //System.debug('oca data after response: '+ocaOwner);
                    Database.update(ocaOwner, AccessLevel.SYSTEM_MODE);
                    if(GC_OCA_Utils.isThisOCASubmitted(ocaId)){
                        GC_OCA_Utils.performCatCardCalloutAsync(ocaId, true);
                    }
                }
            }
            catch (Exception e){
                System.debug('caught exception \n'
                             + 'Exception Message: ' + e.getMessage() + '\n'
                             + 'Exception Cause: ' + e.getCause() + '\n'
                             + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                             + 'Exception TypeName: ' + e.getTypeName() + '\n'
                            );
            }
        }
    }
    private static String getGreenIdCalloutBody(ID ocaId, ID ownerId, Online_Credit_Application_Owner__c ocaData){
        
        List<GC_CA_OCA_Callout_Dynamic_Value__mdt> dynamicValues = [select Id,Code__c,Object_API__c,Record_Type__c,Salesforce_Field__c,Sequence_Number__c,
                                                                    User_Attributes__c,Value__c,Is_Primary__c 
                                                                    from GC_CA_OCA_Callout_Dynamic_Value__mdt where GC_OCA_Callout_Mapping__r.developerName = 'AU_GreenID_Callout' WITH USER_MODE];
        GC_OCA_GreenIDRequestWrapper wrapper = new GC_OCA_GreenIDRequestWrapper();
        RegisterVerification wrapperRegVerification = new registerVerification();
        cls_Name nameWrapper = new cls_Name();
        cls_Address addressWrapper = new cls_Address();
        DOB dobWrapper = new DOB();
        ExtraData dataWrapper = new ExtraData();
        SetFields fieldsWrapper = new SetFields();
        List<InputField> inputFieldWrapperList = new List<InputField>();
        RoutingControl routingWrapper = new RoutingControl();
        String stateVal = ocaData.Contact__r.MailingState.startsWith(ocaData.Contact__r.MailingCountry) ? ocaData.Contact__r.MailingState.subString(2).toLowerCase() : ocaData.Contact__r.MailingState.toLowerCase();
        wrapper.transactionId = ocaData.Online_Credit_Application__r.Name;
        
        wrapperRegVerification.ruleId = 'Australia';
        nameWrapper.givenName = ocaData.First_Name__c;
        nameWrapper.middleNames = ocaData.Middle_Name__c;
        nameWrapper.surname = ocaData.Last_Name__c;
        wrapperRegVerification.name = nameWrapper;
        
        addressWrapper.country = ocaData.Contact__r.MailingCountry;
        addressWrapper.state = stateVal;
        addressWrapper.streetName = ocaData.Contact__r.MailingStreet;
        addressWrapper.suburb = ocaData.Contact__r.MailingCity;
        addressWrapper.postcode = ocaData.Contact__r.MailingPostalCode;
        wrapperRegVerification.currentResidentialAddress = addressWrapper;
        
        dobWrapper.day = ocaData.Date_of_Birth__c != null ? String.valueOf(Date.ValueOf(ocaData.Date_of_Birth__c).day()) : null;
        dobWrapper.month = ocaData.Date_of_Birth__c != null ? String.valueOf(Date.ValueOf(ocaData.Date_of_Birth__c).month()) : null;
        dobWrapper.year = ocaData.Date_of_Birth__c != null ? String.valueOf(Date.ValueOf(ocaData.Date_of_Birth__c).year()) : null;
        wrapperRegVerification.dob = dobWrapper;
        
        dataWrapper.name = 'dnb-credit-header-consent-given';
        dataWrapper.value = 'true';
        wrapperRegVerification.extraData = dataWrapper;
        
        wrapper.registerVerification = wrapperRegVerification;
        
        fieldsWrapper.sourceId = stateVal+'regodvs';
        
        
        for(GC_CA_OCA_Callout_Dynamic_Value__mdt dv : dynamicValues){
            InputField inputFieldWrapper = new InputField();
            inputFieldWrapper.name = dv.Value__c.replace('%',stateVal);
            if(dv.Code__c != null)
                inputFieldWrapper.value = dv.Code__c;
            else{
                if(dv.Salesforce_Field__c == 'Date_of_Birth__c'){
                    //System.debug('~~~ date of birth: '+ Date.valueOf(String.valueOf(ocaData.get(dv.Salesforce_Field__c))));
                    inputFieldWrapper.value = ocaData.get(dv.Salesforce_Field__c) != null ? Date.valueOf(String.valueOf(ocaData.get(dv.Salesforce_Field__c))).day() + '/' +  Date.valueOf(String.valueOf(ocaData.get(dv.Salesforce_Field__c))).month() + '/' +  Date.valueOf(String.valueOf(ocaData.get(dv.Salesforce_Field__c))).year() : null;
                }else{
                    inputFieldWrapper.value = ocaData.get(dv.Salesforce_Field__c) != null ? String.valueOf(ocaData.get(dv.Salesforce_Field__c)) : null;
                }
            }
            inputFieldWrapperList.add(inputFieldWrapper);
        }
        fieldsWrapper.inputFields = inputFieldWrapperList;
        wrapper.setFields = fieldsWrapper;
        routingWrapper.skipSetFields = false;
        wrapper.routingControl = routingWrapper;
        
        return JSON.serialize(wrapper);
    }
    /* This wrapper is for request */
    private class GC_OCA_GreenIDRequestWrapper {
        public String transactionId;
        public RegisterVerification registerVerification;
        public SetFields setFields;
        public RoutingControl routingControl;
    }
    private class RegisterVerification {
        public String ruleId;
        public cls_Name name;
        public cls_Address currentResidentialAddress;
        public DOB dob;
        public ExtraData extraData;
    }
    private class cls_Name {
        public String givenName;
        public String middleNames;
        public String surname;
    }
    
    private class cls_Address {
        public String country;
        public String state;
        public String streetName;
        public String streetNumber;
        public String suburb;
        public String postcode;
        public String streetType;
    }
    
    private class DOB {
        public String day;
        public String month;
        public String year;
    }
    
    private class ExtraData {
        public String name;
        public String value;
    }
    
    
    private class SetFields {
        public String sourceId;
        public List<InputField> inputFields;
        
        
    }
    private class InputField {
        public String name;
        public String value;
    }
    
    private class RoutingControl {
        public Boolean skipSetFields;
    }
    
    /* This wrapper is for response */
    private class GC_OCA_GreenIDResponseWrapper{
        public String transactionId;
        public String verificationId;
        public String overallVerificationStatus;
        public String overallVerificationStatusReason;
        public String dateVerified;
        public Status status;
    }
    private class Status{
        public String statusCode;
        public String message;
        public String severity;
    }
    
}