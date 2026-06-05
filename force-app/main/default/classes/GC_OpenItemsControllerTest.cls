@IsTest
private class GC_OpenItemsControllerTest {

    private static String accountName = 'Account Name';

    @TestSetup
    static void setupTestData() {
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsCPCountrySettings();
        Account account = GC_TestUtil.createCustomerAccount(accountName);
        Contract_c__c contract = GC_TestUtil.createContract(account);
        contract.SOURCE__c = 'US';
        contract.Branch__c = 'AE US XX YY';
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';

        update(contract);
    }

    @IsTest
    static void testGC_OpenItemsController() {

        Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
        Test.startTest();

        Contract_c__c contract = [SELECT Id from Contract_c__c];

        GC_OpenItemsController.OpenItemsDataWrapper openItemsDataWrapper = GC_OpenItemsController.getInitialData(contract.Id, true, 'en', 'en_US');
        System.debug(openItemsDataWrapper);
        System.assertNotEquals(null, openItemsDataWrapper);
        Test.stopTest();
    }
}