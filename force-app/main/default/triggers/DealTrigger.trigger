trigger DealTrigger on Deal__c (before insert, after insert, before update, after update) {
    if(UtilityCRMService.isTriggerEnabled('DealTrigger')){
      return;
    }
    DealTriggerHandler handler = new DealTriggerHandler();
       
    if(Trigger.isInsert){
        if(Trigger.isBefore){
                
            List<Deal__c> newDeals = new List<Deal__c>();
                for(Deal__c newDeal:Trigger.new){
                if(newDeal.Opportunity__c != null){
                    newDeals.add(newDeal);
                }
            }
            handler.updateDeal(newDeals);
        }
        if(Trigger.isAfter){
            List<Deal__c> newDeals = new List<Deal__c>();
            for(Deal__c newDeal:Trigger.new){
                if(newDeal.Opportunity__c != null){
                    newDeals.add(newDeal);
                }
            }
            handler.createDealDetail(newDeals);
        }
    }
                
    if(Trigger.isUpdate){
        if(Trigger.isBefore){
            List<Deal__c> fundedDeals = new List<Deal__c>();
            List<Deal__c> auditDeals = new List<Deal__c>();
            List<Deal__c> addedApp = new List<Deal__c>();
            
            for (Deal__c newDeal:Trigger.new)
            {
                Deal__c oldDeal = Trigger.oldmap.get(newDeal.Id);
                
                if(newDeal.Opportunity__c != null && oldDeal.Opportunity__c != newDeal.Opportunity__c){
                    addedApp.add(newDeal);
                }
                if(oldDeal.Deal_Status__c != 'Funded' && newDeal.Deal_Status__c == 'Funded'){
                    fundedDeals.add(newDeal);
                }
                if(oldDeal.Deal_Status__c != 'Document Audit' && newDeal.Deal_Status__c == 'Document Audit'){  
                    auditDeals.add(newDeal);
                }
                if(oldDeal.Opportunity__c != null && (newDeal.Opportunity__c != oldDeal.Opportunity__c)){
                    newDeal.addError('Cannot change apps. Close Deal and Create a new Deal on the Opportunity');
                }
            }
            handler.checkCaseStatus(fundedDeals);
            handler.createDealCases(auditDeals);
            handler.updateDeal(addedApp);
        }
        
        if(Trigger.isAfter){

            List<Deal__c> newDeals = new List<Deal__c>();
            List<Deal__c> CaDeals = new List<Deal__c>();
            
            for(Deal__c newDeal:Trigger.new){
			    Deal__c oldDeal = Trigger.oldmap.get(newDeal.Id);
                if(newDeal.Opportunity__c != null && oldDeal.Opportunity__c == null){
                    newDeals.add(newDeal);
                }
            }
            handler.createDealDetail(newDeals);
            
            for(Deal__c newDeal:Trigger.new){
            
            Deal__c oldDeal = Trigger.oldmap.get(newDeal.Id);
                if(oldDeal.Deal_Status__c != 'Funded' && newDeal.Deal_Status__c == 'Funded'){
                    CaDeals.add(newDeal);
                }
            }
            //handler.createCaDealFunded(CaDeals);
        }
    }
}