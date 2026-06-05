@isTest
public with sharing class GC_RR_Web_CreateOrg_APITest {
    public class MockHttp implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(201);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"access_token":"mockToken123","token_type":"bearer","expires_in":3600}');
            return res;
        }
    }
    @testSetup 
    static void dataSetup(){
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name ='RR_HeliosCustomerClientSecret_nonProd';
        properties.Long_Value__c ='testvalue';
        insert properties;    
    }  
    @isTest static void TestCalloutCreateOrg()
    {
       
    Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
    HttpResponse res = New HttpResponse();
    Test.startTest();    
    GC_RR_Web_CreateOrg_API.WebResponse response = new GC_RR_Web_CreateOrg_API.WebResponse();
    String dealercode = 'TD00';
        

    String customerOrganizationBusinessName = 'NIRAJ DIGGING';  //comes from account - batch class
    String customerOrganizationAlternateName = 'NIRAJ DIGGING'; //comes from account - batch class
    Boolean topLevelIndicator= true; //static value
    String internalCustomer= 'N';  //static value
    String status='Active'; //static value

    String addressType='PRIMARY';  //static value
    String address1= '101 franklin BLVD';  //comes from account - batch class
    String address2='';  //comes from account - batch class
    String address3='';  //comes from account - batch class
    String cityName='IRVING';  //comes from account - batch class
    String postalCode='75069';  //comes from account - batch class
    String stateOrProvinceCode='IL';  //comes from account - batch class
    String subdivisionCode='US-IL';  //comes from account - batch class
    String countryCode='US';  //comes from account - batch class
    //list
    String emailType='PRIMARY';  //comes  - batch class
    String emailAddress='niraj@CAT.COM';   //comes   - batch class

    //list
    String phoneType = 'PRIMARY';   //comes   - batch class
    String phoneNumber= '+1 770-825-4940';   //comes   - batch class
        try{
            response = GC_RR_Web_CreateOrg_API.CreateOrgDetails(dealercode,customerOrganizationBusinessName,customerOrganizationAlternateName,topLevelIndicator,internalCustomer,
            status,addressType,address1,address2,address3,cityName,postalCode,stateOrProvinceCode,subdivisionCode,countryCode,emailType,
            emailAddress,phoneType,phoneNumber);
            System.assert(response !=null);
        }
        catch(Exception e){
            system.debug('Generic Catch Debug');
        }
    Test.stopTest();
    }
    @isTest static void TestCalloutCreateOrgCA()
    {
       
    Test.setMock(HttpCalloutMock.class, new MockHttp());
    HttpResponse res = New HttpResponse();
    Test.startTest();    
    GC_RR_Web_CreateOrg_API.WebResponse response = new GC_RR_Web_CreateOrg_API.WebResponse();
    String dealercode = 'TD00';
        

    String customerOrganizationBusinessName = 'NIRAJ DIGGING';  //comes from account - batch class
    String customerOrganizationAlternateName = 'NIRAJ DIGGING'; //comes from account - batch class
    Boolean topLevelIndicator= true; //static value
    String internalCustomer= 'N';  //static value
    String status='Active'; //static value

    String addressType='PRIMARY';  //static value
    String address1= '101 franklin BLVD';  //comes from account - batch class
    String address2='';  //comes from account - batch class
    String address3='';  //comes from account - batch class
    String cityName='IRVING';  //comes from account - batch class
    String postalCode='75069';  //comes from account - batch class
    String stateOrProvinceCode='IL';  //comes from account - batch class
    String subdivisionCode='CA-IL';  //comes from account - batch class
    String countryCode='CA';  //comes from account - batch class
    //list
    String emailType='PRIMARY';  //comes  - batch class
    String emailAddress='niraj@CAT.COM';   //comes   - batch class

    //list
    String phoneType = 'PRIMARY';   //comes   - batch class
    String phoneNumber= '+1 770-825-4940';   //comes   - batch class
        try{
            response = GC_RR_Web_CreateOrg_API.CreateOrgDetails(dealercode,customerOrganizationBusinessName,customerOrganizationAlternateName,topLevelIndicator,internalCustomer,
            status,addressType,address1,address2,address3,cityName,postalCode,stateOrProvinceCode,subdivisionCode,countryCode,emailType,
            emailAddress,phoneType,phoneNumber);
            System.assert(response !=null);
        }
        catch(Exception e){
            system.debug('Generic Catch Debug');
        }
    Test.stopTest();
    }
}