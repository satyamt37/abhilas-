global class GC_CA_Web_UpdateVAN implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable{
    
    global void execute(SchedulableContext ctx){}
    global Database.QueryLocator start(Database.BatchableContext bc){
        Date lastDayOfPreviousMonth = System.today().toStartOfMonth().addDays(-1);
        String query= 'select id,Name,VAN__c,Effective_Start_Date__c,Credit_Expiration_Date__c,Account_Status__c,GC_CA_Virtual_Account_Status__c,Account_AR_Country__c from Account where recordtype.name = \'Virtual Account Type\' AND VAN__c != null AND Account_Status__c = \'ACTIVE\' AND (SOURCE__C = \'TSYS_VPP_US\' OR SOURCE__C = \'TSYS_VPP_CA\') AND Credit_Expiration_Date__c <= :lastDayOfPreviousMonth AND Available_Amount__c > 0 AND (Credit_Type__c = \'Misc. Prepaids\' OR Credit_Type__c = \'Rewards\') Order By Name ASC' ;
        
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        
        List<Account> scopeList = new List<Account> ();
        
        List<Account> accountsupdateList = new List<Account>();
        
        for(Account s:(List<Account>)scope)
        {
            scopeList.add(s);
            accountsupdateList.add(s);
        }
        System.debug('List size is'+scopeList.size());
        String payload =  GC_CA_Web_VANAccountController.getAccounts(scopeList);
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_Maintainvirtualacctnbrbycard').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        request.setEndpoint(endpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        
        request.setBody(payload);
        System.debug('Request@@@@@:'+request.getBody());
        try {
            if(!Test.isRunningTest()){
                response = http.send(request);
            }
            System.debug(response.toString());
            
            if(response.getStatusCode() == 200 && !accountsupdateList.isEmpty()){
                update accountsupdateList;    
            }
        } catch(System.CalloutException e) {
            System.debug('Callout error: '+ e.getMessage());
            System.debug(response.toString());
        }    
        
    }
    global void finish(Database.BatchableContext bc){

    }
    
}