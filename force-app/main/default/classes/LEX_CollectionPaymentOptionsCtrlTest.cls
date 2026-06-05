@isTest
private class LEX_CollectionPaymentOptionsCtrlTest {
	
    static testMethod void checkCaseContracts() {
    	//insert accounts 
        Account a = new Account();
        a.Name = 'Test Account';
        insert a;
        
        //insert a contract
        Contract_c__c c = new Contract_c__c();
        c.Name = '005-0072071-002';
        c.Account__c = a.Id;
        insert c;
        
        //insert new case   
        Case newCase = new Case();
        newCase.AccountId = a.Id;
        newCase.Status = 'Open';
        newCase.Type = 'Contract Modification';
        newCase.Origin = 'Email';
        insert newCase;
        
        //query CaseContract should return 0
        List<LEX_CollectionPaymentOptionsController.CaseContractSelect> ccs = LEX_CollectionPaymentOptionsController.getCaseContracts(newCase.Id);
       	System.assert(ccs.size()==0);
        //insert new CaseContract
        CaseContract__c cc = new CaseContract__c();
        cc.Case__c = newCase.Id;
        cc.Contract__c = c.Id;
        insert cc;
        //insert one case contract and query to confirm 1 case contract
        ccs = LEX_CollectionPaymentOptionsController.getCaseContracts(newCase.Id);
       	System.assert(ccs.size()==1);
    }
}