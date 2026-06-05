/**=================================================================
* @name: INS_UtilsTest
* @author: Toluwani Aina-Badejo
* @date: 18th March 2025
* @description: Test class for INS_Utils.
*
* Date  Modified   Modified By            Description of the update
  18 Mar 2025      Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class INS_UtilsTest {
    
    // Initialize constants and static variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String DEFAULT_CLAIM_STATUS = INS_Utils.testReferenceStatusValue;
    private static final String DEFAULT_CLAIM_SUB_STATUS = INS_Utils.testReferenceSubStatusValue;
    private static final String FPD_NO_REPLY_EMAIL_ADDRESS = 'fpdnoreply@cat.com';
    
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
* @description Tests the behavior of the getsObjectFieldMap method in the INS_Utils class.
*/
    @IsTest
    private static void getsObjectFieldMapTest() {
        // Execute getsObjectFieldMap method with a valid SObject API name ('Claim')
        Map<String, Schema.SObjectField> fieldMap = INS_Utils.getsObjectFieldMap('Claim');
        
        // Perform an assertion to ensure that the fieldMap is not empty for a valid SObject API name ('Claim')
        Assert.areEqual(false, fieldMap.isEmpty(), 'The field map should not be empty for a valid SObject API name.');
        
        // Execute getsObjectFieldMap method with an invalid SObject API name ('Test')
        fieldMap = INS_Utils.getsObjectFieldMap('Test');
        
        // Perform an assertion to ensure that an empty map is returned for an invalid SObject API name
        Assert.areEqual(true, fieldMap.isEmpty(), 'An empty map should have been returned for an invalid SObject API name.');
        
        // Execute getsObjectFieldMap method with null SObject API name
        fieldMap = INS_Utils.getsObjectFieldMap(null);
        
        // Perform an assertion to ensure that an empty map is returned for null SObject API name
        Assert.areEqual(true, fieldMap.isEmpty(), 'An empty map should have been returned for null SObject API name.');
    } // End of getsObjectFieldMapTest method
    
    /**
* @description Tests the behavior of the retrieveFieldsFromFieldSet method in the INS_Utils class.
*/
    @IsTest
    private static void retrieveFieldsFromFieldSetTest() {
        // Execute retrieveFieldsFromFieldSet method with null inputs
        Boolean isExceptionThrown = false;
        Map<String, Schema.SObjectField> fieldMap;
        try {
            fieldMap = INS_Utils.retrieveFieldsFromFieldSet(null, null);
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for null inputs
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for null inputs.');
        
        // Execute retrieveFieldsFromFieldSet method with an invalid field set API name
        isExceptionThrown = false;
        try {
            fieldMap = INS_Utils.retrieveFieldsFromFieldSet('Claim', 'Test_CE');
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for an invalid field set API name
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for an invalid field set API name.');
        
        // Execute retrieveFieldsFromFieldSet method with valid inputs
        String fieldSetName = 
            INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_UW_Req_Fields_Field_Set_Name')?.INS_Short_Text_Value__c?.trim();
        if (Claim.getSObjectType().getDescribe().fieldSets.getMap().containsKey(fieldSetName)) {
            fieldMap = INS_Utils.retrieveFieldsFromFieldSet('Claim', fieldSetName);
            
            // Perform an assertion to ensure that fieldMap returned is not empty for valid inputs
            Assert.areEqual(false, fieldMap.isEmpty(), 'The field map should not be empty for valid inputs.');
        }
    } // End of retrieveFieldsFromFieldSetTest method
    
    /**
* @description Tests the behavior of the isEmpty method in the INS_Utils class.
*/
    @IsTest
    private static void isEmptyTest() {
        // Initialize variable to hold result indicating if a value is empty or not
        Boolean isEmpty = false;
        
        // Execute isEmpty method to check if a null value is considered empty
        isEmpty = INS_Utils.isEmpty(null);
        Assert.areEqual(true, isEmpty, 'The returned value should be true when null.');
        
        // Execute isEmpty method to check if an empty string is considered empty
        isEmpty = INS_Utils.isEmpty('');
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the string is empty.');
        
        // Execute isEmpty method to check if an empty List is considered empty
        isEmpty = INS_Utils.isEmpty(new List<String>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the list is empty.');
        
        // Execute isEmpty method to check if an empty Set of Strings is considered empty
        isEmpty = INS_Utils.isEmpty(new Set<String>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the set of strings is empty.');
        
        // Execute isEmpty method to check if an empty Set of IDs is considered empty
        isEmpty = INS_Utils.isEmpty(new Set<Id>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the set of IDs is empty.');
        
        // Execute isEmpty method to check if an empty Set of Integers is considered empty
        isEmpty = INS_Utils.isEmpty(new Set<Integer>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the set of integers is empty.');
        
        // Execute isEmpty method to check if an empty Set of Objects is considered empty
        isEmpty = INS_Utils.isEmpty(new Set<Object>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the set of objects is empty.');
        
        // Execute isEmpty method to check if an empty Map with String keys is considered empty
        isEmpty = INS_Utils.isEmpty(new Map<String, Object>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the map with string keys is empty.');
        
        // Execute isEmpty method to check if an empty Map with ID keys is considered empty
        isEmpty = INS_Utils.isEmpty(new Map<Id, Object>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the map with ID keys is empty.');
        
        // Execute isEmpty method to check if an empty Map with Integer keys is considered empty
        isEmpty = INS_Utils.isEmpty(new Map<Integer, Object>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the map with integer keys is empty.');
        
        // Execute isEmpty method to check if an empty Map with Object keys is considered empty
        isEmpty = INS_Utils.isEmpty(new Map<Object, Object>());
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the map with object keys is empty.');
        
        // Execute isEmpty method to check if an empty Blob value is considered empty
        isEmpty = INS_Utils.isEmpty(Blob.valueOf(''));
        Assert.areEqual(true, isEmpty, 'The returned value should be true when the blob is empty.');
    } // End of isEmptyTest method
    
    /**
* @description Tests the behavior of the getRecordTypeId method in the INS_Utils class.
*/
    @IsTest
    private static void getRecordTypeIdTest() {
        // Execute getRecordTypeId method with a valid SObject API name ('Claim') and a valid record type developer name
        Id recordTypeId = INS_Utils.getRecordTypeId('Claim', CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME);
        
        // Perform an assertion to ensure that a record type ID is returned for a valid SObject API name and record type developer name
        Assert.areNotEqual(null, recordTypeId, 'The record type ID should have been returned for a valid SObject API name and record type developer name.');
        
        // Execute getRecordTypeId method with an invalid SObject API name ('Test') and an invalid record type developer name ('Test')
        recordTypeId = INS_Utils.getRecordTypeId('Test', 'Test');
        
        // Perform an assertion to ensure that null is returned for invalid SObject API name or record type developer name
        Assert.areEqual(null, recordTypeId, 'The record type ID returned should be null for invalid SObject API name or record type developer name.');
    } // End of getRecordTypeIdTest method
    
    /**
* @description Tests the behavior of the getEmailTemplatesByDeveloperNames method in the INS_Utils class.
*/
    @IsTest
    private static void getEmailTemplatesByDeveloperNamesTest() {
        // Start the test context
        Test.startTest();
        
        // Execute getEmailTemplatesByDeveloperNames method with a null input
        List<EmailTemplate> emailTemplates = INS_Utils.getEmailTemplatesByDeveloperNames(null);
        
        // Perform an assertion to ensure that an empty list is returned for a null input list of template developer names
        Assert.areEqual(true, emailTemplates.isEmpty(), 'An empty list should be returned when the input list of template developer names is null.');
        
        // Execute getEmailTemplatesByDeveloperNames method with a valid input
        String resubmittedClaimEmailTemplateDevName = 
            INS_Application_Defaults__mdt.getInstance('INS_EPP_Resub_CLM_Email_Tmpl_Dev_Name')?.INS_Short_Text_Value__c?.trim();
        emailTemplates = INS_Utils.getEmailTemplatesByDeveloperNames(new List<String>{resubmittedClaimEmailTemplateDevName});
        
        // Perform an assertion to ensure that 'emailTemplates' list is not empty for a valid list of template developer names
        Assert.areEqual(false, emailTemplates.isEmpty(), 'The email template list should not be empty for a valid list of template developer names.');
        
        // End the test context
        Test.stopTest();
    } // End of getEmailTemplatesByDeveloperNamesTest method
    
    /**
* @description Tests the behavior of the getOrgWideEmailAddressesByAddresses method in the INS_Utils class.
*/
    @IsTest
    private static void getOrgWideEmailAddressesByAddressesTest() {
        // Execute getOrgWideEmailAddressesByAddresses method with a null input
        List<OrgWideEmailAddress> orgWideEmailAddresses = INS_Utils.getOrgWideEmailAddressesByAddresses(null);
        
        // Perform an assertion to ensure that an empty list is returned for a null input list of email addresses
        Assert.areEqual(true, orgWideEmailAddresses.isEmpty(), 'An empty list should be returned when the input list of email addresses is null.');
        
        // Execute getOrgWideEmailAddressesByAddresses method with a valid input
        orgWideEmailAddresses = INS_Utils.getOrgWideEmailAddressesByAddresses(new List<String>{FPD_NO_REPLY_EMAIL_ADDRESS});
        
        // Perform an assertion to ensure that orgWideEmailAddresses is not empty for a valid list of email addresses
        Assert.areEqual(false, orgWideEmailAddresses.isEmpty(), 'The list of organization-wide email addresses should not be empty for a valid list of email addresses.');
    } // End of getOrgWideEmailAddressesByAddressesTest method
    
    /**
* @description Tests the behavior of the hasDisallowedChanges method in the INS_Utils class.
*/
    @IsTest
    private static void hasDisallowedChangesTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim oldClaim = [
            SELECT Id, Name, Status,
            RecordTypeId, ActualAmount
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Prepare new Claim record with changes
        Claim newClaim = oldClaim.clone(true, true, false, false);
        newClaim.ActualAmount = 0;
        
        // Execute hasDisallowedChanges method with valid inputs
        Boolean hasDisallowedChange = INS_Utils.hasDisallowedChanges(oldClaim, newClaim, 'Status');
        
        // Perform an assertion to ensure that disallowed changes were detected for the provided inputs
        Assert.areEqual(true, hasDisallowedChange, 'Disallowed changes should have been detected for the provided inputs.');
        
        // Execute hasDisallowedChanges method with null inputs
        hasDisallowedChange = INS_Utils.hasDisallowedChanges(null, null, null);
        
        // Perform an assertion to ensure that no disallowed changes were detected for null inputs
        Assert.areEqual(false, hasDisallowedChange, 'No disallowed changes should have been detected for null inputs.');
    } // End of hasDisallowedChangesTest method
    
    /**
* @description Tests the behavior of the isNumeric method in the INS_Utils class.
*/
    @IsTest
    private static void isNumericTest() {
        // Execute isNumeric method with numeric value
        Boolean isNumeric = INS_Utils.isNumeric('123');
        
        // Perform an assertion to ensure that the returned value indicates that the input is numeric
        Assert.areEqual(true, isNumeric, 'The value should be numeric.');
        
        // Execute isNumeric method with non-numeric value
        isNumeric = INS_Utils.isNumeric('test');
        
        // Perform an assertion to ensure that the returned value indicates that the input is not numeric
        Assert.areEqual(false, isNumeric, 'The value should not be numeric.');
        
        // Execute isNumeric method with a null input
        isNumeric = INS_Utils.isNumeric(null);
        
        // Perform an assertion to ensure that the returned value indicates that the input is not numeric
        Assert.areEqual(false, isNumeric, 'The value should not be numeric.');
    } // End of isNumericTest method
    
    /**
* @description Tests the behavior of the isValidJson method in the INS_Utils class.
*/
    @IsTest
    private static void isValidJsonTest() {
        // Execute isValidJson method with a valid JSON input
        String validJson = JSON.serialize(new Map<String, Object>{'key' => 'value'});
        Boolean isValidJson = INS_Utils.isValidJson(validJson);
        
        // Perform an assertion to ensure that the returned value is true for a valid JSON input
        Assert.areEqual(true, isValidJson, 'The returned value should be true for a valid JSON input.');
        
        // Execute isValidJson method with an invalid JSON input
        isValidJson = INS_Utils.isValidJson('test');
        
        // Perform an assertion to ensure that the returned value is false for an invalid JSON input
        Assert.areEqual(false, isValidJson, 'The returned value should be false for an invalid JSON input.');
        
        // Execute isValidJson method with a null input
        isValidJson = INS_Utils.isValidJson(null);
        
        // Perform an assertion to ensure that the returned value is false for a null input
        Assert.areEqual(false, isValidJson, 'The returned value should be false for a null input.');
        
        // Execute isValidJson method with the trigger exception flag enabled to simulate a general exception
        INS_Utils.shouldTriggerException = true;
        isValidJson = INS_Utils.isValidJson('test');
        
        // Perform an assertion to ensure that the returned value is false when the trigger exception flag enabled
        Assert.areEqual(false, isValidJson, 'The returned value should be false when the trigger exception flag enabled.');
    } // End of isValidJsonTest method
    
    /**
* @description Tests the behavior of the validateStatusTransitions, processValidationMappingsForRecord, 
*              validateStatusAndSubStatusValues, and shouldSkipValidation methods in the INS_Utils class.
*/
    @IsTest
    private static void validateStatusTransitionsTest() {
        // Execute validateStatusTransitions method with null inputs
        INS_Utils.validateStatusTransitions(null, null, null, null);
        
        // Execute processValidationMappingsForRecord method with null inputs
        INS_Utils.processValidationMappingsForRecord(null, null, null, null);
        
        // Execute validateStatusAndSubStatusValues method with null inputs
        INS_Utils.validateStatusAndSubStatusValues(null, null, null, null);
        
        // Execute shouldSkipValidation method with null inputs
        INS_Utils.shouldSkipValidation(null, null, null, null);
        
        // Retrieve a test Claim record based on the defined record type developer name
        Claim oldClaim = [
            SELECT Id, Name, Status, INS_Sub_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Prepare new Claim record with changes
        Claim newClaim = oldClaim.clone(true, true, false, false);
        newClaim.Status = 'Adjudication';
        
        // Prepare maps representing the old version and new version of the claim record
        Map<Id, SObject> oldMap = new Map<Id, SObject>{oldClaim.Id => oldClaim};
        Map<Id, SObject> newMap = new Map<Id, SObject>{newClaim.Id => newClaim};
        
        // Start the test context
        Test.startTest();
        
        // Execute validateStatusTransitions method with an invalid claim status update scenario
        String objectApiName = INS_Utils.testObjectApiName;
        String feature = INS_Utils.testFeature;
        INS_Utils.validateStatusTransitions(oldMap, newMap, objectApiName, feature);
        
        // Perform an assertion to ensure that an error was added when trying to update a claim with an invalid status
        Assert.areEqual(true, newMap.values()[0].hasErrors(), 'An error should have been added when trying to update a claim with an invalid status.');
        Assert.areEqual(1, newMap.values()[0].getErrors().size(), 'Exactly one error should have been added when trying to update a claim with an invalid status.');
        
        // Execute validateStatusTransitions method with an invalid claim sub status update scenario
        newClaim = oldClaim.clone(true, true, false, false);
        newClaim.INS_Sub_Status__c = 'Test'; // Invalid Sub Status for testing validation
        newMap = new Map<Id, SObject>{newClaim.Id => newClaim};
        INS_Utils.validateStatusTransitions(oldMap, newMap, objectApiName, feature);
        
        // Perform an assertion to ensure that an error was added when trying to update a claim with an invalid sub status
        Assert.areEqual(true, newMap.values()[0].hasErrors(), 'An error should have been added when trying to update a claim with an invalid sub status.');
        Assert.areEqual(1, newMap.values()[0].getErrors().size(), 'Exactly one error should have been added when trying to update a claim with an invalid sub status.');
        
        // End the test context
        Test.stopTest();
    } // End of validateStatusTransitionsTest method
    
    /**
* @description Tests the behavior of the getObjectValidationMappings method in the INS_Utils class.
*/
    @IsTest
    private static void getObjectValidationMappingsTest() {
        // Execute getObjectValidationMappings method with valid inputs
        String sObjectApiName = INS_Utils.testObjectApiName;
        String feature = INS_Utils.testFeature;
        List<INS_Object_Status_Validation_Mapping__mdt> validationMappings = INS_Utils.getObjectValidationMappings(
            sObjectApiName, feature,
            new Set<String>{INS_Utils.testStatusFieldApiName}
        );
        
        // Perform an assertion to ensure that validationMappings list is not empty for valid inputs
        Assert.areEqual(false, validationMappings.isEmpty(), 'The list of validation mappings should not be empty for valid inputs.');
        
        // Execute getObjectValidationMappings method with null inputs
        validationMappings = INS_Utils.getObjectValidationMappings(null, null, null);
        
        // Perform an assertion to ensure that an empty list is returned for null inputs
        Assert.areEqual(true, validationMappings.isEmpty(), 'An empty list should be returned for null inputs.');
    } // End of getObjectValidationMappingsTest method
    
    /**
* @description Tests the behavior of the splitStringAndTrimElements method in the INS_Utils class.
*/
    @IsTest
    private static void splitStringAndTrimElementsTest() {
        // Execute splitStringAndTrimElements method with valid inputs
        List<String> result = INS_Utils.splitStringAndTrimElements('Closed, Cancelled', ',');
        
        // Perform an assertion to ensure that returned list contains exactly two elements for valid inputs provided
        Assert.areEqual(2, result.size(), 'The returned list should contain two elements for valid inputs provided.');
        
        // Execute splitStringAndTrimElements method with null inputs
        result = INS_Utils.splitStringAndTrimElements(null, null);
        
        // Perform an assertion to ensure that an empty list is returned for null inputs
        Assert.areEqual(true, result.isEmpty(), 'An empty list should be returned for null inputs.');
    } // End of splitStringAndTrimElementsTest method
    
    /**
* @description Tests the behavior of the isSubStatusChangeValid method in the INS_Utils class.
*/
    @IsTest
    private static void isSubStatusChangeValidTest() {
        // Prepare inputs for sub status validation check
        String newStatus = 'Closed';
        String newSubStatus = 'Cancelled';
        Set<String> allowedStatuses = new Set<String>{'Closed'};
        Set<String> allowedSubStatuses =  new Set<String>{'Closed:Cancelled'};
        
        // Execute isSubStatusChangeValid method for a valid status and sub status update scenario
        Boolean isSubStatusChangeValid = INS_Utils.isSubStatusChangeValid(newStatus, newSubStatus, allowedStatuses, allowedSubStatuses);
        
        // Perform an assertion to ensure that the returned value is true for valid status and sub status updates
        Assert.areEqual(true, isSubStatusChangeValid, 'The returned value should be true for valid status and sub status updates.');
        
        // Execute isSubStatusChangeValid method for a valid sub status update scenario
        isSubStatusChangeValid = false;
        isSubStatusChangeValid = INS_Utils.isSubStatusChangeValid(newStatus, newSubStatus, allowedStatuses, new Set<String>{'Cancelled'});
        
        // Perform an assertion to ensure that the returned value is true for a valid sub status update
        Assert.areEqual(true, isSubStatusChangeValid, 'The returned value should be true for a valid sub status update.');
        
        // Execute isSubStatusChangeValid method with null inputs
        isSubStatusChangeValid = false;
        isSubStatusChangeValid = INS_Utils.isSubStatusChangeValid(null, null, null, null);
        
        // Perform an assertion to ensure that the returned value is true for null inputs
        Assert.areEqual(true, isSubStatusChangeValid, 'The returned value should be true for null inputs.');
    } // End of isSubStatusChangeValidTest method
    
    /**
* @description Tests the behavior of the groupClaimsByRecordType method in the INS_Utils class.
*/
    @IsTest
    private static void groupClaimsByRecordTypeTest() {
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
        
        // Prepare maps for grouping by RecordTypeId
        Map<Id, Claim> oldMap = new Map<Id, Claim>{oldClaim.Id => oldClaim};
        Map<Id, Claim> newMap = new Map<Id, Claim>{newClaim.Id => newClaim};
        Map<String, List<Claim>> recordTypeIdToOldClaimsMap = new Map<String, List<Claim>>();
        Map<String, List<Claim>> recordTypeIdToNewClaimsMap = new Map<String, List<Claim>>();
        
        // Execute initializeRecordTypeLists method with null inputs
        INS_Utils.initializeRecordTypeLists(null, null, null);
        
        // Execute groupClaimsByRecordType method with null inputs
        INS_Utils.groupClaimsByRecordType(null, null, null, null);
        
        // Execute groupClaimsByRecordType method with valid inputs
        INS_Utils.groupClaimsByRecordType(oldMap, newMap, recordTypeIdToOldClaimsMap, recordTypeIdToNewClaimsMap);
        
        // Perform assertions to ensure that the maps were populated correctly
        Assert.areEqual(false, recordTypeIdToOldClaimsMap.isEmpty(), 'The old claims map should not be empty for valid inputs');
        Assert.areEqual(false, recordTypeIdToNewClaimsMap.isEmpty(), 'The new claims map should not be empty for valid inputs');
    } // End of groupClaimsByRecordTypeTest method
    
    /**
* @description Tests the behavior of the filterMatchingRecords method in the INS_Utils class.
*/
    @IsTest
    private static void filterMatchingRecordsTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [
            SELECT Id, Name, Status, INS_Sub_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Prepare maps of SObjects keyed by their IDs for comparison
        Map<Id, SObject> sourceMap = new Map<Id, SObject>();
        Map<Id, SObject> referenceMap = new Map<Id, SObject>();
        sourceMap.put(testClaim.Id, testClaim);
        referenceMap.put(testClaim.Id, testClaim);
        
        // Execute filterMatchingRecords method with null inputs
        Map<Id, SObject> matchingRecords = INS_Utils.filterMatchingRecords(null, null);
        Assert.areEqual(true, matchingRecords.isEmpty(), 'An empty map should be returned for null inputs.');
        
        // Execute filterMatchingRecords method with valid inputs
        matchingRecords = INS_Utils.filterMatchingRecords(sourceMap, referenceMap);
        
        // Perform an assertion to ensure that the returned map contains 1 record
        Assert.areEqual(1, matchingRecords.size(), 'The returned map should contain 1 record');
    } // End of filterMatchingRecordsTest method
    
    /**
* @description Tests the behavior of the convertSObjectToClaimMap method in the INS_Utils class.
*/
    @IsTest
    private static void convertSObjectToClaimMapTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [
            SELECT Id, Name, Status, INS_Sub_Status__c
            FROM Claim
            WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];
        
        // Retrieve a test user record
        User testUser = [SELECT Id FROM User LIMIT 1];
        
        // Prepare a map of SObjects keyed by their IDs
        Map<Id, SObject> sObjectMap = new Map<Id, SObject>();
        sObjectMap.put(testClaim.Id, testClaim);
        sObjectMap.put(testUser.Id, testUser);
        
        // Execute convertSObjectToClaimMap method with a null input
        Map<Id, Claim> claimMap = INS_Utils.convertSObjectToClaimMap(null);
        Assert.areEqual(true, claimMap.isEmpty(), 'An empty map should be returned for null input.');
        
        // Execute convertSObjectToClaimMap method with valid input containing mixed SObject types
        claimMap = INS_Utils.convertSObjectToClaimMap(sObjectMap);
        
        // Perform assertions to verify correct conversion
        Assert.areEqual(1, claimMap.size(), 'The returned map should contain 1 record');
        Assert.areEqual(true, claimMap.containsKey(testClaim.Id), 'The returned map should contain the test claim record');
        Assert.areEqual(false, claimMap.containsKey(testUser.Id), 'The returned map should not contain test user record');
    } // End of convertSObjectToClaimMapTest method
    
    /**
* @description Tests the behavior of the parseEmailBatchSize method in the INS_Utils class.
*/
    @IsTest
    private static void parseEmailBatchSizeTest() {
        // Execute parseEmailBatchSize method with a null input
        Integer defaultBatchSize = 90;
        Integer batchSize = INS_Utils.parseEmailBatchSize(null, defaultBatchSize);
        
        // Perform an assertion to ensure that the returned batch size equals the default value
        Assert.areEqual(defaultBatchSize, batchSize, 'The returned batch size should equal the default value when the input is null.');
    } // End of parseEmailBatchSizeTest method
    
    /**
* @description Tests the behavior of the getMimeType method in the INS_Utils class.
*/
    @IsTest
    private static void getMimeTypeTest() {
        // Set default MIME type
        String defaultMimeType = INS_Utils.DEFAULT_MIME_TYPE;
        
        // Execute getMimeType method with a null input
        String mimeType = INS_Utils.getMimeType(null);
        
        // Perform an assertion to ensure that the default MIME type is returned for a null input
        Assert.areEqual(defaultMimeType, mimeType, 'The default MIME type should be returned when the input is null.');
        
        // Execute getMimeType method with a PDF filename
        mimeType = null;
        mimeType = INS_Utils.getMimeType('Mock Content.pdf');
        
        // Perform an assertion to ensure that the correct MIME type is returned for a PDF filename
        Assert.areEqual('application/pdf', mimeType, 'The MIME type for a PDF should be returned for a PDF filename.');
    } // End of getMimeTypeTest method
    
    /**
* @description Tests the behavior of the sendCustomNotification method in the INS_Utils class.
*/
    @IsTest
    private static void sendCustomNotificationTest() {
        // Execute sendCustomNotification method with null inputs
        INS_Utils.sendCustomNotification(null, null, null, null);
        
        // Initialize notification details with specified title and message
        INS_Utils.NotificationDetails notificationDetails = new INS_Utils.NotificationDetails(
            'Test notification title', // Notification title
            'Test notification body.' // Notification body
        );
        
        // Start the test context
        Test.startTest();
        
        // Execute sendCustomNotification method with valid inputs
        String claimNotificationDeveloperName = 
            INS_Application_Defaults__mdt.getInstance('INS_Claim_Notification_Developer_Name')?.INS_Short_Text_Value__c?.trim();
        Id userId = UserInfo.getUserId();
        Boolean isExceptionThrown = false;
        try {
            INS_Utils.sendCustomNotification(claimNotificationDeveloperName, notificationDetails, new Set<String>{userId}, null);
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to verify that no exception was thrown for valid inputs
        Assert.areEqual(false, isExceptionThrown, 'No exception should have been thrown for valid inputs.');
    } // End of sendCustomNotificationTest method
}