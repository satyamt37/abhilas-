@isTest
public with sharing class API_POS_TransactionsPatchHandlerTest {
    @TestSetup
    static void setup() {
        Account TEST_ACCOUNT = new Account(
            Name = 'Test Account',
            AccountNumber = '8401010303050512',
            CurrencyIsoCode = 'MXN',
            Source__c = 'TSYS_MX',
            Account_Country__c='MX',
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
        );
        insert TEST_ACCOUNT;
        POS_Transactions__c tran1 = new POS_Transactions__c(
            Dealer_Code__c = 'DL1124'
        );
        insert tran1;
        TA_Country__c TEST_COUNTRY = new TA_Country__c(
            Name = 'MX',
            Country_Code__c = 'MX',
            TA_Locale__c = 'es_MX'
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
            CurrencyIsoCode = 'MXN',
            Start_Date__c  = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgram;
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='Test Location 1',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='MX',
            Dealer_Code__c='DL1123',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c = 'CAT_Credit_Mgmt_DL1123_cc_client',
            Merchant_ID__c='020010000',
            Merchant_Category_Code__c='2345'
        );
        insert location1;
        POS_Transaction_Details__c posTransaction1 = new POS_Transaction_Details__c(
            Batch_Status__c='',
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQ',
            Dealer_Code__c = 'DL1123',
            POS_Transaction_Number__c = tran1.Id,
            Transacting_Account_Number__c ='8401010303050512',
            Transaction_Date__c=Date.newInstance(2024, 01, 9),
            Transacting_Account_Name__c='Test Account',
            Approval_Code__c ='048785',
            Dealer_Customer_Number__c = 'DLNM1',
            Auth_ID__c='6789',
            // Account__c = TEST_ACCOUNT.Id,
            Sub_Account_Name__c='sub test123',
            Sub_Account_Number__c='12345',
            CurrencyIsoCode='MXN',
            Financing_Offer__c=testMerchandiseProgram.ID,
            Country__c=TEST_COUNTRY.ID,
            Dealer_Location_Code__c='DL1123',
            Dealer_Location__c=location1.Id,
            Transaction_Type__c = 'Sale',
            Tender_Amount__c=9.00
        );
        insert posTransaction1;
        
         Account TEST_ACCOUNT_AU = new Account(
            Name = 'Test Account AU',
            AccountNumber = '840101030305051222',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_Country__c='AU',
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
        );
        insert TEST_ACCOUNT_AU;
        POS_Transactions__c tranAU = new POS_Transactions__c(
            Dealer_Code__c = 'DL1124AU'
        );
        insert tranAU;
        TA_Country__c TEST_COUNTRY_AU = new TA_Country__c(
            Name = 'AU',
            Country_Code__c = 'AU',
            TA_Locale__c = 'en_AU'
        );
        insert TEST_COUNTRY_AU;
        TA_MerchandiseProgram__c testMerchandiseProgramAU = new TA_MerchandiseProgram__c(
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer'),
            Description__c = 'This is a test description!',
            Offer_Designation__c = '',
            Disclaimer__c = '',
            Country__c = TEST_COUNTRY_AU.Id,
            Minimum_Cost__c = 1,
            Maximum_Cost__c = 10000,
            CurrencyIsoCode = 'AUD',
            Start_Date__c  = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgramAU;
        Dealer_Location__c locationAU = new Dealer_Location__c(
            Name='Test Location AU',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='AU',
            Dealer_Code__c='DL1123AU',
            Dealer_Name__c = 'SOTREQAU',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c = 'CAT_Credit_Mgmt_DL1123_cc_client',
            Merchant_ID__c='020010000',
            Merchant_Category_Code__c='2345'
        );
        insert locationAU;
        POS_Transaction_Details__c posTransactionAU = new POS_Transaction_Details__c(
            Batch_Status__c='',
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQAU',
            Dealer_Code__c = 'DL1123',
            POS_Transaction_Number__c = tranAU.Id,
            Transacting_Account_Number__c ='8401010303050512',
            Transaction_Date__c=Date.newInstance(2024, 01, 9),
            Transacting_Account_Name__c='Test Account AU',
            Approval_Code__c ='1234',
            Auth_ID__c='6789',
            // Account__c = TEST_ACCOUNT.Id,
            Sub_Account_Name__c='sub test123',
            Sub_Account_Number__c='12345',
            CurrencyIsoCode='AUD',
            Financing_Offer__c=testMerchandiseProgram.ID,
            Country__c=TEST_COUNTRY_AU.ID,
            Dealer_Location_Code__c='DL1123',
            Dealer_Location__c=locationAU.Id,
            Transaction_Type__c = 'Sale',
            Tender_Amount__c=9.00
        );
        insert posTransactionAU;
        
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAuthByCard', Long_Value__c = 'getauthorizationsbycard'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_ReqAuthByCardnumber', Long_Value__c = 'getauthorizationsbycardnumber'));
        insert gpProperties;
        
        List<GP_Properties__c> gpPropertiesRemoveAuth = new List<GP_Properties__c>();
        gpPropertiesRemoveAuth.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpPropertiesRemoveAuth.add(new GP_Properties__c(Name = 'GC_CA_Web_RemoveAuthsByCardURL', Long_Value__c = 'removeauthorizationbycardnumber'));
        insert gpPropertiesRemoveAuth;
    }
    // Helper method used in each test case
    static void validate(String updateRequest,String catConsumerKey,Decimal expectedStatusCode){
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/dealer/transactions';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
        RestContext.request.requestBody = Blob.valueOf(updateRequest);
        RestContext.response = new RestResponse();
        API_POS_Card_Dealer_Transactions.runPatch();
        System.debug('Response Test class: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    static void validateCommerce(String updateRequest,String catConsumerKey,Decimal expectedStatusCode){
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/transactions';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
        RestContext.request.requestBody = Blob.valueOf(updateRequest);
        RestContext.response = new RestResponse();
        API_POS_Card_Commerce_Transactions.run();
        System.debug('Response: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
     public class MockHttpResponseGenerator implements HttpCalloutMock {
         public Integer callCount = 0;
        public HTTPResponse respond(HTTPRequest req) {
            callCount++;
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            if (req.getEndpoint().contains('getauthorizationsbycardnumber')) {
                res.setBody('{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}');
            } else {
            res.setBody('{' +
                '"identifiers": {"cardLast4": "6909"},' +
                '"authorizations": [{' +
                    '"type": "PURCHASE",' +
                    '"amount": {"value": "287.16", "currency": "USD"},' +
                    '"dateTime": "2024-04-02T14:31:11.83-04:00",' +
                    '"authorizationId": "REFURUFVVEh8MjAyNC0wNC0wMlQxNDozMToxMS44MzAsVElNRUFVVEh8MTQzMTExODMw",' +
                    '"response": "APPROVED",' +
                    '"status": "MATCHED",' +
                    '"authorizationCode": "048785",' +
                    '"accountCurrencyCode": "USD",' +
                    '"merchant": {"categoryCode": "5072"},' +
                    '"authorizationMessageType": "INITIAL_AUTHORIZATION_REQUEST",' +
                    '"diversionIndicator": false,' +
                    '"processingInformation": "NORMAL_PROCESSING",' +
                    '"meta": {"originalCardNumber": "****", "responseReason": "APPROVED"}' +
                '}],' +
                '"transactionId": "56145500297269091712253174099"' +
            '}');
            }
            return res;
        }
    }
    /** mock  @isTest
static void testHappyResponse() {
POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
WHERE  Dealer_Name__c = 'SOTREQ'];
//transactiondetails.Approval_Code__c='';
// transactiondetails.Transaction_Type__c = 'Return';
//update transactiondetails;
System.debug('trx id '+transactiondetails);
List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
FROM Account where Name ='Test Account'];
String posid =transactiondetails.ID;
String accId= testAccount[0].ID;
string dealLocId=dealerLocation[0].Id;
API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
updateOrderRequest.posTransactionId = posid;
updateOrderRequest.accountId=accId;
updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
updateOrderRequest.dealerDocumentNumber='1000001';
updateOrderRequest.tenderAmount='12';
updateOrderRequest.tenderAmountForeignCurrency='25';
updateOrderRequest.tenderCurrency='MXN';
updateOrderRequest.tenderForeignCurrency='USD';
updateOrderRequest.dealerLocationId=dealLocId;
updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
String serializedRequest = JSON.serialize(updateOrderRequest);
String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
Test.startTest();
validate(serializedRequest,catConsumerKey,200);
Test.stopTest();
}*/
    @isTest
    static void testHappyResponseCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Source_Database__c='TS_US';
        //transactiondetails.Transaction_Type__c = 'Return';
        update transactiondetails;
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        // Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,200);
        Test.stopTest();
    }
     @isTest
    static void testExceptionResponseCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        // Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
         try {
        validateCommerce(null,catConsumerKey,400);
         }
         catch (Exception ex) {
           // System.assert(false, 'Exception should be caught inside the method, not thrown to the test.');
        }
        Test.stopTest();
    }
    @isTest
    static void testEmptyTRXListCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid ='000000000000';
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    
    @isTest
    static void testInvalidTenderCurrencyCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='udf';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,200);
        Test.stopTest();
    }
    @isTest
    static void testInvalidAccountCountryCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry='xx';
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testEmptyApprovalCodeCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Approval_Code__c='';
        transactiondetails.Transaction_Type__c = 'Return';
        update transactiondetails;
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,200);
        Test.stopTest();
    }
    @isTest
    static void testTRXStatusListMisMatchCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Batch_Status__c=API_POS_Constants.CAPTURING;
        update transactiondetails;
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testAccoutnNumbertMisMatchCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        testAccount[0].	AccountNumber='8401010303055512'	;
        update testAccount;			
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DL1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testDealerCodeMisMatchCommerce() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Dealer_Location__c,Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.dealerCode='DH1123';
        updateOrderRequest.originApplicationName='PCC';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerce(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testEmptyTRXList() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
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
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidTenderCurrencyDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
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
        updateOrderRequest.tenderCurrency='udf';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidAccountCountryDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry='yy';
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidApprovalCodeDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Approval_Code__c='';
        transactiondetails.Transaction_Type__c = 'Return';
        update transactiondetails;
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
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
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testTRXStatusListMisMatchDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Batch_Status__c=API_POS_Constants.CAPTURING;
        update transactiondetails;
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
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
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testAccoutnNumbertMisMatchDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        testAccount[0].	AccountNumber='8401010303055512'	;
        update testAccount;		
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testTenderAmountCurrencyCodeDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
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
        updateOrderRequest.tenderAmount= '10.00';
        updateOrderRequest.tenderAmountForeignCurrency='9.00';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency=null;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testTenderCurrencyNullDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.tenderAmount= '9.00';
        updateOrderRequest.tenderAmountForeignCurrency='9.00';
        updateOrderRequest.tenderCurrency=null;
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    @isTest
    static void testEmptyDealerLocationDealer() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, 
                                                         Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c 
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
        dealerLocation[0].Dealer_Name__c='DEWS';
        update dealerLocation;
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.Id;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].ID;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.tenderAmount= '10.00';
        updateOrderRequest.tenderAmountForeignCurrency='10.00';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    static GC_CA_Web_TSYS_GenerateJSON.WebRequest buildRequest() {
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = new GC_CA_Web_TSYS_GenerateJSON.WebRequest();
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c,Transaction_Date__c,Approval_Code__c
                                                         FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        DateTime dateTrans = transactiondetails.Transaction_Date__c; //Changed to DateTime for US 59221
        // datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day()); Commented out for US 59221
        request.transactionId=API_POS_Utility.generateRandomNumber();
        request.cardNumber = transactiondetails.Transacting_Account_Number__c;
        request.to = system.now().format('YYYY-MM-dd');
        request.fromv = dateTrans.format('yyyy-MM-dd');
        return request;
    }
    @isTest 
    static void testGetAuthorizations_Success() {
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"7890"}}';
        // String responseBody = '{"identifiers":{"cardLast4":"7890"} "authorizations":[ {"type":"PURCHASE","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"test","response":"APPROVED"}]}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequest();
        System.debug('auth request '+request);
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(request);
        System.debug('auth response '+response);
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
    static void testUnmatchedTrxRecapture() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Type__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c WHERE  Dealer_Name__c = 'SOTREQ'];
        System.debug('trx id '+transactiondetails.Id);
        transactiondetails.Approval_Code__c='';
        transactiondetails.Transaction_Type__c='Return';
        update transactiondetails;
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c FROM Dealer_Location__c];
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
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    
    @isTest
    static void testHappyResponse() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name,Tender_Amount__c,Approval_Code__c,Auth_ID__c,CurrencyIsoCode, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQ'];
        transactiondetails.Source_Database__c='TS_US';
        //transactiondetails.Transaction_Type__c = 'Return';
        update transactiondetails;
        System.debug('trx id '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c,Merchant_Category_Code__c,Merchant_ID__c
                                                   FROM Dealer_Location__c];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.tenderAmount='12';
        updateOrderRequest.tenderAmountForeignCurrency='25';
        updateOrderRequest.tenderCurrency='MXN';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        GC_CA_POS_APIGenericJSON.APIRequest authRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
         string amountValue=String.valueOf(transactiondetails.Tender_Amount__c);
        authRequest.patchAmount = updateOrderRequest.tenderAmount;
        authRequest.accountCountry =testAccount[0].Account_Country__c;
        authRequest.amount = amountValue;
        authRequest.merchantCategoryCode = dealerLocation[0].Merchant_Category_Code__c;
        authRequest.authorizationCurrency =transactiondetails.CurrencyIsoCode;
        authRequest.approvalCode = transactiondetails.Approval_Code__c;
        authRequest.authId = transactiondetails.Auth_ID__c;
        authRequest.storeNbr = dealerLocation[0].Merchant_ID__c;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        validate(serializedRequest,catConsumerKey,200);
        Test.stopTest();
    }
    
     @isTest
    static void testHappyResponseFISV() {
        POS_Transaction_Details__c transactiondetails = [SELECT Id, Name,Tender_Amount__c,Approval_Code__c,Auth_ID__c,CurrencyIsoCode, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c,
                                                         Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c
                                                         WHERE  Dealer_Name__c = 'SOTREQAU'];
        //transactiondetails.Approval_Code__c='';
        // transactiondetails.Transaction_Type__c = 'Return';
        //update transactiondetails;
        System.debug('trx id '+transactiondetails);
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c,API_User_Credentials__c,Merchant_Category_Code__c,Merchant_ID__c
                                                   FROM Dealer_Location__c WHERE Dealer_Code__c='DL1123AU'];
        List< Account> testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                                      FROM Account where Name ='Test Account AU' AND AccountNumber = '840101030305051222'];
        String posid =transactiondetails.ID;
        String accId= testAccount[0].ID;
        string dealLocId=dealerLocation[0].Id;
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=accId;
        updateOrderRequest.accountCountry=testAccount[0].Account_Country__c;
        updateOrderRequest.dealerDocumentNumber='1000001';
        updateOrderRequest.tenderAmount='12';
        updateOrderRequest.tenderAmountForeignCurrency='25';
        updateOrderRequest.tenderCurrency='AUD';
        updateOrderRequest.tenderForeignCurrency='USD';
        updateOrderRequest.dealerLocationId=dealLocId;
        updateOrderRequest.originApplicationName=API_POS_Constants.ERP;
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey=dealerLocation[0].API_User_Credentials__c;
        GC_CA_POS_APIGenericJSON.APIRequest authRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
         string amountValue=String.valueOf(transactiondetails.Tender_Amount__c);
        authRequest.patchAmount = updateOrderRequest.tenderAmount;
        authRequest.accountCountry =testAccount[0].Account_Country__c;
        authRequest.amount = amountValue;
        authRequest.merchantCategoryCode = dealerLocation[0].Merchant_Category_Code__c;
        authRequest.authorizationCurrency =transactiondetails.CurrencyIsoCode;
        authRequest.approvalCode = transactiondetails.Approval_Code__c;
        authRequest.authId = transactiondetails.Auth_ID__c;
        authRequest.storeNbr = dealerLocation[0].Merchant_ID__c;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        validate(serializedRequest,catConsumerKey,400);
        Test.stopTest();
    }
    
}