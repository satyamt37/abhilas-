@isTest
public with sharing class API_POS_Card_TransactionsVoidHandlerTest {
    @TestSetup
    static void setup() {
        POS_Transactions__c tran1 = new POS_Transactions__c(
            Dealer_Code__c = 'DL1124'
        );
        insert tran1;
        TA_Country__c TEST_COUNTRY = new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US',
            TA_Locale__c = 'en_US'
        );
        insert TEST_COUNTRY;
        TA_MerchandiseProgram__c testMerchandiseProgram = new TA_MerchandiseProgram__c(
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer'),
            Description__c = 'This is a test description!',
            Offer_Designation__c = '',
            Disclaimer__c = '',
            Country__c = TEST_COUNTRY.Id,
            Minimum_Cost__c = 1,
            Maximum_Cost__c = 10000,
            CurrencyIsoCode = 'USD',
            Start_Date__c  = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgram;
        Account TEST_ACCOUNT = new Account(Name='Test Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                           Source__c = 'TSYS_MX', AccountNumber = '8401010303050512', Account_Country__c = 'MX', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
                                          );
        insert TEST_ACCOUNT;
        
        POS_Transaction_Details__c posTransaction1 = new POS_Transaction_Details__c(
            Batch_Status__c=API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c,
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQ',
            Dealer_Code__c = 'DL1123',
            POS_Transaction_Number__c = tran1.Id,
            Transacting_Account_Number__c ='8401010303050512',
            Transaction_Date__c=DateTime.newInstance(2024, 01, 9, 1, 1, 1),
            Transacting_Account_Name__c='Test Account',
            Approval_Code__c ='test',
            Account__c = TEST_ACCOUNT.Id,
            Sub_Account_Name__c='sub test123',
            Sub_Account_Number__c='12345',
            Financing_Offer__c=testMerchandiseProgram.ID
            
        );
        insert posTransaction1;
        
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='Test Location 1',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='USA',
            Dealer_Code__c='DL1123',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c = '33aa372a-a4e4-11ea-bb37-0242ac130002'
        );
        insert location1;
        
        
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAuthByCard', Long_Value__c = 'getauthorizationsbycard'));
        insert gpProperties;
        
        List<GP_Properties__c> gpPropertiesRemoveAuth = new List<GP_Properties__c>();
        gpPropertiesRemoveAuth.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = '/'));
        gpPropertiesRemoveAuth.add(new GP_Properties__c(Name = 'GC_CA_Web_RemoveAuthsByCardURL', Long_Value__c = 'removeauthorizationbycardnumber'));
        insert gpPropertiesRemoveAuth;
    }
    // Helper method used in each test case
    static void validate(String updateRequest,Decimal expectedStatusCode){
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/dealer/transactions/void';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', '33aa372a-a4e4-11ea-bb37-0242ac130002');
        RestContext.request.requestBody = Blob.valueOf(updateRequest);
        if(expectedStatusCode == 200){
        	String responseBody = '{"identifiers":{"cardLast4":"7890"}, "authorizations":[ {"type":"PURCHASE","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"test","authorizationCode":"test","response":"APPROVED"}]}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        }
        RestContext.response = new RestResponse();
        API_POS_Card_Dealer_TransactionsVoid.run();
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    static void validateCommerceCard(String updateRequest,Decimal expectedStatusCode){
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/transactions/void';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', '33aa372a-a4e4-11ea-bb37-0242ac130002');
        RestContext.request.requestBody = Blob.valueOf(updateRequest);
         if(expectedStatusCode == 200){
        	String responseBody = '{"identifiers":{"cardLast4":"7890"}, "authorizations":[ {"type":"PURCHASE","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"test","authorizationCode":"test","response":"APPROVED"}]}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        }
        RestContext.response = new RestResponse();
        API_POS_Card_Commerce_TransactionsVoid.run();
        System.debug('Response Commerce card '+RestContext.response);
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    @isTest
    static void testHappyResponse() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validate(serializedRequest,200);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testinvalidAccountsourceDBDealerResponse() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, SOURCE__c,Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        testAccount[0].SOURCE__c='SYST_KL';
        update testAccount;
        String posid =transactiondetails.ID;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validate(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testInvalidPosTrxStatusDealerResponse() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Transaction_Status__c=API_POS_Constants.RETURNED;
        update transactiondetails;
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validate(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testInvalidaccountIdDealerResponse() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId='000000000000000000';
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validate(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testInvalidDealerLocationIdDealerResponse() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        dealerLocation[0].Dealer_Name__c='dflqwe';
        dealerLocation[0].Dealer_Code__c='sw123';
        update dealerLocation;
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validate(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    
    
    @isTest
    static void testEmptyTRXList() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid ='000000000000';
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        Test.startTest();
        validate(serializedRequest,400);
        Test.stopTest();
    }
    @isTest
    static void testTRXStatusList() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, 
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Batch_Status__c=API_POS_Constants.CAPTURING;
        update transactiondetails;
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        Test.startTest();
        validate(serializedRequest,400);
        Test.stopTest();
    }
    @isTest
    static void testTRXStatusList2() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Batch_Status__c='';
        transactiondetails.Transaction_Status__c=API_POS_Constants.VOIDED;
        update transactiondetails;
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        Test.startTest();
        validate(serializedRequest,400);
        Test.stopTest();
    }
    @isTest
    static void testemptyAccList3() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c];
        transactiondetails.Batch_Status__c='';
        transactiondetails.Transaction_Status__c=API_POS_Constants.VOIDED;
        update transactiondetails;
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= '00000000000';
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        Test.startTest();
        validate(serializedRequest,400);
        Test.stopTest();
    }
    @isTest
    static void testemptyDealerLocList() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c];
        transactiondetails.Batch_Status__c='';
        transactiondetails.Transaction_Status__c=API_POS_Constants.VOIDED;
        update transactiondetails;
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId=testAccount[0].Id;
        string dealLocId='00000000000';
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        Test.startTest();
        validate(serializedRequest,400);
        Test.stopTest();
    }
    @isTest
    static void testDealerLocList() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,Account__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        
        Account TEST_ACCOUNT2 = new Account(
            Name = 'Test Account 1',
            AccountNumber = '8401010303050512',
            CurrencyIsoCode = 'USD',
            Source__c = 'AU_AU',
            Account_Country__c='AU',
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        insert TEST_ACCOUNT2;
        transactiondetails.Batch_Status__c='Initializing';
        transactiondetails.Transaction_Status__c='';
        //transactiondetails.Account__c=TEST_ACCOUNT2.Id;
        update transactiondetails;
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        Test.startTest();
        validate(serializedRequest,400);
        Test.stopTest();
    }
    static GC_CA_Web_TSYS_GenerateJSON.WebRequest buildRequest() {
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = new GC_CA_Web_TSYS_GenerateJSON.WebRequest();
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c,Transaction_Date__c,Approval_Code__c
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        request.cardNumber = '1234567890123456';
        request.to = '2024-04-07';
        request.fromv = '2024-01-01';
        return request;
    }
    @isTest 
    static void testGetAuthorizations_Success() {
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"7890"}}';
        // String responseBody = '{"identifiers":{"cardLast4":"7890"} "authorizations":[ {"type":"PURCHASE","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"test","response":"APPROVED"}]}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(request);
        Test.stopTest();
        // Assert
        System.assertEquals('7890', response.identifiers.cardLast4);
    }
    @isTest
    static void testGetAuthorizations_Error() {
        Test.startTest();
        String responseBody = '{"detail":"Invalid cardNumber","title":"Validation Error","errors":[{"message":"Invalid cardNumber provided"}],"status":"422"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 404));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response =  GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(request);
        Test.stopTest();
        // Assert
        System.assertEquals(422, response.status);
        System.assertEquals('Invalid cardNumber', response.detail);
        System.assertEquals('Validation Error', response.title);
        System.assertEquals('Invalid cardNumber provided', response.errors[0].message);
    }
    
    static GC_CA_Web_TSYS_GenerateJSON.WebRequest buildRequestRemoveAuth() {
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = new GC_CA_Web_TSYS_GenerateJSON.WebRequest();
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c,Transaction_Date__c,Approval_Code__c
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        request.virtualCardReversal = false;
        request.typev = API_POS_Constants.PURCHASE_REVERSAL;
        
        request.cardNumber = transactiondetails.Transacting_Account_Number__c;
        
        GC_CA_Web_TSYS_GenerateJSON.Amount amount = new GC_CA_Web_TSYS_GenerateJSON.Amount();
        amount.value = '100.00';
        amount.currencyv = 'MXN';
        request.amount = amount;
        request.authorizationId = '1234567890';
        return request;
    }
    @isTest 
    static void testRemoveAuthorizations_Success() {
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"7890"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequestRemoveAuth();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = GC_CA_Web_RemoveAuthorizations.RemoveAuthorizationsByCard(request);
        Test.stopTest();
        // Assert
        System.assertEquals('7890', response.identifiers.cardLast4);
    }
    
    @isTest
    static void testRemoveAuthorizations_Error() {
        Test.startTest();
        String responseBody = '{"detail":"Invalid cardNumber","title":"Validation Error","errors":[{"message":"Invalid cardNumber provided"}],"status":"422"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 404));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequestRemoveAuth();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = GC_CA_Web_RemoveAuthorizations.RemoveAuthorizationsByCard(request);
        Test.stopTest();
        // Assert
        System.assertEquals(422, response.status);
        System.assertEquals('Invalid cardNumber', response.detail);
        System.assertEquals('Validation Error', response.title);
        System.assertEquals('Invalid cardNumber provided', response.errors[0].message);
    } 
    @isTest
    static void testHappyResponseCommerceCard() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c,Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber,Source__c, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            //updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName='PCC';
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validateCommerceCard(serializedRequest,200);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testInvalidPosTransactionIdCommerceCard() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c,Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber,Source__c, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid ='000000000000000000';
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            //updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName='PCC';
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validateCommerceCard(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testInvalidaccountIdCommerceCard() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c,Dealer_Code__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber,Source__c, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        System.Debug('posTrx Id '+posid);
        String accId= '000000000000000000';
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            //updateOrderRequest.dealerLocationId=dealLocId;
            updateOrderRequest.originApplicationName='PCC';
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validateCommerceCard(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest
    static void testInvalidaccountsourceDBCommerceCard() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.Debug('posTrx query '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c,Dealer_Code__c FROM Dealer_Location__c];
        List<Account> testAccount = [ SELECT ID, Name, AccountNumber,SOURCE__c, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                     FROM Account where Name ='Test Account'];
        testAccount[0].SOURCE__c='SYST_VS';
        update testAccount;
        String posid =transactiondetails.Id;
        System.Debug('posTrx Id '+posid);
        String accId= testAccount[0].Id;
        string dealLocId=dealerLocation[0].Id;
        try{
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=accId;
            updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
            updateOrderRequest.originApplicationName='PCC';
            String serializedRequest = JSON.serialize(updateOrderRequest);
            Test.startTest();
            validateCommerceCard(serializedRequest,400);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    @isTest 
    static void testapiVoidValidations_Success() {
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                               Transacting_Account_Name__c, Transacting_Account_Number__c,Transaction_Date__c,Approval_Code__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE  Dealer_Name__c = 'SOTREQ'];
        GC_CA_POS_APIGenericJSON.APIRequest authRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
        
        DateTime dateTrans = transactiondetails[0].Transaction_Date__c; 
        datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day());
        authRequest.accountNumber = transactiondetails[0].Transacting_Account_Number__c;
        authRequest.effectiveDate = dateTransaction.format('yyyy-MM-dd');
        // return authRequest;
    }
}