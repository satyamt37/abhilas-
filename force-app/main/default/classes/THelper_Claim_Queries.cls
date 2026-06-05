/**=========================================================================================================
* @name: THelper_Claim_Queries
* @author: Toluwani Aina-Badejo
* @date: 30th September 2025
* @description: Singleton class to manage and cache queries related to the Claim SObject.
*               Designed to ensure that queries for Claim records (and optionally related records)
*               are executed only once per transaction, with results reused across multiple individual
*               action classes.
*
* Date  Modified   Modified By            Description of the update
  30 Sept 2025     Toluwani Aina-Badejo   Created
============================================================================================================*/

public with sharing class THelper_Claim_Queries {
    
    // Singleton instance for this transaction
    private static THelper_Claim_Queries instance;
    
    // Map to hold Profile records keyed by their IDs to avoid repeated SOQL execution
    public Map<Id, Profile> cachedProfilesMap { get; private set; }
    
    // Map to hold Claim records after insert, keyed by record ID
    public Map<Id, Claim> afterInsertClaimsMap { get; private set; }
    
    // Map to hold Claim records after update, keyed by record ID
    public Map<Id, Claim> afterUpdateClaimsMap { get; private set; }
    
    // Private constructor to enforce singleton
    private THelper_Claim_Queries() {}
    
    /**
* @description Retrieves the singleton instance of THelper_Claim_Queries.
* 
* @return THelper_Claim_Queries - THelper_Claim_Queries instance.
*/
    public static THelper_Claim_Queries getInstance() {
        if (THelper_Claim_Queries.instance == null) {
            THelper_Claim_Queries.instance = new THelper_Claim_Queries();
        }
        return THelper_Claim_Queries.instance;
    } // End of getInstance method
    
    /**
* @description Service class responsible for executing queries across different trigger contexts.
*              It retrieves and caches necessary data in a singleton instance to enable reuse
*              within individual trigger action classes.
*              This approach prevents duplicate SOQL queries, protecting against governor limit violation.

* Usage Notes:
* - Trigger Action classes should treat cached records as read-only.
* - Any updates to Claim records must be done using separate SObject instances
*   or local variables. Do not modify cached records directly.
*/
    public class Service implements TriggerAction.BeforeUpdate, TriggerAction.AfterInsert, TriggerAction.AfterUpdate {
        
        /**
* @description Executes logic prior to the update of SObject records.
* 
* @param newList - List of the new version of the SObject records after update (Trigger.new).
* @param oldList - List of the old version of the SObject records before update (Trigger.old).
*/
        public void beforeUpdate(List<SObject> newList, List<SObject> oldList) {
            // Validate input parameters and return early if invalid
            if (INS_Utils.isEmpty(newList) || INS_Utils.isEmpty(oldList)) {
                return; // Exit early if there are no claims to process
            }
            
            // Retrieve and cache Profile records for use during deletion logic and prevents multiple queries in the same transaction
            THelper_Claim_Queries.getInstance().cachedProfilesMap = 
                THelper_Claim_Queries.getInstance().getProfileDetails();
        } // End of beforeUpdate method
        
        /**
* @description Executes logic after the insertion of SObject records.
* 
* @param newList - List of SObject records that have been inserted (Trigger.new).
*/
        public void afterInsert(List<SObject> newList) {
            // Validate input parameters and return early if invalid
            if (INS_Utils.isEmpty(newList)) {
                return; // Exit early if there are no claims to process
            }
            
            // Cast the list of SObject records to a list of Claim records, then convert it into a map keyed by Claim ID
            Map<Id, Claim> newMap = new Map<Id, Claim>((List<Claim>) newList);
            
            // Populate the map by retrieving the newly inserted Claim records
            // Ensures that the queried data is cached for reuse throughout the current transaction, minimizing redundant SOQL queries
            THelper_Claim_Queries.getInstance().afterInsertClaimsMap = 
                THelper_Claim_Queries.getInstance().getClaims(newMap.keySet());
        } // End of afterInsert method
        
        /**
* @description Executes logic after the update of SObject records.
* 
* @param newList - List of the new version of the SObject records after update (Trigger.new).
* @param oldList - List of the old version of the SObject records before update (Trigger.old).
*/
        public void afterUpdate(List<SObject> newList, List<SObject> oldList) {
            // Validate input parameters and return early if invalid
            if (INS_Utils.isEmpty(newList) || INS_Utils.isEmpty(oldList)) {
                return; // Exit early if there are no claims to process
            }
            
            // Cast the lists of SObject records to lists of Claim records, then convert them into Maps keyed by Claim ID
            Map<Id, Claim> oldMap = new Map<Id, Claim>((List<Claim>) oldList);
            Map<Id, Claim> newMap = new Map<Id, Claim>((List<Claim>) newList);
            
            // Populate the map by retrieving the updated Claim records
            // Ensures that the queried data is cached for reuse throughout the current transaction, minimizing redundant SOQL queries
            THelper_Claim_Queries.getInstance().afterUpdateClaimsMap = 
                THelper_Claim_Queries.getInstance().getClaims(newMap.keySet());
        } // End of afterUpdate method
        
    } // End of Service class
    
    /**
* @description Retrieves Claim records based on the provided set of Claim IDs.
*              Uses SYSTEM_MODE to bypass field-level security and ensure access to required fields,
*              regardless of user-level permissions.
*
* WARNING:
* - Do not remove any fields retrieved in this method without first reviewing
*   all dependent action classes that rely on them.
* - Removing fields without proper checks may impact dependent action classes
*
* @param claimIds - A set of Claim record IDs to query.
* @return Map<Id, Claim> - A map of Claim records keyed by their ID.
*/
    @TestVisible
    private Map<Id, Claim> getClaims(Set<Id> claimIds) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(claimIds)) {
            return new Map<Id, Claim>();
        }
        
        // Query the Claim SObject using the specified Claim IDs and return the retrieved Claim records
        // SYSTEM_MODE is used to ensure access to the Claim SObject and its fields
        // even if the current user lacks permission due to field-level security
        return new Map<Id, Claim>([
            SELECT Id, Name, Status, INS_Dealer_Claim__c,
            INS_Dealer_Code__c, OwnerId, Owner.ProfileId,
            INS_Sub_Status__c, RecordTypeId, RecordType.DeveloperName
            FROM Claim
            WHERE Id IN :claimIds
            WITH SYSTEM_MODE
            ORDER BY OwnerId
        ]);
    } // End of getClaims method
    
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