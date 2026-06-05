@isTest
public class GC_StatementOfAccountControllerTest {
    private final static String base64pfd = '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cGUgL1BhZ2UNCi9QYXJlbnQgMyAwIFINCi9SZXNvdXJjZXMgNCAwIFINCi9Db250ZW50cyAxMiAwIFINCi9Bbm5vdHMgWw0KMTQgMCBSDQoxNSAwIFINCl0NCi9NZWRpYUJveFsgMCAwIDU5NS4zNSA4NDEuOTUgXQ0KL0Nyb3BCb3hbIDAgMCA1OTUuMzUgODQxLjk1IF0NCi9Sb3RhdGUgMA0KPj4NCmVuZG9iag0KMTYgMCBvYmoNClsgMTEgMCBSIC9YWVogMjcuMzUgNTg0LjcyIG51bGwgXQ0KZW5kb2JqDQoxNyAwIG9iag0KWyAxMSAwIFIgL1hZWiAyNy4zNSA1ODQuNzIgbnVsbCBdDQplbmRvYmoNCnhyZWYNCjAgMTgNCjAwMDAwMDAwMDAgNjU1MzUgZg0KMDAwMDAwNjQ0MSAwMDAwMCBuDQowMDAwMDA2NDk2IDAwMDAwIG4NCjAwMDAwMDY1NzggMDAwMDAgbg0KMDAwMDAwNjY1NCAwMDAwMCBuDQowMDAwMDA2Nzg0IDAwMDAwIG4NCjAwMDAwMDAwMTAgMDAwMDAgbg0KMDAwMDAwNjk2OCAwMDAwMCBuDQowMDAwMDA3MDc4IDAwMDAwIG4NCjAwMDAwMDU4NTUgMDAwMDAgbg0KMDAwMDAwNDAxNSAwMDAwMCBuDQowMDAwMDA3MTgzIDAwMDAwIG4NCjAwMDAwMDQxNzggMDAwMDAgbg0KMDAwMDAwNjE1MiAwMDAwMCBuDQowMDAwMDA1NTM1IDAwMDAwIG4NCjAwMDAwMDU2OTkgMDAwMDAgbg0KMDAwMDAwNzM3NyAwMDAwMCBuDQowMDAwMDA3NDMwIDAwMDAwIG4NCnRyYWlsZXINCjw8DQovU2l6ZSAxOA0KL1Jvb3QgMSAwIFINCi9JbmZvIDIgMCBSDQovSUQgWzxlZmIyYzVjYzI5YzA0NWU2ZDZhYjMwNDRkMzI5Y2JjND48ZWZiMmM1Y2MyOWMwNDVlNmQ2YWIzMDQ0ZDMyOWNiYzQ+XQ0KPj4NCnN0YXJ0eHJlZg';

    @TestSetup
    static void setupTestData() {
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        //cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'US_CFSC_OU';
        cont.Account__c = acct.Id;
        cont.Country_Code__c = 'US';
        update cont;
    }
    
    static testMethod void testGetContract() {
        List<Contract_c__c> contractList = [Select id, Name from Contract_c__c];
        Contract_c__c contract = new Contract_c__c();
        Test.startTest();
        contract = GC_StatementOfAccountController.getContract(contractList[0].id);
        System.assertNotEquals(null, contract);
        Test.stopTest();
    }
    
    static testMethod void testGenerateStatementOfAccountPDFBlob() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();

        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        system.debug('user is: ' + testCustomer);
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        contract.Country_Code__c='US';
        contract.source__c ='US_CFSC_OU';
        update contract;
        system.debug('contracttt is: ' +contract);
        TA_Country__c country = new TA_Country__c();
        country.Source_DB__c ='US_CFSC_OU';
        country.Country_Code__c = 'US';
        country.Name = 'US';
        insert country;
        insert new GP_Properties__c(name = 'GC_CustomerStatementList', Long_Value__c = '/EBSAPI/PRE/getcustomerstatementletter');
        String response = '{"transactionId":"702-30014386-006","ebsResponse":"SUCCESS","customerStatementPDF":"' + base64pfd +'","status":{"statusCode":"GCS-500000","message":"SUCCESS","severity":"INFO"}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
            GC_Web_GetCustomerStatement.GetCustomerStatementResp statementResponse = new GC_Web_GetCustomerStatement.GetCustomerStatementResp();
            GC_Web_GetCustomerStatement.Status status = new GC_Web_GetCustomerStatement.Status();
            String resultBlob = GC_StatementOfAccountController.getStatementOfAccountPDF(contract.Id);
            System.assertEquals(base64pfd +'==', resultBlob, 'The blob value should match the expected base64 PDF string.');
        Test.stopTest();
           
    }

    //For Italy SOA_EDOC Integration
    static testMethod void testGenerateStatementOfAccountPDFBlobIT() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();

        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        system.debug('user is: ' + testCustomer);
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        contract.Country_Code__c='IT';
        contract.source__c ='ES_CFCFI_OU';
        update contract;
        system.debug('contracttt is: ' +contract);
        TA_Country__c country = new TA_Country__c();
        country.Source_DB__c ='ES_CFCFI_OU';
        country.Country_Code__c = 'IT';
        country.Name = 'IT';
        insert country;
        insert new GP_Properties__c(name = 'GC_CustomerStatementList', Long_Value__c = '/EBSAPI/PRE/getcustomerstatementletter');
        String response = '{"transactionId":"582-5011602-000","ebsResponse":"SUCCESS","customerStatementPDF":"' + base64pfd +'","status":{"statusCode":"GCS-500000","message":"SUCCESS","severity":"INFO"}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
            GC_Web_GetCustomerStatement.GetCustomerStatementResp statementResponse = new GC_Web_GetCustomerStatement.GetCustomerStatementResp();
            GC_Web_GetCustomerStatement.Status status = new GC_Web_GetCustomerStatement.Status();
            String resultBlob = GC_StatementOfAccountController.getStatementOfAccountPDF(contract.Id);
            System.assertEquals(base64pfd +'==', resultBlob, 'The blob value should match the expected base64 PDF string.');
        Test.stopTest();
           
    }

    static testMethod void testGetAccountInfo() {
		Account testAccount = GC_TestUtil.createCustomerAccount('ABC Test Account');
		User testCustomer = GC_TestUtil.createUSUser(testAccount);
		Contract_c__c contract = GC_TestUtil.createContract(testAccount);
		Contract_c__Share conshare = new Contract_c__Share();
        conshare.ParentId = contract.Id;
        conshare.AccessLevel = 'Read';
        conshare.UserOrGroupId = testCustomer.Id;
        insert conshare;
		Test.startTest();
		System.runAs(testCustomer) {
			GC_Utility.GtmAcctInfo result = GC_StatementOfAccountController.getGtmInfo(contract.Id);
			System.Assert.areEqual('ABC Test Account', result.companyName);
		}
		Test.stopTest();
	}
   
      static testMethod void testGetPathPrefix() {
		Test.startTest();
		String result = GC_StatementOfAccountController.getPathPrefix();
        System.assertNotEquals(null, result);
		Test.stopTest();
	}
   
}