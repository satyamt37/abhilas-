@isTest
public with sharing class GC_RR_PCC_ControllerTest {
    
    @testSetup
    static void setup() {
        // Insert a TA_Country__c record
        TA_Country__c country = new TA_Country__c(
            Name = 'United States',
            Country_Code__c = 'US',
            GP_Currency_Code__c = 'USD',
            GC_RR_Enable_PCC_Enrollment_API__c = true
        );
        insert country;
        
        
    }
    @isTest
    static void testCheckCountryConfig_Valid() {
        Test.startTest();
        TA_Country__c result = GC_RR_PCC_Controller.checkCountryConfig('US');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Expected a country record');
        System.assertEquals('US', result.Country_Code__c);
    }
    
    @isTest
    static void testCheckCountryConfig_NotFound() {
        Test.startTest();
        TA_Country__c result = GC_RR_PCC_Controller.checkCountryConfig('ZZ'); // Assuming 'ZZ' does not exist
        Test.stopTest();
        
        System.assertEquals(null, result, 'Expected null for unknown country');
    }
    
    @isTest
    static void testGrabCountryCode_Valid() {
        Test.startTest();
        CVR_API_Settings__mdt result = GC_RR_PCC_Controller.grabCountryCode('United');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Expected a metadata record');
    }
    
    @isTest
    static void testGrabCountryCode_NotFound() {
        Test.startTest();
        CVR_API_Settings__mdt result = GC_RR_PCC_Controller.grabCountryCode('Neverland');
        Test.stopTest();
        
        System.assertEquals(null, result, 'Expected null for non-existing metadata');
    }
    
    @isTest
    static void testCheckCountryConfig_ExceptionHandling() {
        Test.startTest();
        TA_Country__c result = GC_RR_PCC_Controller.checkCountryConfig(null);
        Test.stopTest();
        
        System.assertEquals(null, result, 'Expected null when input is null');
    }
    
    @isTest
    static void testGrabCountryCode_ExceptionHandling() {
        Test.startTest();
        CVR_API_Settings__mdt result = GC_RR_PCC_Controller.grabCountryCode(null);
        Test.stopTest();
        
        System.assertEquals(null, result, 'Expected null when input is null');
    }
    @isTest
    static void testGrabCountryCode_NOcountry() {
        Test.startTest();
        CVR_API_Settings__mdt result = GC_RR_PCC_Controller.grabCountryCode('CO_USA');
        Test.stopTest();
        
    }
}