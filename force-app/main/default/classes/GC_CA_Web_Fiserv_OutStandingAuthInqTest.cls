/**
 * @description Test class for GC_CA_Web_Fiserv_OutStandingAuthInq HTTP callouts, GC_CA_Fiserv_OutStandingAuthInqCtrl
 * @author medar
 * @date 2025-05-08
 * 05 JUNE 2025     Rajesh Meda     Fixed response json effDate, authAmt validations and updated assertions as per new logic implemented in Fiserv Utility Class to handle amount fields data, date fields data and account prefix
 */
@isTest
public with sharing class GC_CA_Web_Fiserv_OutStandingAuthInqTest {
    @TestSetup
    static void setupTestData() {
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        // Create a test user with Portal_Country__c as AU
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
            Portal_Country__c = 'AU',
            FederationIdentifier = 'PSP-7896' + String.valueOf(randomNumber)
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
            OwnerId = testUser.Id
        );
        insert testAcct;
    }
    
    static string getSuccessMockResponse() {
        String mockResponse = '{ "currencyCode": "36", "currencyNod": "2", "nbrAuths": "11", "authGrp": [ {'
                + ' "cardNbr": "0002810015335297796", "cardSeq": "1", "effDate": "20250519", "time": "143603", "authAmt": "100000",'
                + ' "merchCat": "0", "authCd": "001042", "crPlan": "10002", "actnRsn": "23", "actnRsnDesc": "OPENTOBUY", "finalActn": "D",'
                + ' "memoActn": "D", "txnCurrCode": "0", "origCurrAmt": "0", "inputSource": "U", "txnEnrichDate": "00000000",'
                + ' "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }, {"cardNbr": "0002810015335297796", "cardSeq": "1",'
                + ' "effDate": "20250520", "time": "151316", "authAmt": "900", "merchCat": "0", "authCd": "001935", "crPlan": "10002",'
                + ' "actnRsn": "23", "actnRsnDesc": "OPENTOBUY", "finalActn": "D", "memoActn": "D", "txnCurrCode": "0", "origCurrAmt": "0",'
                + ' "inputSource": "U", "txnEnrichDate": "00000000", "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }, {'
                + ' "cardNbr": "0002810015335297796", "cardSeq": "1", "effDate": "20250604", "time": "232622", "authAmt": "178900",'
                + ' "merchCat": "0", "authCd": "000479", "crPlan": "10002", "actnRsn": "0", "actnRsnDesc": "APPROVED", "finalActn": "A",'
                + ' "mercNameLoc": "T010WILLIAM ADAMS PTY LTDMELBOURNE VIC", "memoActn": "A", "txnCurrCode": "0", "origCurrAmt": "0",'
                + ' "transType": "0", "inputSource": "A", "txnEnrichDate": "00000000", "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }, {'
                + ' "cardNbr": "0002810015335297796", "cardSeq": "1", "effDate": "20250605", "time": "172758", "authAmt": "1850",'
                + ' "merchCat": "0", "authCd": "001396", "crPlan": "10002", "actnRsn": "0", "actnRsnDesc": "APPROVED", "finalActn": "A",'
                + ' "mercNameLoc": "T010WILLIAM ADAMS PTY LTDMELBOURNE VIC", "memoActn": "A", "txnCurrCode": "0", "origCurrAmt": "0",'
                + ' "transType": "0", "inputSource": "A", "txnEnrichDate": "00000000", "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }'
                + ' ], "openToBuy": "12687" }';
        return mockResponse;
    }
    static List<String> getExpectedEffDates(){
        return new List<String>{'2025-05-19', '2025-05-20', '2025-06-04', '2025-06-05'};
    }
    static List<String> getExpectedAuthAmts(){
        return new List<String>{'1000.00', '9.00', '1789.00', '18.50'};
    }
    static Boolean validateWebResponseData(String fiservResp){
        Boolean validated = true;
        List<String> expectedEffDates = getExpectedEffDates();
        List<String> expectedAuthAmts = getExpectedAuthAmts();
        Map<String, Object> fiservRespMap = (Map<String, Object>) JSON.deserializeUntyped(fiservResp);

        // Get the authGrp array
        List<Object> authGrpList = (List<Object>) fiservRespMap.get('authGrp');
        
        // Loop through each item in authGrp and extract effDate
        for(Object authObj : authGrpList) {
            Map<String, Object> authMap = (Map<String, Object>) authObj;
            String effDate = (String) authMap.get('effDate');
            String authAmt = (String) authMap.get('authAmt');
            if(!expectedEffDates.contains(effDate) || !expectedAuthAmts.contains(authAmt)){
                validated = false;
                break;
            }
        }
        return validated;
    }

    @isTest
    static void testGetOutstandingAuthorisations() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber, Account_Classification_TSYS__c FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            // Create mock response for Outstanding Authorisations API
            String mockResponse = getSuccessMockResponse();
            
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(200, 'OK', mockResponse, null));
            
            // Start test
            Test.startTest();
            System.assertEquals('999', GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(testAcct), 'fiserv account number should have prefix of 999 for Corporate Account or 000 for Individual Account');
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse response = GC_CA_Web_Fiserv_OutStandingAuthInq.getOutstandingAuthorisations(paramMap);
            Test.stopTest();
            
            // Verify response
            System.assertEquals(true, response.isSuccess, 'response should be success');
            System.assertEquals(true, validateWebResponseData(response.response), 'effDate, authAmt in response should be same as mock response');
            System.assertEquals(null, response.message, 'message should be null');
            System.assertEquals(200, response.statusCode, 'statusCode should be 200');
        }
    }

    @isTest
    static void testGetOutStandingAuthDetails() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            // Create mock response for Outstanding Authorisations API
            String mockResponse = getSuccessMockResponse();
            
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(200, 'OK', mockResponse, null));
            
            // Start test
            Test.startTest();
            GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse response = GC_CA_Fiserv_OutStandingAuthInqCtrl.getOutStandingAuthDetails(testAcct.AccountNumber);
            Test.stopTest();
            
            // Verify response
            System.assertEquals(true, response.isSuccess, 'response should be success');
            System.assertEquals(true, validateWebResponseData(response.response), 'effDate, authAmt in response should be same as mock response');
            System.assertEquals(null, response.message, 'message should be null');
            System.assertEquals(200, response.statusCode, 'statusCode should be 200');
        }
    }
    
    @isTest
    static void testGetOutstandingAuthorisationsError() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            // Create mock error response for Outstanding Authorisations API
            String errorResponse = '{ "responseCode": 0, "errorCode": "FS000001", "resultCode": "400", "message": "Bad Request", "cause": "Account number is required", "odsMessages": [ {} ] }';
            
            // Set up the mock callout
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(400, 'Bad Request', errorResponse, null));
            
            // Start test
            Test.startTest();
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse response = GC_CA_Web_Fiserv_OutStandingAuthInq.getOutstandingAuthorisations(paramMap);
            Test.stopTest();
            // Verify response
            System.assertEquals(false, response.isSuccess, 'response should be error');
            System.assertEquals('Bad Request', response.message, 'response message should be correct');
            System.assertEquals(null, response.response, 'response should be null');
            System.assertEquals(400, response.statusCode, 'statusCode should be 400');
        }
    }
    
    @isTest
    static void testGetOutstandingAuthorisationsException() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber, Account_Classification_TSYS__c FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            testAcct.Account_Classification_TSYS__c = 'Individual';
            update testAcct;
            
            // Set up the mock callout to throw an exception
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(500, 'Error', null, new CalloutException('Callout error')));
            
            // Start test
            Test.startTest();
            System.assertEquals('000', GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(testAcct), 'fiserv account number should have prefix of 999 for Corporate Account or 000 for Individual Account');
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse response = GC_CA_Web_Fiserv_OutStandingAuthInq.getOutstandingAuthorisations(paramMap);
            // Verify response
            System.assertEquals(null, response, 'response should be null');
            Test.stopTest();
        }
    }
    
    @isTest
    static void testGetOutstandingAuthorisationsExceptionWtihStatus200() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber, Account_Classification_TSYS__c FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            testAcct.Account_Classification_TSYS__c = 'Individual';
            update testAcct;
            
            // Set up the mock callout to throw an exception
            String mockResponse = '{"transactionId":"56145500268599192025-06-26 16:04:10","responseCode":465,"errorCode":"FS000006","resultCode":"465","message":"Backend request failed","odsMessages":["VPE5SOAZ6S REQUESTED ORGANIZATION COULD NOT BE DETERMINED"],"status":{"statusCode":465,"message":"Backend request failed VPE5SOAZ6S REQUESTED ORGANIZATION COULD NOT BE DETERMINED","severity":"INFO"}}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(200, 'OK', mockResponse, null));
            
            // Start test
            Test.startTest();
            System.assertEquals('000', GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(testAcct), 'fiserv account number should have prefix of 999 for Corporate Account or 000 for Individual Account');
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse response = GC_CA_Web_Fiserv_OutStandingAuthInq.getOutstandingAuthorisations(paramMap);
            // Verify response
            System.assertEquals(false, response.isSuccess, 'response should be error');
            System.assertEquals(null, response.response, 'response should be null');
            System.assertEquals('Backend request failed', response.message, 'response message should be correct');
            Test.stopTest();
        }
    }

    /**
     * @description Mock class for GC_CA_OutstandingAuthorizationsAPI HTTP callouts
     */
    public class GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock implements HttpCalloutMock {
        Integer statusCode;
        String status;
        String responseBody;
        Exception exceptionToThrow;
        
        /**
         * @description Constructor for the mock class
         * @param statusCode HTTP status code to return
         * @param status HTTP status message
         * @param responseBody Response body to return
         * @param exceptionToThrow Exception to throw (if simulating an error)
         */
        public GC_CA_Web_Fiserv_OutstandingAuthorizationsAPIMock(Integer statusCode, String status, String responseBody, Exception exceptionToThrow) {
            this.statusCode = statusCode;
            this.status = status;
            this.responseBody = responseBody;
            this.exceptionToThrow = exceptionToThrow;
        }
        
        /**
         * @description Implementation of the HttpCalloutMock interface
         * @param request The HTTP request to process
         * @return HttpResponse The mocked HTTP response
         */
        public HttpResponse respond(HttpRequest request) {
            // If we're simulating an exception, throw it
            if (exceptionToThrow != null) {
                throw exceptionToThrow;
            }
            
            // Create a mock response
            HttpResponse response = new HttpResponse();
            response.setStatusCode(statusCode);
            response.setStatus(status);
            
            if (responseBody != null) {
                response.setBody(responseBody);
            }
            
            return response;
        }
    }
}