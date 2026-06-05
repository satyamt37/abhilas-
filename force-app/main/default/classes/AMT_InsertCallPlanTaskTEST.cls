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


private class AMT_InsertCallPlanTaskTEST {
	
	static testMethod void testCPTriggers() {
		
		Call_Plan__c testCP = new Call_Plan__c();
        // *** 08/20/19 Chetts1 ALM 2613 - Unison Standard User (Sales & Service) Profile name change
        String ProfileName;
        ProfileName = system.label.OEBS_Standard_Users;
    	List<Profile> profId = [select Id from Profile where Name = :ProfileName]; //'Unison Standard User (Sales & Service)'];
		// end changes by Chetts1 ALM 2613
		User testTM = new User(Username = 'test5@testt.com',
							LastName = 'test5last',
							Email = 'test5@testt.com',
							Alias = 'testa5',
							CommunityNickname = 'testnick5',
							TimeZoneSidKey = 'Europe/Amsterdam',
							EmailEncodingKey = 'UTF-8',
							ProfileId = profId[0].Id,
							FederationIdentifier = 'test4',
							LanguageLocaleKey = 'en_US',
							LocaleSidKey = 'nl_NL');
		insert testTM;
		
		Account testAcct = new Account(Name = 'Test Account', Account_Manager__c = testTM.Id, 
    									Cust_Number_of_Contracts__c = 3,
    									Cust_Type_of_Business__c = 'test', 
    									Website = 'testweb',
    									Total_Active_Assets__c = 3,
    									Total_Net_Investment__c = 30000,
    									phone = '88838271',
    									Description = 'test'
    									);
    	insert testAcct;
    	Contact testcontact = new Contact(LastName = 'test', FirstName = 'test', Phone = '8888888', AccountId = testAcct.Id, Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',Contact_Type__c ='Customer',Country_of_Residence__c ='Australia',Contact_Source__c ='Online');
		insert testcontact;
		testCP.Account__c = testAcct.Id;
		testCP.CP_Call_Purpose__c = 'test';
		testCP.Name = 'test';
		testCP.CP_Primary_Stakeholder_Participant__c = testcontact.Id;
		testCP.CP_Meeting_Date_Time__c = datetime.now();
		testCP.CP_Meeting_Location__c = 'test';
		testCP.CP_Primary_Objective1__c = 'test';
		testCP.CP_Primary_Objective2__c = 'test';
		testCP.CP_Primary_Objective3__c = 'test';
		testCP.CP_Primary_Objective4__c = 'test';
		testCP.CP_Primary_Objective5__c = 'test';
		testCP.CP_Cat_Team_Participants__c = 'test';
		testCP.CP_Phone_Number__c = '111666';
		
		Test.startTest();
		insert testCP;
		Test.stopTest();
		
		Account insertedAcct = [select Id, Call_Plan__c from Account where Id =: testAcct.Id];
		//system.assertEquals(true, insertedAcct.Call_Plan__c);
		
		List<Task> insertedTask = [select Id, Call_Plan_Id__c from Task where Call_Plan_Id__c =: testCP.Id];
		//system.assertNotEquals(true, insertedTask.isEmpty());
		
		delete testCP;
		
		List<Task> deletedTask = [select Id, Call_Plan_Id__c from Task where Call_Plan_Id__c =: testCP.Id];
		//system.assertNotEquals(false, deletedTask.isEmpty());	
	}

}