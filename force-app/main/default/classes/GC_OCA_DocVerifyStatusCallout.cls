// Created by Aishwarya for new equifax document verification status callout
/*<!--
- @author  Perficient
- @date    24 JUNE 2025
- @group 
-
- @description
- This Class is used for verification status callout
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 24 JUNE 2025     CAT FI Perficient(Aishwarya Chinchkhede)          Initial Creation 
-->*/
public class GC_OCA_DocVerifyStatusCallout {
    public static final String TENANT_ID = 'caterpillar';
    public static final String APPLICATION_ID = 'caterpillar';

    public static GC_OCA_DocVerifyStatusResponseWrapper docVerificationStatusCallout(
        Online_Credit_Application__c ocaData,
        String idCheckSettings,
        String referenceTransactionId
    ) {
        String namedCred = 'callout:GISDataPower_FPDMiddleware_EID';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut').long_value__c;
        String addUrl = GP_Properties__c.getInstance('GC_US_Web_Doc_Status_Endpoint').long_value__c;
        String endpoint = namedCred + addEnv + addUrl;
        System.debug('ENDPOINT STATUS: ' + endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(GC_OCA_DocVerificationStatusRequestBody(ocaData, idCheckSettings, referenceTransactionId));

        Http http = new Http();
        HttpResponse response = http.send(req);

        System.debug('Request Body STATUS: ' + req.getBody());
         System.debug('Response Body STATUS: ' + response.getBody());

        return parseResponse(response.getBody());
    }

    public static String GC_OCA_DocVerificationStatusRequestBody(
        Online_Credit_Application__c ocaData,
        String idCheckSettings,
        String referenceTransactionId
    ) {
        GC_OCA_DocVerifyStatusRequestWrapper wrapper = new GC_OCA_DocVerifyStatusRequestWrapper();
        wrapper.transactionId = ocaData.Name;
        wrapper.consumerId = ocaData.Name;
        wrapper.referenceTransactionId = referenceTransactionId;
        wrapper.tenantId = TENANT_ID;
        wrapper.applicationId = APPLICATION_ID;

        return JSON.serialize(wrapper);
    }

    public static GC_OCA_DocVerifyStatusResponseWrapper parseResponse(String jsonResponse) {
        return (GC_OCA_DocVerifyStatusResponseWrapper) JSON.deserialize(jsonResponse, GC_OCA_DocVerifyStatusResponseWrapper.class);
    }

    public static Map<String, String> checkStatusCode(GC_OCA_DocVerifyStatusResponseWrapper response) {
        Map<String, String> statusCodeList = new Map<String, String>();

        if (response != null) {
            String sosStatus = 'Callout Failed';

            if (!String.isBlank(response.transactionId)) {
                statusCodeList.put('transactionId', response.transactionId);
            }
            if (!String.isBlank(response.referenceTransactionId)) {
                statusCodeList.put('referenceTransactionId', response.referenceTransactionId);
            }
            if (!String.isBlank(response.consumerId)) {
                statusCodeList.put('consumerId', response.consumerId);
            }

            if (response.status != null) {
                String code = response.status.statusCode;

                if (!String.isBlank(code)) {
                    statusCodeList.put('status_code', code);
                }
                if (!String.isBlank(response.status.message)) {
                    statusCodeList.put('status_message', response.status.message);
                }
                //Aishwarya added as part of story : 79945
                if (!String.isBlank(response.status.msg)) {
                    statusCodeList.put('status_msg', response.status.msg);
                }
                
                if (!String.isBlank(response.status.severity)) {
                    statusCodeList.put('severity', response.status.severity);
                }

                if (code == '200') {
                    sosStatus = 'Active';
                } else if (new Set<String>{ '400', '401', '403', '404' }.contains(code)) {
                    sosStatus = 'Inactive';
                }
            }

            statusCodeList.put('sos_status', sosStatus);

            if (response.details != null) {
                for (GC_OCA_DocVerifyStatusResponseWrapper.Detail detail : response.details) {
                    if (!String.isBlank(detail.key)) {
                        System.debug('details doc key: ' + detail.key);
                        statusCodeList.put(detail.key, detail.value);
                    }
                }
            }

            if (response.documentDetails != null) {
                statusCodeList.put('docNumber', response.documentDetails.docNumber);
                statusCodeList.put('issuer', response.documentDetails.issuer);
                statusCodeList.put('issueDate', response.documentDetails.issueDate);
                statusCodeList.put('expirationDate', response.documentDetails.expirationDate);
                statusCodeList.put('firstname', response.documentDetails.firstname);
                statusCodeList.put('middleName', response.documentDetails.middleName);
                statusCodeList.put('lastname', response.documentDetails.lastname);
                statusCodeList.put('addressLine1', response.documentDetails.addressLine1);
                statusCodeList.put('city', response.documentDetails.city);
                statusCodeList.put('state', response.documentDetails.state);
                statusCodeList.put('zip', String.valueOf(response.documentDetails.zip));
                statusCodeList.put('dateOfBirth', response.documentDetails.dateOfBirth);
                statusCodeList.put('sex', response.documentDetails.sex);
                statusCodeList.put('eyeColor', response.documentDetails.eyeColor);
                statusCodeList.put('height', String.valueOf(response.documentDetails.height));
                statusCodeList.put('weight', String.valueOf(response.documentDetails.weight));
                statusCodeList.put('endorsements', response.documentDetails.endorsements);
                statusCodeList.put('restrictions', response.documentDetails.restrictions);
                statusCodeList.put('docType', response.documentDetails.docType);
            }
            if(response.additionalErrorDetails != null){
                statusCodeList.put('errorType', response.additionalErrorDetails.errorType);               
            }
        }

        return statusCodeList;
    }
}