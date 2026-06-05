trigger DealDetailTrigger on Deal_Detail__c (before insert, before update) {
    if(UtilityCRMService.isTriggerEnabled('DealDetailTrigger')){
      return;
    }
    DealTriggerHandler handler = new DealTriggerHandler();
    
    List<Deal_Detail__c> newDeals = new List<Deal_Detail__c>();
            for(Deal_Detail__c newDeal:Trigger.new){
                if(newDeal.Deal__c != null){
                    newDeals.add(newDeal);
                }
            }
            handler.updateDealCurrency(newDeals);
}