/**=========================================================================================================
* @name: THelper_ConDoc_Queries
* @author: Toluwani Aina-Badejo
* @date: 29th September 2025
* @description: Singleton class to manage and cache queries related to the ContentDocument SObject.
*               Designed to ensure that queries for ContentDocument records (and optionally related records)
*               are executed only once per transaction, with results reused across multiple individual
*               action classes.
*
* Date  Modified   Modified By            Description of the update
  29 Sept 2025     Toluwani Aina-Badejo   Created
============================================================================================================*/

public with sharing class THelper_ConDoc_Queries {
    
    // Singleton instance for this transaction
    private static THelper_ConDoc_Queries instance;
    
    // Map to hold Profile records keyed by their IDs to avoid repeated SOQL execution
    public Map<Id, Profile> cachedProfilesMap { get; private set; }
    
    // Map to hold Content Document Link records before delete, keyed by their related ContentDocumentIds
    public Map<Id, List<ContentDocumentLink>> beforeDeleteContentDocumentLinksMap { get; private set; }
    
    // Private constructor to enforce singleton
    private THelper_ConDoc_Queries() {}
    
    /**
* @description Retrieves the singleton instance of THelper_ConDoc_Queries.
* 
* @return THelper_ConDoc_Queries - THelper_ConDoc_Queries instance.
*/
    public static THelper_ConDoc_Queries getInstance() {
        if (THelper_ConDoc_Queries.instance == null) {
            THelper_ConDoc_Queries.instance = new THelper_ConDoc_Queries();
        }
        return THelper_ConDoc_Queries.instance;
    } // End of getInstance method
    
    /**
* @description Service class responsible for executing queries across different trigger contexts.
*              It retrieves and caches necessary data in a singleton instance to enable reuse
*              within individual trigger action classes. 
*              This approach prevents duplicate SOQL queries, protecting against governor limit violation.

* Usage Notes:
* - Trigger Action classes should treat cached records as read-only.
* - Any updates to ContentDocument records must be done using separate SObject instances
*   or local variables. Do not modify cached records directly.
*/
    public class Service implements TriggerAction.BeforeDelete {
        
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
            
            // Retrieve and cache Profile records for use during deletion logic and prevents multiple queries in the same transaction
            THelper_ConDoc_Queries.getInstance().cachedProfilesMap = 
                THelper_ConDoc_Queries.getInstance().getProfileDetails();
            
            // Cast the list of SObject records to a list of ContentDocument records, then convert them into a map keyed by ContentDocument ID
            Map<Id, ContentDocument> oldMap = new Map<Id, ContentDocument>((List<ContentDocument>) oldList);
            
            // Populate the map by retrieving ContentDocumentLink records associated with the old versions of ContentDocument records
            // Ensures that the queried data is cached for reuse throughout the current transaction, minimizing redundant SOQL queries
            THelper_ConDoc_Queries.getInstance().beforeDeleteContentDocumentLinksMap = 
                THelper_ConDoc_Queries.getInstance().getContentDocumentLinks(oldMap.keySet());
        } // End of beforeDelete method
        
    } // End of Service class
    
    /**
* @description Retrieves ContentDocumentLink records associated with the provided list of Content Document records.
*              Uses SYSTEM_MODE to bypass field-level security and ensure access to required fields,
*              regardless of user-level permissions.
*
* WARNING:
* - Do not remove any fields retrieved in this method without first reviewing
*   all dependent action classes that rely on them.
* - Removing fields without proper checks may impact dependent action classes
*
* @param contentDocumentIds - A set of ContentDocument record IDs to query.
* @return Map<Id, List<ContentDocumentLink>> - A map of ContentDocument IDs to their associated ContentDocumentLink records.
*/
    @TestVisible
    private Map<Id, List<ContentDocumentLink>> getContentDocumentLinks(Set<Id> contentDocumentIds) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(contentDocumentIds)) {
            return new Map<Id, List<ContentDocumentLink>>();
        }
        
        // Initialize the map to hold ContentDocumentLink records grouped by ContentDocumentId
        Map<Id, List<ContentDocumentLink>> conDocMap = new Map<Id, List<ContentDocumentLink>>();
        
        // Query ContentDocumentLink records associated with the specified ContentDocument IDs
        // SYSTEM_MODE is used to ensure access to the ContentDocumentLink SObject and its fields
        // even if the current user lacks permission due to field-level security
        for (ContentDocumentLink cdl : [
            SELECT Id, ContentDocumentId, LinkedEntityId, LinkedEntity.RecordType.DeveloperName
            FROM ContentDocumentLink WHERE ContentDocumentId IN :contentDocumentIds
            WITH SYSTEM_MODE
        ]) {
            // Initialize the list if the ContentDocumentId is not present in the map
            if (!conDocMap.containsKey(cdl.ContentDocumentId)) {
                conDocMap.put(cdl.ContentDocumentId, new List<ContentDocumentLink>());
            }
            
            // Add the ContentDocumentLink record to the corresponding list in the map
            conDocMap.get(cdl.ContentDocumentId).add(cdl);
        }
        
        // Return the populated map of ContentDocumentLink records
        return conDocMap;
    } // End of getContentDocumentLinks method
    
    /**
* @description Retrieves Profile records and caches them to avoid repeated SOQL execution.
*              Uses SYSTEM_MODE to ensure access to Profile fields regardless of user-level permissions.
*
* WARNING:
* - Do not remove any fields retrieved in this method without first reviewing
*   all dependent action classes that rely on them.
* - Removing fields without proper checks may impact dependent action classes
* 
* @return Map<Id, Profile> - A map of Profile records keyed by their IDs.
*/
    @TestVisible
    private Map<Id, Profile> getProfileDetails() {
        // Return the cached Profile map if it has already been populated  to avoid repeated SOQL execution
        if (cachedProfilesMap != null) {
            return cachedProfilesMap;
        }
        
        // Query and return retrieved Profile records keyed by their IDs
        // SYSTEM_MODE is used to ensure access to the Profile object and its fields
        // even if the current user lacks permission due to field-level security
        return new Map<Id, Profile>([
            SELECT Id, Name
            FROM Profile
            WHERE Id = :UserInfo.getProfileId()
            OR Name = 'System Administrator'
            WITH SYSTEM_MODE
        ]);
    } // End of getProfileDetails method
}