/**
 * @author  dbacher, salesforce.com
 * @date    12/14/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 12/14/18      dbacher     
 */

@isTest
private class GC_NA_MenuControllerTest {

	@testSetup
	static void setup() {
		GC_TestUtil.createGPProperties();
		CP_TestData.addPortalManagerOverageIDForTests();
		CP_TestData.addCountrySettingsForTests();
		CP_TestData.addLVLSettingsForTests();
		CP_TestData.addPageGroupsForTests();

		List<CP_CountrySettings__c> countrySettings = [SELECT Id, Tax_Information__c, OpenItemDetails__c FROM CP_CountrySettings__c];
		for(CP_CountrySettings__c cs : countrySettings){
			cs.Tax_Information__c = true;
			cs.OpenItemDetails__c = true;
		}
		update countrySettings;
	}

	/*static testMethod void testContractMenuDealer() {
		Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
		User dealerUser = GC_TestUtil.createUSDealerUser(testAccount);
		Contract_c__c testContract = CP_TestData.createTestPortalContract();
		GC_TestUtil.shareContractWithUser(testContract.Id, dealerUser.Id);

		System.Runas(dealerUser) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, '');
			System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			System.assertEquals(1, menuItems.subMenu.size());
			Test.stopTest();
		}
	}*/

	static testMethod void testContractMenuCustomer() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUSUser(testAccount);
		Contract_c__c testContract = CP_TestData.createTestPortalContract();
		testContract.Active_Assets__c = 1;
		update testContract;
		GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);
		
        Ta_Country__c countrysettings = new TA_Country__c();
        countrysettings.Country_Code__c ='US';
        countrysettings.GP_Available_Language_Codes__c  ='en_US;zh_CN';
        countrysettings.GP_Case_List__c  = true;
        countrysettings.GP_Chat_Button_ID__c    ='573290000000043.zh_CN';
        countrysettings.GP_Chat_Buttons__c ='573290000000043.zh_CN';
        countrysettings.GP_Contact_US_Purpose__c     = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        countrysettings.GP_CorpAddress1__c = '北京市朝阳区望京街8号 卡特彼勒大厦1701室 100102';
        countrysettings.GP_Currency_Code__c ='CNY';
        countrysettings.GP_Currency_Format__c    = 'CNY : ###,##0.00';
        countrysettings.GP_Customer_Relations_Queue__c   = 'China_Customer_Inquires';
        countrysettings.GP_Date_Format__c   = 'yyyy/MM/dd';
        countrysettings.GP_Date_Format_2__c = 'yyyy/MM/dd';
        countrysettings.GP_Exclude_Terminated_Assets__c = true;
        countrysettings.GP_financialCorporationName__c  ='卡特彼勒（中国）融资租赁有限公司';
        countrysettings.GP_HOVReportID__c   = 'CAT3';
        countrysettings.GP_InterestLetter__c    = false;
        countrysettings.GP_InvoiceDelivery__c   = true;
        countrysettings.GP_isAddress_Change_Physical_Form_Req__c    = true;
        countrysettings.GP_is_late_change_group_required__c = false;
        countrysettings.GP_is_Portal_Allowed_to_View__c  = true;
        countrysettings.GP_Is_Receipt_date_required__c  = false;
        countrysettings.GP_Legal_Case_Enabled__c    =false;
        countrysettings.GP_DisableAddressChangeSelectContarct__c = false;
        countrysettings.GC_Make_a_Payment_Enabled__c = false;
        countrysettings.TA_Locale__c = 'en_US';
        countrysettings.Enable_Dealer_Access__c = TRUE;
        countrysettings.GP_OpenItemDetails__c = true;
        countrysettings.GP_Operating_Unit__c    = 'US';
        countrysettings.GP_Primary_OU_Code__c   = 'US';
        countrysettings.GP_Related_Receipts__c  = true;
        countrysettings.GP_Restricted_Branch_Code__c    = 'SEM-000;SEM-CONV';
        countrysettings.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        countrysettings.GP_SupportPhone__c  ='400-810-3322';
        countrysettings.GP_WU_Payment__c    = false;
        countrysettings.Source_DB__c = 'US';        
        countrysettings.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;      
        countrysettings.GP_TaxInformation__c = true;
        countrysettings.Enable_Documents__c = true;
       
        
        
        
            
        insert  countrysettings;
        
		System.runAs(testCustomer) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'gc-makeapayment');
			System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			Test.stopTest();
		}
	}
}