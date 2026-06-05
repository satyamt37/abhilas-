/**=============================================================================
* @name: INS_ClaimEmailNotificationQueueable
* @author: Toluwani Aina-Badejo
* @date: 14th March 2025
* @description: Queueable class for sending claim-related emails asynchronously.
*
* Date  Modified   Modified By            Description of the update
  14 Mar 2025      Toluwani Aina-Badejo   Created
================================================================================*/

public with sharing class INS_ClaimEmailNotificationQueueable implements Queueable {
    
    public claimDetails claimDetails; // Holds claim-related data including the list of claims and the email action type
    public EmailDetails emailDetails; // Holds email-related data including template, Org-Wide Email Address ID, and recipients
    public Integer batchSize;         // Number of records to process per batch
    public enum EmailAction {EPP_CLAIM_NEW, EPP_CLAIM_RESUBMITTED_BY_DEALER}
    private static final Integer MAX_BATCH_SIZE = 90; // Set below Salesforce limit of 100 emails per transaction to maintain a safety margin
    
    /**
* @description Wrapper class to hold Claim record-related details.
*/
    public class ClaimDetails {
        public List<Claim> claims;      // List of Claim records to process
        public EmailAction emailAction; // Type of email action to perform (e.g., EPP_CLAIM_NEW or EPP_CLAIM_RESUBMITTED_BY_DEALER)
        
        /**
* @description Constructor to initialize claim-related variables.
* @param claims - The list of Claim records to process.
* @param emailAction - The type of email action to perform.
*/
        public ClaimDetails(List<Claim> claims, EmailAction emailAction) {
            this.claims = claims;
            this.emailAction = emailAction;
        }
    } // End of ClaimDetails class
    
    /**
* @description Wrapper class to hold email-related details for claim notifications.
*/
    public class EmailDetails {
        public EmailTemplate emailTemplate; // Email template used for the notification
        public Id orgWideEmailAddressId;    // Org-wide email address ID for sending emails
        public List<String> recipientList;  // List of recipients for the email
        
        /**
* @description Constructor to initialize email-related variables.
* @param emailTemplate - The email template to be used for sending the email.
* @param orgWideEmailAddressId - The ID of the organization-wide email address to send the email from.
* @param recipientList - A list of recipient email addresses.
*/
        public EmailDetails(EmailTemplate emailTemplate, Id orgWideEmailAddressId, List<String> recipientList) {
            this.emailTemplate = emailTemplate;
            this.orgWideEmailAddressId = orgWideEmailAddressId;
            this.recipientList = recipientList;
        }
    } // End of EmailDetails class
    
    /**
* @description Default Constructor.
*/
    public INS_ClaimEmailNotificationQueueable() {}
    
    /**
* @description Parameterized Constructor to initialize required variables.
* @param claimDetails - An instance of ClaimDetails containing the list of claims to process and the type of email action to be performed.
* @param emailDetails - An instance of EmailDetails containing email-related details.
* @param batchSize - The number of Claim records to process per batch.
*/
    public INS_ClaimEmailNotificationQueueable(ClaimDetails claimDetails, EmailDetails emailDetails, Integer batchSize) {
        this.claimDetails = claimDetails;
        this.emailDetails = emailDetails;        
        // Limit the number of emails per batch based on MAX_BATCH_SIZE to comply with Salesforce's limit on emails per transaction
        this.batchSize = (batchSize != null && batchSize <= MAX_BATCH_SIZE) ? batchSize : MAX_BATCH_SIZE;
    }
    
    /**
* @description Executes the asynchronous job to send emails.
* 
* @param context - Queueable execution context.
*/
    public void execute(QueueableContext context) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(claimDetails?.claims)
            || claimDetails?.emailAction == null
            || emailDetails?.emailTemplate == null
            || String.isBlank(emailDetails?.orgWideEmailAddressId)) {
                return;
            }
        
        // Retrieve the list of claims and email action from the claim details
        List<Claim> claims = claimDetails.claims;
        EmailAction emailAction = claimDetails.EmailAction;
        
        Integer totalClaims = claims.size(); // Determine the total number of claims
        Integer endIndex = Math.min(batchSize, totalClaims); // Calculate the end index for this batch
        
        // Extract the first batch of claims
        List<Claim> batchClaims = new List<Claim>();
        for (Integer i = 0; i < endIndex; i++) {
            batchClaims.add(claims[i]);
        }
        
        // Execute the appropriate email-sending logic based on the selected EmailAction value
        executeEmailAction(emailAction, batchClaims, emailDetails);
        
        // Check if there are more claims to process
        if (endIndex < totalClaims) {
            List<Claim> remainingClaims = new List<Claim>();
            for (Integer i = endIndex; i < totalClaims; i++) {
                remainingClaims.add(claims[i]);
            }
            
            // If the code is not running in a test context, enqueue a new queueable job to process the remaining claims
            if (!Test.isRunningTest()) {
                claimDetails.claims = remainingClaims;
                System.enqueueJob(new INS_ClaimEmailNotificationQueueable(claimDetails, emailDetails, batchSize));
            }
        }
    } // End of execute method
    
    /**
* @description Executes the appropriate email-sending method based on the provided EmailAction.
*
* @param emailAction - The type of email action to perform.
* @param claims - The list of Claim records to process.
* @param emailDetails - An instance of EmailDetails containing email-related details.
*/
    @TestVisible
    private void executeEmailAction(EmailAction emailAction, List<Claim> claims, EmailDetails emailDetails) {
        // Validate input parameters and return early if invalid
        if (emailAction == null || INS_Utils.isEmpty(claims) || emailDetails == null) {
            return;
        }
        
        // Determine the appropriate email-sending method based on the specified EmailAction value
        switch on emailAction {
            when EPP_CLAIM_NEW {
                // Send EPP Claim creation emails
                sendEppClaimCreationEmails(claims, emailDetails);
            }
            when EPP_CLAIM_RESUBMITTED_BY_DEALER {
                // Send EPP Claim resubmission emails
                sendEppClaimResubmissionEmails(claims, emailDetails, emailAction);
            }
            when else {
                // Log or handle unsupported email action scenario
                System.debug(LoggingLevel.WARN, 'Unsupported email action: ' + emailAction);
            }
        }
    } // End of executeEmailAction method
    
    /**
* @description Sends claim creation notification emails for the given list of claims.
* 
* @param claims - The list of Claim records to process.
* @param emailDetails - An instance of EmailDetails containing email-related details.
*/
    @TestVisible
    private void sendEppClaimCreationEmails(List<Claim> claims, EmailDetails emailDetails) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(emailDetails)
            || INS_Utils.isEmpty(emailDetails.recipientList)
            || emailDetails.emailTemplate == null
            || emailDetails.orgWideEmailAddressId == null) {
                return;
            }
        
        try {
            // Retrieve the Salesforce org's domain URL and format for Lightning URLs
            String orgDomainUrl = System.Url.getOrgDomainUrl().toExternalForm().replace('my.salesforce.com', 'lightning.force.com');
            
            // Initialize table content for email body
            String tableContent = '';
            
            // Retrieve the email template from the email details
            EmailTemplate emailTemplate = emailDetails.emailTemplate;
            
            // Loop through each Claim to generate table rows dynamically based on claim data
            for (Claim claim : claims) {
                String claimRef = orgDomainUrl + '/' + claim.Id;
                String serialClaim = (claim.Name ?? '').escapeHtml4();
                String dealerClaim = (claim.INS_Dealer_Claim__c ?? '').escapeHtml4();
                String dealerCode = (claim.INS_Dealer_Code__c ?? '').escapeHtml4();
                
                // Add a new row for each claim with its details
                tableContent += 
                    '<tr><td><a href=' + claimRef + ' style="cursor:pointer;">' + serialClaim + '</a></td><td>' + dealerClaim + '</td><td>' + dealerCode + '</td></tr>';
            }
            
            // Replace placeholder in email template with generated table content
            String htmlBody = emailTemplate.Markup?.replace('[TABLE_CONTENT]', tableContent);
            
            // Prepare the email message
            Messaging.SingleEmailMessage mail = generateEmail(emailDetails, htmlBody);
            
            // Validate mail returned and return early if invalid
            if (mail == null) {
                return;
            }
            
            // Send email
            sendEmails(new List<Messaging.SingleEmailMessage>{mail});
        } catch (Exception e) {
            // Log the error details if an unexpected error occurs, including the error message and stack trace
            System.debug(LoggingLevel.ERROR, 'Error sending claim creation notification email(s): ' + e.getMessage() + '\n' + e.getStackTraceString());
        }
    } // End of sendEppClaimCreationEmails method
    
    /**
* @description Sends claim resubmission notification emails for the given list of claims.
* 
* @param claims - The list of Claim records to process.
* @param emailDetails - An instance of EmailDetails containing email-related details.
* @param emailAction - The type of email action to perform.
*/
    @TestVisible
    private void sendEppClaimResubmissionEmails(List<Claim> claims, EmailDetails emailDetails, EmailAction emailAction) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(emailDetails)
            || emailDetails.emailTemplate == null
            || emailDetails.orgWideEmailAddressId == null) {
                return;
            }
        
        try {
            // Retrieve the Salesforce org's domain URL and format for Lightning URLs
            String orgDomainUrl = System.Url.getOrgDomainUrl().toExternalForm().replace('my.salesforce.com', 'lightning.force.com');
            
            // Group claims by their owner (OwnerId)
            Map<Id, List<Claim>> ownerClaimMap = groupClaimsByOwner(claims, emailAction);
            
            // Retrieve the email template from the email details
            EmailTemplate emailTemplate = emailDetails.emailTemplate;
            
            // Initialize a list to store all the emails to be sent
            List<Messaging.SingleEmailMessage> allMails = new List<Messaging.SingleEmailMessage>();
            
            // Loop through owners and prepare the emails for each
            for (String ownerId : ownerClaimMap.keySet()) {
                // Initialize table content for email body
                String tableContent = '';
                
                // Retrieve the list of claims associated with the current ownerId
                List<Claim> ownerClaims = ownerClaimMap.get(ownerId);
                
                // Loop through each Claim to generate table rows dynamically based on claim data
                for (Claim claim : ownerClaims) {
                    String claimRef = orgDomainUrl + '/' + claim.Id;
                    String serialClaim = (claim.Name ?? '').escapeHtml4();
                    String dealerClaim = (claim.INS_Dealer_Claim__c ?? '').escapeHtml4();
                    String dealerCode = (claim.INS_Dealer_Code__c ?? '').escapeHtml4();
                    
                    // Add a new row for each claim with its details
                    tableContent += 
                        '<tr><td><a href=' + claimRef + ' style="cursor:pointer;">' + serialClaim + '</a></td><td>' + dealerClaim + '</td><td>' + dealerCode + '</td></tr>';
                }
                
                // Replace placeholder in email template with generated table content
                String htmlBody = emailTemplate.Markup?.replace('[TABLE_CONTENT]', tableContent);
                
                // Prepare the email message
                Messaging.SingleEmailMessage mail = generateEmail(
                    new EmailDetails(emailDetails.emailTemplate, emailDetails.orgWideEmailAddressId, new List<String>{ownerId}),
                    htmlBody
                );
                
                // Check if the generated email is not null before adding it to the list of emails to send
                if (mail != null) {
                    allMails.add(mail);
                }
            }
            
            // Send all generated emails
            sendEmails(allMails);
        } catch (Exception e) {
            // Log the error details if an unexpected error occurs, including the error message and stack trace
            System.debug(LoggingLevel.ERROR, 'Error sending resubmitted claim notification email(s): ' + e.getMessage() + '\n' + e.getStackTraceString());
        }
    } // End of sendEppClaimResubmissionEmails method
    
    /**
* @description Groups claims by their owner.
*
* @param claims - A list of claims to be grouped.
* @param emailAction - The type of email action to perform.
* @return Map<Id, List<Claim>> - A map of user IDs to their corresponding claims.
*/
    @TestVisible
    private Map<Id, List<Claim>> groupClaimsByOwner(List<Claim> claims, EmailAction emailAction) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(claims)) {
            return new Map<Id, List<Claim>>();
        }
        
        // Initialize a map to group claims by their owner (OwnerId)
        Map<Id, List<Claim>> ownerClaimMap = new Map<Id, List<Claim>>();
        
        // Group claims by their owner (if the owner is a user with Id starting with '005')
        for (Claim claim : claims) {
            String ownerId = claim.OwnerId;
            String profileId = claim.Owner.ProfileId;
            
            // Skip processing if the Claim owner is not a User
            if (!ownerId.StartsWith('005')) {
                continue;
            }
            
            // Retrieve the user-specific and profile-specific settings
            INS_Application_Settings__c userSettings = INS_Application_Settings__c.getInstance(ownerId);
            INS_Application_Settings__c profileSettings = profileId != null ? INS_Application_Settings__c.getInstance(profileId) : null;
            
            // Skip notification if the user or profile has disabled claim resubmission notifications
            // and the email action is specifically for a EPP Claim resubmission
            Boolean isResubmissionNotificationDisabled = 
                (userSettings?.INS_Disable_Claim_Resubmit_Notification__c ?? false)
                || (profileSettings != null && profileSettings.INS_Disable_Claim_Resubmit_Notification__c);
            
            if (isResubmissionNotificationDisabled && emailAction == INS_ClaimEmailNotificationQueueable.EmailAction.EPP_CLAIM_RESUBMITTED_BY_DEALER) {
                continue; // Skip processing for this owner
            }
            
            // Initialize the list for the owner's claims if not already present, and add the claim to the corresponding owner's list
            if (!ownerClaimMap.containsKey(ownerId)) {
                ownerClaimMap.put(ownerId, new List<Claim>());
            }
            ownerClaimMap.get(ownerId).add(claim);
        }
        
        // Return the populated map of owner (User) IDs to their associated Claim records
        return ownerClaimMap;
    } // End of groupClaimsByOwner method
    
    /**
* @description Generates a single email message with the provided details.
* 
* @param emailDetails - An instance of EmailDetails containing email-related details.
* @param htmlBody - The HTML body of the email.
* @return Messaging.SingleEmailMessage - The generated email message.
*/
    @TestVisible
    private Messaging.SingleEmailMessage generateEmail(EmailDetails emailDetails, String htmlBody) {
        // Validate input parameters and return null if invalid
        if (INS_Utils.isEmpty(emailDetails)
            || INS_Utils.isEmpty(emailDetails.recipientList)
            || emailDetails.emailTemplate == null
            || emailDetails.orgWideEmailAddressId == null
            || String.isBlank(htmlBody)) {
                return null;
            }
        
        // Extract email-related details
        EmailTemplate emailTemplate = emailDetails.emailTemplate;
        List<String> recipientList = emailDetails.recipientList;
        Id orgWideEmailAddressId = emailDetails.orgWideEmailAddressId;
        
        // Prepare the email message
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setOrgWideEmailAddressId(orgWideEmailAddressId);
        mail.setTemplateId(emailTemplate.Id);
        mail.setToAddresses(recipientList);
        mail.subject = emailTemplate.Subject;
        mail.setHtmlBody(htmlBody);
        mail.setBccSender(false);
        mail.setUseSignature(false);
        mail.setSaveAsActivity(false);
        
        // Return the generated email message
        return mail;
    } // End of generateEmail method
    
    /**
* @description Sends a list of emails.
*
* @param mails - A list of emails to be sent.
*/
    private void sendEmails(List<Messaging.SingleEmailMessage> mails) {
        // Check if there are any emails to send
        if (!INS_Utils.isEmpty(mails)) {
            // Send email
            Messaging.SendEmailResult[] results  = Messaging.sendEmail(mails);
            
            // Loop through each email send result
            for (Messaging.SendEmailResult result : results) {
                // Check if the email sending failed
                if (!result.success) {
                    // Loop through all the errors that occurred when trying to send this email          
                    for (Messaging.SendEmailError err : result.getErrors()) {
                        // Log each error message
                        System.debug(LoggingLevel.ERROR, 'Error sending email(s): ' + err.getMessage());
                    }
                }
            }
        }          
    } // End of sendEmails method
}