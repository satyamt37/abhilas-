public with sharing class GC_CVA_AlertCFASOnMissingContactInfo {
    
    public static Id originationRTId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Origination').getRecordTypeId();
    public static Id queueId = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = 'CFAS-CatCVA-Origination' LIMIT 1].Id;
    public static void createCaseToCFASForMissingContactInfo(List<Id> oppIds) {
        
		List<Case> casesToInsert = new List<Case>();
        if(!oppIds.isEmpty()) {
            for(Opportunity obj: [SELECT Id, Dealer__c, AccountId, (SELECT Id FROM Cases__r WHERE Status = 'Open' AND type = 'Deal Review') FROM Opportunity WHERE Id IN : oppIds with user_mode]) {
                if(obj.Cases__r.isEmpty()) {
                    casesToInsert.add(createCase(obj));
                } else {
                    continue;
                }
            }
            if(!casesToInsert.isEmpty()) {
                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE); 
                try{
                    ssv.doInsert(casesToInsert);
                }catch(Exception e){
                    system.debug(e);
                }
            }
        }
    }
    
    public static Case createCase(Opportunity opp) {
        Case caseObj = new Case();
        caseObj.RecordTypeId = originationRTId;
        caseObj.OwnerId = queueId;
        caseObj.Type = 'Deal Review';
        caseObj.FPD_Office__c = 'CVA - Americas';
        caseObj.FPD_Division__c = 'CFAS';
        caseObj.CurrencyIsoCode = 'USD';
        caseObj.Opportunity__c = opp.Id;
        caseObj.Origin = 'Portal';
        caseObj.Status = 'Open';
        caseObj.Dealer_Name__c = opp.Dealer__c;
        caseObj.Country__c = 'US';
        caseObj.Subject = 'Missing CVA Contact Data';
        caseObj.Reason = 'New';
        caseObj.Priority = 'Medium';
        caseObj.AccountId = opp.AccountId;
        return caseObj;
    }
}