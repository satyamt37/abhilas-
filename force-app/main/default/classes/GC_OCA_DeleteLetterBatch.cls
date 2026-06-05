/**
 * Batch class to delete PDF(letter) older than 1 day
 * @author CAT
 * @date 08/06/2022
 */
global class GC_OCA_DeleteLetterBatch implements Database.Batchable<sObject>,Schedulable {
    String qry;
    public GC_OCA_DeleteLetterBatch()
    {
            qry= 'SELECT Id FROM Online_Credit_Application__c ';
    }
    public GC_OCA_DeleteLetterBatch(Id ocaid)
    {
            qry= 'SELECT Id FROM Online_Credit_Application__c  where id :ocaid';
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        if(test.isRunningTest()){
            return Database.getQueryLocator('SELECT Id FROM Online_Credit_Application__c ');
        }
        return Database.getQueryLocator(qry);
    }
 	global void execute(SchedulableContext SC) {
        Database.executeBatch(new GC_OCA_DeleteLetterBatch(),200);
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        system.debug('Execute Batch');
        Set<Id> contentVersionId = new Set<Id>();
        Set<Id> myIds = new Set<Id>();
        List<Online_Credit_Application__c> pdfToDelete = (List<Online_Credit_Application__c>)scope;
       
        for(Online_Credit_Application__c cv:pdfToDelete)
        {
              contentVersionId.add(cv.id);
        }
        
        List<contentDocumentLink> cdl = [select id,ContentDocumentId  from contentDocumentLink where LinkedEntityId in : contentVersionId];
        for(contentDocumentLink c:cdl)
        {
            myIds.add(c.ContentDocumentId);
        }
        List<ContentDocument> cd = [select id from ContentDocument where id in :myIds  and title Like '%OCA%' and ContentModifiedDate <= YESTERDAY];
        if(!cd.isEmpty()){
        system.debug('Delete===>'+cd);
            delete cd;
        }
    }
    
    global void finish(Database.BatchableContext BC) {
    }
}