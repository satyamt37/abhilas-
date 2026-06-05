/*@isTest
public with sharing class GC_RR_Web_HeliosAPIAuthTest {
   @isTest static void TestCallout(){
    Test.startTest();
        try{
            Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
            HttpResponse res = New HttpResponse();
            String statuscode ='200';
            String HeliosResult =GC_RR_Web_HeliosAPIAuth.getHeliosToken();
            System.assertEquals(statuscode,'200');
            String UserIdentityManagementToken= GC_RR_Web_HeliosAPIAuth.getUserIdentityManagementToken();
            System.assertEquals(statuscode,'200');
        }
        catch(Exception e){
            system.debug('Caught Exception');
        }
    Test.stopTest();
    }
}*/
@isTest
public class GC_RR_Web_HeliosAPIAuthTest {

    public class MockHttp implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"access_token":"mockToken123","token_type":"bearer","expires_in":3600}');
            return res;
        }
    }

    @isTest static void testSandboxPath() {
        Test.setMock(HttpCalloutMock.class, new MockHttp());
        insert new GP_Properties__c(Name = 'RR_HeliosCustomerClientSecret_nonProd', Long_Value__c = 'dummy');

        GC_RR_Web_HeliosAPIAuth.overrideIsSandbox = true;

        Test.startTest();
        String token = GC_RR_Web_HeliosAPIAuth.getHeliosToken();
        Test.stopTest();

        System.assertEquals('mockToken123', token);
    }

    @isTest static void testProductionPath() {
        Test.setMock(HttpCalloutMock.class, new MockHttp());
        insert new GP_Properties__c(Name = 'RR_Helios_Customer_Master_ClientSecret', Long_Value__c = 'dummy');

        GC_RR_Web_HeliosAPIAuth.overrideIsSandbox = false;

        Test.startTest();
        String token = GC_RR_Web_HeliosAPIAuth.getHeliosToken();
        Test.stopTest();

        System.assertEquals('mockToken123', token);
    }

    @isTest static void testUserManagementTokenProduction() {
        Test.setMock(HttpCalloutMock.class, new MockHttp());
        insert new GP_Properties__c(Name = 'RR_User_Management_Client_Secret', Long_Value__c = 'dummy');

        GC_RR_Web_HeliosAPIAuth.overrideIsSandbox = false;

        Test.startTest();
        String token = GC_RR_Web_HeliosAPIAuth.getUserIdentityManagementToken();
        Test.stopTest();

        System.assertEquals('mockToken123', token);
    }

    @isTest static void testUserManagementTokenSandbox() {
        Test.setMock(HttpCalloutMock.class, new MockHttp());
        insert new GP_Properties__c(Name = 'RR_UserManagementClientSecret_nonProd', Long_Value__c = 'dummy');

        GC_RR_Web_HeliosAPIAuth.overrideIsSandbox = true;

        Test.startTest();
        String token = GC_RR_Web_HeliosAPIAuth.getUserIdentityManagementToken();
        Test.stopTest();

        System.assertEquals('mockToken123', token);
    }

    @isTest static void testTokenParsing() {
        String json = '{"access_token":"abc123","token_type":"bearer","expires_in":3600}';
        String token = GC_RR_Web_HeliosAPIAuth.parseTokenResp(json);
        System.assertEquals('abc123', token);
    }
}