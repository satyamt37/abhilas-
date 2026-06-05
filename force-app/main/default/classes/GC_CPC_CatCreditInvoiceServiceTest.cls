@isTest
public with sharing class GC_CPC_CatCreditInvoiceServiceTest {
    
    @testSetup 
    static void baseDataSetup() {
        // Dealer Location
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='DL1123',
            Address_Line_1__c='Test Line 1',
            City__c='Test City',
            State__c='TS',
            Postal_Code__c='14567',
            Country__c='MX',
            Dealer_Code__c='DL1123',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM1'
        );
        insert location1;
    }
    
    // ---- Data Setup Variants ----
    static void dataSetup1(){
        Id VirtualAccountRecTypeId = [SELECT Id FROM RecordType WHERE SobjectType ='Account' AND DeveloperName ='Virtual_Account_Type'].Id;
        
        Account virtualAcc = new Account(
            Name='Virtual Acc 1',
            RecordTypeId= VirtualAccountRecTypeId,
            AccountNumber='8675309',
            Dealer_Code__c='DL1123',
          	Program_Name__c='Test Program',
            Source__c='TSYS_VPP_US'
        );
        
        Account programAcc = new Account(
            Name='Program Acc 1',
            Account_Classification_TSYS__c ='Individual',
            Product_Type_TSYS__c ='Prepaid',
            Sponsor_Legal_Entity__c ='Dealer',
            Dealer_Code__c='DL1123',
            Program_Name__c='Test Program',
            Source__c='TSYS_VPP_US',
            Program_Funding_Accounting_Distribution__c='DL1123'
        );
        insert new List<Account>{virtualAcc, programAcc};
        
        Transaction_History__c txn = new Transaction_History__c(
            Account__c = programAcc.Id,
            Virtual_Account__c = virtualAcc.Id,
            Transaction_Date__c = System.today().toStartOfWeek().addDays(-2),
            Transaction_Type_TSYS__c = '5046',
            Original_Amount_TSYS__c = 50,
            Dealer_Inv_Number_TSYS__c = 'INV-001'
        );
        insert txn;
    }
    
    static void dataSetup2(){
        Id VirtualAccountRecTypeId = [SELECT Id FROM RecordType WHERE SobjectType ='Account' AND DeveloperName ='Virtual_Account_Type'].Id;
        
        Account virtualAcc = new Account(
            Name='Virtual Acc 3',
            RecordTypeId= VirtualAccountRecTypeId,
            AccountNumber='123456',
            Dealer_Code__c='DL1123',
            Split_Party_1_Name__c='Dealer',
            Split_Party_2_Name__c='Dealer-2',
            Program_Name__c='Test Program',
            Source__c='TSYS_VPP_US'
        );
        
        Account programAcc = new Account(
            Name='Program Acc 3',
            Account_Classification_TSYS__c ='Individual',
            Product_Type_TSYS__c ='Prepaid',
            Sponsor_Legal_Entity__c ='Dealer',
            Split_Party_1_Name__c='Dealer',
            Split_Party_2_Name__c='Dealer-2',
            Dealer_Code__c='DL1123',
            Program_Name__c='Test Program',
            Source__c='TSYS_VPP_US'
        );
        insert new List<Account>{virtualAcc, programAcc};
        
        Transaction_History__c txn = new Transaction_History__c(
            Account__c = programAcc.Id,
            Virtual_Account__c = virtualAcc.Id,
            Transaction_Date__c = System.today().toStartOfWeek().addDays(-2),
            Transaction_Type_TSYS__c = '5046',
            Original_Amount_TSYS__c = 100,
            Dealer_Inv_Number_TSYS__c = 'INV-002'
        );
        insert txn;
    }
    
    static void dataSetup3(){
        Id VirtualAccountRecTypeId = [SELECT Id FROM RecordType WHERE SobjectType ='Account' AND DeveloperName ='Virtual_Account_Type'].Id;
        
        Account virtualAcc = new Account(
            Name='Virtual Acc 2',
            RecordTypeId= VirtualAccountRecTypeId,
            AccountNumber='123456',
            Dealer_Code__c='DL1123',
            Split_Party_1_Name__c='Dealer-1',
            Split_Party_2_Name__c='Dealer-2',
            Program_Name__c='Test Program',
            Source__c='TSYS_VPP_US'
        );
        
        Account programAcc = new Account(
            Name='Program Acc 2',
            Account_Classification_TSYS__c ='Individual',
            Product_Type_TSYS__c ='Prepaid',
            Sponsor_Legal_Entity__c ='Dealer',
            Split_Party_1_Name__c='Cat Inc',
            Split_Party_2_Name__c='Dealer-2',
            Dealer_Code__c='DL1123',
            Program_Name__c='Test Program',
            Source__c='TSYS_US'
        );
        insert new List<Account>{virtualAcc, programAcc};
        
        Transaction_History__c txn = new Transaction_History__c(
            Account__c = programAcc.Id,
            Virtual_Account__c = virtualAcc.Id,
            Transaction_Date__c = System.today().toStartOfWeek().addDays(-2),
            Transaction_Type_TSYS__c = '5046',
            Original_Amount_TSYS__c = 100,
            Dealer_Inv_Number_TSYS__c = 'INV-002'
        );
        insert txn;
    }
    
    // ---- Tests ----
    @isTest 
    static void testDefaultConstructor() {
        dataSetup1();
        Test.startTest();
        System.schedule('Job-Default','0 0 0 * * ?', new GC_CPC_CatCreditInvoiceService());
        Test.stopTest();
        
        System.assert([SELECT COUNT() FROM CPC_Invoice__c] > 0, 'Invoice should be created');
        System.assert([SELECT COUNT() FROM CPC_Invoice_Line_Item__c] > 0, 'Line Items should be created');
    }
    
    @isTest 
    static void testWithProgramIds() {
        dataSetup2();
        Account acc = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
        
        Test.startTest();
        System.schedule('Job-WithIds','0 0 0 * * ?', new GC_CPC_CatCreditInvoiceService(new List<Id>{acc.Id}));
        Test.stopTest();
        
        List<CPC_Invoice__c> invoices = [SELECT Id, Program_Name__c FROM CPC_Invoice__c];
        System.assertEquals(1, invoices.size(), 'Expected one invoice for provided program ID');
    }
    
    @isTest 
    static void testWithYearMonthIds() {
        dataSetup3();
        Account acc = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
        
        Test.startTest();
        System.schedule('Job-YearMonth','0 0 0 * * ?', new GC_CPC_CatCreditInvoiceService(Date.today().month(), Date.today().year(), new List<Id>{acc.Id}, new List<String>{'US'}));
        Test.stopTest();
        
        System.assert([SELECT COUNT() FROM CPC_Invoice__c] > 0, 'Invoices should be created for year/month constructor');
    }
}