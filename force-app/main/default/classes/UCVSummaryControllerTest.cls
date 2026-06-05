/**
 * @description Test class for UCVSummaryController and UCVSummaryHelper.
 *              Covers security checks, input validation, CCID-unified data
 *              gathering, note capping, and error handling.
 */
@IsTest
private class UCVSummaryControllerTest {

    @TestSetup
    static void setupTestData() {
        // Two Accounts with same CCID
        Account acct1 = new Account(
            Name = 'Test Account Alpha',
            RR_CCID__c = 'CCID-12345'
        );
        Account acct2 = new Account(
            Name = 'Test Account Beta',
            RR_CCID__c = 'CCID-12345'
        );
        // Account with no CCID
        Account acct3 = new Account(
            Name = 'Test Account No CCID'
        );
        insert new List<Account>{ acct1, acct2, acct3 };

        // Non-legal, open Cases for acct1
        List<Case> cases = new List<Case>();
        cases.add(new Case(
            AccountId = acct1.Id,
            Subject = 'Billing Issue',
            Status = 'New',
            Type = 'Service'
        ));
        cases.add(new Case(
            AccountId = acct1.Id,
            Subject = 'Technical Support',
            Status = 'In Progress',
            Type = 'Support'
        ));
        // Case for acct2
        cases.add(new Case(
            AccountId = acct2.Id,
            Subject = 'Account Change',
            Status = 'New',
            Type = 'Admin'
        ));
        // Legal type case (now included in results)
        cases.add(new Case(
            AccountId = acct1.Id,
            Subject = 'Legal Matter',
            Status = 'New',
            Type = 'Legal Action'
        ));
        // Excluded case — closed status (should be filtered out)
        cases.add(new Case(
            AccountId = acct1.Id,
            Subject = 'Old Issue',
            Status = 'Closed',
            Type = 'Service',
            FPD_Office__c = 'Nashville',
            Enforce_Validation_Rules__c = false
        ));
        insert cases;

        // Public Notes — 4 for first case (tests capping at 3)
        List<Public_Note__c> notes = new List<Public_Note__c>();
        for (Integer i = 0; i < 4; i++) {
            notes.add(new Public_Note__c(
                Account__c = acct1.Id,
                Case__c = cases[0].Id,
                Comments__c = 'Note ' + i + ' on billing issue'
            ));
        }
        // Note for acct2's case
        notes.add(new Public_Note__c(
            Account__c = acct2.Id,
            Case__c = cases[2].Id,
            Comments__c = 'Note on account change'
        ));
        // Unlinked note (no case)
        notes.add(new Public_Note__c(
            Account__c = acct1.Id,
            Comments__c = 'General observation note'
        ));
        insert notes;
    }

    // ═══════════════════════════════════════════════════════════════
    //  UCVSummaryController — getSummaryData
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testGetSummaryData_WithCCID() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account Alpha' LIMIT 1];

        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.getSummaryData(acct.Id);
        Test.stopTest();

