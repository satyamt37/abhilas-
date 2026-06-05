/*<!--
- @author  CAT FI Perficient
- @date    14 MARCH 2024
- @group
-
- @description
- This is a test class for Dealer Cat Credit Account Search web service
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 14 MARCH 2024    CAT FI Perficient (Sean Begna)          Initial Creation
-->*/

@isTest
public with sharing class API_POS_Credit_Dealer_AccountSearchTest {

    static final Integer NUM_ACCOUNTS = 30;
    static final String ACCOUNT_COUNTRY = 'US';
    static final String CONTACT_FIRSTNAME = 'Alexi';
    static final String CONTACT_LASTNAME = 'Lalas';
    static final String CONTACT_EMAIL = 'apitest@cat.com.invalid';
    static Map<String, String> commonRequestMap = new Map<String, String>{
        'accountCountry' => ACCOUNT_COUNTRY,
        'originApplicationName' => 'ERP'
    };

    @testSetup
    static void setup() {
        List<Account> accountList = new List<Account>();
        for (Integer i = 0; i < NUM_ACCOUNTS; i++) {
            String suffix = '' + i;
            Account acc = new Account(
                Name = 'Test Account ' + i,
                AccountNumber = '123456789012' + suffix.leftPad(4, '0'),
                Account_Country__c = ACCOUNT_COUNTRY,
                RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
            );
            accountList.add(acc);
        }
        insert accountList;
        Contact testContact = new Contact(
            FirstName = CONTACT_FIRSTNAME,
            LastName = CONTACT_LASTNAME,
            AccountId = accountList[1].Id,
            Email = CONTACT_EMAIL
        );
        insert testContact;
    }

    // Helper method used in each test case
    static RestResponse validate(String serializedRequest) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/dealer/accounts/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key','xxxxx-yyyy-333');
        RestContext.request.httpMethod = 'POST';
        
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Credit_Dealer_AccountSearch.run();
        return RestContext.response;
    }

    @isTest
    static void testHappyResponse() {
        Dealer_Location__c dealerLocation = new Dealer_Location__c(
            Country__c = ACCOUNT_COUNTRY,
            API_User_Credentials__c='xxxxx-yyyy-333'
        );
        insert dealerLocation;
        Map<String, String> requestMap = commonRequestMap;
        requestMap.put('accountName', 'test');
        requestMap.put('accountNumber', '1234567890120001');
        requestMap.put('accountLast4', '0001');
        requestMap.put('dealerLocationId', dealerLocation.Id);
        requestMap.put('firstName', CONTACT_FIRSTNAME);
        requestMap.put('lastName', CONTACT_LASTNAME);
        String serializedRequest = JSON.serialize(requestMap);
        System.debug('Request: ' + serializedRequest);
        RestResponse response = new RestResponse();
        Test.startTest();
        response = validate(serializedRequest);
        Test.stopTest();
        // Successful: 200
        System.debug('Response: ' + response.responseBody.toString());
        System.assertEquals(200, response.statusCode, 'Unexpected response status code');
    }

    @isTest
    static void testWithoutAccountNumber() {
        Dealer_Location__c dealerLocation = new Dealer_Location__c(
            Country__c = ACCOUNT_COUNTRY,API_User_Credentials__c='xxxxx-yyyy-333'
        );
        insert dealerLocation;
        Map<String, String> requestMap = commonRequestMap;
        requestMap.put('accountName', 'test');
        requestMap.put('accountLast4', '0002');
        requestMap.put('dealerLocationId', dealerLocation.Id);
        String serializedRequest = JSON.serialize(requestMap);
        System.debug('Request: ' + serializedRequest);
        RestResponse response = new RestResponse();
        Test.startTest();
        response = validate(serializedRequest);
        Test.stopTest();
        // Successful: 200
        System.debug('Response: ' + response.responseBody.toString());
        System.assertEquals(200, response.statusCode, 'Unexpected response status code');
    }

    @isTest
    static void testNoDealerLocation() {
        Map<String, String> requestMap = commonRequestMap;
        requestMap.put('dealerLocationId', '123456789012345678');
        String serializedRequest = JSON.serialize(requestMap);
        System.debug('Request: ' + serializedRequest);
        RestResponse response = new RestResponse();
        Test.startTest();
        response = validate(serializedRequest);
        Test.stopTest();
        // Error: 400
        System.debug('Response: ' + response.responseBody.toString());
        System.assertEquals(400, response.statusCode, 'Unexpected response status code');
    }

    @isTest
    static void testNoAccountFound() {
        Dealer_Location__c dealerLocation = new Dealer_Location__c(
            Country__c = ACCOUNT_COUNTRY
        );
        insert dealerLocation;
        Map<String, String> requestMap = commonRequestMap;
        requestMap.put('accountName', 'test');
        requestMap.put('accountLast4', '2222');
        requestMap.put('dealerLocationId', dealerLocation.Id);
        String serializedRequest = JSON.serialize(requestMap);
        System.debug('Request: ' + serializedRequest);
        RestResponse response = new RestResponse();
        Test.startTest();
        response = validate(serializedRequest);
        Test.stopTest();
        // Error: 400
        System.debug('Response: ' + response.responseBody.toString());
        System.assertEquals(400, response.statusCode, 'Unexpected response status code');
    }
}