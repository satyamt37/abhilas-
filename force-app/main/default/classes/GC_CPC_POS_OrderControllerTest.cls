@isTest 

private class GC_CPC_POS_OrderControllerTest {
    static String SERIALIZED_TRANSACTION_LIST = '[{"ppcNumber":"0000005","amountApplied":9876,"remainingBalance":0},{"ppcNumber":"0000003","amountApplied":444678,"remainingBalance":12111}]';
    
    @TestSetup
    static void makeData(){
        //create test Account
        Id unisonDealerAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Unison_Dealer_Account_Type')?.getRecordTypeId();
        Id prepaidCreditAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type')?.getRecordTypeId();
        
        Account testAccount = new Account(Name = 'Test Account', AccountNumber = '840101030305050', CurrencyIsoCode = 'MXN', Source__c = 'MX_CPC', Dealer_Code_del__c = 'NO22', RecordTypeId = unisonDealerAccountRTId);
        insert testAccount;
        
        Account testAccount2 = new Account(Name = 'Test Account 2', AccountNumber = '840101030305051', CurrencyIsoCode = 'MXN', Source__c = 'MX_CPC', Dealer_Code_del__c = 'NO22', RecordTypeId = prepaidCreditAccountRTId);
        insert testAccount2;
        
        //create test contact with Dealer_Location__r fields
        //Account dealerLocation = new Account(Name ='Test Dealer Location/Prepaid Account Test 1', Dealer_Code__c = 'DL123', Dealer_Name__c = 'Dealer Name', Dealer_Location_Name__c = 'Location Name');
        Dealer_Location__c dealerLocation = new Dealer_Location__c(Name ='NO22', Dealer_Code__c = 'NO22', Dealer_Name__c = 'Dealer Name', Dealer_Location_Name__c = 'Location Name', Active__c = true);
        insert dealerLocation;
        
        //Contact testContact = new Contact(FirstName = 'John', LastName = 'Doe', AccountId = testAccount.Id, Dealer_Location__r = dealerLocation);
        Contact testContact = new Contact(FirstName = 'John', LastName = 'Doe', AccountId = testAccount.Id, Dealer_Location__c = dealerLocation.Id);
        insert testContact;
        
        Contact testContact2 = new Contact(FirstName = 'John2', LastName = 'Doe', AccountId = testAccount.Id, Dealer_Location__c = null);
        insert testContact2;
        
        List<Account> lstAccount= [Select Id, Source__c from Account Where Name='Test Account' AND Source__c = 'MX_CPC'];
        List<Account> lstAccount2= [Select Id, Source__c from Account Where Name='Test Account 2' AND Source__c = 'MX_CPC'];
        
        //create test CPC_Prepaid_Credit_POS_Order__c record
        CPC_Prepaid_Credit_POS_Order__c testPCPO = new CPC_Prepaid_Credit_POS_Order__c(Account__c= lstAccount2[0].id, CurrencyIsoCode = 'MXN', Source__c = 'MX_CPC');
        insert testPCPO;
        
        //create test CPC_Prepaid_Program__c record
        /*  CPC_Prepaid_Program__c testPPCP = new CPC_Prepaid_Program__c(Name = 'Test Mexico Program', Source__c = 'MX_CPC', Country__c = 'Mexico',Program_Owner__c='Cat Financial',Cat_Legal_Entity__c='');
insert testPPCP;*/
        CPC_Prepaid_Program__c testPPCP = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            SOURCE__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = '',
            //Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Distribution_Expense_Code__c =''        
        ); 
        Insert testPPCP;
        
        //create test CPC_Prepaid_Credit__c record
        CPC_Prepaid_Credit__c testPPC = new CPC_Prepaid_Credit__c(CurrencyIsoCode = 'MXN', Source__c = 'MX_CPC', CPC_Status__c = 'Active', CPC_Amount_Issued__c = 100, Account__c= lstAccount2[0].id, CPC_Prepaid_Program__c = testPPCP.Id);
        insert testPPC;
        
