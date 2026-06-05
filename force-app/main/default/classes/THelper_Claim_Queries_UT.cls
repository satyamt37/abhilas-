/**=================================================================
* @name: THelper_Claim_Queries_UT
* @author: Toluwani Aina-Badejo
* @date: 30th September 2025
* @description: Test class for THelper_Claim_Queries.
*
* Date  Modified   Modified By            Description of the update
  30 Sept 2025     Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class THelper_Claim_Queries_UT {
    
    // Initialize constants and static variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    
    /**
* @description Test setup method to prepare the necessary data for testing.
*/
    @TestSetup
    private static void setupTestData() {
        // Start the test context
        Test.startTest();
        
        // User Setup
        User testUser = (User) INS_TestDataFactory.createSObject(new User(), 'INS_TestDataFactoryDefaults.AdminUserDefaults', true);
        
        // Perform an assertion to verify user creation
        Assert.areNotEqual(null, testUser.Id, 'The test user record should have been created.');
        
        System.runAs(testUser) {
            // Claim Setup
            Claim testClaim = (Claim) INS_TestDataFactory.createSObject(new Claim(), 'INS_TestDataFactoryDefaults.CEClaimDefaults', true);
            
            // Perform an assertion to verify claim creation
            Assert.areNotEqual(null, testClaim.Id, 'The test claim record should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the beforeUpdate method in the THelper_Claim_Queries class.
*/
    @IsTest
    private static void beforeUpdateTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim oldClaim = [
            SELECT Id, Name, Status,
            RecordTypeId, INS_Sub_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Prepare new Claim record with changes
        Claim newClaim = oldClaim.clone(true, true, false, false);
        newClaim.Status = 'Adjudication';
        
        // Create a new THelper_Claim_Queries instance
        THelper_Claim_Queries claimQueriesInstance = THelper_Claim_Queries.getInstance();
        
        // Start the test context
        Test.startTest();
        
        // Execute beforeUpdate method with null inputs
        THelper_Claim_Queries.Service serviceInstance = new THelper_Claim_Queries.Service();
        serviceInstance.beforeUpdate(null, null);
        
        // Execute beforeUpdate method with valid inputs
        serviceInstance.beforeUpdate(new List<Claim>{newClaim}, new List<Claim>{oldClaim});
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the cached map is not empty for valid inputs
        Assert.areEqual(
            false,
            claimQueriesInstance.cachedProfilesMap.isEmpty(),
            'Profiles map should not be empty for valid inputs.'
        );
    } // End of beforeUpdateTest method
    
    /**
* @description Tests the behavior of the afterInsert method in the THelper_Claim_Queries class.
*/
    @IsTest
    private static void afterInsertTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Create a new THelper_Claim_Queries instance
        THelper_Claim_Queries claimQueriesInstance = THelper_Claim_Queries.getInstance();
        
        // Start the test context
        Test.startTest();
        
        // Execute afterInsert method with a null input
        THelper_Claim_Queries.Service serviceInstance = new THelper_Claim_Queries.Service();
        serviceInstance.afterInsert(null);
        
        // Execute afterInsert method with valid input
        serviceInstance.afterInsert(new List<Claim>{testClaim});
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the cached map is not empty for valid input
        Assert.areEqual(
            false,
            claimQueriesInstance.afterInsertClaimsMap.isEmpty(),
            'Claims map should not be empty for valid input.'
        );
    } // End of afterInsertTest method
    
    /**
* @description Tests the behavior of the afterUpdate and getClaims methods in the THelper_Claim_Queries class.
*/
    @IsTest
    private static void afterUpdateTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim oldClaim = [
            SELECT Id, Name, Status,
            RecordTypeId, INS_Sub_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Prepare new Claim record with changes
        Claim newClaim = oldClaim.clone(true, true, false, false);
        newClaim.Status = 'Adjudication';
        
        // Create a new THelper_Claim_Queries instance
        THelper_Claim_Queries claimQueriesInstance = THelper_Claim_Queries.getInstance();
        
        // Start the test context
        Test.startTest();
        
        // Execute getClaims method with a null input
        Map<Id, Claim> claimsMap = claimQueriesInstance.getClaims(null);
        
        // Perform an assertion to ensure that an empty map is returned for null input
        Assert.areEqual(true, claimsMap.isEmpty(), 'An empty map should have been returned for null input.');
        
        // Execute afterUpdate method with null inputs
        THelper_Claim_Queries.Service serviceInstance = new THelper_Claim_Queries.Service();
        serviceInstance.afterUpdate(null, null);
        
        // Execute afterUpdate method with valid inputs
        serviceInstance.afterUpdate(new List<Claim>{newClaim}, new List<Claim>{oldClaim});
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the cached map is not empty for valid input
        Assert.areEqual(
            false,
            claimQueriesInstance.afterUpdateClaimsMap.isEmpty(),
            'Claims map should not be empty for valid input.'
        );
    } // End of afterUpdateTest method
}