        System.assertEquals('CCID-12345', result.ccid, 'CCID should match');
        System.assertEquals(2, result.unifiedAccountCount, 'Should find 2 unified accounts');
        System.assertEquals(null, result.errorMessage, 'No error expected');
    }

    @IsTest
    static void testGetSummaryData_NoCCID() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account No CCID' LIMIT 1];

        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.getSummaryData(acct.Id);
        Test.stopTest();

        System.assertEquals(null, result.ccid, 'CCID should be null');
        System.assertEquals(1, result.unifiedAccountCount, 'Should default to 1');
    }

    @IsTest
    static void testGetSummaryData_BlankId() {
        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.getSummaryData('');
        Test.stopTest();

        System.assertNotEquals(null, result.errorMessage, 'Should return error for blank Id');
    }

    @IsTest
    static void testGetSummaryData_InvalidId() {
        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.getSummaryData('INVALID_ID');
        Test.stopTest();

        System.assertNotEquals(null, result.errorMessage, 'Should return error for invalid Id');
    }

    // ═══════════════════════════════════════════════════════════════
    //  UCVSummaryController — generateSummary
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testGenerateSummary_NoCCID() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account No CCID' LIMIT 1];

        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.generateSummary(acct.Id, 6, 3);
        Test.stopTest();

        System.assertNotEquals(null, result.errorMessage, 'Should return error for missing CCID');
        System.assert(
            result.errorMessage.contains('RR_CCID__c'),
            'Error should mention missing CCID'
        );
    }

    @IsTest
    static void testGenerateSummary_WithData() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account Alpha' LIMIT 1];

        // Flow invocation will fail in test context (no prompt template)
        // but we validate data gathering worked
        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.generateSummary(acct.Id, 6, 3);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals('CCID-12345', result.ccid, 'CCID should be set');
        System.assertEquals(2, result.unifiedAccountCount, 'Should find 2 unified accounts');
    }

    @IsTest
    static void testGenerateSummary_InvalidParams() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account Alpha' LIMIT 1];

        // Test with out-of-range params — should be clamped, not error
        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.generateSummary(acct.Id, 999, -5);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should not be null even with extreme params');
        System.assertEquals('CCID-12345', result.ccid, 'CCID should still be set');
    }

    // ═══════════════════════════════════════════════════════════════
    //  UCVSummaryController — Input validation helpers
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testValidateAccountId_ValidId() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account Alpha' LIMIT 1];

        Test.startTest();
        Id result = UCVSummaryController.validateAccountId(acct.Id);
        Test.stopTest();

        System.assertEquals(acct.Id, result, 'Should return the same Account Id');
    }

    @IsTest
    static void testValidateAccountId_NonAccountId() {
        // Use a Case Id instead of Account Id
        Case c = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        try {
            UCVSummaryController.validateAccountId(c.Id);
            System.assert(false, 'Should have thrown an exception');
        } catch (AuraHandledException e) {
            System.assert(
                e.getMessage().contains('not an Account'),
                'Should indicate wrong object type'
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testClampInteger() {
        System.assertEquals(1, UCVSummaryController.clampInteger(null, 1, 24), 'Null should clamp to min');
        System.assertEquals(1, UCVSummaryController.clampInteger(0, 1, 24), 'Below min should clamp');
        System.assertEquals(24, UCVSummaryController.clampInteger(100, 1, 24), 'Above max should clamp');
        System.assertEquals(12, UCVSummaryController.clampInteger(12, 1, 24), 'In range should pass through');
    }

    // ═══════════════════════════════════════════════════════════════
    //  UCVSummaryHelper — Data operations
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testHelper_GetAccountById() {
        Account acct = [SELECT Id FROM Account WHERE Name = 'Test Account Alpha' LIMIT 1];

        Test.startTest();
        Account result = UCVSummaryHelper.getAccountById(acct.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should find target account');
        System.assertEquals('CCID-12345', result.RR_CCID__c, 'CCID should match');
    }

    @IsTest
    static void testHelper_GetAccountById_NotFound() {
        Test.startTest();
        // Fabricated Id that won't exist
        Account result = UCVSummaryHelper.getAccountById('001000000000000AAA');
        Test.stopTest();

        System.assertEquals(null, result, 'Should return null for non-existent account');
    }

    @IsTest
    static void testHelper_GetUnifiedAccounts() {
        Test.startTest();
        List<Account> results = UCVSummaryHelper.getUnifiedAccounts('CCID-12345');
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Should find 2 unified accounts');
    }

    @IsTest
    static void testHelper_GetCases() {
        List<Account> accounts = [SELECT Id FROM Account WHERE RR_CCID__c = 'CCID-12345'];
        Set<Id> accountIds = new Set<Id>();
        for (Account a : accounts) {
            accountIds.add(a.Id);
        }

        Test.startTest();
        List<Case> cases = UCVSummaryHelper.getCases(
            accountIds, Date.today().addMonths(-6)
        );
        Test.stopTest();

        // Should include legal cases but exclude Closed status
        System.assertEquals(4, cases.size(), 'Should find 4 open cases (including legal)');
        for (Case c : cases) {
            System.assert(
                !UCVSummaryHelper.EXCLUDED_STATUSES.contains(c.Status),
                'Should not include excluded status: ' + c.Status
            );
        }
    }

    @IsTest
    static void testHelper_CapNotesByCase() {
        Case c = [SELECT Id FROM Case WHERE Subject = 'Billing Issue' LIMIT 1];

        // Create notes list manually for controlled test
        List<Public_Note__c> notes = [
            SELECT Id, Name, Comments__c, Note_Type__c, CreatedDate, Case__c, Account__c
            FROM Public_Note__c
            WHERE Case__c = :c.Id
            ORDER BY CreatedDate DESC
        ];

        Test.startTest();
        UCVSummaryHelper.CappedNotesResult result =
            UCVSummaryHelper.capNotesByCase(notes, 3);
        Test.stopTest();

        System.assertEquals(3, result.notes.size(), 'Should cap at 3 notes per case');
        System.assertEquals(true, result.wasTruncated, 'Should flag truncation');
    }

    @IsTest
    static void testHelper_BuildFormattedData() {
        List<Account> accounts = UCVSummaryHelper.getUnifiedAccounts('CCID-12345');
        Set<Id> accountIds = new Set<Id>();
        for (Account a : accounts) {
            accountIds.add(a.Id);
        }

        List<Case> cases = UCVSummaryHelper.getCases(
            accountIds, Date.today().addMonths(-6)
        );
        List<Public_Note__c> notes = UCVSummaryHelper.getPublicNotes(
            accountIds, Date.today().addMonths(-6)
        );

        Test.startTest();
        String result = UCVSummaryHelper.buildFormattedData(cases, notes, accounts);
        Test.stopTest();

        System.assert(result.contains('=== Unified Customer Summary'), 'Should contain header');
        System.assert(result.contains('=== CASES ==='), 'Should contain cases section');
        System.assert(result.contains('=== PUBLIC NOTES ==='), 'Should contain notes section');
        System.assert(result.contains('Billing Issue'), 'Should contain case subject');
    }

    // ═══════════════════════════════════════════════════════════════
    //  UCVSummaryController — Additional coverage tests
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testGenerateSummary_NoCasesOrNotes() {
        // Account with CCID but no Cases or Public Notes — covers "no data" branch
        Account isolated = new Account(
            Name = 'Isolated Account',
            RR_CCID__c = 'CCID-NODATA'
        );
        insert isolated;

        Test.startTest();
        UCVSummaryController.SummaryResult result =
            UCVSummaryController.generateSummary(isolated.Id, 6, 3);
        Test.stopTest();

        System.assertNotEquals(null, result.errorMessage, 'Should return error when no data found');
        System.assert(
            result.errorMessage.contains('No significant interactions'),
            'Error should describe no data found'
        );
    }
}