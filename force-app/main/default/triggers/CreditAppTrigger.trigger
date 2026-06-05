trigger CreditAppTrigger on Credit_App__c (before insert, after insert, after update) {
    if(UtilityCRMService.isTriggerEnabled('CreditAppTrigger')){
      return;
    }
    CreditAppTriggerHandler handler = new CreditAppTriggerHandler();
    
    if(Trigger.isbefore){
        handler.populateBlanketLienExpiryDate(trigger.new);
    } 
    
    if(Trigger.isafter){
        List<Credit_App__c> lstCApps = new List<Credit_App__c>();
                    for(Credit_App__c cApps:Trigger.new){
                    if(cApps.CurrencyIsoCode != null){
                        lstCApps.add(cApps);
                    }
                }
                
                handler.udpateDealCurrency(lstcapps);
    }
             
}