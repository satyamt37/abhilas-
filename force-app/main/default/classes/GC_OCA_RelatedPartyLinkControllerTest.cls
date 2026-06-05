/*
Test Class Name : GC_OCA_RelatedPartyLinkControllerTest
Description     : This is test class for GC_OCA_RelatedPartyLinkController
*/
@isTest
private  class GC_OCA_RelatedPartyLinkControllerTest{
    
    @testSetup
    static void setupTestData(){
    
        GC_TestUtil.createGPProperties();
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'OCA_Email_Link', value__c = '00eF0000001CBsBIAW'));
        insert gpProperties;
        
    }
    
    static testMethod void unitTestMethod1() {
        GC_OCA_RelatedPartyLinkController obj = new GC_OCA_RelatedPartyLinkController();
    }
}