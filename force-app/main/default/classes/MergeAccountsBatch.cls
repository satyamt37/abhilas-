global class MergeAccountsBatch implements Database.Batchable<sObject>, Database.Stateful{
    
   global List<String> success = new List<String>();
   global List<String> failures = new List<String>();
   
   global Database.QueryLocator start(Database.BatchableContext BC){
       string query = 'Select id, Is_to_be_merged__c, Merge_Account_With__c From Account ';
       query = query + 'Where Is_to_be_merged__c=true and Merge_Account_With__c != null';
       system.debug('*****query: ' + query);
       return Database.getQueryLocator(query);
   }

   global void execute(Database.BatchableContext BC, List<Account> accountList){
       system.debug('******accountList.size(): '+accountList.size());
        List<Id> referenceIds = new List<Id>();
        Map<Id,Id> accountMap = new Map<Id,Id>();
        List<Account> accToUpdateMain = new List<Account>();
        list <Id> acctId = new list<id>();
        for (Account a:accountList)
		{
		    acctId.add(a.Id);
		    acctId.add(a.Merge_Account_With__c);
		}
        list<AccountContactRelation> acRel = [select id, contactid, accountId, isDirect from AccountContactRelation 
                                      	where accountId IN: acctId and isDirect = false];
        system.debug('deleted acRel = ' + acRel);
        delete acRel;
        
        for(Account accObj: accountList){
            if(accObj.Is_to_be_merged__c && accObj.Merge_Account_With__c != null){
                referenceIds.add(accObj.Merge_Account_With__c);
                accountMap.put(accObj.Merge_Account_With__c, accObj.Id);
                try{
	                system.debug('*******accObj: '+accObj +'******accObj.Merge_Account_With__c: '+accObj.Merge_Account_With__c);
	                Database.MergeResult results = Database.merge(accObj,accObj.Merge_Account_With__c);
	                if(!results.isSuccess()){
	                    for(Database.Error error: results.getErrors()){
	                        failures.add(accObj.id + ' Error: '+error.getMessage());
	                    }
	                }
	                accObj.Is_to_be_merged__c = false;
	                accObj.Merge_Account_With__c = null;
	                accToUpdateMain.add(accObj);
                }
                catch(Exception e){
                    failures.add(accObj.id + ' Error: '+e.getMessage());
                }   
            }
        }
        
        if(accToUpdateMain != null && accToUpdateMain.size() > 0){
            update accToUpdateMain;
        }
        
        for(Account accObj : accToUpdateMain){
            success.add(String.valueOf(accObj.id));
        }
   }

   global void finish(Database.BatchableContext BC){
       system.debug('*******Success!!' + success);
       
       Integer successCount = success.size();
       Integer failureCount = failures.size();
       
       system.debug('*******successCount' + successCount + '********failureCount: '+failureCount);
       
       String successIds = '';
       String failureIds = '';
       
       for(String IdStr: success){
           successIds = successIds + IdStr + ', ';
       }
       if(successIds.length() > 2)
           successIds = successIds.substring(0,successIds.length()-2);
       successIds = '(' + successIds + ')';
       system.debug('*******successIds: '+successIds);
       
       for(String IdStr: failures){
           failureIds = failureIds + '<br/>' + IdStr + '<br/>';
       }
       if(failureIds.length() > 2)
           failureIds = failureIds.substring(0,failureIds.length()-2);
       //failureIds = '(' + failureIds + ')';
       system.debug('*******failureIds: '+failureIds);
       
       AsyncApexJob jobObj = [Select Id, Status, NumberOfErrors, JobItemsProcessed,  TotalJobItems, CreatedBy.Email, ExtendedStatus from AsyncApexJob where Id = :BC.getJobId()];  
       Batch_Job_Notification_Email__mdt emailList = [select Email__c from Batch_Job_Notification_Email__mdt where DeveloperName = 'Account_Merge' limit 1];
       
       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();  
       String[] toAddresses = emailList.email__c.split(';');//new String[] {jobObj.CreatedBy.Email};  
       mail.setToAddresses(toAddresses);  
       mail.setSubject('BatchJob Account Merge Status: ' + jobObj.Status);  
       mail.setHtmlBody('The batch Apex job processed ' + jobObj.TotalJobItems +  ' batches with '+ jobObj.NumberOfErrors + ' failures. <br/> ExtendedStatus: ' + jobObj.ExtendedStatus + '<br/>***Success Count: '+successCount +'<br/>***Accounts Merged: ' +successIds + '<br/>***Failure Count: '+failureCount + '<br/>***Failures: '+failureIds); 
       Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
   }
    
}