/**=================================================================
* @name: INS_Utils
* @author: Toluwani Aina-Badejo
* @date: 14th March 2025
* @description: Class for managing utility methods.
*
* Date  Modified   Modified By            Description of the update
  14 Mar 2025      Toluwani Aina-Badejo   Created
====================================================================*/

public with sharing class INS_Utils {
    
    // Initialize constants, static, and instance variables
    public static Boolean shouldTriggerException = false;
    public static String testObjectApiName = 'Claim';
    public static String testStatusFieldApiName = 'Status';
    public static String testSubStatusFieldApiName = 'INS_Sub_Status__c';
    public static String testReferenceStatusValue = 
        INS_Application_Defaults__mdt.getInstance('INS_Default_CE_Claim_Status')?.INS_Short_Text_Value__c?.trim();
    public static String testReferenceSubStatusValue = 'Awaiting Claims Intake';
    public static String testAllowedRecordStatuses = 
        INS_Application_Defaults__mdt.getInstance('INS_Default_CE_Claim_Sub_Status')?.INS_Short_Text_Value__c?.trim();
    public static String testAllowedRecordSubStatuses = 'Underwriter Review';
    public static String testValidationMessage = 'Invalid status change.';
    public static String testFeature = 'Test Feature';
    @TestVisible private static final String DEFAULT_MIME_TYPE = 'application/octet-stream';
    
    /**
* @description Retrieves field metadata for the specified SObject API name.
* 
* @param sObjectApiName - The API Name of the sObject (e.g., 'Account', 'Contact').
* @return Map<String, Schema.SObjectField> - A map where the key is the field API name, and the value is the field token.
*/
    public static Map<String, Schema.SObjectField> getsObjectFieldMap(String sObjectApiName) {
        // Validate input parameters and return an empty map if invalid
        if (String.isBlank(sObjectApiName)) {
            return new Map<String, Schema.SObjectField>();
        }
        
        try {
            // Dynamically instantiate the sObject based on the API name
            Type objType = Type.forName('Schema.'+ sObjectApiName.trim());
            
            // Initialize an sObject instance
            SObject sObjectInstance = (sObject) (objType).newInstance();
            
            // Retrieve and return the field metadata for the SObject
            return sObjectInstance.getSObjectType().getDescribe().fields.getMap();
        } catch (Exception e) {
            // Return an empty map in case of an error
            return new Map<String, Schema.SObjectField>();
        }
    } // End of getsObjectFieldMap method
    
    /**
* @description Retrieves a map of field API names to their corresponding field tokens for a given SObject and field set.
* 
* @param sObjectApiName - The API Name of the sObject (e.g., 'Account', 'Contact').
* @param fieldSetName - The API name of the field set defined on the SObject.
* @return Map<String, Schema.SObjectField> - A map where the key is the field API name, and the value is the field token.
* @throws IllegalArgumentException - Throws an exception if either sObjectApiName or fieldSetName is null or blank.
* @throws FieldSetRetrievalException - Throws an exception if the field set cannot be found or if an unexpected error occurs during retrieval.
*/
    public static Map<String, Schema.SObjectField> retrieveFieldsFromFieldSet(String sObjectApiName, String fieldSetName) {
        // Validate input parameters
        if (String.isBlank(sObjectApiName) || String.isBlank(fieldSetName)) {
            throw new IllegalArgumentException('Both SObject API Name and Field Set API Name must be provided and cannot be blank.');
        }
        
        try {
            // Dynamically instantiate the sObject based on the API name
            Type objType = Type.forName('Schema.'+ sObjectApiName.trim());
            
            // Initialize an sObject instance
            SObject sObjectInstance = (sObject) (objType).newInstance();
            
            // Retrieve the field set from the SObject's describe result
            Schema.FieldSet fieldSet = sObjectInstance.getSObjectType().getDescribe().fieldSets.getMap().get(fieldSetName.trim());
            
            // Validate that the field set exists
            if (fieldSet == null) {
                // Throw a custom exception if the field set is not found
                throw new FieldSetRetrievalException('No field set found for Field Set API Name (' + fieldSetName + ') on SObject (' + sObjectApiName + ').');
            }
            
            // Initialize a map to store the field API names and their field tokens
            Map<String, Schema.SObjectField> fieldMap = new Map<String, Schema.SObjectField>();
            
            //  Loop through its members and populate the map
            for (Schema.FieldSetMember member : fieldSet.getFields()) {
                fieldMap.put(member.getFieldPath(), member.getSObjectField());
            }
            
            // Return the populated map of field API names to their corresponding field tokens
            return fieldMap;
        } catch (Exception e) {
            // Catch any exceptions that occur during field set retrieval and throw a FieldSetRetrievalException with the error message
            throw new FieldSetRetrievalException('Error retrieving field set: ' + e.getMessage());
        }
    } // End of retrieveFieldsFromFieldSet method
    
    /**
* @description Checks if a given value is empty or null. Handles various types.
* 
* @param value - The value to be checked.
* @return Boolean - true if the value is null or empty, otherwise false.
*/   
    public static boolean isEmpty(Object value) {
        // Checks if the value is null
        if (value == null) {
            return true;
        }
        
        // Check if the value is an empty String
        if (value instanceof String) {
            return ((String) value).trim() == '';
        }
        
        // Check if the value is an empty collection
        if (isEmptyList(value) || isEmptySet(value) || isEmptyMap(value)) {
            return true;
        }
        
        // Check if the value is a Blob and has size 0
        if (value instanceof Blob) {
            return ((Blob) value).size() == 0;
        }
        
        // For any other object types, return false (consider them non-empty by default)
        return false;
    } // End of isEmpty method
    
    /**
* @description Checks if the given value is an empty List.
* 
* @param value - The value to be checked.
* @return Boolean - true if the value is a List and is empty, otherwise false.
*/   
    private static Boolean isEmptyList(Object value) {
        // Check if the value is an empty List (e.g., List<String>, List<Id>, etc.)
        if (value instanceof List<Object>) {
            return ((List<Object>) value).isEmpty();
        }
        
        return false;
    } // End of isEmptyList method
    
    /**
* @description Checks if the given value is an empty Set.
* 
* @param value - The value to be checked.
* @return Boolean - true if the value is a supported Set type and is empty, otherwise false.
*/   
    private static Boolean isEmptySet(Object value) {
        // Check if the value is an empty Set (e.g., Set<String>, Set<Id>, Set<Integer>, etc.)
        if (value instanceof Set<String>) {
            return ((Set<String>) value).isEmpty();
        } else if (value instanceof Set<Id>) {
            return ((Set<Id>) value).isEmpty();
        } else if (value instanceof Set<Integer>) {
            return ((Set<Integer>) value).isEmpty();
        } else if (value instanceof Set<Object>) {
            return ((Set<Object>) value).isEmpty();
        }
        
        return false;
    } // End of isEmptySet method
    
    /**
* @description Checks if the given value is an empty Map.
* 
* @param value - The value to be checked.
* @return Boolean - true if the value is a supported Map type and is empty, otherwise false.
*/   
    private static Boolean isEmptyMap(Object value) {
        // Check if the value is an empty Map (e.g., Map<String, Object>, Map<Id, Object>,  Map<Integer, Object>, etc.)
        if (value instanceof Map<String, Object>) {
            return ((Map<String, Object>) value).isEmpty();
        } else if (value instanceof Map<Id, Object>) {
            return ((Map<Id, Object>) value).isEmpty();
        } else if (value instanceof Map<Integer, Object>) {
            return ((Map<Integer, Object>) value).isEmpty();
        } else if (value instanceof Map<Object, Object>) {
            return ((Map<Object, Object>) value).isEmpty();
        }
        
        return false;
    } // End of isEmptyMap method
    
    /**
* @description Retrieves the record type ID based on the specified SObject API name and record type developer name.
* 
* @param sObjectApiName - The API Name for sObject (e.g., 'Contact') for which the record type ID is needed.
* @param recordTypeDeveloperName - The developer name of the record type to look up.
* @return Id - The ID of the record type, or null if not found.
*/
    public static Id getRecordTypeId(String sObjectApiName, String recordTypeDeveloperName) {
        Id recordTypeId = null;
        try {
            // Dynamically instantiate the sObject based on the API name
            Type objType = Type.forName('Schema.'+ sObjectApiName?.trim());
            
            // Initialize an sObject instance
            SObject sObjectInstance = (sObject) (objType).newInstance();
            
            // Retrieve the record type ID
            recordTypeId = 
                sObjectInstance.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(recordTypeDeveloperName.trim()).getRecordTypeId();
        } catch (Exception e) {
            System.debug(LoggingLevel.Error, 'Record type not found for developer name: ' + recordTypeDeveloperName);
        }
        
        // Return the ID of the record type, or null if not found
        return recordTypeId;
    } // End of getRecordTypeId method
    
    /**
* @description Retrieves a list of Email Templates based on a list of template developer names.
* 
* @param templateDeveloperNames - The list of template developer names to match.
* @return List<EmailTemplate> - A list of EmailTemplates that match the given template developer names.
*/
    public static List<EmailTemplate> getEmailTemplatesByDeveloperNames(List<String> templateDeveloperNames) {
        // Validate input parameters and return an empty list if invalid
        if (isEmpty(templateDeveloperNames)) {
            return new List<EmailTemplate>();
        }
        
        // Query to find EmailTemplate records that match any of the provided template developer names
        Return [SELECT Id, DeveloperName, Subject, Body, HTMLValue, Markup FROM EmailTemplate WHERE DeveloperName IN :templateDeveloperNames WITH USER_MODE];
    } // End of getEmailTemplatesByDeveloperNames method
    
    /**
* @description Retrieves a list of Org-Wide Email Addresses based on a list of email addresses.
* 
* @param addresses - The list of email addresses to match.
* @return List<OrgWideEmailAddress> - A list of Org-Wide Email Addresses that match the given email addresses.
*/
    public static List<OrgWideEmailAddress> getOrgWideEmailAddressesByAddresses(List<String> addresses) {
        // Validate input parameters and return an empty list if invalid
        if (isEmpty(addresses)) {
            return new List<OrgWideEmailAddress>();
        }
        
        // Query to find OrgWideEmailAddress records that match any of the provided email addresses
        Return [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address IN :addresses WITH USER_MODE];
    } // End of getOrgWideEmailAddressesByAddresses method
    
    /**
* @description Compares old and new versions of SObject records and returns true
*              if any disallowed fields were modified.
*
* @param sObjOld - The old version of the SObject record.
* @param sObjNew - The new version of the SObject record.
* @param allowedFields - A comma-separated string of allowed field API names.
* @return Boolean - true if disallowed changes were detected, otherwise false.
*/
    public static Boolean hasDisallowedChanges(SObject sObjOld, SObject sObjNew, String allowedFields) {
        // Validate input parameters and return early if invalid
        if (sObjOld == null || sObjNew == null || String.isBlank(allowedFields)) {
            return false;
        }
        
        // Split the comma-separated string of allowed field API names into a set for easy comparison
        Set<String> allowedFieldSet = new Set<String>(splitStringAndTrimElements(allowedFields, ','));
        
        // Loop through the fields of the new record
        for (String field : sObjNew.getPopulatedFieldsAsMap().keySet()) {
            // Check if the field is not in the allowed fields set and if its value has changed
            if (!allowedFieldSet.contains(field) && sObjOld.get(field) != sObjNew.get(field)) {
                return true;  // Return true if a disallowed field was changed
            }
        }
        
        // Return false if no disallowed fields were modified
        return false;
    } // End of hasDisallowedChanges method
    
    /**
* @description Checks if the input string is a numeric value.
*
* @param input - The string to check.
* @return Boolean - true if the input is numeric, otherwise false.
*/
    public static Boolean isNumeric(String input) {
        // Return false if the input is null or empty
        if (String.isBlank(input)) {
            return false;
        }
        
        try {
            // Try to parse the string to a Decimal
            Decimal.valueOf(input);
            return true; // Parsing succeeded, input is numeric
        } catch (Exception e) {
            // Parsing failed, input is not a numeric value
            return false;
        }
    } // End of isNumeric method
    
    /**
* @description Checks if the input string is a valid JSON format.
*
* @param input - The string to check.
* @return Boolean - true if the string is valid JSON, otherwise false.
*/
    public static Boolean isValidJson(String input) {
        // Return false if the input is null or empty
        if (String.isBlank(input)) {
            return false;
        }
        
        try {
            // If the code is running in a test context and the trigger exception flag is set, simulate a general exception
            if (Test.isRunningTest() && shouldTriggerException) {
                throw new TestSimulationException('Simulated exception for testing');
            }
            
            // Try to parse the string into an untyped object
            JSON.deserializeUntyped(input);
            return true; // Parsing succeeded, the string is valid JSON
        } catch (JSONException e) {
            // Parsing failed with JSON-specific parsing error, the string is not a valid JSON
            return false;
        } catch (Exception e) {
            // Parsing failed, the string is not a valid JSON
            return false;
        }
    } // End of isValidJson method
    
    /**
* @description Validates Status and Sub Status transitions for records of a given SObject.
*
* @param oldMap - A map of IDs to the old versions of the SObject record(s).
* @param newMap - A map of IDs to the new versions of the SObject record(s).
* @param sObjectApiName - The API Name of the sObject (e.g., 'Claim').
* @param feature - Feature used to filter applicable validation mappings.
*/
    public static void validateStatusTransitions(
        Map<Id, SObject> oldMap,
        Map<Id, SObject> newMap,
        String sObjectApiName,
        String feature
    ) {
        // Validate input parameters and return early if invalid
        if (isEmpty(oldMap) || isEmpty(newMap) || String.isBlank(sObjectApiName) || String.isBlank(feature)) {
            return;
        }
        
        // Trim the provided SObject API name and feature to remove leading/trailing spaces
        sObjectApiName = sObjectApiName.trim();
        feature = feature.trim();
        
        // Retrieve the field metadata for the SObject
        Map<String, Schema.SObjectField> fieldMap = getsObjectFieldMap(sObjectApiName);
        
        // Retrieve applicable validation mappings for status and sub status transitions
        List<INS_Object_Status_Validation_Mapping__mdt> validationMappings = getObjectValidationMappings(sObjectApiName, feature, fieldMap.keySet());
        
        // Return early if no applicable validation mappings are found
        if (isEmpty(validationMappings)) {
            return;
        }
        
        // Loop through through all updated SObject records
        for (Id recordId : newMap.keySet()) {
            // Fetch the old and new versions of the SObject record
            SObject sObjOld = oldMap.get(recordId);
            SObject sObjNew = newMap.get(recordId);
            
            // Skip processing if either the old or new version of the record is null
            if (sObjOld == null || sObjNew == null) {
                continue;
            }
            
            // Process all applicable validation mappings using the old and new versions of the record
            processValidationMappingsForRecord(sObjOld, sObjNew, validationMappings, fieldMap);
        }
    } // End of validateStatusTransitions method
    
    /**
* @description Retrieves active validation mappings for status and sub status transitions based on the specified SObject API name and feature.
*
* @param sObjectApiName - The API Name of the sObject (e.g., 'Claim').
* @param feature - Feature used to filter applicable validation mappings.
* @param fieldSet - A set of field API names for validation.
* @return List<INS_Object_Status_Validation_Mapping__mdt> - A list of validation mapping records matching the specified criteria.
*/
    public static List<INS_Object_Status_Validation_Mapping__mdt> getObjectValidationMappings(
        String sObjectApiName,
        String feature,
        Set<String> fieldSet
    ) {
        // Validate input parameters and return an empty list if invalid
        if (String.isBlank(sObjectApiName) || String.isBlank(feature) || isEmpty(fieldSet)) {
            return new List<INS_Object_Status_Validation_Mapping__mdt>();
        }
        
        // Create a list of validation mappings for use during test execution
        List<INS_Object_Status_Validation_Mapping__mdt> testValidationMappings = new List<INS_Object_Status_Validation_Mapping__mdt>{
            new INS_Object_Status_Validation_Mapping__mdt(
                INS_Object_API_Name__c = testObjectApiName, INS_Status_Field_API_Name__c = testStatusFieldApiName,
                INS_Sub_Status_Field_API_Name__c = testSubStatusFieldApiName, INS_Reference_Status_Value__c = testReferenceStatusValue,
                INS_Reference_Sub_Status_Value__c = testReferenceSubStatusValue, INS_Allowed_Record_Statuses__c = testAllowedRecordStatuses,
                INS_Allowed_Record_Sub_Statuses__c = testAllowedRecordSubStatuses, INS_Validation_Message__c = testValidationMessage,
                INS_Feature__c = testFeature, INS_Active__c = true, MasterLabel = 'Test', DeveloperName = 'Test'
            )
        };
        
        // Query active validation mappings that match the specified SObject, feature, and field set
        List<INS_Object_Status_Validation_Mapping__mdt> retrievedValidationMappings = [
            SELECT INS_Object_API_Name__c, INS_Status_Field_API_Name__c, INS_Sub_Status_Field_API_Name__c,
            INS_Reference_Status_Value__c, INS_Reference_Sub_Status_Value__c, INS_Allowed_Record_Statuses__c,
            INS_Allowed_Record_Sub_Statuses__c, INS_Validation_Message__c, INS_Feature__c, INS_Active__c
            FROM INS_Object_Status_Validation_Mapping__mdt
            WHERE INS_Object_API_Name__c = :sObjectApiName
            AND INS_Feature__c = :feature
            AND INS_Status_Field_API_Name__c IN :fieldSet
            AND INS_Active__c = true
            WITH USER_MODE
        ];
        
        // Return test validation mappings if the code is running in a test context,
        // otherwise return the actual active validation mappings retrieved from custom metadata
        return Test.isRunningTest() ? testValidationMappings : retrievedValidationMappings;
    } // End of getObjectValidationMappings method
    
    /**
* @description Validates the status and sub status transitions of a single record against the provided mappings.
*
* @param sObjOld - The old version of the SObject record.
* @param sObjNew - The new version of the SObject record.
* @param validationMappings - A list of validation mappings for status and sub status validation.
* @param fieldMap - A map where the key is the field API name, and the value is the field token.
*/
    @TestVisible
    private static void processValidationMappingsForRecord(
        SObject sObjOld,
        SObject sObjNew,
        List<INS_Object_Status_Validation_Mapping__mdt> validationMappings,
        Map<String, Schema.SObjectField> fieldMap
    ) {
        // Validate input parameters and return early if invalid
        if (sObjOld == null || sObjNew == null || isEmpty(validationMappings) || isEmpty(fieldMap)) {
            return;
        }
        
        // Loop through all validation mappings for this SObject
        for (INS_Object_Status_Validation_Mapping__mdt mapping : validationMappings) {
            // Check if validation should be skipped for the current record
            Boolean shouldSkipValidation = shouldSkipValidation(sObjOld, sObjNew, mapping, fieldMap);
            if (shouldSkipValidation) {
                continue;
            }
            
            // Validate new status and sub status values using the current mapping
            Boolean isValid = validateStatusAndSubStatusValues(sObjOld, sObjNew, mapping, fieldMap);
            
            // If validation fails, add an error to the record and stop further validation
            if (!isValid) {
                sObjNew.addError(mapping.INS_Validation_Message__c ?? ('Invalid Status/Sub Status value'));
                break;
            }
        }
    } // End of processValidationMappingsForRecord method
    
    /**
* @description Validates the new status and sub status values against the provided mappings.
*
* @param sObjOld - The old version of the SObject record.
* @param sObjNew - The new version of the SObject record.
* @param mapping - An instance of INS_Object_Status_Validation_Mapping__mdt containing allowed status and sub status values.
* @param fieldMap - A map where the key is the field API name, and the value is the field token.
* @return Boolean - true if the status and sub status values are valid, otherwise false.
*/
    @TestVisible
    private static Boolean validateStatusAndSubStatusValues(
        SObject sObjOld,
        SObject sObjNew,
        INS_Object_Status_Validation_Mapping__mdt mapping,
        Map<String, Schema.SObjectField> fieldMap
    ) {
        // Validate input parameters and return true if invalid
        if (sObjOld == null || sObjNew == null || mapping == null || isEmpty(fieldMap)) {
            return true;
        }
                
        // Retrieve the old and new Status values dynamically using field API names
        String oldStatus = (String) sObjOld.get(mapping.INS_Status_Field_API_Name__c.trim());
        String newStatus = (String) sObjNew.get(mapping.INS_Status_Field_API_Name__c.trim());
        
        // Retrieve the old and new Sub Status values dynamically using field API names
        String oldSubStatus = (String) getFieldValue(sObjOld, mapping.INS_Sub_Status_Field_API_Name__c, fieldMap);
        String newSubStatus = (String) getFieldValue(sObjNew, mapping.INS_Sub_Status_Field_API_Name__c, fieldMap);
        
        // Obtain allowed statuses and sub statuses from the mapping
        Set<String> allowedStatuses = new Set<String>(splitStringAndTrimElements(mapping.INS_Allowed_Record_Statuses__c, ','));
        Set<String> allowedSubStatuses = new Set<String>(splitStringAndTrimElements(mapping.INS_Allowed_Record_Sub_Statuses__c, ','));
        
        // Check if the new Status is valid; if not, return false
        Boolean isNewStatusValid = isStatusChangeValid(oldStatus, newStatus, allowedStatuses);
        if (!isNewStatusValid) {
            return false;
        }
        
        // Skip sub status validation if no allowed sub statuses are defined for the current mapping
        if (isEmpty(allowedSubStatuses)) {
            return true;
        }
        
        // Add the old sub status to the allowed sub statuses set
        allowedSubStatuses.add(oldSubStatus);
        
        // Check if the new Status and Sub Status combination is valid
        Boolean isNewSubStatusValid = isSubStatusChangeValid(newStatus, newSubStatus, allowedStatuses, allowedSubStatuses);
        
        // If the Status/Sub Status combination is not valid, return false
        if (!isNewSubStatusValid) {
            return false;
        }
        
        // Return true if both status and sub status validations passed
        return true;
    } // End of validateStatusAndSubStatusValues method
    
    /**
* @description Retrieves the value of a field from the given SObject record using the provided field map.
*
* @param sObj - The SObject record from which to retrieve the field value.
* @param fieldName - The API name of the field to retrieve.
* @param fieldMap - A map where the key is the field API name, and the value is the field token.
* @return Object - The value of the specified field, or null if the field name is blank or null.
*/
    public static Object getFieldValue(SObject sObj, String fieldName, Map<String, Schema.SObjectField> fieldMap) {
        // Initialize fieldMap to a new empty Map if it is null
        fieldMap = fieldMap ?? new Map<String, Schema.SObjectField>();
        
        // Return the field value if sObj and fieldName are valid and the field exists in the map, otherwise return null
        return sObj != null && String.isNotBlank(fieldName) && fieldMap.containsKey(fieldName) ? sObj.get(fieldName.trim()) : null;
    } // End of getFieldValue method
    
    /**
* @description Splits a string using the given delimiter and returns a list of trimmed elements.
*
* @param input - The input string to split.
* @param delimiter - The delimiter used to split the string.
* @return List<String> - A List of trimmed strings.
*/
    public static List<String> splitStringAndTrimElements(String input, String delimiter) {
        // Validate input parameters and return an empty list if invalid
        if (String.isBlank(input)) {
            return new List<String>();
        }
        
        // Initialize a list to store trimmed elements
        List<String> trimmedList = new List<String>();
        
        // Split the input string and trim each element before adding to the list
        for (String element : input.split(delimiter)) {
            trimmedList.add(element.trim());
        }
        
        // Return the list of trimmed strings
        return trimmedList;
    } // End of splitStringAndTrimElements method
    
    /**
* @description Determines whether validation should be skipped for a given record based on status and sub status values.
*
* @param sObjOld - The old version of the SObject record.
* @param sObjNew - The new version of the SObject record.
* @param mapping - An instance of INS_Object_Status_Validation_Mapping__mdt containing the API names and reference values for status and sub status fields.
* @param fieldMap - A map where the key is the field API name, and the value is the field token.
* @return Boolean - true if validation should be skipped, otherwise false.
*/
    @TestVisible
    private static Boolean shouldSkipValidation(
        SObject sObjOld,
        SObject sObjNew,
        INS_Object_Status_Validation_Mapping__mdt mapping,
        Map<String, Schema.SObjectField> fieldMap
    ) {
        // Validate input parameters and return true if invalid
        if (sObjOld == null || sObjNew == null || mapping == null || isEmpty(fieldMap)) {
            return true;
        }
        
        // Retrieve the old and new Status values dynamically using field API names
        String oldStatus = (String) sObjOld.get(mapping.INS_Status_Field_API_Name__c.trim());
        String newStatus = (String) sObjNew.get(mapping.INS_Status_Field_API_Name__c.trim());
        
        // Retrieve the old Sub Status value dynamically using field API names
        String oldSubStatus = (String) getFieldValue(sObjOld, mapping.INS_Sub_Status_Field_API_Name__c, fieldMap);
        
        // Retrieve and trim reference status and sub status values from the mapping
        String referenceStatusValue = mapping.INS_Reference_Status_Value__c?.trim();
        String referenceSubStatusValue = mapping.INS_Reference_Sub_Status_Value__c?.trim();
        
        // Check whether to run validation based on matching status and (optionally) sub status values
        Boolean isReferenceStatusMatching = oldStatus?.equalsIgnoreCase(referenceStatusValue) ?? false;
        Boolean isSubStatusFieldMissing = String.isBlank(mapping.INS_Sub_Status_Field_API_Name__c);
        Boolean isReferenceSubStatusMatching = oldSubStatus?.equalsIgnoreCase(referenceSubStatusValue) ?? false;
        Boolean isReferenceSubStatusAll = referenceSubStatusValue?.equalsIgnoreCase('ALL') ?? false;
        Boolean shouldValidateRegardlessOfSubStatus = (oldStatus != newStatus) && isReferenceStatusMatching && !isSubStatusFieldMissing && isReferenceSubStatusAll;
        Boolean shouldValidateSubStatus = isSubStatusFieldMissing || (!isSubStatusFieldMissing && (isReferenceSubStatusMatching || shouldValidateRegardlessOfSubStatus));
        Boolean shouldRunValidation = isReferenceStatusMatching && shouldValidateSubStatus;
        
        return !shouldRunValidation;
    } // End of shouldSkipValidation method
    
    /**
* @description Checks if the new status is valid based on the allowed statuses.
*
* @param oldStatus - The previous status value.
* @param newStatus - The new status value being validated.
* @param allowedStatuses - A set of allowed status values.
* @return Boolean - true if the new status is valid, otherwise false.
*/
    @TestVisible
    private static Boolean isStatusChangeValid(String oldStatus, String newStatus, Set<String> allowedStatuses) {
        Boolean isValid = true; // Flag to track if the new status is valid
        
        // Add the old status to the allowed statuses set if it's not empty
        if (!isEmpty(allowedStatuses)) {
            allowedStatuses.add(oldStatus);
            
            // Check if the new Status is valid
            if (!allowedStatuses.contains(newStatus)) {
                isValid = false;
            }
        }
        // Return true if the new status is valid, false otherwise
        return isValid;
    } // End of isStatusChangeValid method
    
    /**
* @description Checks if the new sub status is valid based on the allowed statuses and sub statuses.
*
* @param newStatus - The new status value being validated.
* @param newSubStatus - The new sub status value being validated.
* @param allowedStatuses - A set of allowed status values.
* @param allowedSubStatuses - A set of allowed sub status values or status:sub status combinations.
* @return Boolean - true if a valid Status/Sub Status combination was found, otherwise false.
*/
    @TestVisible
    private static Boolean isSubStatusChangeValid(
        String newStatus,
        String newSubStatus,
        Set<String> allowedStatuses,
        Set<String> allowedSubStatuses
    ) {
        // Validate input parameters and return true if invalid
        if (isEmpty(allowedStatuses) || isEmpty(allowedStatuses)) {
            return true;
        }
        
        Boolean isValid = false; // Flag to track if a valid combination is found
        
        // Loop through each allowed sub status entry
        for (String allowedSubStatus : allowedSubStatuses) {
            Boolean isStatusValid = false;
            Boolean isSubStatusValid = false;
            
            // Skip processing if the allowed sub status is null
            if (allowedSubStatus == null) {
                continue;
            }
            
            // Check if the entry is a combined status:sub status format (e.g., Closed:Cancelled)
            if (allowedSubStatus.contains(':')) {
                // Split the entry into status and sub status parts
                List<String> parts = allowedSubStatus.split(':');
                String expectedStatus = parts[0].trim();
                String expectedSubStatus = parts[1].trim();
                
                // Check if both status and sub status match the expected values
                isStatusValid = newStatus?.equalsIgnoreCase(expectedStatus) ?? false;
                isSubStatusValid = ((newSubStatus?.equalsIgnoreCase(expectedSubStatus) ?? false) || (expectedSubStatus?.equalsIgnoreCase('ALL') ?? false));
            } else {
                // Check if sub status is valid independently for the given status
                isStatusValid = allowedStatuses.contains(newStatus);
                isSubStatusValid = ((newSubStatus?.equalsIgnoreCase(allowedSubStatus) ?? false) || (allowedSubStatus.equalsIgnoreCase('ALL')));
            }
            
            // If both status and sub status are valid, mark as valid and exit the loop
            if (isStatusValid && isSubStatusValid) {
                isValid = true;
                break;
            }
        }
        
        // Return true if a valid combination was found, false otherwise
        return isValid;
    } // End of isSubStatusChangeValid method
    
    /**
* @description Populates maps with old and new versions of Claim records, keyed by their record type IDs.
* 
* @param oldMap - A map of IDs to the old versions of the Claim records.
* @param newMap - A map of IDs to the new versions of the Claim records.
* @param recordTypeIdToOldClaimsMap - A map to hold a list of old versions of the Claim records, keyed by record type ID.
* @param recordTypeIdToNewClaimsMap - A map to hold a list of new versions of the Claim records, keyed by record type ID.
*/
    public static void groupClaimsByRecordType(
        Map<Id, Claim> oldMap,
        Map<Id, Claim> newMap,
        Map<String, List<Claim>> recordTypeIdToOldClaimsMap,
        Map<String, List<Claim>> recordTypeIdToNewClaimsMap
    ) {
        // Validate input parameters and return early if invalid
        if (isEmpty(newMap) || recordTypeIdToNewClaimsMap == null) {
            return;
        }
        
        // Loop through each Claim record in newMap
        for (Claim claimNew : newMap.values()) {
            // Get the record type ID of the current Claim
            Id recordTypeId = claimNew.RecordTypeId;
            
            // Proceed only if the record type ID is valid
            if (String.isNotBlank(recordTypeId)) {
                // Initialize the lists for the current RecordTypeId
                initializeRecordTypeLists(recordTypeId, recordTypeIdToOldClaimsMap, recordTypeIdToNewClaimsMap);
                
                // Add the new version of the Claim record to recordTypeIdToNewClaimsMap
                // under its record type
                recordTypeIdToNewClaimsMap.get(recordTypeId).add(claimNew);
                
                // Add the corresponding old version of the Claim record to recordTypeIdToOldClaimsMap
                // under its record type, only if the old version is available
                addOldClaimToMapIfAvailable(claimNew, oldMap, recordTypeIdToOldClaimsMap);
            }
        }
    } // End of groupClaimsByRecordType method
    
    /**
* @description Initializes lists for a given Record Type ID in maps holding old and new versions of Claim records.
*
* @param recordTypeId - The RecordTypeId used to group Claim records.
* @param recordTypeIdToOldClaimsMap - A map to hold a list of old versions of the Claim records, keyed by record type ID.
* @param recordTypeIdToNewClaimsMap - A map to hold a list of new versions of the Claim records, keyed by record type ID.
*/
    @TestVisible
    private static void initializeRecordTypeLists(
        String recordTypeId,
        Map<String, List<Claim>> recordTypeIdToOldClaimsMap,
        Map<String, List<Claim>> recordTypeIdToNewClaimsMap
    ) {
        // Validate input parameters and return early if invalid
        if (String.isBlank(recordTypeId) || recordTypeIdToNewClaimsMap == null) {
            return;
        }
        
        // Initialize the lists if the record type ID is not present in the map
        if (!recordTypeIdToNewClaimsMap.containsKey(recordTypeId)) {
            recordTypeIdToNewClaimsMap.put(recordTypeId, new List<Claim>());
            
            // Initialize the list for the current record type in recordTypeIdToOldClaimsMap
            // only if recordTypeIdToOldClaimsMap is provided
            if (recordTypeIdToOldClaimsMap != null) {
                recordTypeIdToOldClaimsMap.put(recordTypeId, new List<Claim>());
            }
        }
    } // End of initializeRecordTypeLists method
    
    /**
* @description Adds the old version of a Claim record to the specified map, if available.
*
* @param claimNew - The new version of the Claim record.
* @param oldMap - A map of IDs to the old versions of the Claim records.
* @param recordTypeIdToOldClaimsMap - A map to hold a list of old versions of the Claim records, keyed by record type ID.
*/
    public static void addOldClaimToMapIfAvailable(
        Claim claimNew,
        Map<Id, Claim> oldMap,
        Map<String, List<Claim>> recordTypeIdToOldClaimsMap
    ) {
        // Validate input parameters and return early if invalid
        if (isEmpty(oldMap) || recordTypeIdToOldClaimsMap == null) {
            return;
        }
        
        // Retrieve the old version of the Claim record using the updated Claim's ID
        Claim claimOld = oldMap.get(claimNew.Id);
        
        // If an old version exists, add it to the map under its record type ID
        if (claimOld != null) {
            recordTypeIdToOldClaimsMap.get(claimNew.RecordTypeId).add(claimOld);
        }
    } // End of addOldClaimToMapIfAvailable method
    
    /**
* @description Filters and returns a map of SObject records from the source map
*              whose IDs also exist in the reference map.
*
* @param sourceMap - The primary map to filter.
* @param referenceMap - The map used to check for the presence of matching SObject record IDs.
* @return Map<Id, SObject> - A map of SObject records from sourceMap whose IDs also exist in referenceMap.
*/
    public static Map<Id, SObject> filterMatchingRecords(Map<Id, SObject> sourceMap, Map<Id, SObject> referenceMap) {
        // Validate input parameters and return an empty map if invalid
        if (isEmpty(sourceMap) || isEmpty(referenceMap)) {
            return new Map<Id, SObject>();
        }
        
        // Initialize a map to hold SObject records that exist in both sourceMap and referenceMap
        Map<Id, SObject> matchedRecords = new Map<Id, SObject>();
        
        // Filter SObject records that are present in both maps
        for (Id recordId : sourceMap.keySet()) {
            if (referenceMap.containsKey(recordId)) {
                matchedRecords.put(recordId, sourceMap.get(recordId));
            }
        }
        
        // Return the filtered map of SObject records
        return matchedRecords;
    } // End of filterMatchingRecords method
    
    /**
* @description - Converts a Map<Id, SObject> into a Map<Id, Claim> by iterating and safely casting values.
*
* @param sObjectMap - A map of IDs to SObject records.
* @return Map<Id, Claim> - A map containing only Claim records.
*/
    public static Map<Id, Claim> convertSObjectToClaimMap(Map<Id, SObject> sObjectMap) {
        // Validate input parameters and return an empty map if invalid
        if (isEmpty(sObjectMap)) {
            return new Map<Id, Claim>();
        }
        
        // Initialize a map to hold Claim records
        Map<Id, Claim> claimMap = new Map<Id, Claim>();
        
        // Loop through each record ID in the input map to
        // process individual SObject entries
        for (Id recordId : sObjectMap.keySet()) {
            SObject record = sObjectMap.get(recordId);
            
            // Check if the SObject is of type Claim
            if (record instanceof Claim) {
                // Cast the SObject to Claim and add it to the result map
                claimMap.put(recordId, (Claim) record);
            }
        }
        
        // Return the map containing only Claim records
        return claimMap;
    } // End of convertSObjectToClaimMap method
    
    /**
*  @description Parses the batch size string and returns a valid Integer.
*               Returns the provided default value if the string is blank or not numeric.
*
* @param batchSizeString - A string input representing the batch size.
* @param defaultValue - The default value to use if parsing fails.
* @return Integer - The parsed batch size as an Integer.
*/
    public static Integer parseEmailBatchSize(String batchSizeString, Integer defaultValue) {
        defaultValue = defaultValue ?? 90;
        return String.isNotBlank(batchSizeString) && batchSizeString.isNumeric() ? Integer.valueOf(batchSizeString) : defaultValue;
    } // End of parseEmailBatchSize method

    /**
* @description Determines the MIME type of a file based on its extension.
*              Defaults to "application/octet-stream" when the extension is missing or unknown.
*
* @param fileName - The file name to use when determining the MIME type.
* @return String - The MIME type based on the file extension, or a default if not recognized.
*/
    public static String getMimeType(String fileName) {
        // Return the default type if the file name is blank or has no extension
        if (String.isBlank(fileName) || !fileName.contains('.')) {
            return DEFAULT_MIME_TYPE;
        }
        
        // Extract the file extension from the file name
        String fileExtension = fileName.substringAfterLast('.').toLowerCase();
        
        // Initialize a map of known file extensions and their corresponding MIME types
        Map<String, String> mimeMap = new Map<String, String>{
            'pdf'  => 'application/pdf',
            'jpg'  => 'image/jpeg',
            'jpeg' => 'image/jpeg',
            'png'  => 'image/png',
            'gif'  => 'image/gif',
            'csv'  => 'text/csv',
            'txt'  => 'text/plain',
            'json' => 'application/json',
            'xml'  => 'application/xml',
            'doc'  => 'application/msword',
            'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
            'xls'  => 'application/vnd.ms-excel',
            'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
        };
        
        // Return the mapped MIME type or the default if no match is found
        return mimeMap.containsKey(fileExtension) ? mimeMap.get(fileExtension) : DEFAULT_MIME_TYPE;
    } // End of getMimeType method
    
    /**
* @description Sends a custom notification to the specified recipients using the specified notification type.
* 
* @param customNotificationTypeDeveloperName - The DeveloperName of the CustomNotificationType to be used.
* @param notificationDetails - An instance of the NotificationDetails class containing the title and body of the notification.
* @param recipientIds - A set of User/Queue IDs who will receive the custom notification.
* @param targetId - The ID of the record the notification should link to.
*/
    public static void sendCustomNotification(
        String customNotificationTypeDeveloperName,
        NotificationDetails notificationDetails,
        Set<String> recipientIds,
        String targetId
    ) {
        // Validate input parameters and return early if invalid
        if (notificationDetails == null || isEmpty(recipientIds) || String.isBlank(customNotificationTypeDeveloperName)) {
            return;
        }
        
        try {
            // Retrieve the custom notification type by its developer name
            CustomNotificationType notificationType = [
                SELECT Id
                FROM CustomNotificationType
                WHERE DeveloperName = :customNotificationTypeDeveloperName
                WITH USER_MODE
                LIMIT 1
            ];
            
            // Create a new custom notification instance
            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            
            // Set the contents for the notification (populate  with defaults if not explicitly provided)
            notification.setTitle(notificationDetails.title ?? 'Notification!');
            notification.setBody(notificationDetails.body ?? 'Please view details on the record.');
            
            // Assign the notification type and the target record
            notification.setNotificationTypeId(notificationType.Id);
            notification.setTargetId(targetId);
            
            // Send the notification to the specified recipients
            notification.send(recipientIds);
        } catch (Exception e) {
            // Catch and log any unexpected exceptions that occur during the notification process
            System.debug(LoggingLevel.ERROR, 'Exception when sending the custom notification: ' + e.getMessage());
        }
    } // End of sendCustomNotification method
    
    /**
* @description Wrapper class representing the content of a custom notification.
*/
    public class NotificationDetails {
        public String title;
        public String body;
        
        /**
* @description Parameterized constructor for easier initialization of NotificationDetails.
*
* @param title - The title of the custom notification.
* @param body - The body/message of the custom notification.
*/
        public NotificationDetails(String title, String body) {
            this.title = title;
            this.body = body;
        }
    } // End of NotificationDetails class
    
    /**
* @description Custom exception class used to indicate issues encountered during the retrieval of a field set from a specified SObject.
*/
    public class FieldSetRetrievalException extends Exception {}
    
    /**
* @description Custom exception class used to simulate general exceptions during test execution.
*/
    public class TestSimulationException extends Exception {}
}