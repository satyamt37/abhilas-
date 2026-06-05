@isTest
public class CreatePublicNotesFromRelatedReciepts_UT {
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
        cont.Updated_Applied_Amount__c=true;
        update cont;
        PublicNotesFromRelatedReciepts__mdt queryMdt = [SELECT Id, Receipt_Date__c FROM PublicNotesFromRelatedReciepts__mdt where label = 'Receipt Date' LIMIT 1];
        Date receiptDate = queryMdt.Receipt_Date__c;
        rec.Contract__c = cont.id;
        rec.Comments__c = 'Test';
        rec.Receipt_State__c = 'Reversed';
        rec.Receipt_Status__c = 'NSF';
        rec.Receipt_Date__c = ReceiptDate;
        rec.Amount__c = -10;
        rec.Cash_Applied_Date__c = Date.today();
        insert rec;
        System.assert(rec != NULL);
        Test.startTest();
        Database.executeBatch(new CreatePublicNotesFromRelatedReciepts());
        Test.stopTest();
        List<Public_Note__c> lstOFPublicNotes = new List<Public_Note__c>();
        lstOFPublicNotes = [SELECT Id, name from Public_Note__c];
        System.assert(!lstOFPublicNotes.isEmpty());
    }
}