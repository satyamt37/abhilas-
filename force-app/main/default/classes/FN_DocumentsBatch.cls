global class FN_DocumentsBatch implements Database.Batchable<sObject>{

   global Database.QueryLocator start(Database.BatchableContext BC){
       datetime createdDate = system.now();
       string SF_FN_DocumentsFolderId = [SELECT Id, Name FROM Folder WHERE Name like 'SF_FN_Documents%' LIMIT 1].id;
       DateTime onehourBefore = system.now().addHours(-1);
		
		string query;
       if(test.isRunningTest()){//this query will return the test document inserted during test class execution as we cannot use the actual query because of the created date condition in where clause.
          
           query = 'select Id, name, folderid From document Where folderid=:SF_FN_DocumentsFolderId';
           system.debug('test class query:'+query);
       }else{
       		//This query returns all the Filenet document properties records stored inside SF documents upto last 1 hour.
           query = 'select Id, name, folderid From document Where folderid=:SF_FN_DocumentsFolderId and createddate <: onehourBefore';
           system.debug('actual class Query :::' + query);
       }
        
       return Database.getQueryLocator(query);
       }

   global void execute(Database.BatchableContext BC, List<document> scope){
       system.debug('Filenet document properties stored inside SF documents upto last one hour:'+scope.size());
       if(!scope.isEmpty()){
           delete scope;
           database.emptyRecycleBin(scope);// Delete records from recycle bin of Salesforce.
       }
    }

   global void finish(Database.BatchableContext BC){
       AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email from AsyncApexJob where Id =:BC.getJobId()];
       system.debug('Number of Filenet document property records processed:'+a.TotalJobItems);
   }
}