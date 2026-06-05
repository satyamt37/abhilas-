@isTest
public class GC_PaymentInFullControllerTest {
    @TestSetup
    
    static void setupTestData() {
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'US_CFSC_OU';
        cont.Account__c = acct.Id;
        cont.Country_Code__c = 'US';
        update cont;
    }
    
    /*static testMethod void testGetContract() {
        List<Contract_c__c> contractList = [Select id, Name from Contract_c__c];
        Contract_c__c contract = new Contract_c__c();
        Test.startTest();
        contract = GC_StatementOfAccountController.getContract(contractList[0].id);
        System.assertNotEquals(null, contract);
        Test.stopTest();
	}*/
    
    
    @isTest
    static void testGetContract() {
        
        Contract_c__c contract = new Contract_c__c();
        contract.Name = 'Test';
        insert contract;
        
        Test.startTest();
        Contract_c__c result = GC_PaymentInFullController.getContract(contract.Id);
        Test.stopTest();
        
        System.assertEquals(contract.Id, result.Id);
    }
    
    @isTest
    static void testGetPathPrefix() {
        
        Test.startTest();
        String result = GC_PaymentInFullController.getPathPrefix();
        Test.stopTest();
    }
    
    @isTest   
    static void testGetPDF() {
        Test.setMock(HttpCalloutMock.class, new GC_PaymentInFullControllerMock());
        Contract_c__c cont = [select Id,Name from Contract_c__c limit 1];
        Test.startTest();
        String result = GC_PaymentInFullController.getPDF(cont.Name);
        Test.stopTest();
    }    
}