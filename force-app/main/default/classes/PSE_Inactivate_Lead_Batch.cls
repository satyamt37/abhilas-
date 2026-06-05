global with sharing class PSE_Inactivate_Lead_Batch implements Database.Batchable<sObject>, Database.Stateful {
    global List<String> success = new List<String>();
    global List<String> failures = new List<String>();
    global final List<lead> leads;
    global PSE_Inactivate_Lead_Batch( list<lead> ld ){
        this.leads = ld;
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        Set<Id> ids = new Set<Id>();
        
        for(lead l : leads){
            ids.add( l.Id );
        }
        list<PSE_Setting__mdt> inactiveSetting = [select Duration_in_Days__c from PSE_Setting__mdt where DeveloperName = 'Inactive'];
        integer inactiveThreshold = -426;
        if (inactiveSetting.size()>0){
            inactiveThreshold = inactiveSetting[0].Duration_in_Days__c.intValue();
        }
        system.debug(ids);
        return Database.getQueryLocator([select id, Inactive__c from lead 
                                            Where recordtypeid =: PSErecId and lastModifiedDate <: system.now().addDays(inactiveThreshold)
                                                    and Lead_Status__c != 'Qualified' and id in: ids]);
    }
    global void execute(Database.BatchableContext BC, List<lead> leadList){
        inactivateLeads(leadList);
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
        Batch_Job_Notification_Email__mdt emailList = [select Email__c from Batch_Job_Notification_Email__mdt where DeveloperName = 'Inactivate_Leads' limit 1];

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();  
        String[] toAddresses = emailList.email__c.split(';');//new String[] {jobObj.CreatedBy.Email};  
        mail.setToAddresses(toAddresses);  
        mail.setSubject('Inactivate Leads Status: ' + jobObj.Status);  
        mail.setHtmlBody('The batch Apex job processed ' + jobObj.TotalJobItems +  ' batches with '+ jobObj.NumberOfErrors + ' failures. <br/> ExtendedStatus: ' + jobObj.ExtendedStatus + '<br/>***Success Count: '+successCount +'<br/>***Leads Inactivated: ' +successIds + '<br/>***Failure Count: '+failureCount + '<br/>***Failures: '+failureIds); 
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    public void inactivateLeads(list<Lead> leads){
        list<Id> successList = new list<Id>();
        for (lead l: leads){
            l.Inactive__c = true;
            successList.add(l.Id);
        }
        try{
            update leads;
        }catch(Exception e){
            failures.add(' Error: '+e.getMessage());
        }
        for (Id leadId: successList){
            success.add(leadId);
        }
    }
}