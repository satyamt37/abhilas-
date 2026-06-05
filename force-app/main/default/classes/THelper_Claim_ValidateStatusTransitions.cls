/**=============================================================================================
* @name: THelper_Claim_ValidateStatusTransitions
* @author: Toluwani Aina-Badejo
* @date: 30th September 2025
* @description: Class that validates status and sub status transitions on Claim records.
*               Rules for allowed transitions are defined via the
*               INS_Object_Status_Validation_Mapping__mdt custom metadata, organized by feature.
*               This ensures invalid status changes are blocked without requiring code changes.
*
* Date  Modified   Modified By            Description of the update
  30 Sept 2025     Toluwani Aina-Badejo   Created
================================================================================================*/

public with sharing class THelper_Claim_ValidateStatusTransitions implements TriggerAction.BeforeUpdate {
    
    // Initialize constants, static, and instance variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        (INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim() ?? 'CE_Claim');
    private static final String CE_CLAIM_RECORD_TYPE_ID = INS_Utils.getRecordTypeId('Claim', CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME);
    private static Map<String, String> recordTypeIdToFeatureMap = new Map<String, String>();
    
    // Map linking record type developer names to their corresponding features specified
    // in the INS_Object_Status_Validation_Mapping__mdt custom metadata
    private static Map<String, String> recordTypeDevNameToFeatureMap = new Map<String, String>{
        CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME => 'CE Claims'
        // Add new mappings here without changing logic
    };
    
    // Static initializer block to initialize or populate static variables when the class is first loaded
    // This block can be used to set default values, retrieve configurations, or perform any necessary setup
    static {
        // Loop through each developer name in recordTypeDevNameToFeatureMap
        for (String recordTypeDevName : recordTypeDevNameToFeatureMap.keySet()) {
            // Retrieve the record type ID for the Claim SObject using the developer name
            String recordTypeId = INS_Utils.getRecordTypeId('Claim', recordTypeDevName);
            
            // If the record type ID is valid, map it to its corresponding feature using recordTypeDevNameToFeatureMap
            if (String.isNotBlank(recordTypeId)) {
                recordTypeIdToFeatureMap.put(recordTypeId, recordTypeDevNameToFeatureMap.get(recordTypeDevName));
            }
        }
    }
    
    /**
* @description Executes logic prior to the update of SObject records.
* 
* @param newList - List of the new version of the SObject records after update (Trigger.new).
* @param oldList - List of the old version of the SObject records before update (Trigger.old).
*/
    public void beforeUpdate(List<SObject> newList, List<SObject> oldList) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(newList) || INS_Utils.isEmpty(oldList) || INS_Utils.isEmpty(recordTypeIdToFeatureMap)) {
            return;
        }
        
        // Cast the lists of SObject records to lists of Claim records, then convert them into Maps keyed by Claim ID
        Map<Id, Claim> oldMap = new Map<Id, Claim>((List<Claim>) oldList);
        Map<Id, Claim> newMap = new Map<Id, Claim>((List<Claim>) newList);
        
        // Initialize maps to group old and new versions of the Claim records by their record type ID
        Map<String, List<SObject>> recordTypeToClaimsOldMap = new Map<String, List<SObject>>();
        Map<String, List<SObject>> recordTypeToClaimsNewMap = new Map<String, List<SObject>>();
        
        // Populate the maps with Claim records keyed by their record type ID
        groupClaimsByRecordType(oldMap, newMap, recordTypeToClaimsOldMap, recordTypeToClaimsNewMap);
        
        // Validate status (and optionally sub status) transitions for each group of Claim records by record type
        validateClaimStatusTransitions(recordTypeToClaimsOldMap, recordTypeToClaimsNewMap);
    } // End of beforeUpdate method
    
    /**
* @description Populates maps with old and new versions of Claim records, keyed by their record type IDs.
* 
* @param oldMap - A map of IDs to the old versions of the Claim records.
* @param newMap - A map of IDs to the new versions of the Claim records.
* @param recordTypeIdToOldClaimsMap - A map to hold a list of old versions of the Claim records, keyed by record type ID.
* @param recordTypeIdToNewClaimsMap - A map to hold a list of new versions of the Claim records, keyed by record type ID.
*/
    @TestVisible
    private void groupClaimsByRecordType(
        Map<Id, Claim> oldMap,
        Map<Id, Claim> newMap,
        Map<String, List<Claim>> recordTypeIdToOldClaimsMap,
        Map<String, List<Claim>> recordTypeIdToNewClaimsMap
    ) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(oldMap)
            || INS_Utils.isEmpty(newMap)
            || recordTypeIdToOldClaimsMap == null
            || recordTypeIdToNewClaimsMap == null) {
                return;
            }
        
        // Retrieve org-wide, profile, and user-level application settings
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        INS_Application_Settings__c profileSettings = INS_Application_Settings__c.getInstance(UserInfo.getProfileId());
        INS_Application_Settings__c userSettings = INS_Application_Settings__c.getInstance(UserInfo.getUserId());
        
        // Check if CE Claim status validation is disabled based on user, profile and org settings
        Boolean isStatusValidationDisabled =
            (userSettings?.INS_Disable_CE_CLM_Status_Validations__c == true) ||
            (profileSettings?.INS_Disable_CE_CLM_Status_Validations__c == true) ||
            (orgWideSetting?.INS_Disable_CE_CLM_Status_Validations__c == true);
        
        // Loop through each updated Claim record in newMap
        for (Claim updatedClaim : newMap.values()) {
            // Get the record type ID of the current Claim
            Id recordTypeId = updatedClaim.RecordTypeId;
            
            // Skip validation for CE Claim record type when disabled in settings
            if (recordTypeId == CE_CLAIM_RECORD_TYPE_ID && isStatusValidationDisabled) {
                continue;
            }
            
            // Check if the record type ID is mapped to a feature
            if (recordTypeIdToFeatureMap.containsKey(recordTypeId)) {
                
                // Initialize the lists if the record type ID is not present in the map
                if (!recordTypeIdToNewClaimsMap.containsKey(recordTypeId)) {
                    recordTypeIdToOldClaimsMap.put(recordTypeId, new List<Claim>());
                    recordTypeIdToNewClaimsMap.put(recordTypeId, new List<Claim>());
                }
                
                // Add the new version of the Claim record to recordTypeIdToNewClaimsMap
                // under its record type
                recordTypeIdToNewClaimsMap.get(recordTypeId).add(updatedClaim);
                
                // Add the corresponding old version of the Claim record to recordTypeIdToOldClaimsMap
                // under its record type, only if the old version is available
                INS_Utils.addOldClaimToMapIfAvailable(updatedClaim, oldMap, recordTypeIdToOldClaimsMap);
            }
        }
    } // End of groupClaimsByRecordType method
    
    /**
* @description Validates status (and optionally sub status) transitions for Claim records based on their record type and feature.
* 
* @param recordTypeIdToOldClaimsMap - A map of old versions of the Claim records, keyed by record type ID.
* @param recordTypeIdToNewClaimsMap - A map of new versions of the Claim records, keyed by record type ID.
*/
    @TestVisible
    private void validateClaimStatusTransitions(
        Map<String, List<Claim>> recordTypeIdToOldClaimsMap,
        Map<String, List<Claim>> recordTypeIdToNewClaimsMap
    ) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(recordTypeIdToOldClaimsMap) || INS_Utils.isEmpty(recordTypeIdToNewClaimsMap)) {
            return;
        }
        
        // Loop through each record type ID present in recordTypeIdToNewClaimsMap
        for (String recordTypeId : recordTypeIdToNewClaimsMap.keySet()) {
            
            // Retrieve the feature associated with the record type
            String feature = recordTypeIdToFeatureMap.get(recordTypeId);
            
            // Get the list of old and new versions of the Claim records for this record type
            List<Claim> oldClaimsToValidate = recordTypeIdToOldClaimsMap.get(recordTypeId);
            List<Claim> newClaimsToValidate = recordTypeIdToNewClaimsMap.get(recordTypeId);
            
            // Convert the lists to maps keyed by Claim ID and validate status
            // (and optionally sub status) transitions
            INS_Utils.validateStatusTransitions(
                new Map<Id, Claim>(oldClaimsToValidate),
                new Map<Id, Claim>(newClaimsToValidate),
                'Claim',
                feature
            );
        }
    } // End of validateClaimStatusTransitions method
}