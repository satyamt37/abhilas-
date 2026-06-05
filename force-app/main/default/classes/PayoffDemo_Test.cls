@isTest
private class PayoffDemo_Test {

    @TestSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'Test Payoff Demo Account');
        insert testAccount;

        Case testCase = new Case(
            Subject = 'Test Payoff Request 001-70050364',
            Status = 'Open',
            Type = 'Buyout',
            Reason = 'New',
            AccountId = testAccount.Id
        );
        insert testCase;
    }

    // ─── SaveIntake ───

    @isTest
    static void testSaveIntake() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_SaveIntake.IntakeInput input = new PayoffDemo_SaveIntake.IntakeInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-70050364';
        input.payoffType = 'Full';
        input.payoffReason = 'Buyout';
        input.goodThroughDate = String.valueOf(Date.today().addDays(30));

        Test.startTest();
        List<PayoffDemo_SaveIntake.IntakeOutput> results =
            PayoffDemo_SaveIntake.saveIntake(new List<PayoffDemo_SaveIntake.IntakeInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].success, 'Intake should save successfully');
        System.assert(results[0].message.contains('001-70050364'), 'Message should include contract number');

        Case updated = [SELECT Payoff_Contract_Number__c, Payoff_Type__c, Payoff_Reason__c,
                                Payoff_Good_Through_Date__c
                         FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('001-70050364', updated.Payoff_Contract_Number__c);
        System.assertEquals('Full', updated.Payoff_Type__c);
        System.assertEquals('Buyout', updated.Payoff_Reason__c);
        System.assertNotEquals(null, updated.Payoff_Good_Through_Date__c);
    }

    @isTest
    static void testSaveIntakeInvalidId() {
        PayoffDemo_SaveIntake.IntakeInput input = new PayoffDemo_SaveIntake.IntakeInput();
        input.caseId = '500000000000000AAA'; // Non-existent
        input.contractNumber = '001-99999999';
        input.payoffType = 'Full';
        input.payoffReason = 'Buyout';

        Test.startTest();
        List<PayoffDemo_SaveIntake.IntakeOutput> results =
            PayoffDemo_SaveIntake.saveIntake(new List<PayoffDemo_SaveIntake.IntakeInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].success, 'Should fail for invalid Case ID');
    }

    // ─── EligibilityCheck ───

    @isTest
    static void testEligibilityCheckFull() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_EligibilityCheck.EligibilityInput input = new PayoffDemo_EligibilityCheck.EligibilityInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-70050364';
        input.payoffType = 'Full';

        Test.startTest();
        List<PayoffDemo_EligibilityCheck.EligibilityOutput> results =
            PayoffDemo_EligibilityCheck.checkEligibility(new List<PayoffDemo_EligibilityCheck.EligibilityInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].eligible, 'Auto-payoff should not be eligible');
        System.assert(results[0].failureReason.contains('Operating Lease'), 'Full payoff should return Operating Lease reason');
        System.assert(results[0].statusMessage.contains('Manual Required'), 'Status should indicate manual required');

        Case updated = [SELECT Payoff_Eligibility_Status__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('Manual Required', updated.Payoff_Eligibility_Status__c);
    }

    @isTest
    static void testEligibilityCheckPartial() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_EligibilityCheck.EligibilityInput input = new PayoffDemo_EligibilityCheck.EligibilityInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-70050364';
        input.payoffType = 'Partial';

        Test.startTest();
        List<PayoffDemo_EligibilityCheck.EligibilityOutput> results =
            PayoffDemo_EligibilityCheck.checkEligibility(new List<PayoffDemo_EligibilityCheck.EligibilityInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].eligible);
        System.assert(results[0].failureReason.contains('Cross-collateral'), 'Partial should trigger cross-collateral reason');
    }

    // ─── OracleOrchestration ───

    @isTest
    static void testOracleOrchestrationFull() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_OracleOrchestration.OrchestrationInput input = new PayoffDemo_OracleOrchestration.OrchestrationInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-70050364';
        input.payoffType = 'Full';

        Test.startTest();
        List<PayoffDemo_OracleOrchestration.OrchestrationOutput> results =
            PayoffDemo_OracleOrchestration.orchestrate(new List<PayoffDemo_OracleOrchestration.OrchestrationInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].success);
        System.assert(results[0].terminationQuoteNumber.startsWith('TQ-'), 'TQ number should start with TQ-');
        System.assert(results[0].statusSummary.contains('Full Termination'), 'Should indicate full termination');
        System.assert(results[0].statusSummary.contains('validated'), 'Should include validation step');

        Case updated = [SELECT Payoff_Quote_Number__c FROM Case WHERE Id = :testCase.Id];
        System.assert(updated.Payoff_Quote_Number__c.startsWith('TQ-'));
    }

    @isTest
    static void testOracleOrchestrationPartial() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_OracleOrchestration.OrchestrationInput input = new PayoffDemo_OracleOrchestration.OrchestrationInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-70050364';
        input.payoffType = 'Partial';

        Test.startTest();
        List<PayoffDemo_OracleOrchestration.OrchestrationOutput> results =
            PayoffDemo_OracleOrchestration.orchestrate(new List<PayoffDemo_OracleOrchestration.OrchestrationInput>{ input });
        Test.stopTest();

        System.assert(results[0].statusSummary.contains('Partial Termination'));
    }

    // ─── CalculatePayoff ───

    @isTest
    static void testCalculatePayoffFull() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_CalculatePayoff.CalculateInput input = new PayoffDemo_CalculatePayoff.CalculateInput();
        input.caseId = testCase.Id;
        input.terminationQuoteNumber = 'TQ-847392';
        input.goodThroughDate = String.valueOf(Date.today().addDays(30));
        input.payoffType = 'Full';

        Test.startTest();
        List<PayoffDemo_CalculatePayoff.CalculateOutput> results =
            PayoffDemo_CalculatePayoff.calculate(new List<PayoffDemo_CalculatePayoff.CalculateInput>{ input });
        Test.stopTest();

        System.assert(results[0].principalBalance > 0, 'Principal should be positive');
        System.assert(results[0].totalPayoffAmount > results[0].principalBalance, 'Total should exceed principal');
        System.assert(results[0].payoffSummary.contains('TQ-847392'), 'Summary should reference TQ number');
        System.assertNotEquals(null, results[0].goodThroughDate);

        Case updated = [SELECT Payoff_Total_Amount__c FROM Case WHERE Id = :testCase.Id];
        System.assert(updated.Payoff_Total_Amount__c > 0);
    }

    @isTest
    static void testCalculatePayoffPartial() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_CalculatePayoff.CalculateInput input = new PayoffDemo_CalculatePayoff.CalculateInput();
        input.caseId = testCase.Id;
        input.terminationQuoteNumber = 'TQ-999999';
        input.payoffType = 'Partial';

        Test.startTest();
        List<PayoffDemo_CalculatePayoff.CalculateOutput> results =
            PayoffDemo_CalculatePayoff.calculate(new List<PayoffDemo_CalculatePayoff.CalculateInput>{ input });
        Test.stopTest();

        System.assert(results[0].principalBalance > 0);
        // Partial payoffs should generate from a lower range
        System.assert(results[0].principalBalance <= 1500, 'Partial payoff principal should be in lower range');
    }

    @isTest
    static void testCalculatePayoffNoDate() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_CalculatePayoff.CalculateInput input = new PayoffDemo_CalculatePayoff.CalculateInput();
        input.caseId = testCase.Id;
        input.terminationQuoteNumber = 'TQ-111111';
        input.payoffType = 'Full';
        // No goodThroughDate — should default to today + 30

        Test.startTest();
        List<PayoffDemo_CalculatePayoff.CalculateOutput> results =
            PayoffDemo_CalculatePayoff.calculate(new List<PayoffDemo_CalculatePayoff.CalculateInput>{ input });
        Test.stopTest();

        System.assertEquals(String.valueOf(Date.today().addDays(30)), results[0].goodThroughDate);
    }

    // ─── AssetReview ───

    @isTest
    static void testAssetReviewFallback() {
        // No real assets exist in test context — should produce fallback demo data
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_AssetReview.AssetInput input = new PayoffDemo_AssetReview.AssetInput();
        input.caseId = testCase.Id;
        input.contractNumber = '001-70050364';

        Test.startTest();
        List<PayoffDemo_AssetReview.AssetOutput> results =
            PayoffDemo_AssetReview.reviewAssets(new List<PayoffDemo_AssetReview.AssetInput>{ input });
        Test.stopTest();

        System.assert(results[0].assetCount >= 2, 'Should generate at least 2 assets');
        System.assert(results[0].assetCount <= 4, 'Should generate at most 4 assets');
        System.assertEquals(true, results[0].hasMultipleAssets);
        System.assertEquals(true, results[0].hasTitledAssets);
        System.assert(results[0].assetList.contains('S/N:'), 'Asset list should include serial numbers');
        System.assert(results[0].statusMessage.contains('Assets Found'), 'Status should mention assets');
    }

    // ─── GeneratePayoffLetter ───

    @isTest
    static void testGeneratePayoffLetterWithTitle() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_GeneratePayoffLetter.LetterInput input = new PayoffDemo_GeneratePayoffLetter.LetterInput();
        input.caseId = testCase.Id;
        input.includeTitleRelease = true;

        Test.startTest();
        List<PayoffDemo_GeneratePayoffLetter.LetterOutput> results =
            PayoffDemo_GeneratePayoffLetter.generateLetter(new List<PayoffDemo_GeneratePayoffLetter.LetterInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].letterGenerated);
        System.assert(results[0].documentName.endsWith('.pdf'), 'Document should be a PDF');
        System.assert(results[0].documentsAttached.contains('Title Release'), 'Should include Title Release');
        System.assert(results[0].statusMessage.contains('Documents Generated'), 'Status should contain documents generated header');
        System.assert(results[0].statusMessage.contains('Payoff Letter'), 'Status should reference payoff letter');
    }

    // ─── LookupContract ───

    @isTest
    static void testLookupContractNoJunctions() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_LookupContract.LookupInput input = new PayoffDemo_LookupContract.LookupInput();
        input.caseId = testCase.Id;

        Test.startTest();
        List<PayoffDemo_LookupContract.LookupOutput> results =
            PayoffDemo_LookupContract.lookupContracts(new List<PayoffDemo_LookupContract.LookupInput>{ input });
        Test.stopTest();

        System.assertEquals(false, results[0].contractsFound, 'No contracts should be found in test context');
        System.assertEquals(0, results[0].contractCount);
    }

    @isTest
    static void testGeneratePayoffLetterWithoutTitle() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        PayoffDemo_GeneratePayoffLetter.LetterInput input = new PayoffDemo_GeneratePayoffLetter.LetterInput();
        input.caseId = testCase.Id;
        input.includeTitleRelease = false;

        Test.startTest();
        List<PayoffDemo_GeneratePayoffLetter.LetterOutput> results =
            PayoffDemo_GeneratePayoffLetter.generateLetter(new List<PayoffDemo_GeneratePayoffLetter.LetterInput>{ input });
        Test.stopTest();

        System.assertEquals(true, results[0].letterGenerated);
        System.assert(!results[0].documentsAttached.contains('Title Release'), 'Should NOT include Title Release');
    }

    // ─── ContractStart ───

    @isTest
    static void testContractStartNoContract() {
        PayoffDemo_ContractStart.StartInput input = new PayoffDemo_ContractStart.StartInput();
        input.contractId = 'a00000000000000AAA'; // Non-existent

        Test.startTest();
        List<PayoffDemo_ContractStart.StartOutput> results =
            PayoffDemo_ContractStart.startFromContract(new List<PayoffDemo_ContractStart.StartInput>{ input });
        Test.stopTest();

        System.assertEquals(null, results[0].caseId, 'Should return null caseId for missing contract');
        System.assert(results[0].statusMessage.contains('not found'), 'Should indicate contract not found');
    }

    @isTest
    static void testContractStartCreatesCase() {
        // Create a Contract_c__c with no linked Case
        Account testAccount = [SELECT Id FROM Account LIMIT 1];

        Contract_c__c testContract = new Contract_c__c(
            Account__c = testAccount.Id,
            Contract_Status__c = 'BOOKED'
        );
        insert testContract;

        PayoffDemo_ContractStart.StartInput input = new PayoffDemo_ContractStart.StartInput();
        input.contractId = testContract.Id;

        Test.startTest();
        List<PayoffDemo_ContractStart.StartOutput> results =
            PayoffDemo_ContractStart.startFromContract(new List<PayoffDemo_ContractStart.StartInput>{ input });
        Test.stopTest();

        System.assertNotEquals(null, results[0].caseId, 'Should create and return a Case ID');
        System.assertNotEquals(null, results[0].caseNumber, 'Should include Case Number');
        System.assertEquals(false, results[0].caseAlreadyExisted, 'Should indicate Case was newly created');
        System.assertEquals('BOOKED', results[0].contractStatus);
        System.assert(results[0].statusMessage.contains('Created new Case'), 'Should mention new Case created');

        // Verify junction was created
        List<CaseContract__c> junctions = [
            SELECT Id FROM CaseContract__c
            WHERE Case__c = :results[0].caseId AND Contract__c = :testContract.Id
        ];
        System.assertEquals(1, junctions.size(), 'Junction should be created');
    }

    @isTest
    static void testContractStartFindsExistingCase() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        Case existingCase = [SELECT Id FROM Case LIMIT 1];

        Contract_c__c testContract = new Contract_c__c(
            Account__c = testAccount.Id,
            Contract_Status__c = 'BOOKED'
        );
        insert testContract;

        // Create a pre-existing junction
        CaseContract__c junction = new CaseContract__c(
            Case__c = existingCase.Id,
            Contract__c = testContract.Id
        );
        insert junction;

        PayoffDemo_ContractStart.StartInput input = new PayoffDemo_ContractStart.StartInput();
        input.contractId = testContract.Id;

        Test.startTest();
        List<PayoffDemo_ContractStart.StartOutput> results =
            PayoffDemo_ContractStart.startFromContract(new List<PayoffDemo_ContractStart.StartInput>{ input });
        Test.stopTest();

        System.assertEquals(existingCase.Id, results[0].caseId, 'Should return existing Case ID');
        System.assertEquals(true, results[0].caseAlreadyExisted, 'Should indicate Case already existed');
        System.assert(results[0].statusMessage.contains('Found existing Case'), 'Should mention existing Case');
    }
}