@isTest
private class TSYS_CreditApp_Webservice_UT {

    static TSYS_CreditApp_WebService.TSYSCreditApp testCall;
    static TSYS_CreditApp_WebService.Response_Status status;
    static TSYS_CreditApp_WebService.TSYSApplicant applicant;
    static TSYS_CreditApp_WebService.USERInfo userInfo;
    static TSYS_CreditApp_WebService.USERFive userFive;
    static TSYS_CreditApp_WebService.userOne userOne;

    static void setupTestData() {
        // Insert test data required for the test methods
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User user = new User(
            Alias = 'standt',
            Email = 'tester.McTester@test.org',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            Country__c = 'US',
            FPD_Office__c = 'NABC',
            Business_Division__c = 'Collections',
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'tester.McTester@test.org',
            TSYS_Agent_Number__c = '1234'
        );
        insert user;

        RecordType dealerType = [SELECT Id FROM RecordType WHERE Name = 'Unison Dealer Account Type'];
        Account testDealer = new Account(
            Name = 'test account',
            RecordTypeId = dealerType.Id,
            Source__c = 'US_CFSC_OU',
            Dealer_Code_del__c = 'B150',
            CFCA_Credit_Analyst__c = user.Id
        );
        insert testDealer;
    }

    static TSYS_CreditApp_WebService.TSYSCreditApp initializeTestCall(String customerName, String appId, String branchCode, Decimal decisionAmount, Decimal amountRequested, String action) {
        TSYS_CreditApp_WebService.TSYSCreditApp testCall = new TSYS_CreditApp_WebService.TSYSCreditApp();
        testCall.customerName = customerName;
        testCall.appID = appId;
        testCall.branchCode = branchCode;
        testCall.requestDate = System.today();
        testCall.currencyCode = 'USD';
        testCall.decisionDate = System.today();
        testCall.creditDecision = 'Approved';
        testCall.decisionAmount = decisionAmount;
        testCall.amountRequested = amountRequested;
        testCall.accountNumber = 'TSYSNUMBER';
        testCall.prospect = 'test prospect name';
        testCall.action = action;
        return testCall;
    }

    static void initializeUserInfo(String userFiveValue, String userOneValue) {
        userFive = new TSYS_CreditApp_WebService.USERFive();
        userFive.code = 'FIVE_CODE';
        userFive.value = userFiveValue;

        userOne = new TSYS_CreditApp_WebService.userOne();
        userOne.code = 'ONE_CODE';
        userOne.value = userOneValue;

        userInfo = new TSYS_CreditApp_WebService.USERInfo();
        userInfo.userFive = userFive;
        userInfo.userOne = userOne;
    }

    @isTest
    static void testAppSenario_1() {
        setupTestData();

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
             oca.Application_Id__c = '12345';
        update oca;
       User u1 =[Select Id From User where Email ='tester.McTester@test.org'];
        initializeUserInfo('PAPER', 'Y');
        testCall = initializeTestCall('test prospect name 1', '12345', '00B150', 10000, 20000, 'create');
        
        // Initialize TSYSApplicant data
        applicant = new TSYS_CreditApp_WebService.TSYSApplicant();
        applicant.acctNbr = '213213123';
        applicant.dateExpires = '10/02';
        testCall.applicant = applicant;
       System.runAs( u1 ){
        Test.startTest();
        status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
        testCall.action = 'update';
        testCall.userInfo = userInfo;
        status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
        Test.stopTest();

        Credit_App__c newApp = [SELECT Credit_App_Number__c, Amount_Requested__c, Prospect__c 
                                FROM Credit_App__c 
                                WHERE Credit_App_Number__c = :testCall.appID];
        System.assertNotEquals(null, newApp);
        System.assertEquals(20000, newApp.Amount_Requested__c);
        System.assertEquals('test prospect name', newApp.Prospect__c);
    }
    }
    @isTest
    static void testAppSenario_2() {
        setupTestData();
      Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Application_Id__c = '12346';
        update oca;
        initializeUserInfo('OCA', 'Y');
        testCall = initializeTestCall('test prospect name 2', '12346', '00B150', 10000, 20000, 'create');
		testCall.howRcvd = 'Mainframe';
        
        Test.startTest();
            status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);        
            testCall.action = 'update';
            testCall.userInfo = userInfo;
            status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);		
        Test.stopTest();
    }

    @isTest
    static void testAppSenario_3() {
        setupTestData();
        testCall = initializeTestCall('test prospect name 5', '12349', '0P280', 10000, null, 'create');

        Test.startTest();
            status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
            testCall.action = 'update';
            testCall.userInfo = userInfo;
            status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
        Test.stopTest();
    }

    @isTest
    static void testAppSenario_4() {
        setupTestData();
        testCall = initializeTestCall('test prospect name 6', '12350', '00N', 10000, null, 'create');

        Test.startTest();
            status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
            testCall.action = 'update';
            testCall.decisionBy = '';
            testCall.creditDecision = 'Approved';
            status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
        Test.stopTest();
    }

    @isTest
    static void testDealerError() {
        setupTestData();
        testCall = initializeTestCall('test prospect name5', '123459', '00B160', 10000, 20000, 'create');

        Test.startTest();
        status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
        Test.stopTest();

        System.assertEquals('SfdcDealer', status.Response_Code);
    }

    @isTest
    static void testCreditInsertError() {
        setupTestData();
        testCall = initializeTestCall('test prospect name', null, '00B150', 10000, 20000, 'create');

        Test.startTest();
        status = TSYS_CreditApp_WebService.TSYS_CreditAppCall(testCall);
        Test.stopTest();

        System.assertEquals('SfdcAppIns', status.Response_Code);
    }
}