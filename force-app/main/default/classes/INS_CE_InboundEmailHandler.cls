/**===============================================================================
* @name: INS_CE_InboundEmailHandler
* @author: Toluwani Aina-Badejo
* @date: 6th June 2025
* @description: Handler class for processing inbound emails related to CE Claims.
*
* Date  Modified   Modified By            Description of the update
  06 Jun 2025      Toluwani Aina-Badejo   Created
==================================================================================*/

public with sharing class INS_CE_InboundEmailHandler implements INS_InboundEmailHandler {
    
    // Initialize constants, static, and instance variables
    private static final Set<String> ALLOWED_EXTENSIONS = new Set<String>{
        'pdf', 'png', 'jpg', 'jpeg', 'gif', 'txt', 'csv', 'doc', 'docx',
        'xls', 'xlsx', 'ppt', 'pptx', 'rtf', 'json', 'log', 'ics', 'md',
        'zip', 'tif', 'tiff', 'bmp'
    };
    private static final Set<String> ALLOWED_MIME_PREFIXES = new Set<String>{
        'application/pdf', 'image/', 'text/', 'application/msword',
        'application/vnd', 'application/vnd.openxmlformats',
        'application/zip', 'application/json'
    };
    @TestVisible private static final Integer MAX_ATTACHMENT_SIZE_BYTES = 20000000; // 20 MB per file
    @TestVisible private static final Integer MAX_TOTAL_SIZE_BYTES = 25000000;      // 25 MB total (Salesforce limit)
    
    /**
* @description Processes an inbound email related to a CE Claim.
*              Prevents duplicate Claim creation by checking for thread tokens, references, or claim identifiers.
* 
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
* @param envelope - The Messaging.InboundEnvelope object containing additional envelope information about the email message.
* @throws Exception - Throws an exception on processing failure.
*/
    public void processInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        try {
            // Retrieve matching Claim records based on information extracted from the inbound email
            List<Claim> claims = retrieveClaim(email);
            
            // Retrieve the first Claim record if available, otherwise set to null
            Claim existingClaim = !INS_Utils.isEmpty(claims) ? claims[0] : null;
            
            // If a matching claim is found, process it by linking the inbound email and performing related actions
            if (existingClaim != null) {
                processExistingClaim(email, existingClaim); // Process existing claim
                return; // Exit to avoid creating duplicate claims
            }
            
            // No existing claim found — proceed to create a new CE Claim and associate related records
            processNewClaim(email);
        } catch (Exception e) {
            // Catch and log any unexpected exceptions during the processing of the inbound email
            System.debug(LoggingLevel.ERROR, 'Exception while processing the inbound email: ' + e.getMessage());
            
            // Rethrow the exception to be handled by the calling class
            throw e;
        }
    } // End of processInboundEmail method
    
    /**
* @description Attempts to extract the Claim ID using threading tokens in email attributes.
* 
* @param email - The Messaging.InboundEmail object representing the email message.
* @return Id - ID of the existing Claim record if found, otherwise null.
*/
    @TestVisible
    private Id getClaimIdFromThreadingTokens(Messaging.InboundEmail email) {
        // Validate input parameters and return null if invalid
        if (email == null) {
            return null;
        }
        
        // Return the extracted Claim ID using threading tokens in email attributes
        return EmailMessages.getRecordIdFromEmail(email.subject, email.plainTextBody, email.htmlBody);
    } // End of getClaimIdFromThreadingTokens method
    
    /**
* @description Attempts to retrieve the Claim ID by matching the email's reference MessageIdentifier
*              to a previously sent EmailMessage that has a RelatedToId (i.e., linked to a Claim).
* 
* @param email - The Messaging.InboundEmail object representing the email message.
* @return Id - ID of the existing Claim record if found, otherwise null.
*/
    @TestVisible
    private Id getClaimIdFromEmailReferences(Messaging.InboundEmail email) {
        // Check if email contains reference MessageIdentifier linking to prior EmailMessage
        if (!INS_Utils.isEmpty(email?.references) && EmailMessage.getSObjectType().getDescribe().isAccessible()) {
            // Query the EmailMessage object to find a record with a matching MessageIdentifier and a non-null RelatedToId
            List<EmailMessage> emailMessages = [
                SELECT Id, RelatedToId FROM EmailMessage
                WHERE MessageIdentifier = :email.references[0] AND RelatedToId != null
                WITH USER_MODE
                LIMIT 1
            ];
            
            // If a matching Email Message record is found, return its RelatedToId
            if (!INS_Utils.isEmpty(emailMessages)) {
                return emailMessages[0].RelatedToId;
            }
        }
        
        // Return null if no Claim ID is found
        return null;
    } // End of getClaimIdFromEmailReferences method
    
    /**
* @description Retrieves a Claim record based on information extracted from the inbound email.
* 
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
* @return List<Claim> - A list containing the matching Claim record, or null if no Claim is found.
*/
    @TestVisible
    private List<Claim> retrieveClaim(Messaging.InboundEmail email) {
        // Validate input parameters and return null if invalid
        if (email == null) {
            return null;
        }
        
        // Initialize a variable to hold the existing Claim's ID
        Id existingClaimId = null;
        
        // Try extracting Claim reference (Claim Number or ID) from email subject/plain body
        String claimReference = extractClaimReference(new Set<String>{email.subject, email.plainTextBody});
        
        // Try to find the Claim ID using threading tokens in email attributes
        existingClaimId = getClaimIdFromThreadingTokens(email);
        
        // If no Claim ID match is found, check if email contains reference MessageIdentifier linking to prior EmailMessage
        if (existingClaimId == null) {
            existingClaimId = getClaimIdFromEmailReferences(email);
        }
        
        // If neither Claim ID nor claim reference is found, return null
        if (existingClaimId == null && claimReference == null) {
            return null;
        }
        
        // Construct the full SOQL query string
        String query = 'SELECT Id, Name, Status, INS_Sub_Status__c, OwnerId, Owner.Email FROM Claim ';
        query += (' WHERE ' + (existingClaimId != null ? ' Id = :existingClaimId ' : ' Id = :claimReference OR Name = :claimReference ') + ' LIMIT 1');
        
        // Execute the SOQL query and return the retrieved claim record
        Map<String, Object> params = new Map<String, Object>{'existingClaimId' => existingClaimId, 'claimReference' => claimReference};
        return Database.queryWithBinds(query, params, AccessLevel.USER_MODE);
    } // End of retrieveClaim method
    
    /**
* @description Creates a new CE Claim along with related records such as participants, attachments, and an Email Message.
* 
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
*/
    @TestVisible
    private void processNewClaim(Messaging.InboundEmail email) {
        // Validate input parameters and return early if invalid
        if (email == null) {
            return;
        }
        
        // Create a new CE Claim along with any related participant records
        Id newClaimId = createClaimAndRelatedRecords(email);
        
        // Store any email attachments against the created Claim
        insertAttachments(email, newClaimId);
        
        // Create an Email Message record linked to the Claim
        createEmailMessage(email, newClaimId, null);
    } // End of processNewClaim method
    
    /**
* @description Processes an existing Claim by linking the inbound email and performing related actions.
*              This includes attaching files, logging the email message,
*              sending a notification to the Claim Owner, and updating the Claim's sub status if applicable.
* 
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
* @param existingClaim - The Claim record retrieved based on information extracted from the inbound email.
*/
    @TestVisible
    private void processExistingClaim(Messaging.InboundEmail email, Claim existingClaim) {
        // Validate input parameters and return early if invalid
        if (email == null || existingClaim == null) {
            return;
        }
        
        insertAttachments(email, existingClaim.Id); // Attach any files from the inbound email to the existing Claim
        createEmailMessage(email, existingClaim.Id, existingClaim.Owner.Email); // Log the email message against the existing Claim for tracking
        
        // Prepare and send a custom notification to the Claim Owner to alert them about the new email
        INS_Utils.NotificationDetails notificationDetails = new INS_Utils.NotificationDetails(
            'New Email Received for Claim ' + existingClaim.Name, // Notification title
            'A new email has been linked to the Claim. Please review the email content.' // Notification body
        );
        
        // Retrieve the DeveloperName of the custom notification type and send a notification to the Claim Owner
        String claimNotificationDeveloperName = 
            INS_Application_Defaults__mdt.getInstance('INS_Claim_Notification_Developer_Name')?.INS_Short_Text_Value__c?.trim();
        INS_Utils.sendCustomNotification(claimNotificationDeveloperName, notificationDetails, new Set<String>{existingClaim.OwnerId}, existingClaim.Id);
        
        // Check if the existing claim is currently in 'Claims Intake' status and has a sub status of 'Awaiting Additional Information'
        Boolean shouldUpdateSubStatus = existingClaim.Status == 'Claims Intake' && existingClaim.INS_Sub_Status__c == 'Awaiting Additional Information';
        
        // Update the sub status if conditions are met and the Claim SObject is updatable
        if (shouldUpdateSubStatus && Claim.getSObjectType().getDescribe().isUpdateable()) {
            String emailTriggeredClaimSubStatus = 
                INS_Application_Defaults__mdt.getInstance('INS_CE_Email_Triggered_CLM_Sub_Status')?.INS_Short_Text_Value__c?.trim();
            
            // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
            Database.update(
                new Claim(
                    Id = existingClaim.Id,
                    INS_Sub_Status__c = emailTriggeredClaimSubStatus
                ),
                AccessLevel.SYSTEM_MODE
            );
        }
    } // End of processExistingClaim method
    
    /**
* @description Creates a new Claim record and a related Claim Participant record if the sender is an existing contact.
* 
* @param email - The Messaging.InboundEmail object containing the email content to be used for creating the required records.
* @return Id - ID of the newly created Claim record, or null if an error occurs.
*/
    @TestVisible
    private Id createClaimAndRelatedRecords(Messaging.InboundEmail email) {
        // Validate input parameters and return null if invalid
        if (email == null) {
            return null;
        }
        
        // Declare variables to store the matched Contact and the CE Claim Intake Team Queue
        Contact existingContact;
        Group claimIntakeTeamQueue;
        
        // Check if the Contact SObject is accessible and query for a Contact matching the sender's email address
        if (Contact.getSObjectType().getDescribe().isAccessible()) {
            List<Contact> contacts = [SELECT Id, AccountId FROM Contact WHERE Email = :email.fromAddress WITH USER_MODE LIMIT 1];
            if (!INS_Utils.isEmpty(contacts)) {
                existingContact = contacts[0];
            }
        }
        
        // Check if the Group SObject is accessible and retrieve the CE Claim Intake Team Queue by its developer name
        if (Group.getSObjectType().getDescribe().isAccessible()) {
            String claimIntakeTeamQueueDeveloperName = 
                INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Intake_Team_Queue_Dev_Name')?.INS_Short_Text_Value__c?.trim();
            List<Group> groups = [SELECT Id FROM Group WHERE DeveloperName = :claimIntakeTeamQueueDeveloperName WITH USER_MODE LIMIT 1];
            if (!INS_Utils.isEmpty(groups)) {
                claimIntakeTeamQueue = groups[0];
            }
        }
        
        // Check if the Claim SObject is createable
        if (Claim.getSObjectType().getDescribe().isCreateable()) {
            // Create and insert the new Claim
            String defaultClaimStatus = 
                INS_Application_Defaults__mdt.getInstance('INS_Default_CE_Claim_Status')?.INS_Short_Text_Value__c?.trim();
            String defaultClaimSubStatus = 
                INS_Application_Defaults__mdt.getInstance('INS_Default_CE_Claim_Sub_Status')?.INS_Short_Text_Value__c?.trim();
            Claim newClaim = new Claim(
                Name = email.subject?.abbreviate(80) ?? 'CE Claim',
                Status = defaultClaimStatus,
                INS_Sub_Status__c = defaultClaimSubStatus,
                INS_Claim_Origin__c = 'Email',
                INS_Reporter_Email__c = email.fromAddress,
                AccountId = existingContact?.AccountId,
                OwnerId = claimIntakeTeamQueue?.Id ?? UserInfo.getUserId() // Assign to queue if available, otherwise current user
            );
            // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
            Database.insert(newClaim, AccessLevel.SYSTEM_MODE);
            
            // Check if a related Contact record was found and the ClaimParticipant SObject is creatable
            if (existingContact != null && ClaimParticipant.getSObjectType().getDescribe().isCreateable()) {
                // Insert new ClaimParticipant record
                // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
                Database.insert(
                    new ClaimParticipant(
                        ClaimId = newClaim.Id,
                        Roles = 'Insured',
                        ParticipantContactId = existingContact.Id,
                        ParticipantAccountId = existingContact.AccountId
                    ),
                    AccessLevel.SYSTEM_MODE
                );
            }
            
            // Return the ID of the newly created Claim
            return newClaim.Id;
        }
        
        // Return null if a claim could not be created due to missing permissions or input
        return null;
    } // End of createClaimAndRelatedRecords method
    
    /**
* @description Uploads attachments from the inbound email to Salesforce as Content records, and associates them with a Claim record.
*
* @param email - The Messaging.InboundEmail object containing binary attachments or text attachments.
* @param recordId - The ID of the Claim record to link the attachments to.
*/
    @TestVisible
    private void insertAttachments (Messaging.InboundEmail email, String recordId) {
        // Validate input parameters and return early if invalid
        if (email == null || (INS_Utils.isEmpty(email.binaryAttachments) && INS_Utils.isEmpty(email.textAttachments)) || String.isBlank(recordId)) {
            return;
        }
        
        // Generate ContentVersion records from email attachments
        List<ContentVersion> contentVersionList = generateContentVersions(email);
        
        // Check if there are ContentVersion records to insert and ensure the ContentVersion SObject is accessible and creatable
        if (INS_Utils.isEmpty(contentVersionList)
            || !ContentVersion.getSObjectType().getDescribe().isAccessible()
            || !ContentVersion.getSObjectType().getDescribe().isCreateable()) {
                return; // Exit early if conditions are not met
            }
        
        // Insert ContentVersion records with 'allOrNone'set to false to prevent total failure if some attachments fail
        // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
        // This ensures attachments are saved even if the email service user lacks certain permissions
        Database.insert(contentVersionList, false, AccessLevel.SYSTEM_MODE);
        
        // Create ContentDocumentLink records to associate uploaded ContentVersion files with a specified Claim record
        createContentDocumentLinks(contentVersionList, recordId);
    } // End of insertAttachments method
    
    /**
* @description Generates ContentVersion records from the attachments in an inbound email.
*
* @param email - The Messaging.InboundEmail object containing binary attachments or text attachments.
* @return List<ContentVersion> - A list of ContentVersion records generated from email attachments.
*/
    @TestVisible
    private List<ContentVersion> generateContentVersions(Messaging.InboundEmail email) {
        // Validate input parameters and return null if invalid
        if (email == null) {
            return null;
        }
        
        // Initialize a list to hold ContentVersion records that will be inserted
        List<ContentVersion> contentVersionList = new List<ContentVersion>();
        
        // Initialize total byte counter for all attachments
        Long runningTotalBytes = 0;
        
        // Loop through the email binary attachments to generate ContentVersion records if available
        if (!INS_Utils.isEmpty(email.binaryAttachments)) {
            for (Messaging.InboundEmail.BinaryAttachment attachment : email.binaryAttachments) {
                if (runningTotalBytes >= MAX_TOTAL_SIZE_BYTES) break; // Exit loop if cap is reached
                
                if (!INS_Utils.isEmpty(attachment.body)) { // Skip processing if the attachment does not have any content
                    runningTotalBytes = processBinaryAttachment(attachment, contentVersionList, runningTotalBytes);
                }
            }
        }
        
        // Loop through the email text attachments to generate ContentVersion records if available
        if (!INS_Utils.isEmpty(email.textAttachments)) {
            for (Messaging.InboundEmail.TextAttachment attachment : email.textAttachments) {
                if (runningTotalBytes >= MAX_TOTAL_SIZE_BYTES) break;  // Exit loop if cap is reached
                
                if (!INS_Utils.isEmpty(attachment.body)) { // Skip processing if the attachment does not have any content
                    runningTotalBytes = processTextAttachment(attachment, contentVersionList, runningTotalBytes);
                }
            }
        }
        
        // Return the list of ContentVersion records generated from valid email attachments
        return contentVersionList;
    } // End of generateContentVersions method
    
    /**
* @description Processes a binary email attachment and adds it to the ContentVersion list if valid.
*
* @param attachment - The binary email attachment to process.
* @param contentVersionList - The list to store valid ContentVersion records.
* @param runningTotalBytes - The current total size of all processed attachments in bytes.
* @return Long - The updated totalBytes after processing the binary attachment.
*/
    @TestVisible
    private Long processBinaryAttachment(
        Messaging.InboundEmail.BinaryAttachment attachment,
        List<ContentVersion> contentVersionList,
        Long runningTotalBytes
    ) {
        // Skip processing if the binary attachment has no content
        if (INS_Utils.isEmpty(attachment)) {
            return runningTotalBytes;
        }
        
        // Extract binary attachment details
        Integer sizeBytes = attachment.body.size();
        String fileName = attachment.fileName;
        String mime = attachment.mimeTypeSubType; // e.g., 'image/png', 'application/pdf'
        
        // Validate single attachment
        if (!isValidAttachment(fileName, mime, sizeBytes)) {
            // Log a warning for unsupported or oversized attachment
            System.debug(LoggingLevel.WARN, 'Skipping unsupported/oversized binary attachment: ' + fileName + ' (' + sizeBytes + ' bytes, mime=' + mime + ')');
            return runningTotalBytes;
        }
        
        // Enforce total size cap across all attachments
        if ((runningTotalBytes + sizeBytes) > MAX_TOTAL_SIZE_BYTES) {
            System.debug(LoggingLevel.WARN, 'Skipping binary attachment due to total size cap: ' + fileName);
            return runningTotalBytes;
        }
        
        // Add valid binary attachment to the ContentVersion list
        contentVersionList.add(new ContentVersion(
            VersionData = attachment.body,
            Title = attachment.fileName,
            PathOnClient = attachment.fileName
        ));
        
        // Return the updated total byte count
        return runningTotalBytes + sizeBytes;
    } // End of processBinaryAttachment method
    
    /**
* @description Processes a text email attachment and adds it to the ContentVersion list if valid.
*
* @param attachment - The text email attachment to process.
* @param contentVersionList - The list to store valid ContentVersion records.
* @param runningTotalBytes - The current total size of all processed attachments in bytes.
* @return Long - The updated totalBytes after processing the text attachment.
*/
    @TestVisible
    private Long processTextAttachment(
        Messaging.InboundEmail.TextAttachment attachment,
        List<ContentVersion> contentVersionList,
        Long runningTotalBytes
    ) {
        // Skip processing if the text attachment has no content
        if (INS_Utils.isEmpty(attachment)) {
            return runningTotalBytes;
        }
        
        // Extract text attachment details
        Integer sizeBytes = attachment.body.length();
        String fileName = attachment.fileName;
        String mime = 'text/plain'; // Set MIME type to 'text/plain' since text attachments do not carry mimeTypeSubType
        
        // Validate single attachment
        if (!isValidAttachment(fileName, mime, sizeBytes)) {
            // Log a warning for unsupported or oversized attachment
            System.debug(LoggingLevel.WARN, 'Skipping unsupported/oversized text attachment: ' + fileName + ' (' + sizeBytes + ' bytes, mime=' + mime + ')');
            return runningTotalBytes;
        }
        
        // Enforce total size cap across all attachments
        if ((runningTotalBytes + sizeBytes) > MAX_TOTAL_SIZE_BYTES) {
            System.debug(LoggingLevel.WARN, 'Skipping text attachment due to total size cap: ' + fileName);
            return runningTotalBytes;
        }
        
        // Add valid text attachment to the ContentVersion list
        contentVersionList.add(new ContentVersion(
            VersionData = Blob.valueOf(attachment.body),
            Title = attachment.fileName,
            PathOnClient = attachment.fileName
        ));
        
        // Return the updated total byte count
        return runningTotalBytes + sizeBytes;
    } // End of processTextAttachment method
    
    /**
* @description Extracts the file extension from the given file name.
*              Returns null if the file name is blank or does not contain a valid extension.
*
* @param fileName - The name of the file to extract the extension from.
* @return String - The file extension in lowercase, or null if not found or invalid.
*/
    @TestVisible
    private static String extractFileExtension(String fileName) {
        // Validate input parameters and return null if invalid
        if (String.isBlank(fileName) || !fileName.contains('.')) {
            return null;
        }
        
        // Retrieve the extension by:
        // - Extracting the substring after the last '.' in the file name
        // - Converting the result to lowercase
        String extension = fileName.substringAfterLast('.').toLowerCase();
        
        // Return the extracted extension if valid, otherwise return null
        return String.isNotBlank(extension) ? extension : null;
    } // End of extractFileExtension method
    
    /**
* @description Determines whether a file is a valid attachment based on its name, MIME type, and size.
*              Validates the file size, extension, and MIME type against allowed values.
*
* @param fileName - The name of the file.
* @param mimeType - The MIME type of the file.
* @param sizeBytes - The size of the file in bytes.
* @return Boolean - true if the file is a valid attachment, otherwise false.
*/
    @TestVisible
    private static Boolean isValidAttachment(String fileName, String mimeType, Integer sizeBytes) {
        // Reject, i.e., return false if: 
        // - The size is null, zero, or negative
        // - The size exceeds the maximum allowed limit
        if (sizeBytes == null || sizeBytes <= 0 || sizeBytes > MAX_ATTACHMENT_SIZE_BYTES) {
            return false;
        }
        
        // Extract and validate file extension
        String extension = extractFileExtension(fileName);
        if (extension == null || (!INS_Utils.isEmpty(ALLOWED_EXTENSIONS) && !ALLOWED_EXTENSIONS.contains(extension))) {
            return false;
        }
        
        // Validate MIME type if provided and reject if it's not allowed
        if (String.isNotBlank(mimeType) && !isValidMime(mimeType)) {
            // If MIME type doesn't match any allowed prefix, reject the file
            return false;
        }
        
        // Return true if all validation checks have passed
        return true;
    } // End of isValidAttachment method
    
    /**
* @description Checks whether the provided MIME type is valid based on allowed prefixes.
*
* @param mimeType - The MIME type to validate.
* @return Boolean - true if the MIME type starts with any allowed prefix or is blank, otherwise false.
*/
    @TestVisible
    private static Boolean isValidMime(String mimeType) {
        // Validate input parameters and return true if invalid
        if (String.isBlank(mimeType) || INS_Utils.isEmpty(ALLOWED_MIME_PREFIXES)) {
            return true;
        }
        
        // Check if MIME type starts with any of the allowed prefixes
        for (String allowedPrefix : ALLOWED_MIME_PREFIXES) {
            if (mimeType.startsWith(allowedPrefix)) {
                return true;
            }
        }
        
        // Return false if the MIME type is invalid
        return false;
    } // End of isValidMime method
    
    /**
* @description Generates and inserts ContentDocumentLink records to associate uploaded ContentVersion files with a specified Claim record.
*
* @param contentVersionList - A list containing ContentVersion records created from the attachments extracted from an inbound email.
* @param recordId - The ID of the Claim record to link the attachments to.
*/
    @TestVisible
    private void createContentDocumentLinks(List<ContentVersion> contentVersionList, String recordId) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(contentVersionList) || String.isBlank(recordId)) {
            return;
        }
        
        // Initialize a list to hold ContentDocumentLink records that will be inserted
        List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
        
        // Loop through inserted ContentVersion records to generate ContentDocumentLink records
        for (ContentVersion cv : [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionList WITH USER_MODE]) {
            contentDocumentLinkList.add(new ContentDocumentLink(
                LinkedEntityId = recordId,
                ContentDocumentId = cv.ContentDocumentId,
                ShareType = 'I',
                Visibility = 'AllUsers'
            ));
        }
        
        // Check if there are ContentDocumentLink records to insert and the ContentDocumentLink SObject is creatable
        if (!INS_Utils.isEmpty(contentDocumentLinkList) && ContentDocumentLink.getSObjectType().getDescribe().isCreateable()) {
            // Insert Content Document Link records with 'allOrNone'set to false to prevent total failure if some attachments fail
            // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
            // This ensures attachments are saved even if the email service user lacks certain permissions
            Database.insert(contentDocumentLinkList, false, AccessLevel.SYSTEM_MODE);
        }
    } // End of createContentDocumentLinks method
    
    /**
* @description Creates an EmailMessage record and associates it with a Claim record.
*
* @param email - The Messaging.InboundEmail object containing the email content to be used for creating the required records.
* @param recordId - The ID of the Claim record to which the Email Message will be related.
* @param claimOwnerEmail - The email address of the Claim owner (user).
*/
    @TestVisible
    private void createEmailMessage (Messaging.InboundEmail email, String recordId, String claimOwnerEmail) {
        // Validate input parameters and return early if invalid
        if (email == null || String.isBlank(recordId)) {
            return;
        }
        
        // Check if the EmailMessage SObject is creatable
        if (EmailMessage.getSObjectType().getDescribe().isCreateable()) {
            // Insert new EmailMessage record
            // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
            EmailMessage newEmailMessage =  new EmailMessage(
                ToAddress = String.join(email.toAddresses, ','),
                CcAddress = !INS_Utils.isEmpty(email.ccAddresses) ? String.join(email.ccAddresses, ',') : null,
                BccAddress = claimOwnerEmail, // Add the claim owner's email to enable Reply, Reply All, and Forward functionality
                FromAddress = email.fromAddress,
                FromName = email.fromName,
                Subject = email.subject,
                Status = '3',
                HtmlBody = email.htmlBody,
                Incoming= True,
                TextBody = email.plainTextBody,
                RelatedToId = recordId,
                MessageIdentifier = email.messageId,
                ClientThreadIdentifier = getClientThreadIdentifier(email.headers) // Parse thread-index header
            );
            Database.insert(newEmailMessage, AccessLevel.SYSTEM_MODE);
            
            // Check if the EmailMessageRelation SObject is creatable
            if (EmailMessageRelation.getSObjectType().getDescribe().isCreateable()) {
                // Insert new EmailMessageRelation for ID of the sender
                // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
                Database.insert(
                    new EmailMessageRelation(
                        EmailMessageId = newEmailMessage.Id,
                        RelationAddress = email.fromAddress,
                        RelationType = 'FromAddress'
                    ),
                    AccessLevel.SYSTEM_MODE
                );
            }
        }
    } // End of createEmailMessage method
    
    /**
* @description Retrieves the client thread identifier from the email headers, if present.
* 
* @param headers - A list of Messaging.InboundEmail.Header objects representing the email message's headers.
* @return String - A string representing the client thread identifier, or null if not found or an error occurs.
*/    
    @TestVisible
    private String getClientThreadIdentifier(List<Messaging.InboundEmail.Header> headers) {
        // Validate input parameters and return null if invalid
        if (INS_Utils.isEmpty(headers)) {
            return null;
        }
        
        try {
            // Iterate through the headers to find the 'thread-index' header
            for (Messaging.InboundEmail.Header header : headers) {
                if (header.name.equalsIgnoreCase('thread-index')) {
                    // Decode the base64-encoded thread index value and convert it to a hexadecimal string
                    Blob threadIndex = EncodingUtil.base64Decode(header.value.trim());
                    String threadIdentifier = EncodingUtil.convertToHex(threadIndex);
                    
                    // Return the first 44 characters of the hexadecimal string in uppercase
                    return threadIdentifier.substring(0, 44).toUpperCase();
                }
            }
        } catch (Exception e) {
            // Return null if an exception occurs during processing
            return null;
        }
        
        // Return null if the 'thread-index' header is not found
        return null;
    } // End of getClientThreadIdentifier method
    
    /**
* @description Attempts to extract a Claim reference (e.g., Claim Number or ID) from provided strings using regex.
*
* @param sources - A set of strings (e.g., subject, body) to search through.
* @return String - The extracted claim reference, or null if not found.
*/
    @TestVisible
    private String extractClaimReference(Set<String> sources) {
        // Remove null and empty strings from the sources set
        sources?.removeAll(new List<String>{null, ''});
        
        // Validate input parameters and return null if invalid
        if (INS_Utils.isEmpty(sources)) {
            return null;
        }
        
        // Define a regular expression pattern to find the claim reference
        String regex = 
            INS_Application_Defaults__mdt.getInstance('INS_CE_Claim_Reference_Regex')?.INS_Short_Text_Value__c?.trim();
        Pattern pattern = Pattern.compile(regex.trim());
        
        // Loop through each text source to find a match
        for (String text : sources) {
            // Create a matcher to search for the pattern in the current text
            Matcher matcher = pattern.matcher(text);
            
            // Search for the claim reference in the current text
            if (matcher.find()) {
                return matcher.group(2); // Return the matched claim reference
            }
        }
        
        // Return null if no reference is found
        return null;
    } // End of extractClaimReference method
}