@isTest
public class API_POS_Card_AccountBalanceHandlerTest {
    @TestSetup
    static void setup() {
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAcctInfoByCardURL', Long_Value__c = 'getauthorizationsbycard'));
        insert gpProperties;
        POS_Transactions__c tran1 = new POS_Transactions__c(
            Dealer_Code__c = 'DL124'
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
            Start_Date__c = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgram;
        //US-79794 -Starts creted new Account and user record as this test class needs to run with business user
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Integration User'][0].Id;
        User usercheck = new User(
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'es_MX',
            LanguageLocaleKey = 'es_MX',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'MX',
            Portal_Locale__c = 'es_MX',
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        //US-79794 Ends
        Account testCorpAccount = new Account(Name='Test Corp Account',RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                              Source__c = 'TSYS_US', AccountNumber = '1234567890', Account_Country__c = 'US', Account_AR_Country__c = 'US', CCAN__c='1234730543270076',
                                              Account_Classification_TSYS__c = API_POS_Constants.CORPORATE);
        insert testCorpAccount;
        
        Account testSubAccount = new Account(Name='Test Sub Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                             Source__c = 'TSYS_US', AccountNumber = '0123456789', Account_Country__c = 'US', CCAN__c='1234730543270075', Account_Classification_TSYS__c = API_POS_Constants.SUB_ACCOUNT, ParentId = testCorpAccount.Id
                                            );
        insert testSubAccount;
        
        Account testIndividualAccount = new Account(Name='Test Individual Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                                    Source__c = 'TSYS_US', AccountNumber = '9876543210', Account_Country__c = 'US', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL, ParentId = testSubAccount.Id
                                                   );
        insert testIndividualAccount;
        Account testIndividualAccount1 = new Account(Name='Test Individual Account1', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                                     Source__c = 'TSYS_US', AccountNumber = '9876543210', Account_Country__c = 'US', Account_AR_Country__c ='US', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL, ParentId = testSubAccount.Id
                                                    );
        insert testIndividualAccount1;
        Account testIndividualAccount2 = new Account(Name='Test Individual Account2', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                                     Source__c = 'TSYS_MX', AccountNumber = '9876543210', Account_Country__c = 'MX', Account_AR_Country__c ='MX', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
                                                    );
        insert testIndividualAccount2;
        
        
        POS_Transaction_Details__c posTransaction1 = new POS_Transaction_Details__c(
            Batch_Status__c=API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c,
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQ',
            Dealer_Code__c = 'DL124',
            POS_Transaction_Number__c = tran1.Id,
            Transacting_Account_Number__c ='8401010303050512',
            Transaction_Date__c=DateTime.newInstance(2024, 01, 9, 1, 1, 1), //Added time for US 59221
            Transacting_Account_Name__c='Test Account',
            Approval_Code__c ='12345',
            Account__c = testIndividualAccount.Id,
            Sub_Account_Name__c='sub test123',
            Sub_Account_Number__c='12345',
            Financing_Offer__c=testMerchandiseProgram.ID
            
        );
        insert posTransaction1;
        
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='DL124',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='US',
            Dealer_Code__c='DL124',
            Dealer_Name__c = 'DL124',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c ='CAT_Credit_Mgmt_DL124_cc_client'
        );
        insert location1;
        Dealer_Location__c location2 = new Dealer_Location__c(
            Name='DL1245',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='',
            Dealer_Code__c='DL124',
            Dealer_Name__c = 'DL124',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c ='CAT_Credit_Mgmt_DL124_cc_client'
        );
        insert location2;
        
        Dealer_Location__c location3 = new Dealer_Location__c(
            Name='MX1245',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            
            Postal_Code__c='14567',
            Country__c='MX',
            Dealer_Code__c='DL124',
            Dealer_Name__c = 'DL124',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c ='CAT_Credit_Mgmt_DL124_cc_client'
        );
        insert location3;
    }
    // Helper method used in each test case
    static void validateDealer(String dealerLocationId,String accountId,
                               String accountCountry,String originApplicationName,
                               String catConsumerKey,Decimal expectedStatusCode){
                                   RestContext.request = new RestRequest();
                                   RestContext.request.requestURI = '/catCard/dealer/accounts/' + accountId;
                                   //RestContext.request.addParameter('accountId', accountId);
                                   RestContext.request.addParameter('accountCountry', accountCountry);
                                   RestContext.request.addParameter('dealerLocationId', dealerLocationId);
                                   RestContext.request.addParameter('originApplicationName', originApplicationName);
                                   RestContext.request.httpMethod = 'GET';
                                   RestContext.request.addHeader('Content-Type', 'application/json');
                                   RestContext.request.addHeader('x-cat-consumer-key',catConsumerKey);
                                   RestContext.response = new RestResponse();
                                   API_POS_Card_Dealer_AccountBalance.run();
                                   System.debug('Response: ' + RestContext.response.responseBody.toString());
                                   Assert.areEqual(Integer.valueof(expectedStatusCode), RestContext.response.statusCode); //US-79794 updated to Use OOB Assert Class
                               }
    
    @isTest
    static void testHappyResponse() {
        try{
            // US-79794 Starts - Fetched user to run as ans asssigned required PSet.
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            //US-79794 Ends
            Account testAccount=[SELECT Id, AccountNumber, Account_AR_Country__c, SOURCE__c, Name, Account_Country__c FROM Account
                                 where Name='Test Individual Account2' ];
            System.debug('ttest account '+testAccount);
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                                     FROM Dealer_Location__c WHERE Country__c='MX' LIMIT 1]; //US-79794- Fetch Deal location with Empty country code
            
            
            Map<String, Object> paramMap = new Map<String, Object>{
                'accountNumber' => testAccount.AccountNumber,
                    'accountCountry' => testAccount.SOURCE__c.right(2),
                    'scheme' => '',
                    'panEncryption' => ''
                    };
                        
                        String dealerLocationId = testDealerLocation.Id;
            String accountId=testAccount.Id;
            //String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountCountry = testAccount.SOURCE__c.right(2);
            String originApplicationName = 'ERP';
            Decimal expectedStatusCode = 200; 
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            
            System.runAs(usr){ //US-79794 Running with user mode
                Test.startTest();
                DynamicMock mock = new DynamicMock();
                Test.setMock(HttpCalloutMock.class, mock);
                validateDealer(dealerLocationId,accountId,accountCountry,
                               originApplicationName,catConsumerKey,expectedStatusCode);
                
                GC_CA_AccountBalanceHandler.AccountBalanceResponse accountBalanceResponse = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
                System.debug('accountBalanceResponse >>' + accountBalanceResponse);
                
                Test.stopTest();
            }
        }catch (exception e) {
            System.debug('[#] caught exception Test: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    
    
    @isTest
    static void testMisMatchCountry() {
        try{
            // US-79794 Starts - Fetched user to run as ans asssigned required PSet.
            User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            
            Account testAccount=[SELECT Id, Name,Account_Country__c FROM Account
                                 where Name='Test Individual Account1' ];
            System.debug('ttest account '+testAccount);
            List<Dealer_Location__c> testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                                           FROM Dealer_Location__c WHERE Country__c ='MX' LIMIT 1];// US1 country no available, getting exception here, so added valid country code.
            System.debug('testDealerLocation '+testDealerLocation[0]);
            
            System.runAs(usr){ 
                //US-79794 Running with user mode
                String dealerLocationId = testDealerLocation[0].Id;
                String accountId=testAccount.Id;
                String accountCountry =testAccount.Account_Country__c;
                String originApplicationName = 'ERP';
                Decimal expectedStatusCode = 400;
                String catConsumerKey = testDealerLocation[0].API_User_Credentials__c;
                Test.startTest();
                validateDealer(dealerLocationId, accountId,accountCountry, originApplicationName,
                               catConsumerKey, expectedStatusCode);
                Test.stopTest();
                
            }
        }catch (exception e) {
            System.debug('[#] caught exception Test: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
        
    }
    
    @isTest
    static void testMisMatchCountry1() {
        try{
            // US-79794 Starts - Fetched user to run as ans asssigned required PSet.
            User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            System.runAs(usr){ 
                //US-79794 Running with user mode
                Account testAccount=[SELECT Id, Name,Account_Country__c FROM Account
                                     where Name='Test Individual Account1' ];
                System.debug('ttest account '+testAccount);
                Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                                         FROM Dealer_Location__c WHERE Name='DL1245' AND Country__c ='' LIMIT 1]; 
                System.debug('testDealerLocation '+testDealerLocation);
                
                String dealerLocationId = testDealerLocation.Id;
                String accountId=testAccount.Id;
                //String languageCode = TEST_COUNTRY.TA_Locale__c;
                String accountCountry =testAccount.Account_Country__c;
                String originApplicationName = 'ERP';
                Decimal expectedStatusCode = 400; 
                String catConsumerKey = testDealerLocation.API_User_Credentials__c;
                
                Test.startTest();
                
                validateDealer(dealerLocationId, accountId,accountCountry, originApplicationName,
                               catConsumerKey, expectedStatusCode);
                
                Test.stopTest();
            }
        }catch (exception e) {
            System.debug('[#] caught exception Test: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
        }
    }
    
    @isTest
    static void testEmptyAccountList() {
        //try{
        // US-79794 Starts - Fetched user to run as ans asssigned required PSet.
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        System.runAs(usr){ 
            //US-79794 Running with user mode
            
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                                     FROM Dealer_Location__c 
                                                     LIMIT 1];
            Account testAccount = [
                SELECT Id, AccountNumber,Account_Country__c
                FROM Account
                LIMIT 1];
            String dealerLocationId = testDealerLocation.Id;
            
            //String dealerLocationId = testDealerLocation.Id;
            //String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountId=testAccount.Id;
            String accountCountry = 'MX';
            String originApplicationName = 'ERP';
            Decimal expectedStatusCode = 400;
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(dealerLocationId,'',accountCountry,originApplicationName,catConsumerKey,expectedStatusCode);
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCountryMisMatch() {
         //try{
         // US-79794 Starts - Fetched user to run as ans asssigned required PSet.
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        System.runAs(usr){
            //US-79794 Running with user mode
            
            Dealer_Location__c testDealerLocation = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                                     FROM Dealer_Location__c 
                                                     LIMIT 1];
            Account testAccount = [
                SELECT Id, AccountNumber,Account_Country__c
                FROM Account
                LIMIT 1];
            String dealerLocationId = testDealerLocation.Id;
            
            //String dealerLocationId = testDealerLocation.Id;
            //String languageCode = TEST_COUNTRY.TA_Locale__c;
            String accountId=testAccount.Id;
            String accountCountry = 'MX123';
            String originApplicationName = 'ERP';
            Decimal expectedStatusCode = 400;
            String catConsumerKey = testDealerLocation.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(dealerLocationId,accountId,accountCountry,originApplicationName,catConsumerKey,expectedStatusCode);
            Test.stopTest();
        }
    }

    //This is needed for MX calls with block codes since two calls are made in this scenario
    private class DynamicMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            String jsonData;
            String endpoint = request.getEndpoint();
    
            if(endpoint.contains('GetAccountStatus')){
                jsonData = createMXAccountStatusResponseString();
            } else {
                jsonData = '{"crlim": "5000", "availCredit": "3000"}';
            }
    
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody(jsonData);
            response.setStatusCode(200);
    
            return response;
        }
    }

    private static String createMXAccountStatusResponseString(){
        GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse accStatusResponse = new GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse();
        GC_CA_Web_TSYS_GetAccountStatus.Identifiers identifiers = new GC_CA_Web_TSYS_GetAccountStatus.Identifiers();
        identifiers.customerId = 'cust123';
        identifiers.accountId = '12345';
        identifiers.cardLast4 = '1234';
        identifiers.uniqueId = '12123';
        accStatusResponse.identifiers = identifiers;
 
        GC_CA_Web_TSYS_GetAccountStatus.Status status = new GC_CA_Web_TSYS_GetAccountStatus.Status();
        status.reason = 'LEGAL_STATUS_REASON';
        status.description = 'description123';
        status.code = 'code123';
        List<GC_CA_Web_TSYS_GetAccountStatus.Status> statuses = new List<GC_CA_Web_TSYS_GetAccountStatus.Status>{status};
        accStatusResponse.status = statuses;
 
        return JSON.serialize(accStatusResponse);
    }
}