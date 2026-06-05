@isTest
private class GC_ContactUsControllerTest {
    
    @testSetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTetsGPCountrySettings();
        
        //create test account 
        Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        
        //create test user
        User user = GC_TestUtil.createUser(acct);
        
        GP_Properties__c portalManagerProfileSetting = GP_Properties__c.getInstance('Portal Manager Overage ID');
        portalManagerProfileSetting.Value__c = user.ProfileId;
        
        update portalManagerProfileSetting;

    }
    
    @isTest 
    static void testGetInitializationData() {
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		
        
        System.runAs(testUSer){
            GC_ContactUsController.InitializationWrapper initializationData = GC_ContactUsController.getInitializationData('en_US', 'en_US', 'Account Information');
            System.assert(initializationData.isSuccess);
        }
        System.runAs(testUSer){
            GC_ContactUsController.InitializationWrapper initializationData = GC_ContactUsController.getInitializationData('en_US', 'en_US', GC_Utility.CATCARD_INQTYPE);
            System.assert(initializationData.isSuccess); // technically this is picking CN country settings anyway, not sure why.
        }
    }
    
    /*@isTest 
    static void testCeateSupportCase() {
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];	
        
        System.runAs(testUSer){
            String selectedInqType = GC_Utility.CATCARD_INQTYPE;
            Case testCSRCase = new Case(
                SuppliedName = 'test name',
                SuppliedPhone = '9009990000',
                suppliedEmail = 'test@test.com',
                Subject = 'Account Information'
            );
            
            GC_Utility.DetailedResponse response = GC_ContactUsController.createSupportCase(testCSRCase, 'US', selectedInqType);
            System.assert(response.isSuccess);
        }
    }
    
    @isTest 
    static void testCeateSupportCaseWithInvalidEmail() {
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		
        
        System.runAs(testUSer){
            String selectedInqType = GC_Utility.CATCARD_INQTYPE;
            Case testCSRCase = new Case(
                SuppliedName = 'test name',
                SuppliedPhone = '9009990000',
                suppliedEmail = 'testtest.com'
            );
            
            GC_Utility.DetailedResponse response = GC_ContactUsController.createSupportCase(testCSRCase, 'CN', selectedInqType);
            System.assert(response.isSuccess == false);
        }
    }	
    
    @isTest 
    static void testCeateSupportCaseAsStandardUser() {
        String selectedInqType = GC_Utility.CATCARD_INQTYPE;
        Case testCSRCase = new Case(
            SuppliedName = 'test name',
            SuppliedPhone = '9009990000',
            suppliedEmail = 'test@test.com'
        );
        
        GC_Utility.DetailedResponse response = GC_ContactUsController.createSupportCase(testCSRCase, 'CN', selectedInqType);
        System.assert(response.isSuccess == false);
        
    }*/
    
    @isTest 
    static void testCeateSupportCaseTwo() {
        Account testAccount = [Select id, Name from Account];
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];	
        
        System.runAs(testUSer){
            String selectedInqType = GC_Utility.CATCARD_INQTYPE;
            Case testCSRCase = new Case(
                SuppliedName = 'test name',
                SuppliedPhone = '9009990000',
                suppliedEmail = 'test@test.com',
                Subject = 'Account Information'
            );
            
            GC_Utility.DetailedResponse response = GC_ContactUsController.createSupportCase(testCSRCase, 'US', selectedInqType, testAccount.Id);
            System.assert(response.isSuccess);
        }
    }
    
        @isTest 
    static void testGetRetailAccountsList() {
        Account testAccount = [Select id,Source__c,RecordTypeId,RecordType.Name from Account];
        testAccount.Source__c ='US_CFSC_OU';
        testAccount.recordTypeId =AdminUtility.getAccountRecordTypeId('Unison_Customer_Account_Type');
        update testAccount;
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		
        System.runAs(testUSer){
            GC_ContactUsController.InitializationWrapper initializationData = GC_ContactUsController.getInitializationData('en_US', 'en_US', GC_Utility.RETAIL_INQTYPE);
            System.assert(initializationData.isSuccess);
        }
    }

    @isTest 
    static void testGetUserInfo() {
        Account testAccount = [Select id,Source__c,RecordTypeId,RecordType.Name from Account];
        testAccount.Source__c ='US_CFSC_OU';
        testAccount.recordTypeId =AdminUtility.getAccountRecordTypeId('Unison_Customer_Account_Type');
        update testAccount;
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
        Test.startTest();
        System.runAs(testUSer){            
            GC_ContactUsController.ContactUs_data cd = GC_ContactUsController.getUserInfo();
            system.assertNotEquals(null, cd);
        }
        Test.stopTest();
        

    }
}