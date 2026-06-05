/**===================================================================================================================
* @name: THelper_Claim_ClaimCreationNotifier
* @author: Toluwani Aina-Badejo
* @date: 2nd October 2025
* @description: Class that handles claim creation notifications.
*               Executes after a Claim record is inserted and sends notifications to the appropriate users or queues.
*               Designed to be extensible for additional record types and custom notification rules.
*
* Date  Modified   Modified By            Description of the update
  02 Oct 2025      Toluwani Aina-Badejo   Created
======================================================================================================================*/

public with sharing class THelper_Claim_ClaimCreationNotifier implements TriggerAction.AfterInsert {
    
    // Initialize constants, static, and instance variables
    public static Integer testBatchSize = 1;
    @TestVisible private static final String FPD_NO_REPLY_EMAIL_ADDRESS = 'fpdnoreply@cat.com';
    private static final String EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String EPP_CLAIM_RECORD_TYPE_ID = INS_Utils.getRecordTypeId('Claim', EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME);
    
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
        
        // Cast the list of SObject records to a list of Claim records, then convert it into a Map keyed by Claim ID
        Map<Id, Claim> newMap = new Map<Id, Claim>((List<Claim>) newList);
        
        // Initialize a map to group new versions of the Claim records by their record type ID
        Map<String, List<SObject>> recordTypeToClaimsNewMap = new Map<String, List<SObject>>();
        
        // Populate the maps with Claim records keyed by their record type ID
        INS_Utils.groupClaimsByRecordType(null, newMap, null, recordTypeToClaimsNewMap);
        
        // Process the Claim records
        processClaims(recordTypeToClaimsNewMap);
    } // End of afterInsert method
    
    /**
* @description Processes Claim records grouped by record type.
*              For each record type, converts the list of new versions
*              of the Claim records into a map and invokes the corresponding
*              notification method.
*
* @param recordTypeIdToNewClaimsMap - A map of new versions of the Claim records, keyed by record type ID.
*/
    @TestVisible
    private void processClaims(Map<String, List<Claim>> recordTypeIdToNewClaimsMap) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(recordTypeIdToNewClaimsMap)) {
            return;
        }
        
        // Loop through each record type ID present in recordTypeIdToNewClaimsMap
        for (String recordTypeId : recordTypeIdToNewClaimsMap.keySet()) {
            
            // Convert the list of new versions of the Claim records to a map keyed by Claim ID
            Map<Id, Claim> newMap = new Map<Id, Claim>(recordTypeIdToNewClaimsMap.get(recordTypeId));
            
            // Call the appropriate notification method based on the record type
            if (recordTypeId == EPP_CLAIM_RECORD_TYPE_ID) {
                sendEppClaimCreationNotifications(newMap);
            }
            // Add more conditions here for additional record types as needed
        }
    } // End of processClaims method
    
    /**
* @description Sends email notifications for newly created EPP Claim records.
*
* @param newMap - A map of IDs to the new versions of the EPP Claim records.
*/
    @TestVisible
    private void sendEppClaimCreationNotifications(Map<Id, Claim> newMap) {
        // Retrieve the cached map of Claim records from the singleton instance
        Map<Id, Claim> cachedMap = THelper_Claim_Queries.getInstance().afterInsertClaimsMap;
        
        // Exit early if either the newMap or cachedMap is invalid
        if (INS_Utils.isEmpty(newMap) || INS_Utils.isEmpty(cachedMap)) {
            return;
        }
        
        // Initialize a map to hold Claim records eligible for notification,
        // i.e., those present in both newMap and cachedMap
        Map<Id, Claim> eligibleClaimsMap = INS_Utils.convertSObjectToClaimMap(INS_Utils.filterMatchingRecords(newMap, cachedMap));
        
        // Exit early if no claims are eligible for notification
        // i.e., no matching claims were found
        if (INS_Utils.isEmpty(eligibleClaimsMap)) {
            return;
        }
        
        // Retrieve the org-wide default application settings
        INS_Application_Settings__c orgWideSetting = INS_Application_Settings__c.getOrgDefaults();
        
        // Determine if the code is running in a test context
        Boolean isRunningTest = Test.isRunningTest();
        
        // If claim creation notifications are not disabled globally, proceed with email notifications
        if (!orgWideSetting?.INS_Disable_Claim_Creation_Notification__c == true) {
            
            // Retrieve Email Template
            String claimCreatedEmailTemplateDevName = 
                INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Created_Email_Tmpl_Dev_Name')?.INS_Short_Text_Value__c?.trim();
            List<EmailTemplate> emailTemplates = INS_Utils.getEmailTemplatesByDeveloperNames(new List<String>{claimCreatedEmailTemplateDevName});
            
            // Retrieve Organisation-Wide Email Address
            List<OrgWideEmailAddress> orgWideEmailAddresses = INS_Utils.getOrgWideEmailAddressesByAddresses(new List<String>{FPD_NO_REPLY_EMAIL_ADDRESS});
            
            // Retrieve the set of users eligible for EPP claim creation notifications
            Set<String> recipientSet = getEppClaimCreationNotificationRecipients();
            
            // Ensure necessary records exist before proceeding with email sending
            if (!INS_Utils.isEmpty(emailTemplates) && !INS_Utils.isEmpty(orgWideEmailAddresses) && !INS_Utils.isEmpty(recipientSet)) {
                // Retrieve batch size and default to 90 if is invalid
                String batchSizeString = 
                    INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Notif_Email_Batch_Size')?.INS_Short_Text_Value__c?.trim();
                Integer batchSize = INS_Utils.parseEmailBatchSize(batchSizeString, 90);
                
                // Create new instances of ClaimDetails and EmailDetails to prepare data for the email notification job
                INS_ClaimEmailNotificationQueueable.claimDetails claimDetails = new INS_ClaimEmailNotificationQueueable.claimDetails(
                    eligibleClaimsMap.values(),
                    INS_ClaimEmailNotificationQueueable.EmailAction.EPP_CLAIM_NEW
                );
                INS_ClaimEmailNotificationQueueable.emailDetails emailDetails = new INS_ClaimEmailNotificationQueueable.emailDetails(
                    emailTemplates[0],
                    orgWideEmailAddresses[0].Id,
                    new List<String>(recipientSet)
                );
                
                // Enqueue the INS_ClaimEmailNotificationQueueable job to send claim creation email notifications to the recipients
                System.enqueueJob(new INS_ClaimEmailNotificationQueueable(claimDetails, emailDetails, !isRunningTest ? batchSize : testBatchSize));
            }
        }
    } // End of sendEppClaimCreationNotifications method
    
    /**
* @description Retrieves a set of user IDs from a specified public group whose claim creation notification settings are enabled.
*
* @return Set<String> - A set of user IDs eligible to receive EPP Claim creation notifications.
*/
    private Set<String> getEppClaimCreationNotificationRecipients() {
        // Retrieve the claim adjuster group and email template details
        String claimAdjusterGroupDeveloperName = 
            INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Adjuster_Group_Dev_Name')?.INS_Short_Text_Value__c?.trim();
        
        // Initialize a set to hold recipient details
        Set<String> recipientSet = new Set<String>();
        
        // Retrieve members of the public group
        for (GroupMember groupMember : [
            SELECT Id, UserOrGroupId,
            UserOrGroup.ProfileId,
            UserOrGroup.IsActive
            FROM GroupMember
            WHERE Group.Type = 'Regular'
            AND Group.DeveloperName = :claimAdjusterGroupDeveloperName AND UserOrGroup.Email != null
            WITH USER_MODE
        ]) {
            String userId = groupMember.UserOrGroupId;
            Boolean isActive = groupMember.UserOrGroup.IsActive ?? false;
            INS_Application_Settings__c userSettings;
            INS_Application_Settings__c profileSettings;
            
            // Check if the member is a user and retrieve the user-specific and profile-specific settings
            if (userId?.StartsWith('005') == true) {
                userSettings = INS_Application_Settings__c.getInstance(groupMember.UserOrGroupId);
                profileSettings = INS_Application_Settings__c.getInstance(groupMember.UserOrGroup.ProfileId);
            }
            
            // Skip notification if the user or profile has disabled claim creation notifications
            Boolean isClaimCreationNotificationDisabled = 
                (userSettings?.INS_Disable_Claim_Creation_Notification__c ?? false)
                || (profileSettings != null && profileSettings.INS_Disable_Claim_Creation_Notification__c);
            
            // Ensure the user is active and that email notifications are not disabled for either the user or their profile before adding them to the recipient list
            if (isActive && !isClaimCreationNotificationDisabled) {
                recipientSet.add(groupMember.UserOrGroupId);
            }
        }
        
        // Return the set of user IDs eligible to receive EPP Claim creation notifications
        return recipientSet;
    } // End of getEppClaimCreationNotificationRecipients method
}