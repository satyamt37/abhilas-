/**=================================================================
* @name: THelper_ConDoc_Queries_UT
* @author: Toluwani Aina-Badejo
* @date: 29th September 2025
* @description: Test class for THelper_ConDoc_Queries.
*
* Date  Modified   Modified By            Description of the update
  29 Sept 2025     Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class THelper_ConDoc_Queries_UT {
    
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
* @description Tests the behavior of the beforeDelete, getContentDocumentLinks, and getProfileDetails
*              methods in the THelper_ConDoc_Queries class.
*/
    @IsTest
    private static void beforeDeleteTest() {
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
        
        // Create a new THelper_ConDoc_Queries instance
        THelper_ConDoc_Queries conDocQueriesInstance = THelper_ConDoc_Queries.getInstance();
        
        // Execute getContentDocumentLinks method with a null input
        Map<Id, List<ContentDocumentLink>> conDocLinkMap = conDocQueriesInstance.getContentDocumentLinks(null);
        
        // Perform an assertion to ensure that an empty map is returned for null input
        Assert.areEqual(true, conDocLinkMap.isEmpty(), 'An empty map should have been returned for null input.');
        
        // Execute beforeDelete method with a null input
        THelper_ConDoc_Queries.Service serviceInstance = new THelper_ConDoc_Queries.Service();
        serviceInstance.beforeDelete(null);
        
        // Execute beforeDelete method with valid input
        serviceInstance.beforeDelete(new List<ContentDocument>{testContentDocument});
        
        // End the test context
        Test.stopTest();
        
        // Perform assertions to ensure that the cached maps were populated for valid input
        Assert.areEqual(
            false,
            conDocQueriesInstance.beforeDeleteContentDocumentLinksMap.isEmpty(),
            'Content Document Links map should not be empty for valid input.'
        );
        Assert.areEqual(
            false,
            conDocQueriesInstance.cachedProfilesMap.isEmpty(),
            'Profiles map should not be empty for valid input.'
        );
    } // End of beforeDeleteTest method
}