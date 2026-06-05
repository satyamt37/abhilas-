@IsTest 
public with sharing class GC_Twilio_Callout_Test {
    private static final String responseText = '{"example":"testBody"}';
    private class testMockResponse implements HttpCalloutMock {
        
        public HTTPResponse respond(HTTPRequest req) {
                        
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(responseText);
            res.setStatusCode(200);
            return res;
        }    
     }
     
    @isTest static void test_getActiveAgents() {
        try{
            RestRequest req = new RestRequest(); 
            RestResponse res = new RestResponse();
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String activeAgentsResponse = GC_Twilio_Callout.makeTwilioCall('Active Agents','8675309');
            System.assertEquals(responseText, activeAgentsResponse);
            test.stopTest();
        }catch(Exception e){
            system.assert(false, 'exception thrown');
        }
    }

    @isTest static void test_getBusinessHours() {
        try{
            RestRequest req = new RestRequest(); 
            RestResponse res = new RestResponse();
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String activeAgentsResponse = GC_Twilio_Callout.makeTwilioCall('Business Hours', null);
            System.assertEquals(responseText, activeAgentsResponse);
            test.stopTest();
        }catch(Exception e){
            system.assert(false, 'exception thrown');
        }    
    }
    @isTest static void test_customerEndChat() {
        try{
            RestRequest req = new RestRequest(); 
            RestResponse res = new RestResponse();
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String activeAgentsResponse = GC_Twilio_Callout.makeTwilioCall('End Call', '8675309');
            System.assertEquals(responseText, activeAgentsResponse);
            test.stopTest();
        }catch(Exception e){
            system.assert(false, 'exception thrown');
        }    
    }

    @IsTest
    static void test_withBadEndpoint(){
        try{
            RestRequest req = new RestRequest(); 
            RestResponse res = new RestResponse();
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String activeAgentsResponse = GC_Twilio_Callout.makeTwilioCall('End This Call', '8675309');
            System.assert(false, 'should have thrown an exception');
            test.stopTest();
        }catch(Exception e){
            system.assert(true, 'exception thrown properly');
        }   
    }
}