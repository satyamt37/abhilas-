@isTest
public with sharing class GC_RR_Web_Enroll_CCID_APITest{
    @isTest static void TestCallout()
    {
        Test.startTest();
    Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
    HttpResponse res = New HttpResponse();
    GC_RR_Web_Enroll_CCID_API.WebResponse response = new GC_RR_Web_Enroll_CCID_API.WebResponse();
        try{
           response=GC_RR_Web_Enroll_CCID_API.getEnrollOrgDetails('1234567');
            //System.assert(response !=null);
            System.assertNotEquals(null, response); 
        }
        catch(Exception e){
            system.debug('Generic Catch Debug');
        }
    Test.stopTest();
    }
    @isTest static void TestCallout2()
    {
        Test.startTest();
    Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest1());
    HttpResponse res = New HttpResponse();
    GC_RR_Web_Enroll_CCID_API.WebResponse response = new GC_RR_Web_Enroll_CCID_API.WebResponse();
        try{
           response=GC_RR_Web_Enroll_CCID_API.getEnrollOrgDetails('1234567');
            //System.assert(response !=null);
            System.assertNotEquals(null, response); 
        }
        catch(Exception e){
            system.debug('Generic Catch Debug');
        }
    Test.stopTest();
    }
    
 @isTest
    static void testGetEnrollOrgDetailsSuccess() {
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name ='RR_HeliosCustomerClientSecret_nonProd';
        properties.Long_Value__c ='testvalue';
        insert properties;
        
        GP_Properties__c propertiesProd = new GP_Properties__c();
        propertiesProd.Name = 'RR_Helios_Customer_Master_ClientSecret';
        propertiesProd.Long_Value__c ='testvalue';    
        insert propertiesProd;
    
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());

        Test.startTest();
        String testCCID = '1234567890';
        GC_RR_Web_Enroll_CCID_API.WebResponse response = GC_RR_Web_Enroll_CCID_API.getEnrollOrgDetails(testCCID);

        Test.stopTest();

        System.assertNotEquals(null, response, 'The Answer should be null');
        System.assertEquals(true, response.isSuccess, 'The Answer should be true');
        
    }

    @isTest
    static void testGetEnrollOrgDetailsFailure() {
         GP_Properties__c properties = new GP_Properties__c();
        properties.Name ='RR_HeliosCustomerClientSecret_nonProd';
        properties.Long_Value__c ='testvalue';
        insert properties;
        
        GP_Properties__c propertiesProd = new GP_Properties__c();
        propertiesProd.Name = 'RR_Helios_Customer_Master_ClientSecret';
        propertiesProd.Long_Value__c ='testvalue';    
        insert propertiesProd;
        
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockfailureTest());

        Test.startTest();

        String testCCID = '2987654321';
        GC_RR_Web_Enroll_CCID_API.WebResponse response = GC_RR_Web_Enroll_CCID_API.getEnrollOrgDetails(testCCID);

        Test.stopTest();

        System.assertNotEquals(null, response, 'The Answer should be null');
        System.assertEquals(false, response.isSuccess, 'The Answer should be false');
        
    }

}