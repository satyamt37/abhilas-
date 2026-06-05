trigger Trigger_CNTR on Contract_c__c (
    before update,
    after update
) {
    // change test
    new MetadataTriggerHandler().run();
}