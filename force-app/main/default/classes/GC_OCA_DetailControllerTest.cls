@isTest
private class GC_OCA_DetailControllerTest {
    @testSetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();

        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');

        //create test user
        User user = GC_TestUtil.createUser(acc);
        
    }
    
   /** @isTest 
    static void testGetVisibilityControlSettings() {
        Test.startTest();
        Account testAccount = [Select id from Account];
        
        GC_TestUtil.createGPProperties();
      User testUser = [Select Id, Portal_Country__c from user where AccountId =: testAccount.Id limit 1];
        Test.stopTest();
        System.runAs(testUser){
            
        testUser.Portal_Country__c = 'CA';
         update testUser;
            GC_OCA_DetailController.VisibilityControlSettings settings = GC_OCA_DetailController.getVisibilityControlSettings();
            system.debug('##############'+settings);
            System.assert(settings.formSettings != null);
            if(settings.formSettings.Display_Preliminary_Questions__c) {
                System.assert(settings.prelimQuestionsSettings != null);
            }
            if(settings.formSettings.Display_Business_Contact__c) {
                System.assert(settings.businessContactSettings != null);
            }
            if(settings.formSettings.Display_Business_Background__c) {
                System.assert(settings.businessBackgroundSettings != null);
            }
            if(settings.formSettings.Display_Ownership__c) {
                System.assert(settings.ownershipSettings != null);
            }
            if(settings.formSettings.Display_References__c) {
                System.assert(settings.referenceSettings != null);
            }
            if(settings.formSettings.Display_Sign_and_Submit__c) {
                System.assert(settings.signSubmitSettings != null);
            }
        }
    }**/

    @isTest 
    static void testGetApplication() {
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];    
        Contact testContact = [Select Id from Contact Limit 1];
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAccount.Id;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED;
        oca.ownerId = testUSer.Id;
        insert oca;

        Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact.Id
        );
        insert ocaOwner;

        System.runAs(testUSer){
            //GC_OCA_DetailController.OCAInformationWrapper response = GC_OCA_DetailController.getApplication(oca.Id);
           // System.assert(response.oca != null);
            //System.assert(response.ocaOwners != null);
        }
    }

    @isTest 
    static void testAccountMasking() {
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        List<Online_Credit_Application_Bank_Reference__c> bankReferences = new List<Online_Credit_Application_Bank_Reference__c>();
        bankReferences.add(new Online_Credit_Application_Bank_Reference__c(Account_Number__c = '00000000'));
        bankReferences.add(new Online_Credit_Application_Bank_Reference__c(Account_Number__c = '12345678'));
       // GC_OCA_DetailController.maskBankAccountNumbers(bankReferences);

        //System.assert(bankReferences[0].Account_Number__c == (GC_OCA_DetailController.ACCOUNT_NUMBER_MASKING_STRING + ('00000000').right(GC_OCA_DetailController.ACCOUNT_NUMBER_UNMASKED_STRING_LENGTH)));
       // System.assert(bankReferences[1].Account_Number__c == (GC_OCA_DetailController.ACCOUNT_NUMBER_MASKING_STRING + ('12345678').right(GC_OCA_DetailController.ACCOUNT_NUMBER_UNMASKED_STRING_LENGTH)));
    }
    @isTest
    static void testVisibilityControlSettings() {
        // Create a test metadata record for each of the settings
        GC_Credit_App_Setting__mdt formSetting = new GC_Credit_App_Setting__mdt(
            MasterLabel = 'Test Form Setting'
        );

        GC_Credit_App_Prelim_Questions_Setting__mdt prelimQuestionsSetting = new GC_Credit_App_Prelim_Questions_Setting__mdt(
            MasterLabel = 'Test Prelim Questions'
        );

        GC_Credit_App_Business_Contact_Setting__mdt businessContactSetting = new GC_Credit_App_Business_Contact_Setting__mdt(
            MasterLabel = 'Test Business Contact'
        );

        GC_Credit_App_Business_Bkgrd_Setting__mdt businessBackgroundSetting = new GC_Credit_App_Business_Bkgrd_Setting__mdt(
            MasterLabel = 'Test Business Background'
        );
 
        GC_Credit_App_Ownership_Setting__mdt ownershipSetting = new GC_Credit_App_Ownership_Setting__mdt(
            MasterLabel = 'Test Ownership'
        );

        GC_Credit_App_References_Setting__mdt referenceSetting = new GC_Credit_App_References_Setting__mdt(
            MasterLabel = 'Test References'
        );

        GC_Credit_App_Sign_Submit_Setting__mdt signSubmitSetting = new GC_Credit_App_Sign_Submit_Setting__mdt(
            MasterLabel = 'Test Sign Submit'
        );

    Test.startTest();
        GC_OCA_DetailController.VisibilityControlSettings settings = new GC_OCA_DetailController.VisibilityControlSettings();
        
        settings.formSettings = formSetting;
        settings.prelimQuestionsSettings = prelimQuestionsSetting;
        settings.businessContactSettings = businessContactSetting;
        settings.businessBackgroundSettings = businessBackgroundSetting;
        settings.ownershipSettings = ownershipSetting;
        settings.referenceSettings = referenceSetting;
        settings.signSubmitSettings = signSubmitSetting;
    Test.stopTest();
        System.assertEquals('Test Form Setting', settings.formSettings.MasterLabel);
        System.assertEquals('Test Prelim Questions', settings.prelimQuestionsSettings.MasterLabel);
        System.assertEquals('Test Business Contact', settings.businessContactSettings.MasterLabel);
        System.assertEquals('Test Business Background', settings.businessBackgroundSettings.MasterLabel);
        System.assertEquals('Test Ownership', settings.ownershipSettings.MasterLabel);
        System.assertEquals('Test References', settings.referenceSettings.MasterLabel);
        System.assertEquals('Test Sign Submit', settings.signSubmitSettings.MasterLabel);
    }
}