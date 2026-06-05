@isTest
public with sharing class GC_DealerLocatorControllerTest {
    @testSetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createGPProperties();
        
        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        
        //create test user
        User user = GC_TestUtil.createUser(acc);
        GC_TestUtil.createTetsGPCountrySettings();
        
    }
    
    @isTest 
    static void testGetInitializationData() {
         test.startTest();
        try{
            Account testAccount = [Select id from Account];
            User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
            
            System.runAs(testUSer){
                GC_DealerLocatorController.InitializationWrapper initializationData = GC_DealerLocatorController.getInitializationData('en_US', 'en_US');
                initializationData.message = 'message';
                initializationData.country = 'US';
                
                System.assert(initializationData.isSuccess);
            }
        }catch (Exception ex){
             System.assertEquals('expected text', ex.getMessage());
        }
            test.stopTest();
    }
  
}