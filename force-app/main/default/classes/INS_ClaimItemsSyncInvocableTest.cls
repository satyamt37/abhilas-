/**=================================================================
* @name: INS_ClaimItemsSyncInvocableTest
* @author: Toluwani Aina-Badejo
* @date: 29th October 2025
* @description: Test class for INS_ClaimItemsSyncInvocable.
*
* Date  Modified   Modified By            Description of the update
  29 Oct 2025      Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class INS_ClaimItemsSyncInvocableTest {
    
    // Initialize constants and static variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String TEST_USERNAME = 'instestadmin@company.org';
    
    /**
* @description Test setup method to prepare the necessary data for testing.
*/
    @TestSetup
    private static void setupTestData() {
        // Start the test context
        Test.startTest();
        
        // User Setup
        User testUser = (User) INS_TestDataFactory.createSObject(new User(), 'INS_TestDataFactoryDefaults.AdminUserDefaults');
        testUser.Username = TEST_USERNAME;
        insert testUser;
        
        // Perform an assertion to verify user creation
        Assert.areNotEqual(null, testUser.Id, 'The test user record should have been created.');
        
        // Permission Set Assignment Setup
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Insurance_Claim_CE_Manager_Group' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(
            PermissionSetId = ps.Id,
            AssigneeId = testUser.Id
        );
        insert psa;
        
        // Perform an assertion to verify permission set assignment creation
        Assert.areNotEqual(null, psa.Id, 'The permission set assignment should have been created.');
        
        System.runAs(testUser) {
            // Account Setup
            Account testAccount = (Account) INS_TestDataFactory.createSObject(new Account(), 'INS_TestDataFactoryDefaults.AccountDefaults', true);
            
            // Perform an assertion to verify account creation
            Assert.areNotEqual(null, testAccount.Id, 'The test account record should have been created.');
            
            // Insurance Policy Setup
            InsurancePolicy testPolicy = (InsurancePolicy) INS_TestDataFactory.createSObject(
                new InsurancePolicy(),
                'INS_TestDataFactoryDefaults.InsurancePolicyDefaults'
            );
            testPolicy.NameInsuredId = testAccount.Id;
            insert testPolicy;
            
            // Perform an assertion to verify insurance policy creation
            Assert.areNotEqual(null, testPolicy.Id, 'The test insurance policy record should have been created.');
            
            // Insurance Policy Asset Setup
            List<SObject> sObjectList = INS_TestDataFactory.createSObjectList(
                new InsurancePolicyAsset(),
                2,
                'INS_TestDataFactoryDefaults.InsurancePolicyAssetDefaults'
            );
            List<InsurancePolicyAsset> policyAssets = new List<InsurancePolicyAsset>();
            for (Integer i = 0; i < sObjectList.size(); i++) {
                InsurancePolicyAsset newPolicyAsset = (InsurancePolicyAsset) sObjectList[i];
                newPolicyAsset.InsurancePolicyId = testPolicy.Id;
                policyAssets.add(newPolicyAsset);
            }
            insert policyAssets;
            
            // Perform an assertion to verify insurance policy asset creation
            Boolean allPolicyAssetIdsExist = policyAssets[0].Id != null && policyAssets[1].Id != null;
            Assert.areEqual(true, allPolicyAssetIdsExist, 'The test insurance policy assets should have been created.');
            
            // Retrieve the ID of the first test insurance policy asset
            Id testPolicyAssetId = policyAssets[0].Id;
            
            // Insurance Policy Coverage Setup
            InsurancePolicyCoverage testPolicyCoverage = (InsurancePolicyCoverage) INS_TestDataFactory.createSObject(
                new InsurancePolicyCoverage(),
                'INS_TestDataFactoryDefaults.InsurancePolicyCoverageDefaults'
            );
            testPolicyCoverage.InsurancePolicyId = testPolicy.Id;
            testPolicyCoverage.InsurancePolicyAssetId = testPolicyAssetId;
            insert testPolicyCoverage;
            
            // Perform an assertion to verify insurance policy coverage creation
            Assert.areNotEqual(null, testPolicyCoverage.Id, 'The test insurance policy coverage record should have been created.');
            
            // Claim Setup
            Claim testClaim = (Claim) INS_TestDataFactory.createSObject(new Claim(), 'INS_TestDataFactoryDefaults.CEClaimDefaults');
            testClaim.PolicyNumberId = testPolicy.Id;
            insert testClaim;
            
            // Perform an assertion to verify claim creation
            Assert.areNotEqual(null, testClaim.Id, 'The test claim record should have been created.');
            
            // Claim Item Setup
            ClaimItem testClaimItem = (ClaimItem) INS_TestDataFactory.createSObject(
                new ClaimItem(),
                'INS_TestDataFactoryDefaults.ClaimItemDefaults'
            );
            testClaimItem.ClaimId = testClaim.Id;
            testClaimItem.InsurancePolicyAssetId = testPolicyAssetId;
            testClaimItem.InsurancePolicyCoverageId = testPolicyCoverage.Id;
            insert testClaimItem;
            
            // Perform an assertion to verify claim item creation
            Assert.areNotEqual(null, testClaimItem.Id, 'The test claim item record should have been created.');
            
            // Claim Coverage Setup
            ClaimCoverage testClaimCoverage = (ClaimCoverage) INS_TestDataFactory.createSObject(
                new ClaimCoverage(),
                'INS_TestDataFactoryDefaults.ClaimCoverageDefaults'
            );
            testClaimCoverage.ClaimId = testClaim.Id;
            testClaimCoverage.InsurancePolicyAssetId = testPolicyAssetId;
            testClaimCoverage.InsurancePolicyCoverageId = testPolicyCoverage.Id;
            insert testClaimCoverage;
            
            // Perform an assertion to verify claim coverage creation
            Assert.areNotEqual(null, testClaimCoverage.Id, 'The test claim coverage record should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the syncClaimItemsAndCoverages method in the INS_ClaimItemsSyncInvocable class.
*/ 
    @IsTest
    private static void syncClaimItemsAndCoveragesTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name, OwnerId FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Retrieve a test ClaimItem record that is linked to the specified Claim,
        // and has associated InsurancePolicyAsset and InsurancePolicyCoverage records
        ClaimItem testClaimItem = [
            SELECT Id, Name, ClaimId,
            InsurancePolicyAssetId, InsurancePolicyCoverageId
            FROM ClaimItem
            WHERE ClaimId = :testClaim.Id
            AND InsurancePolicyAssetId != null
            AND InsurancePolicyCoverageId != null
            LIMIT 1
        ];
        
        // Retrieve a test InsurancePolicyAsset record that is not linked to the test Claim Item
        InsurancePolicyAsset testPolicyAsset = [SELECT Id FROM InsurancePolicyAsset WHERE Id != :testClaimItem.InsurancePolicyAssetId LIMIT 1];
        
        // Retrieve a test User record based on the defined username
        User testUser = [SELECT Id, Username FROM User WHERE Username = :TEST_USERNAME LIMIT 1];
        
        System.runAs(testUser) {
            // Start the test context
            Test.startTest();
            
            // Execute syncClaimItemsAndCoverages method test with a null input
            Boolean isExceptionThrown = false;
            try {
                INS_ClaimItemsSyncInvocable.syncClaimItemsAndCoverages(null);
            } catch (Exception e) {
                // Set flag to true if an exception is caught
                isExceptionThrown = true;
            }
            
            // Perform an assertion to ensure that an exception was thrown for a null input
            Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for a null input.');
            
            // Execute extractClaimAndAssetIds method test with null inputs
            INS_ClaimItemsSyncInvocable.extractClaimAndAssetIds(null, null, null, null);
            
            // Execute retrieveExistingClaimItems method test with a null input
            INS_ClaimItemsSyncInvocable.retrieveExistingClaimItems(null);
            
            // Execute retrieveAssetsAndCoverages method test with a null input
            INS_ClaimItemsSyncInvocable.retrieveAssetsAndCoverages(null);
            
            // Execute processInputs method test with null inputs
            INS_ClaimItemsSyncInvocable.processInputs(null, null, null);
            
            // Execute generateNewClaimItemsForMissingAssets method test with null inputs
            INS_ClaimItemsSyncInvocable.generateNewClaimItemsForMissingAssets(null, null, null, null);
            
            // Execute prepareItemsAndCoveragesForDeletion method test with null inputs
            INS_ClaimItemsSyncInvocable.prepareItemsAndCoveragesForDeletion(null, null, null);
            
            // Execute createClaimItems method test with a null input
            INS_ClaimItemsSyncInvocable.createClaimItems(null);
            
            // Create a new InputParameters instance to store input details for the syncClaimItemsAndCoverages method
            INS_ClaimItemsSyncInvocable.InputParameters inputParameters = new INS_ClaimItemsSyncInvocable.InputParameters();
            inputParameters.claimRecord = testClaim;
            inputParameters.selectedPolicyAssetIds = new List<Id>{testPolicyAsset.Id};
            inputParameters.deselectedPolicyAssetIds = new List<Id>{testClaimItem.InsurancePolicyAssetId};
            inputParameters.feature = INS_ClaimItemsSyncInvocable.PD_CLAIMS_FEATURE;
            
            // Execute syncClaimItemsAndCoverages method with a valid input
            INS_ClaimItemsSyncInvocable.syncClaimItemsAndCoverages(new List<INS_ClaimItemsSyncInvocable.InputParameters>{inputParameters});
            
            // End the test context
            Test.stopTest();
            
            // Retrieve all ClaimItem records linked to the test Claim
            List<ClaimItem> claimItems = [
                SELECT Id, InsurancePolicyAssetId
                FROM ClaimItem
                WHERE ClaimId = :testClaim.Id
            ];
            
            // Perform an assertion to ensure that only one claim item record is associated with the test claim
            Assert.areEqual(1, claimItems.size(), 'Only one claim item record should be associated with the test claim.');
            
            // Perform an assertion to ensure that the obsolete claim item record was replaced
            // with a new one associated with the selected insurance policy asset
            Assert.areEqual(
                testPolicyAsset.Id,
                claimItems[0].InsurancePolicyAssetId,
                'The obsolete claim item record should have been replaced with a new one associated with the selected insurance policy asset.'
            );
        }
    } // End of syncClaimItemsAndCoveragesTest method
}