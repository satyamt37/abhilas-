global with sharing class SetupAuditTrailBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful{
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        
        string query = '';
        if(!Test.isRunningTest()){
            
            query = 'SELECT Id, Action, CreatedBy.Name, CreatedDate, Display FROM SetupAuditTrail WHERE CreatedDate = Yesterday';
        }
        else {
            query = 'SELECT Id, Action, CreatedBy.Name, CreatedDate, Display FROM SetupAuditTrail LIMIT 1';
        }
        
        System.debug(query);
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<sObject> scope){
        Admin_Setting__c myCS1 = Admin_Setting__c.getValues('Dynatrace Token');
		String myCCVal = myCS1.text_value__c;
        List<SetupAuditTrail> scopeList = new List<SetupAuditTrail> ();
        for(SetupAuditTrail s:(List<SetupAuditTrail>)scope)
        {
              scopeList.add(s);
        }
        
        System.debug('List size is'+scopeList.size());
        
        String payload = JSON.Serialize(scopeList);
        
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();
        request.setEndpoint('callout:Dynatrace');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('Authorization', 'Api-Token ' + myCCVal);
        request.setmethod('POST');
        request.setTimeout(120000);
        request.setBody(payload);
        System.debug('Request:'+request.getBody());
        try {
            response = http.send(request);
            System.debug(response.toString());
        } catch(System.CalloutException e) {
            System.debug('Callout error: '+ e.getMessage());
            System.debug(response.toString());
        }
    }
    global void finish(Database.BatchableContext bc){
        
    }    
}