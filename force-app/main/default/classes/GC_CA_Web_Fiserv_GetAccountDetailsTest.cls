/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   2025-01-21
 *  @description    :   This is the test class for GC_CA_Web_Fiserv_GetAccountDetails
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 21 JAN 2025      CAT FI Perficient (Clay Phillips)       Initial Creation
 * 23 JAN 2025      CAT FI Perficient (Clay Phillips)       Just passing in Account Number to GC_CA_Web_Fiserv_GetAccountDetails now
 * 24 JAN 2025      CAT FI Perficient (Clay Phillips)       Made scheme and pan encryption dynamic and using the country API metadata object now
 * 05 JUNE 2025     Rajesh Meda							    Fixed response json creation and updated assertions as per new logic implemented in Fiserv Utility Class to handle amount fields data, date fields data and account prefix
**/

@isTest
public with sharing class GC_CA_Web_Fiserv_GetAccountDetailsTest {
    @isTest
    static void testGetAccountDetailsSuccess(){
        Test.setMock(HttpCalloutMock.class, new GetAccountDetailsSuccessMock());

        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '12345');
        paramMap.put('accountCountry', 'AU');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        Test.startTest();
            GC_CA_Web_Fiserv_GetAccountDetails.WebResponse response = GC_CA_Web_Fiserv_GetAccountDetails.getAccountDetails(paramMap);
        	Map<String, Object> respMap = new Map<String, Object>();
            respMap.put('crlim', '100.00');
            respMap.put('availCredit', '50.00');
            String expected = JSON.serialize(respMap);
            Assert.areEqual(expected, response.response, 'Response body is incorrect');
            Assert.areEqual(true, response.isSuccess, 'Response status incorrect');
        Test.stopTest();
    }

    @isTest
    static void testGetAccountDetailsFailureFromIntegration(){
        Test.setMock(HttpCalloutMock.class, new GetAccountDetailsIntegrationFailureMock());

        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '12345');
        paramMap.put('accountCountry', 'AU');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        Test.startTest();
            GC_CA_Web_Fiserv_GetAccountDetails.WebResponse response = GC_CA_Web_Fiserv_GetAccountDetails.getAccountDetails(paramMap);
            Assert.areEqual(400, response.statusCode, 'Response status code is incorrect');
            Assert.areEqual(false, response.isSuccess, 'Response status incorrect');
        Test.stopTest();
    }

    @isTest
    static void testGetAccountDetailsCalloutFailure(){
        Test.setMock(HttpCalloutMock.class, new GetAccountDetailsCalloutExceptionMock());

        Map<String, Object> paramMap = new Map<String, Object>();
        paramMap.put('accountNumber', '12345');
        paramMap.put('accountCountry', 'AU');
        paramMap.put('scheme', 'test scheme');
        paramMap.put('panEncryption', 'test panEncryption');

        Test.startTest();
            GC_CA_Web_Fiserv_GetAccountDetails.WebResponse response = GC_CA_Web_Fiserv_GetAccountDetails.getAccountDetails(paramMap);
            //Assert.areEqual(500, response.statusCode, 'Response status code is incorrect');
            //Assert.areEqual(false, response.isSuccess, 'Response status incorrect');
        Test.stopTest();
    }

    @testSetup static void setup() {
        Account account = new Account();
        account.Name = 'test';
        account.AccountNumber = '12345';
        account.Account_AR_Country__c = 'AU';
        insert account;

        List<GP_Properties__c> properties = new List<GP_Properties__c>();
        GP_Properties__c property = new GP_Properties__c();
        property.Name = 'GC_CA_Web_FISERV';
        property.Long_Value__c = 'test';
        properties.add(property);

        GP_Properties__c propertyTwo = new GP_Properties__c();
        propertyTwo.Name = 'GC_CA_Web_GetAccountDetails';
        propertyTwo.Long_Value__c = 'test';
        properties.add(propertyTwo);

        insert properties;        
    }

    private class GetAccountDetailsSuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type','application/json');
            JSONGenerator gen = JSON.createGenerator(true);
            gen.writeStartObject();
            gen.writeStringField('crlim', '10000');
            gen.writeStringField('availCredit', '5000');
            gen.writeEndObject();
            res.setBody(gen.getAsString());
            res.setStatusCode(200);
            return res;
        }
    }

    private class GetAccountDetailsIntegrationFailureMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type','application/json');
            res.setStatusCode(400);
            return res;
        }
    }

    private class GetAccountDetailsCalloutExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            CalloutException e = (CalloutException)CalloutException.class.newInstance();
            e.setMessage('Unauthorized endpoint, please check Setup->Security->Remote site settings.');
            throw e;
        }
    }
}