@isTest
public class GC_OCA_ScheduleSubmitCalloutTest {
@testSetup
static void setupTestData(){
    Account testAcct = GP_TestData.createTestAccount('Commercial_Account_Type');
    Contact testCont = [Select Id from Contact where AccountId =: testAcct.Id limit 1];
    Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
    User testUsr = new User(
		Username = System.now().millisecond() + 'test12345@test.com',
		ContactId = testCont.Id,
		ProfileId = p.Id,
		Alias = 'test123',
		Email = 'test12345@test.com',
		EmailEncodingKey = 'UTF-8',
		LastName = 'McTesty',
		CommunityNickname = 'test12345',
		TimeZoneSidKey = 'America/Los_Angeles',
		LocaleSidKey = 'en_US',
		LanguageLocaleKey = 'en_US',
        IsActive = true
		);
		Database.insert(testUsr);
  }
    
    static testMethod void GC_OCA_ScheduleSubmitCalloutTest(){
        Account testAccount = [SELECT Id,name  FROM Account limit 1];
        Contact testContact = [Select Id,name,Phone from Contact where AccountId =: testAccount.Id limit 1];
        User testUser = [SELECT Id,name  FROM User limit 1];
        Profile pRec =[Select Id,name From Profile limit 1];
        RecordType catCardType = [select Id from RecordType where Name = 'Cat Card Record Type' limit 1];

        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__r=testContact;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.ownerId = testUser.Id;
        oca.Business_Contact__c = testContact.Id;
        insert oca;
        
        Test.startTest();
        String recId = oca.Id;
        Test.stopTest();
    }

}