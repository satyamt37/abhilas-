@isTest
public class GC_ClearanceLetterControllerTest {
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
    
        static testMethod void testGetContract() {
        List<Contract_c__c> contractList = [Select id, Name from Contract_c__c];
        Contract_c__c contract = new Contract_c__c();
        Test.startTest();
        contract = GC_ClearanceLetterController.getContract(contractList[0].id);
        System.assertNotEquals(null, contract);
        Test.stopTest();
    }
    static testMethod void testgenerateClearanceLetter() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        User user = GP_TestData.createTestPortalUser();
        Contract_c__c contract = GP_TestData.createTestPortalContract_US();
        contract.Next_Invoice_Date__c = Date.newInstance(2022, 06, 15);
        update contract;
        TA_Country__c country = new TA_Country__c();
        country.Source_DB__c ='US_CFSC_OU';
        country.Country_Code__c = 'US';
        country.Name = 'US';
        insert country;
        insert new GP_Properties__c(name = 'GC_ClearanceLetter', Long_Value__c = '/EBSAPI/PRE/getclearanceletter');
        
        String response = '{"transactionId":"702-30014386-006","ebsResponse":"SUCCESS","pdf":"test","status":{"statusCode":"GCS-500000","message":"SUCCESS","severity":"INFO"}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
            
        Test.startTest();
        PageReference pageRef = Page.GC_ClearanceLetterPDF;        
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        
        GC_Web_GetClearanceLetter.GetClearanceLetterResp statementResponse = new GC_Web_GetClearanceLetter.GetClearanceLetterResp();
        GC_Web_GetClearanceLetter.Status status = new GC_Web_GetClearanceLetter.Status();
        GC_ClearanceLetterController con = new GC_ClearanceLetterController();
        PageReference result =con.generateClearanceLetter();
        System.assert(result != NULL);
        System.assert(result.getUrl().contains('/servlet/servlet.FileDownload?file=')); 
        Test.stopTest();
    }
}