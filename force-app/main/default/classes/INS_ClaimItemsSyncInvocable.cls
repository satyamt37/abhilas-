/**========================================================================================================
* @name: INS_ClaimItemsSyncInvocable
* @author: Toluwani Aina-Badejo
* @date: 28th October 2025
* @description: Class provides an invocable Apex method to sync Claim Items
*               and Claim Coverages based on selected and deselected Insurance Policy Assets, and feature.
*
* Date  Modified   Modified By            Description of the update
  28 Oct 2025      Toluwani Aina-Badejo   Created
===========================================================================================================*/

public with sharing class INS_ClaimItemsSyncInvocable {
    
    // Initialize constants, static, and instance variables
    private static final String PD_CLAIM_ITEM_RECORD_TYPE_DEVELOPER_NAME = 
        (INS_Application_Defaults__mdt.getInstance('INS_PD_CLM_Item_RT_Dev_Name')?.INS_Short_Text_Value__c?.trim() ?? 'PD_Claim');
    private static final String PD_CLAIM_COVERAGE_RECORD_TYPE_DEVELOPER_NAME = 
        (INS_Application_Defaults__mdt.getInstance('INS_PD_CLM_Cov_RT_Dev_Name')?.INS_Short_Text_Value__c?.trim() ?? 'PD_Claim');
    @TestVisible private static final String PD_CLAIMS_FEATURE = 
        (INS_Application_Defaults__mdt.getInstance('INS_PD_Claims_Feature')?.INS_Short_Text_Value__c?.trim() ?? 'CE Claims');
    
    // Map linking features to their corresponding Claim Item record type developer names
    private static  final Map<String, String> FEATURE_TO_ITEM_RT_DEV_MAP = new Map<String, String>{
        PD_CLAIMS_FEATURE => PD_CLAIM_ITEM_RECORD_TYPE_DEVELOPER_NAME
        // Add new mappings here without changing logic
    };
    
    // Map linking features to their corresponding Claim Coverage record type developer names
    private static  final Map<String, String> FEATURE_TO_COV_RT_DEV_MAP = new Map<String, String>{
        PD_CLAIMS_FEATURE => PD_CLAIM_COVERAGE_RECORD_TYPE_DEVELOPER_NAME
        // Add new mappings here without changing logic
    };
    
    /**
* @description Syncs Claim Items and Coverages for a given Claim based on the selected and deselected Insurance Policy Asset IDs, and feature.
*              Creates new Claim Items for newly selected assets, and deletes obsolete Claim Items and their associated Claim Coverages.
* 
* @param inputs - A list of InputParameters instances containing the Claim ID, selected and deselected Insurance Policy Asset IDs, and feature.
* @throws IllegalArgumentException - Throws an exception if any of the required parameters are missing or invalid.
*/
    @InvocableMethod(
        label='Sync Claim Items and Coverages'
        description='Creates Claim Items from Selected Policy Asset IDs if applicable, and deletes obsolete records.'
        category='ClaimsManagement'
    )
    public static void syncClaimItemsAndCoverages(List<InputParameters> inputs) {
        // Validate to ensure the input list is not null or empty
        if (INS_Utils.isEmpty(inputs)) {
            throw new IllegalArgumentException('Invalid input parameter details. Please supply all the required details.');
        }
        
        // Initialize sets to store all valid Claim IDs, selected and deselected Insurance Policy Asset IDs
        Set<Id> claimIds = new Set<Id>();
        Set<Id> selectedPolicyAssetIds = new Set<Id>();
        Set<Id> deselectedPolicyAssetIds = new Set<Id>();
        
        // Extract valid Claim IDs, selected and deselected Insurance Policy Asset IDs from inputs and populate the provided sets
        extractClaimAndAssetIds(inputs, claimIds, selectedPolicyAssetIds, deselectedPolicyAssetIds);
        
        // Retrieve existing Claim Item records grouped by Claim ID and Insurance Policy Asset ID
        Map<Id, Map<Id, List<ClaimItem>>> claimItemsByClaimAndAssetMap = retrieveExistingClaimItems(claimIds);
        
        // Retrieves Insurance Policy Assets and their related coverages
        Map<Id, InsurancePolicyAsset> assetsWithCoveragesMap = retrieveAssetsAndCoverages(selectedPolicyAssetIds);
        
        // Exit early if claimItemsByClaimAndAssetMap is empty
        if (INS_Utils.isEmpty(claimItemsByClaimAndAssetMap)) {
            return;
        }
        
        // Process inputs to sync Claim Items and Claim Coverages
        processInputs(inputs, claimItemsByClaimAndAssetMap, assetsWithCoveragesMap);
    } // End of syncClaimItemsAndCoverages method
    
    /**
* @description Collects and stores valid Claim IDs and Insurance Policy Asset IDs from the provided inputs.
*
* @param inputs - A list of InputParameters instances containing the Claim ID, selected and deselected Insurance Policy Asset IDs, and feature.
* @param claimIds - A set to store valid Claim IDs.
* @param selectedPolicyAssetIds - A set to store valid selected Insurance Policy Asset IDs.
* @param deselectedPolicyAssetIds - A set to store valid deselected Insurance Policy Asset IDs.
*/  
    @TestVisible
    private static void extractClaimAndAssetIds(
        List<InputParameters> inputs,
        Set<Id> claimIds,
        Set<Id> selectedPolicyAssetIds,
        Set<Id> deselectedPolicyAssetIds
    ) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(inputs)
            || claimIds == null
            || selectedPolicyAssetIds == null
            || deselectedPolicyAssetIds == null
           ) {
               return;
           }
        
        // Loop through the inputs list to collect relevant data
        for (InputParameters inputParam : inputs) {
            
            // Skip processing if the input is invalid, missing a claim ID
            if (inputParam == null || inputParam.claimRecord?.Id == null) {
                continue;
            }
            
            // Populate the sets with valid Claim IDs, selected and deselected Insurance Policy Asset IDs from the input
            claimIds.add(inputParam.claimRecord.Id);
            selectedPolicyAssetIds.addAll(inputParam.selectedPolicyAssetIds ?? new List<Id>());
            deselectedPolicyAssetIds.addAll(inputParam.deselectedPolicyAssetIds ?? new List<Id>());
        }
    } // End of extractClaimAndAssetIds method
    
    /**
* @description Retrieves existing Claim Items grouped by Claim ID and Insurance Policy Asset ID.
*
* @param claimIds - A set of Claim record IDs to retrieve associated Claim Items for.
* @return Map<Id, Map<Id, List<ClaimItem>>> - A nested map of Claim Items grouped by Claim ID and Insurance Policy Asset ID.
*/  
    @TestVisible
    private static Map<Id, Map<Id, List<ClaimItem>>> retrieveExistingClaimItems(Set<Id> claimIds) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(claimIds)) {
            return new Map<Id, Map<Id, List<ClaimItem>>>();
        }
        
        // Initialize the outer map with empty inner maps for all Claim IDs (to handle Claims that have no related Claim Items)
        Map<Id, Map<Id, List<ClaimItem>>> claimItemsByClaimAndAssetMap = new Map<Id, Map<Id, List<ClaimItem>>>();
        for (Id claimId : claimIds) {
            claimItemsByClaimAndAssetMap.put(claimId, new Map<Id, List<ClaimItem>>());
        }
        
        // Query Claim Items with related Claim Coverages for the given Claim IDs
        for (ClaimItem claimItemRecord : [
            SELECT Id, Name, ClaimId, InsurancePolicyAssetId,
            (SELECT Id FROM ClaimCoverages)
            FROM ClaimItem
            WHERE ClaimId IN :claimIds
            AND InsurancePolicyAssetId != null
            WITH USER_MODE
        ]) {
            // Extract linked Claim ID and Insurance Policy Asset ID
            Id claimId = claimItemRecord.ClaimId;
            Id assetId = claimItemRecord.InsurancePolicyAssetId;
            
            // Initialize the list if the Insurance Policy Asset ID is not present in the map
            Map<Id, List<ClaimItem>> assetToItemsMap = claimItemsByClaimAndAssetMap.get(claimId);
            if (!assetToItemsMap.containsKey(assetId)) {
                assetToItemsMap.put(assetId, new List<ClaimItem>());
            }
            
            // Add the Claim Item to the corresponding list
            assetToItemsMap.get(assetId).add(claimItemRecord);
        }
        
        // Return the populated map of Claim Items grouped by Claim ID and Insurance Policy Asset ID
        return claimItemsByClaimAndAssetMap;
    } // End of retrieveExistingClaimItems method
    
    /**
* @description Retrieves Insurance Policy Assets for the provided Asset IDs.
*
* @param policyAssetIds - A set containing the IDs of InsurancePolicyAsset records to retrieve.
* @return Map<Id, InsurancePolicyAsset> - A map of InsurancePolicyAsset records keyed by their IDs.
*/  
    @TestVisible
    private static Map<Id, InsurancePolicyAsset> retrieveAssetsAndCoverages(Set<Id> policyAssetIds) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(policyAssetIds)) {
            return new Map<Id, InsurancePolicyAsset>();
        }
        
        // Query and return InsurancePolicyAsset records
        return new Map<Id, InsurancePolicyAsset>([
            SELECT Id, AssetName
            FROM InsurancePolicyAsset
            WHERE Id IN :policyAssetIds
            WITH USER_MODE
        ]);
    } // End of retrieveInsurancePolicyAssets method
    
    /**
* @description Processes inputs to sync Claim Items and Claim Coverages.
*              Identifies new Claim Items to create, Claim Items to delete, and their associated coverages.
*
* @param inputs - A list of InputParameters instances containing the Claim ID, selected and deselected Insurance Policy Asset IDs, and feature.
* @param claimItemsByClaimAndAssetMap - A nested map of Claim Items grouped by Claim ID and Insurance Policy Asset ID.
* @param assetsWithCoveragesMap - A map of InsurancePolicyAsset records keyed by their IDs.
*/  
    @TestVisible
    private static void processInputs(
        List<InputParameters> inputs,
        Map<Id, Map<Id, List<ClaimItem>>> claimItemsByClaimAndAssetMap,
        Map<Id, InsurancePolicyAsset> assetsWithCoveragesMap
    ) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(inputs) || claimItemsByClaimAndAssetMap  == null || assetsWithCoveragesMap == null) {
            return;
        }
        
        // Initialize lists to hold ClaimItem and ClaimCoverage records for insertion and deletion
        List<ClaimItem> claimItemsToInsert = new List<ClaimItem>();
        List<ClaimItem> claimItemsToDelete = new List<ClaimItem>();
        List<ClaimCoverage> claimCoveragesToDelete = new List<ClaimCoverage>();
        
        // Initialize a map to associate each claim ID with its corresponding feature
        Map<Id, String> claimIdToFeatureMap = new Map<Id, String>();
        
        // Initialize a map to store Claim records keyed by their respective IDs
        Map<Id, Claim> claimMap = new Map<Id, Claim>();
        
        // Loop through each input in the list to process relevant data
        for (InputParameters inputParam : inputs) {
            // Skip processing if the input is invalid, or the Claim ID is not found in claimItemsByClaimAndAssetMap
            if (inputParam == null || !claimItemsByClaimAndAssetMap.containsKey(inputParam.claimRecord?.Id)) {
                continue;
            }
            
            // Extract the Claim ID, selected and deselected Insurance Policy Asset IDs, and feature from the current input
            Id claimId = inputParam.claimRecord.Id;
            List<Id> selectedPolicyAssetIds = inputParam.selectedPolicyAssetIds ?? new List<Id>();
            List<Id> deselectedPolicyAssetIds = inputParam.deselectedPolicyAssetIds ?? new List<Id>();
            String feature = inputParam.feature?.trim();
            
            // Store the feature associated with the current Claim ID
            claimIdToFeatureMap.put(claimId, feature);
            
            // Store the Claim record associated with the current Claim ID
            claimMap.put(claimId, inputParam.claimRecord);
            
            // Retrieve the corresponding Insurance Policy Asset
            Map<Id, List<ClaimItem>> assetToItemsMap = claimItemsByClaimAndAssetMap.get(claimId);
            
            // Obtain selected Insurance Policy Asset IDs that are yet to be linked to the Claim
            Set<Id> unlinkedPolicyAssetIds = new Set<Id>(selectedPolicyAssetIds);
            unlinkedPolicyAssetIds.removeAll(assetToItemsMap.keySet());
            
            // Generate new ClaimItem records for selected Insurance Policy Assets that are not yet linked to the Claim
            generateNewClaimItemsForMissingAssets(
                generateDefaultClaimItem(ClaimId, feature),
                unlinkedPolicyAssetIds,
                assetsWithCoveragesMap,
                claimItemsToInsert
            );
            
            // Retain only deselected Policy Asset IDs from the map to identify records for deletion
            assetToItemsMap.keySet().retainAll(deselectedPolicyAssetIds);
            
            // Prepare Claim Items and associated Coverages for deletion based on remaining Insurance Policy Assets in the map
            prepareItemsAndCoveragesForDeletion(
                assetToItemsMap,
                claimItemsToDelete,
                claimCoveragesToDelete
            );
        }
        
        // Insert new ClaimItem records
        createClaimItems(claimItemsToInsert);
        
        // Delete obsolete ClaimItem and their associated ClaimCoverage records
        deleteItemsAndCoverages(claimItemsToDelete, claimCoveragesToDelete);
    } // End of processInputs method
    
    /**
* @description Creates a default ClaimItem record.
*
* @param claimId - The ID of the Claim to associate the new items with.
* @param feature - The feature used to determine the appropriate record type.
* @return ClaimItem - A new ClaimItem instance with default values.
*/  
    private static ClaimItem generateDefaultClaimItem(Id claimId, String feature) {
        // Create a new ClaimItem instance and associate it with the provided Claim ID
        ClaimItem defaultClaimItem = new ClaimItem (ClaimId = claimId);
        
        // Retrieve the record type ID for ClaimItem SObject using the developer name mapped in FEATURE_TO_ITEM_RT_DEV_MAP
        Id claimItemRecordTypeId = INS_Utils.getRecordTypeId('ClaimItem', FEATURE_TO_ITEM_RT_DEV_MAP.get(feature));
        
        // If the record type ID is valid, assign it to the ClaimItem record
        if (claimItemRecordTypeId != null) {
            defaultClaimItem.RecordTypeId = claimItemRecordTypeId;
        }
        
        // Return the newly created ClaimItem with default values
        return defaultClaimItem;
    } // End of generateDefaultClaimItem method
    
    /**
* @description Generates new Claim Item records for selected Insurance Policy Assets to insert.
* 
* @param defaultClaimItem - A template ClaimItem record with default values set, used to generate new Claim Items.
* @param unlinkedPolicyAssetIds - A set containing Insurance Policy Asset IDs that require new Claim Items to be created.
* @param assetsWithCoveragesMap - A map of InsurancePolicyAsset records keyed by their IDs.
* @param claimItemsToInsert - A list to store newly created ClaimItem records.
*/
    @TestVisible
    private static void generateNewClaimItemsForMissingAssets(
        ClaimItem defaultClaimItem,
        Set<Id> unlinkedPolicyAssetIds,
        Map<Id, InsurancePolicyAsset> assetsWithCoveragesMap,
        List<ClaimItem> claimItemsToInsert
    ) {
        // Validate input parameters and return early if invalid
        if (defaultClaimItem == null
            || unlinkedPolicyAssetIds == null
            || assetsWithCoveragesMap == null
            || claimItemsToInsert == null
           ) {
               return;
           }
        
        // Loop through each selected Insurance Policy Asset to generate a new Claim Item
        for (Id assetId : unlinkedPolicyAssetIds) {
            // Retrieve the corresponding Insurance Policy Asset
            InsurancePolicyAsset policyAsset = assetsWithCoveragesMap.get(assetId);
            
            // Skip if Insurance Policy Asset data is not available
            if (policyAsset == null) {
                continue;
            }
            
            // Populate additional required fields on the Claim Item
            ClaimItem newClaimItem = defaultClaimItem.clone(false, false, false, false);
            newClaimItem.Name = policyAsset.AssetName;
            newClaimItem.InsurancePolicyAssetId = policyAsset.Id;
            
            // Add the new Claim Item to the list for insertion
            claimItemsToInsert.add(newClaimItem);
        }
    } // End of generateNewClaimItemsForMissingAssets method
    
    /**
* @description Prepares Claim Items and their associated Claim Coverages for deletion.
* 
* @param assetsToDeleteMap - A map of Insurance Policy Asset IDs to lists of associated ClaimItem records.
* @param claimItemsToDelete - A list to store ClaimItem records for deletion.
* @param claimCoveragesToDelete - A list to store ClaimCoverage records for deletion.
*/
    @TestVisible
    private static void prepareItemsAndCoveragesForDeletion(
        Map<Id, List<ClaimItem>> assetsToDeleteMap,
        List<ClaimItem> claimItemsToDelete,
        List<ClaimCoverage> claimCoveragesToDelete
    ) {
        // Validate input parameters and return early if invalid
        if (assetsToDeleteMap == null
            || claimItemsToDelete == null
            || claimCoveragesToDelete == null
           ) {
               return;
           }
        
        // Loop through each list of Claim Items grouped by Insurance Policy Asset ID
        for (List<ClaimItem> claimItems : assetsToDeleteMap.values()) {
            // Add all Claim Items to the list for deletion
            claimItemsToDelete.addAll(claimItems);
            
            // For each Claim Item, add its associated Claim Coverages for deletion
            for (ClaimItem claimItemRecord : claimItems) {
                // Add all related Claim Coverages to the list for deletion
                claimCoveragesToDelete.addAll(claimItemRecord.ClaimCoverages);
            }
        }
    } // End of prepareItemsAndCoveragesForDeletion method
    
    /**
* @description Inserts ClaimItem records.
* 
* @param claimItemsToInsert - A list of ClaimItem records to be inserted.
*/
    @TestVisible
    private static void createClaimItems(List<ClaimItem> claimItemsToInsert) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(claimItemsToInsert)) {
            return;
        }
        
        // Insert new ClaimItem records
        Database.insert(claimItemsToInsert, AccessLevel.USER_MODE);
    } // End of createClaimItems method
    
    /**
* @description Deletes ClaimItem records along with their associated ClaimCoverage records.
* 
* @param claimItemsToDelete - A list of ClaimItem records to be deleted.
* @param claimCoveragesToDelete - A list of ClaimCoverage records to be deleted.
*/
    private static void deleteItemsAndCoverages(List<ClaimItem> claimItemsToDelete, List<ClaimCoverage> claimCoveragesToDelete) {
        // Check if there are any ClaimItem records to delete
        // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions
        if (!INS_Utils.isEmpty(claimItemsToDelete)) {
            Database.delete(claimItemsToDelete, AccessLevel.SYSTEM_MODE);
        }
        
        // Check if there are any ClaimCoverage records to delete
        // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions
        if (!INS_Utils.isEmpty(claimCoveragesToDelete)) {
            Database.delete(claimCoveragesToDelete, AccessLevel.SYSTEM_MODE);
        }
    } // End of deleteItemsAndCoverages method
    
    /**
* @description Wrapper class to define the input parameters required to sync Claim Items
*              (and related coverages) for a Claim based on the selected and deselected Policy Asset IDs.
*/
    public class InputParameters {
        
        // Invocable variable to store the Claim to which Claim Items will be associated
        @InvocableVariable(
            label='Claim'
            description='The Claim record to associate the Claim Items with.'
            required=true
        )
        public Claim claimRecord;
        
        // Invocable variable to store the list of Insurance Policy Asset IDs selected by the user
        // These Assets will be used to create Claim Items for the Claim
        @InvocableVariable(
            label='Selected Policy Asset IDs'
            description='List of selected Insurance Policy Asset IDs to use for creating Claim Items.'
        )
        public List<Id> selectedPolicyAssetIds;
        
        // Invocable variable to store the list of Insurance Policy Asset IDs deselected by the user
        // These Assets will be used to identify and delete obsolete Claim Items along with their associated Claim Coverages
        @InvocableVariable(
            label='Deselected Policy Asset IDs'
            description='List of deselected Insurance Policy Asset IDs to use for identifying and deleting obsolete Claim Items and Coverages.'
        )
        public List<Id> deselectedPolicyAssetIds = new List<Id>();
        
        // Invocable variable to store the feature used to derive Claim Item and Claim Coverage record types
        @InvocableVariable(
            label='Feature'
            description='Feature used to derive Claim Item and Claim Coverage record types.'
            required=true
        )
        public String feature;
        
        /**
* @description Default constructor to initialize the lists.
*/
        public InputParameters() {
            this.selectedPolicyAssetIds = new List<Id>();
            this.deselectedPolicyAssetIds = new List<Id>();
        }
    } // End of InputParameters class
}