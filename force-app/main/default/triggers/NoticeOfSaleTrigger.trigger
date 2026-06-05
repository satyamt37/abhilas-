trigger NoticeOfSaleTrigger on Notice_of_Sale__c (After insert) {
    if(UtilityCRMService.isTriggerEnabled('NoticeOfSaleTrigger')){
      return;
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){    
    NoticeOfSaleHandler nosObj=new NoticeOfSaleHandler();    
    nosObj.createCases(Trigger.new);
        }
    }
}