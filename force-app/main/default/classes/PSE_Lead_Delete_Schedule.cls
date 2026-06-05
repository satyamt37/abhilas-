global with sharing class PSE_Lead_Delete_Schedule implements schedulable{
    global PSE_Lead_Delete_Schedule() {}
    /*public static void scheduleDnB(){
        PSE_Inactivate_Lead_Schedule job = new PSE_Inactivate_Lead_Schedule();
        System.schedule('lead inactive job', '0 0 * * * ?', job);
    }*/
    global void execute(SchedulableContext cs){
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        list<PSE_Setting__mdt> deleteSetting = [select Duration_in_Days__c from PSE_Setting__mdt where DeveloperName = 'Delete'];
        integer deleteThreshold = -2191;
        if (deleteSetting.size()>0){
            deleteThreshold = deleteSetting[0].Duration_in_Days__c.intValue();
        }
        list<lead> leads =  [select id, Inactive__c, ConvertedAccountId from lead 
                                Where recordtypeid =: PSErecId and lastModifiedDate <: system.now().addDays(deleteThreshold)
                                        and Inactive__c = true and isConverted = false and Accounts_Name__c = null];
        PSE_Delete_Lead_Batch deleteBatch = new PSE_Delete_Lead_Batch(leads);
        if(!Test.isRunningTest()){
            database.executebatch (deleteBatch, 200);
        }
    }
}