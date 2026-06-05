@isTest
public class API_POS_Card_Dealer_AccountSearchTest {
    static final String DEALER_CODEAU = 'D123';
    static final String USER_EMAIL = 'pos_test@cat.com.invalid';
    @TestSetup
    static void setupData() {
        Account testCorpAccount = new Account(Name='Test Corp Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                              Source__c = 'TSYS_US', Account_AR_Country__c='US',AccountNumber = '1234567890', Account_Country__c = 'US', CCAN__c='1234730543270076', Account_Classification_TSYS__c = API_POS_Constants.CORPORATE
                                             );
        insert testCorpAccount;
        
        Account testSubAccount = new Account(Name='Test Sub Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                             Source__c = 'TSYS_US', AccountNumber = '0123456789', Account_Country__c = 'US', Account_AR_Country__c='US',CCAN__c='1234730543270075', Account_Classification_TSYS__c = API_POS_Constants.SUB_ACCOUNT, ParentId = testCorpAccount.Id
                                            );
        insert testSubAccount;
        
        Account testIndividualAccount = new Account(Name='Test IndividualAccount', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                                    Source__c = 'TSYS_US', AccountNumber = '8401010303050512', Account_Country__c = 'US',Account_AR_Country__c='US', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL, ParentId = testSubAccount.Id
                                                   );
        insert testIndividualAccount;
         Contact testContact = new Contact(
             Firstname='Test1',
            LastName = 'Contact1',
            AccountId = testIndividualAccount.Id,
            Email = USER_EMAIL
        );
        insert testContact;
        
        Dealer_Location__c TEST_DEALERUS = new Dealer_Location__c(
            Name = DEALER_CODEAU,
            Dealer_Name__c = 'Test DealerUS',
            Dealer_Location_Name__c = 'Test Dealer LocUS',
            Dealer_Code__c = DEALER_CODEAU,
            Country__c = 'US',
            API_User_Credentials__c = 'CAT_Credit_Mgmt_D123_cc_client'
        );
        insert TEST_DEALERUS;
        
        
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'MXN', CPC_POS_Currency_Code__c = 'MXN', GP_Currency_Code__c = 'MXN', Country_Code__c = 'MX');
        insert testCountry;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;
        
        POS_Transaction_Details__c testPosTransactionDetails = new POS_Transaction_Details__c();
        testPosTransactionDetails.POS_Transaction_Number__c = posTransactions.Id;
        testPosTransactionDetails.Transaction_Type__c = API_POS_Constants.SALE;
        testPosTransactionDetails.Transaction_Status__c = API_POS_Constants.APPROVED;
        testPosTransactionDetails.Batch_Status__c = API_POS_Constants.CAPTURED;
        testPosTransactionDetails.Tender_Amount__c = 8130.60;
        testPosTransactionDetails.Dealer_Code__c = DEALER_CODEAU;
        testPosTransactionDetails.Dealer_Location_Code__c = DEALER_CODEAU;
        insert testPosTransactionDetails;
    }
    
    
    // Helper method used in each test case
    
    static void validateDealer(String serializedRequest,String catConsumerKey, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/dealer/accounts/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Card_Dealer_AccountSearch.run();
        System.debug('Response card dealer acc search: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    
    
    @isTest
    static void testHappyResponse() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
        System.debug('testDealer '+testDealer);
        try{
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '0512';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            
            system.debug('**TEST_DEALER_REQUEST 104**'+TEST_DEALER_REQUEST);
            
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            System.debug('Request card dealer acc search: ' + serializedRequest);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
            //}
        }catch(exception e){
            System.debug('***Message: ' + e.getMessage());    
            System.debug('***Cause: ' + e.getCause());    
            System.debug('****Line number: ' + e.getLineNumber());    
            System.debug('****Stack trace: ' + e.getStackTraceString());
        }
        
    }
     @isTest
    static void testInvalidAccountLast4DealerResponse() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '1112';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
     @isTest
    static void testInvalidAccountNumberLengthDealerResponse() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        testIndividualAccount.AccountNumber='2345654321';
        update testIndividualAccount;
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '1112';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
    @isTest
    static void testInvalidAccountNumberDealerResponse() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        testIndividualAccount.AccountNumber='2345654321111012';
        update testIndividualAccount;
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '1112';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
     @isTest
    static void testInvalidAccountNumbelast4LengthrDealerResponse() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '111';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
    
     static void validateDealer1(String serializedRequest,String catConsumerKey, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/dealer/account/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Card_Dealer_AccountSearch.run();
        System.debug('Response card dealer acc search: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    @isTest
    static void testInvalidAData() {
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = '123454789';
            TEST_DEALER_REQUEST.accountLast4 = '111';
            TEST_DEALER_REQUEST.accountCountry ='MX';
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Boolean exceptionThrown = false;
            Test.startTest();
        try{
             // Successful: 200
            validateDealer1(serializedRequest,catConsumerKey,200);
        }catch (Exception e) {
            exceptionThrown = true;
        }
           
            Test.stopTest();
        
    }
     @isTest
    static void testInvalidCountry() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '111';
            TEST_DEALER_REQUEST.accountCountry =null;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey = ''; //testDealer.API_User_Credentials__c
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,400);
            Test.stopTest();
        
    }
     @isTest
    static void testInvalidAccountNumber() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '1111';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey = testDealer.API_User_Credentials__c; //testDealer.API_User_Credentials__c
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
    
     @isTest
    static void testInvalidAccountLast4() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountLast4 = '111';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey = testDealer.API_User_Credentials__c; //testDealer.API_User_Credentials__c
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
     @isTest
    static void testValidAccountLast4() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountLast4 = '1111';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey = testDealer.API_User_Credentials__c; //testDealer.API_User_Credentials__c
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,200);
            Test.stopTest();
        
    }
     @isTest
    static void testInvalidIndivAccName() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.individualAccountName = 'ab';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey = testDealer.API_User_Credentials__c; //testDealer.API_User_Credentials__c
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,400);
            Test.stopTest();
        
    }
    @isTest
    static void testInvalidCorpAccName() {
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        //System.debug('testIndividualAccount '+testIndividualAccount);
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        //System.debug('testCorporateAccount '+testCorporateAccount);
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.corporateAccountName  = 'ab';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey = testDealer.API_User_Credentials__c; //testDealer.API_User_Credentials__c
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            Test.startTest();
            // Successful: 200
            validateDealer(serializedRequest,catConsumerKey,400);
            Test.stopTest();
        
    }
    
}