/**=================================================================
* @name: INS_BusinessHoursCalculatorTest
* @author: Toluwani Aina-Badejo
* @date: 17th July 2025
* @description: Test class for INS_BusinessHoursCalculator.
*
* Date  Modified   Modified By            Description of the update
  17 Jul 2025      Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class INS_BusinessHoursCalculatorTest {
    
    /**
* @description Tests the behavior of the calculateBusinessHoursDatetime method in the INS_BusinessHoursCalculator class.
*/ 
    @IsTest
    private static void calculateBusinessHoursDatetimeTest() {
        // Execute calculateBusinessHoursDatetime method test with a null input
        Boolean isExceptionThrown = false;
        List<INS_BusinessHoursCalculator.OutputParameters> outputParameterList;
        try {
            outputParameterList = INS_BusinessHoursCalculator.calculateBusinessHoursDatetime(null);
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for a null input
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for a null input.');
        
        // Execute calculateBusinessHoursDatetime method test with an invalid input
        isExceptionThrown = false;
        try {
            outputParameterList = INS_BusinessHoursCalculator.calculateBusinessHoursDatetime(
                new List<INS_BusinessHoursCalculator.InputParameters>{new INS_BusinessHoursCalculator.InputParameters()}
            );
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for an invalid input
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for an invalid input.');
        
        // Initialize a list to hold the input parameters
        List<INS_BusinessHoursCalculator.InputParameters> inputParameterList = new List<INS_BusinessHoursCalculator.InputParameters>();
        
        // Generate input parameters and populate the list
        for (Integer i = 0; i < 2; i++) {
            // Create a new InputParameters instance to store input details for the calculateBusinessHoursDatetime method
            INS_BusinessHoursCalculator.InputParameters inputParameters = new INS_BusinessHoursCalculator.InputParameters();
            
            // Populate the input with valid details
            inputParameters.startDate = DateTime.newInstance(2025, 6, 10, 09, 30, 30);
            inputParameters.millisecondsStr = '86400000';
            inputParameters.businessHoursName =
                i == 0 ? INS_Application_Defaults__mdt.getInstance('INS_CE_Business_Hours_Name')?.INS_Short_Text_Value__c?.trim() : null;
            
            // Add the populated InputParameters instance to the list
            inputParameterList.add(inputParameters);
        }
        
        // Execute calculateBusinessHoursDatetime method with valid inputs
        outputParameterList = INS_BusinessHoursCalculator.calculateBusinessHoursDatetime(inputParameterList);
        
        // Perform an assertion to ensure that the output parameters list returned is not empty and contains valid result data for valid inputs
        Assert.areEqual(false, outputParameterList.isEmpty(), 'The output parameters list should not be empty for valid inputs.');
        Assert.areEqual(
            true,
            outputParameterList[0].resultDate != null && outputParameterList[1].resultDate != null,
            'Non-null result Datetimes should have been returned for valid inputs.'
        );
    } // End of calculateBusinessHoursDatetimeTest method
    
    /**
* @description Tests the behavior of the getValidBusinessHoursNames method in the INS_BusinessHoursCalculator class when a null input is provided.
*/ 
    @IsTest
    private static void getValidBusinessHoursNamesWithNullInputTest() {
        // Execute getValidBusinessHoursNames method test with a null input
        Boolean isExceptionThrown = false;
        Set<String> businessHoursNames;
        try {
            businessHoursNames = INS_BusinessHoursCalculator.getValidBusinessHoursNames(null);
        } catch (Exception e) {
            // Set flag to true if an exception is caught
            isExceptionThrown = true;
        }
        
        // Perform an assertion to ensure that an exception was thrown for a null input
        Assert.areEqual(true, isExceptionThrown, 'An exception should have been thrown for a null input.');
    } // End of getValidBusinessHoursNamesWithNullInputTest method
}