global with sharing class PSE_Inactivate_Lead_Schedule implements schedulable{
    global PSE_Inactivate_Lead_Schedule() {}
    /*public static void scheduleDnB(){
        PSE_Inactivate_Lead_Schedule job = new PSE_Inactivate_Lead_Schedule();
        System.schedule('lead inactive job', '0 0 * * * ?', job);
    }*/
    global void execute(SchedulableContext cs){
        ID PSErecId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('PSE Lead').getRecordTypeId();
        list<PSE_Setting__mdt> inactiveSetting = [select Duration_in_Days__c from PSE_Setting__mdt where DeveloperName = 'Inactive'];
        integer inactiveThreshold = -426;
        if (inactiveSetting.size()>0){
            inactiveThreshold = inactiveSetting[0].Duration_in_Days__c.intValue();
        }
        list<lead> leads =  [select id, Inactive__c, Lead_Inactive_Timestamp__c from lead 
                                    Where recordtypeid =: PSErecId and lastModifiedDate <: system.now().addDays(inactiveThreshold)
                                            and Lead_Status__c != 'Qualified'];
        PSE_Inactivate_Lead_Batch inactiveBatch = new PSE_Inactivate_Lead_Batch(leads);
        if(!Test.isRunningTest()){
            database.executebatch (inactiveBatch, 200);
        }
    }
}