public class LEX_CollectionPaymentOptionsController {
    
    public LEX_CollectionPaymentOptionsController() {
        
    }
    
    public class CaseContractSelect {
        @AuraEnabled public string id {get;set;}
        @AuraEnabled public string caseId {get;set;}
        @AuraEnabled public string accId {get;set;}
        @AuraEnabled public string PaymentInfo {get;set;}
        @AuraEnabled public string ContractNumber {get;set;}
        @AuraEnabled public decimal PastDueTotal {get;set;}
        @AuraEnabled public decimal NetInvestment {get;set;}
        @AuraEnabled public date NextDueDate {get;set;}
        @AuraEnabled public date PromiseToPayDate {get;set;}
        @AuraEnabled public boolean CurrentContract {get;set;}
        @AuraEnabled public DateTime PaymentReceivedDate {get;set;}
        @AuraEnabled public string ReportableCollectionStatus {get;set;}
        @AuraEnabled public string PastDueMonths {get;set;}
        public CaseContractSelect(CaseContract__c cc) {               
        	id = cc.Id;
            caseId = cc.Case__c;
            accId = cc.Case__r.AccountId;
			PaymentInfo = cc.Name;
            ContractNumber  = cc.Contract__r.Name;
            PastDueTotal  = cc.Contract__r.Past_Due_Total__c;
            NetInvestment  = cc.Contract__r.Net_Investment__c;
            NextDueDate  = cc.Contract__r.Next_Due_Date__c;
            PromiseToPayDate  = cc.Promise_to_Pay_Date__c;
            CurrentContract  = cc.Current_Contract__c;
            PaymentReceivedDate  = cc.Payment_Received_Date__c;
            ReportableCollectionStatus  = cc.Contract__r.Reportable_Collection_Status__c;
            PastDueMonths  = cc.Contract__r.Past_Due_Months__c;               
        }
    }
    
    @AuraEnabled
    public static string clearSchedulePayment(List<String> CaseContracts,String caseId,String accId) {
        return DetachCaseConHandler.clearSchedulePayment(CaseContracts,caseId,accId);
    }
    
	@AuraEnabled
    public static List<CaseContractSelect> getCaseContracts(ID caseId) {
        System.debug('got here');
        List<CaseContract__c> cc = [select Id, Case__c, Case__r.AccountId, Name, Contract__r.Name, Contract__r.Past_Due_Total__c, 
                                    Contract__r.Net_Investment__c, Contract__r.Next_Due_Date__c, 
                                    Promise_to_Pay_Date__c, Current_Contract__c, Payment_Received_Date__c, 
                                    Contract__r.Reportable_Collection_Status__c, Contract__r.Past_Due_Months__c
                                   FROM CaseContract__c where Case__c =: caseId];
        List<CaseContractSelect> ccs = new List<CaseContractSelect>();
        for(CaseContract__c c : cc) {
            ccs.add(new CaseContractSelect(c));
        }
        System.debug(ccs);
        return ccs;
    }

}