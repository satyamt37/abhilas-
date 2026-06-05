/**=================================================================
* @name: INS_ClaimEmailNotificationQueueableTest
* @author: Toluwani Aina-Badejo
* @date: 14th March 2025
* @description: Test class for INS_ClaimEmailNotificationQueueable.
*
* Date  Modified   Modified By            Description of the update
  14 Mar 2025      Toluwani Aina-Badejo   Created
====================================================================*/

@IsTest
public class INS_ClaimEmailNotificationQueueableTest {
    
    // Initialize constants and static variables
    private static final String EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME = 
        INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim();
    private static final String FPD_NO_REPLY_EMAIL_ADDRESS = 'fpdnoreply@cat.com';
    public static final Integer TEST_BATCH_SIZE = 4;
    
    /**
* @description Test setup method to prepare the necessary data for testing.
*/
    @TestSetup
    private static void setupTestData() {
        // Start the test context
        Test.startTest();
        
        // User Setup
        User testUser = (User) INS_TestDataFactory.createSObject(new User(), 'INS_TestDataFactoryDefaults.AdminUserDefaults', true);
        
        // Perform an assertion to verify user creation
        Assert.areNotEqual(null, testUser.Id, 'The test user record should have been created.');
        
        System.runAs(testUser) {
            // Claim Setup
            List<SObject> sObjectList = INS_TestDataFactory.createSObjectList(new Claim(), TEST_BATCH_SIZE, 'INS_TestDataFactoryDefaults.EPPClaimDefaults');
            List<Claim> claims = new List<Claim>();
            for (Integer i = 0; i < sObjectList.size(); i++) {
                Claim newClaim = (Claim) sObjectList[i];
                newClaim.Status = (i == 0 ? 'In Progress' : 'New');
                claims.add(newClaim);
            }
            insert claims;
            
            // Perform an assertion to verify claim creation
            Boolean allClaimIdsExist = claims[0].Id != null && claims[1].Id != null && claims[2].Id != null && claims[3].Id != null;
            Assert.areEqual(true, allClaimIdsExist, 'The test claims should have been created.');
        }
        
        // End the test context
        Test.stopTest();
    } // End of setupTestData method
    
    /**
* @description Tests the behavior of the execute method in the INS_ClaimEmailNotificationQueueable class
*              when the 'sendEppClaimCreationEmails' method is called.
*/
    @IsTest
    private static void sendEppClaimCreationEmailsMethodTest() {
        // Retrieve test Claim records based on the defined record type developer name
        List<Claim> claims = [
            SELECT Id, Name, Status, INS_Dealer_Claim__c,
            INS_Dealer_Code__c,OwnerId, Owner.ProfileId,
            RecordTypeId
            FROM Claim
            WHERE RecordType.DeveloperName = :EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME
        ];
        
        // Retrieve Email Template
        String claimCreatedEmailTemplateDevName = 
            INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Created_Email_Tmpl_Dev_Name')?.INS_Short_Text_Value__c?.trim();
        List<EmailTemplate> emailTemplates = INS_Utils.getEmailTemplatesByDeveloperNames(new List<String>{claimCreatedEmailTemplateDevName});
        
        // Retrieve Organisation-Wide Email Address
        List<OrgWideEmailAddress> orgWideEmailAddresses = INS_Utils.getOrgWideEmailAddressesByAddresses(new List<String>{FPD_NO_REPLY_EMAIL_ADDRESS});
        
        // Create new instances of ClaimDetails and EmailDetails to prepare data for the email notification job
        INS_ClaimEmailNotificationQueueable.claimDetails claimDetails = new INS_ClaimEmailNotificationQueueable.claimDetails(
            claims,
            INS_ClaimEmailNotificationQueueable.EmailAction.EPP_CLAIM_NEW
        );
        INS_ClaimEmailNotificationQueueable.emailDetails emailDetails = new INS_ClaimEmailNotificationQueueable.emailDetails(
            emailTemplates[0],
            orgWideEmailAddresses[0].Id,
            new List<String>{UserInfo.getUserId()}
        );
        
        // Start the test context
        Test.startTest();
        
        // Enqueue the INS_ClaimEmailNotificationQueueable job to test the sendEppClaimCreationEmails method
        Id jobId = System.enqueueJob(new INS_ClaimEmailNotificationQueueable(claimDetails, emailDetails, TEST_BATCH_SIZE));
        
        // End the test context
        Test.stopTest();
        
        // Retrieve the job details from AsyncApexJob to verify execution
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id = :jobId LIMIT 1];
        
