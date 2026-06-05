trigger CreatePN on Event (after insert, after update) {
   
   //check for custom setting if it is enabled
   if(UtilityCRMService.isTriggerEnabled('CreatePN')){
        return;
   }
   
   if(!PublicNoteControler.isPNCreatedForEvent && trigger.isafter && (trigger.isInsert || trigger.isUpdate)){
       PublicNoteControler obj = new PublicNoteControler();
       obj.addPublicNoteForEvent(trigger.new,trigger.oldmap,trigger.isInsert,trigger.isUpdate);
       PublicNoteControler.setIsPNCreatedForEvent();
   } 
}