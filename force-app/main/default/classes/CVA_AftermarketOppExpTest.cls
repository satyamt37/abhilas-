/*****************************
Author: Twinkle Ambade (Perficient)
Date : 06/07/2022
Description : This is test class for CVA_AftermarketOpportunityExpirationBatch class.
Used in class : CVA_AftermarketOppExpBatch

*******************************/

@isTest
public class CVA_AftermarketOppExpTest {
	public static CVA_AftermarketOppExpBatch nextBatch;

    static testmethod void updateOpportunityTest() {
        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        Account acc1= new Account();  

        acc1.name='Test';
        acc1.CurrencyIsoCode='USD';
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
		acc1.recordTypeId = accRecordTypeId;
        insert acc1;

        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Aftermarket_Opportunity_Record_Type'];

        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '123456';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10;
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid';
        opp.Dealer__c = acc1.Id;
        opp.RecordtypeId = dealerType.Id;
        
        insert opp;
        // to set the Age greater then 120.
        Test.setCreatedDate(opp.Id, DateTime.newInstance(2021,12,12));
       
        Test.startTest();
        CVA_AftermarketOppExpBatch  c = new CVA_AftermarketOppExpBatch();  
        Id jobid = Database.executeBatch(c,200);
        Test.stopTest();

       Opportunity opp1 = [SELECT Id, StageName, Age__c FROM Opportunity LIMIT 1];
        System.assertEquals('Expired', opp1.StageName);
    }


    static testmethod void updateOpportunityBatchSizeTest() {

        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        Account acc1= new Account();  

        acc1.name='Test';
        acc1.CurrencyIsoCode='USD';
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
		acc1.recordTypeId = accRecordTypeId;
        insert acc1;

        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Aftermarket_Opportunity_Record_Type'];

		List<Opportunity> opps = new List<Opportunity>();

        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10;
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid';
        opp.Dealer__c = acc1.Id;
        opp.RecordtypeId = dealerType.Id;

		opps.add(opp);

		Opportunity  opp2= new Opportunity();
        opp2.CS_Transaction_ID__c = '123456';
        opp2.Name = 'New Opportunity';
        opp2.Account= acc1;
        opp2.CloseDate=System.Today()+10;
        opp2.StageName='Dealer Quote';
        opp2.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp2.Down_Payment__c = 'Paid';
        opp2.Dealer__c = acc1.Id;
        opp2.RecordtypeId = dealerType.Id;

		opps.add(opp2);
        
        insert opps;
        // to set the Age greater then 120.
		for(Opportunity oppy : opps){
			Test.setCreatedDate(oppy.Id, DateTime.newInstance(2021,12,12));
		}
       
        Test.startTest();
        CVA_AftermarketOppExpBatch  c = new CVA_AftermarketOppExpBatch();
		c.maxBatchSize = 1;
        Id jobid = Database.executeBatch(c,200);
        Test.stopTest();
		System.assertNotEquals(null, nextBatch);
    }


@isTest

    public static  void schedulerTest() {
        Test.startTest();
        CVA_AftermarketOppExpScheduler scheduler = new CVA_AftermarketOppExpScheduler();
        String sch = '0 48 * * * ?';
        String jobid =  System.schedule('Update Opportunities',sch,scheduler);
        CronTrigger ct = [select id,CronExpression from CronTrigger where id =:jobid];
        System.assertEquals(sch,ct.CronExpression);
        Test.stopTest();

    }
}