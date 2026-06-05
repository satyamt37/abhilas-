/*
***********************************************************************
Apex Class Name    : GC_OCA_SKYC_SearchCreateWrapperTest
Created Date       : Oct 09, 2025
@description       : Task - 81491
@author            : Aishwarya Chinchkhede
Modification Log:
Ver   Date         	Author                               Modification
1.0   Oct 09, 2025  Aishwarya C                        Initial Version
***********************************************************************
*/
@IsTest
private class GC_OCA_SKYC_getDataWrapperTest {
	
    // Mock class for HTTP callout
    private class MockGetDataCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody(
                '{' +
                    '"transactionId": "OCA-000267258",' +
                    '"applicationId": "4927-8225-7470-8011",' +
                    '"isSuccess": true,' +
                    '"reportDetails": {' +
                        '"businessNumber": "25131860145"' +
                    '},' +
                    '"businessOverview": {' +
                        '"legalBusinessName": "MACPHAIL HOLDINGS PTY LTD",' +
                        '"entityType": "Australian Private Company",' +
                        '"companyNumber": "131860145",' +
                        '"companyNumberStatus": "Registered",' +
                        '"businessNumber": "25131860145",' +
                        '"businessNumberStatus": "Active from 25-06-2008",' +
                        '"abrAddress": "NSW, 2000 Effective from: 28 Apr 2015",' +
                        '"abrAddressState": "NSW",' +
                        '"abrAddressPostalCode": "2000",' +
                        '"abrAddressEffectiveFrom": "28 Apr 2015",' +
                        '"abrAddressEffectiveTo": "",' +
                        '"website": "",' +
                        '"email": "",' +
                        '"previousStateOfNumber": "",' +
                        '"previousStateOfRegistration": "",' +
                        '"duns": 759325319' +
                    '},' +
                    '"interestedPersons": [' +
                        '{' +
                            '"firstName": "John",' +
                            '"middleName": "A",' +
                            '"lastName": "Doe",' +
                            '"nameUnstructured": "John A Doe",' +
                            '"roles": "Director",' +
                            '"ownership": "75%",' +
                            '"dob": "01-01-1980",' +
                            '"address": {' +
                                '"type": "Physical Address",' +
                                '"number": "123",' +
                                '"street": "Main Street",' +
                                '"postalCode": "400001",' +
                                '"state": "MH",' +
                                '"country": "IN",' +
                                '"countryName": "India",' +
                                '"main": true,' +
                                '"formatted": true,' +
                                '"unformattedAddress": "123 Main Street, Mumbai, MH, 400001, IN"' +
                            '},' +
                            '"country": "IN",' +
                            '"signatory": "Yes",' +
                            '"idVerification": "Verified",' +
                            '"proofOfAddress": "Available",' +
                            '"pepAndSanctions": "Not Checked",' +
                            '"statusMediaCheck": "Clear",' +
                            '"locoServices": [],' +
                            '"pcn": "",' +
                            '"id": 10001' +
                        '}' +
                    '],' +
                    '"ultimateOwnership": {' +
                        '"naturalPeople": [' +
                            '{' +
                                '"firstName": "John",' +
                                '"middleName": "A",' +
                                '"lastName": "Doe",' +
                                '"nameUnstructured": "John A Doe",' +
                                '"dob": "01-01-1980",' +
                                '"address": {' +
                                    '"type": "Physical Address",' +
                                    '"number": "123",' +
                                    '"street": "Main Street",' +
                                    '"postalCode": "400001",' +
                                    '"state": "MH",' +
                                    '"country": "IN",' +
                                    '"countryName": "India",' +
                                    '"main": true,' +
                                    '"formatted": true,' +
                                    '"unformattedAddress": "123 Main Street, Mumbai, MH, 400001, IN"' +
                                '},' +
                                '"country": "IN",' +
                                '"totalPercentage": "75%",' +
                                '"boPercentage": "75%",' +
                                '"nonBeneficialOwnership": "25%"' +
                            '}' +
                        '],' +
                        '"holdingEntities": []' +
                    '},' +
                    '"flagsToInvestigate": [' +
                        '{' +
                            '"colour": "Blue",' +
                            '"name": "MACPHAIL HOLDINGS PTY LTD",' +
                            '"flagDetail": "No GST Registration",' +
                            '"descriptor": "GSTFlag"' +
                        '},' +
                		'{' +
                            '"colour": "Orange",' +
                            '"name": "MACPHAIL HOLDINGS PTY LTD",' +
                            '"flagDetail": "No GST Registration",' +
                            '"descriptor": "GSTFlag"' +
                        '},' +
                		'{' +
                            '"colour": "Red",' +
                            '"name": "MACPHAIL HOLDINGS PTY LTD",' +
                            '"flagDetail": "No GST Registration",' +
                            '"descriptor": "GSTFlag"' +
                        '},' +
                		'{' +
                            '"colour": "Green",' +
                            '"name": "MACPHAIL HOLDINGS PTY LTD",' +
                            '"flagDetail": "No GST Registration",' +
                            '"descriptor": "GSTFlag"' +
                        '}' +
                    '],' +
                    '"status": {' +
                        '"statusCode": "SKYC-200",' +
                        '"message": "Get App has successfully",' +
                        '"severity": "INFO"' +
                    '}' +
                '}'
            );
            return res;
        }
    }
    
    @isTest
    static void testSkycCalloutAsyncSuccess() {
      Account acc = new Account(Name='Test Account', Account_AR_State__c='IN');
      insert acc;
        
      Online_Credit_Application__c oca = new Online_Credit_Application__c(
         Federal_Tax_ID_Number__c='123456789',
         Account__c=acc.Id
       );
       insert oca;
       Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            First_Name__c = 'John',
            Middle_Name__c = 'A',
            Last_Name__c = 'Doe',
            Business_Name__c = 'Doe Test',
            Co_Applicant_Type__c = 'Individual'
        );
        insert owner;
        OCA_Decision__c decision = new OCA_Decision__c(
          OCA__c = oca.Id,
          ExternalApplicationID__c = '4927-8225-7470-8011'
        );
        insert decision;
        GP_Properties__c envProp = new GP_Properties__c(Name='GC_CA_Web_CLEARID_DPENV', long_value__c='/env/');
        GP_Properties__c urlProp = new GP_Properties__c(Name='GC_OCA_Web_SKYC_getData_URL', long_value__c='/getData');
        insert new List<GP_Properties__c>{envProp, urlProp};

        Test.setMock(HttpCalloutMock.class, new MockGetDataCallout());

        Test.startTest();
        GC_OCA_SKYC_getDataWrapper.skycCalloutAsync(oca.Id, oca.Name, owner.Id);
        Test.stopTest();
        
     } 
     @isTest
    static void testWrapperObject() {
      GC_OCA_SKYC_getDataWrapper.WrapperObject obj =
      new GC_OCA_SKYC_getDataWrapper.WrapperObject('Alice', 'B', 'Carroll');

       // Assertions
       System.assertEquals('Alice', obj.firstName);
       System.assertEquals('B', obj.middleName);
       System.assertEquals('Carroll', obj.lastName); 
        
    }
    @IsTest
    static void testResponseWrapperParseMethod() {
        String json = '[' +
        '{' +
            '"transactionId":"OCA-000267597",' +
            '"applicationId":"4927-8225-7470-8011",' +
            '"isSuccess":true,' +
            '"reportDetails":{' +
                '"businessNumber":"25131860145"' +
            '},' +
            '"businessOverview":{' +
                '"legalBusinessName":"MACPHAIL HOLDINGS PTY LTD",' +
                '"entityType":"Australian Private Company",' +
                '"companyNumber":"131860145",' +
                '"companyNumberStatus":"Registered",' +
                '"businessNumber":"25131860145",' +
                '"businessNumberStatus":"Active from 25-06-2008",' +
                '"abrAddress":"NSW, 2000 Effective from: 28 Apr 2015",' +
                '"abrAddressState":"NSW",' +
                '"abrAddressPostalCode":"2000",' +
                '"abrAddressEffectiveFrom":"28 Apr 2015",' +
                '"abrAddressEffectiveTo":"",' +
                '"website":"",' +
                '"email":"",' +
                '"previousStateOfNumber":"",' +
                '"previousStateOfRegistration":"",' +
                '"duns":759325319' +
            '},' +
            '"interestedPersons":[' +
                '{' +
                    '"firstName":"MAREE",' +
                    '"middleName":"ELIZABETH",' +
                    '"lastName":"MACPHAIL",' +
                    '"nameUnstructured":"MAREE ELIZABETH MACPHAIL",' +
                    '"roles":"Director, Secretary, Shareholder",' +
                    '"ownership":"100%",' +
                    '"dob":"24-12-1973",' +
                    '"address":{' +
                        '"type":"Physical Address",' +
                        '"number":"19",' +
                        '"street":"Malton Road",' +
                        '"postalCode":"2119",' +
                        '"state":"NSW",' +
                        '"country":"AU",' +
                        '"countryName":"AUSTRALIA",' +
                        '"main":true,' +
                        '"formatted":true,' +
                        '"unformattedAddress":"19 MALTON ROAD, BEECROFT, NSW, 2119, AU"' +
                    '},' +
                    '"country":"AU",' +
                    '"signatory":"Unknown",' +
                    '"idVerification":"Unknown",' +
                    '"proofOfAddress":"Unknown",' +
                    '"pepAndSanctions":"Not Checked",' +
                    '"statusMediaCheck":"Unknown",' +
                    '"locoServices":[],' +
                    '"pcn":"",' +
                    '"id":39361' +
                '}' +
            '],' +
            '"ultimateOwnership":{' +
                '"naturalPeople":[' +
                    '{' +
                        '"firstName":"MAREE",' +
                        '"middleName":"ELIZABETH",' +
                        '"lastName":"MACPHAIL",' +
                        '"nameUnstructured":"MAREE ELIZABETH MACPHAIL",' +
                        '"dob":"24-12-1973",' +
                        '"address":{' +
                            '"type":"Physical Address",' +
                            '"number":"19",' +
                            '"street":"Malton Road",' +
                            '"postalCode":"2119",' +
                            '"state":"NSW",' +
                            '"country":"AU",' +
                            '"countryName":"AUSTRALIA",' +
                            '"main":true,' +
                            '"formatted":true,' +
                            '"unformattedAddress":"19 MALTON ROAD, BEECROFT, NSW, 2119, AU"' +
                        '},' +
                        '"country":"AU",' +
                        '"totalPercentage":"100%",' +
                        '"boPercentage":"100%",' +
                        '"nonBeneficialOwnership":"0%"' +
                    '}' +
                '],' +
                '"holdingEntities":[]' +
            '},' +
            '"flagsToInvestigate":[' +
                '{' +
                    '"colour":"Blue",' +
                    '"name":"MACPHAIL HOLDINGS PTY LTD",' +
                    '"flagDetail":"No GST Registration",' +
                    '"descriptor":"GSTFlag"' +
                '},' +
                '{' +
                    '"colour":"Blue",' +
                    '"name":"MACPHAIL HOLDINGS PTY LTD",' +
                    '"flagDetail":"All possible beneficial owners have been identified.",' +
                    '"descriptor":"uboFlag"' +
                '}' +
            '],' +
            '"status":{' +
                '"statusCode":"SKYC-200",' +
                '"message":"Get App has successfully",' +
                '"severity":"INFO"' +
            '}' +
        '}' +
    ']';
        List<GC_OCA_SKYC_getDataResponseWrapper> parsed = GC_OCA_SKYC_getDataResponseWrapper.parse(json);
        parsed = GC_OCA_SKYC_getDataResponseWrapper.parse(json);
        system.debug('[#] flagsToInvestigate <<< ' + parsed[0].flagsToInvestigate);
        System.assertEquals(1, parsed.size());
        System.assertEquals('OCA-000267597', parsed[0].transactionId);
        System.assertEquals('MACPHAIL HOLDINGS PTY LTD', parsed[0].businessOverview.legalBusinessName);
        System.assertEquals('MAREE', parsed[0].ultimateOwnership.naturalPeople[0].firstName);
        System.assertEquals('100%', parsed[0].ultimateOwnership.naturalPeople[0].totalPercentage);
        System.assertEquals('Blue', parsed[0].flagsToInvestigate[0].colour);
        System.assertEquals('SKYC-200', parsed[0].status.statusCode);
    }
    
    @isTest
    static void testGetDataCallout() {
        Account acc = new Account(Name='Test Account', Account_AR_State__c='IN');
      insert acc;
        
      Online_Credit_Application__c oca = new Online_Credit_Application__c(
         Federal_Tax_ID_Number__c='123456789',
         Account__c=acc.Id
       );
       insert oca;
       Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            First_Name__c = 'John',
            Middle_Name__c = 'A',
            Last_Name__c = 'Doe',
            Business_Name__c = 'Doe Test',
            Co_Applicant_Type__c = 'Individual'
        );
        insert owner;
        OCA_Decision__c decision = new OCA_Decision__c(
          OCA__c = oca.Id,
          ExternalApplicationID__c = '4927-8225-7470-8011'
        );
        insert decision;
        Test.startTest();
        	GC_OCA_SKYC_getDataWrapper.skycGetDataCallout(oca.Id, oca.Name,owner.Id);
        Test.stopTest();
    }
}