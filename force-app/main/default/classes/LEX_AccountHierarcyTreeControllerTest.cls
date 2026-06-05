@isTest
private class LEX_AccountHierarcyTreeControllerTest {
	
    @testSetup
	static void setup() {
		//insert accounts 
        Account a = new Account();
        a.Name = 'Test Parent Account';
        insert a;
        Account a1 = new Account();
        a1.Name = 'Test Child Account 1';
        a1.ParentId = a.Id;
		Account a2 = new Account();
        a2.Name = 'Test Child Account 2';
        a2.ParentId = a.Id;
        insert a1;
        insert a2;
        Account a3 = new Account();
        a3.Name = 'Test Nested Child Account';
        a3.ParentId = a2.Id;
        a3.AccountNumber = '12335';
        a3.Account_Classification_TSYS__c = 'Test Classification';
        a3.Last_Payment_Date_AFI_TSYS__c = date.today();
        a3.Credit_Limit__c = 1000000;
        a3.Outstanding_Balance__c = 0;
        insert a3;
	}
    
    private static testMethod void testHierarchy() {
        Account a = [select id from Account where name = 'Test Parent Account'];
        Integer sz = Lex_AccountHierarcyTreeController.getHierarcy(a.Id).size();
        System.debug(sz == 2);
        a = [select id from Account where name = 'Test Child Account 1'];
        sz = Lex_AccountHierarcyTreeController.getHierarcy(a.Id).size();
        System.debug(sz == 0);
        a = [select id from Account where name = 'Test Nested Child Account'];
        sz = Lex_AccountHierarcyTreeController.getHierarcy(a.Id).size();
        System.debug(sz == 1);
    }
}