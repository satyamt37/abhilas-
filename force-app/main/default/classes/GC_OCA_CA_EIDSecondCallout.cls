public with sharing class GC_OCA_CA_EIDSecondCallout {
    public static Final String YES = 'Yes';
    public static Final String NO = 'No';
    public static Final String NONEFOUND = 'None found';
    public static Final String CALLOUT_FAILED = GC_OCA_CA_EIDFirstCallout.CALLOUT_FAILED;
    public static Final String Y = 'Y';

    public static ID_Check_Results EIDSecondCallout(String ocaId, String questionAnswerList) {

        // WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale(); // SM - verify this one it should use oca locale instead of currentt user
        ID_Check_Results results = new ID_Check_Results();

        responseWrapper respWrap = null;

        // 1. Issue Call
        String namedCred = 'callout:GISDataPower_FPDMiddleware_EID';
        String addEnv = GP_Properties__c.getInstance('GC_CA_WebEidSecondCall').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_EIDSecondCallOut').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        System.debug('endpoint' + endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000); //max tim       
        GC_OCA_EID_Second_requestwrapper wrapper = GC_OCA_EIDIDSecondCalloutbody(ocaId, questionAnswerList);
        req.setBody(Json.serialize(wrapper));
        system.debug('request body' + req.getBody());

        Http http1 = new Http();
        HttpResponse response = new HttpResponse();
        // response = http1.send(req);
        system.debug('request body ' + req.getBody());
        //  fromJSON respWrap = parse(response.getBody());
        //  System.debug('respWrap '+respWrap);
        system.debug('response body' + response.getBody());
        GC_OCA_Callout_Mapping__mdt eIDSecondSettingsmdt = ([SELECT Id, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c, Screens_Custom_Metadata_Name__c, Country_Name__c, Type__c, CallOut__c
            FROM GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND CallOut__c =: GC_OnlineCreditAppController.eIDSECONDCALL WITH USER_MODE //Added inactive field by navaneeth for configuring metadata 64482
        ]);
        Online_Credit_Application__c ocaData = GC_OnlineCreditAppController.getOCAById(ocaId);
        List < Online_Credit_Application_Owner__c > ocaOwner = GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);

        try {

            response = http1.send(req);
            system.debug('EID request body ' + req.getBody());
            System.debug('EID res.getBody ' + response.getBody());
            if (wrapper.transactionKey != null) {
                ocaOwner[0].Clear_ID_eID_Number__c = wrapper.transactionKey;
            } else {
                ocaOwner[0].Clear_ID_eID_Number__c = NONEFOUND;
                ocaOwner[0].ID_Check_Complete__c = NO;
            }
            if (response.getStatusCode() == 200) {
                system.debug('EID response body' + response.getBody());
                String jsonStr = response.getBody();
                respWrap = (responseWrapper) JSON.deserialize(jsonStr, responseWrapper.class);
                System.debug('EID respWrap ' + respWrap);

                if (respWrap != null && respWrap.assesmentComplete != null) {
                    if (respWrap.assesmentComplete.riskStrategyDecision != null && respWrap.assesmentComplete.riskStrategyDecision == Y) { // SM - this needs to be fixed.
                        ocaOwner[0].ID_Check_Complete__c = YES;
                        ocaData.Ca_Id_Initiated__c = YES; //
                    } else if (respwrap.assesmentComplete.riskStrategyDecision != null &&
                        (respWrap.assesmentComplete.riskStrategyDecision == 'N' || respWrap.assesmentComplete.riskStrategyDecision == 'R')) {
                        ocaOwner[0].ID_Check_Complete__c = NO;
                        ocaData.Ca_Id_Initiated__c = YES;
                    }
                }
                 if(respWrap != null && respWrap.status!= null && respWrap.status.statusCode != '200'){
                GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID','','Callout Failed','',eIDSecondSettingsmdt.callout__c,ocaData,eIDSecondSettingsmdt);
                ocaData.Ca_Id_Initiated__c=CALLOUT_FAILED;
                ocaOwner[0].Clear_ID_eID_Number__c = NONEFOUND;
  
                 }
   
                // Add logic for field updates including transaction key.
            }
            else{
                System.debug('EID respWrap ' + respWrap);
                GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID','','Callout Failed','',eIDSecondSettingsmdt.callout__c,ocaData,eIDSecondSettingsmdt);
                ocaData.Ca_Id_Initiated__c=CALLOUT_FAILED;
                ocaOwner[0].Clear_ID_eID_Number__c = NONEFOUND;
           
            }
           // update ocaData;
           List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
           SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
           update securityDecisionocaData.getRecords();
           // update ocaOwner;
           List<Online_Credit_Application_Owner__c> updatedOwner = new List<Online_Credit_Application_Owner__c>{ ocaOwner[0] };
           SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updatedOwner);
           update securityDecisionOwnerUpdate.getRecords();
            
            // Added by SM to handle messages to be displayed
            if (!ocaOwner.isempty()) {
                    if (ocaData.Ca_Id_Initiated__c == YES && ocaOwner[0].ID_Check_Complete__c == YES) {
                        results.showSuccessMessage = true;
                        results.showFailMessage = false;
                    } else if (ocaData.Ca_Id_Initiated__c == YES && ocaOwner[0].ID_Check_Complete__c == NO) {
                        results.showSuccessMessage = false;
                        results.showFailMessage = true;
                    } else if (ocaData.Ca_Id_Initiated__c == YES && ocaOwner[0].ID_Check_Complete__c == CALLOUT_FAILED) {
                        results.showSuccessMessage = false;
                        results.showFailMessage = true;
                    } else if (ocaData.Ca_Id_Initiated__c == CALLOUT_FAILED) {
                        results.showSuccessMessage = false;
                        results.showFailMessage = true;
                    }
                }

        } catch (System.CalloutException e) {
            System.debug('EID Error' + e.getMessage() + 'line' + e.getStackTraceString());

            GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID', '', e.getMessage(), '', eIDSecondSettingsmdt.callout__c, ocaData, eIDSecondSettingsmdt);
            ocaData.Ca_Id_Initiated__c = CALLOUT_FAILED;

           // update ocaData;
           List<Online_Credit_Application__c> lstocaDataUpdate = new List<Online_Credit_Application__c>{ ocaData };
           SObjectAccessDecision securityDecisionocaData = Security.stripInaccessible(AccessType.UPDATABLE, lstocaDataUpdate);
           update securityDecisionocaData.getRecords();
            if (ocaData.Ca_Id_Initiated__c == CALLOUT_FAILED) {
                results.showSuccessMessage = false;
                results.showFailMessage = true;
            }
            system.debug('catch  EIDSecondCallout ocaDATA--' + ocaData.Ca_Id_Initiated__c);
            ocaOwner[0].ID_Check_Complete__c = CALLOUT_FAILED;
            ocaOwner[0].Clear_ID_eID_Number__c = NONEFOUND;
          //  update ocaOwner;
          List<Online_Credit_Application_Owner__c> updatedOwner = new List<Online_Credit_Application_Owner__c>{ ocaOwner[0] };
          SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updatedOwner);
          update securityDecisionOwnerUpdate.getRecords();

            system.debug('catch  EIDSecondCallout owner --' + ocaOwner[0].ID_Check_Complete__c);
            //  GC_CA_DomainLayer.logError(e, 'Error in EID Callout', ocaData.Id);
        }

        return results;
    }


    public static GC_OCA_EID_Second_requestwrapper GC_OCA_EIDIDSecondCalloutbody(String ocaId, String questionAnswerList) {
        system.debug('questionAnswerList in call ' + questionAnswerList);
        Online_Credit_Application__c ocaData = GC_OnlineCreditAppController.getOCAById(ocaId);
        GC_OCA_CA_EIDFirstCallout_RespWrap respWrap = (GC_OCA_CA_EIDFirstCallout_RespWrap) JSON.deserialize(questionAnswerList, GC_OCA_CA_EIDFirstCallout_RespWrap.class);
        system.debug('questionAnswerList in call ' + respWrap);
        GC_OCA_EID_Second_requestwrapper wrapper = new GC_OCA_EID_Second_requestwrapper();
        wrapper.transactionId = respWrap.transactionId;
        wrapper.transactionKey = respWrap.transactionKey;
        wrapper.interactiveQueryId = respWrap.interactiveQueryId;
        //added by ankita 
        wrapper.authenticationId = respWrap.authenticationId;
        wrapper.inquiryId = respWrap.inquiryId;
        wrapper.answers = new List < GC_OCA_EID_Second_requestwrapper.Answers > ();
        for (GC_OCA_CA_EIDFirstCallout_RespWrap.cls_questions question: respWrap.questions) {
            GC_OCA_EID_Second_requestwrapper.Answers ans = new GC_OCA_EID_Second_requestwrapper.Answers();
            ans.questionId = question.questionId;
            ans.answerId = question.answerSelected;
            wrapper.answers.add(ans);
        }

        return wrapper;
        //return JSON.serialize(wrapper);
    }


    // response wrapp
    public class responseWrapper {
        public String transactionId;
        public Status status;
        public String transactionKey;
        public AssesmentComplete assesmentComplete;
    }
    public class Status {
        public String statusCode;
        public String subStatusCode;
        public String message;
    }

    public class OutputAddress {
        public String addressType;
        public String isStandardized;
        public String addressLine;
        public String city;
        public String province;
        public String postalCode;
    }



    public class AssesmentComplete {
        public OutputAddress outputAddress;
        public List < ReasonCodes > reasonCodes;
        public String score;
        public String riskStrategyDecision;
        public AtomicScores atomicScores;
    }

    public class AtomicScores {
        public String simpleInteractiveQueryScore;
    }

    public class ReasonCodes {
        public String description;
        public String reasonCode;
    }

    public class ID_Check_Results {
        @AuraEnabled
        public Boolean showSuccessMessage;
        @AuraEnabled
        public Boolean showFailMessage;
        public ID_Check_Results() {
            showSuccessMessage = false;
            showFailMessage = false;
        }
    }


    public static responseWrapper parse(String json) {
        return (responseWrapper) System.JSON.deserialize(json, responseWrapper.class);
    }
}