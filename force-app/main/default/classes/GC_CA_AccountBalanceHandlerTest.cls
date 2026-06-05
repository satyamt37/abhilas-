/**
 * @description Test class for GC_CA_AccountBalanceHandler class
 * @author Rajesh Meda
 * @date 2025-01-22
 * 05 JUNE 2025     Rajesh Meda     Fixed response json creation and updated assertions as per new logic implemented in Fiserv Utility Class to handle amount fields data, date fields data and account prefix
 * 06 JUNE 2025     Rajesh Meda     As per US-70144 replaced the existing getAccountDetails api is replaced by Fiserv_RelationshipInquiry api.
 * 24 NOV 2025      Clay Phillips   As per US-85800, added an additional call for TSYS accounts to grab their statuses for block codes
 */

@isTest
private class GC_CA_AccountBalanceHandlerTest {
    @testSetup
    static void setup() {
    /*    Account userAccountAU = new Account();
        userAccountAU.Name = 'userAccount';
        userAccountAU.AccountNumber = '54545';
        insert userAccountAU;  */      
        
        Account acc = new Account (
            Name = 'userAccount',
            AccountNumber = '54545',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '54545',
            dealer_code_del__c = '001400007',
            Source__c = 'AU',
        	Account_Country__c = 'AU',
            SIC_Code__c = 'IBU'
        );
        insert acc;
 
        Contact contactAU = new Contact(
            lastname='testing',
            firstname='apex',
            AccountId = acc.Id,
            Email = 'card_test'+ Math.random() +'@cat.com.invalid');
        insert contactAU;
        
        String username = 'a' + Math.random() + '@example1.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;  
        User testUserAU = new User(
            ContactId = contactAU.Id,
            Username = username,
            Email = 'bobAU@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'AUTestUser',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_AU',
            LanguageLocaleKey = 'en_AU',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'AU',
            Portal_Locale__c = 'en_AU',
            FPD_Division__c='Support',
            FPD_Office__c='Support');
        insert testUserAU;

        Account accountAU = new Account();
        accountAU.Name = 'test';
        accountAU.AccountNumber = '1234567890';
        accountAU.Company_Number_TSYS__c = '9876543210987654';
        accountAU.OwnerId = testUserAU.Id;
        insert accountAU;

        Account userAccountMX = new Account();
        userAccountMX.Name = 'userAccountMX';
        userAccountMX.AccountNumber = '54545';
        insert userAccountMX;        
 
        Contact contactMX = new Contact(
            lastname='testingMX',
            firstname='apex',
            AccountId = userAccountMX.Id,
            Email = 'card_test@cat.com.invalid');
        insert contactMX;
        
        String usernameMX = 'a' + Math.random() + '@example.com';  
        User testUserMX = new User(
            ContactId = contactMX.Id,
            Username = usernameMX,
            Email = 'bobAU@example.com',
            FederationIdentifier = usernameMX,
            FirstName = 'bob',
            LastName = 'MXTestUser',
            Alias = 'Bob',
            CommunityNickname = usernameMX,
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
        insert testUserMX;

        Account accountMX = new Account();
        accountMX.Name = 'test';
        accountMX.AccountNumber = '12345';
        accountMX.Company_Number_TSYS__c = '12345656';
        accountMX.OwnerId = testUserMX.Id;
        insert accountMX;

        List<GP_Properties__c> properties = new List<GP_Properties__c>();
        
        GP_Properties__c propertyTsysDP = new GP_Properties__c();
        propertyTsysDP.Name = 'GC_CA_Web_DPENV';
        propertyTsysDP.Long_Value__c = '/';
        properties.add(propertyTsysDP);
        
        GP_Properties__c propertyTsys = new GP_Properties__c();
        propertyTsys.Name = 'GC_CA_Web_GetAcctInfoByCardURL';
        propertyTsys.Long_Value__c = 'test';
        properties.add(propertyTsys);

        insert properties;        
    }

    @isTest
    static void testGetAUAccountBalance() {
        // Test data
        String accountNumber = '1234567890';
        String accountCountry = 'AU';

        Map<String, Object> paramMap = new Map<String, Object>{
            'accountNumber' => accountNumber,
            'accountCountry' => accountCountry,
            'scheme' => '',
            'panEncryption' => ''
        };
        
        // Mock the Fiserv API call
        GC_CA_AccountBalanceHandler.AccountBalanceResponse accBalResponse = new GC_CA_AccountBalanceHandler.AccountBalanceResponse();
        accBalResponse.availableCredit = '3000';
        accBalResponse.creditLimit = '5000';
        accBalResponse.blockCode1 = 'B';
        accBalResponse.blockCode1Priority = '12';
        accBalResponse.blockCode2 = 'E';
        accBalResponse.blockCode2Priority = '05';
 
        String responseString = JSON.serialize(accBalResponse);

        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('availableCredit', 'otbOpenToBuy');
 
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('creditLimit', 'crlim');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser) {
            Test.startTest();
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);

                // Verify results
                Assert.areEqual('50.00', result.creditLimit);
                Assert.areEqual('30.00', result.availableCredit);
                Assert.areEqual(true, result.isSuccess);
                Assert.areEqual(200, result.statusCode);
            Test.stopTest();
        }    
    }

    @isTest
    static void testGetAUAccountBalanceTwo() {
        // Test data
        String accountNumber = '1234567890';
        String accountCountry = 'AU';

        Map<String, Object> paramMap = new Map<String, Object>{
            'accountNumber' => accountNumber,
            'accountCountry' => accountCountry,
            'scheme' => '',
            'panEncryption' => ''
        };
        
        // Mock the Fiserv API call
        GC_CA_AccountBalanceHandler.AccountBalanceResponse accBalResponse = new GC_CA_AccountBalanceHandler.AccountBalanceResponse();
        accBalResponse.availableCredit = '3000';
        accBalResponse.creditLimit = '5000';
        accBalResponse.blockCode1 = 'B';
        accBalResponse.blockCode1Priority = '12';
 
        String responseString = JSON.serialize(accBalResponse);

        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('availableCredit', 'otbOpenToBuy');
 
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('creditLimit', 'crlim');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser) {
            Test.startTest();
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);

                // Verify results
                Assert.areEqual('50.00', result.creditLimit);
                Assert.areEqual('30.00', result.availableCredit);
                Assert.areEqual(true, result.isSuccess);
                Assert.areEqual(200, result.statusCode);
            Test.stopTest();
        }    
    }

    @isTest
    static void testGetAUAccountBalanceThree() {
        // Test data
        String accountNumber = '1234567890';
        String accountCountry = 'AU';

        Map<String, Object> paramMap = new Map<String, Object>{
            'accountNumber' => accountNumber,
            'accountCountry' => accountCountry,
            'scheme' => '',
            'panEncryption' => ''
        };
        
        // Mock the Fiserv API call
        GC_CA_AccountBalanceHandler.AccountBalanceResponse accBalResponse = new GC_CA_AccountBalanceHandler.AccountBalanceResponse();
        accBalResponse.availableCredit = '3000';
        accBalResponse.creditLimit = '5000';
        accBalResponse.blockCode2 = 'E';
        accBalResponse.blockCode2Priority = '05';
 
        String responseString = JSON.serialize(accBalResponse);

        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('availableCredit', 'otbOpenToBuy');
 
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('creditLimit', 'crlim');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser) {
            Test.startTest();
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);

                // Verify results
                Assert.areEqual('50.00', result.creditLimit);
                Assert.areEqual('30.00', result.availableCredit);
                Assert.areEqual(true, result.isSuccess);
                Assert.areEqual(200, result.statusCode);
            Test.stopTest();
        }    
    }

    @IsTest
    static void testMXGetAccountStatus(){
        //Mock the TSYS call
        DynamicMock mock = new DynamicMock();
        Test.setMock(HttpCalloutMock.class, mock);
 
        String responseString = createMXAccountStatusResponseString();
 
        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '12345');
        paramMap.put('accountCountry', 'MX');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');
 
        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'MX' AND LastName = 'MXTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser){
            Test.startTest();
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
                Assert.isNotNull(result.statuses, 'Statuses should not be null');
            Test.stopTest();
        }  
    }
    
    @isTest
    static void testGetDefaultAccountBalance() {
        // Test data
        String accountNumber = '1234567890';
        String accountCountry = 'US';

        Map<String, Object> paramMap = new Map<String, Object>{
            'accountNumber' => accountNumber,
            'accountCountry' => accountCountry,
            'scheme' => '',
            'panEncryption' => ''
        };
        
        // Mock the TSYS API call
        String mockResponseBody = '{"availableBalanceInformation":{"availableBalance":{"value":"2500"}}}';
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(mockResponseBody);
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser) {
            Test.startTest();
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);

                // Verify results
                Assert.areEqual('2500', result.availableCredit);
                Assert.areEqual(true, result.isSuccess);
                Assert.areEqual(200, result.statusCode);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testErrorHandling() {
        // Test data
        String accountNumber = '1234567890';
        String accountCountry = 'AU';

        Map<String, Object> paramMap = new Map<String, Object>{
            'accountNumber' => accountNumber,
            'accountCountry' => accountCountry,
            'scheme' => '',
            'panEncryption' => ''
        };

        // Set up mock to throw exception
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody('forceExceptionABC123');
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser) {
            Test.startTest();
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
                Assert.areEqual(null, result.isSuccess);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testReqParamsBlank() {
        //Setup empty param map
        Map<String, Object> paramMap = new Map<String, Object>();

        //Set up mock
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody('');
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        System.runAs(testUser) {
            Test.startTest();
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
                Assert.areEqual(false, result.isSuccess);
                Assert.areEqual(400, result.statusCode);
                Assert.areEqual('Request Body Parameters cannot be null or empty', result.errorMessage);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testAccountNumberBlank(){
        // Test data
        String accountNumber = '';
        String accountCountry = 'AU';

        Map<String, Object> paramMap = new Map<String, Object>{
            'accountNumber' => accountNumber,
            'accountCountry' => accountCountry,
            'scheme' => '',
            'panEncryption' => ''
        };
 
        //Set up mock
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody('');
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        // Get the test user with AU portal country
        User testUser = [SELECT Id, Name FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'AUTestUser' LIMIT 1];
        assignPermissionSet(testUser.Id);
        
        Test.startTest();
            System.runAs(testUser){
                // Call the method
                GC_CA_AccountBalanceHandler.AccountBalanceResponse result = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
                Assert.areEqual(false, result.isSuccess);
                Assert.areEqual(400, result.statusCode);
                Assert.areEqual('Account number is required', result.errorMessage);
            }
        Test.stopTest();
    }

    private static void assignPermissionSet(Id userId){
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = userId;
        psa.PermissionSetId = ps.Id;
        insert psa;
    }

    //This is needed for MX calls with block codes since two calls are made in this scenario
    private class DynamicMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            String jsonData;
            String endpoint = request.getEndpoint();
    
            if(endpoint.contains('GetAccountStatus')){
                jsonData = createMXAccountStatusResponseString();
            } else {
                jsonData = '{"crlim": "5000", "availCredit": "3000"}';
            }
    
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody(jsonData);
            response.setStatusCode(200);
    
            return response;
        }
    }

    private static String createMXAccountStatusResponseString(){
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
 
        return JSON.serialize(accStatusResponse);
    }
}