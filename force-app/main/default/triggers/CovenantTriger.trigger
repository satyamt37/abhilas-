trigger CovenantTriger on Covenant__c (before insert) {
    if(UtilityCRMService.isTriggerEnabled('CovenantTriger')){
      return;
    }
    for(Covenant__c c : trigger.new){
        c.Covenant_Analyst__c = UserInfo.getuserId();
    }
}