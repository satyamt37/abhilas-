trigger LienSearchTrigger on Lien_Search__c (before insert, before update) {
     if(UtilityCRMService.isTriggerEnabled('LienSearchTrigger')){
      return;
    }
    LienSearchTriggerHandler handler = new LienSearchTriggerHandler();
    List<Lien_Search__c> liens = new List<Lien_Search__c>();
    
    for(Lien_Search__c lien:Trigger.new){
        if(lien.Contract__c != null || lien.Credit_App__c != null){
            liens.add(lien);
        }
    }
    if(!liens.isEmpty() || liens.size()>0){
        handler.populateAccount(liens);
    }           
}