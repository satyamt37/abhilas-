/**==================================================================
* @name: THelper_Claim_ClaimCreationNotifier_UT
* @author: Toluwani Aina-Badejo
* @date: 2nd October 2025
* @description: Test class for THelper_Claim_ClaimCreationNotifier.
*
* Date  Modified   Modified By            Description of the update
  02 Oct 2025      Toluwani Aina-Badejo   Created
=====================================================================*/

@IsTest
public class THelper_Claim_ClaimCreationNotifier_UT {
    
    // Initialize constants and static variables
    private static final String EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    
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
            Claim testClaim = (Claim) INS_TestDataFactory.createSObject(new Claim(), 'INS_TestDataFactoryDefaults.EPPClaimDefaults', true);
            
            // Perform an assertion to verify claim creation
            Assert.areNotEqual(null, testClaim.Id, 'The test claim record should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the afterInsert, processClaims,
*              and sendEppClaimCreationNotifications methods in the THelper_Claim_ClaimCreationNotifier class.
*/
    @IsTest
    private static void afterInsertTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [
            SELECT Id, Name, Status,
            RecordTypeId, INS_Sub_Status__c,
            INS_Approval_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Initialize a list of Claim records with a single test claim
        List<Claim> claims = new List<Claim>{testClaim};
        
        // Execute afterInsert method to populate cached maps for use in notification testing
        THelper_Claim_Queries.Service serviceInstance = new THelper_Claim_Queries.Service();
        serviceInstance.afterInsert(claims);
        
        // Perform an assertion to ensure that the cached map is not empty for valid input
        Assert.areEqual(
            false,
            THelper_Claim_Queries.getInstance().afterInsertClaimsMap.isEmpty(),
            'Claims map should not be empty for valid input.'
        );
        
        // Create a new THelper_Claim_ClaimCreationNotifier instance
        THelper_Claim_ClaimCreationNotifier claimCreationNotifierInstance = new THelper_Claim_ClaimCreationNotifier();
        
        // Start the test context
        Test.startTest();
        
        // Execute processClaims method with a null input
        claimCreationNotifierInstance.processClaims(null);
        
        // Execute sendEppClaimCreationNotifications method with a null input
        claimCreationNotifierInstance.sendEppClaimCreationNotifications(null);
        
        // Execute afterInsert method with a null input
        claimCreationNotifierInstance.afterInsert(null);
        
        // Execute beforeUpdate method with valid input
        claimCreationNotifierInstance.afterInsert(claims);
        
        // End the test context
        Test.stopTest();
    } // End of afterInsertTest method
}