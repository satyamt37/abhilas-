public with sharing class GC_Cat_Cetral_API_Handler {
    public static void handle(RestRequest req, RestResponse rsp) {
    
        // Implement your logic here
        rsp.responseBody = Blob.valueOf('{"message": "Hello from GC_Cat_Cetral_API_Handler"}');
        rsp.statusCode = 200;
    }
}