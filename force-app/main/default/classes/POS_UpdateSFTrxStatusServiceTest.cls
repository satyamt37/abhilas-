@isTest
public class POS_UpdateSFTrxStatusServiceTest {
    @isTest
    static void testDoPost_WithSuccessStatus() {
        String requestBody = '{"processingDate":"2025-06-27","status":"success","countryCode":"US"}';
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/catcard/draft256/transferUpdate';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(requestBody);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        POS_UpdateSFTrxStatusService.doPost();
        Test.stopTest();
        System.assertEquals(200, RestContext.response.statusCode);
    }
    
}