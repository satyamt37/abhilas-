@isTest
public class MCF_Rate_Limit_UtilityTest{  
    @isTest
    static void testRequestLogExceedsLimit() {
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'US (+1)',
            MobilePhone = '9545772544'
        );
        insert contact;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            Business_Division__c = 'Support'
            
        );
        insert user1;
        system.runAs(user1){
        Test.startTest();
        Id recTypeId = [select Id,DeveloperName from RecordType where DeveloperName = 'Rate_Limit' Limit 1].Id;
        Integer maxLimit = 5;
        Integer timeWindow = 60;
        Datetime currentTime = Datetime.now();
        List<Integration_Logs__c> logs = new List<Integration_Logs__c>();
        for (Integer i = 0; i < maxLimit; i++) {
            Integration_Logs__c log = new Integration_Logs__c();
            log.RecordTypeId = recTypeId;
            logs.add(log);
        }
        insert logs;
       
        /*for (Integer i = 0; i < logs.size(); i++) {
            Test.setCreatedDate(logs[i].Id, currentTime.addSeconds(-i * 10)); // Spread logs within a 60-second window
        }*/

        Boolean exceedsLimit = MCF_Rate_Limit_Utility.requestLogExceedsLimit();
        Test.stopTest();
        System.assertEquals(true, exceedsLimit);}
    }
    @isTest
    static void testRequestLogDoesNotExceedLimit() {
       Id recTypeId = [select Id,DeveloperName from RecordType where DeveloperName = 'Rate_Limit' Limit 1].Id;
	    
        List<Integration_Logs__c> logs = new List<Integration_Logs__c>();
        for (Integer i = 0; i < 3; i++) {
            Integration_Logs__c log = new Integration_Logs__c();
            log.RecordTypeId = recTypeId;
            logs.add(log);
        }
        insert logs;
        
        Test.startTest();
        Boolean exceedsLimit = MCF_Rate_Limit_Utility.requestLogExceedsLimit();
        Test.stopTest();
        System.assertEquals(false, exceedsLimit);
        
    }

}