global class MergeAccountsBatchSch implements Schedulable{
    
    global void execute(SchedulableContext sc) {
   
         Integer batchSize = 10;
         
         String batchSizeStr = Label.Batch_size_for_account_merge;
         
         if(batchSizeStr != null &&  batchSizeStr != ''){
             batchSize = Integer.valueOf(batchSizeStr);
         }
         
         database.executebatch(new MergeAccountsBatch(),batchSize);

    }
  
}