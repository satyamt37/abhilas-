@isTest
private class LEX_NewCaseAssetsControllerTest {
    
    @testSetup
    static void setup() {
        // Create a test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        // Create a test Contract associated with the Account
        Contract_c__c testContract = new Contract_c__c(
            Name = '005-0072071-002',
            Account__c = testAccount.Id
        );
        insert testContract;
        
        // Create test Assets associated with the Contract
        Asset__c asset1 = new Asset__c(
            Name = 'Asset 1', 
            Contract_Number__c = testContract.Id
        );
        Asset__c asset2 = new Asset__c(
            Name = 'Asset 2', 
            Contract_Number__c = testContract.Id
        );
        insert new List<Asset__c>{asset1, asset2};
        
        // Create a Case with an associated Contract
        Case caseWithContract = new Case(
            AccountId = testAccount.Id,
            Subject = 'Case with contracts',
            Status = 'Open',
            Type = 'Contract Modification',
            Origin = 'Email'
        );
        
        // Create a Case without any associated Contract
        Case caseWithoutContract = new Case(
            AccountId = testAccount.Id,
            Subject = 'Case with no contracts',
            Status = 'Open',
            Type = 'Contract Modification',
            Origin = 'Email'
        );
        insert new List<Case>{caseWithContract, caseWithoutContract};
        
        // Link the Contract to the Case
        CaseContract__c caseContract = new CaseContract__c(
            Case__c = caseWithContract.Id,
            Contract__c = testContract.Id
        );
        insert caseContract;
        
        // Associate one of the Assets to the Case
        CaseAssets__c caseAsset = new CaseAssets__c(
            Case__c = caseWithContract.Id,
            Asset__c = asset1.Id
        );
        insert caseAsset;
    }
    
    @isTest
    static void testCheckError() {
        // Get the Case with no contracts
        Case caseWithoutContract = [SELECT Id FROM Case WHERE Subject = 'Case with no contracts' LIMIT 1];
        LEX_NewCaseAssetsController.error result = LEX_NewCaseAssetsController.checkError(caseWithoutContract.Id);
        System.assert(result.hasError, 'Expected an error when there are no associated contracts');
        System.assertEquals(System.Label.Case_Asset_No_Contract_Associated, result.errorMessage, 'Unexpected error message for no contracts case');
        
        // Get the Case with contracts
        Case caseWithContract = [SELECT Id FROM Case WHERE Subject = 'Case with contracts' LIMIT 1];
        result = LEX_NewCaseAssetsController.checkError(caseWithContract.Id);
        System.assert(!result.hasError, 'Did not expect an error when there are associated contracts');
    }
    
    @isTest
    static void testGetActiveCaseAssets() {
        Test.startTest();
        
        // Get the Case with contracts
        Case caseWithContract = [SELECT Id FROM Case WHERE Subject = 'Case with contracts' LIMIT 1];
        
        // Verify the number of active assets returned
        List<Asset__c> activeAssets = LEX_NewCaseAssetsController.getActiveCaseAssets(caseWithContract.Id);
        System.assertEquals(1, activeAssets.size(), 'Expected 1 active asset that is not already associated with the case');
        
        // Simulate saving the active asset to the case
        LEX_NewCaseAssetsController.SaveCaseAsset(activeAssets, caseWithContract.Id);
        
        // Verify that there are no active assets left after saving
        activeAssets = LEX_NewCaseAssetsController.getActiveCaseAssets(caseWithContract.Id);
        System.assertEquals(0, activeAssets.size(), 'Expected 0 active assets after linking them to the case');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetInactiveCaseAssets() {
        Test.startTest();
        
        // Get the Case with contracts
        Case caseWithContract = [SELECT Id FROM Case WHERE Subject = 'Case with contracts' LIMIT 1];
        
        // Get all assets and mark them as inactive
        List<Asset__c> assetsToUpdate = [SELECT Id FROM Asset__c WHERE Contract_Number__c IN (SELECT Contract__c FROM CaseContract__c WHERE Case__c = :caseWithContract.Id)];
        for (Asset__c asset : assetsToUpdate) {
            asset.Disposition_Date__c = Date.today(); // Mark the assets as inactive
        }
        update assetsToUpdate;
        
        // Verify the number of inactive assets returned
        List<Asset__c> inactiveAssets = LEX_NewCaseAssetsController.getInactiveCaseAssets(caseWithContract.Id);
        System.assertEquals(1, inactiveAssets.size(), 'Expected 1 inactive asset that is not already associated with the case');
        
        // Simulate saving the inactive asset to the case
        LEX_NewCaseAssetsController.SaveCaseAsset(inactiveAssets, caseWithContract.Id);
        
        // Verify that there are no inactive assets left after saving
        inactiveAssets = LEX_NewCaseAssetsController.getInactiveCaseAssets(caseWithContract.Id);
        System.assertEquals(0, inactiveAssets.size(), 'Expected 0 inactive assets after linking them to the case');
        
        Test.stopTest();
    }
    
    @isTest
    static void testSaveCaseAsset() {
        Test.startTest();
        
        // Get the Case with contracts
        Case caseWithContract = [SELECT Id FROM Case WHERE Subject = 'Case with contracts' LIMIT 1];
        
        // Get the active assets (there should be one since one was already linked in setup)
        List<Asset__c> activeAssets = LEX_NewCaseAssetsController.getActiveCaseAssets(caseWithContract.Id);
        
        // Save the active asset to the case
        Boolean success = LEX_NewCaseAssetsController.SaveCaseAsset(activeAssets, caseWithContract.Id);
        System.assert(success, 'Expected the SaveCaseAsset method to return true');
        
        // Verify that the CaseAssets__c records were created
        List<CaseAssets__c> caseAssets = [SELECT Id, Asset__c FROM CaseAssets__c WHERE Case__c = :caseWithContract.Id];
        System.assertEquals(2, caseAssets.size(), 'Expected 2 CaseAssets__c records linked to the case');
        
        Test.stopTest();
    }
}