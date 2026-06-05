/**=================================================================
* @name: INS_CE_InboundEmailHandlerTest
* @author: Toluwani Aina-Badejo
* @date: 10th June 2025
* @description: Test class for INS_CE_InboundEmailHandler.
*
* Date  Modified   Modified By            Description of the update
  10 Jun 2025      Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class INS_CE_InboundEmailHandlerTest {
    
    // Initialize constants and static variables
    private static final String CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String DEFAULT_CLAIM_STATUS = 
        INS_Application_Defaults__mdt.getInstance('INS_Default_CE_Claim_Status')?.INS_Short_Text_Value__c?.trim();
    private static final String DEFAULT_CLAIM_SUB_STATUS = 'Awaiting Additional Information';
    private static final String TEST_CONTACT_FIRST_NAME = 'Test';
    private static final String TEST_CONTACT_LAST_NAME = 'Contact';
    private static final String TEST_CONTACT_EMAIL = 'testcontact@test.com';
    private static final String TEST_EMAIL_MESSAGE_IDENTIFIER = 'E114CC86AA@LO0P265MB5894';
    private static final String TEST_USERNAME = 'instestadmin@company.org';
    
    /**
* @description Test setup method to prepare the necessary data for testing.
*/
    @TestSetup
    private static void setupTestData() {
        // Start the test context
        Test.startTest();
        
        // User Setup
        User testUser = (User) INS_TestDataFactory.createSObject(new User(), 'INS_TestDataFactoryDefaults.AdminUserDefaults');
        testUser.Username = TEST_USERNAME;
        insert testUser;
        
        // Perform an assertion to verify user creation
        Assert.areNotEqual(null, testUser.Id, 'The test user record should have been created.');
        
        // Permission Set Assignment Setup
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Insurance_Claim_CE_Manager_Group' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(
            PermissionSetId = ps.Id,
            AssigneeId = testUser.Id
        );
        insert psa;
        
        // Perform an assertion to verify permission set assignment creation
        Assert.areNotEqual(null, psa.Id, 'The permission set assignment should have been created.');
        
        System.runAs(testUser) {
            // Account Setup
            Account testAccount = (Account) INS_TestDataFactory.createSObject(new Account(), 'INS_TestDataFactoryDefaults.AccountDefaults', true);
            
            // Perform an assertion to verify account creation
            Assert.areNotEqual(null, testAccount.Id, 'The test account record should have been created.');
            
            // Contact Setup
            Contact testContact = (Contact) INS_TestDataFactory.createSObject(new Contact(), 'INS_TestDataFactoryDefaults.ContactDefaults');
            testContact.FirstName = TEST_CONTACT_FIRST_NAME;
            testContact.LastName = TEST_CONTACT_LAST_NAME;
            testContact.Email = TEST_CONTACT_EMAIL;
            insert testContact;
            
            // Perform an assertion to verify contact creation
            Assert.areNotEqual(null, testContact.Id, 'The test contact record should have been created.');
            
            // Claim Setup
            Claim testClaim = (Claim) INS_TestDataFactory.createSObject(new Claim(), 'INS_TestDataFactoryDefaults.CEClaimDefaults');
            testClaim.Status = DEFAULT_CLAIM_STATUS;
            testClaim.INS_Sub_Status__c = DEFAULT_CLAIM_SUB_STATUS;
            testClaim.INS_SLA_Due_Time__c = DateTime.now().addDays(2);
            testClaim.INS_SLA_Paused_Time__c = DateTime.now();
            insert testClaim;
            
            // Perform an assertion to verify claim creation
            Assert.areNotEqual(null, testClaim.Id, 'The test claim record should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the processInboundEmail method in the INS_CE_InboundEmailHandler class for the new claim creation scenario.
*/ 
    @IsTest
    private static void processInboundEmailTestWithNewClaim() {
        // Retrieve a test User record based on the defined username
        User testUser = [SELECT Id, Username FROM User WHERE Username = :TEST_USERNAME LIMIT 1];
        
        // Generate a test inbound email with a generic subject
        Messaging.InboundEmail email = generateTestInboundEmail('New Claim Subject');
        
        // Create a new instance of Messaging.InboundEnvelope for processing
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        
        System.runAs(testUser) {
            // Start the test context
            Test.startTest();
            
            // Execute processInboundEmail method test for a new claim creation
            INS_CE_InboundEmailHandler inboundEmailHandler = new INS_CE_InboundEmailHandler();
            inboundEmailHandler.processInboundEmail(email, envelope);
            
            // End the test context
            Test.stopTest();
            
            // Query the newly created EmailMessage record by its unique message ID
            EmailMessage newEmailMessage = [SELECT Id FROM EmailMessage WHERE MessageIdentifier = :TEST_EMAIL_MESSAGE_IDENTIFIER LIMIT 1];
            
            // Perform an assertion to ensure that a new EmailMessage record was created
            Assert.areNotEqual(null, newEmailMessage.Id, 'A new EmailMessage record should have been created.');
        }
    } // End of processInboundEmailTestWithNewClaim method
    
    /**
* @description Tests the behavior of the processInboundEmail method in the INS_CE_InboundEmailHandler class for the existing claim scenario.
*/ 
    @IsTest
    private static void processInboundEmailTestWithExistingClaim() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Retrieve a test User record based on the defined username
        User testUser = [SELECT Id, Username FROM User WHERE Username = :TEST_USERNAME LIMIT 1];
        
        // Generate a test inbound email that references the existing Claim by name in the subject
        Messaging.InboundEmail email = generateTestInboundEmail('Claim: ' + testClaim.Name);
        
        // Create a new instance of Messaging.InboundEnvelope for processing
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        
        System.runAs(testUser) {
            // Start the test context
            Test.startTest();
            
            // Execute processInboundEmail method test for the existing claim scenario
            INS_CE_InboundEmailHandler inboundEmailHandler = new INS_CE_InboundEmailHandler();
            inboundEmailHandler.processInboundEmail(email, envelope);
            
            // End the test context
            Test.stopTest();
            
            // Query the newly created EmailMessage record related to the test claim
            EmailMessage relatedEmailMessage = [SELECT Id FROM EmailMessage WHERE RelatedToId = :testClaim.Id LIMIT 1];
            
            // Perform an assertion to ensure that a new EmailMessage record was created and linked to the existing claim
            Assert.areNotEqual(null, relatedEmailMessage.Id, 'A new EmailMessage record should have been created and linked to the existing claim.');
        }
    } // End of processInboundEmailTestWithExistingClaim method
    
    /**
* @description Tests the behavior of the processInboundEmail method in the INS_CE_InboundEmailHandler class with an inbound email containing message references.
*/ 
    @IsTest
    private static void processInboundEmailTestWithEmailReferences() {
        // Retrieve a test Claim record based on the defined record type developer name
        Claim testClaim = [SELECT Id, Name FROM Claim WHERE RecordType.DeveloperName = :CE_CLAIM_RECORD_TYPE_DEVELOPER_NAME LIMIT 1];
        
        // Retrieve a test User record based on the defined username
        User testUser = [SELECT Id, Username FROM User WHERE Username = :TEST_USERNAME LIMIT 1];
        
        System.runAs(testUser) {
            // Start the test context
            Test.startTest();
            
            // Email Message Setup
            EmailMessage testEmailMessage = new EmailMessage(
                ToAddress = 'emailtest@toexample.com',
                FromAddress = TEST_CONTACT_EMAIL,
                FromName = TEST_CONTACT_FIRST_NAME + ' ' + TEST_CONTACT_LAST_NAME,
                Subject = 'Original Email',
                Status = '3',
                HtmlBody = '<html><body><b>Initial email content</b></body></html>',
                Incoming= True,
                TextBody = 'Initial email content',
                RelatedToId = testClaim.Id,
                MessageIdentifier = TEST_EMAIL_MESSAGE_IDENTIFIER
            );
            insert testEmailMessage; // Insert a mock EmailMessage that will be referenced
            
            // Email Message Relation Setup
            EmailMessageRelation testEmailMessageRelation = new EmailMessageRelation(
                EmailMessageId = testEmailMessage.Id,
                RelationAddress = TEST_CONTACT_EMAIL,
                RelationType = 'FromAddress'
            );
            insert testEmailMessageRelation; // Insert new Email Message Relation for ID of the sender
            
            // Generate an inbound reply that references the original message
            Messaging.InboundEmail email = generateTestInboundEmail('Reply Subject');
            email.references = new List<String>{TEST_EMAIL_MESSAGE_IDENTIFIER};
                
            // Create a new instance of Messaging.InboundEnvelope for processing
            Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
            
            // Execute processInboundEmail method test with an inbound email containing message references
            INS_CE_InboundEmailHandler inboundEmailHandler = new INS_CE_InboundEmailHandler();
            inboundEmailHandler.processInboundEmail(email, envelope);
            
            // End the test context
            Test.stopTest();
            
            // Query all EmailMessage records related to the test claim
            List<EmailMessage> emailMessages = [SELECT Id FROM EmailMessage WHERE RelatedToId = :testClaim.Id];
            
            // Perform an assertion to ensure that the original and reply EmailMessage records were linked to the existing claim
            Assert.areEqual(2, emailMessages.size(), 'The original and reply EmailMessage records should have been linked to the existing claim.');
        }
    } // End of processInboundEmailTestWithEmailReferences method
    
    /**
* @description Tests the behavior of the all methods in the INS_CE_InboundEmailHandler class when null input(s) are provided.
*/ 
    @IsTest
    private static void inboundEmailMethodsWithNullInputTest() {
        // Execute createClaimAndRelatedRecords method with a null input
        INS_CE_InboundEmailHandler inboundEmailHandler = new INS_CE_InboundEmailHandler();
        inboundEmailHandler.createClaimAndRelatedRecords(null);
        
        // Execute getClaimIdFromThreadingTokens method with a null input
        Id claimId = inboundEmailHandler.getClaimIdFromThreadingTokens(null);
        
        // Perform an assertion to ensure that the returned ID is null for a null input
        Assert.areEqual(null, claimId, 'The returned ID should be null for a null input.');
        
        // Execute retrieveClaim method with a null input
        List<Claim> claims = inboundEmailHandler.retrieveClaim(null);
        
        // Perform an assertion to ensure that the returned list is null for a null input
        Assert.areEqual(null, claims, 'The returned list should be null for a null input.');
        
        // Execute processNewClaim method with a null input
        inboundEmailHandler.processNewClaim(null);
        
        // Execute processExistingClaim method with null inputs
        inboundEmailHandler.processExistingClaim(null, null);
        
        // Execute insertAttachments method with null inputs
        inboundEmailHandler.insertAttachments(null, null);
        
        // Execute generateContentVersions method with a null input
        List<ContentVersion> contentVersionList = inboundEmailHandler.generateContentVersions(null);
        
        // Perform an assertion to ensure that the returned list is null for a null input
        Assert.areEqual(null, contentVersionList, 'The returned list should be null for a null input.');
        
        // Execute processBinaryAttachment method with null inputs
        Long totalBytes = inboundEmailHandler.processBinaryAttachment(null, null, 0);
        
        // Perform an assertion to ensure that the returned value matches the expected total bytes for null inputs
        Assert.areEqual(0, totalBytes, 'The returned value should match the expected total bytes for null inputs.');
        
        // Execute processTextAttachment method with null inputs
        totalBytes = null;
        totalBytes = inboundEmailHandler.processTextAttachment(null, null, 0);
        
        // Perform an assertion to ensure that the returned value matches the expected total bytes for null inputs
        Assert.areEqual(0, totalBytes, 'The returned value should match the expected total bytes for null inputs.');
        
        // Execute extractFileExtension method with a null input
        String fileExtension = INS_CE_InboundEmailHandler.extractFileExtension(null);
        
        // Perform an assertion to ensure that the returned file extension is null for a null input
        Assert.areEqual(null, fileExtension, 'The returned file extension should be null for a null input.');
        
        // Execute isValidAttachment method with null inputs
        Boolean isValidAttachment = INS_CE_InboundEmailHandler.isValidAttachment(null, null, 0);
        
        // Perform an assertion to ensure that the attachment is considered invalid for null inputs
        Assert.areEqual(false, isValidAttachment, 'The attachment should be considered invalid for null inputs.');
        
        // Execute isValidMime method with null inputs
        Boolean isValidMime = INS_CE_InboundEmailHandler.isValidMime(null);
        
        // Perform an assertion to ensure that the returned value is true for a null input
        Assert.areEqual(true, isValidMime, 'The returned value should be true for a null input.');
        
        // Execute createContentDocumentLinks method with null inputs
        inboundEmailHandler.createContentDocumentLinks(null, null);
        
        // Execute createEmailMessage method with null inputs
        inboundEmailHandler.createEmailMessage(null, null, null);
        
        // Execute getClientThreadIdentifier method with a null input
        String clientThreadIdentifier = inboundEmailHandler.getClientThreadIdentifier(null);
        
        // Perform an assertion to ensure that the returned client thread identifier is null for a null input
        Assert.areEqual(null, clientThreadIdentifier, 'The returned client thread identifier should be null for a null input.');
        
        // Execute extractClaimReference method with a null input
        String claimReference = inboundEmailHandler.extractClaimReference(null);
        
        // Perform an assertion to ensure that the claim reference is null for a null input
        Assert.areEqual(null, claimReference, 'The returned claim reference should be null for a null input.');
    } // End of inboundEmailMethodsWithNullInputTest method
    
    /**
* @description Generates an instance of Messaging.InboundEmail (InboundEmail) to represent an incoming email.
* 
* @param subject - The subject line for the email.
* @return Messaging.InboundEmail - An instance of Messaging.InboundEmail with predefined properties.
*/
    private static Messaging.InboundEmail generateTestInboundEmail(String subject) {
        // Create a new instance of Messaging.InboundEmail to represent an incoming email
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        
        // Generate a binary attachments
        List<Messaging.InboundEmail.BinaryAttachment> binaryAttachments = new List<Messaging.InboundEmail.BinaryAttachment>();
        for (Integer i = 0; i < 3; i++) {
            Messaging.InboundEmail.BinaryAttachment binaryAttachment = new Messaging.InboundEmail.BinaryAttachment();
            binaryAttachment.fileName = 'sample' + (i == 0 ? '.pdf' : '.xyz');
            binaryAttachment.body = Blob.valueOf((i == 1 ? '' : 'Sample content'));
            binaryAttachments.add(binaryAttachment);
        }
        
        // Generate a plain text attachments
        List<Messaging.InboundEmail.TextAttachment> textAttachments = new List<Messaging.InboundEmail.TextAttachment>();
        for (Integer i = 0; i < 3; i++) {
            Messaging.InboundEmail.TextAttachment textAttachment = new Messaging.InboundEmail.TextAttachment();
            textAttachment.fileName = 'note' + (i == 0 ? '.txt' : '.xyz');
            textAttachment.body = (i == 1 ? '' : 'text note');
            textAttachments.add(textAttachment);
        }
        
        // Populate core email fields
        email.subject = subject;
        email.fromAddress = TEST_CONTACT_EMAIL;
        email.fromName = TEST_CONTACT_FIRST_NAME + ' ' + TEST_CONTACT_LAST_NAME;
        email.toAddresses = new List<String>{'emailservice@test.com'};
        email.htmlBody = '<html><body><b>Test Email</b></body></html>';
        email.plainTextBody = 'Test Email';
        email.binaryAttachments = binaryAttachments;
        email.textAttachments = textAttachments;
        email.messageId = TEST_EMAIL_MESSAGE_IDENTIFIER;
        
        // Populate header details
        email.headers = (List<Messaging.InboundEmail.Header>) JSON.deserialize(
            '[{"name": "Return-Path", "value": "testcontact@test.com"}, {"name": "thread-index", "value": "AE57B578U6O887J89N689N689N68J688J6"}]',
            List<Messaging.InboundEmail.Header>.class
        );
        
        // Return the generated inbound email
        return email;
    } // End of generateTestInboundEmail method
}