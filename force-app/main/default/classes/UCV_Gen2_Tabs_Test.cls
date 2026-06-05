@isTest
public class UCV_Gen2_Tabs_Test {
    
    @testSetup
    static void setup() {
        // Create test account with CCID
        Account acc = new Account(
            Name = 'Test Account',
            RR_CCID__c = 'TEST123'
        );
        insert acc;
        
        // Create account without CCID for edge case testing
        Account accNoCCID = new Account(
            Name = 'No CCID Account'
        );
        insert accNoCCID;
        
        // Create related account with same CCID
        Account relatedAcc = new Account(
            Name = 'Related Account',
            RR_CCID__c = 'TEST123'
        );
        insert relatedAcc;
        
        // Create multiple Contacts
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 25; i++) {
            contacts.add(new Contact(
                FirstName = 'Test' + i,
                LastName = 'Contact' + i,
                AccountId = relatedAcc.Id,
                Email = 'test' + i + '@test.com'
            ));
        }
        insert contacts;
        
        // Create Contracts
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        for (Integer i = 0; i < 5; i++) {
            contracts.add(new Contract_c__c(
                Name = 'Contract' + i,
                Account__c = relatedAcc.Id,
                Contract_Status__c = 'BOOKED',
                Net_Investment__c = 50000.00 + (i * 1000),
                Commencement_Date__c = Date.today().addMonths(-i)
            ));
        }
        insert contracts;
        
        // Create Assets
        List<Asset__c> assets = new List<Asset__c>();
        for (Integer i = 0; i < 5; i++) {
            assets.add(new Asset__c(
                Name = 'Asset' + i,
                Contract_Number__c = contracts[0].Id,
                Asset_Status__c = 'BOOKED'
            ));
        }
        insert assets;
        
        // Create Cases
        List<Case> cases = new List<Case>();
        for (Integer i = 0; i < 5; i++) {
            cases.add(new Case(
                Subject = 'Case' + i,
                AccountId = relatedAcc.Id,
                Status = 'Open'
            ));
        }
        insert cases;
        
        // Create Open Billables
        List<Open_Billables__c> openBillables = new List<Open_Billables__c>();
        for (Integer i = 0; i < 5; i++) {
            openBillables.add(new Open_Billables__c(
                Contract__c = contracts[0].Id,
                Invoice_Amount__c = 1500.50 + (i * 100),
                Amount_Applied__c = 500.25 + (i * 50),
                Invoiced_Amount_Remaining__c = 1000.25 + (i * 50),
                Due_Date__c = Date.today().addDays(30 + i)
            ));
        }
        insert openBillables;
        
        // Create Related Receipts
        List<Related_Receipts__c> receipts = new List<Related_Receipts__c>();
        for (Integer i = 0; i < 5; i++) {
            receipts.add(new Related_Receipts__c(
                Contract__c = contracts[0].Id,
                Invoice_Amount__c = 2000.00 + (i * 200),
                Amount__c = 1800.75 + (i * 150),
                Due_Date__c = Date.today().addDays(-10 - i),
                Cash_Applied_Date__c = Date.today().addDays(-5 - i)
            ));
        }
        insert receipts;
        
        // Create Transaction History
        List<Transaction_History__c> transactions = new List<Transaction_History__c>();
        for (Integer i = 0; i < 5; i++) {
            transactions.add(new Transaction_History__c(
                Account__c = relatedAcc.Id,
                Transaction_Type_TSYS__c = 'PAYMENT',
                Original_Amount_TSYS__c = 3500.99 + (i * 500),
                Transaction_Date__c = Date.today().addDays(-30 + i)
            ));
        }
        insert transactions;
        
