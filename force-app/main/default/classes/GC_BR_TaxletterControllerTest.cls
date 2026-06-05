@isTest
public class GC_BR_TaxletterControllerTest {
    @TestSetup
    static void setupTestData() {
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        //cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'IN_CFSIPL_OU';
        cont.Account__c = acct.Id;
        cont.Country_Code__c = 'BR';
        update cont;
    }
    static testMethod void testgetBRtaxletter() {
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addLVLSettingsForTests();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        String formattedDate = ('2025-10-10');
        Date dueDate = Date.valueOf(formattedDate);
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        
        cont.source__c = 'FCC';
        cont.Next_Invoice_Date__c = dueDate;
        cont.Account__c = acct.Id;
        update cont;
        
        User standardUser = new User(Id = UserInfo.getUserId());
        standardUser.Country__c = 'BR';
        standardUser.Portal_Country__c = 'BR';
        update standardUser;
        
        String response = '{"transactionId":"12345678945","Invoice":"JVBERi0xLjMNCjEgMCBvYmoNClsvUERGIC9UZXh0IC9JbWFnZUIgL0ltYWdlQyAvSW1hZ2VJXQ0=","status":{"statusCode":"200","message":"Invoice image returned successfully.","severity":"INFO"}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        System.runAs(standardUser) {
            PageReference pageRef = Page.GC_BR_TaxLetterPDF;
            pageRef.getParameters().put('contractId', cont.Id);
            pageRef.getParameters().put('recordid', cont.Id);
            
            Test.setCurrentPage(pageRef);
            GC_BR_TaxletterController controller = new GC_BR_TaxletterController();
            controller.getBRtaxletter();
            
            String response1 = '{"transactionId":"12345678945","AuditLetter":"","status":{"statusCode":"500","message":"PDF returned successfully.","severity":"INFO"}}';
            test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response1,500));
            controller.getBRtaxletter();        
        }
        Test.stopTest();    
    }
    static testMethod void testGetContract() {
        List<Contract_c__c> contractList = [Select id, Name from Contract_c__c];
        Contract_c__c contract = new Contract_c__c();
        Test.startTest();
        contract = GC_BR_TaxletterController.getContract(contractList[0].id);
        System.assertNotEquals(null, contract);
        Test.stopTest();
    }
    static testMethod void testgetPathPrefix() {
        Test.startTest();
        String sitePrefix = GC_BR_TaxletterController.getPathPrefix();
        System.assertNotEquals(null, sitePrefix);
        Test.stopTest();
    }
}