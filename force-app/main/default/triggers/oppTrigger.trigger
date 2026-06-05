trigger oppTrigger on Opportunity (before insert, after Update) {
    
    if(Trigger.isAfter && Trigger.isUpdate){
        Map<Id,Opportunity> newQuoteAppOpps = new Map<Id,Opportunity>();
        Map<Id,Opportunity> oldQuoteAppOpps = new Map<Id,Opportunity>();
        List<Id> oppsNewTranStatus = new List<Id>();
        for(Id key:trigger.NewMap.keySet()){
            if(trigger.NewMap.get(key).LeadSource == 'Mobile Quote App'){
                newQuoteAppOpps.put(key,trigger.NewMap.get(key));
                oldQuoteAppOpps.put(key,trigger.oldMap.get(key));
            }
            //new functionality to find any oppty where CapitalStream transaction changed
            //so we can accordingly update any associated Online Credit Applications (OCA)
            if(trigger.NewMap.get(key).Transaction_Decision_Type__c != trigger.OldMap.get(key).Transaction_Decision_Type__c) {
                //check for updated CapitalStream transaction and if so add oppty to map
                oppsNewTranStatus.add(key);
            }
        }
        //check for empty oppty list where CapitalStream transaction changed
        if(oppsNewTranStatus.size() > 0) {
            //send opptys to helper function to update OCA status
            oppTriggerHelper.updateOCAStatus(oppsNewTranStatus);
        }
        if(newQuoteAppOpps.size() >0){
            TA_Cls_OppTriggerHelper.updateOppShare(newQuoteAppOpps, oldQuoteAppOpps);
            TA_Cls_OppTriggerHelper.updateOppLineItems(newQuoteAppOpps, oldQuoteAppOpps);
        } 
    }
    //ALM 2476
    /*if(Trigger.isBefore && Trigger.isInsert){
        TA_Cls_OppTriggerHelper.updateForeCastToPipeplineForNewOpportunities(TRigger.new);
    }*/
}