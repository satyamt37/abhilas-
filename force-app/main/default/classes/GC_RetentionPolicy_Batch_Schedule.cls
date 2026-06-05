/*<!--
- @author  CAT FI Perficient
- @date    22 MAR 2023
- @group 
-
- @description
- This class is a schedular class for GC_RetentionPolicy_Batch 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 22 MAR 2023     CAT FI Perficient     				  Initial Creation 
-->*/

global class GC_RetentionPolicy_Batch_Schedule implements Schedulable {
   global void execute(SchedulableContext SC) {
      GC_RetentionPolicy_Batch btch = new GC_RetentionPolicy_Batch(); 
       Database.executeBatch(btch);
   }
}