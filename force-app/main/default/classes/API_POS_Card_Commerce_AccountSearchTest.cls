/*
    * @author  CAT FI Perficient
    * @date    19-JUN-2024
    * @group
    * 
    * @description
    * This is a test class for Account Search web services
    * @log
    * =======================================================================================
    * Date            Developer                                Description
    * =======================================================================================
    * 19-JUN-2024     CAT FI Perficient (Niraj Baghele)        Initial Creation
    * 11-JUL-2024     CAT FI Perficient (Dimpy Rangari)        Created Methods(testHappyResponse(), codeException(), availBalanceIsNull(), added Mock Callouts )
    */

    @isTest
    public with sharing class API_POS_Card_Commerce_AccountSearchTest {
        static list<API_Error_Messages__mdt> lstErrorMsgRec;
        static list<API_Error_Sub_Code__mdt> lstChild;
        
        static Account TEST_ACCOUNT_ONE = new Account(
            Name = 'Account One',
            Account_Country__c = 'MX',
            Source__c = 'TSYS_MX',
            Credit_Limit_CAFI_TSYS__c = 1000, 
            CurrencyIsoCode = 'MXN',
            Product_Type_TSYS__c = 'Statement Bill', 
            AccountNumber = '1010101010101000',
            Corporate_Name__c = 'Account One',
            Corporate_Account_Number_TSYS__c = '',
            Account_Classification_TSYS__c = 'Corporate',
            Account_AR_Address__c = 'AVENIDA DEL BOSQUE 101',
            Account_AR_City__c = 'CIUDAD OBREGON',
            Account_AR_State__c = 'SO',
            Account_AR_Country__c = 'MX', 
            Account_AR_Zip__c = '10101',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        
        static Account TEST_ACCOUNT_TWO = new Account(
            ParentId = TEST_ACCOUNT_ONE.Id,
            Name = 'Account Two',
            Account_Country__c = 'MX',
            Source__c = 'TSYS_MX',
            Credit_Limit_CAFI_TSYS__c = 1000, 
            CurrencyIsoCode = 'MXN',
            Product_Type_TSYS__c = 'Statement Bill', 
            AccountNumber = '1010101010101010',
            Corporate_Name__c = 'Account One',
            Corporate_Account_Number_TSYS__c = '',
            Account_Classification_TSYS__c = 'Corporate',
            Account_AR_Address__c = 'AVENIDA DEL BOSQUE 101',
            Account_AR_City__c = 'CIUDAD OBREGON',
            Account_AR_State__c = 'SO',
            Account_AR_Country__c = 'MX', 
            Account_AR_Zip__c = '10101',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );

        static Account TEST_ACCOUNT_THREE = new Account(
            ParentId = TEST_ACCOUNT_TWO.Id,
            Name = 'Account Three',
            Account_Country__c = 'MX',
            Source__c = 'TSYS_MX',
            Credit_Limit_CAFI_TSYS__c = 1000, 
            CurrencyIsoCode = 'MXN',
            Product_Type_TSYS__c = 'Statement Bill', 
            AccountNumber = '1010101010101011',
            Corporate_Name__c = 'Account One',
            Corporate_Account_Number_TSYS__c = '1010101010101011',
            Account_Classification_TSYS__c = 'Individual',
            Account_AR_Address__c = 'AVENIDA DEL BOSQUE 101',
            Account_AR_City__c = 'CIUDAD OBREGON',
            Account_AR_State__c = 'SO',
            Account_AR_Country__c = 'MX', 
            Account_AR_Zip__c = '10101',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
            
        );

        @testSetup
        static void setup(){
            insert TEST_ACCOUNT_ONE;
            insert TEST_ACCOUNT_TWO;
            insert TEST_ACCOUNT_THREE;
        }

        static void validateComm(String serializedRequest, Decimal expectedStatusCode) {
            
            RestContext.request = new RestRequest();
            RestContext.request.requestURI = '/catCard/accounts/search';
            RestContext.request.httpMethod = 'POST';
            RestContext.request.addHeader('Content-Type', 'application/json');
            RestContext.request.addHeader('x-cat-consumer-key', 'Test');
            RestContext.request.requestBody = Blob.valueOf(serializedRequest);
            // system.debug('serializedRequest ###'+serializedRequest);
            RestContext.response = new RestResponse();
            API_POS_Card_Commerce_AccountSearch.run();
            // System.debug('Response: ' + RestContext.response.responseBody.toString());
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
        }

        @isTest
        static void testHappyResponse(){
        
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = 'MX';
            String zipCode = '10101';
            String orgAppName = 'ERP';
            
            List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
            gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = '/'));
            gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAcctInfoByCardURL', Long_Value__c = '/'));
            insert gpProperties;
            
            // Mock the HTTP callout
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
            // Fetch the account
            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];

            if (acc.isEmpty()) {
                System.assert(false, 'No account found with AccountNumber ' + accNum);
                return;
            }
            // Create a parameter map
            Map<String, String> paramMap = new Map<String, String>();
            paramMap.put('cardNumber', accNum);
        
            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = acc[0].AccountNumber;
            TEST_ACC_REQUEST.accountId = acc[0].Id;
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            // System.debug('serializedRequest:'+serializedRequest);
            Test.startTest();
            // Call the method
            GC_CA_Web_GetGeneralBalance.WebResponse checkRes = GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
            // System.debug('checkRes##' + checkRes);
            validateComm(serializedRequest, 200);//200  
            Test.stopTest();
        }
        
        @isTest
        static void codeException(){
        
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = 'MX';
            String zipCode = '10101';
            String orgAppName = 'ERP';
            
            List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
            gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = '/'));
            gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAcctInfoByCardURL', Long_Value__c = '/'));
            insert gpProperties;
            
            // Mock the HTTP callout
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse1());
            // Fetch the account
            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];

            if (acc.isEmpty()) {
                System.assert(false, 'No account found with AccountNumber ' + accNum);
                return;
            }
            // Create a parameter map
            Map<String, String> paramMap = new Map<String, String>();
            paramMap.put('cardNumber', accNum);
        
            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = acc[0].AccountNumber;
            TEST_ACC_REQUEST.accountId = acc[0].Id;
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            // System.debug('serializedRequest:'+serializedRequest);
            Test.startTest();
            // Call the method
            GC_CA_Web_GetGeneralBalance.WebResponse checkRes = GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
            // System.debug('checkRes##' + checkRes);
            validateComm(serializedRequest, 500); 
            Test.stopTest();
        }
        
        @isTest
        static void availBalanceIsNull(){
        
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = 'MX';
            String zipCode = '10101';
            String orgAppName = 'ERP';
            
            List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
            gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = '/'));
            gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAcctInfoByCardURL', Long_Value__c = '/'));
            insert gpProperties;
            
            // Mock the HTTP callout
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse2());
            // Fetch the account
            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];

            if (acc.isEmpty()) {
                System.assert(false, 'No account found with AccountNumber ' + accNum);
                return;
            }
            // Create a parameter map
            Map<String, String> paramMap = new Map<String, String>();
            paramMap.put('cardNumber', accNum);
            
            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = acc[0].AccountNumber;
            TEST_ACC_REQUEST.accountId = acc[0].Id;
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            // System.debug('serializedRequest:'+serializedRequest);
            Test.startTest();
            // Call the method
            GC_CA_Web_GetGeneralBalance.WebResponse checkRes = GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
            // System.debug('checkRes##' + checkRes);
            validateComm(serializedRequest, 200);  
            Test.stopTest();
        }
        
        @isTest
        static void testAccNum(){
            
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = 'MX';
            String zipCode = '10101';
            String orgAppName = 'ERP';

            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];

            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = '1111111111111111';
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            
            Test.startTest();
            validateComm(serializedRequest, 400);
            Test.stopTest();
        }
        
        @isTest
        static void testPostalZipCode(){
            
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = 'MX';
            String zipCode = '11111';
            String orgAppName = 'ERP';

            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];
            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = acc[0].AccountNumber;
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            Test.startTest();
            validateComm(serializedRequest, 400);
            Test.stopTest();
        }
        
        @isTest
        static void testSourceCode(){
            
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = 'US';
            String zipCode = '10101';
            String orgAppName = 'ERP';

            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];
            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = acc[0].AccountNumber;
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            Test.startTest();
            validateComm(serializedRequest, 400);
            Test.stopTest();
        }
        
        
        @isTest
        static void testRequired(){
            
            String recType = 'Commercial Account Type';
            String accNum = '1010101010101011';
            String accCountry = '';
            String zipCode = '';
            String orgAppName = '';

            List<Account> acc = [SELECT Id, Name, Source__c, AccountNumber, Account_AR_Zip__c FROM Account WHERE AccountNumber =: accNum];
            API_POS_GenerateJSON.Request TEST_ACC_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_ACC_REQUEST.accountNumber = '';
            TEST_ACC_REQUEST.accountCountry = accCountry;
            TEST_ACC_REQUEST.postalZipCode = zipCode;
            TEST_ACC_REQUEST.originApplicationName = orgAppName;
            
            String serializedRequest = JSON.serialize(TEST_ACC_REQUEST);
            Test.startTest();
            
            validateComm(serializedRequest, 400);
            Test.stopTest();
        }

        // Mock callout class 
        private class MockHttpResponse implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest req) {
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setHeader('x-cat-consumer-key', 'Test');
                res.setStatusCode(200);
                String responseBody = '{"identifiers":{"customerId":"C123","accountId":"A123","cardLast4":"1234"},' +
                                    '"meta":{"expirationDate":"2024-12-31","status":"Active"},' +
                                    '"companyInformation":{"accountType":"Corporate","billingType":"Monthly","companyId":"C123","corpAccountLast4":"1234"},' +
                                    '"typev":"TypeV","authorizationLevel":"Level1",' +
                                    '"currentBalance":{"currencyv":"USD","value":"1000.00"},' +
                                    '"statementBalance":{"currencyv":"USD","value":"1500.00"},' +
                                    '"cashSinceLastCycle":{"currencyv":"USD","value":"500.00"},' +
                                    '"purchasesSinceLastCycle":{"currencyv":"USD","value":"200.00"},' +
                                    '"availableBalanceInformation":{"maxAvailableBalance":{"currencyv":"USD","value":"2000.00"},"availableBalance":{"currencyv":"USD","value":"1800.00"},"availableBalanceAtPosting":{"currencyv":"USD","value":"1700.00"}},' +
                                    '"paymentDueDate":"2024-08-01","billingDay":"15","openedDate":"2023-01-01","lastBillingDate":"2024-06-15","previousStatementDate":"2024-06-01","expirationDate":"2025-01-01","firstUseDate":"2023-01-10"}';
                res.setBody(responseBody);
                return res;
            }
        }
        
        private class MockHttpResponse1 implements HttpCalloutMock {
             public HTTPResponse respond(HTTPRequest req) {
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setHeader('x-cat-consumer-key', 'Test');
                res.setStatusCode(200);
                String responseBody = ' ';
                res.setBody(responseBody);
                return res;
            }
        }
        
        private class MockHttpResponse2 implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest req) {
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setHeader('x-cat-consumer-key', 'Test');
                res.setStatusCode(200);
                String responseBody = '{"identifiers":{"customerId":"C123","accountId":"A123","cardLast4":"1234"},' +
                                    '"meta":{"expirationDate":"2024-12-31","status":"Active"},' +
                                    '"companyInformation":{"accountType":"Corporate","billingType":"Monthly","companyId":"C123","corpAccountLast4":"1234"},' +
                                    '"typev":"TypeV","authorizationLevel":"Level1",' +
                                    '"currentBalance":{"currencyv":"USD","value":"1000.00"},' +
                                    '"statementBalance":{"currencyv":"USD","value":"1500.00"},' +
                                    '"cashSinceLastCycle":{"currencyv":"USD","value":"500.00"},' +
                                    '"purchasesSinceLastCycle":{"currencyv":"USD","value":"200.00"},' +
                                    '"availableBalanceInformation":{"maxAvailableBalance":{"currencyv":"USD","value":"2000.00"},"availableBalance":null,"availableBalanceAtPosting":{"currencyv":"USD","value":"1700.00"}},' +
                                    '"paymentDueDate":"2024-08-01","billingDay":"15","openedDate":"2023-01-01","lastBillingDate":"2024-06-15","previousStatementDate":"2024-06-01","expirationDate":"2025-01-01","firstUseDate":"2023-01-10"}';
                res.setBody(responseBody);
                return res;
            }
        }
    }