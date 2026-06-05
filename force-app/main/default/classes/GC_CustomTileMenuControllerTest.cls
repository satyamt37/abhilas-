@isTest
public class GC_CustomTileMenuControllerTest {
    @testSetup
	static void setup() {
        GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPageGroupsForTests();
        
	}
	static testMethod void testMenuCustomer() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
			Test.startTest();
			List<Custom_Tile_Menu_Item__mdt> menuItems = GC_CustomTileMenuController.getMenuItems(null, 'home');
			System.assertEquals(4, menuItems.size());
			Test.stopTest();
		}
	}

	static testMethod void testMenuCustomerUS() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUSUser(testAccount);

		TA_Country__c settings = [
				SELECT Id, GC_Credit_Application_Enabled__c, GC_Enroll_Direct_Debit_Pay_Enabled__c, GP_InvoiceDelivery__c
				FROM TA_Country__c
				WHERE Country_Code__c = 'US'
		];
		settings.GC_Credit_Application_Enabled__c = false;
		settings.GC_Enroll_Direct_Debit_Pay_Enabled__c = false;
		settings.GP_InvoiceDelivery__c = false;
		update settings;

		System.runAs(testCustomer) {
			Test.startTest();
			List<Custom_Tile_Menu_Item__mdt> menuItems = GC_CustomTileMenuController.getMenuItems(null, 'home');
			System.assertEquals(2, menuItems.size());
			Test.stopTest();
		}
	}

	static testMethod void testMenuProspectiveCustomer() {
		Account testAccount = GC_TestUtil.createProspectAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
			Test.startTest();
			List<Custom_Tile_Menu_Item__mdt> menuItems = GC_CustomTileMenuController.getMenuItems(null, 'home');
			System.assertEquals(2, menuItems.size());
			Test.stopTest();
		}
	}

	static testMethod void testMenuInternal() {
		User internalUser = GC_TestUtil.createStandardUser('testuser1354');
        system.debug('internalUser: '+ internalUser.ProfileId);
		System.Runas(internalUser) {
			Test.startTest();
			List<Custom_Tile_Menu_Item__mdt> menuItems = GC_CustomTileMenuController.getMenuItems(null, 'home');
			System.assertNotEquals(0, menuItems.size());
			Test.stopTest();
		}
	}

	static testMethod void testMenuDealer() {
		Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
		User dealerUser = GC_TestUtil.createDealerUser(testAccount);

		System.Runas(dealerUser) {
			Test.startTest();
			List<Custom_Tile_Menu_Item__mdt> menuItems = GC_CustomTileMenuController.getMenuItems(null, 'home');
			System.assertNotEquals(0, menuItems.size());
			Test.stopTest();
		}
	}

	/*static testMethod void testMenuGuest() {
		User guestUser = [SELECT Id FROM User WHERE Name = 'MyCATFinancial Site Guest User' AND IsActive = true];

		System.Runas(guestUser) {
			Test.startTest();
			List<Custom_Tile_Menu_Item__mdt> menuItems = GC_CustomTileMenuController.getMenuItems('en_US', 'home');
			System.assertEquals(0, menuItems.size());
			Test.stopTest();
		}
	}*/
}