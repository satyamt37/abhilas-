@isTest
public class GC_PrivacyNoticeControllerTest {
    @testSetup
    static void setupTestData(){
        
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createGPProperties();
        
        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        
        //create test user
        User user =  GC_TestUtil.createUser(acc);
        GC_TestUtil.createTetsGPCountrySettings();
        
        String languageParam = 'en';
        String userLanguage = 'en';
        String userCountry = 'US';
    }
    
    @isTest
    static void testGetPrivacyNoticeData(){
        try{
            Account testAccount = [Select id from Account];
            User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
            
            Test.startTest();
            System.runAs(testUSer){
                GC_PrivacyNoticeController.InitializationWrapper initializationData = GC_PrivacyNoticeController.getPrivacyNoticeData('en');
                System.assert(initializationData.isSuccess);
            }
        }catch (Exception ex){
            System.assertEquals('expected text', ex.getMessage());
        }
        Test.stopTest();
    }
    
    
    @isTest
    static void testGetPrivacyNoticeDataBlankPara(){
        try{
            Account testAccount = [Select id from Account];
            User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
            String languageParam = NULL;
            Test.startTest();
            System.runAs(testUSer){
                GC_PrivacyNoticeController.InitializationWrapper initializationData = GC_PrivacyNoticeController.getPrivacyNoticeData('');
                System.assert(initializationData.privacynotice == NULL);
                if(languageParam == NULL){
                    languageParam =  UserInfo.getLocale();
                    System.assertNotEquals('en',languageParam);
                }
            }
        }catch (Exception ex){
            System.assertEquals('expected text', ex.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetPrivacyNoticeDataChangPara(){
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
        
        String languageParam;
        String userLanguage;
        String userCountry;
        
        GC_PrivacyNoticeController.InitializationWrapper initializationData = GC_PrivacyNoticeController.getPrivacyNoticeData(NULL);
        
        Test.startTest();
        try{
            System.runAs(testUSer){
                if(languageParam == NULL){
                    languageParam = UserInfo.getLocale();
                    System.assert(languageParam!=NULL);
                }
            }
            
        }catch (Exception ex){
            System.assertEquals('expected text', ex.getMessage());
        }
        Test.stopTest();
    }
}