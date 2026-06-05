trigger ManagedAsstCmdTrigger on Managed_Asset_Command__c (before delete) {
    List<PL_MMT_Setting__mdt> settings = [SELECT DisableDelSchedCmdTrigger__c
                                          FROM PL_MMT_Setting__mdt WHERE DeveloperName='Default_MMT_Setting' LIMIT 1];
    
    if(!settings[0].DisableDelSchedCmdTrigger__c && 
       !System.isQueueable() &&
       Trigger.isBefore && Trigger.isDelete){
        //TODO: could we capture the database saveresult if we do this after the delete?
        GC_Utility.DetailedResponse resp;
           //bollit commented for ALM 2712 since this this trigger is not in production commented //
        Map<Id, GC_Utility.DetailedResponse> respMap = LEX_PL_DetailController.cancelSchedules(Trigger.oldMap);
        for(Managed_Asset_Command__c mac : Trigger.old){
        	resp = respMap.get(mac.Id);
            if( !resp.isSuccess ){
            	mac.addError(resp.message);
        	}
        }
    }
    
}