/*
<!--
- @author  Perficient
- @date    23 October 2025
- @group 
-
- @description
- Trigger for listening to GC_CVA_DocusignEnvelope__e platform events.
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 23 October 2025    Perficient Assignment (Carl Thress)          Initial Creation 
-->
*/
trigger GC_CVA_DocusignEnvelopeTrigger on GC_CVA_DocusignEnvelope__e (after insert) {
    GC_CVA_DocusignEnvelopeTriggerHandler.handleInserts((List<GC_CVA_DocusignEnvelope__e>) Trigger.new);
}