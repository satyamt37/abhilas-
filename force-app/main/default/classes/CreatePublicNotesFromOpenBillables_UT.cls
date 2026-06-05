@isTest
public class CreatePublicNotesFromOpenBillables_UT {
	@isTest
    static void TestMethod1() {
        Account acct = new Account(
            Name = 'Test Portal Account',
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            Account_Country__c = 'CN' // Data added
        );
        insert acct;
        Related_Receipts__c rec = new Related_Receipts__c();
		Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Account__c = acct.id;
        update cont;
        Open_Billables__c rec1 = new Open_Billables__c(name = 'Test Billable',contract__c = cont.id, Invoice_Amount__c = 25, Stream_Type__c = 'CAT BANK FEE', Due_Date__c = system.today());
        Insert rec1;
        Test.startTest();
        Database.executeBatch(new CreatePublicNotesFromOpenBillables());
        Test.stopTest();
        List<Public_Note__c> lstOFPublicNotes = new List<Public_Note__c>();
        lstOFPublicNotes = [SELECT Id, name from Public_Note__c];
        System.assert(!lstOFPublicNotes.isEmpty());
    }
}