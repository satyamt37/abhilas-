/**====================================================================
* @name: THelper_Claim_StatusTransitions_UT
* @author: Toluwani Aina-Badejo
* @date: 2nd October 2025
* @description: Test class for THelper_Claim_ValidateStatusTransitions.
*
* Date  Modified   Modified By            Description of the update
  02 Oct 2025      Toluwani Aina-Badejo   Created
=======================================================================*/

@IsTest
public class THelper_Claim_StatusTransitions_UT {
    
    // Initialize constants and static variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String DEFAULT_CLAIM_STATUS = INS_Utils.testReferenceStatusValue;
    private static final String DEFAULT_CLAIM_SUB_STATUS = INS_Utils.testReferenceSubStatusValue;
    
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
            Claim testClaim = (Claim) INS_TestDataFactory.createSObject(new Claim(), 'INS_TestDataFactoryDefaults.CEClaimDefaults');
            testClaim.Status = DEFAULT_CLAIM_STATUS;
            testClaim.INS_Sub_Status__c = DEFAULT_CLAIM_SUB_STATUS;
            insert testClaim;
            
            // Perform an assertion to verify claim creation
            Assert.areNotEqual(null, testClaim.Id, 'The test claim record should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the beforeUpdate, groupClaimsByRecordType,
*              and validateClaimStatusTransitions methods in the THelper_Claim_ValidateStatusTransitions class.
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
        newClaim.Status = 'Test'; // Invalid Status for testing validation
        
        // Create a new THelper_Claim_ValidateStatusTransitions instance
        THelper_Claim_ValidateStatusTransitions statusValidationInstance = new THelper_Claim_ValidateStatusTransitions();
        
        // Start the test context
        Test.startTest();
        
        // Execute groupClaimsByRecordType method with null inputs
        statusValidationInstance.groupClaimsByRecordType(null, null, null, null);
        
        // Execute validateClaimStatusTransitions method with null inputs
        statusValidationInstance.validateClaimStatusTransitions(null, null);
        
        // Execute beforeUpdate method with null inputs
        statusValidationInstance.beforeUpdate(null, null);
        
        // Custom Setting Setup
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        if (orgWideSetting == null) {
            orgWideSetting = new INS_Application_Settings__c(SetupOwnerId = UserInfo.getOrganizationId());
        }
        orgWideSetting.INS_Disable_CE_CLM_Status_Validations__c = true;
        upsert orgWideSetting;
        
        // Perform an assertion to verify custom setting creation or update
        Assert.areNotEqual(null, orgWideSetting.Id, 'The org-wide setting record should have been created or updated.');
        
        // Execute beforeUpdate method with valid inputs and status validations disabled
        statusValidationInstance.beforeUpdate(new List<Claim>{newClaim}, new List<Claim>{oldClaim});
        
        // Perform an assertion to ensure that no error was added when status validations are disabled
        Assert.areEqual(
            false,
            newClaim.hasErrors(),
            'No error should have been added when status validations are disabled.'
        );
        
        // Re-enable status validations
        orgWideSetting.INS_Disable_CE_CLM_Status_Validations__c = false;
        update orgWideSetting;
        
        // Execute beforeUpdate method with valid inputs and status validations enabled
        statusValidationInstance.beforeUpdate(new List<Claim>{newClaim}, new List<Claim>{oldClaim});
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that an error was added when status validations are enabled
        Assert.areEqual(
            true,
            newClaim.hasErrors(),
            'An error should have been added when status validations are enabled.'
        );
    } // End of beforeUpdateTest method
}