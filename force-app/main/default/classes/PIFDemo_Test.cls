@isTest
private class PIFDemo_Test {

    @TestSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'Test PIF Demo Account');
        insert testAccount;

        Case testCase = new Case(
            Subject = 'Test PIF Request',
            Status = 'Open',
            Type = 'Buyout',
            AccountId = testAccount.Id
        );
        insert testCase;
    }

    // ─── ContractIntake ───

    @isTest
    static void testContractIntakeFromCaseJunction() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_ContractIntake.IntakeInput input = new PIFDemo_ContractIntake.IntakeInput();
        input.caseId = testCase.Id;
        // No contractNumber or contractId — will fall through to junction path
        // Since no junction exists in test, should return not found

        Test.startTest();
        List<PIFDemo_ContractIntake.IntakeOutput> results =
            PIFDemo_ContractIntake.lookupContract(new List<PIFDemo_ContractIntake.IntakeInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].contractFound, 'Should not find contract without junction data');
        System.assert(results[0].statusMessage.contains('not found'), 'Status should indicate not found');
    }

    @isTest
    static void testContractIntakeByNumber() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_ContractIntake.IntakeInput input = new PIFDemo_ContractIntake.IntakeInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-DOESNOTEXIST';

        Test.startTest();
        List<PIFDemo_ContractIntake.IntakeOutput> results =
            PIFDemo_ContractIntake.lookupContract(new List<PIFDemo_ContractIntake.IntakeInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].contractFound, 'Should not find non-existent contract');
    }

    @isTest
    static void testContractIntakeById() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_ContractIntake.IntakeInput input = new PIFDemo_ContractIntake.IntakeInput();
        input.caseId = testCase.Id;
        input.contractId = null; // Test null contractId path

        Test.startTest();
        List<PIFDemo_ContractIntake.IntakeOutput> results =
            PIFDemo_ContractIntake.lookupContract(new List<PIFDemo_ContractIntake.IntakeInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].contractFound, 'Should not find contract with fake ID');
    }

    // ─── EligibilityCheck ───

    @isTest
    static void testEligibilityCheckClean() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_EligibilityCheck.EligibilityInput input = new PIFDemo_EligibilityCheck.EligibilityInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-DOESNOTEXIST';

        Test.startTest();
        List<PIFDemo_EligibilityCheck.EligibilityOutput> results =
            PIFDemo_EligibilityCheck.checkEligibility(new List<PIFDemo_EligibilityCheck.EligibilityInput>{ input });
        Test.stopTest();

        // With no contract found, all checks pass by default
        System.assertEquals(true, results[0].eligible, 'Should be eligible when no contract flags found');
        System.assertEquals(false, results[0].hasExceptions, 'Should have no exceptions');
        System.assert(results[0].flagsSummary.contains('✅'), 'Should have passing checks');

        Case updated = [SELECT Payoff_Eligibility_Status__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Eligible', updated.Payoff_Eligibility_Status__c);
    }

    @isTest
    static void testEligibilityCheckWithAccountId() {
        Case testCase = [SELECT Id, AccountId FROM Case LIMIT 1];

        PIFDemo_EligibilityCheck.EligibilityInput input = new PIFDemo_EligibilityCheck.EligibilityInput();
        input.caseId = testCase.Id;
        input.contractAccountId = testCase.AccountId;

        Test.startTest();
        List<PIFDemo_EligibilityCheck.EligibilityOutput> results =
            PIFDemo_EligibilityCheck.checkEligibility(new List<PIFDemo_EligibilityCheck.EligibilityInput>{ input });
        Test.stopTest();

        // No Option Resolution cases exist, so should pass
        System.assertEquals(true, results[0].eligible);
        System.assertEquals(false, results[0].hasTitledAssets, 'No assets exist so no titled assets');
    }

    // ─── ExceptionRouter ───

    @isTest
    static void testExceptionRouterRetention() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_ExceptionRouter.RouterInput input = new PIFDemo_ExceptionRouter.RouterInput();
        input.caseId = testCase.Id;
        input.exceptionType = 'Retention Clearing';
        input.exceptionDetails = 'Early Termination Comment contains Retention Clearing';

        Test.startTest();
        List<PIFDemo_ExceptionRouter.RouterOutput> results =
            PIFDemo_ExceptionRouter.routeException(new List<PIFDemo_ExceptionRouter.RouterInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].routed, 'Should route successfully');
        System.assert(results[0].reviewerQueue.contains('Retention'), 'Should route to retention queue');
        System.assert(results[0].routingMessage.contains('Retention Clearing'), 'Message should reference exception type');

        Case updated = [SELECT Payoff_Eligibility_Status__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Routed for Review', updated.Payoff_Eligibility_Status__c);
    }

    @isTest
    static void testExceptionRouterLegal() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_ExceptionRouter.RouterInput input = new PIFDemo_ExceptionRouter.RouterInput();
        input.caseId = testCase.Id;
        input.exceptionType = 'Legal/Repo Hold';

        Test.startTest();
        List<PIFDemo_ExceptionRouter.RouterOutput> results =
            PIFDemo_ExceptionRouter.routeException(new List<PIFDemo_ExceptionRouter.RouterInput>{ input });
        Test.stopTest();

        System.assert(results[0].reviewerQueue.contains('Legal'), 'Should route to legal queue');
    }

    @isTest
    static void testExceptionRouterCrossCollateral() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_ExceptionRouter.RouterInput input = new PIFDemo_ExceptionRouter.RouterInput();
        input.caseId = testCase.Id;
        input.exceptionType = 'Cross-Collateral';

        Test.startTest();
        List<PIFDemo_ExceptionRouter.RouterOutput> results =
            PIFDemo_ExceptionRouter.routeException(new List<PIFDemo_ExceptionRouter.RouterInput>{ input });
        Test.stopTest();

        System.assert(results[0].reviewerQueue.contains('Collateral'), 'Should route to collateral queue');
    }

    // ─── LetterLienDecision ───

    @isTest
    static void testLetterLienDecisionNoTitle() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_LetterLienDecision.DecisionInput input = new PIFDemo_LetterLienDecision.DecisionInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-00123456';
        input.hasTitledAssets = false;

        Test.startTest();
        List<PIFDemo_LetterLienDecision.DecisionOutput> results =
            PIFDemo_LetterLienDecision.makeDecision(new List<PIFDemo_LetterLienDecision.DecisionInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].pifLetterApproved, 'PIF letter should be approved');
        System.assertEquals(true, results[0].lienReleaseApproved, 'Lien release should be approved');
        System.assertEquals(false, results[0].titleReleaseRequired, 'Title release should not be required');
        System.assert(results[0].decisionSummary.contains('Not Required'), 'Summary should indicate no title needed');

        Case updated = [SELECT PIF_Letter_Status__c, PIF_Lien_Status__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Approved', updated.PIF_Letter_Status__c);
        System.assertEquals('Approved', updated.PIF_Lien_Status__c);
    }

    @isTest
    static void testLetterLienDecisionWithTitle() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_LetterLienDecision.DecisionInput input = new PIFDemo_LetterLienDecision.DecisionInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-00789012';
        input.hasTitledAssets = true;

        Test.startTest();
        List<PIFDemo_LetterLienDecision.DecisionOutput> results =
            PIFDemo_LetterLienDecision.makeDecision(new List<PIFDemo_LetterLienDecision.DecisionInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].titleReleaseRequired, 'Title release should be required');
        System.assert(results[0].decisionSummary.contains('Required'), 'Summary should indicate title required');
    }

    // ─── GenerateDocuments ───

    @isTest
    static void testGenerateDocumentsPIFOnly() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_GenerateDocuments.DocumentInput input = new PIFDemo_GenerateDocuments.DocumentInput();
        input.caseId = testCase.Id;
        input.includeLienRelease = false;
        input.includeTitleRelease = false;

        Test.startTest();
        List<PIFDemo_GenerateDocuments.DocumentOutput> results =
            PIFDemo_GenerateDocuments.generateDocuments(new List<PIFDemo_GenerateDocuments.DocumentInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].documentsGenerated, 'Documents should be generated');
        System.assert(results[0].documentList.contains('Paid-in-Full Letter'), 'Should include PIF letter');
        System.assert(!results[0].documentList.contains('Lien Release'), 'Should not include lien release');
    }

    @isTest
    static void testGenerateDocumentsFullPackage() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_GenerateDocuments.DocumentInput input = new PIFDemo_GenerateDocuments.DocumentInput();
        input.caseId = testCase.Id;
        input.includeLienRelease = true;
        input.includeTitleRelease = true;

        Test.startTest();
        List<PIFDemo_GenerateDocuments.DocumentOutput> results =
            PIFDemo_GenerateDocuments.generateDocuments(new List<PIFDemo_GenerateDocuments.DocumentInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].documentsGenerated);
        System.assert(results[0].documentList.contains('Paid-in-Full Letter'), 'Should include PIF letter');
        System.assert(results[0].documentList.contains('Lien Release'), 'Should include lien release');
        System.assert(results[0].documentList.contains('Title Release'), 'Should include title release');

        // Verify ContentVersion records were created
        List<ContentDocumentLink> links = [
            SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :testCase.Id
        ];
        System.assert(links.size() >= 1, 'Should have at least one document linked to case');
    }

    // ─── CaseClosure ───

    @isTest
    static void testCaseClosure() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_CaseClosure.ClosureInput input = new PIFDemo_CaseClosure.ClosureInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-00123456';

        Test.startTest();
        List<PIFDemo_CaseClosure.ClosureOutput> results =
            PIFDemo_CaseClosure.closeCase(new List<PIFDemo_CaseClosure.ClosureInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].caseClosed, 'Case should be closed');
        System.assert(results[0].auditSummary.contains('Manual steps avoided: 12'), 'Should show manual steps avoided');
        System.assert(results[0].auditSummary.contains('001-00123456'), 'Should reference contract number');

        Case updated = [SELECT Status FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Closed', updated.Status);

        List<CaseComment> comments = [SELECT CommentBody FROM CaseComment WHERE ParentId = :testCase.Id];
        System.assert(!comments.isEmpty(), 'Should have audit comment');
        System.assert(comments[0].CommentBody.contains('Agentforce'), 'Comment should reference Agentforce');
    }

    @isTest
    static void testCaseClosureNoContract() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PIFDemo_CaseClosure.ClosureInput input = new PIFDemo_CaseClosure.ClosureInput();
        input.caseId = testCase.Id;
        // No contract number

        Test.startTest();
        List<PIFDemo_CaseClosure.ClosureOutput> results =
            PIFDemo_CaseClosure.closeCase(new List<PIFDemo_CaseClosure.ClosureInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].caseClosed);
        System.assert(results[0].auditSummary.contains('N/A'), 'Should show N/A for missing contract');
    }
}