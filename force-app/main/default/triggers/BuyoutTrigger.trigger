trigger BuyoutTrigger on Buyout__c (before insert) {

    SET<Id> contractIds = new SET<Id>();
    for(Buyout__c buyout : trigger.new){
      contractIds.add(buyout.Contract__c);      
    }
    Map<Id,Contract_c__c> mapTemp = new Map<Id,Contract_c__c>([SELECT Id,CurrencyIsoCode from Contract_c__c where Id =: contractIds]);
    for(Buyout__c buyout : trigger.new){
      buyout.currencyIsoCode = mapTemp.get(buyout.Contract__c).CurrencyIsoCode;   
    }
}