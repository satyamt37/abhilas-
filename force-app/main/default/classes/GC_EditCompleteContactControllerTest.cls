/*<!--
- @author  CAT FI Perficient
- @date    12 JAN 2022
- @group 
-
- @description
- This is test class used for Pending Transaction Details
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 12 JAN 2022     CAT FI Perficient(Prajakta Themdeo)     Initial Creation 
-->*/
@isTest
public class GC_EditCompleteContactControllerTest {
    @TestSetup
    static void setupTestData() {
        
        Id commercialRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Commercial Account Type').getRecordTypeId();
        Id prospectRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId();
        Id dealerRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Dealer Account Type').getRecordTypeId();
        
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175301',
            CCAN__c = '1234478899874501',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13201',
            Cust_Type_of_Business__c='F',
            RecordTypeId = commercialRecordType,
            Dealer_Account_Type__c = 'US INITECH IB DIGITAL1',
            Source__c='US',
            Name='John World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        accList.add(acct1);
        
        Account acct2 = new Account(
            AccountNumber = '86753091175302',
            CCAN__c = '1234478899874502',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13202',
            Cust_Type_of_Business__c='F',
            RecordTypeId = prospectRecordType,
            Dealer_Account_Type__c = 'US INITECH IB DIGITAL2',
            Source__c='US',
            Name='Jony World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        accList.add(acct2);
        
        Account acct3 = new Account(
            AccountNumber = '86753091175303',
            CCAN__c = '1234478899874503',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13203',
            Cust_Type_of_Business__c='F',
            RecordTypeId = dealerRecordType,
            Dealer_Account_Type__c = 'US INITECH IB DIGITAL3',
            Source__c='US',
            Name='Joe World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        accList.add(acct3);
        insert accList; 
        
        List<Contact> conList=new List<Contact>();
        Contact contact1 = new Contact(
            AccountId = accList[0].id,
            FirstName =  'Tony',
            LastName = 'Stark',
            Email = 'a' + Math.random() + '@example.com',
            Description = '',
            MobilePhone = '9545772544',
            Mobile_Country_Code__c = 'IN (+91)',
            Phone = '9545772544'
        );
        conList.add(contact1);
        
        Contact contact2 = new Contact(
            AccountId = accList[1].id,
            FirstName =  'Tony',
            LastName = 'Stark',
            Email = 'a' + Math.random() + '@example.com',
            Description = '',
            MobilePhone = '9545772544',
            Mobile_Country_Code__c = 'IN (+91)',
            Phone = '9545772544'
        );
        conList.add(contact2);
        
        Contact contact3 = new Contact(
            AccountId = accList[2].id,
            FirstName =  'Tony',
            LastName = 'Stark',
            Email = 'a' + Math.random() + '@example.com',
            Description = '',
            MobilePhone = '9545772544',
            Mobile_Country_Code__c = 'IN (+91)',
            Phone = '9545772544'
        );
        conList.add(contact3);
        
        //Contacts which are not associated with any user
        Contact contact4 = new Contact(
            AccountId = accList[0].id,
            FirstName =  'Tony',
            LastName = 'Stark',
            Email = 'a' + Math.random() + '@example.com',
            Description = '',
            MobilePhone = '9545772544',
            Mobile_Country_Code__c = 'IN (+91)',
            Phone = '9545772544'
        );
        conList.add(contact4);
        
        Contact contact5 = new Contact(
            AccountId = accList[1].id,
            FirstName =  'Tony',
            LastName = 'Stark',
            Email = 'a' + Math.random() + '@example.com',
            Description = '',
            MobilePhone = '9545772544',
            Mobile_Country_Code__c = 'IN (+91)',
            Phone = '9545772544'
        );
        conList.add(contact5);
        
        Contact contact6 = new Contact(
            AccountId = accList[2].id,
            FirstName =  'Tony',
            LastName = 'Stark',
            Email = 'a' + Math.random() + '@example.com',
            Description = '',
            MobilePhone = '9545772544',
            Mobile_Country_Code__c = 'IN (+91)',
            Phone = '9545772544'
        );
        conList.add(contact6);
        insert conList;
        
        String username1 = 'a' + Math.random() + '@example.com'; 
        String username2 = 'b' + Math.random() + '@example.com';
        String username3 = 'c' + Math.random() + '@example.com';
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        List<User> userList=new List<User>();
        User user1 = new User(
            ContactId = conList[0].Id,
            Username = username1,
            isActive = true,
            Email = 'bob1@example.com',
            MobilePhone = '9545772544',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username1,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'en_IN',
            FPD_Division__c = 'Support',
            Business_Division__c = 'Support'
            
        );
        userList.add(user1);
        
        User user2 = new User(
            ContactId = conList[1].Id,
            Username = username2,
            isActive = true,
            Email = 'bob2@example.com',
            MobilePhone = '9545772544',
            FederationIdentifier = username2,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username2,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'en_IN',
            FPD_Division__c = 'Support',
            Business_Division__c = 'Support'            
        );
        userList.add(user2);
        
        User user3 = new User(
            ContactId = conList[2].Id,
            Username = username3,
            isActive = true,
            Email = 'bob3@example.com',
            MobilePhone = '9545772544',
            FederationIdentifier = username3,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username3,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'en_IN',
            FPD_Division__c = 'Support',
            Business_Division__c = 'Support'
        );
        userList.add(user3);
        insert userList;
        
    }
    
    static testMethod void getDescriptionInfo() {
        List<Contact> contactList = [Select id, Name, Account.RecordType.DeveloperName From Contact];
        List<Account> accountList = [Select id, Name, GC_Record_Type__c From Account];
        Test.startTest();
        String description1 = GC_EditCompleteContactController.getContactDescriptionInfo(contactList[0].id);
        String description2 = GC_EditCompleteContactController.getContactDescriptionInfo(contactList[1].id);
        String description3 = GC_EditCompleteContactController.getContactDescriptionInfo(contactList[2].id);
        
        String description4 = GC_EditCompleteContactController.getContactDescriptionInfo(contactList[3].id);
        String description5 = GC_EditCompleteContactController.getContactDescriptionInfo(contactList[4].id);
        String description6 = GC_EditCompleteContactController.getContactDescriptionInfo(contactList[5].id);
        
        Test.stopTest();
        System.assert(description1 != null);
        System.assert(description2 != null);
        System.assert(description3 != null);
        
        System.assert(description4 != null);
        System.assert(description5 != null);
        System.assert(description6 != null);
    }
    
    static testMethod void updateUserInfo() {
        List<Contact> contactList = [Select id, FirstName From Contact];   
        List<User> userList = [SELECT ID, Email, FirstName FROM User WHERE Email = 'bob1@example.com'];
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs (thisUser) {
            Test.startTest();
            GC_EditCompleteContactController.updateUserDetails(contactList[0].id);
            Test.stopTest();
            //System.assertEquals(userList[0].FirstName,contactList[0].FirstName);
        }    
    }
}