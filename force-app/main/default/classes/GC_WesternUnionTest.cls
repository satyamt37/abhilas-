@IsTest
private class GC_WesternUnionTest {
    static String CONTRACT_NUMBER = '123-456-789';

    @testSetup
    static void setupTestData() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        //GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        CP_TestData.addCountrySettingsForTests();
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();
        GC_TestUtil.createGPProperties();
        
    }

    static testMethod void testInsertPayment() {
        Account acc = new Account();
        acc.name = 'new account';
        insert acc;
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_Bill_To_Address1__c = 'test test test test test test test test test test test test test test test test';
        contract.Contract_Address__c = 'test test test test test test test test test test test test test test test test';
        contract.Branch__c = '11 Nashville';
        contract.account__c = acc.id;
        insert contract; 

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        List< GC_WesternUnion.PayHistoryDetails> payHistoryList = new List< GC_WesternUnion.PayHistoryDetails>();
        GC_WesternUnion.PayHistoryDetails payHistory = new GC_WesternUnion.PayHistoryDetails();
        payHistory.dueDate = '1615852800000';
        payHistory.Id = '0';
        payHistory.invoiceLineType = 'CHEQUE/ECS RELATED CHARGES';
        payHistory.invoiceNumbers = '26503808:590'; 
        payHistory.lineAmount = '500';
        payHistory.lineAmountApplied = '0';
        payHistory.lineTaxAmount = '90';
        payHistory.quickpayamount = '2941';
        payHistory.remainingAmount = '590';
        payHistory.totalDueAmount = '590';   
        payHistoryList.add(payHistory);
        
        System.runAs(thisUser) {
            Test.startTest();
            //GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 10000, null, 'test firstName', 'test lastName', 'test@cat.com',10000,0,'test description', 1000);
            //System.assert(result.isSuccess);
    
            //result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 260000, null, 'test firstName', 'test lastName', 'test@cat.com', 10000, 1000, 'test description', 1000);
            //System.assert(!result.isSuccess);
    
            //result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(31)), '1234', true, 10000, null, 'test firstName', 'test lastName',' test@cat.com', 10000, 1000, 'test description', 1000);
            //System.assert(!result.isSuccess);
                                                                
            GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 10000, null, 'test firstName', 'test lastName', 'test@cat.com', 10000,1000,'test description', payHistoryList, 1000,'some reason');
            System.assert(result.isSuccess);
            
            result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 260000, null, 'test firstName', 'test lastName', 'test@cat.com', 10000, 1000, 'test description', payHistoryList, 1000,'some reason');
            System.assert(!result.isSuccess);
    
            Test.stopTest();
        }    
    }
    
    static testMethod void testInsertPaymentTwo() {
        Account acc = new Account();
        acc.name = 'new account';
        insert acc;
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_Bill_To_Address1__c = 'test test test test test test test test test test test test test test test test';
        contract.Contract_Address__c = 'test test test test test test test test test test test test test test test test';
        contract.Branch__c = '11 Nashville';
        contract.account__c = acc.id;
        insert contract; 

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        List< GC_WesternUnion.PayHistoryDetails> payHistoryList = new List< GC_WesternUnion.PayHistoryDetails>();
        GC_WesternUnion.PayHistoryDetails payHistory = new GC_WesternUnion.PayHistoryDetails();
        payHistory.dueDate = '1615852800000';
        payHistory.Id = '0';
        payHistory.invoiceLineType = 'CHEQUE/ECS RELATED CHARGES';
        payHistory.invoiceNumbers = '26503808:590'; 
        payHistory.lineAmount = '500';
        payHistory.lineAmountApplied = '0';
        payHistory.lineTaxAmount = '90';
        payHistory.quickpayamount = '2941';
        payHistory.remainingAmount = '590';
        payHistory.totalDueAmount = '590';   
        payHistoryList.add(payHistory);
        
        System.runAs(thisUser) {
            Test.startTest();
            //GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 10000, null, 'test firstName', 'test lastName', 'test@cat.com',10000,0,'test description', 1000);
            //System.assert(result.isSuccess);
    
            //result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 260000, null, 'test firstName', 'test lastName', 'test@cat.com', 10000, 1000, 'test description', 1000);
            //System.assert(!result.isSuccess);
    
            //result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(31)), '1234', true, 10000, null, 'test firstName', 'test lastName',' test@cat.com', 10000, 1000, 'test description', 1000);
            //System.assert(!result.isSuccess);
                                                                
            GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 10000, null, 'test firstName', 'test lastName', 'test@cat.com', 10000,1000,'test description', 1000);
            System.assert(result.isSuccess);
            
            result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 260000, null, 'test firstName', 'test lastName', 'test@cat.com', 10000, 1000, 'test description', 1000);
            System.assert(!result.isSuccess);
    
            Test.stopTest();
        }    
    }
    
    static testMethod void testInsertPaymentNegative() {
        
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_Bill_To_Address1__c = 'test test test test test test test test test test test test test test test test';
        contract.Contract_Address__c = 'test test test test test test test test test test test test test test test test';
        contract.Branch__c = '11 Nashville';
        insert contract; 

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        List< GC_WesternUnion.PayHistoryDetails> payHistoryList = new List< GC_WesternUnion.PayHistoryDetails>();
        GC_WesternUnion.PayHistoryDetails payHistory = new GC_WesternUnion.PayHistoryDetails();
        payHistory.dueDate = '1615852800000';
        payHistory.Id = '0';
        payHistory.invoiceLineType = 'CHEQUE/ECS RELATED CHARGES';
        payHistory.invoiceNumbers = '26503808:590'; 
        payHistory.lineAmount = '500';
        payHistory.lineAmountApplied = '0';
        payHistory.lineTaxAmount = '90';
        payHistory.quickpayamount = '2941';
        payHistory.remainingAmount = '590';
        payHistory.totalDueAmount = '590';   
        payHistoryList.add(payHistory);
        
        System.runAs(thisUser) {
            Test.startTest();
            //GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 300000, null, 'test firstName', 'test lastName', 'test@cat.com',10000,10000,'test description', 10000);
            //System.assert(!result.isSuccess);
    
            //result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 259999, null, 'test firstName', 'test lastName', 'test@cat.com', 259999, 10000, 'test description', 10000);
            //System.assert(!result.isSuccess);
    
            //result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(31)), '1234', true, 259999, null, 'test firstName', 'test lastName',' test@cat.com', 259999, 10000, 'test description', 10000);
            //System.assert(!result.isSuccess);
            
            GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 259999, null, 'test firstName', 'test lastName', 'test@cat.com', 259999, 10000, 'test description', payHistoryList, 10000,'some reason');
            System.assert(!result.isSuccess);
    
            Test.stopTest();
        }    
    }

    /*static testMethod void testInsertPaymentError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('Error'));
        Test.startTest();
        try {
            GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 10000, null,'test firstName','test lastName','test@cat.com',10000,0,'test description', 0);
            System.assert(!result.isSuccess);
        } catch (Exception e) {
            System.assertEquals('System.AuraHandledException', e.getTypeName());
        }
        Test.stopTest();
    }*/
    /*static testMethod void testInsertCreditVelocityWarningError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('CreditVelocityError'));
        Test.startTest();
        try {
            GC_Utility.DetailedResponse result = GC_WesternUnion.pay(contract.Id, true, String.valueOf(System.today().addDays(1)), '1234', true, 10000, null,'test firstName','test lastName','test@cat.com',10000,10000,'test description', 10000);
            System.assert(!result.isSuccess);
        } catch (Exception e) {
            System.assertEquals('System.AuraHandledException', e.getTypeName());
        }
        Test.stopTest();
    }*/
    
    static testMethod void testinsertCase()
    {
        Account a = new Account();
        a.Name = 'test Account';
        insert a;
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Account__c = a.Id;
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        Date sysDate = System.today();
         System.runAs(thisUser) {
        Test.startTest(); 
        GC_WesternUnion.createCase('Customer Services', 'NABC_CUSTOMERSOLUTIONS', '', 'Contract Modification', '', '', 'Portal', 'Customer', 'subject', 'summarty', contract.Id, contract.SOURCE__c, a.Id, 10, 'source db', 'USD', 10, sysDate, contract.Name, 1, 'Test Payment Id', '');
        Test.stopTest();
            Case[] cases = [SELECT Id,FPD_Division__c,FPD_Office__c,FPD_Department__c from Case WHERE Speedpay_Confirmation_Number__c ='Test Payment Id' AND Contract__c =: contract.Id]; 
            // verify case fields are set correctly
            System.assertEquals('NA', cases[0].FPD_Division__c);
            System.assertEquals('NABC', cases[0].FPD_Office__c);
            System.assertEquals('Contract Modification', cases[0].FPD_Department__c);
         }
    }
      
    static testMethod void testisInternalUser()
    {
        Test.startTest();
       Boolean value = GC_WesternUnion.isInternalUser();
        System.assert(value!=NULL);
         Test.stopTest();
    }
    
    static testMethod void testgetOvernightAddress()
    {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        contract.Branch__c = 'Test Branch';
        insert contract;
        
        Test.startTest();
        String value = GC_WesternUnion.getOvernightAddress(contract.SOURCE__c,contract.Branch__c);
        System.assert(value!=NULL);
        Test.stopTest();
    }
    
    static testMethod void testgetWireAddress()
    {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        contract.Branch__c = 'Test Branch';
        insert contract;
        
        Test.startTest();
        String value = GC_WesternUnion.getWireAddress(contract.SOURCE__c,contract.Branch__c);
        System.assert(value!=NULL);
        Test.stopTest();
    }
    
    static testMethod void testgetIsSpeedpay()
    {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        contract.Branch__c = 'Test Branch';
        insert contract;
        
        Test.startTest();
        Boolean value = GC_WesternUnion.getIsSpeedpay(contract.SOURCE__c,contract.Branch__c);
        System.assert(value!=NULL);
        Test.stopTest();
    }

    static testMethod void testSetContractPaymentObject() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
        Test.startTest();
        //GC_WesternUnion.setContractPaymentInInfoLease (contract, '10000');
        Test.stopTest();
    }

    static testMethod void testGetWalletInfo() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
        Test.startTest();
        List<GC_WesternUnion.WalletRecord> walletResponse = GC_WesternUnion.getWalletInfo(contract.Id);
        System.assertNotEquals(0,walletResponse.size());
        Test.stopTest();
    }
    
    static testMethod void testSpeedpay() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
        Test.startTest();
        GC_WesternUnion.WesternUnionInitPayResponse walletResponse = GC_WesternUnion.initSpeedPay(contract.Id, true);
        System.assert(walletResponse.isSuccess);
        Test.stopTest();
    }
    
    static testMethod void testSpeedpayError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('Error'));
        Test.startTest();
        GC_WesternUnion.WesternUnionInitPayResponse walletResponse = GC_WesternUnion.initSpeedPay(contract.Id, false);
        System.assert(walletResponse.isSuccess);
        Test.stopTest();
    }
    
    static testMethod void testGetWalletInfoError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('Error'));
        Test.startTest();
        try {
            GC_WesternUnion.WesternUnionInitPayResponse walletResponse = GC_WesternUnion.initSpeedPay(contract.Id, true);
            System.assert(!walletResponse.isSuccess);
        } catch (Exception e) {
            System.assertEquals('System.AuraHandledException', e.getTypeName());
        }
        Test.stopTest();
    }

    static testMethod void testGetPaymentHistory() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
		Test.startTest();
        GC_WesternUnion.PayHistoryItemsWrapper payHistoryItemsWrapper = GC_WesternUnion.getPaymentHistory(contract.Id);
        System.assertEquals(payHistoryItemsWrapper.contract.Id, contract.Id);
        Test.stopTest();
    }

    static testMethod void testGetPaymentHistoryError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('Error'));
		Test.startTest();
        GC_WesternUnion.PayHistoryItemsWrapper payHistoryItemsWrapper = GC_WesternUnion.getPaymentHistory(contract.Id);
        System.assertEquals(payHistoryItemsWrapper.contract.Id, contract.Id);
        System.assert(payHistoryItemsWrapper.phItems.isEmpty());
        Test.stopTest();
    }

    static testMethod void testDeletePayment() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Branch__c = 'Test Branch';
        insert contract;        

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        System.runAs(thisUser) {
            Test.startTest();
            GC_Utility.DetailedResponse response = GC_WesternUnion.deletePayment('123', contract.Id);
    
            System.assert(response.isSuccess);
            System.assert(String.isNotEmpty(response.message));
            Test.stopTest();
        }
    }
    
    static testMethod void testDeletePaymentError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('Error'));
		Test.startTest();
        GC_Utility.DetailedResponse response = GC_WesternUnion.deletePayment('123', contract.Id);

        System.assert(!response.isSuccess);
        Test.stopTest();
    }

    static testMethod void testAddWallet() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;

        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        Test.startTest();
        System.runAs(user) {
            
            String encryptedNumber1 = GC_Utility.encryptParameters('12345');
            String encryptedNumber2 = GC_Utility.encryptParameters('67890');

            GC_Utility.DetailedResponse response = GC_WesternUnion.updateWallet(contract.Id, encryptedNumber1, encryptedNumber1, encryptedNumber2, 'name', null);

            System.assert(response.isSuccess);
            System.assert(String.isNotEmpty(response.message));
        }
        Test.stopTest();
    }
    
    static testMethod void testAddWalletError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;

        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('Error'));
        Test.startTest();
        System.runAs(user) {

            String encryptedNumber1 = GC_Utility.encryptParameters('12345');
            String encryptedNumber2 = GC_Utility.encryptParameters('67890');

            GC_Utility.DetailedResponse response = GC_WesternUnion.updateWallet(contract.Id, encryptedNumber1, encryptedNumber1, encryptedNumber2, 'name', null);

            System.assert(!response.isSuccess);
        }
        Test.stopTest();
    }

    static testMethod void testUpdateWallet() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        Test.startTest();
        System.runAs(user) {

            String encryptedNumber1 = GC_Utility.encryptParameters('12345');
            String encryptedNumber2 = GC_Utility.encryptParameters('67890');

            GC_Utility.DetailedResponse response = GC_WesternUnion.updateWallet(contract.Id, encryptedNumber1, encryptedNumber1, encryptedNumber2, 'name', 1);

            System.assert(response.isSuccess);
            System.assert(String.isNotEmpty(response.message));
        }
        Test.stopTest();
    }
    
     static testMethod void testUpdateWalletError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('Error'));
        Test.startTest();
        System.runAs(user) {
            
            String encryptedNumber1 = GC_Utility.encryptParameters('12345');
            String encryptedNumber2 = GC_Utility.encryptParameters('67890');

            GC_Utility.DetailedResponse response = GC_WesternUnion.updateWallet(contract.Id, encryptedNumber1, encryptedNumber1, encryptedNumber2, 'name', 1);

            System.assert(!response.isSuccess);
        }
        Test.stopTest();
    }

    static testMethod void testDeleteWallet() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        Test.startTest(); 
        System.runAs(user) {

            GC_Utility.DetailedResponse response = GC_WesternUnion.deleteWallet('1', contract.Id);

            System.assert(response.isSuccess);
            System.assert(String.isNotEmpty(response.message));
        }
        Test.stopTest();
    }
    
    static testMethod void testDeleteWalletError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('Error'));
        Test.startTest(); 
        System.runAs(user) {
            
            GC_Utility.DetailedResponse response = GC_WesternUnion.deleteWallet('1245', contract.Id);

            System.assert(!response.isSuccess);            
        }
        Test.stopTest();
    }

    static testMethod void testUpdateWalletMismatch() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        Test.startTest();
        System.runAs(user) {

            String encryptedNumber1 = GC_Utility.encryptParameters('12345');
            String encryptedNumber2 = GC_Utility.encryptParameters('67890');
            String encryptedNumber3 = GC_Utility.encryptParameters('11111');

            GC_Utility.DetailedResponse response = GC_WesternUnion.updateWallet(contract.Id, encryptedNumber1, encryptedNumber3, encryptedNumber2, 'name', 1);

            System.assert(!response.isSuccess);
            System.assert(String.isNotEmpty(response.message));
        }
        Test.stopTest();
    }
    
    static testMethod void testUpdateWalletMismatchError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
        User user = GC_TestUtil.createUser(a);
        GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('Error'));
        Test.startTest();
        System.runAs(user) {

            String encryptedNumber1 = GC_Utility.encryptParameters('12345');
            String encryptedNumber2 = GC_Utility.encryptParameters('67890');
            String encryptedNumber3 = GC_Utility.encryptParameters('11111');

            GC_Utility.DetailedResponse response = GC_WesternUnion.updateWallet(contract.Id, encryptedNumber1, encryptedNumber3, encryptedNumber2, 'name', 1);

            System.assert(!response.isSuccess);
        }
        Test.stopTest();
    }
    
    static testMethod void testDeleteCase()
    {
        Account a = new Account();
        a.Name = 'test Account';
        insert a;
        
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Account__c = a.Id;
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;
        
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Portfolio Management').getRecordTypeId();
        
        Case c = new Case();
        c.Country__c = 'US';
        c.Status = 'Open';
        c.RecordTypeId = recordTypeId;
        c.AccountId = a.Id;
        c.Contract__c = contract.Id;
        c.Description = 'Description';
        c.Type = 'Cash Apps Instructions';
        c.Sub_Type__c = 'Speedpay Instructions';
        c.Origin = 'Portal';
        c.Requested_By__c = 'Customer';
        c.Subject = 'MCF Make a Payment : '+contract.Name;
        c.Summary__c = 'Portal User';
        c.Speedpay_Confirmation_Number__c = '12345';
        insert c;
        
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        Date sysDate = System.today();
         System.runAs(thisUser) {
            Test.startTest(); 
            GC_WesternUnion obj = new GC_WesternUnion();
            GC_WesternUnion.deleteCase('12345', contract.Id);
            Test.stopTest();
         }
    }
    @isTest
    static  void testgetContractinfo(){
        Account a = new Account();
        a.Name = 'test Account';
        a.Total_Past_Due_Contracts__c = 0;
        insert a;

        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Account__c = a.Id;
        contract.Next_Payment_Amount__c = 5000;
        contract.Name = CONTRACT_NUMBER;
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        insert contract; 

        System.runAs(thisUser) {  
        Test.startTest(); 
            Contract_c__c con = GC_WesternUnion.getContractinfo(contract.Id);
            System.assert(con!=null);
            System.assertEquals(5000, con.Next_Payment_Amount__c);
        Test.stopTest();
    }
}
@isTest
static void testgetPrincipalReductionFAQ(){
    	Account a = new Account();
        a.Name = 'test Account';
        a.Total_Past_Due_Contracts__c = 0;
        insert a;
    
		User user = GC_TestUtil.createUSUser(a);
                
     	TA_Country__c testCountry = [Select id,Country_Code__c, TA_Locale__c from TA_Country__c where Country_Code__c =:'US' and TA_Locale__c =:'en_US'];

        ContentVersion testContent = new ContentVersion(
            Title = 'Principal Reduction FAQ - en_US.pdf', 
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test PDF Content')
        );
        insert testContent;

        ContentDocumentLink testLink = new ContentDocumentLink(
            LinkedEntityId = testCountry.Id,
            ContentDocumentId = [SELECT Id FROM ContentDocument WHERE Title =: 'Principal Reduction FAQ - en_US.pdf' LIMIT 1].Id,
			Visibility = 'AllUsers',
            ShareType = 'V'
        );
        insert testLink; 
		
		Test.startTest();
		System.runAs(user) {
            String pathPrefix;
			System.assertEquals('en_US', GC_WesternUnion.getLocale());
            pathPrefix = GC_WesternUnion.getPathPrefix();
            System.assertNotEquals(null, pathPrefix);
        	ContentDocumentLink resultLink = GC_WesternUnion.getPrincipalReductionFAQ(user.Portal_Locale__c);
        	System.assertNotEquals(null, resultLink, 'ContentDocumentLink should not be null');
		}
		Test.stopTest();
	}

}