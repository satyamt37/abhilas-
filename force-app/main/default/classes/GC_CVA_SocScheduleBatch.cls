global with sharing class GC_CVA_SocScheduleBatch implements schedulable {
    global void execute(SchedulableContext cs){
        list<Preventative_Maintenance__c> pmList = [select id, SOC_Manual_Name__c,
                                                        name, Interval_sequence__c, Interval_Name__c, Asset__r.Agreement_Type__c, 
                                                        SOC_Link__c, SOC_Processed__c, SOC_Error__c, asset__r.SerialNumber__c, SOC_Error_Message__c
                                                        from Preventative_Maintenance__c where SOC_Processed__c = false 
                                                        and SOC_Error_Message__c != 'Manual not found' and SOC_Error_Message__c != 'Interval Sequence = 0' 
                                                        limit 10000];

        GC_CVA_SOC_Batch socBatch = new GC_CVA_SOC_Batch(pmList);
        //if(!Test.isRunningTest() && tokenResult.isError != true){
            database.executebatch (socBatch, 75);
        //}
    }
}