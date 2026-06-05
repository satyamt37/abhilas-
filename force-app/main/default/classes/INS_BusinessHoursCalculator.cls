/**==========================================================================================================
* @name: INS_BusinessHoursCalculator
* @author: Toluwani Aina-Badejo
* @date: 16th July 2025
* @description: Class provides a reusable invocable Apex method to calculate future and past datetime values
*               by adding or subtracting a specified number of milliseconds from a given start datetime,
*               based on Salesforce Business Hours.
*
* Date  Modified   Modified By            Description of the update
  16 Jul 2025      Toluwani Aina-Badejo   Created
=============================================================================================================*/

public with sharing class INS_BusinessHoursCalculator {
    
    /**
* @description Calculates a new datetime by adding or subtracting milliseconds from a given start datetime
*              within the context of the specified Salesforce Business Hours.
*
* @param inputParameters - A list containing input parameters, including start datetime, number of milliseconds to add/subtract,
*                          and an optional business hours name.
* @return List<OutputParameters> - A list of OutputParameters instances containing the results of the business hours calculation.
* @throws IllegalArgumentException - Throws an exception if any of the required parameters are missing or invalid.
*/
    @InvocableMethod(
        label='Calculate Business Hours Datetime'
        description='Adds or subtracts milliseconds (passed as a string) to a datetime using specified Salesforce Business Hours. Uses the Default Business Hours if not specified.'
        category='BusinessHoursUtilities'
    )
    public static List<OutputParameters> calculateBusinessHoursDatetime(List<InputParameters> inputParameters) {
        // Validate to ensure the input list is not null or empty
        if (INS_Utils.isEmpty(inputParameters)) {
            throw new IllegalArgumentException('Invalid input parameter details. Please supply all the required details.');
        }
        
        // Retrieve validated and unique Business Hours names from input parameters
        Set<String> businessHoursNames = getValidBusinessHoursNames(inputParameters);
        
        // Check if any input parameter is missing a business hours name
        Boolean isBusinessHoursNameMissing = businessHoursNames.size() != inputParameters.size();
        
        // Retrieve Business Hours records
        List<BusinessHours> businessHoursList = getBusinessHours(businessHoursNames, isBusinessHoursNameMissing);
        
        // Map to associate Business Hours records by their names
        Map<String, BusinessHours> businessHoursByName = new Map<String, BusinessHours>();
        BusinessHours defaultBusinessHours; // Holds the default business hours record if available
        
        // Populate the map and identify the default business hours
        for (BusinessHours bHours : businessHoursList) {
            if (bHours.IsDefault) {
                defaultBusinessHours = bHours;
            }
            businessHoursByName.put(bHours.Name, bHours);
        }
        
        // Initialize list to hold the final result objects
        List<OutputParameters> outputParameterList = new List<OutputParameters>();
        
        // Process each input parameter to calculate the result datetime
        for (InputParameters inputParam : inputParameters) {
            // Convert milliseconds string to Long
            Long milliseconds = Long.valueOf(inputParam.millisecondsStr.trim());
            
            // Obtain and trim the Business Hours name from the input parameter
            String businessHoursName = inputParam.businessHoursName?.trim();
            
            // Get the appropriate Business Hours ID (specific or default)
            Id businessHoursId = String.isNotBlank(businessHoursName) ? businessHoursByName.get(businessHoursName)?.Id : defaultBusinessHours?.Id;
            
            // Proceed only if a valid Business Hours ID is available
            if (businessHoursId != null) {
                // Calculate the resulting datetime using business hours and milliseconds
                Datetime resultDate = BusinessHours.add(businessHoursId, inputParam.startDate, milliseconds);
                
                // Create an instance of OutputParameters to store the results
                OutputParameters outputParameters = new OutputParameters();
                outputParameters.resultDate = resultDate;
                
                // Add the result to the output list
                outputParameterList.add(outputParameters);
            }
        }
        
        // Return the list of results wrapped in the OutputParameters instance
        return outputParameterList;
    } // End of calculateBusinessHoursDatetime method
    
    /**
* @description Validates input parameters and retrieves unique Business Hours names.
*
* @param inputParameters - A list containing input parameters to validate and process.
* @return Set<String> - A set of unique Business Hours names from valid inputs.
* @throws IllegalArgumentException - Throws an exception if any of the required parameters are missing or invalid.
*/
    @TestVisible
    private static Set<String> getValidBusinessHoursNames(List<InputParameters> inputParameters) {
        // Validate to ensure the input list is not null or empty
        if (INS_Utils.isEmpty(inputParameters)) {
            throw new IllegalArgumentException('Invalid input parameter details. Please supply all the required details.');
        }
        
        // Initialize a set to store unique Business Hours names from inputs
        Set<String> businessHoursNames = new Set<String>();
        
        // Loop through inputparameters list to validate each input and collect relevant data
        for (InputParameters inputParam : inputParameters) {
            if (inputParam?.startDate == null
                || String.isBlank(inputParam?.millisecondsStr)
                || !INS_Utils.isNumeric(inputParam.millisecondsStr.trim())) {
                    throw new IllegalArgumentException('Invalid input: start date and milliseconds are required and must be valid.');
                }
            
            // Add non-blank business hours name to the set
            if (String.isNotBlank(inputParam?.businessHoursName)) {
                businessHoursNames.add(inputParam.businessHoursName.trim());
            }
        }
        
        // Return the set of validated and unique Business Hours names
        return businessHoursNames;
    } // End of getValidBusinessHoursNames method
    
    /**
* @description Builds and executes a dynamic SOQL query to retrieve Business Hours records based on input parameters.
*
* @param businessHoursNames - A set of unique business hours names extracted from input parameters.
* @param isBusinessHoursNameMissing - A flag indicating whether any input is missing a business hours name.
* @return List<BusinessHours> - A list of Business Hours records matching the provided names or default criteria.
*/
    private static List<BusinessHours> getBusinessHours(Set<String> businessHoursNames, Boolean isBusinessHoursNameMissing) {
        // Construct the SOQL WHERE clause based on available business hours names
        String whereClause = !INS_Utils.isEmpty(businessHoursNames)
            ? 'Name IN :businessHoursNames' + (isBusinessHoursNameMissing ? ' OR IsDefault = true' : '')
            : 'IsDefault = true';
        
        // Build and execute the dynamic SOQL query using bind variables
        String query = 'SELECT Id, Name, IsDefault FROM BusinessHours WHERE ' + whereClause;
        Map<String, Object> params = new Map<String, Object>{'businessHoursNames' => businessHoursNames};
        List<BusinessHours> businessHoursList = Database.queryWithBinds(query, params, AccessLevel.USER_MODE);
        
        // Return the retrieved list of Business Hours records
        return businessHoursList;
    } // End of getBusinessHours method
    
    /**
* @description Wrapper class to define the input parameters required for business hours calculation calculation.
*/  
    public class InputParameters {
        
        // Invocable variable to store the start datetime for the calculation
        @InvocableVariable(
            label='Start Date'
            description='The datetime from which to start the business hours calculation.'
            required=true
        )
        public Datetime startDate;
        
        // Invocable variable to store the number of milliseconds to add or subtract
        @InvocableVariable(
            label='Milliseconds (String)'
            description='The number of milliseconds to add or subtract (can be negative), passed as a string, based on business hours.'
            required=true
        )
        public String millisecondsStr;
        
        // Invocable variable to store the name of the Business Hours record to use for the calculation
        @InvocableVariable(
            label='Business Hours Name'
            description='Optional. Name of the Business Hours record to use. Uses the Default Business Hours if not specified.'
        )
        public String businessHoursName;
    } // End of InputParameters class
    
    /**
* @description Wrapper class to define the output parameters of the business hours calculation.
*/ 
    public class OutputParameters {
        
        // Invocable variable to store the resulting datetime after business hours calculation
        @InvocableVariable(label='Result Date' description='The calculated datetime after applying business hours.' required=true)
        public Datetime resultDate;
    } // End of OutputParameters class
}