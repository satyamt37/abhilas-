@IsTest
public with sharing class GC_CVA_AutoRenewalBatchTest {
    @TestSetup
    static void makeData() {
        GC_CVA_TestUtilities.TestCVAData data = GC_CVA_TestUtilities.generateCvaQuoteTestData();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        for(Opportunity opp : data.opportunities) {
            opp.Renewal__c = true;
            opp.Renewal_Batch_Status__c = 'Created by Automation';
            oppsToUpdate.add(opp);
        }
        update oppsToUpdate;
        
        opportunity Opp = data.opportunities[0];
        Account acc = data.customers[0];

        string quoteRecordtypeid = Quote.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Quote_Type').getRecordTypeId();
        Quote q = new quote();
        q.name = 'test';
        q.opportunityid = opp.id;
        q.recordTypeId = quoteRecordtypeid;
        insert q;
        CVA_Quote_Offer__c o = new CVA_Quote_Offer__c();
        o.name = 'test';
        o.Quote__c = q.Id;
        o.cva_value__c = 1000;
        o.CVA_Customer_Cost__c = 900;
        o.CVA_Discounts_Applied__c = 100;
        insert o;

        GC_CVA_Feature_Active__c lastRun = new GC_CVA_Feature_Active__c(
				Name = 'GC_CVA_AutoRenewalBatch',
				Active__c = true,
				Batch_Run__c = true,
                LastRun__c = Date.today().addDays(-2)
			);
		insert lastRun;
    }

    @IsTest
    public static void testBatchSchedule(){
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, new GC_CVA_AutoRenewalBatch());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }

    @IsTest
    public static void testPricingFailed(){
        Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
        Opportunity opp = [SELECT Id, Renewal_Batch_Status__c FROM Opportunity WHERE RecordTypeId = :recordTypeId LIMIT 1];
        opp.Renewal_Batch_Status__c = 'Pricing Failed';
        update opp;
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, new GC_CVA_AutoRenewalBatch());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }

    @IsTest
    public static void testVertexFailed(){
        Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
        Opportunity opp = [SELECT Id, Renewal_Batch_Status__c FROM Opportunity WHERE RecordTypeId = :recordTypeId LIMIT 1];
        opp.Renewal_Batch_Status__c = 'Vertex Failed';
        opp.Customer_Tax_Rate__c = 0;
        opp.CVA_Install_At_City__c = 'Nashville';
        opp.CVA_Install_At_Country__c = 'US';
        opp.CVA_Install_At_State_Province__c = 'TN';
        opp.CVA_Install_At_Zip_Postal_Code__c = '37206';
        update opp;
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, new GC_CVA_AutoRenewalBatch());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }

    @IsTest
    public static void testDocsFailed(){
        Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
        Opportunity opp = [SELECT Id, Renewal_Batch_Status__c FROM Opportunity WHERE RecordTypeId = :recordTypeId LIMIT 1];
        opp.Renewal_Batch_Status__c = 'Docs Failed';
        update opp;
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, new GC_CVA_AutoRenewalBatch());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }
    
    @IsTest
    public static void testDocusignFailed(){
        Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
        Opportunity opp = [SELECT Id, Renewal_Batch_Status__c FROM Opportunity WHERE RecordTypeId = :recordTypeId LIMIT 1];
        opp.Renewal_Batch_Status__c = 'Docusign Failed';
        update opp;
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, new GC_CVA_AutoRenewalBatch());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }
    
    @IsTest
    public static void testBatchWithOppIdConstructor() {
        Id recordTypeId = Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
        
        Opportunity opp = [SELECT Id FROM Opportunity WHERE RecordTypeId = :recordTypeId AND Renewal__c = true LIMIT 1];
        
        Test.startTest();
        GC_CVA_AutoRenewalBatch batch = new GC_CVA_AutoRenewalBatch(opp.Id);
        Database.executeBatch(batch, 1);
        Test.stopTest();
    }
    

}