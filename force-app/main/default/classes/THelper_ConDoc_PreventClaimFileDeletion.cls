/**===================================================================================================
* @name: THelper_ConDoc_PreventClaimFileDeletion
* @author: Toluwani Aina-Badejo
* @date: 29th September 2025
* @description: Class that enforces business rules to prevent deletion of ContentDocument records
*               linked to Claim records under specific conditions.
*               These conditions may include certain Claim record types or other validation criteria.
*
* Date  Modified   Modified By            Description of the update
  29 Sept 2025     Toluwani Aina-Badejo   Created
======================================================================================================*/

public with sharing class THelper_ConDoc_PreventClaimFileDeletion implements TriggerAction.BeforeDelete {
    
    // Initialize constants, static, and instance variables
    @TestVisible private static Boolean shouldThrowDeletionError = false;
    private static Set<String> restrictedClaimRecordTypeDeveloperNames = new Set<String>();
    
    // Static initializer block to initialize or populate static variables when the class is first loaded
    // This block can be used to set default values, retrieve configurations, or perform any necessary setup
    static {
        // Retrieve the CE Claim record type developer name from custom metadata
        String ceClaimRecordTypeDeveloperName = 
            INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
        
        // Add the developer name to the restricted set if it's not blank
        if (String.isNotBlank(ceClaimRecordTypeDeveloperName)) {
            restrictedClaimRecordTypeDeveloperNames.add(ceClaimRecordTypeDeveloperName);
        }
    }
    
    /**
* @description Executes logic prior to the deletion of SObject records.
* 
* @param oldList - List of SObject records that are being deleted (Trigger.old).
*/
    public void beforeDelete(List<SObject> oldList) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(oldList)) {
            return; // Exit early if there are no content documents to process
        }
        
        // Cast the list of SObject records to a list of ContentDocument records, then convert it into a Map keyed by ContentDocument ID
        Map<Id, ContentDocument> oldMap = new Map<Id, ContentDocument>((List<ContentDocument>) oldList);
        
        // Convert the list to a map keyed by ContentDocument IDs and validate deletion rules
        preventDeletionForClaimRecordTypes(oldMap);
    } // End of beforeDelete method
    
    /**
* @description Prevents the deletion of files (ContentDocuments) linked to restricted Claim record types.
* 
* @param contentDocumentsMap - A map of ContentDocument IDs to ContentDocument records that are being deleted.
*/
    @TestVisible
    private void preventDeletionForClaimRecordTypes(Map<Id, ContentDocument> contentDocumentsMap) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(contentDocumentsMap)) {
            return; // Exit early if there are no content documents to process
        }
        
        // Get current user context details
        Id userId = UserInfo.getUserId();
        Id profileId = UserInfo.getProfileId();
        
        // Retrieve the cached map of Profile records from the singleton instance
        Map<Id, Profile> profiles = THelper_ConDoc_Queries.getInstance().cachedProfilesMap;
        
        // Get the Profile record for the current user's profile ID
        Profile currentUserProfile = profiles.get(profileId);
        
        // Retrieve the org-wide default, user-specific and profile-specific application settings
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        INS_Application_Settings__c userSettings = INS_Application_Settings__c.getInstance(userId);
        INS_Application_Settings__c profileSettings = INS_Application_Settings__c.getInstance(profileId);
        
        // Block file deletion if user is not an admin and deletion is restricted, or if the code is executing in a test context and forced error throwing is enabled
        Boolean isAdmin = currentUserProfile != null && currentUserProfile.Name == 'System Administrator';
        Boolean isDeletionAllowed = (orgWideSetting?.INS_Disable_Prevent_File_Deletion__c ?? false)
            || (userSettings?.INS_Disable_Prevent_File_Deletion__c ?? false)
            || (profileSettings?.INS_Disable_Prevent_File_Deletion__c ?? false);
        
        if ((!isAdmin && !isDeletionAllowed) || (Test.isRunningTest() && shouldThrowDeletionError)) {
            
            // Retrieve the cached map of ContentDocumentLink records from the singleton instance
            Map<Id, List<ContentDocumentLink>> conDocLinkMap = THelper_ConDoc_Queries.getInstance().beforeDeleteContentDocumentLinksMap;
            
            // Validate and block deletion of restricted claim documents
            validateClaimLinkedDocuments(conDocLinkMap, contentDocumentsMap);
        }
    } // End of preventDeletionForClaimRecordTypes method
    
    /**
* @description Validates ContentDocumentLink records and prevents deletion of files linked to restricted Claim record types.
*
* @param conDocLinksMap - A map of ContentDocument IDs to their associated ContentDocumentLink records.
* @param contentDocumentsMap - A map of ContentDocument IDs to ContentDocument records that are being deleted.
*/
    @TestVisible
    private void validateClaimLinkedDocuments(Map<Id, List<ContentDocumentLink>> conDocLinksMap, Map<Id, ContentDocument> contentDocumentsMap) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(contentDocumentsMap)) {
            return;
        }
        
        // Get the SObjectType for the Claim SObject
        SObjectType claimType = Claim.getSObjectType();
        
        // Loop through each ContentDocument ID in the map of documents being deleted
        for (Id docId : contentDocumentsMap.keySet()) {
            // Loop through each ContentDocumentLink associated with the current document
            for (ContentDocumentLink cdl : conDocLinksMap.get(docId)) {
                
                // Check if the linked entity is a Claim record and if its record type is one of the restricted types
                if (cdl.LinkedEntityId.getSObjectType() == claimType
                    && restrictedClaimRecordTypeDeveloperNames.contains(cdl.LinkedEntity.RecordType.DeveloperName)) {
                        
                        // Create a new ContentDocument instance with the current ID
                        // and add an error to the ContentDocument record to prevent deletion, then exit the inner loop
                        ContentDocument docRecord = contentDocumentsMap.get(docId);
                        docRecord.addError(System.Label.INS_CE_Prevent_File_Deletion_Error_Message);
                        break;
                    }
            }
        }
    } // End of validateClaimLinkedDocuments method
}