@isTest
private class LEX_NewCaseContractControllerTest {
	
    @testSetup
	static void setup() {
        //insert accounts 
        Account a = new Account();
        a.Name = 'Test Account';
        insert a;
        
        //insert a contract
        Contract_c__c c = new Contract_c__c();
        c.Name = '005-0072071-002';
        c.Account__c = a.Id;
        c.Active_Assets__c = 1;
        insert c;
        
        //insert a contract
        Contract_c__c c1 = new Contract_c__c();
        c1.Name = '005-0072071-003';
        c1.Active_Assets__c = 1;
        c1.Account__c = a.Id;
        insert c1;
        
        //insert a contract
        Contract_c__c c2 = new Contract_c__c();
        c2.Name = '005-0072071-004';
        c2.Account__c = a.Id;
        c2.Active_Assets__c = 0;
        insert c2;
        
        //insert new case   
        Case newCase = new Case();
        newCase.AccountId = a.Id;
        newCase.Subject = 'Case with contracts';
        newCase.Status = 'Open';
        newCase.Type = 'Collections';
        newCase.Origin = 'Email';
        insert newCase;
    }
    
    private static testMethod void testIsCaseClosed() {
        Case c = [select id from case limit 1];
        boolean rtrn = LEX_NewCaseContractController.isCaseClosed(c.Id);
        System.assert(!rtrn);
    }
    
    private static testMethod void testGetActiveCaseContracts() {
        Case c = [select id from case limit 1];
        List<Contract_c__c> cc = LEX_NewCaseContractController.getActiveCaseContracts(c.Id);
        System.assertEquals(cc.size(), 2);
        LEX_NewCaseContractController.SaveCaseContract(cc, c.Id);
        cc = LEX_NewCaseContractController.getActiveCaseContracts(c.Id);
        System.assertEquals(cc.size(), 0);
    }
    
    private static testMethod void testGetInActiveCaseContracts() {
        Case c = [select id from case limit 1];
        List<Contract_c__c> cc = LEX_NewCaseContractController.getInactiveCaseContracts(c.Id);
        System.assertEquals(cc.size(), 1);
        LEX_NewCaseContractController.SaveCaseContract(cc, c.Id);
        cc = LEX_NewCaseContractController.getInactiveCaseContracts(c.Id);
        System.assertEquals(cc.size(), 0);
    }
}