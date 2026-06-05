/**===========================================================================================
* @name: THelper_Claim_ValidateClaimFieldUpdates
* @author: Toluwani Aina-Badejo
* @date: 1st October 2025
* @description: Class that validates updates to Claim fields using configured field sets,
*               and throws an error if disallowed fields are modified.
*               Designed to be extensible for additional record types and custom field rules.
*
* Date  Modified   Modified By            Description of the update
  01 Oct 2025      Toluwani Aina-Badejo   Created
==============================================================================================*/

public with sharing class THelper_Claim_ValidateClaimFieldUpdates implements TriggerAction.BeforeUpdate {
    
    // Initialize constants, static, and instance variables
    @TestVisible private static Boolean shouldTriggerValidationError = true;
    private static Set<String> paymentAllowedFieldLabels = new Set<String>();
    private static Set<String> approvedAllowedFieldLabels = new Set<String>();
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        (INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim() ?? 'CE_Claim');
    private static final String CE_CLAIM_RECORD_TYPE_ID = INS_Utils.getRecordTypeId('Claim', CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME);
    
    /**
* @description Executes logic prior to the update of SObject records.
* 
* @param newList - List of the new version of the SObject records after update (Trigger.new).
* @param oldList - List of the old version of the SObject records before update (Trigger.old).
*/
    public void beforeUpdate(List<SObject> newList, List<SObject> oldList) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(newList) || INS_Utils.isEmpty(oldList)) {
            return;
        }
        
        // Cast the lists of SObject records to lists of Claim records, then convert them into Maps keyed by Claim ID
        Map<Id, Claim> oldMap = new Map<Id, Claim>((List<Claim>) oldList);
        Map<Id, Claim> newMap = new Map<Id, Claim>((List<Claim>) newList);
        
        // Initialize maps to group old and new versions of the Claim records by their record type ID
        Map<String, List<SObject>> recordTypeToClaimsOldMap = new Map<String, List<SObject>>();
        Map<String, List<SObject>> recordTypeToClaimsNewMap = new Map<String, List<SObject>>();
        
        // Populate the maps with Claim records keyed by their record type ID
        INS_Utils.groupClaimsByRecordType(oldMap, newMap, recordTypeToClaimsOldMap, recordTypeToClaimsNewMap);
        
        // Process the Claim records
        processClaims(recordTypeToClaimsOldMap, recordTypeToClaimsNewMap);
    } // End of beforeUpdate method
    
    /**
* @description Processes Claim records grouped by record type.
*              For each record type, converts lists of old and new versions
*              of the Claim records into maps and invokes the corresponding
*              validation method.
*
* @param recordTypeIdToOldClaimsMap - A map of old versions of the Claim records, keyed by record type ID.
* @param recordTypeIdToNewClaimsMap - A map of new versions of the Claim records, keyed by record type ID.
*/
    @TestVisible
    private void processClaims(Map<String, List<Claim>> recordTypeIdToOldClaimsMap, Map<String, List<Claim>> recordTypeIdToNewClaimsMap) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(recordTypeIdToOldClaimsMap) || INS_Utils.isEmpty(recordTypeIdToNewClaimsMap)) {
            return;
        }
        
        // Retrieve org-wide, profile, and user-level application settings
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        INS_Application_Settings__c profileSettings = INS_Application_Settings__c.getInstance(UserInfo.getProfileId());
        INS_Application_Settings__c userSettings = INS_Application_Settings__c.getInstance(UserInfo.getUserId());
        
        // Check if CE Claim field restriction is disabled based on user profile and org settings
        Boolean isFieldRestrictionDisabled =
            (userSettings?.INS_Disable_CE_Claim_Field_Restrictions__c == true) ||
            (profileSettings?.INS_Disable_CE_Claim_Field_Restrictions__c == true) ||
            (orgWideSetting?.INS_Disable_CE_Claim_Field_Restrictions__c == true);
        
        // Loop through each record type ID present in recordTypeIdToNewClaimsMap
        for (String recordTypeId : recordTypeIdToNewClaimsMap.keySet()) {
            
            // Skip validation for CE Claim record type when disabled in settings
            if (recordTypeId == CE_CLAIM_RECORD_TYPE_ID && isFieldRestrictionDisabled) {
                continue;
            }
            
            // Convert the lists of old and new versions of the Claim records to maps keyed by Claim ID
            Map<Id, Claim> oldMap = new Map<Id, Claim>(recordTypeIdToOldClaimsMap.get(recordTypeId));
            Map<Id, Claim> newMap = new Map<Id, Claim>(recordTypeIdToNewClaimsMap.get(recordTypeId));
            
            // Call the appropriate validation method based on the record type
            if (recordTypeId == CE_CLAIM_RECORD_TYPE_ID) {
                validateCeClaimFieldUpdates(oldMap, newMap);
            }
            // Add more conditions here for additional record types as needed
        }
    } // End of processClaims method
    
    /**
* @description Validates CE Claim field updates.
* 
* @param oldMap - A map of IDs to the old versions of the Claim records.
* @param newMap - A map of IDs to the new versions of the Claim records.
*/
    @TestVisible
    private void validateCeClaimFieldUpdates(Map<Id, Claim> oldMap, Map<Id, Claim> newMap) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(oldMap) || INS_Utils.isEmpty(newMap)) {
            return;
        }
        
        // Get current user context details
        Id profileId = UserInfo.getProfileId();
        
        // Retrieve the cached map of Profile records from the singleton instance
        Map<Id, Profile> profiles = THelper_Claim_Queries.getInstance().cachedProfilesMap;
        
        // Get the Profile record for the current user's profile ID
        Profile currentUserProfile = profiles.get(profileId);
        
        // Check whether to execute the addValidationErrorToClaims method, i.e., if the user is not an admin or
        // if the code is running in a test context and the validation error should be triggered
        Boolean shouldRunValidation = (currentUserProfile.Name != 'System Administrator') || (Test.isRunningTest() && shouldTriggerValidationError);
        
        // Loop through each updated Claim record in newMap
        for (Claim updatedClaim : newMap.values()) {
            // Retrieve the corresponding old version of the Claim record using the record ID
            Claim claimOld = oldMap.get(updatedClaim.Id);
            
            // Initialize flag to track if any disallowed field changes are detected
            Boolean hasDisallowedChange = false;
            
            // Initialize variable to store the error message
            String errorMessage = 'Error';
            
            // Check if the prior status is 'Payment'
            if (claimOld.Status == 'Payment' && shouldRunValidation) {
                // Check if any disallowed fields were modified
                hasDisallowedChange = hasInvalidClaimFieldChanges(
                    claimOld,
                    updatedClaim,
                    'CE_Allowed_Fields_For_Payment_Status',
                    paymentAllowedFieldLabels
                );
                
                // Construct a detailed error message for disallowed changes
                errorMessage = constructInvalidClaimUpdateErrorMessage('Status', 'Payment', paymentAllowedFieldLabels);
                
                // Check if the prior approval status is 'Approved'
            } else if (claimOld.INS_Approval_Status__c == 'Approved' & shouldRunValidation) {
                // Check if any disallowed fields were modified
                hasDisallowedChange = hasInvalidClaimFieldChanges(
                    claimOld,
                    updatedClaim,
                    'CE_Allowed_Fields_Approved',
                    approvedAllowedFieldLabels
                );
                
                // Construct a detailed error message for disallowed changes
                errorMessage = constructInvalidClaimUpdateErrorMessage('Approval Status', 'Approved', approvedAllowedFieldLabels);
            }
            
            // If disallowed changes were detected, add a validation error to the updated record using the provided error message
            if (hasDisallowedChange) {
                updatedClaim.addError(errorMessage);
            }
        }
    } // End of validateCeClaimFieldUpdates method
    
    /**
* @description Validates that only allowed fields (as defined in a specified field set) on a Claim record are modified.
*              Returns true if disallowed fields were modified, otherwise false.
* 
* @param claimOld - The old version of the Claim record before update.
* @param claimNew - The new version of the Claim record after update.
* @param fieldSetName - The API name of the field set containing fields allowed to be modified.
* @param allowedFieldLabels - A set to which the labels of allowed fields will be added.
* @return Boolean - true if disallowed fields were modified, otherwise false.
*/
    private Boolean hasInvalidClaimFieldChanges (Claim claimOld, Claim claimNew, String fieldSetName, Set<String> allowedFieldLabels) {
        // Initialize flag to track if any disallowed field changes are detected
        Boolean hasDisallowedChange = false;
        
        // Retrieve all fields from the specified field set on the Claim object
        Map<String, Schema.SObjectField> fieldMap = INS_Utils.retrieveFieldsFromFieldSet('Claim', fieldSetName);
        
        // Check if the field set exists and contains any fields before proceeding
        if (!INS_Utils.isEmpty(fieldMap)) {
            // Build a comma-separated list of the allowed field API names
            String allowedFields = String.join(fieldMap.keySet(), ',');
            
            // Check if any disallowed fields were modified
            hasDisallowedChange = INS_Utils.hasDisallowedChanges(claimOld, claimNew, allowedFields);
            
            // Loop through each field in the field set and add its label to the allowedFieldLabels set
            for (Schema.SObjectField field : fieldMap.values()) {
                allowedFieldLabels.add(field.getDescribe().getLabel());
            }
        }
        
        // Return true if disallowed fields were modified, otherwise false
        return hasDisallowedChange;
    } // End of hasInvalidClaimFieldChanges method
    
    /**
* @description Constructs a formatted error message for invalid Claim field updates,
*              using the field label and its current value.
*
* @param fieldLabel - The label of the field being validated (e.g., "Status").
* @param fieldValue - The value of the field (e.g., "Payment").
* @param allowedFieldLabels - A set containing the labels of fields that are allowed to be modified.
* @return String - A formatted error message.
*/
    private String constructInvalidClaimUpdateErrorMessage(String fieldLabel, String fieldValue, Set<String> allowedFieldLabels) {
        String errorMessage = String.format(System.Label.INS_CE_Invalid_Claim_Update_Error_Message, new List<String>{fieldLabel, ('"' + fieldValue + '"')});
        
        // If allowed fields are provided, append them as a comma-separated list
        if (!INS_Utils.isEmpty(allowedFieldLabels)) {
            errorMessage += ' ' + String.join(allowedFieldLabels, ', ');
        }
        
        // Return the constructed error message with a period appended
        return errorMessage + '.';
    } // End of constructInvalidClaimUpdateErrorMessage method
}