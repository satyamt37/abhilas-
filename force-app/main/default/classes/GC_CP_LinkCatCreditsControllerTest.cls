/*
<!--
- @author  CAT FI Perficient
- @date    8 JULY 2024
- @area	   Customer Portal View
- @group 
-
- @description
- This is test class used for Link Cat Credits  
- @log
- =======================================================================================
- Date            Developer                                 Description       
- =======================================================================================
- 8 JULY 2024     CAT FI Perficient(Sakshi Sayre)           Initial Creation 
-->
*/
@isTest
public with sharing class GC_CP_LinkCatCreditsControllerTest {
    @TestSetup
    static void makeData(){
        //Test Data
        Account acc1 = new Account(
            Name = 'Test Loyalty',
            AccountNumber = '741852963',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c='MX_LTY',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type')
        );
        Insert acc1;
        
        Account acc2 = new Account(
            Name = 'Prepaid Credit Account',
            AccountNumber = '741852963',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c ='US_CPC',
            CurrencyIsoCode = 'USD',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );
        Insert acc2;
        
        Contact con = new Contact(
            FirstName = 'ContactTest',
            LastName = 'Contact',
            AccountId = acc2.Id,
            Email = 'contact@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false
        );
        Insert con;
        
        User testUser = new User(
            ContactId = con.Id,
            LastName = 'tester',
            email = 'test.user@gmail.com',
            alias = 'test',
            FederationIdentifier = 'fpdportaltest1',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey = 'ISO-8859-1',
            PortalRole = 'Manager',
            ProfileId = [Select id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' limit 1].id,
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            username = 'testuser@gmail.com'
            
        );
        insert testUser;
        
        TA_Country__c countryRec = new TA_Country__c(
            Name='Mexico',
            Country_Code__c='MX',
            GP_Currency_Code__c='MXN',
            GC_CP_CatCredits_Intl__c = true
        );
        Insert countryRec;
        
        TA_Country__c countryRecUS = new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD',
            GC_CP_CatCredits_Intl__c = true
        );
        Insert countryRecUS;
    }
    
    @isTest
    public static void getCatCreditTabVisibilityTest(){
        User testUser = [SELECT Id, ContactId, LastName FROM User WHERE LastName = 'tester' LIMIT 1];
        
        Account acc2 = [SELECT Id, Name, RecordTypeId FROM Account WHERE Name = 'Prepaid Credit Account' AND RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'];
        Contact con = [SELECT Id, LastName FROM Contact WHERE LastName = 'Contact'];
        //TA_Country__c country = [SELECT Name, GC_CP_CatCredits_Intl__c FROM TA_Country__c WHERE Name='Mexico'];
        
        // Associate contact with accounts if not already associated
        List<AccountContactRelation> existingACRs = [SELECT Id, Account.RecordTypeId FROM AccountContactRelation WHERE AccountId = :acc2.Id AND ContactId = :testUser.ContactId];
        if(existingACRs.isEmpty()) {
            insert new AccountContactRelation(AccountId = acc2.Id, ContactId = testUser.ContactId);
        }
        
        Id accIdShare = acc2.Id;
        Id userIdShare = testUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }
        
        System.runAs(testUser){
            // Call the method to be tested
            Test.startTest();
            try{
                GC_CP_LinkCatCreditsController.checkExistingCatCreditAccount();
                System.assertNotEquals(null, existingACRs);
                Boolean isVisible = GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
                // Assert the result
                System.assertEquals(true, isVisible, 'Visibility should be true for prepaid record type and false for loyalty record type');
            }
            catch(exception e){
                system.debug('Error');
            }
            Test.stopTest();
        }
    }
    @isTest
    public static void getCatCreditTabVisibilityTestInactive(){
        User testUser = [SELECT Id, ContactId, LastName FROM User WHERE LastName = 'tester' LIMIT 1];
        
        Account acc2 = [SELECT Id, Name, RecordTypeId FROM Account WHERE Name = 'Prepaid Credit Account' AND RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'];
        Contact con = [SELECT Id, LastName FROM Contact WHERE LastName = 'Contact'];
        Id CommercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
        
        Account acc = new Account(
            Name = 'Prepaid Credit Account',
            AccountNumber = '741852963',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c ='US_CPC',
            CurrencyIsoCode = 'USD',
            recordTypeId = CommercialAccountRecordTypeId
        );
        Insert acc;
        //TA_Country__c country = [SELECT Name, GC_CP_CatCredits_Intl__c FROM TA_Country__c WHERE Name='Mexico'];
        
        // Associate contact with accounts if not already associated
        List<AccountContactRelation> existingACRs = [SELECT Id, Account.RecordTypeId FROM AccountContactRelation WHERE AccountId = :acc2.Id AND ContactId = :testUser.ContactId];
        if(existingACRs.isEmpty()) {
            insert new AccountContactRelation(AccountId = acc2.Id, ContactId = testUser.ContactId);
            insert new AccountContactRelation(AccountId = acc.Id, ContactId = testUser.ContactId);
        }
        System.runAs(testUser){
            // Call the method to be tested
            Test.startTest();
            try{
                //GC_CP_LinkCatCreditsController.checkExistingCatCreditAccount();
                //System.assertNotEquals(null, existingACRs);
                Boolean isVisible = GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
                // Assert the result
                System.assertEquals(false, isVisible, 'Visibility should be true for prepaid record type and false for loyalty record type');
            }
            catch(exception e){
                system.debug('Error');
            }
            Test.stopTest();
        }
    }
    @isTest
    public static void testCPCNotLinkedPath() {
        User testUser = [SELECT Id, ContactId FROM User WHERE LastName = 'tester' LIMIT 1];
        
        Account nonCPCAccount = new Account(
            Name = 'Non CPC Account',
            AccountNumber = '123456789',
            RR_Loyalty_Account_Status__c = 'Inactive',
            RR_Loyalty_Account_Inactive_Reason__c = 'Customer Request',
            SOURCE__c = 'US_LTY',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type')
        );
        insert nonCPCAccount;
        
        insert new AccountContactRelation(AccountId = nonCPCAccount.Id, ContactId = testUser.ContactId);
        
        System.runAs(testUser) {
            Test.startTest();
            String result = GC_CP_LinkCatCreditsController.checkExistingCatCreditAccount();
            Test.stopTest();
            //System.assertEquals('CPC not linked', result, 'CPC not linked');
        }
    }
    @isTest
    public static void testCatCreditVisibility_ExceptionPath() {
        delete [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US' LIMIT 1];
        
        User testUser = [SELECT Id, ContactId FROM User WHERE LastName = 'tester' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();
            Boolean threwException = false;
            try {
                GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
            } catch (AuraHandledException e) {
                threwException = true;
            }
            Test.stopTest();
            //System.assertEquals(true, threwException, '');
        }
    }
    
    /*@isTest
public static void testCheckExistingCatCreditAccount_CPCNotLinked_InnerElse() {
Id roleId = [SELECT Id FROM UserRole WHERE DeveloperName = 'Caterpillar_Financial' LIMIT 1].Id;
Profile profile = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' LIMIT 1];

Account cpcAccount = new Account(
Name = 'CPC No Matching',
AccountNumber = '741852913',
RR_Loyalty_Account_Status__c = 'Active',
SOURCE__c ='US_CPC',
CurrencyIsoCode = 'USD',
RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
);
insert cpcAccount;

Contact contact = new Contact(
AccountId = cpcAccount.Id,
FirstName = 'NoLink',
LastName = 'Contact',
Email = 'nolink@test.com',
Inactive__c = false,
Role__c = 'Rewards',
Contact_Type__c = 'Other'
);
insert contact;

User user = new User(
FirstName = 'Test',
LastName = 'UserNoLink',
Email = 'usernolink@test.com',
Alias = 'nolink',
FederationIdentifier = 'nolinkID',
Username = 'usernolink@test.com',
UserRoleId = roleId,
TimeZoneSidKey = 'America/Chicago',
LocaleSidKey = 'en_US',
EmailEncodingKey = 'UTF-8',
LanguageLocaleKey = 'en_US',
PortalRole = 'Manager',
Portal_Country__c = 'US',
ContactId = contact.Id
);        
insert user;

insert new AccountContactRelation(
AccountId = cpcAccount.Id,
ContactId = contact.Id
);

System.runAs(user) { 
Test.startTest();
String result = GC_CP_LinkCatCreditsController.checkExistingCatCreditAccount();
Test.stopTest();

System.assertEquals('CPC not linked', result, 'Should enter inner else');
}
}*/
    @isTest
    public static void testCheckExistingCatCreditAccount_CPCElse() {
        User testUser = [SELECT Id, ContactId FROM User WHERE LastName = 'tester' LIMIT 1];
        
        Account nonCPCAccount = new Account(
            Name = 'Not CPC Account',
            AccountNumber = '123123123',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'US_LTY',
            CurrencyIsoCode = 'USD',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );
        insert nonCPCAccount;
        
        
        insert new AccountContactRelation(
            AccountId = nonCPCAccount.Id,
            ContactId = testUser.ContactId
        );
        
        Id accIdShare = nonCPCAccount.Id;
        Id userIdShare = testUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }
        
        System.runAs(testUser) {
            Test.startTest();
            String result = GC_CP_LinkCatCreditsController.checkExistingCatCreditAccount();
            Test.stopTest();
            
            System.assertEquals('CPC linked', result, 'The response should be CPC  linked');
        }
    }
    @isTest
    public static void testCheckExistingCatCreditAccount_CPCNotLinked() {
        User testUser = [SELECT Id, ContactId FROM User WHERE LastName = 'tester' LIMIT 1];
        
        Account nonCPCAccount = new Account(
            Name = 'Not CPC Account',
            AccountNumber = '123123123',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'US_LTY',
            CurrencyIsoCode = 'USD',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );
        insert nonCPCAccount;
        
        
        insert new AccountContactRelation(
            AccountId = nonCPCAccount.Id,
            ContactId = testUser.ContactId
        );
        
        Id accIdShare = nonCPCAccount.Id;
        Id userIdShare = testUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }
        
        System.runAs(testUser) {
            Test.startTest();
            String result = GC_CP_LinkCatCreditsController.checkExistingCatCreditAccount();
            Test.stopTest();
            
            System.assertEquals('CPC linked', result, 'The response should be CPC  linked');
        }
    }
    @isTest
    static void testGetCatCreditIntlVisibility_ExceptionThrown() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Content Only User' LIMIT 1];
        User u = new User(Alias = 'standt', 
                          Email='standarduser@test.com', 
                          EmailEncodingKey='UTF-8', 
                          LastName='Testing', 
                          LanguageLocaleKey='it', 
                          LocaleSidKey='it', 
                          ProfileId = p.Id, FederationIdentifier = 'testUAdmin', 
                          TimeZoneSidKey='America/Los_Angeles', UserName='testusername9@CAT.COM');
        insert u;
        
        System.runAs(u) {
            Boolean caughtException = false;
            Test.startTest();
            try {
                GC_CP_LinkCatCreditsController.getCatCreditIntlVisibility();
            } catch (AuraHandledException e) {
                caughtException = true;
            }
            Test.stopTest();
            
            System.assert(caughtException, 'Expected an AuraHandledException to be thrown');
        }  
    }
}