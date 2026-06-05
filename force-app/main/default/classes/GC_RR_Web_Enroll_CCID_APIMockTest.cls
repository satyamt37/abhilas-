/*global with sharing class GC_RR_Web_Enroll_CCID_APIMockTest implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        // String jsonBody ='{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}');
        res.setStatusCode(200);
        return res;
    }
}*/
@isTest
global with sharing class GC_RR_Web_Enroll_CCID_APIMockTest implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"access_token":"mockToken123","token_type":"bearer","expires_in":3600}');
        return res;
    }
    
@isTest
    static void testHttpCalloutUsingMock() {
        
        Profile sysAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User sysAdmin = new User(
            FirstName = 'Test',
            LastName = 'Admin',
            Email = 'test.admin@example.com',
            Username = 'test.admin@example.com.test',
            Alias = 'tadmin',
            TimeZoneSidKey = 'America/Bogota',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = sysAdminProfile.Id,
            FederationIdentifier = 'fpdportaltest1'
        );

        insert sysAdmin;
            System.runAs(sysAdmin) {
            Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
    
            Test.startTest();
            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://mock.endpoint.com/token');
            req.setMethod('POST');
    
            Http http = new Http();
            HttpResponse res = http.send(req);
    
            Test.stopTest();
        
            System.assertEquals(200, res.getStatusCode(), 'The code should be 200');
            System.assert(res.getBody().contains('mockToken123'), 'this should have a simulated token');
       }
    }
    
@isTest
    static void testHttpCalloutFailureMock() {
        
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockfailureTest());

        Test.startTest();

        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://mock.failure.endpoint.com');
        req.setMethod('GET');

        Http http = new Http();
        HttpResponse res = http.send(req);

        Test.stopTest();

        System.assertEquals(500, res.getStatusCode(), 'The code should be 500');
         System.assert(res.getBody().contains('0'), 'this should expires_in in 0');
    }


  }