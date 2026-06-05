@isTest
public class API_POS_AccountSearchHandlerTest {
    
    static final String DEALER_CODEAU = 'D123';
    static final String USER_EMAIL = 'pos_test@cat.com.invalid';
    static final String USER_EMAIL_TWO = 'pos_test2@cat.com.invalid';
    static final String USER_EMAIL_THREE = 'pos_test3@cat.com.invalid';
    
    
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
        Account testCatAccount = new Account(Name='Test Corp Account', RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                                             Source__c = 'TSYS_US', Account_AR_Country__c='US',AccountNumber = '12345678901', Account_Country__c = 'US', CCAN__c='1234730543270071', Account_Classification_TSYS__c = API_POS_Constants.CORPORATE
                                            );
        insert testCatAccount;
        Account testCat16Account = new Account(Name='Test cat 16 Account', RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                                               Source__c = 'TSYS_US', Account_AR_Country__c='US',AccountNumber = '4186981852137202', Account_Country__c = 'US', CCAN__c='1234730543270072', Account_Classification_TSYS__c = API_POS_Constants.CORPORATE
                                              );
        insert testCat16Account;
        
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
        Contact testContact2 = new Contact(
            Firstname='Test2',
            LastName = 'Contact2',
            AccountId = testCatAccount.Id,
            Email = USER_EMAIL_TWO
        );
        insert testContact2;
        Contact testContact3 = new Contact(
            Firstname='Test3',
            LastName = 'Contact3',
            AccountId = testCat16Account.Id,
            Email = USER_EMAIL_THREE
        );
        insert testContact3;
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
        
        Dealer_Location__c TEST_DEALERUS = new Dealer_Location__c(
            Name = DEALER_CODEAU,
            Dealer_Name__c = 'Test DealerUS',
            Dealer_Location_Name__c = 'Test Dealer LocUS',
            Dealer_Code__c = DEALER_CODEAU,
            Country__c = 'US',
            API_User_Credentials__c = 'CAT_Credit_Mgmt_D123_cc_client'
        );
        insert TEST_DEALERUS;
        Dealer_Location__c TEST_DEALERUSA = new Dealer_Location__c(
            Name = DEALER_CODEAU,
            Dealer_Name__c = 'Test DealerUSA',
            Dealer_Location_Name__c = 'Test Dealer LocUSA',
            Dealer_Code__c = 'D1234',
            Country__c = 'USA',
            API_User_Credentials__c = 'CAT_Credit_Mgmt_D1234_cc_client'
        );
        insert TEST_DEALERUSA;
        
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
    
    static RestRequest validateDealer(String serializedRequest,String catConsumerKey, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/dealer/accounts/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        /*    RestContext.response = new RestResponse();
                API_POS_Card_Dealer_AccountSearch.run();
                System.debug('Response card dealer acc search: ' + RestContext.response.responseBody.toString());
               System.assertEquals(expectedStatusCode, RestContext.response.statusCode);*/
        return RestContext.request;
    }
    
