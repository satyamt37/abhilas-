global with sharing class PSE_Delete_Lead_Batch implements Database.Batchable<sObject>, Database.Stateful{
    global final List<lead> leads;
    global List<String> success = new List<String>();
    global List<String> failures = new List<String>();
    global PSE_Delete_Lead_Batch(list<lead> ld) {
        this.leads = ld;
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        Set<Id> ids = new Set<Id>();
        
        for(lead l : leads){
            ids.add( l.Id );
        }
        system.debug(ids);
        list<PSE_Setting__mdt> deleteSetting = [select Duration_in_Days__c from PSE_Setting__mdt where DeveloperName = 'Delete'];
        integer deleteThreshold = -2191;
        if (deleteSetting.size()>0){
            deleteThreshold = deleteSetting[0].Duration_in_Days__c.intValue();
        }
        return Database.getQueryLocator([select id, Inactive__c, ConvertedAccountId from lead 
                                            Where recordtypeid =: PSErecId and lastModifiedDate <: system.now().addDays(deleteThreshold)
                                                    and Inactive__c = true and isConverted = false and Accounts_Name__c = null
                                                    and Id IN: ids]);
    }
    global void execute(Database.BatchableContext BC, List<lead> leadList){
        deleteLeads(leadList);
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
        Batch_Job_Notification_Email__mdt emailList = [select Email__c from Batch_Job_Notification_Email__mdt where DeveloperName = 'Delete_Leads' limit 1];

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();  
        String[] toAddresses = emailList.email__c.split(';');//new String[] {jobObj.CreatedBy.Email};  
        mail.setToAddresses(toAddresses);  
        mail.setSubject('Delete Leads Status: ' + jobObj.Status);  
        mail.setHtmlBody('The batch Apex job processed ' + jobObj.TotalJobItems +  ' batches with '+ jobObj.NumberOfErrors + ' failures. <br/> ExtendedStatus: ' + jobObj.ExtendedStatus + '<br/>***Success Count: '+successCount +'<br/>***Leads Deleted: ' +successIds + '<br/>***Failure Count: '+failureCount + '<br/>***Failures: '+failureIds); 
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    public void deleteLeads(list<Lead> leads){
        list<Id> successList = new list<Id>();
        try{
            for (lead l: leads){
                successList.add(l.id);
            }
            delete leads;
        }catch (Exception e){
            failures.add(' Error: '+e.getMessage());
        }
        for (Id leadId: successList){
            success.add(leadId);
        }
        
    }
}