        // Perform an assertion to ensure that the job completed successfully
        Assert.areEqual('Completed', job.Status, 'The job should have been completed.');
    } // End of sendEppClaimCreationEmailsMethodTest method
    
    /**
* @description Tests the behavior of the execute method in the INS_ClaimEmailNotificationQueueable class
*              when the 'sendEppClaimResubmissionEmails' method is called.
*/
    @IsTest
    private static void sendEppClaimResubmissionEmailsMethodTest() {
        // Retrieve test Claim records based on the defined record type developer name
        List<Claim> claims = [
            SELECT Id, Name, Status, INS_Dealer_Claim__c,
            INS_Dealer_Code__c,OwnerId, Owner.ProfileId,
            RecordTypeId
            FROM Claim
            WHERE RecordType.DeveloperName = :EPP_CLAIM_RECORD_TYPE_DEVELOPER_NAME
        ];
        
        // Retrieve Email Template
        String resubmittedClaimEmailTemplateDevName = 
            INS_Application_Defaults__mdt.getInstance('INS_EPP_Resub_CLM_Email_Tmpl_Dev_Name')?.INS_Short_Text_Value__c?.trim();
        List<EmailTemplate> emailTemplates = INS_Utils.getEmailTemplatesByDeveloperNames(new List<String>{resubmittedClaimEmailTemplateDevName});
        
        // Retrieve Organisation-Wide Email Address
        List<OrgWideEmailAddress> orgWideEmailAddresses = INS_Utils.getOrgWideEmailAddressesByAddresses(new List<String>{FPD_NO_REPLY_EMAIL_ADDRESS});
        
        // Create new instances of ClaimDetails and EmailDetails to prepare data for the email notification job
        INS_ClaimEmailNotificationQueueable.claimDetails claimDetails = new INS_ClaimEmailNotificationQueueable.claimDetails(
            claims,
            INS_ClaimEmailNotificationQueueable.EmailAction.EPP_CLAIM_RESUBMITTED_BY_DEALER
        );
        INS_ClaimEmailNotificationQueueable.emailDetails emailDetails = new INS_ClaimEmailNotificationQueueable.emailDetails(
            emailTemplates[0],
            orgWideEmailAddresses[0].Id,
            null
        );
        
        // Start the test context
        Test.startTest();
        
        // Enqueue the INS_ClaimEmailNotificationQueueable job to test the sendEppClaimResubmissionEmails method
        Id jobId = System.enqueueJob(new INS_ClaimEmailNotificationQueueable(claimDetails, emailDetails, TEST_BATCH_SIZE));
        
        // End the test context
        Test.stopTest();
        
        // Retrieve the job details from AsyncApexJob to verify execution
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id = :jobId LIMIT 1];
        
        // Perform an assertion to ensure that the job completed successfully
        Assert.areEqual('Completed', job.Status, 'The job should have been completed.');
    } // End of sendEppClaimResubmissionEmailsMethodTest method
    
    /**
* @description Tests the behavior of the all methods in the INS_ClaimEmailNotificationQueueable class when null input(s) are provided.
*/
    @IsTest
    private static void claimEmailNotificationQueueableMethodsWithNullInputTest() {
        // Create a new INS_ClaimEmailNotificationQueueable instance using the default constructor
        INS_ClaimEmailNotificationQueueable queueableJob = new INS_ClaimEmailNotificationQueueable();
        
        // Execute executeEmailAction method with null inputs
        queueableJob.executeEmailAction(null, null, null);
        
        // Execute sendEppClaimCreationEmails method with null inputs
        queueableJob.sendEppClaimCreationEmails(null, null);
        
        // Execute sendEppClaimResubmissionEmails method with null inputs
        queueableJob.sendEppClaimResubmissionEmails(null, null, null);
        
        // Execute groupClaimsByOwner method with null inputs
        Map<Id, List<Claim>> ownerClaimMap = queueableJob.groupClaimsByOwner(null, null);
        
        // Perform an assertion to ensure that an empty map is returned for null inputs
        Assert.areEqual(true, ownerClaimMap.isEmpty(), 'An empty map should be returned for null inputs.');
        
        // Execute generateEmail method with null inputs
        Messaging.SingleEmailMessage mail = queueableJob.generateEmail(null, null);
        
        // Perform an assertion to ensure that the returned value is null for null inputs
        Assert.areEqual(null, mail, 'The returned value should be null for null inputs.');
        
        // Start the test context
        Test.startTest();
        
        // Enqueue the INS_ClaimEmailNotificationQueueable job with null inputs
        Id jobId = System.enqueueJob(new INS_ClaimEmailNotificationQueueable(null, null, TEST_BATCH_SIZE));
        
        // End the test context
        Test.stopTest();
        
        // Retrieve the job details from AsyncApexJob to verify execution
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id = :jobId LIMIT 1];
        
        // Perform an assertion to ensure that the job completed successfully
        Assert.areEqual('Completed', job.Status, 'The job should have been completed.');
    } // End of claimEmailNotificationQueueableMethodsWithNullInputTest method
}