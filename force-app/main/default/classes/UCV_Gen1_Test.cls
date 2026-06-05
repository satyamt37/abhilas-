@isTest
private class UCV_Gen1_Test {

    // Helper method to create test Accounts
    private static List<Account> createTestAccounts(Integer count) {
        List<Account> accounts = new List<Account>();

        // Safely get a valid record type ID for Account
        Id recordTypeId;
        Map<String, Schema.RecordTypeInfo> recordTypeMap = Schema.SObjectType.Account.getRecordTypeInfosByName();
        if (recordTypeMap.containsKey('Business')) {
            recordTypeId = recordTypeMap.get('Business').getRecordTypeId();
        } else {
            recordTypeId = null;
            for (Schema.RecordTypeInfo rtInfo : Schema.SObjectType.Account.getRecordTypeInfos()) {
                if (rtInfo.isAvailable()) {
                    recordTypeId = rtInfo.getRecordTypeId();
                    break;
                }
            }
        }

        for (Integer i = 0; i < count; i++) {
            accounts.add(new Account(
                Name = 'Test Account ' + i,
                RR_CCID__c = 'SharedCCID',
                AccountNumber = 'TESTACCT-' + String.valueOf(System.now().getTime()) + '-' + i,
                RecordTypeId = recordTypeId
            ));
        }
        insert accounts;
        return accounts;
    }

    @isTest
    static void testGetCardTitle() {
        Test.startTest();
        String title = UCV_Gen1_Controller.getCardTitle('UCV_Gen1_Account');
        Test.stopTest();
    }

    @isTest
    static void testGetNoDataMessage() {
        Test.startTest();
        String msg = UCV_Gen1_Controller.getNoDataMessage('UCV_Gen1_Account');
        Test.stopTest();
    }

    @isTest
    static void testGetColumnConfig() {
        Test.startTest();
        List<Object> columns = UCV_Gen1_Controller.getColumnConfig('UCV_Gen1_Account');
        Test.stopTest();
    }

    @isTest
    static void testGetPaginatedAccountsIncludingCurrent() {
        List<Account> accounts = createTestAccounts(10);

        Test.startTest();
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            5, // pageSize
            0, // pageNumber
            'Name', // sortBy
            'asc', // sortDirection
            false // excludeCurrentAccount - include the current account
        );
        Test.stopTest();
    }

    @isTest
    static void testGetPaginatedAccountsExcludingCurrent() {
        List<Account> accounts = createTestAccounts(10);

        Test.startTest();
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            5, // pageSize
            0, // pageNumber
            'Name', // sortBy
            'asc', // sortDirection
            true // excludeCurrentAccount - exclude the current account
        );
        Test.stopTest();
    }

    @isTest
    static void testPaginationBoundary() {
        List<Account> accounts = createTestAccounts(2);

        Test.startTest();
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            1, // pageSize
            1, // pageNumber (next page)
            null,
            null,
            true // excludeCurrentAccount
        );
        Test.stopTest();
    }

    @isTest
    static void testInvalidAccountId() {
        Test.startTest();
        try {
            UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
                null,
                'UCV_Gen1_Account',
                10,
                0,
                null,
                null,
                false
            );
        } catch (AuraHandledException e) {
            // Exception expected - just catching for coverage
        }
        Test.stopTest();
    }

    @isTest
    static void testBlankCCID() {
        Account acc = new Account(Name = 'Test Account', RR_CCID__c = null);
        insert acc;

        Test.startTest();
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            acc.Id,
            'UCV_Gen1_Account',
            10,
            0,
            null,
            null,
            false
        );
        Test.stopTest();
    }

    @isTest
    static void testSortingAndDirection() {
        List<Account> accounts = createTestAccounts(5);

        Test.startTest();
        // Test ascending sort
        Map<String, Object> resultAsc = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            'Name',
            'asc',
            false
        );

        // Test descending sort
        Map<String, Object> resultDesc = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            'Name',
            'desc',
            false
        );
        Test.stopTest();
    }

    @isTest
    static void testHelperQueryAccountsSystemMode() {
        List<Account> accounts = createTestAccounts(10);
        Set<String> fieldNames = new Set<String>{'Id', 'Name', 'RR_CCID__c', 'RecordType.Name'};

        Test.startTest();
        List<Account> results = UCV_Gen1_Helper.queryAccountsSystemModeWithPagination(
            'SharedCCID',
            accounts[0].Id,
            fieldNames,
            'Name',
            'ASC',
            5,
            0,
            true
        );
        Test.stopTest();
    }

    @isTest
    static void testHelperCountMatchingAccounts() {
        List<Account> accounts = createTestAccounts(10);

        Test.startTest();
        Integer countIncluding = UCV_Gen1_Helper.countMatchingAccounts(
            'SharedCCID',
            accounts[0].Id,
            false
        );
        
        Integer countExcluding = UCV_Gen1_Helper.countMatchingAccounts(
            'SharedCCID',
            accounts[0].Id,
            true
        );
        Test.stopTest();
    }

    @isTest
    static void testAftermarketAccountHandling() {
        List<Account> accounts = createTestAccounts(2);
        
        Test.startTest();
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            'Name',
            'asc',
            false
        );
        Test.stopTest();
    }

    @isTest
    static void testAccountWrapperStructure() {
        List<Account> accounts = createTestAccounts(2);

        Test.startTest();
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            null,
            null,
            false
        );
        Test.stopTest();
    }

    @isTest
    static void testDefaultSortBehavior() {
        List<Account> accounts = createTestAccounts(5);

        Test.startTest();
        // Call with null sort parameters to test default behavior
        Map<String, Object> result = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            accounts[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            null, // sortBy
            null, // sortDirection
            false
        );
        Test.stopTest();
    }

    @isTest
    static void testMultipleCCIDs() {
        // Create accounts with different CCIDs
        List<Account> group1 = new List<Account>();
        List<Account> group2 = new List<Account>();
        
        String timestamp = String.valueOf(System.now().getTime());
        
        for (Integer i = 0; i < 3; i++) {
            group1.add(new Account(
                Name = 'Group1 Account ' + i, 
                RR_CCID__c = 'CCID-001',
                AccountNumber = 'G1-' + timestamp + '-' + i
            ));
            group2.add(new Account(
                Name = 'Group2 Account ' + i, 
                RR_CCID__c = 'CCID-002',
                AccountNumber = 'G2-' + timestamp + '-' + i
            ));
        }
        
        insert group1;
        insert group2;

        Test.startTest();
        Map<String, Object> result1 = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            group1[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            null,
            null,
            true
        );
        
        Map<String, Object> result2 = UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID(
            group2[0].Id,
            'UCV_Gen1_Account',
            10,
            0,
            null,
            null,
            true
        );
        Test.stopTest();
    }
}