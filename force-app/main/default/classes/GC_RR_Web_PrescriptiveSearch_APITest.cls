@isTest
public with sharing class GC_RR_Web_PrescriptiveSearch_APITest {
   
    @testSetup static void dataSetup(){
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name ='RR_HeliosCustomerClientSecret_nonProd';
        properties.Long_Value__c ='testvalue';
        insert properties;
        
        GP_Properties__c propertiesProd = new GP_Properties__c();
        propertiesProd.Name = 'RR_Helios_Customer_Master_ClientSecret';
        propertiesProd.Long_Value__c ='testvalue';    
        insert propertiesProd;
    }
    
    @isTest static void TestCallout(){ 
        Test.startTest();
        try{
            Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
            HttpResponse res = New HttpResponse();
            GC_RR_Web_PrescriptiveSearch_API.WebResponse response = new GC_RR_Web_PrescriptiveSearch_API.WebResponse();
            response=GC_RR_Web_PrescriptiveSearch_API.SearchOrgDetails('john&co','add1','nsfmgn','ndf','654109','US');
            System.assertNotEquals(null, response);
        }
        catch(Exception e){
            system.debug('Caught Exception');
        }
        Test.stopTest();
    }
    @isTest static void TestCalloutCA(){ 
        Test.startTest();
        try{
            Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
            HttpResponse res = New HttpResponse();
            GC_RR_Web_PrescriptiveSearch_API.WebResponse response = new GC_RR_Web_PrescriptiveSearch_API.WebResponse();
            response=GC_RR_Web_PrescriptiveSearch_API.SearchOrgDetails('john&co','add1','nsfmgn','ndf','654109','CA');
            System.assertNotEquals(null, response);
        }
        catch(Exception e){
            system.debug('Caught Exception');
        }
        Test.stopTest();
    }
    
    @isTest static void TestCallout1()
    {
        Test.startTest();
        try{
            GC_RR_Web_HeliosAPIAuth.getUserIdentityManagementToken();
        }
        catch(Exception e){
            system.debug('Caught Exception');
        }
        Test.stopTest();
    }
    @isTest 
    static void testInstantiateGetOrgDetails() {
        GC_RR_Web_PrescriptiveSearch_API.GetOrgDetails dummy = new GC_RR_Web_PrescriptiveSearch_API.GetOrgDetails();
        System.assertNotEquals(null, dummy);
    }
    @isTest
    static void testSearchOrgDetails_ErrorPathWithCA() {
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockfailureTest());
        
        Test.startTest();
        GC_RR_Web_PrescriptiveSearch_API.WebResponse response = GC_RR_Web_PrescriptiveSearch_API.SearchOrgDetails('InternalErrorTest', '123 Main St', 'Toronto', 'ON', 'M4B1B3', 'CA');
        Test.stopTest();
        
       System.assertEquals(false, response.isSuccess, 'Should trigger the error path');
       System.assertEquals(500, response.statusCode, 'Should capture status code from mock error');
    }
}