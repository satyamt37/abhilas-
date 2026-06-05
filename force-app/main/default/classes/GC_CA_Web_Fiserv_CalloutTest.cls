/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   2025-02-19
 *  @description    :   This is the test class for GC_CA_Web_Fiserv_Callout
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 19 FEB 2025      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

@isTest
public with sharing class GC_CA_Web_Fiserv_CalloutTest {
    @isTest
    static void testMakeCalloutSuccess(){
        Test.setMock(HttpCalloutMock.class, new MakeCalloutSuccessMock());

        Test.startTest();
            GC_CA_Web_Fiserv_Callout.WebResponse response = GC_CA_Web_Fiserv_Callout.makeCallout(createRequestParamMap());
            Assert.areEqual(true, response.isSuccess, 'Response status incorrect');
        Test.stopTest();
    }

    @isTest
    static void testGetAccountDetailsFailureFromIntegration(){
        Test.setMock(HttpCalloutMock.class, new MakeCalloutFailureMock());

        Test.startTest();
            GC_CA_Web_Fiserv_Callout.WebResponse response = GC_CA_Web_Fiserv_Callout.makeCallout(createRequestParamMap());
            Assert.areEqual(400, response.statusCode, 'Response status code is incorrect');
            Assert.areEqual(false, response.isSuccess, 'Response status incorrect');
        Test.stopTest();
    }

    @isTest
    static void testGetAccountDetailsCalloutFailure(){
        Test.setMock(HttpCalloutMock.class, new MakeCalloutCalloutExceptionMock());

        Test.startTest();
            GC_CA_Web_Fiserv_Callout.WebResponse response = GC_CA_Web_Fiserv_Callout.makeCallout(createRequestParamMap());
            Assert.areEqual(false, response.isSuccess, 'Response status incorrect');
        Test.stopTest();
    }

    private static Map<String, Object> createRequestParamMap(){
        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('endpoint', 'test');
        paramMap.put('requestBody', '{}');
        return paramMap;
    }

    private class MakeCalloutSuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type','application/json');
            res.setBody('{}');
            res.setStatusCode(200);
            return res;
        }
    }

    private class MakeCalloutFailureMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type','application/json');
            res.setStatusCode(400);
            return res;
        }
    }

    private class MakeCalloutCalloutExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            CalloutException e = (CalloutException)CalloutException.class.newInstance();
            e.setMessage('Unauthorized endpoint, please check Setup->Security->Remote site settings.');
            throw e;
        }
    }
}