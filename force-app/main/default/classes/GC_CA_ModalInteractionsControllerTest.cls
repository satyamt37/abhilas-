/*<!--
- @author  Clay Phillips
- @date    08 August 2025
- @group
-
- @description
- This is the test class used for GC_CA_ModalInteractionsController
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 08 August 2025     Clay Phillips                        Initial Creation
-->*/

@isTest
public with sharing class GC_CA_ModalInteractionsControllerTest {
    @testSetup
    static void setup() {
        List<Account> accounts = new List<Account>();
        Account testUSAccount = createAccount('Test US Account', '11111', 'US', 'USD', 'TSYS_US', 'Customer_Account_Type');
        accounts.add(testUSAccount);
        insert accounts;

        List<Contact> contacts = new List<Contact>();
        Contact testUSContact = createContact('test', 'US_Customer', 'testUSCusomer@test.com', testUSAccount.Id, 'View Full Account Numbers Info Modal: Clicked Learn More');
        contacts.add(testUSContact);
        insert contacts;

        /* Query Customer User Profile */
        Id profileId = [Select Id From Profile Where Name = 'FPD-Global Portal Manager Overage'].Id;

        /* Query Profile with No Acess to Modal Interaction Fields */
        Id profileIdWithNoAccess = [Select Id From Profile Where Name = 'Cat Insurance'].Id;

        List<User> users = new List<User>();
        User testUSUser = createUser(profileId, testUSContact.Id, testUSContact.FirstName, testUSContact.LastName, 'US');
        users.add(testUSUser);
        User testUSUserWithNoAccess = createUser(profileIdWithNoAccess, null, 'No', 'Access', 'US');
        users.add(testUSUserWithNoAccess);
        insert users;

        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.Enable_New_Feature_Modals__c = true;
        insert countryUS;
    }

    @isTest
    static void testGetStoredModalInteractions() {
        List<User> users = [SELECT Id FROM User WHERE LastName = 'US_Customer'];
        
        Test.startTest();
            Contact contact;
            System.runAs(users[0]){
                // Call the method
                contact = GC_CA_ModalInteractionsController.getStoredModalInteractions();
            }

            //Assertions
            Assert.areEqual('View Full Account Numbers Info Modal: Clicked Learn More', contact.New_Feature_Modal_Interactions__c, 'Modal interactions are incorrect');
        Test.stopTest();
    }

    @isTest
    static void testGetStoredModalInteractionsError() {
        List<User> users = [SELECT Id FROM User WHERE LastName = 'Access'];
        
        Test.startTest();
            Contact contact;
            System.runAs(users[0]){
                // Call the method
                contact = GC_CA_ModalInteractionsController.getStoredModalInteractions();
            }

            //Assertions
            Assert.isNull(contact, 'Contact should be null');
        Test.stopTest();
    }

    @isTest
    static void testCaptureModalInteractionOne() {
        List<User> users = [SELECT Id FROM User WHERE LastName = 'US_Customer'];
        
        Test.startTest();
            String returnMessage;
            System.runAs(users[0]){
                // Call the method
                returnMessage = GC_CA_ModalInteractionsController.captureModalInteraction('viewFullAccountNumbers', 'close');
            }

            List<Contact> contacts = [SELECT Id, New_Feature_Modal_Interactions__c FROM Contact];

            //Assertions
            Assert.areEqual('Success!', returnMessage, 'Return message should be ' + '\'' + 'Success!' + '\'');
            Assert.areEqual('View Full Account Numbers Info Modal: Clicked Learn More;View Full Account Numbers Modal: Clicked Close', contacts[0].New_Feature_Modal_Interactions__c, 'Modal interactions are incorrect');
        Test.stopTest();
    }

    @isTest
    static void testCaptureModalInteractionTwo() {
        List<User> users = [SELECT Id FROM User WHERE LastName = 'US_Customer'];
        List<Contact> contacts = [SELECT Id, New_Feature_Modal_Interactions__c FROM Contact];
        contacts[0].New_Feature_Modal_Interactions__c = null;
        update contacts[0];
        
        Test.startTest();
            String returnMessage;
            System.runAs(users[0]){
                // Call the method
                returnMessage = GC_CA_ModalInteractionsController.captureModalInteraction('viewFullAccountNumbersInfo', 'learnMore');
            }

            contacts = [SELECT Id, New_Feature_Modal_Interactions__c FROM Contact];
            
            //Assertions
            Assert.areEqual('Success!', returnMessage, 'Return message should be ' + '\'' + 'Success!' + '\'');
            Assert.areEqual('View Full Account Numbers Info Modal: Clicked Learn More', contacts[0].New_Feature_Modal_Interactions__c, 'Modal interactions are incorrect');
        Test.stopTest();
    }

    @isTest
    static void testCaptureModalInteractionThree() {
        List<User> users = [SELECT Id FROM User WHERE LastName = 'US_Customer'];
        List<Contact> contacts = [SELECT Id, New_Feature_Modal_Interactions__c FROM Contact];
        contacts[0].New_Feature_Modal_Interactions__c = null;
        update contacts[0];
        
        Test.startTest();
            String returnMessage;
            System.runAs(users[0]){
                // Call the method
                returnMessage = GC_CA_ModalInteractionsController.captureModalInteraction('viewFullAccountNumbersInfo', 'close');
            }

            contacts = [SELECT Id, New_Feature_Modal_Interactions__c FROM Contact];
            
            //Assertions
            Assert.areEqual('Success!', returnMessage, 'Return message should be ' + '\'' + 'Success!' + '\'');
            Assert.areEqual('View Full Account Numbers Info Modal: Clicked Close', contacts[0].New_Feature_Modal_Interactions__c, 'Modal interactions are incorrect');
        Test.stopTest();
    }

    @isTest
    static void testNewFeatureModalsDisabled() {
        List<User> users = [SELECT Id FROM User WHERE LastName = 'US_Customer'];
        TA_Country__c countryUS = [SELECT Id, Enable_New_Feature_Modals__c FROM TA_Country__c];
        countryUS.Enable_New_Feature_Modals__c = false;
        update countryUS;
        
        Test.startTest();
            Contact contact;
            System.runAs(users[0]){
                // Call the method
                contact = GC_CA_ModalInteractionsController.getStoredModalInteractions();
            }

            //Assertions
            Assert.isNull(contact, 'Contact should be null');
        Test.stopTest();
    }

    private static Account createAccount(String name, String accountNumber, String country, String currencyCode, String source, String recordTypeName){
        Account testAccount = new Account(
            Name = name,
            AccountNumber = accountNumber,
            Account_Country__c = country,
            CurrencyIsoCode = currencyCode,
            Source__c = source,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(recordTypeName)
        );
        return testAccount;
    }

    private static Contact createContact(String firstName, String lastName, String email, String accountId, String modalInteractions){
        Contact testContact = new Contact(
            FirstName = firstName,
            LastName = lastName,
            Email = email,
            AccountId = accountId, 
            Portal_Country__c = 'US',
            New_Feature_Modal_Interactions__c = modalInteractions
        );
        return testContact;
    }

    private static User createUser(Id profileId, Id contactId, String firstName, String lastName, String portalCountry) {  
        String orgId = UserInfo.getOrganizationId();  
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User tempUser = new User(  
            FirstName = firstName,  
            LastName = lastName,  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            Country__c = portalCountry,
            Portal_Country__c = portalCountry,
            LanguageLocaleKey = 'en_US',  
            ProfileId = profileId,
            ContactId = contactId
        );    
        return tempUser;  
    }
}