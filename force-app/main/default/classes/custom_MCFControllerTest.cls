@isTest
private class custom_MCFControllerTest {

	@testSetup
	static void setup() {
		GC_TestUtil.createTestDataCountry();
		GC_TestUtil.createGPProperties();
	}
			
	static testMethod void testMenuCustomer() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
			Test.startTest();
			custom_MCFController.customMCF_Data result = custom_MCFController.getUserInfo();
			System.assertEquals(false, result.isGuestUser);
			Test.stopTest();
		}
	}
    
	 static testMethod void testgetUnReadMailCount(){
         
         Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		 User testCustomer = GC_TestUtil.createUser(testAccount);

         MCF_Secure_Message_Center__c testMail1 = new MCF_Secure_Message_Center__c(
            Contact__c = testCustomer.contactId,
            Read__c = false,
            Date_and_Time_Sent_to_Inbox__c = date.today()
         );
        insert testMail1;
        
        System.runAs(testCustomer) {
        Test.startTest();
        Integer result = custom_MCFController.getUnReadMailCount();
         System.assertEquals(1, result);
        Test.stopTest();
         }
    }
	 
        static testMethod void testMenuProspectiveCustomer() {
		Account testAccount = GC_TestUtil.createProspectAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
			Test.startTest();
			custom_MCFController.customMCF_Data result = custom_MCFController.getUserInfo();
			System.assertEquals(false, result.isGuestUser);
			Test.stopTest();
		}
	}
 
	static testMethod void testMenuDealer() {
		Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
		User dealerUser = GC_TestUtil.createDealerUser(testAccount);

		System.Runas(dealerUser) {
			Test.startTest();
			custom_MCFController.customMCF_Data result = custom_MCFController.getUserInfo();
			System.assertEquals(false, result.isGuestUser);
			Test.stopTest();
		}
	}

	static testMethod void testMenuGuest() {
		User guestUser = [SELECT Id FROM User WHERE Name = 'MyCATFinancial Site Guest User' AND IsActive = true];

		System.Runas(guestUser) {
			Test.startTest();
			custom_MCFController.customMCF_Data result = custom_MCFController.getUserInfo();
			System.assertEquals(true, result.isGuestUser);
			Test.stopTest();
		}
	}
    static testMethod void testisMessageCenterEnabled() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
			Test.startTest();
			Boolean result = custom_MCFController.isMessageCenterEnabled();
			System.assertEquals(false, result);
			Test.stopTest();
		}
	}
}