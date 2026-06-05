global class GC_CA_Web_PrepaidAccount implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable{
      List<String> errors = new List<String>();
   	  global void execute(SchedulableContext ctx){}
      global Database.QueryLocator start(Database.BatchableContext bc){
        String query= 'select id,Name,VAN__c,Effective_Start_Date__c,CurrencyIsoCode,Prepaid_Currency__c,Program_Name__c,Cat_Prepaid_Credit_Number__c,Email_to_send_Certificate__c,Dealer_Name__c,Prepaid_Credit_Amount__c,PAN__c,Account_Status__c,Account_AR_Country__c,Credit_Expiration_Date__c,TYSYS_Callout__c,Phone_Number__c from Account where recordtype.name = \'Virtual Account Type\' AND VAN__c = null AND TYSYS_Callout__c = false WITH USER_MODE Order By createddate desc LIMIT 500' ;

        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
    
        List<Account> scopeList = new List<Account> ();
        
        List<Account> accountsupdateList = new List<Account>();
        
        for(Account s:(List<Account>)scope)
        {
            scopeList.add(s);
            
            s.TYSYS_Callout__c = true;
            accountsupdateList.add(s);
        }
        //GC_CA_Web_PrepaidAccountcontroller controller = new GC_CA_Web_PrepaidAccountcontroller();
        String payload =  GC_CA_Web_PrepaidAccountcontroller.getAccounts(scopeList);
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();
        //request.setEndpoint('callout:GISDataPower_FPDMiddleware_CATcardPrepaid');
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_Requestvirtualacctnbrbycard').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        request.setEndpoint(endpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        
        request.setBody(payload);
        try {
            if(!Test.isRunningTest()){
            	response = http.send(request);
            }
            if(response.getStatusCode() == 200 && !accountsupdateList.isEmpty()){
            	SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE,accountsupdateList);
                accountsupdateList = securityDecision.getRecords();
                List< Database.SaveResult> sr = New List< Database.SaveResult>();  
                sr = Database.update(accountsupdateList, false);
                // update accountsupdateList; 
            }
        } catch(System.CalloutException e) {
            errors.add(e.getMessage());// added for fortify scan resolve
        }    
    
	}
    global void finish(Database.BatchableContext bc){
        
        //Query the AsyncApexJob object to retrieve the current job's information.
        AsyncApexJob apexJob = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                FROM AsyncApexJob WHERE Id =: BC.getJobId()];
        sendEmail(apexjob);
        
        List<Account> lstAccounts = [select id from Account where recordtype.name = 'Virtual Account Type' AND VAN__c = null AND TYSYS_Callout__c = false WITH USER_MODE Order By Name ASC];
       
        List<CronTrigger> jobsList = [SELECT Id, CronJobDetail.Name, CronJobDetail.Id,State FROM CronTrigger where CronJobDetail.Name = 'Prepaid account'];
        
        if(!lstAccounts.isEmpty()){
            if(jobsList.isEmpty()){
                //System.scheduleBatch(new GC_CA_Web_PrepaidAccount(), 'Prepaid account', 5);
            	//System.schedule('GC_CA_Web_PrepaidAccountSchedule', '0 05 * * * ?', new GC_CA_Web_PrepaidAccountSchedule()); 
            }
        }
        else{            
            for(CronTrigger cron: jobsList){
                System.abortJob(cron.Id);
            }
        }
    }
    
    
    //Moving the email method to private method US:69295
    private void sendEmail(AsyncApexJob apexjob){
        
        //Send an email to the Apex job's submitter notifying of job completion.
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddress = new String[] {apexJob.CreatedBy.Email};
        mail.setToAddresses(toAddress);
        mail.setSubject('Apex Job status is ' + apexJob.Status);
        mail.setPlainTextBody('The batch Apex job processed ' + apexJob.TotalJobItems + ' batches with '+ apexJob.NumberOfErrors + ' failures.');
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {mail};
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (!results.get(0).isSuccess()) {
            System.StatusCode statusCode = results.get(0).getErrors()[0].getStatusCode();
            String errorMessage = results.get(0).getErrors()[0].getMessage();
        }
    }

}