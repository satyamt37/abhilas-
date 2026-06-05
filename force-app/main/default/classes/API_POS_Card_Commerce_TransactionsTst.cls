@isTest
public class API_POS_Card_Commerce_TransactionsTst {
		static string serializedRequest;
    @testSetup
    static void setup() {
       
    }

    // Helper method used in each test case
    static void validate(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCard/accounts/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        serializedRequest = '{"posTransactionId": "a001"}';
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Card_Commerce_Transactions.run();
    }

    @isTest
    static void testHappyResponse() {
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        Test.stopTest();
    }
}