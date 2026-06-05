/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   11-13-2025
 *  @description    :   This is the test class for GC_CA_Web_TSYS_GetAccountStatus
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * NOV 13 2025      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

@IsTest
public with sharing class GC_CA_Web_TSYS_GetAccountStatusTest {
    @TestSetup static void setup() {
        Account userAccount = new Account();
        userAccount.Name = 'userAccount';
        userAccount.AccountNumber = '54545';
        insert userAccount;        

        Contact contact = new Contact(
            lastname='testing',
            firstname='apex',
            AccountId = userAccount.Id,
            Email = 'card_test@cat.com.invalid');
        insert contact;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;  
        User testUser = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'es_MX',
            LanguageLocaleKey = 'es_MX',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'MX',
            Portal_Locale__c = 'es_MX',
            FPD_Division__c='Support',
            FPD_Office__c='Support');
        insert testUser;

        Account customerAccount = new Account();
        customerAccount.Name = 'test';
        customerAccount.AccountNumber = '12345';
        customerAccount.Account_AR_Country__c = 'MX';
        customerAccount.OwnerId = testUser.Id;
        insert customerAccount;
    }

    @IsTest
    static void testGetAccountStatusSuccess(){
        GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse accStatusResponse = new GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse();

        GC_CA_Web_TSYS_GetAccountStatus.Identifiers identifiers = new GC_CA_Web_TSYS_GetAccountStatus.Identifiers();
        identifiers.customerId = 'cust123';
        identifiers.accountId = '12345';
        identifiers.cardLast4 = '1234';
        identifiers.uniqueId = '12123';
        accStatusResponse.identifiers = identifiers;

        GC_CA_Web_TSYS_GetAccountStatus.Status status = new GC_CA_Web_TSYS_GetAccountStatus.Status();
        status.reason = 'LEGAL_STATUS_REASON';
        status.description = 'description123';
        status.code = 'code123';
        List<GC_CA_Web_TSYS_GetAccountStatus.Status> statuses = new List<GC_CA_Web_TSYS_GetAccountStatus.Status>{status};
        accStatusResponse.status = statuses;

        String responseString = JSON.serialize(accStatusResponse);

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '12345');
        paramMap.put('accountCountry', 'MX');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        User usr = getTestUser();
        assignPermissionSet(usr.Id);
        
        Test.startTest();
            System.runAs(usr){
                GC_CA_Web_TSYS_GetAccountStatus.WebResponse webResponse = GC_CA_Web_TSYS_GetAccountStatus.getAccountStatus(paramMap);
                Assert.areEqual(responseString, webResponse.response, 'Response body is incorrect');
                Assert.areEqual(true, webResponse.isSuccess, 'Response status incorrect');
            }
        Test.stopTest();
    }

    @IsTest
    static void testGetAccountStatusFailure(){
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('500');
        response.setStatusCode(500);
        response.setBody('forceExceptionABC123');

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '12345');
        paramMap.put('accountCountry', 'MX');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        User usr = getTestUser();
        assignPermissionSet(usr.Id);
        
        Test.startTest();
            System.runAs(usr){
                GC_CA_Web_TSYS_GetAccountStatus.WebResponse webResponse = GC_CA_Web_TSYS_GetAccountStatus.getAccountStatus(paramMap);
                Assert.areEqual(false, webResponse.isSuccess, 'Response status incorrect');
                Assert.areEqual('Error in tsys connection', webResponse.message, 'Response message incorrect');
            }
        Test.stopTest();
    }

    @IsTest
    static void testGetAccountStatusFailureTwo(){
        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '11111');
        paramMap.put('accountCountry', 'MX');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        User usr = getTestUser();
        assignPermissionSet(usr.Id);
        
        Test.startTest();
            System.runAs(usr){
                GC_CA_Web_TSYS_GetAccountStatus.WebResponse webResponse = GC_CA_Web_TSYS_GetAccountStatus.getAccountStatus(paramMap);
                Assert.isNull(webResponse, 'Response should be null');
            }
        Test.stopTest();
    }

    @IsTest
    static void testGetAccountStatusFailureThree(){
        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', true); //Setting true here to force an exception
        paramMap.put('accountCountry', 'MX');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        User usr = getTestUser();
        assignPermissionSet(usr.Id);
        
        Test.startTest();
            System.runAs(usr){
                GC_CA_Web_TSYS_GetAccountStatus.WebResponse webResponse = GC_CA_Web_TSYS_GetAccountStatus.getAccountStatus(paramMap);
                Assert.isNull(webResponse, 'Response should be null');
            }
        Test.stopTest();
    }

    private static User getTestUser(){
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        return usr;
    }

    private static void assignPermissionSet(Id userId){
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = userId;
        psa.PermissionSetId = ps.Id;
        insert psa;
    }
}