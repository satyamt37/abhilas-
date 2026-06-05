/**=================================================================================================================================
* @name: INS_RequiredFieldsValidator
* @author: Toluwani Aina-Badejo
* @date: 30th April 2025
* @description: Class provides a reusable invocable Apex method to validate required fields on SObjects using Salesforce Field Sets.
*
* Date  Modified   Modified By            Description of the update
  30 Apr 2025      Toluwani Aina-Badejo   Created
====================================================================================================================================*/

public with sharing class INS_RequiredFieldsValidator {
    
    /**
* @description Retrieves a map of field API names to their corresponding field tokens for a given SObject and field set.
* 
* @param validationInputParameters - A list containing validation input parameters, including SObject API name, field set API name, and list of record IDs.
* @return List<ValidationOutputParameters> - A list of ValidationOutputParameters instances containing the 
*                                            validation results for each record, including missing field details, and validity status.
* @throws IllegalArgumentException - Throws an exception if any of the required parameters (SObject API name, field set name, or record IDs) are missing or invalid.
*/
    @InvocableMethod(label='Validate Required Fields' description='Validate Required Fields using Field Set' category='ValidateRequiredFields')
    public static List<ValidationOutputParameters> validateRequiredFields(List<ValidationInputParameters> validationInputParameters) {
        // Validate input parameters to ensure all required values are provided
        if(INS_Utils.isEmpty(validationInputParameters)
           || String.isBlank(validationInputParameters[0]?.sObjectApiName)
           || String.isBlank(validationInputParameters[0]?.fieldSetName)
           || INS_Utils.isEmpty(validationInputParameters[0].recordIds)) {
               throw new IllegalArgumentException('Invalid validation parameter details. Please supply all the required details.');
           }
        
        // Initialize a list to store the validation results for each record
        List<INS_ValidationResultWrapper> validationResults = new List<INS_ValidationResultWrapper>();
        
        // Extract the SObject API name, field set API name and the list of record IDs from the input 
        String sObjectApiName = validationInputParameters[0].sObjectApiName;
        String fieldSetName = validationInputParameters[0].fieldSetName;
        Set<Id> recordIds = new Set<Id>(validationInputParameters[0].recordIds);
        
        // Retrieve the field metadata details from the given field set
        Map<String, Schema.SObjectField> fieldMap = INS_Utils.retrieveFieldsFromFieldSet(sObjectApiName, fieldSetName);
        
        // Check if the field map is successfully populated from the field set before proceeding
        if (!INS_Utils.isEmpty(fieldMap)) {
            // Retrieve records for the given SObject using specified fields and record IDs
            List<SObject> records = retrieveSObjectRecords(sObjectApiName, fieldMap, recordIds);
            
            // Loop through each record and validate missing fields
            for (SObject record : records) {
                // Retrieve missing required fields for the current record
                List<String> missingRequiredFields = getMissingRequiredFields(record, fieldMap);
                
                // Populate validation result for each record
                INS_ValidationResultWrapper validationResult = new INS_ValidationResultWrapper();
                validationResult.recordId = record.Id;
                validationResult.missingRequiredFields = missingRequiredFields;
                validationResult.generateMissingRequiredFieldsString();  // Populate the formatted missing fields string
                validationResult.isValid = missingRequiredFields.isEmpty();
                
                // Add the result to the validation results list
                validationResults.add(validationResult);
            }
        }
        
        // Create an instance of ValidationOutputParameters to store the validation results
        ValidationOutputParameters validationOutputParameters = new ValidationOutputParameters();
        validationOutputParameters.validationResults = validationResults;
        
        // Return the list of validation results wrapped in the ValidationOutputParameters instance
        return !INS_Utils.isEmpty(validationOutputParameters.validationResults) ? new List<ValidationOutputParameters>{validationOutputParameters} : null;
    } // End of validateRequiredFields method
    
    /**
* @description Retrieves records of a given sObject using a dynamic list of fields and record IDs.
* 
* @param sObjectApiName - The API Name of the sObject (e.g., 'Account', 'Contact').
* @param fieldMap - A map where the key is the field API name, and the value is the field token.
* @param recordIds - A set containing the IDs of records to retrieve.
* @return List<SObject> - A list of SObject records matching the given IDs.
*/
    @TestVisible
    private static List<SObject> retrieveSObjectRecords(String sObjectApiName, Map<String, Schema.SObjectField> fieldMap, Set<Id> recordIds) {
        // Validate input parameters and return an empty list if invalid
        if (String.isBlank(sObjectApiName) || INS_Utils.isEmpty(fieldMap) || INS_Utils.isEmpty(recordIds)) {
            return new List<SObject>();
        }
        
        // Build a comma-separated string of field names to use in the SOQL query
        String fieldListString = String.join(fieldMap.keySet(), ',');
        
        // Construct the full SOQL query string
        String query = 'SELECT Id, ' + fieldListString + ' FROM ' + sObjectApiName + ' WHERE Id IN :recordIds';
        
        // Execute the SOQL query and return the retrieved relevant records
        // SYSTEM_MODE is used to enforce data integrity by retrieving required fields
        // that may not be visible to the current user due to field-level security
        Map<String, Object> params = new Map<String, Object>{'recordIds' => recordIds};
        return Database.queryWithBinds(query, params, AccessLevel.SYSTEM_MODE);
    } // End of retrieveRecords method
    
    /**
* @description Retrieves missing required fields in a given SObject record based on the provided field map.
*
* @param record - The SObject record to validate.
* @param fieldMap - A map where the key is the field API name, and the value is the field token.
* @return List<String> - A list containing labels of the required fields that are missing or empty in the record.
*/
    @TestVisible
    private static List<String> getMissingRequiredFields(SObject record,  Map<String, Schema.SObjectField> fieldMap) {
        // Validate input parameters and return an empty list if invalid
        if (record == null || INS_Utils.isEmpty(fieldMap)) {
            return new List<String>();
        }
        
        // Initialize a list to store missing required fields for the current record
        List<String> missingRequiredFields = new List<String>();
        
        // Loop through each field name in the field map and check if the field is populated in the record
        for (String fieldName : fieldMap.keySet()) {
            Object value = record.get(fieldName);
            
            // If the field value is null or empty, add it to the missing required fields list
            if (INS_Utils.isEmpty(value)) {
                missingRequiredFields.add(fieldMap.get(fieldName).getDescribe().getLabel());
            }
        }
        
        // Return the list of missing required field labels
        return missingRequiredFields;
    } // End of getMissingRequiredFields method
    
    /**
* @description Wrapper class to define the parameters required for validating required fields on a set of records using a specified SObject and Field Set.
*/  
    public class ValidationInputParameters {
        
        // Invocable variable to store the API name of the SObject (e.g., 'Claim', 'Account') that contains the field set
        @InvocableVariable(
            label='SObject API Name'
            description='API name of the SObject that contains the field set used for required field validation.'
            required=true
        )
        public String sObjectApiName;
        
        // Invocable variable to store the API name of the Field Set that defines the fields to validate as required
        @InvocableVariable(label='Field Set Name' description='API name of the Field Set defining the fields to validate.' required=true)
        public String fieldSetName;
        
        // Invocable variable to store the list of record IDs for the SObject whose fields will be validated
        @InvocableVariable(label='Record IDs' description='List of record IDs to validate using the specified Field Set.' required=true)
        public List<Id> recordIds;
        
        /**
* @description Default constructor to initialize the lists.
*/
        public ValidationInputParameters() {
            this.recordIds = new List<Id>();
        }
    } // End of ValidationInputParameters class
    
    /**
* @description Wrapper class to store the validation results for each SObject record.
*/  
    public class ValidationOutputParameters {
        
        // Invocable variable to store the list of validation results for each SObject record
        @InvocableVariable(
            label='Validation Results'
            description='List of validation results for each SObject record, including missing required fields and validity status.'
        )
        public List<INS_ValidationResultWrapper> validationResults;
        
        /**
* @description Default constructor to initialize the lists.
*/
        public ValidationOutputParameters() {
            this.validationResults = new List<INS_ValidationResultWrapper>();
        }
    } // End of ValidationOutputParameters class
}