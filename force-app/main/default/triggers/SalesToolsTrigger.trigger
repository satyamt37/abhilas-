trigger SalesToolsTrigger on Account_Mgmt__c (after update) {
    if(UtilityCRMService.isTriggerEnabled('SalesToolsTrigger')){
      return;
    }
	
	Map<Id,Account_Mgmt__c> oldAndNewAcctMap = new Map<Id,Account_Mgmt__c>();
	
	//Create an instance of the SalesToolHandler to perform the logic
	SalesToolHandler stHandler = new SalesToolHandler();
	// Check if the account has been changed.
	// If the account is changed add the old account
	// to the Map along with the Sales Tool record. 
	
	if(Trigger.isUpdate){
		for(Account_Mgmt__c stRec: Trigger.new){
			//system.debug('the value of Trigger.oldMap.get(stRec.id).Account__c is:'+Trigger.oldMap.get(stRec.id).Account__c);
			//system.debug('the value of Trigger.newMap.get(stRec.id).Account__c is:'+Trigger.newMap.get(stRec.id).Account__c);
			if(Trigger.oldMap.get(stRec.id).Account__c != Trigger.newMap.get(stRec.id).Account__c){
				oldAndNewAcctMap.put(Trigger.oldMap.get(stRec.id).Account__c,stRec);
			}
		}
		
		// Call the handler method if the map has at least one key value pair.
		//system.debug('the size of the oldAndNewAcctMap is:'+oldAndNewAcctMap.size());
		if(oldAndNewAcctMap!=null && oldAndNewAcctMap.size() > 0){
			stHandler.reparentSalesTool(oldAndNewAcctMap);
		}
	}	
}