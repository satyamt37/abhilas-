global class GC_TemporaryFileDeletion_Batch implements Database.Batchable<sObject>,Schedulable{
     public void execute(SchedulableContext sc)
    {
        Database.executeBatch(new GC_TemporaryFileDeletion_Batch(), 200);
   }
     public Database.QueryLocator start(Database.BatchableContext context)
    {
        System.debug('return list ');
        String doclist='Select Id from Document where Name  like \'%LLportalPDF%\' and createdDate  <= YESTERDAY';
        System.debug('return list '+doclist);
        return Database.getQueryLocator(doclist);
        
    }
    public void execute(Database.BatchableContext context, List<Document> recordlist)
    {
         //List<Document> docs = new List<Document>();
        System.debug('Inside execute method ');
        System.debug('recordList: '+recordlist);

        delete recordlist;
    }
    public void finish(Database.BatchableContext context) {
    }

   
}