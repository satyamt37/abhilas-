@isTest
private class GC_CA_Web_AccountStatusUpdateTest {
    @isTest
    static void testAccountStatusUpdate() {
        GC_CA_Web_AccountStatusUpdate.ResponseClass response = new GC_CA_Web_AccountStatusUpdate.ResponseClass();
        GC_CA_Web_AccountStatusUpdate.accountWrapper accRequest = new GC_CA_Web_AccountStatusUpdate.accountWrapper();
        Account testAcc = CP_TestData.createTestCommercialAccount();
        accRequest.accountId = testAcc.Id;
        accRequest.accountNumber = '123456789';
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/AccountVANupdate/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(accRequest));
        
        RestContext.request = req;
        RestContext.response= res;
        Test.startTest();
        response = GC_CA_Web_AccountStatusUpdate.doPost();
        Test.stopTest();
        System.assertEquals('SUCCESS', response.RequestStatus);
    }

    @isTest
    static void testAccountStatusUpdateEmpty() {
        GC_CA_Web_AccountStatusUpdate.ResponseClass response = new GC_CA_Web_AccountStatusUpdate.ResponseClass();
        GC_CA_Web_AccountStatusUpdate.accountWrapper accRequest = new GC_CA_Web_AccountStatusUpdate.accountWrapper();
        accRequest.accountId = '';
        accRequest.accountNumber = '';
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/AccountVANupdate/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(accRequest));
        
        RestContext.request = req;
        RestContext.response= res;
        Test.startTest();
        response = GC_CA_Web_AccountStatusUpdate.doPost();
        Test.stopTest();
        System.assertEquals('FAILED', response.RequestStatus);
    }

    @isTest
    static void testAccountStatusUpdateException() {
        GC_CA_Web_AccountStatusUpdate.ResponseClass response = new GC_CA_Web_AccountStatusUpdate.ResponseClass();
        GC_CA_Web_AccountStatusUpdate.accountWrapper accRequest = new GC_CA_Web_AccountStatusUpdate.accountWrapper();
        accRequest.accountId = '0015g00000N6G4mAAF';
        accRequest.accountNumber = '1123124';
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/AccountVANupdate/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(accRequest));
        
        RestContext.request = req;
        RestContext.response= res;
        Test.startTest();
        response = GC_CA_Web_AccountStatusUpdate.doPost();
        Test.stopTest();
        System.assertEquals('FAILED', response.RequestStatus);
    }
}