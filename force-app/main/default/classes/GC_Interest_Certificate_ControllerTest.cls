@isTest
public class GC_Interest_Certificate_ControllerTest {
	@TestSetup
    static void setupTestData() {
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        //cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'IN_CFSIPL_OU';
        cont.Account__c = acct.Id;
        cont.Country_Code__c = 'IN';
        update cont;
    }
    static testMethod void testGetContract() {
        List<Contract_c__c> contractList = [Select id, Name from Contract_c__c];
        Contract_c__c contract = new Contract_c__c();
        Test.startTest();
        contract = GC_Interest_Certificate_Controller.getContract(contractList[0].id);
        System.assertNotEquals(null, contract);
        Test.stopTest();
    }
    static testMethod void testgetPathPrefix() {
        Test.startTest();
        String sitePrefix = GC_Interest_Certificate_Controller.getPathPrefix();
        System.assertNotEquals(null, sitePrefix);
        Test.stopTest();
    }
    static testMethod void testGenerateInterestCertificatetPDF() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        system.debug('user is: ' + testCustomer);
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        contract.Country_Code__c='IN';
        contract.source__c ='IN_CFSIPL_OU';
        update contract;
        system.debug('contracttt is: ' +contract);
        TA_Country__c country = new TA_Country__c();
        country.Source_DB__c ='IN_CFSIPL_OU';
        country.Country_Code__c = 'IN';
        country.Name = 'IN';
        insert country;
       insert new GP_Properties__c(name = 'GC_CustomerStatementList', Long_Value__c = '/EBSAPI/PRE/getcustomerstatementletter');
        String response = '{"transactionId":"IN-Customer_Statement-808-70004845","ebsResponse":"Complete with no errors or warnings.","customerStatementPDF":"JVBERi0xLjQNCjUgMCBvYmoNCjw8DQovVHlwZSAvUGFn=","status":{"statusCode":"GCS-500000","message":"SUCCESS","severity":"INFO"}}';
    
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        PageReference pageRef = Page.GC_InterestCertificatePDF;        
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        
        GC_Web_GetCustomerStatement.GetCustomerStatementResp statementResponse = new GC_Web_GetCustomerStatement.GetCustomerStatementResp();
        GC_Web_GetCustomerStatement.Status status = new GC_Web_GetCustomerStatement.Status();
        GC_Interest_Certificate_Controller con = new GC_Interest_Certificate_Controller();
        con.getInterestCertificate();
        Test.stopTest();
    }
    static testMethod void testInterestCertificatetPDFnull() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        system.debug('user is: ' + testCustomer);
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        contract.Country_Code__c='IN';
        contract.source__c ='IN_CFSIPL_OU';
        update contract;
        system.debug('contracttt is: ' +contract);
        TA_Country__c country = new TA_Country__c();
        country.Source_DB__c ='IN_CFSIPL_OU';
        country.Country_Code__c = 'IN';
        country.Name = 'IN';
        insert country;
        insert new GP_Properties__c(name = 'GC_CustomerStatementList', Long_Value__c = '/EBSAPI/PRE/getcustomerstatementletter');
        String response = '{"transactionId":"IN-Customer_Statement-808-70004845","ebsResponse":"Complete with no errors or warnings.","customerStatementPDF":"JVBERi0xLjQNCjUgMCBvYmoNCjw8DQovVHlwZSAvUGFn=","status":{"statusCode":"GCS-500000","message":"SUCCESS","severity":"INFO"}}';
    	
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,500));
        Test.startTest();
        PageReference pageRef = Page.GC_InterestCertificatePDF;        
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        
        GC_Web_GetCustomerStatement.GetCustomerStatementResp statementResponse = new GC_Web_GetCustomerStatement.GetCustomerStatementResp();
        GC_Web_GetCustomerStatement.Status status = new GC_Web_GetCustomerStatement.Status();
        GC_Interest_Certificate_Controller con = new GC_Interest_Certificate_Controller();
        con.getInterestCertificate();
        Test.stopTest();
    } 
}