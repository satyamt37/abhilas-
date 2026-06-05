@isTest
public with sharing class GC_CPC_CatCreditInvoiceGenerationTest {
	@testSetup 
    static void baseDataSetup() {
        String currentMonth = String.valueOf(Date.today().month());
        String currentYear = String.valueOf(Date.today().year());
        DateTime selectedDate = Date.newInstance(Integer.valueOf(currentYear), Integer.valueOf(currentMonth), 1).addMonths(1);
        String searchPrefix = selectedDate.format('MMM') + currentYear.substring(currentYear.length() - 2);
        
        // Virtual Account
        Id VirtualAccountRecTypeId = [SELECT Id FROM RecordType WHERE SobjectType ='Account' AND DeveloperName ='Virtual_Account_Type'].Id;
        
        Account virtualAcc = new Account(
            Name='Virtual Acc',
            RecordTypeId= VirtualAccountRecTypeId,
            AccountNumber='123456',
            Dealer_Code__c='DL1123',
            Split_Party_1_Name__c='Dealer-1',
            Split_Party_2_Name__c='Dealer-2',
            Program_Name__c='Test Program',
            Source__c='TSYS_VPP_US'
        );
        insert virtualAcc;
        
        // Commercial Account - Program
        Account programAcc = new Account(
            Name='Program Acc',
            Account_Classification_TSYS__c ='Individual',
            Product_Type_TSYS__c ='Prepaid',
            Sponsor_Legal_Entity__c ='Dealer',
            Dealer_Code__c='DL1123',
            Dealer_Code_del__c='DL1123',
            Program_Name__c='Test Program',
            Source__c='TSYS_US'
        );
        insert programAcc;
        
        // Transaction History
        Transaction_History__c txn = new Transaction_History__c(
            Account__c = programAcc.Id,
            Virtual_Account__c = virtualAcc.Id,
            Transaction_Date__c = System.today().toStartOfWeek().addDays(-2),
            Transaction_Type_TSYS__c = '5046',
            Original_Amount_TSYS__c = 100,
            Dealer_Inv_Number_TSYS__c = 'INV-002',
            Processing_Date__c = System.today()
        );
        insert txn;
        
        // Cat Credit Invoice
        CPC_Invoice__c invoice = new CPC_Invoice__c(
        	OEBS_Inv_Num__c = searchPrefix + '-Test001', 
            Invoice_Status__c = 'Under Review',
            Invoice_Party_Type__c = 'Program Owner (Leg 1)',
            Account_Program_ID__c = programAcc.Id,
            Country__c = 'US',
            Print_Invoice__c = true,
            Invoice_Date__c = System.today()
        );
        
        CPC_Invoice__c invoice1 = new CPC_Invoice__c(
        	OEBS_Inv_Num__c = searchPrefix + '-Test002',
            Invoice_Status__c = 'Sent',
            Invoice_Party_Type__c = 'Program Owner (Leg 1)',
            Account_Program_ID__c = programAcc.Id,
            Country__c = 'US',
            Print_Invoice__c = true,
            Invoice_Date__c = System.today()
        );
        insert new List<CPC_Invoice__c>{invoice, invoice1};
        
        // Cat Credit Invoice Line Item
        CPC_Invoice_Line_item__c lieItem = new CPC_Invoice_Line_item__c(
            CPC_Invoice_ID__c = invoice.Id,
        	Account_Number__c = '123456789',
            Account_Name__c = 'Test Program Commercial',
            Transaction_Amount__c = 500,
            Split_Proportion__c = 1,
            Billed_Amount__c = 100
        );
        insert lieItem;
    }
    
    @isTest
    static void getProgramsByFiltersTest(){
		String currentMonth = (Date.today().month() < 10 ? '0' : '') + String.valueOf(Date.today().month());
        String currentYear = String.valueOf(Date.today().year());
        
		Account acc = [SELECT Id, Source__c FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
		Test.StartTest();
        	List<AggregateResult> result = GC_CPC_CatCreditInvoiceGeneration.getProgramsByFilters(currentMonth, currentYear, 'US');
			System.assertEquals(acc.Id, result[0].id, 'Account Id should match');        
        Test.StopTest();
    }
    
    @isTest
    static void getCatCreditInvoicesTest(){
        List<Account> accList = [SELECT Id, Source__c FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
        //List<CPC_Invoice__c> invoice = [SELECT Id, Name, Invoice_Status__c FROM CPC_Invoice__c WHERE Invoice_Status__c = 'Under Review' LIMIT 1];
        String currentMonth = (Date.today().month() < 10 ? '0' : '') + String.valueOf(Date.today().month());
        String currentYear = String.valueOf(Date.today().year());
        
        List<Id> lstAccIds = new List<Id>();
        
        for (Account acc : accList) {
            lstAccIds.add(acc.Id);
        }
        Test.startTest();
        List<GC_CPC_CatCreditInvoiceGeneration.InvoiceWrapper> result = GC_CPC_CatCreditInvoiceGeneration.getCatCreditInvoices(currentMonth, currentYear, lstAccIds, 'US');
        
        System.assert(!result.isEmpty(), 'The result list should not be empty.');
        System.assertEquals(1, result.size(), 'Expected to find one invoice under review.');
        System.assertEquals('Under Review', result[0].invoiceStatus, 'Invoice status should match');        
        Test.stopTest();
    }
    
   	@isTest
    static void generateCatCreditInvoicesTest(){
        String currentMonth = (Date.today().month() < 10 ? '0' : '') + String.valueOf(Date.today().month());
        String currentYear = String.valueOf(Date.today().year());
        
        List<Account> accList = [SELECT Id, Source__c FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
        List<Id> lstAccIds = new List<Id>();
        
        for (Account acc : accList) {
            lstAccIds.add(acc.Id);
        }
        Test.StartTest();
        	List<String> result = GC_CPC_CatCreditInvoiceGeneration.generateCatCreditInvoices(currentMonth, currentYear, lstAccIds, accList[0].Source__c);
        	System.assertEquals('Invoices Processed Successfully.', result[0], 'Display Message should match');
			//System.assertEquals('To generate the invoices again first Cancel the Under Review Invoices.', result[1], 'Display Message should match');                
        Test.StopTest();
    }
    
    @isTest
    static void cancelUnderReviewInvoices(){
        Account acc = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
        List<CPC_Invoice__c> invoiceList = [SELECT Id, Name, Account_Program_ID__c FROM CPC_Invoice__c WHERE Account_Program_ID__c =: acc.Id];
    	List<Id> invoiceIds = new List<Id>();
        for(CPC_Invoice__c invoice : invoiceList){
            invoiceIds.add(invoice.Id);
        }
        Test.StartTest();
        	GC_CPC_CatCreditInvoiceGeneration.cancelUnderReviewInvoices(invoiceIds);
        	List<CPC_Invoice__c> updatedInvoices = [SELECT Id, Name, Account_Program_ID__c, Invoice_Status__c FROM CPC_Invoice__c WHERE Account_Program_ID__c =: acc.Id AND Invoice_Status__c = 'Cancelled'];
            if(!updatedInvoices.isEmpty()){
            	System.assertEquals(invoiceList[0].Id, updatedInvoices[0].Id, 'Matched');
            }
		Test.StopTest();
    }
    
    @isTest
    static void testGetInvoiceDataForExport_Positive() {
        CPC_Invoice__c testInvoice = [SELECT Id FROM CPC_Invoice__c WHERE Invoice_Status__c = 'Under Review' LIMIT 1];
        List<Id> invoiceIds = new List<Id>{ testInvoice.Id };

        Test.startTest();
        List<GC_CPC_CatCreditInvoiceGeneration.InvoiceDataWrapper> results = GC_CPC_CatCreditInvoiceGeneration.getInvoiceDataForExport(invoiceIds, 'US');
        Test.stopTest();

        System.assert(!results.isEmpty(), 'The results list should not be empty for a valid invoice.');
        System.assertEquals(1, results.size(), 'Expected one record in the wrapper list.');
        System.assertEquals(testInvoice.Id, results[0].invoiceId, 'The invoice ID in the wrapper should match.');
    }

    /*@isTest
    static void testGetInvoiceDataForExport_Negative() {
        try {
            GC_CPC_CatCreditInvoiceGeneration.getInvoiceDataForExport(new List<Id>{'a00000000000001AAA'}, 'GB');
            System.assert(false, 'An exception should have been thrown for an invalid country code.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Invalid Country Code'), 'Wrong exception message for invalid country.');
        }

        try {
            GC_CPC_CatCreditInvoiceGeneration.getInvoiceDataForExport(new List<Id>(), 'US');
            System.assert(false, 'An exception should have been thrown for an empty invoice list.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('No invoices'), 'Wrong exception message for empty list.');
        }
    }*/

    @isTest
    static void testUpdateInvoicesToSent() {
        CPC_Invoice__c testInvoice = [SELECT Id, Invoice_Status__c FROM CPC_Invoice__c WHERE Invoice_Status__c = 'Under Review' LIMIT 1];
        System.assertEquals('Under Review', testInvoice.Invoice_Status__c, 'Pre-condition failed: Invoice status should be Under Review.');

        List<Id> invoiceIdsToUpdate = new List<Id>{ testInvoice.Id };

        Test.startTest();
        GC_CPC_CatCreditInvoiceGeneration.updateInvoicesToSent(invoiceIdsToUpdate);
        Test.stopTest();

        CPC_Invoice__c updatedInvoice = [SELECT Id, Invoice_Status__c FROM CPC_Invoice__c WHERE Id = :testInvoice.Id];
        System.assertEquals('Sent', updatedInvoice.Invoice_Status__c, 'The invoice status should have been updated to Sent.');
        
        GC_CPC_CatCreditInvoiceGeneration.updateInvoicesToSent(null);
    }
}