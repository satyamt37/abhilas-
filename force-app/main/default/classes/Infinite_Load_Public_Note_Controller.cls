public class Infinite_Load_Public_Note_Controller {
	
    @AuraEnabled
    public static list<Public_Note__c> getPnInfinite(ID accid, Integer intOffSet){
        Integer intoffsets = integer.valueof(intOffSet);
        list<Public_Note__c> pns = [Select id, Name ,comments__c,FPD_Asset__c,FPD_Asset__r.Name,Case__c,Case__r.CaseNumber,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Opportunity__r.Name,Note_Type__c,Customer_Survey__c,
                                    Contract__r.Name
                                    from Public_Note__c where Account__c = :accid order by Created_Date__c desc LIMIT 5 OFFSET : intoffsets];
        
        
        return pns;
    }
    
    @AuraEnabled
    public static integer countPN(ID accid){
        Integer PNCount;
        return PNCount = [Select count() from Public_Note__c where Account__c = :accid];
    }
    
    @AuraEnabled
    public static list<Public_Note__c> getpnss(ID accid){
        list<Public_Note__c> pns = [Select id, Name ,comments__c,FPD_Asset__c,FPD_Asset__r.Name,Case__c,Case__r.CaseNumber,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Opportunity__r.Name,Note_Type__c,Customer_Survey__c,
                                    Contract__r.Name
                                    from Public_Note__c where Account__c = :accid order by Created_Date__c desc];
        
        
        return pns;
    }
    
    @AuraEnabled
    public static list<Public_Note__c> getPNSSforCase(ID caseId){
        list<Public_Note__c> pns = [Select id, Name ,comments__c,FPD_Asset__c,FPD_Asset__r.Name,Case__c,Case__r.CaseNumber,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Opportunity__r.Name,Note_Type__c,Customer_Survey__c,
                                    Contract__r.Name, Account__r.Name
                                    from Public_Note__c where Case__c = :caseId order by Created_Date__c desc];
        
        
        return pns;
    }
    
    @AuraEnabled
    public static string getAccountId(ID caseId){
        Case c = [Select id, AccountId from Case where Id = :caseId];
        return c.AccountId;
    }
    
    @AuraEnabled
    public static list<Public_Note__c> deletePN(ID pnId, Id accid) {
        delete [select Id from public_note__c where ID = :pnId limit 1];
        list<Public_Note__c> pns = [Select id, Name ,comments__c,FPD_Asset__c,FPD_Asset__r.Name,Case__c,Case__r.CaseNumber,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Opportunity__r.Name,Note_Type__c,Customer_Survey__c,
                                    Contract__r.Name
                                    from Public_Note__c where Account__c = :accid order by Created_Date__c desc];
        
        
        return pns;
    }
    
    @AuraEnabled
    public static list<Public_Note__c> deletePNforCase(ID pnId, Id caseId) {
        delete [select Id from public_note__c where ID = :pnId limit 1];
        list<Public_Note__c> pns = [Select id, Name ,comments__c,FPD_Asset__c,FPD_Asset__r.Name,Case__c,Case__r.CaseNumber,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Opportunity__c,Opportunity__r.Name,Note_Type__c,Customer_Survey__c,
                                    Contract__r.Name
                                    from Public_Note__c where Case__c = :caseId order by Created_Date__c desc];
        
        
        return pns;
    }

    @AuraEnabled
    public static list<Public_Note__c> getPublicNotesForContracts(ID contractId){
        list<Public_Note__c> pns = [Select Id, Name ,Comments__c,Contract__c,Created_Date__c,Created_By_Name__c,Subject__c,Note_Type__c,
                                    Contract__r.Name, Account__r.Name, Account__c
                                    from Public_Note__c 
                                    where Contract__c = :contractId order by Created_Date__c desc];        
        return pns;
    }

    @AuraEnabled
    public static string getAccountIdForContract(ID contractId){
        Contract_c__c c = [Select Id, Account__c from Contract_c__c where Id = :contractId];
        return c.Account__c;
    }
}