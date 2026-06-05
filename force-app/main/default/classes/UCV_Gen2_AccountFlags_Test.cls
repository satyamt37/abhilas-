@isTest
private class UCV_Gen2_AccountFlags_Test {
    
    @isTest
    static void testCoverage() {
        String ccid = '12345';
        
        Account catCardAccount = new Account(
            Name = 'Test CAT',
            RR_CCID__c = ccid,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Commercial Account Type').getRecordTypeId(),
            Default_Flag__c = true,
            Dispute_Case_Open_TSYS__c = true,
            My_Account__c = true,
            Mod_Flag__c = true,
            Past_Due_TSYS__c = true,
            Closed_TSYS__c = true,
            Charge_Off__c = true,
            Credit_Revoked_TSYS__c = true,
            Direct_Debit__c = true,
            Outside_Collection_Agency__c = true,
            Collection_Watch__c = true,
            Credit_Watch__c = true,
            Customer_Service_Watch__c = true,
            Other_Watch__c = true
        );
        insert catCardAccount;
        
        Account retailAccount = new Account(
            Name = 'Test Retail',
            RR_CCID__c = ccid,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Customer Account Type').getRecordTypeId(),
            Default_Flag__c = true,
            FRAUD__c = true,
            My_Account__c = true,
            Mod_Flag__c = true,
            Past_Due_TSYS__c = true,
            Repossession__c = true,
            Unapplied_Suspense__c = true,
            Direct_Debit__c = true,
            Legal_Flag__c = true,
            Non_Compliant__c = true
        );
        insert retailAccount;
        
        Case catCase = new Case(AccountId = catCardAccount.Id, Status = 'Open', Sub_Type__c = 'Bankruptcy');
        Case retailCase = new Case(AccountId = retailAccount.Id, Status = 'Open', Sub_Type__c = 'Bankruptcy');
        // CFCA Retail Approval — Customer Declined (tests Open Commercial Account Offer flag, condition 1)
        Case cfcaDeclinedCase = new Case(AccountId = retailAccount.Id, Type = 'CFCA Retail Approval', Status = 'Closed', Sub_Type__c = 'Customer Declined', FPD_Office__c = 'Nashville', Enforce_Validation_Rules__c = false);
        // CFCA Retail Approval — recent case within 120 days (tests Open Commercial Account Offer flag, condition 2)
        Case cfcaRecentCase = new Case(AccountId = catCardAccount.Id, Type = 'CFCA Retail Approval', Status = 'Open');
        insert new List<Case>{catCase, retailCase, cfcaDeclinedCase, cfcaRecentCase};
        
        contract_c__c contract = new contract_c__c(Account__c = retailAccount.Id, contract_status__c = 'BOOKED');
        insert contract;
        
        Asset__c asset = new Asset__c(
            Contract_Number__c = contract.Id,
            asset_status__c = 'BOOKED',
            RecordTypeId = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('Managed').getRecordTypeId(),
            PL_Machine_Status_TimeStamp__c = Datetime.now().addDays(-3),
            CVA__c = true
        );
        insert asset;
        
        Test.startTest();
        UCV_Gen2_AccountFlags_Helper.calculateFlagsForAccount(catCardAccount.Id);
        
        UCV_Gen2_AccountFlags_Controller controller = new UCV_Gen2_AccountFlags_Controller();
        controller.call('getAccountFlags', new Map<String, Object>{'input' => new Map<String, Object>{'accountId' => catCardAccount.Id}, 'output' => new Map<String, Object>(), 'options' => new Map<String, Object>()});
        controller.call('unknownAction', new Map<String, Object>{'input' => new Map<String, Object>(), 'output' => new Map<String, Object>(), 'options' => new Map<String, Object>()});
        controller.call('getAccountFlags', new Map<String, Object>{'input' => new Map<String, Object>(), 'output' => new Map<String, Object>(), 'options' => new Map<String, Object>()});
        controller.call('getAccountFlags', new Map<String, Object>{'input' => new Map<String, Object>{'accountId' => '001000000000000'}, 'output' => new Map<String, Object>(), 'options' => new Map<String, Object>()});
        controller.call('getAccountFlags', null);
        Test.stopTest();
    }

    @isTest
    static void testGetFlagConfig() {
        // CMDT records are visible in tests without @TestSetup.
        // This validates the query runs and returns valid structure.
        Test.startTest();
        List<Map<String, Object>> config = UCV_Gen2_AccountFlags_LWC_Controller.getFlagConfig();
        Test.stopTest();

        // Assert the query executed without error and returned results
        // (deployed CMDT records for Object_API_Name__c = 'UCV_AccountFlags')
        System.assertNotEquals(null, config, 'getFlagConfig() should not return null');
        // Each entry should have the expected keys
        if (!config.isEmpty()) {
            Map<String, Object> first = config[0];
            System.assert(first.containsKey('key'), 'Config entry should contain key');
            System.assert(first.containsKey('label'), 'Config entry should contain label');
            System.assert(first.containsKey('helpText'), 'Config entry should contain helpText');
            System.assert(first.containsKey('sortOrder'), 'Config entry should contain sortOrder');
            System.assert(first.containsKey('section'), 'Config entry should contain section');
        }
    }

    // ── LWC Controller: getAccountFlags tests ──

    @isTest
    static void testGetAccountFlags_HappyPath() {
        String ccid = 'LWC001';
        Account testAcct = new Account(
            Name = 'LWC Test Account',
            RR_CCID__c = ccid,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Commercial Account Type').getRecordTypeId(),
            Default_Flag__c = true,
            Past_Due_TSYS__c = true,
            Collection_Watch__c = true
        );
        insert testAcct;

        Test.startTest();
        Map<String, Boolean> flags = UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags(testAcct.Id);
        Test.stopTest();

        System.assertNotEquals(null, flags, 'Flags map should not be null');
        System.assert(flags.containsKey('DefaultCatCard'), 'Should contain DefaultCatCard key');
        System.assert(flags.containsKey('PastDueCatCard'), 'Should contain PastDueCatCard key');
        System.assert(flags.containsKey('CollectionWatch'), 'Should contain CollectionWatch key');
    }

    @isTest
    static void testGetAccountFlags_BlankId() {
        Boolean caught = false;
        Test.startTest();
        try {
            UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags('');
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();
        System.assert(caught, 'Should throw AuraHandledException for blank Id');
    }

    @isTest
    static void testGetAccountFlags_NullId() {
        Boolean caught = false;
        Test.startTest();
        try {
            UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags(null);
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();
        System.assert(caught, 'Should throw AuraHandledException for null Id');
    }

    @isTest
    static void testGetAccountFlags_InvalidFormat() {
        Boolean caught = false;
        Test.startTest();
        try {
            UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags('not-a-valid-id');
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();
        System.assert(caught, 'Should throw AuraHandledException for invalid Id format');
    }

    @isTest
    static void testGetAccountFlags_NonAccountId() {
        Contact c = new Contact(LastName = 'Test');
        insert c;

        Boolean caught = false;
        Test.startTest();
        try {
            UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags(c.Id);
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();
        System.assert(caught, 'Should throw AuraHandledException for non-Account Id');
    }

    @isTest
    static void testGetAccountFlags_NonExistentAccount() {
        // Use a syntactically valid Account Id that does not exist
        Boolean caught = false;
        Test.startTest();
        try {
            UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags('001000000000000AAA');
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();
        System.assert(caught, 'Should throw AuraHandledException for non-existent Account');
    }
}