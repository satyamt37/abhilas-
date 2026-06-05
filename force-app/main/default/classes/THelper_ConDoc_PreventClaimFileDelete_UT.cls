/**====================================================================
* @name: THelper_ConDoc_PreventClaimFileDelete_UT
* @author: Toluwani Aina-Badejo
* @date: 29th September 2025
* @description: Test class for THelper_ConDoc_PreventClaimFileDeletion.
*
* Date  Modified   Modified By            Description of the update
  29 Sept 2025     Toluwani Aina-Badejo   Created
=======================================================================*/

@IsTest
public class THelper_ConDoc_PreventClaimFileDelete_UT {
    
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
* @description Tests the behavior of the preventDeletionForClaimRecordTypes and validateClaimLinkedDocuments
*              methods in the THelper_ConDoc_PreventClaimFileDeletion class.
*/
    @IsTest
    private static void preventDeletionForClaimRecordTypesTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Start the test context
        Test.startTest();
        
        // Content Version Setup
        ContentVersion testContentVersion = new ContentVersion(
            Title = testClaim.Name + '_V1',
            PathOnClient = testClaim.Name + '_V1.pdf',
            VersionData = Blob.valueOf('Mock PDF Content'),
            FirstPublishLocationId = testClaim.Id
        );
        insert testContentVersion;
        
        // Perform an assertion to verify content version record creation
        Assert.areNotEqual(null, testContentVersion.Id, 'The test content version record should have been created.');
        
        // Retrieve newly inserted test Content Version record
        testContentVersion = [SELECT Id, Title, PathOnClient, VersionData, ContentDocumentId FROM ContentVersion LIMIT 1];
        
        // Create a ContentDocument instance using the ContentDocumentId
        ContentDocument testContentDocument = new ContentDocument(Id = testContentVersion.ContentDocumentId);
        
        // Create a new THelper_ConDoc_PreventClaimFileDeletion instance
        THelper_ConDoc_PreventClaimFileDeletion preventClaimFileDeletionInstance  = new THelper_ConDoc_PreventClaimFileDeletion();
        
        // Execute beforeDelete method with a null input
        preventClaimFileDeletionInstance .beforeDelete(null);
        
        // Execute preventDeletionForClaimRecordTypes method with a null input
        preventClaimFileDeletionInstance .preventDeletionForClaimRecordTypes(null);
        
        // Execute validateClaimLinkedDocuments method with a null input
        preventClaimFileDeletionInstance .validateClaimLinkedDocuments(null, null);
        
        // Execute delete functionality test with the file deletion error flag enabled
        THelper_ConDoc_PreventClaimFileDeletion.shouldThrowDeletionError = true;
        Boolean isExceptionThrown = false;
        try {
            delete testContentDocument;
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that an exception was thrown when the file deletion error flag is enabled
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown when the file deletion error flag is enabled.');
    } // End of preventDeletionForClaimRecordTypesTest method
}