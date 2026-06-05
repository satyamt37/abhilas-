@isTest
public class GC_CA_POS_PatchHandler_Test {

    static String getSuccessMockResponse() {
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse mockResponse = new GC_CA_Web_Fiserv_GenerateJSON.WebResponse();
        mockResponse.cardNbr = '9876543210987615';
        mockResponse.action = 'A';
        mockResponse.reasonDesc = 'Approved';
        mockResponse.authCode = '123456';
        mockResponse.authRefNbr = '654321';
        mockResponse.udvNbr = '001';
        mockResponse.effDate = '2024-10-01';
        mockResponse.timeVal = '14:30';
        mockResponse.currBal = '500.00';
        mockResponse.totalAvlCredit = '9500.00';
        mockResponse.cashAvailCredit = '2000.00';
        mockResponse.responseCode = 200;
        mockResponse.errorCode = '';
        mockResponse.resultCode = '00';
        mockResponse.message = 'Reversal Successful';
        mockResponse.cause = '';
        String mockResponseStr = JSON.serialize(mockResponse);
        return mockResponseStr;
    }
    
    // Utility method to create a mock APIRequest
    private static GC_CA_POS_APIGenericJSON.APIRequest createRequest(String accNum, String country, Boolean isSameDay, String amount, String patchAmount) {
        GC_CA_POS_APIGenericJSON.APIRequest req = new GC_CA_POS_APIGenericJSON.APIRequest();
        req.accountNumber = accNum;
        req.accountCountry = country;
        req.isSameDaySale = isSameDay;
        req.amount = amount;
        req.patchAmount = patchAmount;
        return req;
    }
    
    @testSetup
    static void setupData() {
        CP_TestData.addCountrySettingsForTests();
        // Insert a test account to match the SOQL in your handler
        Account acc = new Account(
            Name = 'Test Commercial Account',
            AccountNumber = '123456',
            RecordTypeId = [SELECT Id FROM RecordType WHERE Name = 'Commercial Account Type' LIMIT 1].Id
        );
        insert acc;
    }

    @isTest
    static void test_NullRequest() {
        Test.startTest();
        GC_CA_POS_APIGenericJSON.APIResponse res = GC_CA_POS_PatchHandler.patchRequest(null);
        Test.stopTest();
        
        System.assertEquals(false, res.isSuccess, 'Should fail for null request');
        System.assertEquals(400, res.statusCode);
    }

    @isTest
    static void test_BlankAccountNumber() {
        GC_CA_POS_APIGenericJSON.APIRequest req = createRequest('', 'CA', false, '100', '50');
        Test.startTest();
        GC_CA_POS_APIGenericJSON.APIResponse res = GC_CA_POS_PatchHandler.patchRequest(req);
        Test.stopTest();
        
        System.assertEquals(false, res.isSuccess, 'Should fail for blank account number');
        System.assertEquals(400, res.statusCode);
    }

    @isTest
    static void test_AccountNotFound_NotSDS() {
        GC_CA_POS_APIGenericJSON.APIRequest req = createRequest('999999', 'CA', false, '200', '150');
        Test.startTest();
        GC_CA_POS_APIGenericJSON.APIResponse res = GC_CA_POS_PatchHandler.patchRequest(req);
        Test.stopTest();

        System.assertEquals(null, res, 'Should return null when account not found and not SDS');
    }

    @isTest
    static void test_AccountFound_SDS_TSYS() {
        
        Test.startTest();
        String mockResponse = getSuccessMockResponse();
            
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutStandingAuthInqTest.GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(200, 'OK', mockResponse, null));
            
        GC_CA_POS_APIGenericJSON.APIRequest req = createRequest('123456', 'CA', true, '300', '250');
        
        // Call method
        GC_CA_POS_APIGenericJSON.APIResponse res = GC_CA_POS_PatchHandler.patchRequest(req);
        Test.stopTest();
        
        System.assertNotEquals(null, res, 'Should return response object');
    }
    
    
    @isTest
    static void test_AccountFound_SDS_FISV() {
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_AU',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_AU',
            ProfileId = p.Id,
            portal_Locale__c = 'AU'
        );
        insert testUser;
        
        // Create test account
        Account testAcct = new Account(
            AccountNumber = '9876543210987615',
            CCAN__c = '9876543210987654',
            Account_Classification_TSYS__c = 'Corporate',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_AU_54321',
            Cust_Type_of_Business__c='F',
            Source__c='FISV_AU',
            Name='AU Test Account',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            OwnerId = testUser.Id
        );
        insert testAcct;

        
        
                    
       GC_CA_POS_APIGenericJSON.APIRequest jsonReq = new GC_CA_POS_APIGenericJSON.APIRequest();
        jsonReq.accountNumber = '9876543210987615';
        jsonReq.accountCountry = 'AU';
        jsonReq.approvalCode = '654321';
        jsonReq.effectiveDate = '2024-10-01';
        jsonReq.timeval = '14:30';
        jsonReq.serviceFlag = 'E'; // E for Reversal
        jsonReq.authorizationCurrency = 'AUD';
        jsonReq.amount = '50.00';
        jsonReq.patchAmount = '0.00';
        jsonReq.isSameDaySale = false;
        jsonReq.authId = '123456';
        jsonReq.transactionTrackingId = 'TXN123456';
        jsonReq.storeNbr = '001';
        jsonReq.transactionDate = '2024-10-01';
        
         System.runAs(testUser) {
             String mockResponse = getSuccessMockResponse();
            
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutStandingAuthInqTest.GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(200, 'OK', mockResponse, null));
Test.startTest();
        // Call method
        GC_CA_POS_APIGenericJSON.APIResponse res = GC_CA_POS_PatchHandler.patchRequest(jsonReq);
             System.assertNotEquals(null, res, 'Should return response object');
             Test.stopTest();
         }
        
        
        
    }
    
    @isTest
    static void test_ExceptionHandling() {
        // Pass a request that triggers exception
        GC_CA_POS_APIGenericJSON.APIRequest req = createRequest(null, null, false, null, null);
        Test.startTest();
        GC_CA_POS_APIGenericJSON.APIResponse res = GC_CA_POS_PatchHandler.patchRequest(req);
        Test.stopTest();
        
        System.assertEquals(false, res.isSuccess, 'Should return failure response');
        System.assertEquals(400, res.statusCode, 'Should set status 400');
    }
}