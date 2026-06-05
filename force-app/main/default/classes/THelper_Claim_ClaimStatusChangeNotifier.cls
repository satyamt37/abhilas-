/**===================================================================================================================
* @name: THelper_Claim_ClaimStatusChangeNotifier
* @author: Toluwani Aina-Badejo
* @date: 2nd October 2025
* @description: Class that handles claim creation notifications.
*               Executes after a Claim record is inserted and sends notifications to the appropriate users or queues.
*               Designed to be extensible for additional record types and custom notification rules.
*
* Date  Modified   Modified By            Description of the update
  02 Oct 2025      Toluwani Aina-Badejo   Created
======================================================================================================================*/

public with sharing class THelper_Claim_ClaimStatusChangeNotifier implements TriggerAction.AfterUpdate {
    
    // Initialize constants, static, and instance variables
    public static Integer testBatchSize = 1;
    @TestVisible private static final String FPD_NO_REPLY_EMAIL_ADDRESS = 'fpdnoreply@cat.com';
    private static final String EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String EPP_CLAIM_RECORD_TYPE_ID = INS_Utils.getRecordTypeId('Claim', EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME);
    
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
        
        // Initialize maps to group old and new versions of the Claim records by their record type ID
        Map<String, List<SObject>> recordTypeToClaimsOldMap = new Map<String, List<SObject>>();
        Map<String, List<SObject>> recordTypeToClaimsNewMap = new Map<String, List<SObject>>();
        
        // Populate the maps with Claim records keyed by their record type ID
        INS_Utils.groupClaimsByRecordType(oldMap, newMap, recordTypeToClaimsOldMap, recordTypeToClaimsNewMap);
        
        // Process the Claim records
        processClaims(recordTypeToClaimsOldMap, recordTypeToClaimsNewMap);
    } // End of afterUpdate method
    
    /**
* @description Processes Claim records grouped by record type.
*              For each record type, converts lists of old and new versions
*              of the Claim records into maps and invokes the corresponding
*              notification method.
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
        
        // Loop through each record type ID present in recordTypeIdToNewClaimsMap
        for (String recordTypeId : recordTypeIdToNewClaimsMap.keySet()) {
            
            // Convert the lists of old and new versions of the Claim records to maps keyed by Claim ID
            Map<Id, Claim> oldMap = new Map<Id, Claim>(recordTypeIdToOldClaimsMap.get(recordTypeId));
            Map<Id, Claim> newMap = new Map<Id, Claim>(recordTypeIdToNewClaimsMap.get(recordTypeId));
            
            // Call the appropriate notification method based on the record type
            if (recordTypeId == EPP_CLAIM_RECORD_TYPE_ID) {
                sendEppResubmittedClaimNotifications(oldMap, newMap);
            }
            // Add more conditions here for additional record types as needed
        }
    } // End of processClaims method
    
    /**
* @description Sends email notifications for EPP Claim records resubmitted by a dealer.
* 
* @param oldMap - A map of IDs to the old versions of the Claim records.
* @param newMap - A map of IDs to the new versions of the Claim records.
*/
    @TestVisible
    private void sendEppResubmittedClaimNotifications(Map<Id, Claim> oldMap, Map<Id, Claim> newMap) {
        // Retrieve the cached map of Claim records from the singleton instance
        Map<Id, Claim> cachedMap = THelper_Claim_Queries.getInstance().afterUpdateClaimsMap;
        
        // Exit early if either the newMap or cachedMap is invalid
        if (INS_Utils.isEmpty(newMap) || INS_Utils.isEmpty(cachedMap)) {
            return;
        }
        
        // Initialize a map to hold Claim records that exist in both newMap and cachedMap
        Map<Id, Claim> eligibleClaimsMap = INS_Utils.convertSObjectToClaimMap(INS_Utils.filterMatchingRecords(newMap, cachedMap));
        
        // Initialize a map to hold Claim records that have been resubmitted by a dealer
        Map<Id, Claim> resubmittedByDealerClaimsMap = getResubmittedByDealerClaims(oldMap, eligibleClaimsMap);
        
        // Exit early if no claims are eligible for notification
        // i.e., no matching resubmitted claims were found
        if (INS_Utils.isEmpty(resubmittedByDealerClaimsMap)) {
            return;
        }
        
        // Retrieve the org-wide default application settings
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        
        // Determine if the code is running in a test context
        Boolean isRunningTest = Test.isRunningTest();
        
        // If claim resubmission notifications are not disabled globally, proceed with email notifications
        if (!orgWideSetting?.INS_Disable_Claim_Resubmit_Notification__c == true) {
            
            // Retrieve Email Template
            String resubmittedClaimEmailTemplateDevName = INS_Application_Defaults__mdt.getInstance('INS_EPP_Resub_CLM_Email_Tmpl_Dev_Name')?.INS_Short_Text_Value__c?.trim();
            List<EmailTemplate> emailTemplates = INS_Utils.getEmailTemplatesByDeveloperNames(new List<String>{resubmittedClaimEmailTemplateDevName});
            
            // Retrieve Organisation-Wide Email Address
            List<OrgWideEmailAddress> orgWideEmailAddresses = INS_Utils.getOrgWideEmailAddressesByAddresses(new List<String>{FPD_NO_REPLY_EMAIL_ADDRESS});
            
            // Ensure necessary records exist before proceeding with email sending
            if (!INS_Utils.isEmpty(emailTemplates) && !INS_Utils.isEmpty(orgWideEmailAddresses)) {
                // Retrieve batch size and default to 90 if is invalid
                String batchSizeString = 
                    INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Notif_Email_Batch_Size')?.INS_Short_Text_Value__c?.trim();
                Integer batchSize = INS_Utils.parseEmailBatchSize(batchSizeString, 90);
                
                // Create new instances of ClaimDetails and EmailDetails to prepare data for the email notification job
                INS_ClaimEmailNotificationQueueable.claimDetails claimDetails = new INS_ClaimEmailNotificationQueueable.claimDetails(
                    resubmittedByDealerClaimsMap.values(),
                    INS_ClaimEmailNotificationQueueable.EmailAction.EPP_CLAIM_RESUBMITTED_BY_DEALER
                );
                INS_ClaimEmailNotificationQueueable.emailDetails emailDetails = new INS_ClaimEmailNotificationQueueable.emailDetails(
                    emailTemplates[0],
                    orgWideEmailAddresses[0].Id,
                    null
                );
                
                // Enqueue the INS_ClaimEmailNotificationQueueable job to send email notifications for resubmitted claims
                System.enqueueJob(new INS_ClaimEmailNotificationQueueable(claimDetails, emailDetails, !isRunningTest ? batchSize : testBatchSize));
            }
        }
    } // End of sendEppResubmittedClaimNotifications method
    
    /**
* @description Retrieves Claim records that have been resubmitted by a dealer.
* 
* @param oldMap - A map of IDs to the old versions of the Claim records.
* @param newMap - A map of IDs to the new versions of the Claim records.
* @return Map<Id, Claim> - A map containing Claim records that have been resubmitted by a dealer.
*/
    @TestVisible
    private Map<Id, Claim> getResubmittedByDealerClaims(Map<Id, Claim> oldMap, Map<Id, Claim> newMap) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(oldMap) || INS_Utils.isEmpty(newMap)) {
            return new Map<Id, Claim>();
        }
        
        // Initialize a map to hold Claim records that have been resubmitted by a dealer
        Map<Id, Claim> resubmittedByDealerClaimsMap = new Map<Id, Claim>();
        
        // Loop through each updated Claim record in newMap
        for (Claim claimNew : newMap.values()) {
            // Retrieve the old version of the Claim record using the updated Claim's ID
            Claim claimOld = oldMap.get(claimNew.Id);
            
            // Check if an old version exists, the status has changed, and if the new status is 'Resubmitted by Dealer'
            if (claimOld != null && claimOld.Status != claimNew.Status && claimNew.Status == 'Resubmitted by Dealer') {
                
                // Add the updated Claim to the map
                resubmittedByDealerClaimsMap.put(claimNew.Id, claimNew);
            }
        }
        
        // Return the map of Claims that were resubmitted by the dealer
        return resubmittedByDealerClaimsMap;
    } // End of getResubmittedByDealerClaims method
}