/*
 *  Created By      :   Anupam Shrivastava
 *  Created Date    :   2025-10-31
 *  @description    :   This class schedules the Record Clean up Batch
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 2025-10-31     CAT FI Perficient ( Anupam Shrivastava)       Initial Creation
 */
public with sharing class GC_RecordCleanupBatchScheduler implements Schedulable {
    public GC_RecordCleanupBatchScheduler() {

    }

    public void execute(SchedulableContext sc) {
        // Execute the batch class
        GC_RecordCleanUpBatch batch = new GC_RecordCleanUpBatch();
        Database.executeBatch(batch, 2000);
    }
}