/**
 * class to build a request and make a callout to DW and receive all CVA eligible models in response
 * 
 * @author Perficient
 * @date 7/15/2024
*/
public with sharing class GC_CVA_EligibleModelsCallout implements Database.AllowsCallouts {
    /*******************************************************************************************************
    * @description AuraEnabled method that recieves the request from the LWC component and returns the results of the callout
    * @param oppId string with the transaction ID of the request. Should be the CVA Reference Number if it exists, otherwise a random number
    * @return a ModelResponse object with all eligible models
    */
    @AuraEnabled
    public static ModelResponse getEligibleModels(String oppId){
        try {
            ModelResponse response = doModelCallout(oppId);
            if(response.message == 'Success') { //This message is returned if the callout was successful, otherwise an error message will be in this field
                return response;
            } else {
                System.debug(response);
                throw new AuraHandledException(response.message);
            }
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /*******************************************************************************************************
    * @description a private method that is called by the class's public method to make the actual callout to the eligible model API
    * @param trId string with the transaction ID of the request. Should be the CVA Reference Number if it exists, otherwise a random number
    * @return a ModelResponse object with all eligible models
    */
    private static ModelResponse doModelCallout(String oppId) {
        ModelRequest req = new ModelRequest();
        if(oppId != null) {
            Opportunity opp = [SELECT Id, CVA_Reference_Number_Auto__c FROM Opportunity WHERE Id = :oppId WITH USER_MODE];
            req.transactionId = opp.CVA_Reference_Number_Auto__c;
        } else {
            req.transactionId = String.valueOf(Integer.valueOf(Math.random() * 1000));
        }
        req.dwhInstance = GC_CVA_Utilities.getSetting('Setting', 'models_callout_instance', 'GC_CVA_EligibleModelsCallout');
        
        ModelResponse result = new ModelResponse();

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String endpoint = GC_CVA_Utilities.getSetting('Setting', 'models_callout_endpoint', 'GC_CVA_EligibleModelsCallout');
        String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'models_callout_timeout', 'GC_CVA_EligibleModelsCallout');
		Integer timeoutValue = (timeoutString != null) ? Integer.valueOf(timeoutString) : 30000;
        request.setMethod('POST');
        request.setBody(JSON.serialize(req));
        request.setTimeout(timeoutValue);
        request.setEndpoint(endpoint);
        System.debug('Request body: ' + JSON.serializePretty(req));
        System.debug('Request: ' + request);

        HttpResponse response = http.send(request);
        System.debug('got response? ' + JSON.serializePretty(JSON.deserializeUntyped(response.getBody())));
        
        String jsonStr = response.getBody();  

        Integer resStatusCode = response.getStatusCode();
        System.debug(jsonStr);
        if (String.isNotBlank(response.getBody())){
            result = (ModelResponse)JSON.deserialize(jsonStr,ModelResponse.class);
        }
        return result;
    }

    public inherited sharing class ModelRequest {
        String transactionId;
        String dwhInstance;
    }

    public inherited sharing class ModelResponse {
        @AuraEnabled
        public List<String> models;
        @AuraEnabled
        public Integer numberOfModels;
        @AuraEnabled
        public String code;
        @AuraEnabled
        public String severity;
        @AuraEnabled
        public String message;
    }
}