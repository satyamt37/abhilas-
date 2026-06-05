/**
 * @author  dbacher, salesforce.com
 * @date    6/25/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 6/25/18      dbacher             Initial Creation
 * 6/26/18      dbacher             adding tests for new language functions (US334/US337)
 */

@isTest
private class GC_SelfRegisterControllerTest {

  /*  static String LOGIN_URL = 'SomeLoginURL';

    @testSetup
    static void setup() {
        GP_Properties__c newProperties = new GP_Properties__c();
        newProperties.name = 'GP_GetCWSUserDataAPI';
        newProperties.long_value__c = 'https://google.com';

        GP_Properties__c newProperties1 = new GP_Properties__c();
        newProperties1.name = 'GP_CreateCWSAPI';
        newProperties1.long_value__c = 'https://google.com';

        insert new List<GP_Properties__c> {newProperties, newProperties1};

        PL_Properties__c prop6 = new PL_Properties__c();
        prop6.name = 'PL_ContentType';
        prop6.longvalue__c = 'application/x-www-form-urlencoded';
        insert prop6;

        insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = LOGIN_URL);

        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addLVLSettingsForTests();
    }

    static testMethod void testGetLoginURL(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS());
        String returnedURL = GC_SelfRegisterController.getLoginURL('fr');
        System.assertEquals(LOGIN_URL, returnedURL);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_businessName() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', null, null, '2019', '05', 'salesforce', 'zh_CN', null,'MCF');

        // this will always fail because one call out will be a failure, but the other needs to be a success
        System.assert(!result.isSuccess, 'Should have an error message: '+result);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_businessName_existingSalesforceUser() {
        String currentUserName = UserInfo.getUserName();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(currentUserName, 'First', 'Last', '1234', '1234', null, null, '2019', '05', 'salesforce', 'zh_CN', null,'MCF');

        System.assert(!result.isSuccess, 'Should have an error message '+result);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_businessName_existingLDAPUser() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.SUCCESS_RESPONSE));
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', null, null, '2019', '05', 'salesforce', 'zh_CN', null,'MCF');

        // this will always fail because one call out will be a failure, but the other needs to be a success
        System.assert(!result.isSuccess, 'Should have an error message: '+result);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_contractNumberGoodContract() {
        Account testAcct = GP_TestData.createTestAccount('Customer_Account_Type');

        Contract_c__c testContract = GP_TestData.createTestPortalContract();
        testContract.Account__c = testAcct.Id;
        testContract.Commencement_Date__c = System.today();
        testContract.Active_Assets__c = 1;
        testContract.SOURCE__c = 'CN_CCFL_OU';
        testContract.Branch_Code__c = 'Fun_Stuff';
        update testContract;

        Asset__c testAsset = GP_TestData.createTestPortalAsset();
        testAsset.Contract_Number__c = testContract.Id;
        update testAsset;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', '001-test-000', '1234', String.valueOf(System.today().year()), String.valueOf(System.today().month()), null, 'zh_CN', null);

        // this will always fail because one call out will be a failure, but the other needs to be a success
        System.assert(!result.isSuccess, 'Should have an error message: '+result);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_contractNumberBadContract() {
        Account testAcct = GP_TestData.createTestAccount('Customer_Account_Type');

        Contract_c__c testContract = GP_TestData.createTestPortalContract();
        testContract.Account__c = testAcct.Id;
        testContract.Commencement_Date__c = System.today();
        testContract.Active_Assets__c = 1;
        testContract.SOURCE__c = 'CN_CCFL_OU';
        testContract.Branch_Code__c = 'SEM-000';
        update testContract;

        Asset__c testAsset = GP_TestData.createTestPortalAsset();
        testAsset.Contract_Number__c = testContract.Id;
        update testAsset;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', '001-test-000', '1234', String.valueOf(System.today().year()), String.valueOf(System.today().month()), null, 'zh_CN', null,'MCF');

        // this will always fail because one call out will be a failure, but the other needs to be a success
        System.assert(!result.isSuccess, 'Should have an error message: '+result);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_contractNumberNoContract() {
        Account testAcct = GP_TestData.createTestAccount('Customer_Account_Type');

        Contract_c__c testContract = GP_TestData.createTestPortalContract();
        testContract.Account__c = testAcct.Id;
        testContract.Commencement_Date__c = System.today();
        testContract.Active_Assets__c = 1;
        testContract.SOURCE__c = 'CN_CCFL_OU';
        testContract.Branch_Code__c = 'Fun_Stuff';
        update testContract;

        Asset__c testAsset = GP_TestData.createTestPortalAsset();
        testAsset.Contract_Number__c = testContract.Id;
        update testAsset;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', '001-test-001', '1234', String.valueOf(System.today().year()), String.valueOf(System.today().month()), null, 'zh_CN', null,'MCF');

        // this will always fail because one call out will be a failure, but the other needs to be a success
        System.assert(!result.isSuccess, 'Should have an error message: '+result);
        Test.stopTest();
    }

   
    static testMethod void testCreateSalesforceUser_businessNameNewAccount() {
        Test.startTest();
                Knowledge_Center_Countries__mdt k = new         Knowledge_Center_Countries__mdt();
                 k.label='CN';
                 k.DeveloperName='CN';
                 k.Permission_Set_Name__c='LightningExperience';
                                //Knowledge_Center_Countries__mdt.values.add(k);

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.createSalesforceUser('first.last@testemail.test', 'First', 'Last', 'last@email.com', 'zh_CN', 'CN',
                                                                                            'Salesforce New Prospect', '', '', null, null, null, null, 'Home', 'MCF', '', '');
        System.assert(result.isSuccess, 'Should NOT have an error message: '+result);
        System.assertEquals(1, [SELECT Id FROM Account].size());

        Test.stopTest();
    }

    static testMethod void testCreateSalesforceUser_businessNameExistingAccount() {
        Account testAcct = GP_TestData.createTestAccount('Customer_Account_Type');

        Test.startTest();
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.createSalesforceUser('first.last@testemail.test', 'First', 'Last', 'last@email.com', 'zh_CN', 'CN',
                                                                                            testAcct.Name, '', '', null, null, null, null, 'Home', 'MCF', '', '');
        System.assert(result.isSuccess, 'Should NOT have an error message: '+result);
        System.assertEquals(2, [SELECT Id FROM Account].size());
        Test.stopTest();
    }

    static testMethod void testSelfRegister_oca1() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.SUCCESS_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(testContact1.email, 'First', 'Last', '1234', '1234', null, null, null, null, 'salesforce', 'zh_CN', false, oca.Name);
        System.assert(!result.isSuccess, '1 - Should have an error message: '+result);
        //System.assertEquals(System.Label.GC_Register_ExistingLogin, result.message);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_oca2() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(testContact2.email, 'First', 'Last', '1234', '1234', null, null, '2019','05', 'salesforce', 'zh_CN', false, oca.Name);
        System.assert(!result.isSuccess, '2 - Should have an error message: '+result);
//        System.assertEquals(Label.GC_Account_Create_Error + ': ERROR', result.message);

        Test.stopTest();
    }

    static testMethod void testSelfRegister_oca3() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.SUCCESS_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(testContact3.email, 'First', 'Last', '1234', '1234', null, null, null, null, 'salesforce', 'zh_CN', false, oca.Name);
        System.assert(!result.isSuccess, '3 - Should have an error message: '+result);
//        System.assertEquals(System.Label.GC_Register_ExistingLogin, result.message);
        Test.stopTest();
    }

    static testMethod void testSelfRegister_oca4() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(testContact4.email, 'First', 'Last', '1234', '1234', '', '', '2019','05', 'salesforce', '','', 'zh_CN', 
                                                                                    true, oca.Name, '', 'test', false, '', 'US (+1)', '1234567890');
        
        System.assert(!result.isSuccess, '4 - Should have an error message: '+result);

        Test.stopTest();
    }

    static testMethod void testSelfRegister_error1() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', '', '', '2019','05', 'salesforce', '','', 'zh_CN', 
                                                                                    true, oca.Name, 'test', '', false,'', 'US (+1)', '1234567890');
        System.assert(!result.isSuccess, 'Should have an error message: '+result);

        Test.stopTest();
    }

    static testMethod void testSelfRegister_error2() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.FAILURE_RESPONSE));
 
        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister('first.last@testemail.test', 'First', 'Last', '1234', '1234', null, null, '2019','05', 'salesforce', '','','zh_CN', 
                                                                                    true, 'OCA-XXXX',  'NEWOCA', 'test', false, 'MCF1', 'US (+1)', '1234567890');
        System.assert(!result.isSuccess, 'Should have an error message: '+result);

        Test.stopTest();
    }

    static testMethod void testCreateSalesforceUser_shareOCA() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        GC_Utility.DetailedResponse result;

        result = GC_SelfRegisterController.createSalesforceUser(testContact1.Email, 'First', 'Last', testContact1.Email, 'zh_CN', 'CN',
                                                                                            'Salesforce New Prospect', '', '', null, null, oca, ocaOwners[0], 'Home', 'NEWOCA', '', '');
        System.assert(result.isSuccess, '1 - Should NOT have an error message: '+result);

        //result = GC_SelfRegisterController.createSalesforceUser(testContact2.Email, 'First', 'Last', testContact2.Email, 'zh_CN', 'CN', 'Salesforce New Prospect', null, null, oca, ocaOwners[1],'','', '', '');
        result = GC_SelfRegisterController.createSalesforceUser(testContact2.Email, 'First', 'Last', testContact2.Email, 'zh_CN', 'CN',
                                                                                            'Salesforce New Prospect', '', '', null, null, oca, ocaOwners[1], '', '', '', '');
        System.assert(result.isSuccess, '2 - Should NOT have an error message: '+result);

        //result = GC_SelfRegisterController.createSalesforceUser(testContact3.Email, 'First', 'Last', testContact3.Email, 'zh_CN', 'CN', 'Salesforce New Prospect', null, null, oca, ocaOwners[2],'',null, '', '');
        result = GC_SelfRegisterController.createSalesforceUser(testContact3.Email, 'First', 'Last', testContact3.Email, 'zh_CN', 'CN',
                                                                                            'Salesforce New Prospect', '', '', null, null, oca, ocaOwners[2], '', null, '', '');
        System.assert(result.isSuccess, '3 - Should NOT have an error message: '+result);

        //result = GC_SelfRegisterController.createSalesforceUser(testContact4.Email, 'First', 'Last', testContact4.Email, 'zh_CN', 'CN', 'Salesforce New Prospect', null, null, oca, ocaOwners[3],'','asd', '', '');
        result = GC_SelfRegisterController.createSalesforceUser(testContact4.Email, 'First', 'Last',  testContact4.Email, 'zh_CN', 'CN',
                                                                                            'Salesforce New Prospect', '', '', null, null, oca, ocaOwners[3], '', 'asd', '', '');
        System.assert(result.isSuccess, '4 - Should NOT have an error message: '+result);

        Test.stopTest();
    }

    static testMethod void testSelfRegisterDealer() {
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.SUCCESS_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(testContact1.email, 'First', 'Last', '1234', '1234', null, null, null, null, 'salesforce', '','','zh_CN', 
                                                                                    false, oca.Name, 'test', '', true, null, 'US (+1)', '1234567890');
        System.assert(!result.isSuccess, '1 - Should have an error message: '+result);
//        System.assertEquals(Label.GC_Account_Create_Error, result.message);

     /*   Test.stopTest();
    }
    
    
        static testMethod void testSelfRegisterDealerSuccess() {
            insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', Long_Value__c = LOGIN_URL);
        Account testAccount = GC_TestUtil.createAccount('OCATestAccount', 'Customer_Account_Type');
        insert testAccount;
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        Contact testContact2 = GC_TestUtil.createContact(testAccount);
        Contact testContact3 = GC_TestUtil.createContact(testAccount);
        Contact testContact4 = GC_TestUtil.createContact(testAccount);

        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = 'In Progress'
        );
        insert oca;
        oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];

        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact2.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact3.Id
        ));
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact4.Id
        ));
        insert ocaOwners;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.DEALER_SUCCESS_RESPONSE));

        GC_Utility.DetailedResponse result = GC_SelfRegisterController.selfRegister(testContact1.email, 'First', 'Last', '1234', '1234', null, null, null, null, 'salesforce', '1234','','zh_CN', 
                                                                                    false, oca.Name, 'test', '', true, null, 'US (+1)', '1234567890');

        Test.stopTest();
    }
     @isTest
    static void testBanner(){
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/selfregisterMCF'; 
        //req.params.put('phoneNumber', '9876543210');
        //req.params.put('claimNumber', '111111');
        req.httpMethod = 'GET';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        RestContext.response = res;
//        String usr1 = GC_SelfRegisterController.getBanner();
        
    }
    
     @isTest
    static void testselfRegisterMCF(){
        Map<String, String> paramMap = new Map<String, String>{
            'email' => 'noemail@cat.com',
            'firstName' => 'Test',
            'lastName' => 'Test',
            'password' => 'Cat@123456',
            'confirmPassword' => 'Cat@123456',
            'contractNum' => '',
            'serialNum' => '',
            'effectiveYear' => '',
            'effectiveMonth' => '',
            'businessName' => 'Business Name',
            'catCardNumber' => '1234',
            'catCardAccName' => '',
            'languageLocale' => 'en_US',
            'isExistingLDAPUser' => 'false',
            'ocaName' => '',
            'regPurpose' => '',
            'cwsId' => '',
            'origin' => 'MCF'
        };
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/selfregisterMCF'; 
        req.params.putAll(paramMap);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        RestContext.response = res;
        try{
            String usr1 = GC_SelfRegisterController.selfRegisterMCF(
                paramMap.get('email'), paramMap.get('firstName'), paramMap.get('lastName'), paramMap.get('password'), paramMap.get('confirmPassword'), paramMap.get('contractNum'),
                paramMap.get('String serialNum'), paramMap.get('effectiveYear'), paramMap.get('effectiveMonth'), paramMap.get('businessName'), paramMap.get('catCardNumber'),
                paramMap.get('catCardAccName'), paramMap.get('languageLocale'), true, paramMap.get('ocaName'), paramMap.get('regPurpose'),
                paramMap.get('cwsId'), false, paramMap.get('mobileCountryCode'), paramMap.get('mobilePhoneNumber')
            ); 
        }catch(Exception e){}
    }
    
         @isTest
    static void testselfRegisterMCFCatCard(){
        Map<String, String> paramMap = new Map<String, String>{
            'email' => 'noemail@cat.com',
            'firstName' => 'Test',
            'lastName' => 'Test',
            'password' => 'Cat@123456',
            'confirmPassword' => 'Cat@123456',
            'contractNum' => '',
            'serialNum' => '',
            'effectiveYear' => '',
            'effectiveMonth' => '',
            'businessName' => 'Business Name',
            'catCardNumber' => '1234',
            'catCardAccName' => '',
            'languageLocale' => 'zh_CN',
            'isExistingLDAPUser' => 'true',
            'ocaName' => '',
            'regPurpose' => '',
            'cwsId' => '',
            'origin' => 'MCF'
        };
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/selfregisterMCF'; 
        req.params.putAll(paramMap);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        RestContext.response = res;
        try{
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS(GP_MockHttpResponseGeneratorCreateCWS.CATCARD_SUCCESS_RESPONSE));

            String usr1 = GC_SelfRegisterController.selfRegisterMCF(
                paramMap.get('email'), paramMap.get('firstName'), paramMap.get('lastName'), paramMap.get('password'), paramMap.get('confirmPassword'), paramMap.get('contractNum'),
                paramMap.get('String serialNum'), paramMap.get('effectiveYear'), paramMap.get('effectiveMonth'), paramMap.get('businessName'), paramMap.get('catCardNumber'),
                paramMap.get('catCardAccName'), paramMap.get('languageLocale'), true, paramMap.get('ocaName'), paramMap.get('regPurpose'),
                paramMap.get('cwsId'), false, paramMap.get('mobileCountryCode'), paramMap.get('mobilePhoneNumber')
            ); 
            Test.stopTest();
        }catch(Exception e){}
    }*/
        
     
}