@isTest
public class withoutSharingUtilityTestClass {
	@isTest
    public static void shareAccountRecordTest(){
        GP_TEstdata.addPortalManagerOverageIDForTests();    
        Account acct1 = GP_TEstdata.createTestAccount('Commercial_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct1.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest1',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        
        withoutSharingUtility.shareAccountRecord(user.id,new List<id>{acct1.Id});
        List<AccountShare> accShareList = [SELECT Id,AccountId,UserOrGroupId FROM AccountShare WHERE UserOrGroupId =: user.Id];
        System.assertEquals(1, accShareList.size());
    }
}