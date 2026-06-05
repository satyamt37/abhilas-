@isTest
private class RelatedRecieptsTest {
	@isTest
    static void TestMethod1() {
        Account acct = new Account(
            Name = 'Test Portal Account',
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            Account_Country__c = 'CN' // Data added...
        );
        insert acct;
        Related_Receipts__c rec = new Related_Receipts__c();
		Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Account__c = acct.id;
        update cont;
        rec.Contract__c = cont.id;
        rec.Comments__c = 'Test';
        rec.Receipt_State__c = 'Reversed';
        insert rec;
    }
}