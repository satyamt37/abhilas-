/**====================================================================
* @name: THelper_Claim_ValidateFieldUpdate_UT
* @author: Toluwani Aina-Badejo
* @date: 1st October 2025
* @description: Test class for THelper_Claim_ValidateClaimFieldUpdates.
*
* Date  Modified   Modified By            Description of the update
  01 Oct 2025      Toluwani Aina-Badejo   Created
=======================================================================*/

@IsTest
public class THelper_Claim_ValidateFieldUpdate_UT {
    
    // Initialize constants and static variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String DEFAULT_CLAIM_STATUS = 
        INS_Application_Defaults__mdt.getInstance('INS_Default_CE_Claim_Status')?.INS_Short_Text_Value__c?.trim();
    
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
            List<SObject> sObjectList = INS_TestDataFactory.createSObjectList(new Claim(), 2, 'INS_TestDataFactoryDefaults.CEClaimDefaults');
            List<Claim> claims = new List<Claim>();
            for (Integer i = 0; i < sObjectList.size(); i++) {
                Claim newClaim = (Claim) sObjectList[i];
                claims.add(newClaim);
            }
            insert claims;
            
            // Perform an assertion to verify claim creation
            Boolean allClaimIdsExist = claims[0].Id != null && claims[1].Id != null;
            Assert.areEqual(true, allClaimIdsExist, 'The test claims should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the beforeUpdate, processClaims,
*              and validateCeClaimFieldUpdates methods in the THelper_Claim_ValidateStatusTransitions class.
*/
    @IsTest
    private static void beforeUpdateTest() {
        // Retrieve test Claim records based on the defined record type developer name
        List<Claim> oldClaims = [
            SELECT Id, Name, Status,
            RecordTypeId, INS_Sub_Status__c,
            INS_Approval_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 2
        ];
        
        // Prepare old and new Claim records for validation testing
        List<Claim> newClaims = new List<Claim>();
        for (Integer i = 0; i < oldClaims.size(); i++) {
            // Modify old claims for testing different scenarios
            oldClaims[i].Status = (i == 0 ? 'Payment' : oldClaims[i].Status);
            oldClaims[i].INS_Approval_Status__c = (i == 1 ? 'Approved' : oldClaims[i].INS_Approval_Status__c);
            
            // Create new claims with changes
            Claim newClaim = oldClaims[i].clone(true, true, false, false);
            newClaim.Name = 'Invalid Name'; // Invalid Name for testing validation
            newClaims.add(newClaim);
        }
        
        // Execute beforeUpdate method to populate cached maps for use in validation testing
        THelper_Claim_Queries.Service serviceInstance = new THelper_Claim_Queries.Service();
        serviceInstance.beforeUpdate(newClaims, oldClaims);
        
        // Create a new THelper_Claim_ValidateClaimFieldUpdates instance
        THelper_Claim_ValidateClaimFieldUpdates fieldUpdateValidatorInstance = new THelper_Claim_ValidateClaimFieldUpdates();
        
        // Start the test context
        Test.startTest();
        
        // Execute processClaims method with null inputs
        fieldUpdateValidatorInstance.processClaims(null, null);
        
        // Execute validateCeClaimFieldUpdates method with null inputs
        fieldUpdateValidatorInstance.validateCeClaimFieldUpdates(null, null);
        
        // Execute beforeUpdate method with null inputs
        fieldUpdateValidatorInstance.beforeUpdate(null, null);
        
        // Custom Setting Setup
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        if (orgWideSetting == null) {
            orgWideSetting = new INS_Application_Settings__c(SetupOwnerId = UserInfo.getOrganizationId());
        }
        orgWideSetting.INS_Disable_CE_Claim_Field_Restrictions__c = true;
        upsert orgWideSetting;
        
        // Perform an assertion to verify custom setting creation or update
        Assert.areNotEqual(null, orgWideSetting.Id, 'The org-wide setting record should have been created or updated.');
        
        // Execute beforeUpdate method with valid inputs and field restrictions disabled
        fieldUpdateValidatorInstance.beforeUpdate(newClaims, oldClaims);
        
        // Perform an assertion to ensure that no errors were added for any record when field restrictions are disabled
        Assert.areEqual(
            false,
            newClaims[0].hasErrors() || newClaims[1].hasErrors(),
            'No errors should have been added when field restrictions are disabled.'
        );
        
        // Re-enable field restrictions
        orgWideSetting.INS_Disable_CE_Claim_Field_Restrictions__c = false;
        update orgWideSetting;
        
        // Execute beforeUpdate method with valid inputs and field restrictions enabled
        fieldUpdateValidatorInstance.beforeUpdate(newClaims, oldClaims);
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that errors were added for all records when field restrictions are enabled
        Assert.areEqual(
            true,
            newClaims[0].hasErrors() && newClaims[1].hasErrors(),
            'Errors should have been added for all records when field restrictions are enabled.'
        );
    } // End of beforeUpdateTest method
}