/**
 * @description Test class for GC_CA_Web_Fiserv_RelationshipInquiry HTTP callouts
 * @author medar
 * @date 2025-05-08
 */
@isTest
public with sharing class GC_CA_Web_Fiserv_RelationshipInquiryTest {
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
            Company_Number_TSYS__c = '9876543210987654',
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
        String mockResponse = '{ "transactionId": "00092815834963027342025-06-05 19:59:03", "acct": "9992810014852382852", "custNbr": "0002810000000001293",' +
                        ' "relNbr": "0009281583496302734", "status": "1", "currencyNod": "2", "currencyCode": "36", "crlim": "100000", "relCrlim": "100000",' +
                        ' "currBal": "204", "xfrAcct": "0000000000000000000", "dateXfrEff": "00000000", "billingCycle": "5", "outNameAddr1": "CAT COMMERCIAL",' +
                        ' "lbDescription": "CAT COMMERCIAL AUS", "logo": "1", "addStatus": "99", "shortName": "CAT UMA TEST", "altCustNbr": "0000000000000000000",' +
                        ' "userAcctNbr": "0000000000000000000", "xfrOrg": "0", "xfrLogo": "0", "acctType": "R", "intStatus": "A", "chgoffStatus": "0",' +
                        ' "overlimitFlag": "0", "condOfAcct": "0", "blockCode1Priority": "00", "lbBcTitle1": "NORMAL", "blockCode2Priority": "00",' +
                        ' "otbOpenToBuy": "99796", "lastYtdInt": "0", "currYtdIntPaid": "0", "amtDispuItems": "0", "amtMemoDb": "0", "amtMemoCr": "0",' +
                        ' "mwStatus": { "statusCode": "500", "message": "FISERV:Received unexpected response from FISERV", "severity": "ERROR" } }';
        return mockResponse;
    }
    static List<String> getExpectedCrlim(){
        return new List<String>{'1000.00'};
    }
    static List<String> getExpectedAvailCredit(){
        return new List<String>{'997.96'};
    }
    static Boolean validateWebResponseData(String fiservResp){
        Boolean validated = true;
        List<String> expectedCrlim = getExpectedCrlim();
        List<String> expectedAvailCredit = getExpectedAvailCredit();

        Map<String, Object> fiservRelationshipInquiryRespMap = (Map<String, Object>)JSON.deserializeUntyped(fiservResp);
        
        String crlim = (String) fiservRelationshipInquiryRespMap.get('crlim');
        String availCredit = (String) fiservRelationshipInquiryRespMap.get('otbOpenToBuy');
        if(!expectedCrlim.contains(crlim) || !expectedAvailCredit.contains(availCredit)){
            validated = false;
        }
        return validated;
    }

    @isTest
    static void testGetRelatedAccountsInfo() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            // Create mock response for Relationship Inquiry API
            String mockResponse = getSuccessMockResponse();
            
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_RelationshipInquiryAPIMock(200, 'OK', mockResponse, null));
            
            // Start test
            Test.startTest();
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse response = GC_CA_Web_Fiserv_RelationshipInquiry.getRelatedAccountsInfo(paramMap);
            Test.stopTest();
            
            // Verify response
            System.assertEquals(true, response.isSuccess, 'response should be success');
            System.assertEquals(true, validateWebResponseData(response.response), 'crlim, otbOpenToBuy in response should be same as mock response');
            System.assertEquals(null, response.message, 'message should be null');
            System.assertEquals(200, response.statusCode, 'statusCode should be 200');
        }
    }
    
    @isTest
    static void testGetRelatedAccountsInfoError() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            // Create mock error response for Relationship Inquiry API
            String errorResponse = '{ "responseCode": 0, "errorCode": "FS000001", "resultCode": "400", "message": "Bad Request", "cause": "Account number is required", "odsMessages": [ {} ] }';
            
            // Set up the mock callout
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_RelationshipInquiryAPIMock(400, 'Bad Request', errorResponse, null));
            
            // Start test
            Test.startTest();
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse response = GC_CA_Web_Fiserv_RelationshipInquiry.getRelatedAccountsInfo(paramMap);
            Test.stopTest();
            // Verify response
            System.assertEquals(false, response.isSuccess, 'response should be error');
            System.assertEquals('Bad Request', response.message, 'response message should be correct');
            System.assertEquals(null, response.response, 'response should be null');
            System.assertEquals(400, response.statusCode, 'statusCode should be 400');
        }
    }
    
    @isTest
    static void testGetRelatedAccountsInfoException() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            
            // Set up the mock callout to throw an exception
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_RelationshipInquiryAPIMock(500, 'Error', null, new CalloutException('Callout error')));
            
            // Start test
            Test.startTest();
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse response = GC_CA_Web_Fiserv_RelationshipInquiry.getRelatedAccountsInfo(paramMap);
            // Verify response
            System.assertEquals(null, response, 'response should be null');
            Test.stopTest();
        }
    }
    
    @isTest
    static void testGetRelatedAccountsInfoExceptionWtihStatus200() {
        // Get the test user with AU Portal  Country
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAcct = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = '9876543210987615' LIMIT 1];
            
            // Set up the mock callout to throw an exception
            String mockResponse = '{"transactionId":"56145500268599192025-06-26 16:04:10","responseCode":465,"errorCode":"FS000006","resultCode":"465","message":"Backend request failed","odsMessages":["VPE5SOAZ6S REQUESTED ORGANIZATION COULD NOT BE DETERMINED"],"status":{"statusCode":465,"message":"Backend request failed VPE5SOAZ6S REQUESTED ORGANIZATION COULD NOT BE DETERMINED","severity":"INFO"}}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_Web_Fiserv_RelationshipInquiryAPIMock(200, 'OK', mockResponse, null));
            
            // Start test
            Test.startTest();
            Map<String, Object> paramMap = new Map<String, Object> {
                'accountNumber' => testAcct.AccountNumber,
                'accountCountry' => testUser.Portal_Country__c
            };
            GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse response = GC_CA_Web_Fiserv_RelationshipInquiry.getRelatedAccountsInfo(paramMap);
            // Verify response
            System.assertEquals(false, response.isSuccess, 'response should be error');
            System.assertEquals(null, response.response, 'response should be null');
            System.assertEquals('Backend request failed', response.message, 'response message should be correct');
            Test.stopTest();
        }
    }

    /**
     * @description Mock class for GC_CA_Web_Fiserv_RelationshipInquiryAPI HTTP callouts
     */
    public class GC_CA_Web_Fiserv_RelationshipInquiryAPIMock implements HttpCalloutMock {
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
        public GC_CA_Web_Fiserv_RelationshipInquiryAPIMock(Integer statusCode, String status, String responseBody, Exception exceptionToThrow) {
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