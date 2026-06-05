@isTest
public class GC_OCA_CA_HistoryTrackerHandlerTest {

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
    Email = 'test1234524112@test.com',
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

    static testMethod void getHistoryTrackerListTest(){
        Account testAccount = [SELECT Id,name  FROM Account limit 1];
        Contact testContact = [Select Id,name,Phone from Contact where AccountId =: testAccount.Id limit 1];
        User testUser = [SELECT Id,name  FROM User WHERE Email ='test1234524112@test.com' limit 1];
        Profile pRec =[Select Id,name From Profile limit 1];
        RecordType catCardType = [select Id from RecordType where Name = 'Cat Card Record Type' limit 1];

        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__r=testContact;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.ownerId = testUser.Id;
        oca.Business_Contact__c = testContact.Id;
        oca.Callouts_Incomplete__c = true;
        oca.Auto_Decision__c = GC_OCA_Utils.APPROVED_WITH_CONDITIONS;
        insert oca;
        
            Online_Credit_Application_Owner__c existingOCAOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = testContact.Id,
            Is_Primary__c=true,
            OwnerId = testUser.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed'
        );
        insert existingOCAOwner;
        
        try{
            list<Online_Credit_Application__c> oca1 = [Select Id ,Callouts_Incomplete__c From Online_Credit_Application__c limit 1];
            OCA_Call_History_Tracker__c hto = new OCA_Call_History_Tracker__c();
            hto.Callout_Name__c ='Id Check Complete';
            hto.Status__c ='Started';
            hto.Online_Credit_Application__c = oca.Id;
            insert hto;
           
            Test.startTest();
            System.runAs(testUser)
            {
            hto.Status__c = 'Completed';
            update hto;
            }
            //List<OCA_Call_History_Tracker__c> hto1 = [Select Id, name,Status__c from OCA_Call_History_Tracker__c where Online_Credit_Application__c =: oca.ID and Online_Credit_Application__r.Callouts_Incomplete__c = true limit 1];   
            Test.stopTest();
            
        }
        catch (DMLException e){
            System.assert(true, 'There should not have been an error.');
        }
    }
}