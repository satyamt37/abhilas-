/**
 * @description       : Test for GC_CatC_Retail_DeletePaymentHandler 
 * @author            : Cat Central- RetailAPI Feature
 * @date              : Feb 2026
 */
@isTest
public class GC_CatC_Retail_DeletePaymentHandlerTest {
	@TestSetup
    static void setupTestData() {
        Account acc = new Account(
            Name = 'Payment History Test Account',
            OwnerId = UserInfo.getUserId(),
            SOURCE__c = 'US'
        );
        insert acc;
        Contract_c__c contract = new Contract_c__c(
            Name = '001-70198783',
            Account__c = acc.Id,
            SOURCE__c = 'US_CFSC_OU',
            Branch__c = 'US'
        );
        insert contract;
        TA_Country__c countryUS = new TA_Country__c(
            Name = 'United States',
            Country_Code__c = 'US'
        );
        insert countryUS;
    }
     // Helper method to create a mock UserContext
    private static GC_MCF_API_Utility.UserContext createContext(Boolean withAccountId) {
        GC_MCF_API_Utility.UserContext ctx = new GC_MCF_API_Utility.UserContext();
        ctx.accountId = withAccountId ? '001000000000001AAA' : null;
        return ctx;
    }

    @IsTest
    static void testMissingAccountId() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/contracts/001000000000001AAA/payments/001000000000002AAA';

        GC_MCF_API_Utility.ApiResponse resp = GC_CatC_Retail_DeletePaymentHandler.handle(req, createContext(false));
        System.assertEquals(GC_MCF_API_Constants.HTTP_400, resp.statusCode, 'Should return missing field error');
    }

    @IsTest
    static void testInvalidUri() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/somethingwrong';

        GC_MCF_API_Utility.ApiResponse resp = GC_CatC_Retail_DeletePaymentHandler.handle(req, createContext(true));
        System.assertEquals(GC_MCF_API_Constants.HTTP_400, resp.statusCode, 'Should return invalid field error');
    }
    @IsTest
    static void testValidUriSuccess() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'Payment History Test Account' LIMIT 1];
        Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock('noError'));
        RestRequest req = new RestRequest();
        //Id contractId = '800000000000001AAA';
        Id paymentId = 'a00000000000001AAA';
        req.requestURI = '/services/apexrest/contracts/' + contract.Id + '/payments/' + paymentId;
        req.httpMethod = 'DELETE';
        
        Test.startTest();
        GC_Utility.DetailedResponse mockResp = new GC_Utility.DetailedResponse();
        mockResp.isSuccess = true;
        GC_MCF_API_Utility.ApiResponse resp = GC_CatC_Retail_DeletePaymentHandler.handle(req, createContext(true));
        Test.stopTest();

        System.assertEquals(GC_MCF_API_Constants.HTTP_204, resp.statusCode, 'Should return 204 on success');
    }

    @IsTest
    static void testExtractContractId() {
        String uri = '/services/apexrest/contracts/800000000000001AAA/payments/a00000000000001AAA';
        String contractIdStr = GC_MCF_API_Utility.extractParamIdFromUri('contracts', uri);
        System.assertNotEquals(null, contractIdStr, 'ContractId should be extracted');
        System.assertEquals('800000000000001AAA', contractIdStr, 'ContractId segment should match');
    }

    @IsTest
    static void testExtractPaymentId() {
        String uri = '/services/apexrest/contracts/800000000000001AAA/payments/a00000000000001AAA';
        String paymentIdStr = GC_MCF_API_Utility.extractParamIdFromUri('payments', uri);
        System.assertNotEquals(null, paymentIdStr, 'PaymentId should be extracted');
        System.assertEquals('a00000000000001AAA', paymentIdStr, 'PaymentId segment should match');
    }
    
}