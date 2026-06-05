trigger TA_MerchandiseProgramTrigger on TA_MerchandiseProgram__c (before update) {
    Set<Id> mpIds = new Set<Id>();
    Id devRecordTypeId = Schema.getGlobalDescribe().get('TA_MerchandiseProgram__c').getDescribe().getrecordtypeinfosbydevelopername().get('Merchandise_Program').getRecordTypeId();
      
    for (TA_MerchandiseProgram__c  mp : Trigger.new) {
     if(mp.RecordTypeId == devRecordTypeId )
        {
        TA_MerchandiseProgram__c  oldmp = Trigger.oldMap.get(mp.Id);
        if(mp.Variance_Type__c != oldmp.Variance_Type__c){
             for(TA_Merchandise_Settings__c mpSet :[select id from TA_Merchandise_Settings__c where Merchandise_Program__c=:mp.id])
             {
                mpIds.add(mpSet.id); 
             }
             List<TA_Merchandise_Settings__c > existSetting = [Select Id from TA_Merchandise_Settings__c where id =:mpIds];
             if(existSetting.size()>0)
              delete existSetting ;
        }  
       }          
    }
}