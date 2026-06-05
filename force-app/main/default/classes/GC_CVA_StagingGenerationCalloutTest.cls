@isTest
public with sharing class GC_CVA_StagingGenerationCalloutTest {
    @isTest
    public static void testUpdateCVAEBSStaging() {
        CVA_Generation_Table__c genRecord = new CVA_Generation_Table__c();
        genRecord.Serial_Prefix__c = 'ABC';
            genRecord.Gen_1__c = '1';
            genRecord.Gen_2__c = '350';
            genRecord.Gen_3__c = '461';
            genRecord.Gen_4__c = '701';
            insert genRecord;

        
        CVA_EBS_Staging__c cvaEbsStaging = new CVA_EBS_Staging__c();
            insert cvaEbsStaging;

        
        Test.startTest();
        GC_CVA_StagingGenerationCallout.updateCVAEBSStaging('ABC105', cvaEbsStaging.Id);
        Test.stopTest();

        
        CVA_EBS_Staging__c updatedCvaEbsStaging = [SELECT Id, Generation__c FROM CVA_EBS_Staging__c WHERE Id = :cvaEbsStaging.Id WITH SECURITY_ENFORCED];

        System.assertEquals('Gen 1', updatedCvaEbsStaging.Generation__c);
    }
    
    @isTest
    public static void testUpdateCVAEBSStagingGen2() {
        CVA_Generation_Table__c genRecord = new CVA_Generation_Table__c();
        genRecord.Serial_Prefix__c = 'ABC';
            genRecord.Gen_1__c = '1';
            genRecord.Gen_2__c = '350';
            genRecord.Gen_3__c = '461';
            genRecord.Gen_4__c = '701';
            insert genRecord;

        
        CVA_EBS_Staging__c cvaEbsStaging = new CVA_EBS_Staging__c();
            insert cvaEbsStaging;

        
        Test.startTest();
        GC_CVA_StagingGenerationCallout.updateCVAEBSStaging('ABC405', cvaEbsStaging.Id);
        Test.stopTest();

        
        CVA_EBS_Staging__c updatedCvaEbsStaging = [SELECT Id, Generation__c FROM CVA_EBS_Staging__c WHERE Id = :cvaEbsStaging.Id WITH SECURITY_ENFORCED];

        System.assertEquals('Gen 2', updatedCvaEbsStaging.Generation__c);
    }
    
    @isTest
    public static void testUpdateCVAEBSStagingException() {
        CVA_Generation_Table__c genRecord = new CVA_Generation_Table__c();
        genRecord.Serial_Prefix__c = 'ABC';
            genRecord.Gen_1__c = '1';
            genRecord.Gen_2__c = '350';
            genRecord.Gen_3__c = '461';
            genRecord.Gen_4__c = '701';
            insert genRecord;

        
        CVA_EBS_Staging__c cvaEbsStaging = new CVA_EBS_Staging__c();
            insert cvaEbsStaging;

        
        Test.startTest();
        try {
        GC_CVA_StagingGenerationCallout.updateCVAEBSStaging(null, cvaEbsStaging.Id);
        Test.stopTest();
        } catch (Exception ex) {
            System.debug(ex.getMessage());
        }
        CVA_EBS_Staging__c updatedCvaEbsStaging = [SELECT Id, Generation__c FROM CVA_EBS_Staging__c WHERE Id = :cvaEbsStaging.Id WITH SECURITY_ENFORCED];

        System.assertEquals('Gen 1', updatedCvaEbsStaging.Generation__c,'Catch');
    }
     @isTest
    public static void testUpdateCVAEBSStagingCatch() {
        CVA_Generation_Table__c genRecord = new CVA_Generation_Table__c();
        genRecord.Serial_Prefix__c = 'ABC';
            genRecord.Gen_1__c = '1';
            genRecord.Gen_2__c = '350';
            genRecord.Gen_3__c = '461';
            genRecord.Gen_4__c = '701';
            insert genRecord;
        
        CVA_EBS_Staging__c cvaEbsStaging = new CVA_EBS_Staging__c();
            insert cvaEbsStaging;

        
        Test.startTest();
        GC_CVA_StagingGenerationCallout.updateCVAEBSStaging('ABC705', cvaEbsStaging.Id);
        Test.stopTest();

        
        CVA_EBS_Staging__c updatedCvaEbsStaging = [SELECT Id, Generation__c FROM CVA_EBS_Staging__c WHERE Id = :cvaEbsStaging.Id WITH SECURITY_ENFORCED];

        System.assertEquals('Gen 4', updatedCvaEbsStaging.Generation__c,'Catch');
    }
}