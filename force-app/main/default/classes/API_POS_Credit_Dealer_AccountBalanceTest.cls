@isTest
public with sharing class API_POS_Credit_Dealer_AccountBalanceTest {
    
    static Account TEST_ACCOUNT;
    static Dealer_Location__c testDealerLocation;
    static String OriginApplicationName='ERP';
    @testSetup
    static void setup() {
        TEST_ACCOUNT = new Account(
            Name = 'Test Account',
            AccountNumber = '8401010303050512',
            CurrencyIsoCode = 'USD',
            Source__c = 'AU_CPC',
            Account_Country__c='AU',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );
        insert TEST_ACCOUNT;
        
        //System.debug('account inserted id '+TEST_ACCOUNT.Id);
        testDealerLocation = new Dealer_Location__c(
            Name = 'T112',
            Country__c='AU',
            API_User_Credentials__c = '123'
        );
        insert testDealerLocation;
        //System.debug('Dealer location inserted id '+testDealerLocation.Id);
    }
    
    
    static void validate(String accountId, String dealerLocationId,String originApplicationName,
                         Decimal expectedStatusCode) {
                             RestContext.request = new RestRequest();
                             RestContext.request.requestURI = '/catCredits/dealer/accounts/' + accountId;
                             // RestContext.request.requestURI = '/services/apexrest/catCredits/dealer/accountBalance/' + accountId + '/' + dealerLocationId + '/' + originApplicationName;
                            // RestContext.request.addParameter('accountId', accountId);
                             RestContext.request.addParameter('dealerLocationId', dealerLocationId);
                             RestContext.request.addParameter('originApplicationName', originApplicationName);
                             RestContext.request.httpMethod = 'GET';
                             RestContext.request.addHeader('Content-Type', 'application/json');
                             RestContext.request.addHeader('x-cat-consumer-key', '123');
                             RestContext.response = new RestResponse();
                             API_POS_Credit_Dealer_AccountBalance.run();
                             System.debug('Response: ' + RestContext.response.responseBody.toString());
                             System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
                         }
    @isTest
    public static void successResponse() {
        Account testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                               FROM Account where Name ='Test Account'];
        //System.debug('test account: ' + testAccount);
        Dealer_Location__c DealerLoc = [ SELECT ID, Name,Country__c
                                        FROM Dealer_Location__c ];  
        //System.debug('test DealerLoc: ' + DealerLoc);
        Test.startTest();
        validate(testAccount.Id, DealerLoc.Id,OriginApplicationName, 200);
        Test.stopTest();
    }
    @isTest
    static void testInvalidAccIdRequest() {
        Dealer_Location__c DealerLoc = [ SELECT ID, Name,Country__c
                                        FROM Dealer_Location__c ];  
        Test.startTest();
        validate('4275824', DealerLoc.Id,OriginApplicationName, 400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidDealerLocationIdRequest() { 
        Account testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                               FROM Account];
        Test.startTest();
        validate(testAccount.Id,'75483',OriginApplicationName, 400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidCountryRequest() { 
        Account testAccount = [ SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                               FROM Account];
        testAccount.Account_Country__c='US';
        update testAccount;
        Dealer_Location__c DealerLoc = [ SELECT ID, Name,Country__c
                                        FROM Dealer_Location__c ]; 
        Test.startTest();
        validate(testAccount.Id,DealerLoc.Id, OriginApplicationName, 400);
        Test.stopTest();
    }
    @isTest
    static void testNullRequest() { 
        Dealer_Location__c DealerLoc = [ SELECT ID, Name,Country__c
                                        FROM Dealer_Location__c ]; 
        Test.startTest();   
        validate(null,DealerLoc.Id, OriginApplicationName, 400); 
        Test.stopTest();
    }
    
    @isTest
    public static void testExceptionOnQuery() {
        Account testAccount = new Account(Name = 'Test Account');
        Dealer_Location__c dealerLocation = new Dealer_Location__c(Name = 'T112');
        insert testAccount;
        insert dealerLocation;
        
        Test.startTest();
        
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/dealer/accountBalance'+testAccount.Id;
        RestContext.request.addParameter('accountId', testAccount.Id);
        RestContext.request.addParameter('dealerLocationId', dealerLocation.Id);
        RestContext.request.addParameter('originApplicationName', 'ERP');
        RestContext.request.httpMethod = 'GET';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.response = new RestResponse();
         try {
            API_POS_Credit_Dealer_AccountBalance.run();
            
        } catch (Exception e) {
            System.debug('Expected exception: ' + e.getMessage());
            System.assertEquals(400, RestContext.response.statusCode);
           }
        Test.stopTest();
        
    }
    
}