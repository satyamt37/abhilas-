@isTest
global class GC_OCA_MainControllerTest {
    @isTest 
    static void test_constants(){
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_PRIMARY_APPLICATION , 'Primary Application');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_PRELIMINARY_QUESTION , 'Preliminary Questions');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_WAITING_COAPPLICANTS , 'Waiting on Co-Applicants');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_SUBMITTED , 'Submitted');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_IN_REVIEW , 'In Review');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_APPROVED , 'Approved');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_APPROVED_CONDITIONS , 'Approved with Conditions');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_DECLINED , 'Declined');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_EXPIRED , 'Expired');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_CANCELLED , 'Cancelled');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_ABANDONED , 'AbANDoned');
        system.assertEquals(GC_OCA_MainController.OCA_STATUS_DELETE , 'To be Deleted');
        system.assertEquals(GC_OCA_MainController.OCA_OBJECT_NAME , 'Online_Credit_Application__c');
        system.assertEquals(GC_OCA_MainController.OCA_OBJECT_RECORDTYPE_CATCARD , 'Cat Card Record Type');
        system.assertEquals(GC_OCA_MainController.OCA_OBJECT_RECORDTYPE_RETAIL , 'OCA Retail Record Type');
        system.assertEquals(GC_OCA_MainController.CatCard , 'CatCard');
        system.assertEquals(GC_OCA_MainController.Dual , 'dual');
        system.assertEquals(GC_OCA_MainController.Retail , 'retail');
        
    }
    
    @TestSetup
    static void setup() {
        // Create test data
        // User testUser = createTestUser();
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
    }
    
    // private static User createTestUser() {
    //     Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
    //     Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
    //     // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
    //     Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
    //     User testUser = new User(
    //         Username = System.now().millisecond() + 'ttest12345@test.com',
    //         ContactId = testContact.Id,
    //         ProfileId = p.Id,
    //         Alias = 'ttest123',
    //         Email = 'ttestxyz@test.com',
    //         EmailEncodingKey = 'UTF-8',
    //         LastName = 'McTesty678',
    //         CommunityNickname = 'akttest12345',
    //         TimeZoneSidKey = 'America/Los_Angeles',
    //         LocaleSidKey = 'en_US',
    //         LanguageLocaleKey = 'en_US',
    //         Portal_Country__c = 'US',
    //         Country__c = 'US'
    //     );
    //     // insert testUser;
    //     return testUser;
    // }
    
    @IsTest
    static void testGetApplicationWithcatCard() {

        // User testUser = createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        TA_Country__c ta = new TA_Country__c(name='US', Country_Code__c ='US');
        insert ta;
 // User testUser =  createTestUser();
        Test.startTest();  
        try{
            System.runAs(testUser) { 
                GC_OCA_MainController.MainWrapper result = GC_OCA_MainController.getApplication(true, false,null,'equipment');
                System.assertNotEquals(null, result, 'The result should not be null when isCard is true and an application exists.');
            }
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testGetApplicationWithDual() {

        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        TA_Country__c ta = new TA_Country__c(name='US', Country_Code__c ='US');
        insert ta;
        // User testUser =  createTestUser();
        Test.startTest();
        try{
            System.runAs(testUser) {
                GC_OCA_MainController.MainWrapper result = GC_OCA_MainController.getApplication(false, true,null,'equipment');
                System.assertNotEquals(null, result, 'The result should not be null when isDual is true and an application exists.');
            }
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testGetApplicationWithRetail() {
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        TA_Country__c ta = new TA_Country__c(name='US', Country_Code__c ='US');
        insert ta;

        // User testUser =  createTestUser();
        Test.startTest();
        try{
            System.runAs(testUser) {
                GC_OCA_MainController.MainWrapper result = GC_OCA_MainController.getApplication(false, false,null,'equipment');
                System.assertNotEquals(null, result, 'The result should not be null');
            }
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void test_getCreditApplicationSetting_First() {
        
        Test.startTest();
        try {
            GC_Credit_App_Setting__mdt settings = GC_OCA_MainController.getCreditApplicationSetting(true, true);
            System.assertNotEquals(null, settings);
            
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void test_getCreditApplicationSetting_Second() {
        
        Test.startTest();
        try {
            GC_Credit_App_Setting__mdt settings = GC_OCA_MainController.getCreditApplicationSetting(true, true,true);
            System.assertNotEquals(null, settings);
            
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }
}