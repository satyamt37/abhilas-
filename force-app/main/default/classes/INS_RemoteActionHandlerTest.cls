/**=================================================================
* @name: INS_RemoteActionHandlerTest
* @author: Toluwani Aina-Badejo
* @date: 2nd April 2025
* @description: Test class for INS_RemoteActionHandler.
*
* Date  Modified   Modified By            Description of the update
  2 Apr 2025       Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class INS_RemoteActionHandlerTest {
    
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
* @description Tests the behavior of the call method in the INS_RemoteActionHandler class
*              when the 'isRecordEditable' method is invoked with an editable record.
*/
    @IsTest
    private static void callMethodWithEditableRecordTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>{'RecordId' => testClaim.Id};
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Start the test context
        Test.startTest();
        
        // Execute call method with valid inputs
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Object result = remoteActionHandler.call(
            'isRecordEditable',
            new Map<String, Object>{'input' => inputMap, 'output' => outputMap, 'options' => optionsMap}
        );
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result is true for a valid method name
        Assert.areEqual(true, result, 'The returned result should be true for a valid method name.');
    } // End of callMethodWithEditableRecordTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'hasCustomPermission' method is invoked.
*/
    @IsTest
    private static void invokeMethodWithHasCustomPermissionMethodTest() {
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>{'PermissionApiName' => 'Test'};
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'hasCustomPermission' method name
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('hasCustomPermission', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform an assertion to verify that the returned flag is false for an invalid Permission API name
        Assert.areEqual(false, Boolean.valueOf(outputMap.get('HasCustomPermission')), 'The returned flag should be false for an invalid Permission API name.');
    } // End of invokeMethodWithHasCustomPermissionMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'replace' method is invoked with valid arguments.
*/
    @IsTest
    private static void invokeMethodWithReplaceMethodTest() {
        // Prepare input and output maps for the remote action
        String originalString = '{0}';
        Map<String, Object> inputMap = new Map<String, Object>{'arguments' => new List<Object>{originalString, '{0}', ''}};
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'replace' method name and valid arguments
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('replace', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform an assertion to ensure that the substring was replaced correctly
        Assert.areEqual(true, String.isEmpty((String) outputMap.get('result')), 'The substring should have been replaced correctly.');
    } // End of invokeMethodWithReplaceMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'trim' method is invoked with valid arguments.
*/
    @IsTest
    private static void invokeMethodWithTrimMethodTest() {
        // Prepare input and output maps for the remote action
        String inputString = ' Test Input String ';
        Map<String, Object> inputMap = new Map<String, Object>{'arguments' => new List<Object>{inputString}};
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'trim' method name and valid arguments
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('trim', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform an assertion to ensure that the input string has been trimmed
        Assert.areEqual(inputString.trim(), (String) outputMap.get('result'), 'The input string should have been trimmed.');
    } // End of invokeMethodWithTrimMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'convertCase' method is invoked with valid arguments.
*/
    @IsTest
    private static void invokeMethodWithConvertCaseMethodTest() {
        // Prepare input and output maps for the remote action to test the convertCase method's upper case functionality
        String originalString = 'Hello, world!';
        Map<String, Object> inputMap = new Map<String, Object>{'arguments' => new List<Object>{originalString, 'UPPER'}};
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'convertCase' method name and 'UPPER' case type
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('convertCase', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is the original string converted to upper case
        Assert.areEqual(originalString.toUpperCase(), (String) outputMap.get('result'), 'The original string should have been converted to upper case.');
        
        // Prepare input and output maps for the remote action to test the convertCase method's lower case functionality
        inputMap = new Map<String, Object>{'arguments' => new List<Object>{originalString, 'LOWER'}};
        outputMap = new Map<String, Object>();
        optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'convertCase' method name and 'LOWER' case type
        result = remoteActionHandler.invokeMethod('convertCase', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is the original string converted to lower case
        Assert.areEqual(originalString.toLowerCase(), (String) outputMap.get('result'), 'The original string should have been converted to lower case.');
        
        // Prepare input and output maps for the remote action to test the convertCase method's title case functionality
        inputMap = new Map<String, Object>{'arguments' => new List<Object>{originalString, 'TITLE'}};
        outputMap = new Map<String, Object>();
        optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'convertCase' method name and 'TITLE' case type
        result = remoteActionHandler.invokeMethod('convertCase', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is the original string converted to title case
        String expectedResult = 'Hello, World!';
        Assert.areEqual(expectedResult, (String) outputMap.get('result'), 'The original string should have been converted to title case.');
    } // End of invokeMethodWithConvertCaseMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'isCommunityPage' method is invoked.
*/
    @IsTest
    private static void invokeMethodWithIsCommunityPageMethodTest() {
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>();
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'isCommunityPage' method name
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('isCommunityPage', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform an assertion to verify that the result indicates the page is not a community page
        Assert.areEqual(false, (Boolean) outputMap.get('IsCommunityPage'), 'The result should indicate that the page is not a community page.');
    } // End of invokeMethodWithIsCommunityPageMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'getRecordTypeId' method is invoked.
*/
    @IsTest
    private static void invokeMethodWithGetRecordTypeIdMethodTest() {
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>{
            'sObjectApiName' => 'Claim',
            'recordTypeDeveloperName' => CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
        };
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with 'getRecordTypeId' method name
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('getRecordTypeId', inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform an assertion to ensure that a record type ID is returned for a valid SObject API name and record type developer name
        Id recordTypeId = (Id) outputMap.get('recordTypeId');
        Assert.areNotEqual(null, recordTypeId, 'The record type ID should have been returned for a valid SObject API name and record type developer name.');
    } // End of invokeMethodWithGetRecordTypeIdMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'sendMultipartRequest' method is invoked.
*/
    @IsTest
    private static void invokeMethodWithSendMultipartRequestMethodTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Content Version Setup
        List<ContentVersion> contentVersions = new List<ContentVersion>();
        for (Integer i = 0; i < 2; i++) {
            contentVersions.add(
                new ContentVersion(
                    Title = testClaim.Name + '_V' + i,
                    PathOnClient = (testClaim.Name + '_V' + i + '.pdf'),
                    VersionData = i == 0 ? Blob.valueOf('Mock PDF Content') : Blob.valueOf('Test'),
                    FirstPublishLocationId = testClaim.Id
                )
            );
        }
        insert contentVersions;
        
        // Perform an assertion to verify content version record creation
        Boolean allContentVersionIdsExist = contentVersions[0].Id != null && contentVersions[1].Id != null;
        Assert.areEqual(true, allContentVersionIdsExist, 'The test content version records should have been created.');
        
        // Prepare input and output maps for the remote action
        Map<String, Object> assignmentData = new Map<String, Object>{
            'ClaimNumber' => testClaim.Name,
            'ClaimType' => 'Property'
        };
        Map<String, Object> inputMap = new Map<String, Object>{
            'namedCredential' => 'INS_CrawfordAPIServiceCredential',
            'path' => '/saveapiclientclaim',
            'httpMethod' => 'POST',
            'data' => new Map<String, Object>{
                'AssignmentData' => assignmentData,
                'Description' => 'Create claim.',
                'Version' => 1,
                'OptionalNotes' => null
            },
            'contentVersionIds' => new List<Object>{contentVersions[0].Id, contentVersions[1].Id},
            'filesFieldName' => 'files',
            'accessToken' => 'TEST_TOKEN'
        };
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Prepare a mock HTTP response with a 200 status code and a sample JSON body
        String responseBody = '{"assignmentId":"19214","claimReferenceNumber":"PD-50913"}';
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type', 'application/json');
        mockResponse.setStatusCode(200);
        mockResponse.setBody(responseBody);
        
        // Add the prepared HTTP response to the mock handler
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(mockResponse);
        
        // Set the mock to handle all HTTP callouts in this test context
        Test.setMock(HttpCalloutMock.class, mock);
        
        // Start the test context
        Test.startTest();
        
        // Execute invokeMethod method with 'sendMultipartRequest' method name
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('sendMultipartRequest', inputMap, outputMap, optionsMap);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform assertions to verify the multipart request completed successfully
        Assert.areEqual('success', outputMap.get('status'), 'The multipart request should return a success status.');
        Assert.areEqual(200, outputMap.get('statusCode'), 'The multipart request should return a 200 status code.');
    } // End of invokeMethodWithSendMultipartRequestMethodTest method
    
    /**
* @description Tests the behavior of the invoke method in the INS_RemoteActionHandler class
*              when the 'createIntegrationLog' method is invoked.
*/
    @IsTest
    private static void invokeMethodWithCreateIntegrationLogMethodTest() {
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>{
            'request' => new Map<String, Object>{
                'httpMethod' => 'POST',
                'endpoint' => 'callout:INS_CrawfordAPIServiceCredential'
            },
            'response' => new Map<String, Object>{
                'body' => 'Error occurred while creating assignment',
                'status' => 'FAILURE',
                'statusCode' => 400,
                'statusMessage' => 'Bad Request'
            }
        };
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Start the test context
        Test.startTest();
        
        // Execute invokeMethod method with 'createIntegrationLog' method name
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('createIntegrationLog', inputMap, outputMap, optionsMap);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result is true for valid arguments
        Assert.areEqual(true, result, 'The returned result should be true for valid arguments.');
        
        // Perform an assertion to verify integration log creation
        Assert.areNotEqual(null, outputMap.get('result'), 'The integration log record should have been created.');
    } // End of invokeMethodWithCreateIntegrationLogMethodTest method
    
    /**
* @description Tests the behavior of the invokeMethod method in the INS_RemoteActionHandler class with an invalid (null) method name.
*/
    @IsTest
    private static void invokeMethodWithInvalidMethodNameTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>{'RecordId' => testClaim.Id};
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Execute invokeMethod method with null method name
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod(null, inputMap, outputMap, optionsMap);
        
        // Perform an assertion to ensure that the result is false for an invalid (null) method name
        Assert.areEqual(false, result, 'The returned result should be false for an invalid (null) method name.');
    } // End of invokeMethodWithInvalidMethodNameTest method
    
    /**
* @description Tests the behavior of the invokeMethod method in the INS_RemoteActionHandler class with an invalid input.
*/
    @IsTest
    private static void invokeMethodExceptionTest() {
        // Prepare input and output maps for the remote action
        Map<String, Object> inputMap = new Map<String, Object>{'RecordId' => 36.0}; // Set an invalid record ID
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> optionsMap = new Map<String, Object>();
        
        // Start the test context
        Test.startTest();
        
        // Execute invokeMethod method with an invalid record ID
        INS_RemoteActionHandler remoteActionHandler = new INS_RemoteActionHandler();
        Boolean result = remoteActionHandler.invokeMethod('isRecordEditable', inputMap, outputMap, optionsMap);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result is false for an invalid record ID
        Assert.areEqual(false, result, 'The returned result should be false for an invalid record ID.');
    } // End of invokeMethodExceptionTest method
    
    /**
* @description Tests the behavior of the isRecordEditable method in the INS_RemoteActionHandler class when a null input is provided.
*/
    @IsTest
    private static void isRecordEditableWithNullInputTest() {
        // Execute isRecordEditable method with null record ID
        Boolean isEditable = INS_RemoteActionHandler.isRecordEditable(null);
        
        // Perform an assertion to ensure that the value returned is false for a null record ID
        Assert.areEqual(false, isEditable, 'The returned value should be false for a null record ID.');
    } // End of isRecordEditableWithNullInputTest method
    
    /**
* @description Tests the behavior of the hasCustomPermission method in the INS_RemoteActionHandler class when a null input is provided.
*/
    @IsTest
    private static void hasCustomPermissionWithNullInputTest() {
        // Execute hasCustomPermission method with a null Permission API Name
        Boolean hasCustomPermission = INS_RemoteActionHandler.hasCustomPermission(null);
        
        // Perform an assertion to ensure that the value returned is false for a null Permission API Name
        Assert.areEqual(false, hasCustomPermission, 'The returned value should be false for a null Permission API Name.');
    } // End of hasCustomPermissionWithNullInputTest method
    
    /**
* @description Tests the behavior of the replace method in the INS_RemoteActionHandler class when either null input or arguments are provided.
*/
    @IsTest
    private static void replaceWithNullInputTest() {
        // Execute replace method with a null input
        String result = INS_RemoteActionHandler.replace(null);
        
        // Perform an assertion to ensure that the result is an empty string for a null input
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for a null input.');
        
        // Execute replace method with an argument list containing nulls
        result = INS_RemoteActionHandler.replace(new List<Object>{null, null, null});
        
        // Perform an assertion to ensure that the result is an empty string for null arguments
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for null arguments.');
    } // End of replaceWithNullInputTest method
    
    /**
* @description Tests the behavior of the trim method in the INS_RemoteActionHandler class when either null input or arguments are provided.
*/
    @IsTest
    private static void trimWithNullInputTest() {
        // Execute trim method with a null input
        String result = INS_RemoteActionHandler.trim(null);
        
        // Perform an assertion to ensure that the result is an empty string for a null input
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for a null input.');
        
        // Execute trim method with an argument list containing a null entry
        result = INS_RemoteActionHandler.trim(new List<Object>{null});
        
        // Perform an assertion to ensure that the result is an empty string for null arguments
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for null arguments.');
    } // End of trimWithNullInputTest method
    
    /**
* @description Tests the behavior of the convertCase method in the INS_RemoteActionHandler class when either null input or arguments are provided.
*/
    @IsTest
    private static void convertCaseWithNullInputTest() {
        // Execute convertCase method with a null input
        String result = INS_RemoteActionHandler.convertCase(null);
        
        // Perform an assertion to ensure that the result is an empty string for a null input
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for a null input.');
        
        // Execute convertCase method with an argument list containing nulls
        result = INS_RemoteActionHandler.convertCase(new List<Object>{null, null});
        
        // Perform an assertion to ensure that the result is an empty string for null arguments
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for null arguments.');
    } // End of convertCaseWithNullInputTest method
    
    /**
* @description Tests the behavior of the convertCase method in the INS_RemoteActionHandler class when an invalid case type is provided.
*/
    @IsTest
    private static void convertCaseWithInvalidCaseTypeTest() {
        // Execute convertCase method with unsupported case type 'INVALID'
        String originalString = 'Hello, world!';
        String result = INS_RemoteActionHandler.convertCase(new List<Object>{originalString, 'INVALID'});
        
        // Perform an assertion to ensure that the result matches the original string when an unsupported case type ('INVALID') is provided.
        Assert.areEqual(originalString, result, 'The returned result should match the original string when an unsupported case type (\'INVALID\') is provided.');
    } // End of convertCaseWithInvalidCaseTypeTest method
    
    /**
* @description Tests the behavior of the capitalizeSentence method in the INS_RemoteActionHandler class when a null input is provided.
*/
    @IsTest
    private static void capitalizeSentenceWithNullInputTest() {
        // Execute capitalizeSentence method with a null input
        String result = INS_RemoteActionHandler.capitalizeSentence(null);
        
        // Perform an assertion to ensure that the result is an empty string for a null input
        Assert.areEqual(true, String.isEmpty(result), 'The returned result should be an empty string for a null input.');
    } // End of capitalizeSentenceWithNullInputTest method
    
    /**
* @description Tests the behavior of the sendMultipartRequest method in the INS_RemoteActionHandler class when a null input is provided.
*/
    @IsTest
    private static void sendMultipartRequestWithNullInputTest() {
        // Start the test context
        Test.startTest();
        
        // Execute sendMultipartRequest method with a null input
        Map<String, Object> responseMap = INS_RemoteActionHandler.sendMultipartRequest(null);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to verify the multipart request failed with a bad request error for a null input
        Assert.areEqual(
            INS_RemoteActionHandler.BAD_REQUEST,
            responseMap.get('statusCode'),
            'The multipart request should return a bad request (400) status code for a null input.'
        );
    } // End of sendMultipartRequestWithNullInputTest method
    
    /**
* @description Tests the behavior of the sendMultipartRequest method in the INS_RemoteActionHandler class
*              when the trigger exception flag is enabled to simulate a callout exception.
*/
    @IsTest
    private static void sendMultipartRequestExceptionTest() {
        // Start the test context
        Test.startTest();
        
        // Execute sendMultipartRequest method with the trigger exception flag enabled
        // to simulate a general exception during callout
        INS_RemoteActionHandler.shouldTriggerException = true;
        Map<String, Object> responseMap = INS_RemoteActionHandler.sendMultipartRequest(null);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to verify that the multipart request returns an internal server error
        // when the trigger exception flag is enabled
        Assert.areEqual(
            INS_RemoteActionHandler.INTERNAL_SERVER_ERROR,
            responseMap.get('statusCode'),
            'The multipart request should return an internal server error (500) status code when the trigger exception flag is enabled.'
        );
    } // End of sendMultipartRequestExceptionTest method
    
    /**
* @description Tests the behavior of the buildMultipartBody method in the INS_RemoteActionHandler class when null inputs are provided.
*/
    @IsTest
    private static void buildMultipartBodytWithNullInputTest() {
        // Execute buildMultipartBody method with null inputs
        Map<String, Object> result = INS_RemoteActionHandler.buildMultipartBody(null, null, null);
        
        // Perform an assertion to verify that a valid Content-Type header is returned,
        // i.e., includes a 'boundary' parameter even when inputs are null
        String contentType = (String) result.get('contentType');
        Assert.areEqual(
            true,
            contentType.contains('boundary'),
            'The Content-Type returned should include a boundary parameter when inputs are null.'
        );
        
        // Perform an assertion to verify that a request body was still generated
        // when inputs are null
        Assert.areNotEqual(
            null,
            result.get('requestBody'),
            'The request body returned should not be null when inputs are null.'
        );
    } // End of buildMultipartBodytWithNullInputTest method
    
    /**
* @description Tests the behavior of the retrieveContentVersions method in the INS_RemoteActionHandler class
*              when either null input or arguments are provided.
*/
    @IsTest
    private static void retrieveContentVersionsWithNullInputTest() {
        // Execute retrieveContentVersions method with a null input
        Map<Id, ContentVersion> contentVersionMap = INS_RemoteActionHandler.retrieveContentVersions(null);
        
        // Perform an assertion to ensure that an empty map is returned for a null input
        Assert.areEqual(true, contentVersionMap.isEmpty(), 'An empty map should be returned when the input is null.');
        
        // Execute retrieveContentVersions method with an argument list containing nulls
        contentVersionMap = INS_RemoteActionHandler.retrieveContentVersions(new List<Object>{null});
        
        // Perform an assertion to ensure that an empty map is returned for null arguments
        Assert.areEqual(true, contentVersionMap.isEmpty(), 'An empty map should be returned for null arguments.');
    } // End of retrieveContentVersionsWithNullInputTest method
    
    /**
* @description Tests the behavior of the concatBlobs method in the INS_RemoteActionHandler class when null inputs are provided.
*/
    @IsTest
    private static void concatBlobsWithNullInputTest() {
        // Execute concatBlobs method with a null target Blob
        Blob source = Blob.valueOf('Test');
        Blob result = INS_RemoteActionHandler.concatBlobs(source, null);
        
        // Perform an assertion to ensure the source Blob is returned when the target Blob is null
        Assert.areEqual(source, result, 'The source Blob should be returned when the target Blob is null.');
    } // End of concatBlobsWithNullInputTest method
    
    /**
* @description Tests the behavior of the parseResponseBody method in the INS_RemoteActionHandler class when an invalid input is provided.
*/
    @IsTest
    private static void parseResponseBodyWithInvalidInputTest() {
        // Execute parseResponseBody method with a null input
        String rawBody = null;
        Object result = INS_RemoteActionHandler.parseResponseBody(null);
        
        // Perform an assertion to ensure that the result is null when the input is null
        Assert.areEqual(null, result, 'The returned result should be null for a null input.');
        
        // Execute parseResponseBody method with the trigger exception flag enabled to simulate a general exception during parsing
        INS_RemoteActionHandler.shouldTriggerException = true;
        rawBody = 'test';
        result = INS_RemoteActionHandler.parseResponseBody(rawBody);
        
        // Perform an assertion to verify that the raw body is returned when the trigger exception flag is enabled
        Assert.areEqual(rawBody, result, 'The raw body should be returned when the trigger exception flag is enabled.');
    } // End of parseResponseBodyWithInvalidInputTest method
    
    /**
* @description Tests the behavior of the createIntegrationLog method in the INS_RemoteActionHandler class when null inputs are provided.
*/
    @IsTest
    private static void createIntegrationLogWithNullInputTest() {
        // Start the test context
        Test.startTest();
        
        // Execute createIntegrationLog method with null inputs
        Integration_Logs__c log = INS_RemoteActionHandler.createIntegrationLog(null, null, null, null);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that the result is null for null inputs
        Assert.areEqual(null, log, 'The returned result should be null for null inputs.');
    } // End of createIntegrationLogWithNullInputTest method
}