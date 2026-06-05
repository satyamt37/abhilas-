/**
 * @author  dbacher, salesforce.com
 * @date    8/28/18
 * @group   
 *
 * @description
 * Summary:      Tests GC_ChangeAddressController
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/28/18      dbacher             US274
 */

@isTest
private class GC_ChangeAddressControllerTest {
	
	static testMethod void testBehavior1() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		User u = GP_TestData.createTestLLUser();
		Account testAccount = [Select id from Account];

		Test.setMock(WebServiceMock.class, new CP_SiebelMock());
		System.RunAs(u) {
			Test.startTest();

			GC_ChangeAddressController.DataWrapper wrapperResult = GC_ChangeAddressController.init(testAccount.Id);
			System.assertEquals(true, wrapperResult.showAddressChangeForm, 'showAddressChangeForm');
			System.assertEquals(false, wrapperResult.allContracts, 'allContracts');
			System.assertEquals(false, wrapperResult.enableAddressChangeSelectContract, 'enableAddressChangeSelectContract');

			Test.stopTest();
		}
	}

	static testMethod void testBehavior2() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		User u = GP_TestData.createTestLLUser();
		Account testAccount = [Select id from Account];

		TA_Country__c settings = GC_Utility.getCountrySettings('CN');
		settings.GP_isAddress_Change_Physical_Form_Req__c = false;
		update settings;

		Test.setMock(WebServiceMock.class, new CP_SiebelMock());
		System.RunAs(u) {
			Test.startTest();

			GC_ChangeAddressController.DataWrapper wrapperResult = GC_ChangeAddressController.init(testAccount.Id);
			System.assertEquals(false, wrapperResult.showAddressChangeForm, 'showAddressChangeForm');
			System.assertEquals(true, wrapperResult.allContracts, 'allContracts');
			System.assertEquals(true, wrapperResult.enableAddressChangeSelectContract, 'enableAddressChangeSelectContract');

			GC_ChangeAddressController.ChangeAddress newAddress = new GC_ChangeAddressController.ChangeAddress();
			newAddress.addressOption = new List<String>{Label.GP_Business, Label.GP_Billing, Label.GP_EquipLocation};
			newAddress.firstName = 'test';
			newAddress.lastName='test';
			newAddress.emailAddr='test@cat.com';
			newAddress.emailAddrConfirm='test@cat.com';
			newAddress.phone = '5555555555';
			newAddress.street1 = '123 Suite';
			newAddress.street2 = '345 Street';
			newAddress.city = 'nashville';
			newAddress.state = 'TN';
			newAddress.postalCode = '37203';

			//changeAddress(Boolean allContracts, String addressJson, List<Contract_c__c> activeContracts, List<Contract_c__c> inactiveContracts){
			GC_ChangeAddressController.changeAddress(true, JSON.serialize(newAddress), wrapperResult.activeContracts, wrapperResult.inactiveContracts);
			GC_ChangeAddressController.changeAddress(false, JSON.serialize(newAddress), wrapperResult.activeContracts, wrapperResult.inactiveContracts);
            GC_ChangeAddressController.isSandbox();
			Test.stopTest();
		}
	}
    
    static testMethod void testBehavior3() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		User u = GP_TestData.createTestLLUser();
		Account testAccount = [Select id from Account];

		TA_Country__c settings = GC_Utility.getCountrySettings('CN');
		settings.GP_isAddress_Change_Physical_Form_Req__c = false;
		update settings;

		Test.setMock(WebServiceMock.class, new CP_SiebelMock());
		System.RunAs(u) {
			Test.startTest();

			GC_ChangeAddressController.DataWrapper wrapperResult = GC_ChangeAddressController.init(testAccount.Id);
			System.assertEquals(false, wrapperResult.showAddressChangeForm, 'showAddressChangeForm');
			System.assertEquals(true, wrapperResult.allContracts, 'allContracts');
			System.assertEquals(true, wrapperResult.enableAddressChangeSelectContract, 'enableAddressChangeSelectContract');

			GC_ChangeAddressController.ChangeAddress newAddress = new GC_ChangeAddressController.ChangeAddress();
			newAddress.addressOption = new List<String>{Label.GP_Business, Label.GP_Billing, Label.GP_EquipLocation};
			newAddress.firstName = 'test';
			newAddress.lastName='test';
			newAddress.emailAddr='test@cat.com';
			newAddress.emailAddrConfirm='test@cat.com';
			newAddress.phone = '5555555555';
			newAddress.street1 = '123 Suite';
			newAddress.street2 = '345 Street';
			newAddress.city = 'nashville';
			newAddress.state = 'TN';
			newAddress.postalCode = '37203';
            
            List<Account> accountData = new List<Account>();
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            //Account_Classification_TSYS__c=CORPORATE,
            GC_CA_MCF_Custom_Title__c=''
        );
        
        Account testAccountCom=new Account(
            Name='Test Account 1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=testAccountCommercial.Id,
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270076',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            //Account_Classification_TSYS__c=SUBACCOUNT,
            Closed_TSYS__c=false
        );
        accountData.add(testAccountCommercial);
        accountData.add(testAccountCom);
        insert accountData;
        
        List<Account> acc = [SELECT id, Name FROM Account WHERE Name = 'Test Account'];
			GC_ChangeAddressController.changeAddressAccount(JSON.serialize(newAddress), JSON.serialize(accountData), acc[0].Name);
            GC_ChangeAddressController.isSandbox();
			Test.stopTest();
		}
	}
	@isTest
    static  void testSummarySideBarMenu() {
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
		String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
        String countryCode = GC_Utility.getCountryCode(currentLocale);
        TA_Country__c unitedStatesSettings = new TA_Country__c();
        unitedStatesSettings.Name = countryCode;
        unitedStatesSettings.Country_Code__c = countryCode;
        unitedStatesSettings.GC_CA_Enable_Cat_Card__c = true;
        insert unitedStatesSettings; 
        Test.startTest();
        integer menulistsize;
            List <GC_ChangeAddressController.MenuListWrapper1> menuList=GC_ChangeAddressController.getSummarySideBarMenu();
        	menulistsize = menuList.size();
            System.assert(menuList!=null);
        	System.assertEquals(2, menulistsize);
        	System.debug('Menulist--->'+menulistsize);
        Test.stopTest();
    }
	//Added by Dipeeka for getAccounts method. 
	@istest
	static void testGetAccounts(){
		Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
		User user = GC_TestUtil.createUser(acc);
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
		System.runAs(testUSer){
			List<Contract_c__c> accountNameList = GC_ChangeAddressController.getAccounts();
			System.assert(accountNameList != null);
			
		}
	}
    @isTest
	static void testfindExistingCaseForContract() {
		
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
		User user = GC_TestUtil.createUser(acc);
        Contract_c__c contract = GC_TestUtil.createContract(acc);
        Id caserecordid = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
        Case c = new Case();
        c.RecordTypeid = caserecordid;
        c.AccountId = acc.Id;
        c.Status = 'Open';
        c.Subject = 'Customer Portal Address Change';
        c.Type = 'Account Info Change';
        c.Sub_Type__c ='Address Change';
        c.Description ='Contract Number: '+ contract.Name;
        c.Business_Division__c = 'Customer Relations';
        insert c;
        List<String> contractNames = new List<String>{contract.Name,'Contract2'};
        Boolean result = GC_ChangeAddressController.findExistingCaseForContract(contractNames,'Customer Portal Address Change');
        System.assertEquals(TRUE,result);
        }
}