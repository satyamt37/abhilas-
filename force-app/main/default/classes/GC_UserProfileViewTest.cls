@isTest
public class GC_UserProfileViewTest {

    @testSetup
	static void setup() {
		GC_TestUtil.createGPProperties();
		TA_Country__c country = GC_TestUtil.createTestDataCountry();
        
		Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
                Id deleteAccount = account.Id;

		Contract_c__c contract = GC_TestUtil.createContract(account);
		String serialNumber = '1234578';
        //CN_CCFL_OU,31 - Tax and Legal Issues
		Asset__c asset = GC_TestUtil.createAsset(contract, serialNumber);
	}
    
    @isTest
    static void testGetUserInfo() {
        GC_UserProfileViewIndicatorController.UserDetailWrapper wrapper = GC_UserProfileViewIndicatorController.getUserInfo();
        System.assert(wrapper != null);
    }
	@isTest
    static void testGetMFASettingsLink() {
        Test.startTest();
        String wrapper = GC_UserProfileViewIndicatorController.getMFASettingsLink();
        Test.stopTest();
        System.assert(wrapper != null);
    }
}