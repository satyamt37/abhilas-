@IsTest
private class THelper_Case_UpdateAccountFields_UT {

    @testSetup
    static void setupData() {
        // Prevent early return in the handler by setting Disable__c = true.
        // Your code returns early when Disable__c != true, so we set it to true to allow execution.
        insert new Enable_Triggers__c(Name = 'CaseTrigger_New', Disable__c = true);
    }

    // Utility factory methods
    private static Account makeAccount(String name) {
        Account a = new Account(Name = name);
        insert a;
        return a;
    }

    private static Case makeCase(Id accountId, String typeValue, String statusValue) {
        Case c = new Case(
            Subject   = 'Test ' + typeValue + ' - ' + statusValue,
            Origin    = 'Phone',
            AccountId = accountId,
            Type      = typeValue,
            Status    = statusValue
        );
        insert c;
        return c;
    }

    private static Case makeClosedCase(Id accountId, String typeValue, String statusValue) {
        Case c = new Case(
            Subject   = 'Test ' + typeValue + ' - ' + statusValue,
            Origin    = 'Phone',
            AccountId = accountId,
            Type      = typeValue,
            Status    = statusValue,
            FPD_Office__c ='ANZ',
            Office__c='test'
        );
        insert c;
        return c;
    }
    // -------- Insert path tests --------

    @IsTest
    static void test_Insert_Repossession_Open_SetsAccountFlagTrue() {
        Account a = makeAccount('Acme Repo A');
        Case c = makeCase(a.Id, 'Repossession', 'New'); // Open status

        THelper_Case_UpdateAccountFields handler = new THelper_Case_UpdateAccountFields();

        Test.startTest();
        handler.UpdateAccountFieldsInsert(new List<Case>{ c });
        Test.stopTest();

        a = [SELECT Last_Created_Case_Type__c, Repossession__c, Legal__c FROM Account WHERE Id = :a.Id];

        System.assertEquals('Repossession', a.Last_Created_Case_Type__c, 'Last_Created_Case_Type__c should reflect the case type.');
        System.assertEquals(true, a.Repossession__c, 'Repossession__c should be true for an open repossession case.');
    }

   

    @IsTest
    static void test_Insert_Repossession_ClosedFirstCall_SetsAccountFlagFalse() {
        Account a = makeAccount('Acme Repo B');
        Case c = makeCase(a.Id, 'Repossession', 'Closed - First Call');

        THelper_Case_UpdateAccountFields handler = new THelper_Case_UpdateAccountFields();

        Test.startTest();
        handler.UpdateAccountFieldsInsert(new List<Case>{ c });
        Test.stopTest();

        a = [SELECT Last_Created_Case_Type__c, Repossession__c FROM Account WHERE Id = :a.Id];

        System.assertEquals('Repossession', a.Last_Created_Case_Type__c);
        System.assertEquals(false, a.Repossession__c, 'Repossession__c should be false for Closed - First Call.');
    }

    // -------- Update path tests --------

    @IsTest
    static void test_Update_Repossession_To_Closed_ClearsAccountRepoFlag() {
        Account a = makeAccount('Acme Repo C');
        // Create an OPEN repossession case first
        Case existing = makeCase(a.Id, 'Repossession', 'Working');

        // Build "old" and "new" case versions (no need to perform actual DML update on Case)
        Case oldCase = existing.clone(true, true, true);  // preserve Id
        Case newCase = existing.clone(true, true, true);
        newCase.Status = 'Closed'; // simulate status change

        THelper_Case_UpdateAccountFields handler = new THelper_Case_UpdateAccountFields();

        Test.startTest();
        handler.UpdateAccountFieldsUpdate(new List<Case>{ newCase }, new Map<Id, Case>{ existing.Id => oldCase });
        Test.stopTest();

        a = [SELECT Repossession__c, Legal__c FROM Account WHERE Id = :a.Id];
        System.assertEquals(false, a.Repossession__c, 'Repossession__c should be cleared to false when repossession case is closed.');
    }

    @IsTest
    static void test_Update_Legal_To_Cancelled_ClearsAccountLegalFlag() {
        Account a = makeAccount('Acme Legal B');
        Case existing = makeCase(a.Id, 'Legal', 'Working');

        Case oldCase = existing.clone(true, true, true);
        Case newCase = existing.clone(true, true, true);
        newCase.Status = 'Cancelled'; // covered by update method

        THelper_Case_UpdateAccountFields handler = new THelper_Case_UpdateAccountFields();

        Test.startTest();
        handler.UpdateAccountFieldsUpdate(new List<Case>{ newCase }, new Map<Id, Case>{ existing.Id => oldCase });
        Test.stopTest();

        a = [SELECT Legal__c FROM Account WHERE Id = :a.Id];
        System.assertEquals(false, a.Legal__c, 'Legal__c should be cleared to false when legal case is cancelled.');
    }
}