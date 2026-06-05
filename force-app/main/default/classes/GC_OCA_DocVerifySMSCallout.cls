// Created by Aishwarya for new equifax initiate document verification SMS callout
/*<!--
- @author  Perficient
- @date    19 JUNE 2025
- @group 
-
- @description
- This Class is used for verification SMS callout
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 19 JUNE 2025     CAT FI Perficient(Aishwarya Chinchkhede)          Initial Creation 
-->*/
public class GC_OCA_DocVerifySMSCallout {
    public static final String TENANT_ID = 'caterpillar';
    public static final String APPLICATION_ID = 'caterpillar';

    public static GC_OCA_DocVerifySMSResponseWrapper docVerificationCallout(
        Online_Credit_Application__c ocaData,
        Online_Credit_Application_Owner__c owner,
        String idCheckSettings,
        String referenceTransactionId
    ) {
        String namedCred = 'callout:GISDataPower_FPDMiddleware_EID';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut').long_value__c;
        String addUrl = GP_Properties__c.getInstance('GC_US_Web_Doc_Check_Endpoint').long_value__c;
        String endpoint = namedCred + addEnv + addUrl;
       // String endpoint = 'https://fpdwsq.rd.cat.com:9443/EQF/PRE/initiatelivenesscheck';
        System.debug('ENDPOINT : ' + endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(GC_OCA_DocVerificationRequestBody(ocaData, owner, idCheckSettings, referenceTransactionId));

        Http http = new Http();
        HttpResponse response = http.send(req);

        System.debug('Request Body: ' + req.getBody());
        System.debug('Response Body: ' + response.getBody());

        return parseResponse(response.getBody());
    }

    public static String GC_OCA_DocVerificationRequestBody(
        Online_Credit_Application__c ocaData,
        Online_Credit_Application_Owner__c owner,
        String idCheckSettings,
        String referenceTransactionId
    ) {
        GC_OCA_DocVerifySMSRequestWrapper wrapper = new GC_OCA_DocVerifySMSRequestWrapper();
        wrapper.transactionId = ocaData.Name;
        wrapper.consumerId = ocaData.Name;
        wrapper.referenceTransactionId = referenceTransactionId;
        wrapper.tenantId = TENANT_ID;
        wrapper.applicationId = APPLICATION_ID;

        GC_OCA_DocVerifySMSRequestWrapper.Contact contactObj = new GC_OCA_DocVerifySMSRequestWrapper.Contact();

        contactObj.countryCode = String.isNotBlank(owner.IDV_Mobile_Number_Country_Code__c)
            ? owner.IDV_Mobile_Number_Country_Code__c.replaceAll('[^0-9]', '')
            : '';
        contactObj.phone = String.isNotBlank(owner.IDV_Mobile_Number__c)
            ? owner.IDV_Mobile_Number__c.replaceAll('[^0-9]', '')
            : '';

        GC_OCA_DocVerifySMSRequestWrapper.Identity identityObj = new GC_OCA_DocVerifySMSRequestWrapper.Identity();
        identityObj.contact = contactObj;
        wrapper.identity = identityObj;

        return JSON.serialize(wrapper);
    }

    public static GC_OCA_DocVerifySMSResponseWrapper parseResponse(String jsonResponse) {
        return (GC_OCA_DocVerifySMSResponseWrapper) JSON.deserialize(jsonResponse, GC_OCA_DocVerifySMSResponseWrapper.class);
    }

    public static Map<String, String> checkStatusCode(GC_OCA_DocVerifySMSResponseWrapper response) {
        Map<String, String> statusCodeList = new Map<String, String>();

        if (response != null) {
            String sosStatus = 'Callout Failed';

            if (response.status != null) {
                String code = response.status.statusCode;

                if (!String.isBlank(code)) {
                    statusCodeList.put('status_code', code);
                }

                if (!String.isBlank(response.status.message)) {
                    statusCodeList.put('status_message', response.status.message);
                }

                if (!String.isBlank(response.status.severity)) {
                    statusCodeList.put('severity', response.status.severity);
                }
            }

            if (!String.isBlank(response.transactionId)) {
                statusCodeList.put('transactionId', response.transactionId);
            }
            if (!String.isBlank(response.consumerId)) {
                statusCodeList.put('consumerId', response.consumerId);
            }
            if (!String.isBlank(response.referenceTransactionId)) {
                statusCodeList.put('referenceTransactionId', response.referenceTransactionId);
            }

            if (response.result != null && !String.isBlank(response.result.message)) {
                statusCodeList.put('result_message', response.result.message);
            }

            statusCodeList.put('sos_status', sosStatus);
        }

        return statusCodeList;
    }
}