    //Happy Response where we get 200 without any issue for card Dealer method
    @isTest
    static void testHappyResponseCardDealer() {
        try{	
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            System.debug('testIndividualAccount '+testIndividualAccount);
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            System.debug('testCorporateAccount '+testCorporateAccount);
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            System.debug('testDealer '+testDealer);
            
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
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response'); // Succeeds
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.isTrue(accounts.size() > 0, 'Expected accounts data');
                Test.stopTest();
            }
        }catch(exception e){
            System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
        }
        
    }
    //Last four digit of Account number are invalid Scenario code coverage
    @isTest
    static void testInvalidAccountLast4DealerResponse() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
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
        RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
        System.runAs(usr){
            Test.startTest();
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response'); 
            Test.stopTest();
        }
        
    }
    //account is empty as in request we send invalid account number
    @isTest
    static void testInvalidAccountNumber() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountNumber ='1112123412341234'; // testIndividualAccount.AccountNumber;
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
        RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
        System.runAs(usr){
            Test.startTest();
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response');
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response'); 
            Test.stopTest();
        }
        
    }
    //classification is corporate and last 4 digits not matched, will receive empty reponse
    @isTest
    static void testAccountClassificationCorporate() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
        testIndividualAccount.Account_Classification_TSYS__c='Corporate';   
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
        RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
        System.runAs(usr){
            update testIndividualAccount;
            Test.startTest();
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response'); 
            Test.stopTest();
        }
        
    }
    
    //Country is not a valid and Deal location recrod fetch will be blank and covers the scenario when the deal_location is empty.
    @isTest
    static void testInvalidAccountCountry() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c Where Dealer_Code__c='D123' LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountLast4 = '1112';
        TEST_DEALER_REQUEST.accountCountry ='USA';
        TEST_DEALER_REQUEST.postalZipCode = '95244';
        TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
        TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
        TEST_DEALER_REQUEST.firstName = 'Test1';
        TEST_DEALER_REQUEST.lastName ='Contact1';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        String catConsumerKey =testDealer.API_User_Credentials__c;
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
        System.runAs(usr){
            Test.startTest();
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            String actualDescription = (String) responseData.get('description');
            Assert.isNotNull(actualDescription, 'The description field should not be null.');
            Test.stopTest();
        }
    }
    
    //Country mismatch(invalid country passed) and we get null while fetching country related infor from metadata record scenario 
    @isTest
    static void testInvalidAccountCountryCodeUSA() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c Where Dealer_Code__c='D1234' LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountLast4 = '1112';
        TEST_DEALER_REQUEST.accountCountry ='USA';
        TEST_DEALER_REQUEST.postalZipCode = '95244';
        TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
        TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
        TEST_DEALER_REQUEST.firstName = 'Test1';
        TEST_DEALER_REQUEST.lastName ='Contact1';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        String catConsumerKey =testDealer.API_User_Credentials__c;
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
        System.runAs(usr){
            Test.startTest();
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            String actualDescription = (String) responseData.get('description');
            Assert.isNotNull(actualDescription, 'The description field should not be null.'); 
            Test.stopTest();
        }
        
    }
    //Invalid account number in handle method returns 400 response as account is empty
    @isTest
    static void testInvalidAccountNumberError() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
        Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c Where Dealer_Code__c='D123' LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountLast4 = '1112';
        TEST_DEALER_REQUEST.postalZipCode = '95244';
        TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
        TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
        TEST_DEALER_REQUEST.firstName = 'Test1';
        TEST_DEALER_REQUEST.lastName ='Contact1';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        String catConsumerKey =testDealer.API_User_Credentials__c;
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
        System.runAs(usr){
            Test.startTest();
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            API_POS_AccountSearchHandler.handle(req, res);
            Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            String actualDescription = (String) responseData.get('description');
            Assert.isNotNull(actualDescription, 'The description field should not be null.');   
            Test.stopTest();
        }
    }
    //Account number length lessthan 16 digits cover scenario:
    @isTest
    static void testInvalidAccountNumberLengthDealerResponse() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Test.startTest();
        System.runAs(usr){
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            testIndividualAccount.AccountNumber='2345654321';
            update testIndividualAccount;
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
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
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response'); 
            
        }
        Test.stopTest();
        
    }
    
    //account number is blank and code enters into else block where last 4 digits is length=4 are checked 
    @isTest
    static void testInvalidAccountNumberisBlankResponse() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Test.startTest();
        System.runAs(usr){
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            testIndividualAccount.AccountNumber='2345654321';
            update testIndividualAccount;
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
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
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
      	    RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response'); 
        }
        Test.stopTest();
        
    }
    
    //account number is blank and code enters into else block where last 4 digits is length=3 are checked 
    @isTest
    static void testInvalidAccountNumberisBlanklast4difflengthResponse() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Test.startTest();
        System.runAs(usr){
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            testIndividualAccount.AccountNumber='2345654321';
            update testIndividualAccount;
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '431';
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
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response'); 
        }
        Test.stopTest();
        
    }
    
    ///individualAccountName length <3 , when accountname passed with <3 character, 400 reponse scenario
    @isTest
    static void testCarddealeraccountlengthTwoChar() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Test.startTest();
        System.runAs(usr){
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            testIndividualAccount.AccountNumber='2345654321';
            update testIndividualAccount;
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '4321';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = 'In';
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            String actualDescription = (String) responseData.get('description');
            Assert.isNotNull(actualDescription, 'The description field should not be null.');      
        }
        Test.stopTest();
        
    }
    
    ///corporateAccountName length <3, when searched with coroporated name <3 char, 400 reponse passed.
    @isTest
    static void testCarddealercrpaccountnamelengthtwo() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Test.startTest();
        System.runAs(usr){
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            testIndividualAccount.AccountNumber='2345654321';
            update testIndividualAccount;
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '4321';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName ='cp'; //testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name; 
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            String actualDescription = (String) responseData.get('description');
            Assert.isNotNull(actualDescription, 'The description field should not be null.');
        }
        Test.stopTest();
        
    }
    
    //Account Number is not 16 digits Scenario coverge, we get 200 response with empty array as response body
    @isTest
    static void testInvalidAccountNumberDealerRespons1e() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Test.startTest();
        System.runAs(usr){
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            testIndividualAccount.AccountNumber='2345654321111012';
            update testIndividualAccount;
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber, Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testCorporateAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '111';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = 'YOU';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            RestResponse res = new RestResponse();
            API_POS_AccountSearchHandler.handleDealerRequest(req, res);
            Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
            String responseBodyString=res.responseBody.toString();
            Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
            List<Object> accounts = (List<Object>) responseData.get('accounts');
            Assert.areEqual(0, accounts.size(), 'Expected Empty array response');
        }
        Test.stopTest();
    }
    
    //credit api Dealer scenario with empty account both for handle and handleDealerRequest scenario- 1st scenario for handle method
    @isTest
    static void testCreditDealerWithEmptyAccount() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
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
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handle(req, res);
                Assert.areEqual(400, res.statusCode, 'Expected 400 response in handle method');
                String responseBodyStringOne=res.responseBody.toString();
                Map<String, Object> responseDataOne = (Map<String, Object>) JSON.deserializeUntyped(responseBodyStringOne);
                String actualDescriptionOne = (String) responseDataOne.get('description');
                Assert.isNotNull(actualDescriptionOne, 'The description field should not be null.'); 
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response in handleDealerRequest Method'); // Succeeds
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.areEqual(0, accounts.size(), 'Expected Empty array response');
                Test.stopTest();
            }
        }catch(exception e){
          System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
         }
     }
    //Handle method with contact as empty scenario as email with contact not found - 2nd scenario for handle method
    @isTest
    static void testHandleMethodWithEmptyContact() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='12345678901' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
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
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handle(req, res);
                Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                String actualDescription = (String) responseData.get('description');
                Assert.isNotNull(actualDescription, 'The description field should not be null.');
                Test.stopTest();
            }
            
        }catch(exception e){
             System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
        }
        
    }
    //Happy Path for Handle Method Code coverage scenario - 3rd scenario for handle method
    @isTest
    static void testHappyResponseHandleMethod() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='12345678901' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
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
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handle(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
                String responseBodyString = res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                Assert.areEqual(testIndividualAccount.Id, responseData.get('accountId'), 'Expected account details'); 
                Test.stopTest();
            }
        }catch(exception e){
           System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
           }
        
    }
    //HAndle Method with country mismatch, account country and request country mismatch scenario.-4th scenario for handle method
    @isTest
    static void testHandleMethodWithCountryMisMatch() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='12345678901' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '0512';
            TEST_DEALER_REQUEST.accountCountry ='MX';
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test1';
            TEST_DEALER_REQUEST.lastName ='Contact1';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handle(req, res);
                Assert.areEqual(400, res.statusCode, 'Expected 400 response');//as mismatch countyr we get 400 response code with error messsage 
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                String actualDescription = (String) responseData.get('description');
                Assert.isNotNull(actualDescription, 'The description field should not be null.');
                Test.stopTest();
            }
        }catch(exception e){
             System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());

        }
        
    }
    //Happy Response Path for creditDealerResponse Method with 200 reponse code
    @isTest
    static void testHappyPathForCreditDealerMethod() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='4186981852137202' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '7202';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test3';
            TEST_DEALER_REQUEST.lastName ='Contact3';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.isTrue(accounts.size() > 0, 'Expected accounts data');
                Test.stopTest();
            }
        }catch(exception e){
            System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
          }
        
    }
    //Scenario to cover if account number length is not 16 digits for HandleCreditDealRequest Method 
    @isTest
    static void testHandleCreditDealerAccountNot16Digit() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='12345678901' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '7202';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test2';
            TEST_DEALER_REQUEST.lastName ='Contact2';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response');
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.areEqual(0, accounts.size(), 'Expected Empty array in response'); 
                Test.stopTest();
            }
        }catch(exception e){
              System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
        }
        
    }
    
    //Last 4 digits mismatch with account number's last 4 digits cover scenario in HandleCreditDealResponse Method
    @isTest
    static void testHandleCreditDealerAccountLast4MismatchDigits() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='4186981852137202' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '1234';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test3';
            TEST_DEALER_REQUEST.lastName ='Contact3';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.areEqual(0, accounts.size(), 'Expected Empty array in response'); 
                Test.stopTest();
            }
        }catch(exception e){
             System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
        }
        
    }
    //In Request when Account number is blank and length of last 4 digits is not equal to 4 cover scenario in handleCreditDealerRequest method
    @isTest
    static void testHandleCreditLast4DiffLenWithBlankAccNum() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='4186981852137202' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '12345';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test3';
            TEST_DEALER_REQUEST.lastName ='Contact3';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response'); 
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.areEqual(0, accounts.size(), 'Expected Empty array response as last 4 digits length mismatch');
                Test.stopTest();
            }
        }catch(exception e){
            System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
             }
    }
    //In Request when we get Account number as blank and account name with length lessthan 3 Scenario in HandleCreditDealerRequest Method.
    @isTest
    static void testHandleCreditAccNameWithThreeCharLess() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='4186981852137202' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountName = 'Te'; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '7202';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test3';
            TEST_DEALER_REQUEST.lastName ='Contact3';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(400, res.statusCode, 'Expected 400 response'); 
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                String actualDescription = (String) responseData.get('description');
                Assert.isNotNull(actualDescription, 'The description field should not be null.');
                Test.stopTest();
            }
        }catch(exception e){
                        System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());

        }
        
    }
    //Happy Path: In Request if AccountNumber is blank, Last 4 digits, Account name based data search and provide response with proper matching data scenario in handleCreditDealerRequest Method
    //AccNum=null &&Last4equal& name.length>3
    @isTest
    static void testHandleCreditDealerAccountNumBlankProperlLast4digitsName() {
        try{
            User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'PCC_API_only_User_Permission' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = usr.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
            Account testIndividualAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,AccountNumber,Account_Country__c FROM Account WHERE AccountNumber='4186981852137202' LIMIT 1];
            Account testCorporateAccount = [SELECT Id,Name,Account_Classification_TSYS__c,Account_AR_Country__c,Account_Country__c FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE LIMIT 1];
            Dealer_Location__c testDealer = [SELECT ID,Name,API_User_Credentials__c,Dealer_Code__c FROM Dealer_Location__c LIMIT 1];
            API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
            TEST_DEALER_REQUEST.accountNumber = ''; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountName = 'Test'; //testIndividualAccount.AccountNumber;
            TEST_DEALER_REQUEST.accountLast4 = '7202';
            TEST_DEALER_REQUEST.accountCountry =testIndividualAccount.Account_AR_Country__c;
            TEST_DEALER_REQUEST.postalZipCode = '95244';
            TEST_DEALER_REQUEST.corporateAccountName = testCorporateAccount.Name;
            TEST_DEALER_REQUEST.individualAccountName = testIndividualAccount.Name;
            TEST_DEALER_REQUEST.firstName = 'Test3';
            TEST_DEALER_REQUEST.lastName ='Contact3';
            TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
            TEST_DEALER_REQUEST.originApplicationName = 'ERP';
            TEST_DEALER_REQUEST.userEmail=USER_EMAIL_TWO;
            String catConsumerKey =testDealer.API_User_Credentials__c;
            String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
            RestRequest req = validateDealer(serializedRequest,catConsumerKey,200);
            req.requestURI='/catCredits/dealer/accounts/search';
            System.runAs(usr){
                Test.startTest();
                RestResponse res = new RestResponse();
                API_POS_AccountSearchHandler.handleDealerRequest(req, res);
                Assert.areEqual(200, res.statusCode, 'Expected 200 response'); // Succeeds
                String responseBodyString=res.responseBody.toString();
                Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(responseBodyString);
                List<Object> accounts = (List<Object>) responseData.get('accounts');
                Assert.isTrue(accounts.size() > 0, 'Expected accounts data');
                Test.stopTest();
            }
        }catch(exception e){
          System.debug('***Message: ' + e.getMessage() + '\n***Cause: ' + e.getCause() + '\n****Line number: ' + e.getLineNumber() + '\n****Stack trace: ' + e.getStackTraceString());
        }
    }
}