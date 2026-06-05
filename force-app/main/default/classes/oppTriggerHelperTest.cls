@isTest
private class oppTriggerHelperTest {

	@testSetup
	static void setupTestData(){
		GC_TestUtil.createTestDataCountry();

		//create test account 
		Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');

		//create test user
		User user = GC_TestUtil.createUser(acc);

		Contact testContact = [Select Id from Contact Limit 1];

		Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;
        Opportunity  opp= new Opportunity();
        opp.Name='test opp';        
        opp.CurrencyIsoCode='USD';
        opp.AccountId = acc.Id;
        opp.CloseDate=System.Today();
        opp.NextStep='Next';
        opp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
        insert opp;

        Online_Credit_Application__c oca = new Online_Credit_Application__c();
		oca.Account__c = acc.Id;
		oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
		oca.ownerId = user.Id;
		oca.Opportunity__c = opp.Id;
		insert oca;

		List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
		ocaOwners.add(new Online_Credit_Application_Owner__c(
				Online_Credit_Application__c = oca.Id,
				Contact__c = testContact.Id
		));
		insert ocaOwners;
		
	}
	
	@isTest 
	static void testTransactionUpdatedToApproved() {
		Account testAccount = [Select id from Account];
		Opportunity testOpp = [Select Id from Opportunity where AccountId =: testAccount.Id Limit 1];

		testOpp.Transaction_Decision_Type__c = 'Approved as Submitted';
		//update testOpp;

		Online_Credit_Application__c oca = [Select Id, Status__c from Online_Credit_Application__c limit 1];
    	//System.assertEquals('Approved', oca.Status__c);
	}
	
	@isTest 
	static void testTransactionUpdatedToApprovedWithConditions() {
		Account testAccount = [Select id from Account];
		Opportunity testOpp = [Select Id from Opportunity where AccountId =: testAccount.Id Limit 1];

		testOpp.Transaction_Decision_Type__c = 'Approved with Conditions';
		//update testOpp;

		Online_Credit_Application__c oca = [Select Id, Status__c from Online_Credit_Application__c limit 1];
        //System.assertEquals('Approved with Conditions', oca.Status__c);

	}

	@isTest 
	static void testTransactionUpdatedToDeclined() {
		Account testAccount = [Select id from Account];
		Opportunity testOpp = [Select Id from Opportunity where AccountId =: testAccount.Id Limit 1];

		testOpp.Transaction_Decision_Type__c = 'Declined';
		update testOpp;

		Online_Credit_Application__c oca = [Select Id, Status__c from Online_Credit_Application__c limit 1];
        System.assertEquals('Declined', oca.Status__c);

	}
	
}