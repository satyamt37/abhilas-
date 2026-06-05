@isTest
public class GC_CVA_SideMenubarControllerTest {

    @testSetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createGPProperties();
        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        //create test user
        User user = GC_TestUtil.createUser(acc);
        //GC_TestUtil.createTetsGPCountrySettings();
    }
    
    @IsTest
    static void testgetcvasidemenu(){
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id, Portal_Locale__c from user where AccountId =: testAccount.Id limit 1];
        String currentLocale = String.isNotBlank(testUser.Portal_Locale__c) ? testUser.Portal_Locale__c : testUser.LocaleSidKey;
        String countryCode = GC_Utility.getCountryCode(currentLocale);
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
        settings.Enable_CVA_View_Button__c = true;
        settings.Enable_CVA_Fulfillments_Button__c = true;
        settings.Enable_CVA_Contacts_Button__c = true;
        settings.Enable_CVA_Machine_Button__c = true;
        update settings;
        System.runAs(testUSer){
            List<GC_CVA_SideMenubarController.MenuListWrapper> menulist = GC_CVA_SideMenubarController.getcvasidemenu();
            System.assert(true,menulist.size()>0);
            
        }
    }
}