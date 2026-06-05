/*
*********************************************************
Apex Class Name    : GC_MCEmailHelperTest
Created Date       : September 15, 2025
@description       : Test class for GC_MC_EmailHelper
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   09-15-2025   Karl Houseknecht         Initial Version
2.0   01-07-2026   Karl Houseknecht         Secondary Related Record Functionality
*********************************************************
*/
@isTest
public with sharing class GC_MCEmailHelperTest {
    
    @isTest
    public static void gcEmailFlowHandlerTest(){
        User testUser = createRunAsUser();
        system.runAs(testUser){
            Account accountRecord = createAccount(); 
            Account secondaryAccountRecord = createAccount();
            Contact contactRecord = createContact(accountRecord.id);

            List<GC_MCEmailFlowHandler.EmailInfo> emailInfos = new List<GC_MCEmailFlowHandler.EmailInfo>();
            GC_MCEmailFlowHandler.EmailInfo emailInfo = new GC_MCEmailFlowHandler.EmailInfo();
            emailInfos.add(emailInfo);
            emailInfo.contactId = contactRecord.Id;
            emailInfo.relatedRecordId = contactRecord.Id;
            emailInfo.secondaryRelatedRecordId = secondaryAccountRecord.Id;
            emailInfo.source = 'GC_MCEmailHelperTest.sendEmailTest';
            emailInfo.templateName = 'UNIT_TEST_TEMPLATE';

            GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
            Test.setMock(HttpCalloutMock.class, mock);

            test.startTest();
            GC_MCEmailFlowHandler.sendEmail(emailInfos);
            test.stopTest();
        }
    }

    @isTest
    public static void sendEmailPETest(){
        User testUser = createRunAsUser();
        List<Database.SaveResult> results;
        
        system.runAs(testUser){
            Account accountRecord = createAccount(); 
            Account secondaryAccountRecord = createAccount();
            Contact contactRecord = createContact(accountRecord.id);

            List<GC_MCEmailFlowHandler.EmailInfo> emailInfos = new List<GC_MCEmailFlowHandler.EmailInfo>();
            GC_MCEmailFlowHandler.EmailInfo emailInfo = new GC_MCEmailFlowHandler.EmailInfo();
            emailInfos.add(emailInfo);
            emailInfo.contactId = contactRecord.Id;
            emailInfo.relatedRecordId = contactRecord.Id;
            emailInfo.secondaryRelatedRecordId = secondaryAccountRecord.Id;
            emailInfo.source = 'GC_MCEmailHelperTest.sendEmailTest';
            emailInfo.templateName = 'UNIT_TEST_TEMPLATE';

            GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
            Test.setMock(HttpCalloutMock.class, mock);
        
            test.startTest();
            results = GC_MCEmailHelper.sendEmail(emailInfos);
            test.stopTest();
        }

        system.assertEquals(1, results.size(), 'Should have published 1 platform event');
        system.assertEquals(true, results[0].isSuccess(), 'Should be a successful publish');

    }

    @IsTest
    public static void sendEmailPEExceptionTest(){
        //passing a null emailInfo list should generate an exception in sendEmail()
        GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
        Test.setMock(HttpCalloutMock.class, mock);

        User testUser = createRunAsUser();
        list<Database.SaveResult> results;

        system.runAs(testUser){
            test.startTest();
            results = GC_MCEmailHelper.sendEmail(null);
            test.stopTest();
        }

        system.assertEquals(null, results, 'Results should be null for this exception scenario');
    }

    @isTest
    public static void createEmailRecordsTest(){
        User testUser = createRunAsUser();
        Contact contactRecord;
        Account accountRecord;
        Account secondaryAccountRecord;
        MC_Email__e event;
        system.runAs(testUser){
            accountRecord = createAccount(); 
            secondaryAccountRecord = createAccount();
            contactRecord = createContact(accountRecord.id);

            event = new MC_Email__e();
            event.Contact_Key__c = contactRecord.id;
            event.Record_Id__c = contactRecord.id;
            event.Secondary_Record_Id__c = secondaryAccountRecord.Id;
            event.Template_Name__c = 'UNIT_TEST_TEMPLATE';
            event.Source__c = 'GC_MCEmailHelperTest.createEmailRecordsTest';

            GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
            Test.setMock(HttpCalloutMock.class, mock);

            test.startTest();
            GC_MCEmailHelper.createEmailRecords(event);
            test.stopTest();
        }

        MC_Email_Message__c record = [select id, 
                                        EventUuid__c, 
                                        EventDefinitionKey__c, 
                                        EventInstanceId__c,
                                        ContactKey__c,
                                        Data__c,
                                        Error_Message__c,
                                        Error_Code__c,
                                        Attempts__c,
                                        Last_Attempt_Date__c,
                                        Source__c,
                                        Template_Name__c,
                                        Record_Id__c,
                                        Secondary_Record_Id__c
                                        from MC_Email_Message__c WITH SYSTEM_MODE LIMIT 1];
        
        Boolean isSandbox = [SELECT IsSandbox FROM Organization AS SYSTEM LIMIT 1].isSandbox;
        GC_MC_Email_Template__mdt template = GC_MCEmailHelper.getEmailTemplate(event.Template_Name__c);
        
        system.assertEquals(contactRecord.id, record.ContactKey__c, 'ContactKey__c should be same as event');
        system.assertEquals(contactRecord.id, record.Record_Id__c, 'Record_Id__c should be same as event');
        system.assertEquals(secondaryAccountRecord.id, record.Secondary_Record_Id__c, 'Secondary_Record_Id__c should be same as event');
        system.assertEquals(event.Template_Name__c, record.Template_Name__c, 'Template_Name__c should be same as event');
        system.assertEquals(event.Source__c, record.Source__c, 'Source__c should be same as event');
        
        if(isSandbox){
            system.assertEquals(template.EventDefinitionKeyDev__c, record.EventDefinitionKey__c, 'Template_Name__c should be same as event');
        }
        else{
            system.assertEquals(template.EventDefinitionKey__c, record.EventDefinitionKey__c, 'Template_Name__c should be same as event');
        }
        
        Map<string, object> dataMap = (Map<string, object>)JSON.deserializeUntyped(record.Data__c);
        system.assertEquals(contactRecord.FirstName, dataMap.get('firstName'), 'firstName should be same as Contact.FirstName');
        system.assertEquals(accountRecord.Name, dataMap.get('accountName'), 'accountName should be same as Account.Name');
        system.assertEquals(secondaryAccountRecord.Name, dataMap.get('secondaryAccountName'), 'secondaryAccountRecord should be same as secondaryAccountRecord.Name');

        system.assertEquals(1, record.Attempts__c, 'There should be only 1 attempt');
        system.assertNotEquals(null, record.Last_Attempt_Date__c, 'Last_Attempt_Date__c should be populated');
        system.assertEquals('GC_MCEmailHelperTest.createEmailRecordsTest', record.Source__c, 'Source should be correct');
        system.assertEquals(null, record.Error_Code__c, 'Response error code should be null');
        system.assertEquals(null, record.Error_Message__c, 'Response error message should be null');
        system.assertNotEquals(null, record.EventInstanceId__c, 'Response EventInstanceId__c should not be null'); 
    }

    @IsTest
    public static void createEmailRecordsErrorTest(){
        //error code and message should be returned in the response
        User testUser = createRunAsUser();
        system.runAs(testUser){
            Account accountRecord = createAccount(); 
            Account secondaryAccountRecord = createAccount();
            Contact contactRecord = createContact(accountRecord.id);
            contactRecord.FirstName = 'startEmailJourneyErrorTest';
            update contactRecord;

            MC_Email__e event = new MC_Email__e();
            event.Contact_Key__c = contactRecord.id;
            event.Record_Id__c = contactRecord.id;
            event.Secondary_Record_Id__c = secondaryAccountRecord.Id;
            event.Template_Name__c = 'UNIT_TEST_TEMPLATE';
            event.Source__c = 'GC_MCEmailHelperTest.createEmailRecordsErrorTest';

            GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
            Test.setMock(HttpCalloutMock.class, mock);

            test.startTest();
            GC_MCEmailHelper.createEmailRecords(event);
            test.stopTest();
        }
        
        MC_Email_Message__c record = [select id, Error_Code__c, EventInstanceId__c, Error_Message__c from MC_Email_Message__c LIMIT 1];
        system.assertNotEquals(null, record.Error_Code__c, 'Response error code should not be null');
        system.assertNotEquals(null, record.Error_Message__c, 'Response error message should not be null');
        system.assertEquals(null, record.EventInstanceId__c, 'Response EventInstanceId__c should be null');
    }

    @isTest
    public static void createEmailRecordsExceptionTest(){
        //sending a null contact key will create an error
        //no record will get inserted
        User testUser = createRunAsUser();
        system.runAs(testUser){
            Account accountRecord = createAccount(); 
            Account secondaryAccountRecord = createAccount();
            Contact contactRecord = createContact(accountRecord.id);

            MC_Email__e event = new MC_Email__e();
            event.Contact_Key__c = null;
            event.Record_Id__c = contactRecord.id;
            event.Secondary_Record_Id__c = secondaryAccountRecord.Id;
            event.Template_Name__c = 'UNIT_TEST_TEMPLATE';
            event.Source__c = 'GC_MCEmailHelperTest.createEmailRecordsErrorTest';

            GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
            Test.setMock(HttpCalloutMock.class, mock);

            test.startTest();
            GC_MCEmailHelper.createEmailRecords(null);
            test.stopTest();
        }
       
        List<MC_Email_Message__c> records = [select id, Error_Code__c, EventInstanceId__c, Error_Message__c from MC_Email_Message__c LIMIT 1];
        system.assertEquals(0, records.size(), 'No record should have been created');
    }

    @isTest
    public static void startEmailJourneyExceptionTest(){
        //Throwing an exception from the calloutmock to test the catch block
        User testUser = createRunAsUser();
        Account accountRecord;
        Account secondaryAccountRecord;
        Contact contactRecord;

        system.runAs(testUser){
            accountRecord = createAccount(); 
            secondaryAccountRecord = createAccount();
            contactRecord = createContact(accountRecord.id);
            MC_Email_Message__c message = new MC_Email_Message__c();
            message.ContactKey__c = contactRecord.id;
            message.EventDefinitionKey__c = 'test';
            message.Template_Name__c = 'UNIT_TEST_TEMPLATE';
            message.data__c = '{"numberEmployees":1000,"accountName":"Edge Communications","firstName":"startEmailJourneyExceptionTest"}';
            message.Record_Id__c = contactRecord.id;
            message.Secondary_Record_Id__c = secondaryAccountRecord.Id;
            message.Source__c = 'createEmailJourneyExceptionTest';
            message.Sending_User__c = UserInfo.getUserId();
        
            GC_MCEventsAPIHttpCalloutMock mock = new GC_MCEventsAPIHttpCalloutMock();
            Test.setMock(HttpCalloutMock.class, mock);

            test.startTest();
            insert as system message;
            test.stopTest();
        }

        MC_Email_Message__c record = [select id, Error_Code__c, EventInstanceId__c, Error_Message__c from MC_Email_Message__c LIMIT 1];
        system.assertNotEquals(null, record.Error_Code__c, 'Record error code should not be null');
        system.assertNotEquals(null, record.Error_Message__c, 'Record error message should not be null');
    }

    @isTest
    public static void getFieldValueTest(){
        Account account = createAccount();
        object parentName;
        object testAccountName;
        Account testAccount;

        test.startTest();
        testAccount = [select id, name, parent.name from account where id = :account.id WITH SYSTEM_MODE limit 1];
        parentName = GC_MCEmailHelper.getFieldValue('parent.name', testAccount);
        testAccountName = GC_MCEmailHelper.getFieldValue('name', testAccount);
        test.stopTest();

        system.assertEquals(null, parentName, 'The account.parent.name should be null');
        system.assertEquals(account.name, testAccountName, 'Account.name should be same as in the test record');
    }

    private static Account createAccount(){
        Account record = new Account();
        record.name = generateRandomString(10);  
        record.NumberOfEmployees = 10;
        record.ownerid = UserInfo.getUserId();
        insert as system record;
        return record;
    }

    private static Contact createContact(Id accountId){
        Contact record = new Contact();
        record.AccountId = accountId;
        record.lastname = generateRandomString(10);
        record.FirstName = generateRandomString(10);
        record.email = generateRandomEmail();
        record.ownerid = UserInfo.getUserId();
        insert as system record;
        return record;
    }

    // Generates a random alphanumeric string of a given length
    private static String generateRandomString(Integer length) {
        final String chars = 'abcdefghijklmnopqrstuvwxyz';
        String result = '';
        while (result.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            result += chars.substring(idx, idx+1);
        }
        return result;
    }

    // Generates a globally random email address
    private static String generateRandomEmail() {
        String localPart = generateRandomString(16);  
        String domain = generateRandomString(12);    
        String tld = 'com'; 
        return localPart + '@' + domain + '.' + tld;
    }

    private static integer createRandomNumber(integer length){
        return integer.valueOf(math.random() * integer.valueOf(math.pow(10,double.valueOf(length - 1))));
    }

    private static User createRunAsUser(){
        Id profileId = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1].id;
        Account runAsAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact runAsContact =  GC_OCA_TestDataGenerator.createContact(runAsAccount);
        string emailAddress = generateRandomEmail();
        
        User testUser = new User(
            Username = emailAddress,
            ProfileId = profileId,
            Contactid = runAsContact.id,
            Alias = generateRandomString(8),
            Email = emailAddress,
            EmailEncodingKey = 'UTF-8',
            LastName = generateRandomString(10),
            FirstName = generateRandomString(10),
            CommunityNickname = generateRandomString(8),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = emailAddress
        );
        insert testUser;
        return testUser;
    }

    /*
    *********************************************************
    Apex Class Name    : GC_MCEventsAPIHttpCalloutMock
    Created Date       : September 22, 2025
    @description       : Callout mock for GC_MCEmailHelper.callMCEventsAPI()
    @author            : Karl Houseknecht
    Modification Log:
    Ver   Date         Author                   Modification
    1.0   09-11-2025   Karl Houseknecht         Initial Version
    *********************************************************
    */
    private with sharing class GC_MCEventsAPIHttpCalloutMock implements HttpCalloutMock{
        public HTTPResponse respond(HTTPRequest request) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            GC_MCEmailHelper.EventResponse eventResponse = new GC_MCEmailHelper.EventResponse();

        if(request.getBody().contains('startEmailJourneyErrorTest')){
                eventResponse.errorcode = 10000;
                eventResponse.message = 'There was an error';
                response.setStatusCode(400); 
            }
            else if(request.getBody().contains('startEmailJourneyExceptionTest')){
                throw new GC_Exception();
            }
            else{
                eventResponse.eventInstanceId = UUID.randomUUID().toString();
                response.setStatusCode(201); 
            }

            response.setBody(JSON.serialize(eventResponse)); 
            
            return response;
        }
    }
}