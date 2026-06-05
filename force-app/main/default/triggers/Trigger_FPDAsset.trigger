trigger Trigger_FPDAsset on Asset__c (
    before insert, 
    after insert, 
    before update, 
    after update, 
    after delete 
) {
    new MetadataTriggerHandler().run();
}