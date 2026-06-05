@isTest
private class GC_CA_Web_Fiserv_AuthReversalGenericTest {
    @TestSetup
    static void setupTestData() {
        CP_TestData.addCountrySettingsForTests();
        // Create a test user with portal_Locale__c as AU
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
    }

    static String getSuccessMockResponse() {
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse mockResponse = new GC_CA_Web_Fiserv_GenerateJSON.WebResponse();
        mockResponse.cardNbr = '9876543210987615';
        mockResponse.action = 'Reversal';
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
        mockResponse.errorCode = '0';
        mockResponse.resultCode = '00';
        mockResponse.message = 'Reversal Successful';
        mockResponse.cause = '';
        String mockResponseStr = JSON.serialize(mockResponse);
        return mockResponseStr;
    }

    @isTest
    static void testCallout() {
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
        GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody requestJSON = GC_CA_Web_Fiserv_AuthReversalGeneric.prepareJSON(jsonReq, jsonReq.serviceFlag, jsonReq.accountCountry);

        User testUser = [SELECT Id FROM User WHERE portal_Locale__c = 'AU' AND LastName = 'User' LIMIT 1];
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber, Account_AR_Country__c, Account_Classification_TSYS__c FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            // Create mock response for Outstanding Authorisations API
            String mockResponse = getSuccessMockResponse();
            
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutStandingAuthInqTest.GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(200, 'OK', mockResponse, null));
            Test.startTest();
            GC_CA_Web_Fiserv_GenerateJSON.WebResponse response = GC_CA_Web_Fiserv_AuthReversalGeneric.makeCallout('namedCredential', requestJSON);
            System.assertNotEquals(null, response);
            System.assertEquals('9876543210987615', response.cardNbr);
            Test.stopTest();
        }
    }
}