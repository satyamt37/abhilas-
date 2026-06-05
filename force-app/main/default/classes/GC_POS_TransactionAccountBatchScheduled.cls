/*<!--
- @author  Clay Phillips
- @date    16 DEC 2024
- @group
-
- @description
- Used to schedule GC_POS_TransactionAccountBatch
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 16 DEC 2024     Clay Phillips                          Initial Creation
-->*/

public with sharing class GC_POS_TransactionAccountBatchScheduled implements Schedulable {
    //Main method of schedulable class
    public void execute(SchedulableContext sc) {
        //Create instance of transaction account batch and execute it using the default batch size of 200 records
        GC_POS_TransactionAccountBatch transactionAccountBatch = new GC_POS_TransactionAccountBatch(); 
        Database.executeBatch(transactionAccountBatch);
    }
}