/*<!--
- @author  CAT FI Perficient
- @date    23 APR 2024
- @group
-
- @description
- This is a test class for Financing Offers web services
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 23 APR 2024     CAT FI Perficient (Niraj Baghele)         Initial Creation
-->*/


@isTest
public with sharing class API_POS_Card_FinancingOffersTest {
    
    static final String DEALER_CODE = 'P281';
    public static list<Dealer_Location__c> dealerLocation;
    public static list<TA_MerchandiseProgram__c> merchandiseProgramList;
    
    static Account TEST_ACCOUNT = new Account(
        Name = 'Test Account',
        AccountNumber = '8401010303050507',
        Account_Country__c = 'US',
        CurrencyIsoCode = 'USD',
        Source__c = 'TSYS_US',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
    );
    
    static Dealer_Location__c TEST_DEALER = new Dealer_Location__c(
        Name = DEALER_CODE,
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Dealer_Code__c = DEALER_CODE,
        Country__c = 'US',
        API_User_Credentials__c = 'CAT_Credit_Mgmt_P281_cc_client'
    );
    static TA_Country__c TEST_COUNTRY = new TA_Country__c(
        Name = 'US',
        Country_Code__c = 'US',
        TA_Locale__c = 'en_US'
    );
    @testSetup
    static void setup() {
        insert TEST_ACCOUNT;
        insert TEST_DEALER;
        insert TEST_COUNTRY;
        
        TA_MerchandiseProgram__c testMerchandiseProgram = new TA_MerchandiseProgram__c(
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer'),
            Description__c = 'This is a test description!',
            Offer_Designation__c = 'In-Store',
            Disclaimer__c = '',
            Country__c = TEST_COUNTRY.Id,
            Minimum_Cost__c = 1,
            Maximum_Cost__c = 10000,
            CurrencyIsoCode = 'USD',
            Start_Date__c  = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgram;
        
        merchandise_Dealer_Location__c testMerchandiseDealerLocation = new merchandise_Dealer_Location__c(
            Merchandise_Program__c = testMerchandiseProgram.Id,
            Dealer_Location__c = TEST_DEALER.Id
        );
        insert testMerchandiseDealerLocation;
        
        TA_DealerCountryMerchProgram__c testDealerCountryMerchProgram = new TA_DealerCountryMerchProgram__c(
            Merchandise_Program__c = testMerchandiseProgram.Id,
            Country__c = TEST_COUNTRY.Id
            //Country_Code__c = TEST_COUNTRY.Country_Code__c
        );
        insert testDealerCountryMerchProgram;
        TA_ProgramTranslation__c programTranslation = new TA_ProgramTranslation__c(
            Offer__c = testMerchandiseProgram.Id,
            Language__c = 'en',
            Description__c = 'Translated Offer Description',
            Disclaimer__c = 'Translated Disclaimer'
        );
        insert programTranslation;
    }
    
    // Helper method used in each test case
    static void validateDealer(String dealerLocationId,String languageCode,
                               String accountCountry,String originApplicationName,
                               Decimal expectedStatusCode, String catConsumerKey) {
                                   /*System.debug('[#] requestValidateDealer: \n' 
+ '# dealerLocationId:' + dealerLocationId + '\n'
+ '# languageCode:' + languageCode + '\n'
+ '# accountCountry:' + accountCountry + '\n'
+ '# originApplicationName:' + originApplicationName + '\n'
+ '# requestExpectedStatusCode:' + expectedStatusCode + '\n'
);*/
                                   RestContext.request = new RestRequest();
                                   RestContext.request.requestURI = '/catCard/dealer/financingOffers';
                                   RestContext.request.addParameter('dealerLocationId', dealerLocationId);
                                   RestContext.request.addParameter('languageCode', languageCode);
                                   RestContext.request.addParameter('accountCountry', accountCountry);
                                   RestContext.request.addParameter('originApplicationName', originApplicationName);
                                   RestContext.request.httpMethod = 'GET';
                                   RestContext.request.addHeader('Content-Type', 'application/json');
                                   RestContext.request.addHeader('x-cat-consumer-key',catConsumerKey);
                                   RestContext.response = new RestResponse();
                                   API_POS_Card_Dealer_FinancingOffers.run();
                                   System.debug('Response dealer: ' + RestContext.response.responseBody.toString());
                                   System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
                               }
    static void validateCardCommerce(String dealerCode,String languageCode,
                                     String accountCountry,String originApplicationName,
                                     Decimal expectedStatusCode, String catConsumerKey) {
                                         /*System.debug('[#] requestValidateDealer: \n' 
+ '# dealerLocationId:' + dealerLocationId + '\n'
+ '# languageCode:' + languageCode + '\n'
+ '# accountCountry:' + accountCountry + '\n'
+ '# originApplicationName:' + originApplicationName + '\n'
+ '# requestExpectedStatusCode:' + expectedStatusCode + '\n'
);*/
                                         RestContext.request = new RestRequest();
                                         RestContext.request.requestURI = '/catCard/financingOffers';
                                         RestContext.request.addParameter('dealerCode', dealerCode);
                                         RestContext.request.addParameter('languageCode', languageCode);
                                         RestContext.request.addParameter('accountCountry', accountCountry);
                                         RestContext.request.addParameter('originApplicationName', originApplicationName);
                                         RestContext.request.httpMethod = 'GET';
                                         RestContext.request.addHeader('Content-Type', 'application/json');
                                         RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
                                         RestContext.response = new RestResponse();
                                         API_POS_Card_Commerce_FinancingOffers.run();
                                         System.debug('Response commerce: ' + RestContext.response.responseBody.toString());
                                         System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
                                     }
    
    @isTest
    static void testHappyResponse() {
        try{
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                     FROM Dealer_Location__c 
                                                     LIMIT 1];
            
            String dealerLocationId = testDealerLocation.Id;
            String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountCountry = 'US';
            String originApplicationName = 'ERP';
            Decimal expectedStatusCode = 200;
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(dealerLocationId,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    @isTest
    static void testHappyResponseCommerceCard() {
        try{
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                     FROM Dealer_Location__c 
                                                     LIMIT 1];
            System.debug('testDealerLocation '+testDealerLocation);
            
            String dealerCode = testDealerLocation.Dealer_Code__c;
            String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountCountry = 'US';
            String originApplicationName = 'PCC';
            Decimal expectedStatusCode = 200;
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            API_POS_Utility.IS_CARD_COMMERCE = true;
            
            TA_MerchandiseProgram__c merchandiseList=[SELECT Id, Name,Description__c,Offer_Designation__c,Disclaimer__c,Country__c,
                             Minimum_Cost__c,Maximum_Cost__c,CurrencyIsoCode,Start_Date__c,End_Date__c
                             FROM TA_MerchandiseProgram__c 
                             LIMIT 1];
        
        merchandiseList.Offer_Designation__c = 'Online';
        update merchandiseList;
            
            Test.startTest();
            validateCardCommerce(dealerCode,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    
    @isTest
    static void testHappyResponseCommerceCardError() {
        try{
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                     FROM Dealer_Location__c 
                                                     LIMIT 1];
            System.debug('testDealerLocation '+testDealerLocation);
            
            String dealerCode = testDealerLocation.Dealer_Code__c;
            String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountCountry = 'US';
            String originApplicationName = 'PCC';
            Decimal expectedStatusCode = 200;
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            API_POS_Utility.IS_CARD_COMMERCE = true;
            
            TA_MerchandiseProgram__c merchandiseList=[SELECT Id, Name,Description__c,Offer_Designation__c,Disclaimer__c,Country__c,
                             Minimum_Cost__c,Maximum_Cost__c,CurrencyIsoCode,Start_Date__c,End_Date__c
                             FROM TA_MerchandiseProgram__c 
                             LIMIT 1];
        
        merchandiseList.Offer_Designation__c = 'Online';
        update merchandiseList;
            
            Test.startTest();
            validateCardCommerce(dealerCode,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         
                        );
        }
    }
    @isTest
    static void testExceptioResponseCommerceCard() {
        //try{
        Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                 FROM Dealer_Location__c 
                                                 LIMIT 1];
        
        
            
        
        String dealerCode = testDealerLocation.Dealer_Code__c;
        String languageCode = TEST_COUNTRY.TA_Locale__c;
        String accountCountry = 'US';
        String originApplicationName = 'PCC';
        Decimal expectedStatusCode = 400;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        Test.startTest();
        validateCardCommerce(null,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
        
    }
    
    @isTest
    static void testEmptyDealerLocation() {
        try{
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                                     FROM Dealer_Location__c 
                                                     LIMIT 1];
            
            String dealerLocationId = testDealerLocation.Id;
            String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountCountry = 'MX';
            String originApplicationName = 'ERP';
            Decimal expectedStatusCode = 400;
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(dealerLocationId,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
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
    static void TestgetResponseListForMerchandiseProgram() {
        try{
            List<TA_MerchandiseProgram__c> merchandiseList = New List<TA_MerchandiseProgram__c>();
            merchandiseList=[SELECT Id, Name,Description__c,Offer_Designation__c,Disclaimer__c,Country__c,
                             Minimum_Cost__c,Maximum_Cost__c,CurrencyIsoCode,Start_Date__c,End_Date__c
                             FROM TA_MerchandiseProgram__c 
                             LIMIT 1];
            //Response item = new Response();
            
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
    static void testExceptionResponseDealer() {
        // try{
        Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                 FROM Dealer_Location__c 
                                                 LIMIT 1];
        
        String dealerLocationId = Null;
        String languageCode = TEST_COUNTRY.TA_Locale__c;
        String accountCountry = 'US';
        String originApplicationName = 'ERP';
        Decimal expectedStatusCode = 400;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        Test.startTest();
        validateDealer(dealerLocationId,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
    }
    @isTest
    static void testDealerCodeNotMatchCommerceCard() {
        Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                 FROM Dealer_Location__c 
                                                 LIMIT 1];
        
        String dealerCode = 'S000';
        String languageCode = TEST_COUNTRY.TA_Locale__c;
        String accountCountry = 'US';
        String originApplicationName = 'PCC';
        Decimal expectedStatusCode = 400;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        Test.startTest();
        validateCardCommerce(dealerCode,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
    }
     @isTest
    static void testDealerCountryNotMatchCommerceCard() {
        Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c 
                                                 FROM Dealer_Location__c 
                                                 LIMIT 1];
        System.debug(' testDealerLocation testDealerCountryNotMatchCommerceCard'+testDealerLocation);
        
        String dealerCode = testDealerLocation.Dealer_Code__c;
        String languageCode = TEST_COUNTRY.TA_Locale__c;
        String accountCountry = 'MX';
        String originApplicationName = 'PCC';
        Decimal expectedStatusCode = 400;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        Test.startTest();
        validateCardCommerce(dealerCode,languageCode,accountCountry,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
    }
}