        //create test CPC_Prepaid_Credit_Transaction__c record
        CPC_Prepaid_Credit_Transaction__c testPPCT = new CPC_Prepaid_Credit_Transaction__c(CPC_Prepaid_Credit_POS_Order__c = testPCPO.Id, CPC_Transaction_Amount__c = 100, CPC_Prepaid_Credit__c = testPPC.Id, Source__c = 'MX_CPC', CurrencyIsoCode = 'MXN', CPC_Prepaid_Credit_Balance_Remaining__c = 200);
        insert testPPCT;  
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;  
        User usercheck = new User(
            ContactId = testContact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c='Support',
            FPD_Office__c='Support',
            IsActive=true
        );
        insert usercheck;
    }
    
    @isTest 
    static void testCreateOrder() {
        Id prepaidCreditAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type')?.getRecordTypeId();
        //retrieve test Account and Contact from setup
        Account testAccount = [SELECT Id, Name, AccountNumber, CurrencyIsoCode, SOURCE__c FROM Account WHERE RecordTypeId =: prepaidCreditAccountRTId LIMIT 1];
        Contact testContact = [SELECT Id, Dealer_Location__r.Dealer_Code__c, Dealer_Location__r.Dealer_Name__c, Dealer_Location__r.Name, Dealer_Location__r.Dealer_Location_Name__c FROM Contact where Dealer_Location__c!=null LIMIT 1];
        
        CPC_Prepaid_Credit__c testPPC = [SELECT Id, Name FROM CPC_Prepaid_Credit__c LIMIT 1];
        //US-83585 fetching dealer location
        Dealer_Location__c dealerLocation = [SELECT id from Dealer_Location__c where Active__c=TRUE LIMIT 1];
        //create serialized transaction list
        List<GC_CPC_POS_OrderController.TransactionWrapper> transactionWrappers = new List<GC_CPC_POS_OrderController.TransactionWrapper>();
        GC_CPC_POS_OrderController.TransactionWrapper wrapper = new GC_CPC_POS_OrderController.TransactionWrapper();
        wrapper.catCreditId = testPPC.Id;
        wrapper.catCreditName = testPPC.Name;
        wrapper.amountApplied = 100.00;
        wrapper.remainingBalance = 200.00;
        transactionWrappers.add(wrapper);
        
        String serializedTransactionList = JSON.serialize(transactionWrappers);
        //US-83585   Fetching user to run method as run as user and preparing data related to the user
        User usr = [SELECT Id, Name FROM User WHERE   Email = 'bob@example.com' LIMIT 1];
        
        testAccount.ownerId=usr.Id;
        update testAccount;
        dealerLocation.ownerId=usr.Id;
        update dealerLocation;
        
        Test.startTest();
        // US-83585 Run As user Execution starts 
        System.runAs(usr){
            
            //call createOrder method
            String posOrderNumber = GC_CPC_POS_OrderController.createOrder(
                'DCN001',
                'INV001',
                'Standard',
                'WON001',
                100.00,
                testAccount.Id,
                testContact.Id,
                serializedTransactionList,
                'John2 Doe'
            );
            System.debug('[#] posOrderNumber >>> ' + posOrderNumber);
            //validate result
            Assert.areNotEqual(NULL, posOrderNumber, 'POS Order number should not be null');  //US-83585  OOB asserts
            
            //query the make sure POS order created 
            CPC_Prepaid_Credit_POS_Order__c posOrder = [SELECT Id, Name, CPC_Dealer_Customer_Number__c, CPC_Dealer_Invoice_Number__c, CPC_Dealer_Invoice_Amount__c FROM CPC_Prepaid_Credit_POS_Order__c WHERE Name = :posOrderNumber];
            Assert.areNotEqual(NULL, posOrder, 'The POS Order should exist'); //US 83585  OOB asserts
            
            Assert.areEqual('DCN001', posOrder.CPC_Dealer_Customer_Number__c, 'Dealer customer number should match'); //US-83585  OOB asserts
            
            Assert.areEqual(100.00, posOrder.CPC_Dealer_Invoice_Amount__c, 'Dealer invoice amount should match'); //US-83585   OOB asserts
            
            
            CPC_Prepaid_Credit_Transaction__c trxRecord = [SELECT Id, CPC_Prepaid_Credit__c, CPC_Transaction_Amount__c, CPC_Prepaid_Credit_Balance_Remaining__c FROM CPC_Prepaid_Credit_Transaction__c WHERE CPC_Prepaid_Credit__c = :testPPC.Id LIMIT 1];
            
            Assert.areNotEqual(null,  trxRecord, 'Transaction should be created'); //US 83585   OOB asserts
            
            Assert.areEqual(-100.00, trxRecord.CPC_Transaction_Amount__c, 'Transaction amount should match'); //US 83585 OOB asserts
            
            Assert.areEqual(200.00, trxRecord.CPC_Prepaid_Credit_Balance_Remaining__c, 'Remaining balance should match'); //US 83585 OOB asserts
            
        }
        Test.stopTest();
        
    }
    
    @isTest 
    static void testCreateOrderWithEmptyDealerLocation() {
        //get test account from setup
        Account testAccount = [SELECT Id, Name, AccountNumber, CurrencyIsoCode, Source__c FROM Account LIMIT 1];
        Contact testContact = [SELECT Id, Dealer_Location__r.Dealer_Code__c, Dealer_Location__r.Dealer_Name__c, Dealer_Location__r.Name, Dealer_Location__r.Dealer_Location_Name__c FROM Contact Where Dealer_Location__c=null LIMIT 1];
        CPC_Prepaid_Credit__c testPPC = [SELECT Id, Name FROM CPC_Prepaid_Credit__c LIMIT 1];
        
        //create serialized transaction list
        List<GC_CPC_POS_OrderController.TransactionWrapper> transactionWrappers = new List<GC_CPC_POS_OrderController.TransactionWrapper>();
        GC_CPC_POS_OrderController.TransactionWrapper wrapper = new GC_CPC_POS_OrderController.TransactionWrapper();
        wrapper.catCreditId = testPPC.Id;
        wrapper.catCreditName = testPPC.Name;
        wrapper.amountApplied = 50.00;
        wrapper.remainingBalance = 150.00;
        transactionWrappers.add(wrapper);
        
        String serializedTransactionList = JSON.serialize(transactionWrappers);
        User usr = [SELECT Id, Name FROM User WHERE   Email = 'bob@example.com' LIMIT 1];
        System.runAs(usr){
            //call createOrder method with invalid contact id
            String result = GC_CPC_POS_OrderController.createOrder(
                'DCN002',
                'INV002',
                'Standard',
                'WON002',
                50.00,
                testAccount.Id,
                testContact.Id,
                serializedTransactionList,
                'John2 Doe'
            );
            
            Assert.areEqual('EMPTY_DEALER_LOCATION', result, 'indicates and empty dealer location');//US 83585  OOB asserts
            
        }
    }
    //US-83585 -Starts Add this new method for code coverage
    // This test method is used to cover code when user trying to create order without Account record and we get null value
    @isTest 
    static void testCreateOrderWithOutAccountAccess() {
        Id prepaidCreditAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type')?.getRecordTypeId();
        //retrieve test Account and Contact from setup
        Account testAccount = [SELECT Id, Name, AccountNumber, CurrencyIsoCode, SOURCE__c FROM Account WHERE RecordTypeId =: prepaidCreditAccountRTId LIMIT 1];
        Contact testContact = [SELECT Id, Dealer_Location__r.Dealer_Code__c, Dealer_Location__r.Dealer_Name__c, Dealer_Location__r.Name, Dealer_Location__r.Dealer_Location_Name__c FROM Contact where Dealer_Location__c!=null LIMIT 1];
        
        CPC_Prepaid_Credit__c testPPC = [SELECT Id, Name FROM CPC_Prepaid_Credit__c LIMIT 1];
        //create serialized transaction list
        List<GC_CPC_POS_OrderController.TransactionWrapper> transactionWrappers = new List<GC_CPC_POS_OrderController.TransactionWrapper>();
        GC_CPC_POS_OrderController.TransactionWrapper wrapper = new GC_CPC_POS_OrderController.TransactionWrapper();
        wrapper.catCreditId = testPPC.Id;
        wrapper.catCreditName = testPPC.Name;
        wrapper.amountApplied = 100.00;
        wrapper.remainingBalance = 200.00;
        transactionWrappers.add(wrapper);
        
        String serializedTransactionList = JSON.serialize(transactionWrappers);
        User usr = [SELECT Id, Name FROM User WHERE   Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        System.runAs(usr){
            
            //call createOrder method
            String posOrderNumber = GC_CPC_POS_OrderController.createOrder(
                'DCN001',
                'INV001',
                'Standard',
                'WON001',
                100.00,
                testAccount.Id,
                testContact.Id,
                serializedTransactionList,
                'John2 Doe'
            );
            System.debug('[#] posOrderNumber >>> ' + posOrderNumber);
            //validate result
            Assert.areEqual(NULL, posOrderNumber, 'POS Order number shouldbe null as user don\'\t access to account record');  
            
            
        }
        Test.stopTest();
        
    }
    
    //US-83585 Added this new method for code coverage
    //An exception is anticipated because the  CPC_Transaction_Amount__c amount must be negative for a Purchase transaction type. A validation rule is in place to enforce this constraint and will throw an error when a positive amount is submitted.
    @isTest 
    static void testCreateOrderExceptionCheck() {
        Id prepaidCreditAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type')?.getRecordTypeId();
        //retrieve test Account and Contact from setup
        Account testAccount = [SELECT Id, Name, AccountNumber, CurrencyIsoCode, SOURCE__c FROM Account WHERE RecordTypeId =: prepaidCreditAccountRTId LIMIT 1];
        Contact testContact = [SELECT Id, Dealer_Location__r.Dealer_Code__c, Dealer_Location__r.Dealer_Name__c, Dealer_Location__r.Name, Dealer_Location__r.Dealer_Location_Name__c FROM Contact where Dealer_Location__c!=null LIMIT 1];
        
        CPC_Prepaid_Credit__c testPPC = [SELECT Id, Name FROM CPC_Prepaid_Credit__c LIMIT 1];
        //83585 fetch dealer location
        Dealer_Location__c dealerLocation = [SELECT id from Dealer_Location__c where Active__c=TRUE LIMIT 1];
        //create serialized transaction list
        List<GC_CPC_POS_OrderController.TransactionWrapper> transactionWrappers = new List<GC_CPC_POS_OrderController.TransactionWrapper>();
        GC_CPC_POS_OrderController.TransactionWrapper wrapper = new GC_CPC_POS_OrderController.TransactionWrapper();
        wrapper.catCreditId = testPPC.Id;
        wrapper.catCreditName = testPPC.Name;
        wrapper.amountApplied = -100.00;
        wrapper.remainingBalance = 200.00;
        transactionWrappers.add(wrapper);
        
        String serializedTransactionList = JSON.serialize(transactionWrappers);
        //US-83585   Fetching user to run method as run as user
        User usr = [SELECT Id, Name FROM User WHERE   Email = 'bob@example.com' LIMIT 1];
        
        testAccount.ownerId=usr.Id;
        update testAccount;
        dealerLocation.ownerId=usr.Id;
        update dealerLocation;
        
        Test.startTest();

        System.runAs(usr){
            try{
                //call createOrder method
                String posOrderNumber = GC_CPC_POS_OrderController.createOrder(
                    'DCN001',
                    'INV001',
                    'Standard',
                    'WON001',
                    100.00,
                    testAccount.Id,
                    testContact.Id,
                    serializedTransactionList,
                    'John2 Doe'
                );
                
                Assert.fail('Exception Expected as purchase amount should be negative for Purchase Transaction type');
            }catch(Exception ex){
                Boolean isExceptionExpected= String.valueof(ex).contains('exception');
                Assert.isTrue(isExceptionExpected); // Assertion for exception as exception is expected
            }
        }
        Test.stopTest();
        
    }
        //US-83585 Added this new method for code coverage
        //Return Null when transaction data is empty while order creation
    @isTest 
    static void testCreateOrderEmptyTransaction() {
        Id prepaidCreditAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type')?.getRecordTypeId();
        //retrieve test Account and Contact from setup
        Account testAccount = [SELECT Id, Name, AccountNumber, CurrencyIsoCode, SOURCE__c FROM Account WHERE RecordTypeId =: prepaidCreditAccountRTId LIMIT 1];
        Contact testContact = [SELECT Id, Dealer_Location__r.Dealer_Code__c, Dealer_Location__r.Dealer_Name__c, Dealer_Location__r.Name, Dealer_Location__r.Dealer_Location_Name__c FROM Contact where Dealer_Location__c!=null LIMIT 1];
        
        CPC_Prepaid_Credit__c testPPC = [SELECT Id, Name FROM CPC_Prepaid_Credit__c LIMIT 1];
        //create serialized transaction list
        List<GC_CPC_POS_OrderController.TransactionWrapper> transactionWrappers = new List<GC_CPC_POS_OrderController.TransactionWrapper>();
        GC_CPC_POS_OrderController.TransactionWrapper wrapper = new GC_CPC_POS_OrderController.TransactionWrapper();
       
        String serializedTransactionList = JSON.serialize(transactionWrappers);
        User usr = [SELECT Id, Name FROM User WHERE   Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        System.runAs(usr){
                //call createOrder method
                String posOrderNumber = GC_CPC_POS_OrderController.createOrder(
                    'DCN001',
                    'INV001',
                    'Standard',
                    'WON001',
                    100.00,
                    testAccount.Id,
                    testContact.Id,
                    serializedTransactionList,
                    'John2 Doe'
                );
                 Assert.areEqual(NULL, posOrderNumber, 'Null Excpected as we sent empty transaction details'); 
        }
        Test.stopTest();
        
    }
//US-83585 Ends
    
}