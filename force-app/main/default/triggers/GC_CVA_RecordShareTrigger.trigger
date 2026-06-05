/*
<!--
- @author  Perficient
- @date    20 July 2022
- @group 
-
- @description
- Trigger for listening to GC_CVA_Record_Share__e platform events.
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 20 July 2022    Perficient Assignment (Carl Thress)          Initial Creation 
-->
*/

trigger GC_CVA_RecordShareTrigger on GC_CVA_Record_Share__e (after insert) {
	GC_CVA_RecordShareTriggerHandler.handleRecordShares((List<GC_CVA_Record_Share__e>) Trigger.new);
}