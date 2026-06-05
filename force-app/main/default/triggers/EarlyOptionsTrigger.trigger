trigger EarlyOptionsTrigger on Early_Option__c (before insert, before update) {
    if(UtilityCRMService.isTriggerEnabled('EarlyOptionsTrigger')){
      return;
    }
    
    
    SET<Id> contractIds = new SET<Id>();
    for(Early_Option__c earlyOption : Trigger.new){
      contractIds.add(earlyOption.Contract__c);      
    }
    
    Date commencementDate;
    String advanceOrArrears;
    Map<Id, Contract_c__c> contract_map = new Map<Id, Contract_c__c>([Select id, currencyISOCode, Commencement_Date__c, Advance_or_Arrears__c from Contract_c__c where Id in :contractIds]);
    for(Early_Option__c record : Trigger.new)
    {
        commencementDate = (contract_map.get(record.Contract__c)).Commencement_Date__c;
        //JTM 11/3/16 - Change for ALM 1537
        if (commencementDate != null){
            record.Due_Date__c = commencementDate.addMonths(record.Term__c.intValue());
        }else{
            //This is an error condition
            record.addError('Commencement Date field on Contract cannot be null');
        }
        //JTM 11/2/16 - Change for ALM 1537
        //advanceOrArrears = (contract_map.get(record.Contract__c)).Advance_or_Arrears__c;
                
        //if (advanceOrArrears == 'Advance'){
        //    record.Due_Date__c = commencementDate.addMonths(record.Term__c.intValue());
        //}else if (advanceOrArrears == 'Arrears'){
        //    record.Due_Date__c = commencementDate.addMonths(record.Term__c.intValue() + 1);
        //}else{
            //This is an error condition
        //    record.addError('Advance or Arrears field on Contract cannot be null');
        //}
                
        if (Trigger.isInsert){
            //Update the currencyISOCode
            record.currencyISOCode = (contract_map.get(record.Contract__c)).currencyISOCode;
        }
    }
}