/**
 * Created by dvieser on 10/2/18.
 */

@IsTest
private class GC_MakePaymentControllerTest {
    static String CONTRACT_NUMBER = '123-456-789';

    @testSetup
    static void setupTestData() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        CP_TestData.addCountrySettingsForTests();
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();

        GP_Properties__c endpoint = new GP_Properties__c();
        endpoint.Name = 'GP_OpenItemsEISIIBURL';
        endpoint.Long_Value__c = 'DWH/PRE/getebsopenbillables';
        insert endpoint;
        
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '9545772544'
        );
        insert contact;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US'
        );
        insert user; 
        
    }
    
    @IsTest
    static void testGetContract() {
        Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        Test.startTest();
        System.assertEquals(contract.Id, GC_MakePaymentController.getContract(contract.Id).Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetOpenItemsHistory() {
        Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        Test.startTest();
        System.assertNotEquals(null, GC_MakePaymentController.getOpenItemsHistory(contract.Id));
        Test.stopTest();
    }

    static testMethod void testDeletePayment() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;
        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        List<User> userList = [SELECT ID,Portal_Country__c,ProfileId FROM User WHERE Email = 'bob1@example.com' LIMIT 1];
        Contract_c__Share record = new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = userList[0].Id, AccessLevel = 'Edit');
        insert record;
        System.runAs(userList[0]) {
            Test.startTest();
        	GC_Utility.DetailedResponse response = GC_MakePaymentController.deletePayment('123', contract.Id);
            System.assert(response.isSuccess);
        	System.assert(String.isNotEmpty(response.message));
            Test.stopTest();
        }
        
    }

    static testMethod void testIsInteralUser() {
        Test.startTest();
        System.assert(GC_MakePaymentController.isInternalUser());
        Test.stopTest();
    }

    static testMethod void testGetCountrySettings() {
        List<User> userList = [SELECT ID,Portal_Country__c FROM User WHERE Email = 'bob1@example.com'];
        System.runAs(userList[0]) {
            Test.startTest();
        	TA_Country__c result = GC_MakePaymentController.getCountrySettings();
        	System.assert(result != null);
        	Test.stopTest();
        }
    }

    static testMethod void testSetupOpenItems() {
        Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        Contract_c__c contract = GC_TestUtil.createContract(acct);

        Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
        Test.startTest();
        List<GC_MakePaymentController.DecimalOpenItem> response = GC_MakePaymentController.setupOpenItems(contract.Id, true, 'en_US', 'en_US');
        System.assert(response != null);
        Test.stopTest();
    }

    static testMethod void testGetInitialAllDataError() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        Test.startTest();
        try {
            GC_MakePaymentController.openDataWithInitPayDetailsWrapper response = GC_MakePaymentController.getInitialAllData(contract.Id, true, 'en_US', 'en_US');
        } catch(Exception e) {
            System.assertEquals('Script-thrown exception', e.getMessage());
        }
        Test.stopTest();
    }

    public class MockDispatcher implements WebServiceMock {
        public void doInvoke(
            Object stub, Object request, Map<String, Object> response,
            String endpoint, String soapAction, String requestName,
            String responseNS, String responseName, String responseType) 
        {
            System.debug('MockDisptacher: ' + endpoint);
            if(endpoint == 'callout:GISDataPower_FPDMiddleware_WU_getpayhistory' || endpoint == 'callout:GISDataPower_FPDMiddleware_WU_getwalletinfo') {
                new CP_WU_Speedpay_ServiceMock('noError').doInvoke(
                    stub, request, response, 
                    endpoint, soapAction, requestName, 
                    responseNS, responseName, responseType);
            }
            else if(endpoint == 'callout:GISDataPower_FPDMiddleware_OEBS/DWH/PRE/getebsopenbillables') {
                new GP_CustomerLibEbsCustomerserviceMock().doInvoke(
                    stub, request, response, 
                    endpoint, soapAction, requestName, 
                    responseNS, responseName, responseType);
            }
            return;
        }
    } 

    static testMethod void testGetInitialAllDataSuccess() {
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        insert contract;

        Test.setMock(WebServiceMock.class, new MockDispatcher());
        Test.startTest();
        GC_MakePaymentController.LockboxAddress lockBox = new GC_MakePaymentController.LockboxAddress();
        lockBox.addressLine1 = '123 Street';
        lockBox.addressLine2 = 'Apt 321';
        lockBox.city = 'Fargo';
        lockBox.state = 'ND';
        lockBox.postalCode = '56560';
        GC_MakePaymentController.OpenItem openItem = new GC_MakePaymentController.OpenItem();
        openItem.invoiceAmount = 100000;
        openItem.chargeDueDate = Date.today();
        openItem.chargeDescription = 'Bought some items';
        openItem.openItemNumber = 1234567;
        GC_MakePaymentController.OpenItemResponse oiResponse = new GC_MakePaymentController.OpenItemResponse();
        oiResponse.isSuccess = true;
        oiResponse.message = 'message text';
        oiResponse.lastPaymentAmount = 10.50;
        oiResponse.lastPaymentDateReceived = Date.today();
        oiResponse.openItemCount = 1;
        oiResponse.currencyCode = 'USD';
        oiResponse.QuickpayTotal = '10.50';
        oiResponse.quickpayamount = 10.50;

        GC_MakePaymentController.openDataWithInitPayDetailsWrapper response = GC_MakePaymentController.getInitialAllData(contract.Id, true, 'en_US', 'en_US');

        System.assert(response != null);
        System.debug(response);
        Test.stopTest();
    }
}