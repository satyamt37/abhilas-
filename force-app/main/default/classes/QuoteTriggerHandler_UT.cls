/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class QuoteTriggerHandler_UT {

	static testMethod void testKCPonQuote() {
		KCP_Activity_Plan__c testKcpPlan = utilTestCRMService.createUpdateKCPActivitiesPlan('Quote');
		KCP_Target__c testKcpTarget = new  KCP_Target__c (KCP_Activity_Plan__c = testKcpPlan.Id, Cycle_Time__c = 3, Percentage_Target__c = 0.9, Office__c = 'China');
		list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
		insert testKcpTarget;
		KCP_Target__c testKcpTarget2 = new  KCP_Target__c (KCP_Activity_Plan__c = testKcpPlan.Id, Cycle_Time__c = 4, Percentage_Target__c = 0.9, Office__c = 'Japan');
		insert testKcpTarget2;
		system.debug('kcp plan = ' + testKcpPlan.Case_Type__c);
		system.debug('kcp target ' + testKcpTarget.Office__c);
		Account testAccount = utilTestCRMService.createAccount('test account', 'USD');
		Account testDealer = utilTestCRMService.createDealer();
		//UserRole userRole1 = utilTestCRMService.createRole('Manager All', null);
		Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
		User testUser = new User(Alias = 'standt', Email='standarduser@testorg.com', 
						EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
						LocaleSidKey='en_US', ProfileId = p.Id, FederationIdentifier = 'lalala', 
						TimeZoneSidKey='America/Los_Angeles', UserName='tester@testorg.com');
		testUser.FPD_Division__c = 'AP';
		testUser.FPD_Office__c = 'China';
		insert testUser;
		
		Opportunity testOpp = new Opportunity (Name = 'Test Opp');
		testOpp.AccountId = testAccount.Id;
		testOpp.RecordTypeId = OpportunityRecordType[0].Id;//standard Opportunity Record Type
		testOpp.Amount = 300;
		testOpp.CloseDate = Date.TODAY();
		testOpp.CurrencyIsoCode = 'USD';
		testOpp.StageName = 'Opportunity';
		//testOpp.ForecastCategory = 'Pipeline';
		testOpp.Dealer__c = testDealer.Id;
		testOpp.Opportunity_External_ID__c = '1234';
		
		insert testOpp;
		
		test.startTest();
			system.runAs(testUser){
				Quote testQuote = new Quote (Name = 'test quote', OpportunityId = testOpp.Id);
				insert testQuote;
				Quote newQuote = [select Id, Name, FPD_Office__c, FPD_Division__c, KCP_Target__c from Quote where Name = 'test Quote'];
				system.assertEquals(3, newQuote.KCP_Target__c);
				if (newQuote != null){
					system.debug('Division is: ' + newQuote.FPD_Division__c);
					system.debug('Office is: ' + newQuote.FPD_Office__c);
					system.debug('Target is: ' + newQuote.KCP_Target__c);
				}
				newQuote.FPD_Office__c = 'Japan';
				update newQuote;
				Quote updatedQuote = [select Id, Name, FPD_Office__c, FPD_Division__c, KCP_Target__c from Quote where Name = 'test Quote'];
				system.assertEquals(4, updatedQuote.KCP_Target__c);
				
			}
		test.stopTest();
	}
}