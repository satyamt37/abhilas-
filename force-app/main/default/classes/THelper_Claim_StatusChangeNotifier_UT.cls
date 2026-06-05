/**====================================================================
* @name: THelper_Claim_StatusChangeNotifier_UT
* @author: Toluwani Aina-Badejo
* @date: 2nd October 2025
* @description: Test class for THelper_Claim_ClaimStatusChangeNotifier.
*
* Date  Modified   Modified By            Description of the update
  02 Oct 2025      Toluwani Aina-Badejo   Created
=======================================================================*/

@IsTest
public class THelper_Claim_StatusChangeNotifier_UT {
    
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
* @description Tests the behavior of the afterUpdate, processClaims, sendEppResubmittedClaimNotifications,
*              and getResubmittedByDealerClaims methods in the THelper_Claim_ClaimStatusChangeNotifier class.
*/
    @IsTest
    private static void afterUpdateTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim oldClaim = [
            SELECT Id, Name, Status,
            RecordTypeId, INS_Sub_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Prepare new Claim record with changes
        Claim newClaim = oldClaim.clone(true, true, false, false);
        newClaim.Status = 'Resubmitted by Dealer';
        
        // Initialize lists for old and new Claim record versions
        List<Claim> oldClaims = new List<Claim>{oldClaim};
        List<Claim> newClaims = new List<Claim>{newClaim};
        
        // Execute afterUpdate method to populate cached maps for use in notification testing
        THelper_Claim_Queries.Service serviceInstance = new THelper_Claim_Queries.Service();
        serviceInstance.afterUpdate(newClaims, oldClaims);
        
        // Perform an assertion to ensure that the cached map is not empty for valid inputs
        Assert.areEqual(
            false,
            THelper_Claim_Queries.getInstance().afterUpdateClaimsMap.isEmpty(),
            'Claims map should not be empty for valid inputs.'
        );
        
        // Create a new THelper_Claim_ClaimStatusChangeNotifier instance
        THelper_Claim_ClaimStatusChangeNotifier claimStatusChangeNotifierInstance = new THelper_Claim_ClaimStatusChangeNotifier();
        
        // Start the test context
        Test.startTest();
        
        // Execute processClaims method with null inputs
        claimStatusChangeNotifierInstance.processClaims(null, null);
        
        // Execute sendEppResubmittedClaimNotifications method with null inputs
        claimStatusChangeNotifierInstance.sendEppResubmittedClaimNotifications(null, null);
        
        // Execute getResubmittedByDealerClaims method with null inputs
        claimStatusChangeNotifierInstance.getResubmittedByDealerClaims(null, null);
        
        // Execute getResubmittedByDealerClaims method with valid inputs
        Map<Id, Claim> resubmittedByDealerClaimsMap = claimStatusChangeNotifierInstance.getResubmittedByDealerClaims(
            new Map<Id, Claim>(oldClaims),
            new Map<Id, Claim> (newClaims)
        );
        
        // Perform an assertion to ensure that the returned map is not empty for valid inputs
        Assert.areEqual(
            false,
            resubmittedByDealerClaimsMap.isEmpty(),
            'The returned map should not be empty for valid inputs.'
        );
        
        // Execute afterUpdate method with null inputs
        claimStatusChangeNotifierInstance.afterUpdate(null, null);
        
        // Execute afterUpdate method with valid inputs
        claimStatusChangeNotifierInstance.afterUpdate(newClaims, oldClaims);
        
        // End the test context
        Test.stopTest();
    } // End of afterUpdateTest method
}