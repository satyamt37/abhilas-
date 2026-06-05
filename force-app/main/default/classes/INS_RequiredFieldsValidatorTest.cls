/**================================================================================================
* @name: INS_RequiredFieldsValidatorTest
* @author: Toluwani Aina-Badejo
* @date: 30th April 2025
* @description: Test class for INS_RequiredFieldsValidator and INS_ValidationResultWrapper classes.
*
* Date  Modified   Modified By            Description of the update
  30 Apr 2025      Toluwani Aina-Badejo   Created
===================================================================================================*/

@IsTest
public class INS_RequiredFieldsValidatorTest {
    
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
* @description Tests the behavior of the validateRequiredFields method in the INS_RequiredFieldsValidator class.
*/ 
    @IsTest
    private static void validateRequiredFieldsTest() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Start the test context
        Test.startTest();
        
        // Execute validateRequiredFields method test with a null input
        Boolean isExceptionThrown = false;
        List<INS_RequiredFieldsValidator.ValidationOutputParameters> validationOutputParameterList;
        try {
            validationOutputParameterList = INS_RequiredFieldsValidator.validateRequiredFields(null);
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for a null input
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for a null input.');
        
        // Create a new ValidationInputParameters instance to store input details for the validation method
        INS_RequiredFieldsValidator.ValidationInputParameters validationInputParameters = new INS_RequiredFieldsValidator.ValidationInputParameters();
        
        // Populate the validation input with valid details
        validationInputParameters.sObjectApiName = 'Claim';
        validationInputParameters.fieldSetName = 
            INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_UW_Req_Fields_Field_Set_Name')?.INS_Short_Text_Value__c?.trim();
        validationInputParameters.recordIds.add(testClaim.Id);
        
        // Execute validateRequiredFields method with a valid input
        validationOutputParameterList = null;
        validationOutputParameterList = INS_RequiredFieldsValidator.validateRequiredFields(
            new List<INS_RequiredFieldsValidator.ValidationInputParameters>{validationInputParameters}
        );
        
        // Perform an assertion to ensure that the validation output parameters list returned is not empty for a valid input
        Assert.areEqual(false, validationOutputParameterList.isEmpty(), 'The validation output parameters list should not be empty for a valid input.');
        
        // End the test context
        Test.stopTest();
    } // End of validateRequiredFieldsTest method
    
    /**
* @description Tests the behavior of the retrieveSObjectRecords method in the INS_RequiredFieldsValidator class when null inputs are provided.
*/ 
    @IsTest
    private static void retrieveSObjectRecordsWithNullInputTest() {
        // Start the test context
        Test.startTest();
        
        // Execute retrieveSObjectRecords method test with null inputs
        List<SObject> records = INS_RequiredFieldsValidator.retrieveSObjectRecords(null, null, null);
        
        // End the test context
        Test.stopTest();
        
        // Perform an assertion to ensure that an empty list is returned for null inputs
        Assert.areEqual(true, records.isEmpty(), 'An empty list should have been returned for null inputs.');
    } // End of retrieveSObjectRecordsWithNullInputTest method
    
    /**
* @description Tests the behavior of the getMissingRequiredFields method in the INS_RequiredFieldsValidator class when null inputs are provided.
*/ 
    @IsTest
    private static void getMissingRequiredFieldsWithNullInputTest() {
        // Execute retrieveSObjectRecords method test with null inputs
        List<String> missingRequiredFields = INS_RequiredFieldsValidator.getMissingRequiredFields(null, null);
        
        // Perform an assertion to ensure that an empty list is returned for null inputs
        Assert.areEqual(true, missingRequiredFields.isEmpty(), 'An empty list should have been returned for null inputs.');
    } // End of getMissingRequiredFieldsWithNullInputTest method
    
    /**
* @description Tests the behavior of the generateMissingRequiredFieldsString method in the INS_ValidationResultWrapper class.
*/ 
    @IsTest
    private static void generateMissingRequiredFieldsStringWithNullInputTest() {
        // Create a new INS_ValidationResultWrapper instance to store validation result details
        INS_ValidationResultWrapper validationResult = new INS_ValidationResultWrapper();
        
        // Execute generateMissingRequiredFieldsString method with no missing required field details provided
        validationResult.generateMissingRequiredFieldsString();
        
        // Perform an assertion to ensure that the generated string is blank when no missing required field details are provided
        Assert.areEqual(
            true,
            String.isBlank(validationResult.missingRequiredFieldsString),
            'The generated string should be blank when no missing required field details are provided.'
        );
    } // End of generateMissingRequiredFieldsStringWithNullInputTest method
}