        // Create Public Notes for testing
        List<Public_Note__c> publicNotes = new List<Public_Note__c>();
        for (Integer i = 0; i < 5; i++) {
            publicNotes.add(new Public_Note__c(
                Account__c = relatedAcc.Id,
                Subject__c = 'Test Note Subject ' + i,
                Comments__c = '<p>This is a <strong>test comment</strong> with HTML tags for note ' + i + '. It has some special characters like &amp; and &quot;quotes&quot;.</p>',
                Note_Type__c = 'General Note',
                Created_By_Name__c = 'Test User ' + i
            ));
        }
        insert publicNotes;
    }
    
    // Test invalid inputs and edge cases
    @isTest
    static void testControllerInvalidInputs() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        // Test invalid recordId
        try {
            Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
                null, 'UCV_Gen2_Contacts', 10, 0, null, null
            );
        } catch (AuraHandledException e) {
            // Expected exception
        }
        
        // Test with wrong object type
        Contact con = [SELECT Id FROM Contact LIMIT 1];
        try {
            Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
                con.Id, 'UCV_Gen2_Contacts', 10, 0, null, null
            );
        } catch (AuraHandledException e) {
            // Expected exception
        }
        
        // Test no CCID scenario
        Account accNoCCID = [SELECT Id FROM Account WHERE Name = 'No CCID Account' LIMIT 1];
        Map<String, Object> emptyResult = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            accNoCCID.Id, 'UCV_Gen2_Contacts', 10, 0, null, null
        );
    }
    
    // Test Contacts tab
    @isTest
    static void testContactsTab() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 10, 0, 'LastName', 'asc'
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 10, 0, 'LastName', 'desc'
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 10, 1, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 5, 2, 'Email', 'asc'
        );
    }
    
    // Test Contracts and Assets tabs
    @isTest
    static void testContractsAndAssetsTabs() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contracts', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contracts', 10, 0, 'Name', 'desc'
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Assets', 10, 0, null, null
        );
    }
    
    // Test Cases tab
    @isTest
    static void testCasesTab() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Cases', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Cases', 10, 0, 'CaseNumber', 'asc'
        );
    }
    
    // Test Financial tabs (Invoices, Payments, Transactions)
    @isTest
    static void testFinancialTabs() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Retail_Open_Invoices', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Retail_Payments', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Commercial_Payments', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Commercial_Transactions', 10, 0, null, null
        );
    }
    
    // Test Public Notes tab (uses special 3+3 query logic)
    @isTest
    static void testPublicNotesTab() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Public_Notes', 10, 0, null, null
        );
        
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Public_Notes', 10, 0, 'Created_Date__c', 'desc'
        );
    }
    
    // Test column config and other support methods
    @isTest
    static void testColumnConfigAndSupportMethods() {
        // Test getColumnConfig for different tabs - hits buildFieldSet, detectFieldType
        List<Map<String, Object>> cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Contacts');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Contracts');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Assets');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Cases');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Retail_Open_Invoices');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Retail_Payments');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Commercial_Payments');
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Public_Notes');
        
        // Test other methods
        String title = UCV_Gen2_Tabs_Controller.getCardTitle('UCV_Gen2_Contacts');
        title = UCV_Gen2_Tabs_Controller.getCardTitle('UCV_Gen2_Contracts');
        title = UCV_Gen2_Tabs_Controller.getCardTitle('UCV_Gen2_Cases');
        
        String msg = UCV_Gen2_Tabs_Controller.getNoDataMessage('UCV_Gen2_Contacts');
        msg = UCV_Gen2_Tabs_Controller.getNoDataMessage('UCV_Gen2_Contracts');
        
        Integer size = UCV_Gen2_Tabs_Controller.getPageSize('UCV_Gen2_Contacts');
        size = UCV_Gen2_Tabs_Controller.getPageSize('UCV_Gen2_Contracts');
        
        List<UCV_Gen2_Tabs_Helper.TabConfig> tabs = UCV_Gen2_Tabs_Controller.getAllTabConfigs();
    }
    
    // Test Helper Contact and Contract queries
    @isTest
    static void testHelperContactAndContractQueries() {
        String ccid = 'TEST123';
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        // Test Contact queries
        Set<String> fields = new Set<String>{'Id', 'Name', 'Email', 'AccountId'};
        List<SObject> records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Contact', ccid, acc.Id, fields, null, null, null, 'Name', 'asc', 10, 0
        );
        
        records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Contact', ccid, acc.Id, fields, null, null, null, 'Name', 'desc', 10, 0
        );
        
        Integer count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Contact', ccid, acc.Id, null, null, null
        );
        
        // Test Contract queries
        fields = new Set<String>{'Id', 'Name', 'Contract_Status__c', 'Account__c'};
        records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Contract_c__c', ccid, acc.Id, fields, 'Contract_Status__c', 
            new Set<String>{'BOOKED'}, null, 'Name', 'asc', 10, 0
        );
        
        records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Contract_c__c', ccid, acc.Id, fields, 'Contract_Status__c', 
            new Set<String>{'BOOKED', 'EVERGREEN'}, null, 'Name', 'asc', 10, 0
        );
        
        count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Contract_c__c', ccid, acc.Id, 'Contract_Status__c', 
            new Set<String>{'BOOKED'}, null
        );
    }
    
    // Test Helper Asset and Case queries
    @isTest
    static void testHelperAssetAndCaseQueries() {
        String ccid = 'TEST123';
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        // Test Asset queries
        Set<String> fields = new Set<String>{'Id', 'Name', 'Asset_Status__c', 'Contract_Number__c'};
        List<SObject> records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Asset__c', ccid, acc.Id, fields, 'Asset_Status__c', 
            new Set<String>{'ACTIVE'}, null, 'Name', 'asc', 10, 0
        );
        
        Integer count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Asset__c', ccid, acc.Id, 'Asset_Status__c', 
            new Set<String>{'ACTIVE'}, null
        );
        
        // Test Case queries
        fields = new Set<String>{'Id', 'CaseNumber', 'Status', 'AccountId'};
        records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Case', ccid, acc.Id, fields, 'Status', 
            new Set<String>{'New'}, null, 'CreatedDate', 'asc', 10, 0
        );
        
        count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Case', ccid, acc.Id, 'Status', 
            new Set<String>{'New'}, null
        );
    }
    
    // Test Helper Financial object queries
    @isTest
    static void testHelperFinancialQueries() {
        String ccid = 'TEST123';
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        // Test Open Billables
        Set<String> fields = new Set<String>{'Id', 'Name', 'Contract__c'};
        List<SObject> records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Open_Billables__c', ccid, acc.Id, fields, null, null, 
            new Set<String>{'Retail'}, 'Name', 'asc', 10, 0
        );
        
        Integer count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Open_Billables__c', ccid, acc.Id, null, null, 
            new Set<String>{'Retail'}
        );
        
        // Test Related Receipts
        fields = new Set<String>{'Id', 'Name', 'Contract__c'};
        records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Related_Receipts__c', ccid, acc.Id, fields, null, null, 
            new Set<String>{'Retail'}, 'Name', 'asc', 10, 0
        );
        
        count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Related_Receipts__c', ccid, acc.Id, null, null, 
            new Set<String>{'Retail'}
        );
        
        // Test Transaction History
        fields = new Set<String>{'Id', 'Name', 'Transaction_Type_TSYS__c', 'Account__c'};
        records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Transaction_History__c', ccid, acc.Id, fields, 
            'Transaction_Type_TSYS__c', new Set<String>{'PAYMENT'}, 
            new Set<String>{'Commercial'}, 'CreatedDate', 'desc', 10, 0
        );
        
        count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Transaction_History__c', ccid, acc.Id, 
            'Transaction_Type_TSYS__c', new Set<String>{'PAYMENT'}, 
            new Set<String>{'Commercial'}
        );
    }
    
    // Test Helper Public Notes queries
    @isTest
    static void testHelperPublicNotesQueries() {
        String ccid = 'TEST123';
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        UCV_Gen2_Tabs_Helper.getConfig('UCV_Gen2_Contacts');
        UCV_Gen2_Tabs_Helper.getColumns('UCV_Gen2_Contacts');
        UCV_Gen2_Tabs_Helper.getAllTabConfigs();
        
        // Test Public Notes queries
        Set<String> fields = new Set<String>{'Id', 'Name', 'Subject__c', 'Comments__c', 'Note_Type__c', 'Created_Date__c', 'Created_By_Name__c', 'Account__r.RecordType.Name'};
        List<SObject> records = UCV_Gen2_Tabs_Helper.queryRecordsByObject(
            'Public_Note__c', ccid, acc.Id, fields, null, null, null, 'Created_Date__c', 'desc', 10, 0
        );
        
        Integer count = UCV_Gen2_Tabs_Helper.countRecordsByObject(
            'Public_Note__c', ccid, acc.Id, null, null, null
        );
        
        // Test special Public Notes dual query (3 retail + 3 commercial)
        records = UCV_Gen2_Tabs_Helper.queryPublicNotes(
            ccid, fields, 'Created_Date__c', 'DESC'
        );
        
        count = UCV_Gen2_Tabs_Helper.countPublicNotes(ccid);
    }
    
    // Test Helper utility methods
    @isTest
    static void testHelperUtilityMethods() {
        // Test HTML stripping
        String htmlContent = '<p>This is a <strong>test</strong> with &amp; and &quot;quotes&quot;.</p>';
        String stripped = UCV_Gen2_Tabs_Helper.stripHtmlTags(htmlContent);
        System.assert(stripped != null, 'Stripped content should not be null');
        System.assert(!stripped.contains('<p>'), 'HTML tags should be removed');
        System.assert(!stripped.contains('&amp;'), 'HTML entities should be decoded');
        
        // Test with null/blank
        String nullStripped = UCV_Gen2_Tabs_Helper.stripHtmlTags(null);
        System.assertEquals(null, nullStripped, 'Null input should return null');
        
        String blankStripped = UCV_Gen2_Tabs_Helper.stripHtmlTags('');
        System.assertEquals('', blankStripped, 'Blank input should return blank');
        
        // Test truncation
        String longText = 'This is a very long text that should be truncated after 20 characters';
        String truncated = UCV_Gen2_Tabs_Helper.truncateText(longText, 20);
        System.assertEquals(23, truncated.length(), 'Truncated text should be 20 chars + ...');
        System.assert(truncated.endsWith('...'), 'Truncated text should end with ellipsis');
        
        // Test truncation with short text
        String shortText = 'Short';
        String notTruncated = UCV_Gen2_Tabs_Helper.truncateText(shortText, 20);
        System.assertEquals(shortText, notTruncated, 'Short text should not be truncated');
        
        // Test truncation with null/zero
        String nullTruncated = UCV_Gen2_Tabs_Helper.truncateText(longText, null);
        System.assertEquals(longText, nullTruncated, 'Null length should not truncate');
        
        String zeroTruncated = UCV_Gen2_Tabs_Helper.truncateText(longText, 0);
        System.assertEquals(longText, zeroTruncated, 'Zero length should not truncate');
        
        // Test RecordType display label transformation
        String displayLabel = UCV_Gen2_Tabs_Helper.getRecordTypeDisplayLabel('Account', 'Unison Customer Account Type');
        System.assert(displayLabel != null, 'Display label should not be null');
        
        // Test with non-existent RecordType
        String unknownLabel = UCV_Gen2_Tabs_Helper.getRecordTypeDisplayLabel('Account', 'NonExistentType');
        System.assertEquals('NonExistentType', unknownLabel, 'Unknown type should return original');
        
        // Test with null
        String nullLabel = UCV_Gen2_Tabs_Helper.getRecordTypeDisplayLabel('Account', null);
        System.assertEquals(null, nullLabel, 'Null input should return null');
    }
    
    // Test additional Controller branches for coverage
    @isTest
    static void testControllerAdditionalBranches() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        // Test with sorting by different field types to hit detectFieldType branches
        Map<String, Object> result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 10, 0, 'Email', 'asc'
        );
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.containsKey('records'), 'Result should contain records key');
        System.assert(result.containsKey('totalCount'), 'Result should contain totalCount key');
        
        // Test sorting by CreatedDate (datetime field)
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Cases', 10, 0, 'CreatedDate', 'desc'
        );
        System.assertNotEquals(null, result, 'Result should not be null for Cases');
        
        // Test pagination edge cases
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 1, 0, null, null
        );
        System.assertNotEquals(null, result, 'Result with page size 1 should not be null');
        
        // Test with large page number (beyond data)
        result = UCV_Gen2_Tabs_Controller.getPaginatedRecords(
            acc.Id, 'UCV_Gen2_Contacts', 10, 100, null, null
        );
        List<Object> records = (List<Object>) result.get('records');
        System.assertEquals(0, records.size(), 'Large page offset should return empty records');
        
        // Test column configs with various objects to cover field type detection
        List<Map<String, Object>> cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Cases');
        System.assertNotEquals(null, cols, 'Column config should not be null');
        System.assert(cols.size() > 0, 'Should have at least one column');
        
        cols = UCV_Gen2_Tabs_Controller.getColumnConfig('UCV_Gen2_Commercial_Transactions');
        System.assertNotEquals(null, cols, 'Transaction column config should not be null');
        
        // Test getNoDataMessage with config that has custom message vs default
        String msg = UCV_Gen2_Tabs_Controller.getNoDataMessage('UCV_Gen2_Cases');
        System.assertNotEquals(null, msg, 'No data message should not be null');
        
        // Test getAllTabConfigs returns data
        List<UCV_Gen2_Tabs_Helper.TabConfig> tabs = UCV_Gen2_Tabs_Controller.getAllTabConfigs();
        System.assertNotEquals(null, tabs, 'Tab configs should not be null');
        System.assert(tabs.size() > 0, 'Should have at least one tab config');
    }
}