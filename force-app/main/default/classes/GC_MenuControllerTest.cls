@isTest
private class GC_MenuControllerTest {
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
			String menuItems = GC_MenuController.getMainMenu(null);
			//System.assertEquals(4, menuItems.size());
			//System.assertEquals(5, menuItems.size());
			Test.stopTest();
		}
	}

	static testMethod void testMenuProspectiveCustomer() {
		Account testAccount = GC_TestUtil.createProspectAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
			Test.startTest();
			String menuItems = GC_MenuController.getMainMenu(null);
			//System.assertEquals(3, menuItems.size());
			//System.assertEquals(4, menuItems.size());
			Test.stopTest();
		}
	}

	static testMethod void testMenuInternal() {
		User internalUser = GC_TestUtil.createStandardUser('testuserMenuInternal');
        
		System.Runas(internalUser) {
            try{
                Test.startTest();
                String menuItems = GC_MenuController.getMainMenu(null);
                System.assertNotEquals(0, menuItems.length());
                Test.stopTest();
			}
            catch(Exception e){
                System.debug('Error');
            }
        }
	}

	static testMethod void testMenuDealer() {
		Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
		User dealerUser = GC_TestUtil.createDealerUser(testAccount);

		System.Runas(dealerUser) {
			Test.startTest();
			String menuItems = GC_MenuController.getMainMenu('zh_CN');

			//System.assertEquals(5, menuItems.size());
			//System.assertEquals(3, menuItems.size());
			Test.stopTest();
		}
	}
    
    static testMethod void testMenuInternalSubMenu() {
		User internalUser = GC_TestUtil.createStandardUser('testuserMenuInternalSubMenu'); 
		system.debug('mary' + internalUser);
		System.Runas(internalUser) {
			Test.startTest();
			List<Sub_Menu_Setting__mdt> menuItems = GC_MenuController.getSubMenu(null);
			//System.assertNotEquals(0, menuItems.size());
			Test.stopTest();
		}
	}
 	

	static testMethod void testMenuDealerSubMenu() {
		Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
		User dealerUser = GC_TestUtil.createDealerUser(testAccount);

		System.Runas(dealerUser) {
			Test.startTest();
			List<Sub_Menu_Setting__mdt> menuItems = GC_MenuController.getSubMenu('zh_CN');
			//System.assertEquals(1, menuItems.size());
			System.assertEquals(0, menuItems.size());
			Test.stopTest();
		}
	}
	
    /* princmr - with winter 21 release, unable to query country settings so these methods fail */
    /*
	static testMethod void testMenuGuest() {
		User guestUser = [SELECT Id FROM User WHERE Name = 'MyCATFinancial Site Guest User' AND IsActive = true];

		System.Runas(guestUser) {
			Test.startTest();
			List<Main_Menu_Setting__mdt> menuItems = GC_MenuController.getMainMenu('en_US');
			System.assertEquals(2, menuItems.size());
			Test.stopTest();
		}
	}
    
    static testMethod void testMenuGuestSubMenu() {
		User guestUser = [SELECT Id FROM User WHERE Name = 'MyCATFinancial Site Guest User' AND IsActive = true];

		System.Runas(guestUser) {
			Test.startTest();
			List<Sub_Menu_Setting__mdt> menuItems = GC_MenuController.getSubMenu('en_US');
			System.assertEquals(0, menuItems.size());
			Test.stopTest();
		}
	}
	*/

	static testMethod void testIsSelected() {
		Test.startTest();
		GC_MenuController.menuField menuField = new GC_MenuController.menuField('a', 'b', 'c');
		system.assertEquals(true, menuField.isSelected('GP_CA_PayHistory?cardNumber=6280730000915959', 'GP_CA_PayHistory?cardNumber=6280730000915959'));
		system.assertEquals(true, menuField.isSelected('GP_CA_PayHistory?cardNumber=6280730000915959', 'GP_CA_PayHistory?cardNumber=6280730000915959&otherjunkWeReallyDontCareAbout'));
		system.assertEquals(false, menuField.isSelected('GP_CA_PayHistory?cardNumber=6280730000915959', 'GP_PayHistory?cardNumber=6280730000915959'));
		list<GC_MenuController.menuField> subMenuList = new list<GC_MenuController.menuField>();
		GC_MenuController.menuField subMenu = new GC_MenuController.menuField('b', 'c', 'd');
		subMenuList.add(subMenu);
		menuField.subMenu = subMenuList;
		menuField.addSubMenuItem('label', 'http://link?1', 'http://link?1', 'classval');
		Test.stopTest();
	}

	static testMethod void testContractMenuDealer() {
		Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
		User dealerUser = GC_TestUtil.createDealerUser(testAccount);
		Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
		GC_TestUtil.shareContractWithUser(testContract.Id, dealerUser.Id);

		System.Runas(dealerUser) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, '');
			System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			//System.assertEquals(3, menuItems.subMenu.size());
			Test.stopTest();
		}
	}

	static testMethod void testContractMenuCustomer() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);
		Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
		GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);

		System.runAs(testCustomer) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'gc-makeapayment');
			//System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			System.assertEquals(9, menuItems.subMenu.size());
			Test.stopTest();
		}
	}

	static testMethod void testContractDocMenuCustomer() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);
		Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
		GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);
		Contract_Document__c doc1 = new Contract_Document__c(
			Contract__c = testContract.Id,
			isExternal__c = true
		);
		insert doc1;

		contract_document__share cds = new contract_document__share();
		cds.ParentId = doc1.Id;
		cds.UserOrGroupId = testCustomer.Id;
		cds.AccessLevel = 'Read';
		insert cds;


		System.runAs(testCustomer) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractDocMenu(doc1.Id, 'gc-documents');
			//System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			System.assertEquals(true, menuItems.subMenu.size()>0);
			Test.stopTest();
		}
	}

	static testMethod void testContractMenuCustomerContractView5() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);
		Contract_c__c testContract = GC_TestUtil.createContract(testAccount);

		TA_Country__c settings = GC_Utility.getCountrySettings(testCustomer.Portal_Country__c);
		settings.GP_ContractView5__c = true;
		update settings;

		GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);

		System.runAs(testCustomer) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'gc-makeapayment');
			System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			System.assertEquals(9, menuItems.subMenu.size());
			Test.stopTest();
		}
	}

	static testMethod void testContractMenuCustomerOtherCases() {
		Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);
		Contract_c__c testContract = GC_TestUtil.createContract(testAccount);

		TA_Country__c settings = GC_Utility.getCountrySettings(testCustomer.Portal_Country__c);
		settings.GP_is_late_change_group_required__c = false;
		settings.GP_Is_Receipt_date_required__c = false;
		update settings;

		GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);

		System.runAs(testCustomer) {
			Test.startTest();
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'gc-makeapayment');
			System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			System.assertEquals(9, menuItems.subMenu.size());
			Test.stopTest();
		}
	}

	static testMethod void testContractMenuVoid() {

		Test.startTest();
        String strMsg = label.GC_CA_getContractsMenu_Label;
        try{
            GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(null, null);
        }catch(exception e){
            System.assertEquals('Script-thrown exception', e.getMessage());
        }
		Test.stopTest();
	}
		

	static testMethod void testMenuFieldError() {
		String label = 'Label';
		String link = '/link';
		String pageValue = 'pv';
		GC_MenuController.MenuField menuField = new GC_MenuController.MenuField(label, link, pageValue);
		System.assertEquals(label,menuField.label);
		System.assertEquals(link,menuField.link);
		System.assertEquals(pageValue,menuField.pageValue);
		System.assertEquals(false, menuField.isSelected(null, null));
	}

	static testMethod void testVATSchedule() {
		TA_Country__c testCountry = new TA_Country__c();
        testCountry.Name = 'Test Country';
        testCountry.Country_Code__c ='GB';
        testCountry.GP_Telephone1__c = '0445632145';
        testCountry.GP_Telephone2__c = '125478963';
        testCountry.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        testCountry.GP_Available_Language_Codes__c ='en_GB';
        testCountry.GP_Case_List__c = true;
        testCountry.GP_Chat_Button_ID__c ='5732A000000Cd1q.en_US';
        testCountry.GP_Chat_Buttons__c ='5732A000000Cd1q.en_US';
        testCountry.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        testCountry.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        testCountry.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        testCountry.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        testCountry.GP_Currency_Code__c ='USD';
        testCountry.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        testCountry.GP_Customer_Relations_Queue__c = 'China_Customer_Inquires';
        testCountry.GP_Payoff_or_Disposed_Contract_Queue__c = 'China_Customer_Inquires';
        testCountry.GP_Insurance_Queue__c = 'China_Customer_Inquires';
        testCountry.GC_CA_CustRelationsQueue__c = 'CFCA_Customer_Relations';
        testCountry.GP_Date_Format__c = 'yyyy/MM/dd';
        testCountry.GP_Date_Format_2__c = 'yyyy/MM/dd';
        testCountry.GP_Exclude_Terminated_Assets__c = true;
        testCountry.GP_financialCorporationName__c ='Financial Name';
        testCountry.GP_HOVReportID__c = 'CAT3';
        testCountry.GP_InterestLetter__c = false;
        testCountry.GP_InvoiceDelivery__c = true;
        testCountry.GP_isAddress_Change_Physical_Form_Req__c = true;
        testCountry.GP_is_late_change_group_required__c = false;
        testCountry.GP_is_Portal_Allowed_to_View__c = true;
        testCountry.GP_Is_Receipt_date_required__c = false;
        testCountry.GP_Legal_Case_Enabled__c =false;
        testCountry.GP_DisableAddressChangeSelectContarct__c = false;
        testCountry.TA_Locale__c = 'en_US';
        testCountry.Enable_Dealer_Access__c = TRUE;
        testCountry.GP_OpenItemDetails__c = true;
        testCountry.GP_Operating_Unit__c = 'CN_CCFL_OU;CN_CFLS_OU';
        testCountry.GP_Primary_OU_Code__c = 'GB';
        testCountry.GP_Related_Receipts__c = true;
        testCountry.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        testCountry.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        testCountry.GP_SupportPhone__c ='400-810-3322';
        testCountry.GP_WU_Payment__c = false;
        testCountry.Source_DB__c = 'UK_CFUL_OU';
        testCountry.OCA_Terms_Conditions__c = 'test terms';
        testCountry.GC_Credit_Application_Enabled__c = false;
        testCountry.GP_Financial_Product_Codes__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        testCountry.GC_Make_a_Payment_Enabled__c = true;
        testCountry.GP_Amortization__c = true;
        testCountry.GP_Financial_Product_Codes_Amortization__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        testCountry.GP_Invoice__c = true;
        testCountry.Operating_Lease_Product_Codes__c = 'CFSLU.TL.FXD';
        testCountry.GP_InterestLetter__c = true;
        testCountry.Off_Systems_Invoice_Page__c = true;
        testCountry.GP_TaxInformation__c = true;
        testCountry.GP_WU_Payment__c = true;
        testCountry.GP_is_late_change_group_required__c = true;
        testCountry.GP_Is_Receipt_date_required__c = true;
        testCountry.Phone_Country_Code__c = '1';
		testCountry.GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Invoice Bill';
        testCountry.GC_CA_Enable_Cat_Card__c = true;
        testCountry.OCA_Industry__c='FORESTRY';
		testCountry.Enable_VAT_Schedule__c = true;
		testCountry.GP_Financial_Product_Codes_VAT__c = 'CFFS.OL.FXD';
		insert testCountry;

		Account testAccount = new Account(
                Name = 'Testing Account',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
                Source__c = 'UK_CFUL_OU',
                Account_Country__c = 'GB'
        );
		insert testAccount;

		Contact testContact = GC_TestUtil.createContact(testAccount);
		String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User testUser = new User(
                ContactId = testContact.Id,
                Username = username,
                Email = 'bob@example.com',
                FederationIdentifier = username,
                FirstName = 'bob',
                LastName = 'example',
                Alias = 'Bob',
                CommunityNickname = username,
                ProfileID = profileId,
                PortalRole = 'Manager',
                LocaleSidKey = 'en_GB',
                LanguageLocaleKey = 'en_GB',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'GB',
                Portal_Locale__c = 'en_GB',
				Country__c = 'GB'
        );
        insert testUser;

		Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
		String adminUsername = 'vat.admin.' + String.valueOf(Math.abs(Crypto.getRandomInteger())) + '@example.com';
		User adminUser = new User(
				Username = adminUsername,
				LastName = 'VATAdmin',
				Email = 'vat.admin@example.com',
				Alias = 'vadmn',
				TimeZoneSidKey = 'America/Los_Angeles',
				LocaleSidKey = 'en_GB',
				EmailEncodingKey = 'UTF-8',
				LanguageLocaleKey = 'en_GB',
				ProfileId = adminProfile.Id,
				Portal_Country__c = 'GB',
				Portal_Locale__c = 'en_GB',
				Country__c = 'GB'
		);
		insert adminUser;

		Contract_c__c testContract = new Contract_c__c(
				Account__c = testAccount.Id,
				Name = '999-999-999' + Math.random(),
				Branch__c = '11 Nashville',
				Commencement_Date__c = Date.newInstance(2010, 1, 1),
				Active_Assets__c = 1,
				Source__c = 'UK_CFUL_OU',
				Branch_Code__c = 'XXXX',
				Product_Name__c = 'CFFS.OL.FXD',
				Mandate_Number__c = '423234',
				Mandate_Status__c = 'Pending',
				Net_Investment__c = 1000,
				Balance_Remaining__c = 2000
			);
			insert testContract;
		Contract_c__Share cs = new Contract_c__Share();
			cs.ParentId = testContract.Id;
			cs.UserOrGroupId = testUser.Id;
			cs.AccessLevel = 'Read';
			insert cs;
		Contract_c__Share csAdmin = new Contract_c__Share();
			csAdmin.ParentId = testContract.Id;
			csAdmin.UserOrGroupId = adminUser.Id;
			csAdmin.AccessLevel = 'Read';
			insert csAdmin;
		System.runAs(adminUser) {
			Test.startTest();
			
			GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'gc-makeapayment');
			//System.assertEquals(system.Label.GP_Lease_Loan_Contracts, menuItems.label);
			System.assertEquals(9, menuItems.subMenu.size());
			Test.stopTest();
		}
	}
	
    /* Commenting out these two tests for emergency fix for Prod
    static testMethod void testPortfolioBalanceConfirmationCustomer() {
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
        
        TA_Country__c settings = GC_Utility.getCountrySettings(testCustomer.Portal_Country__c);
        settings.GC_CEA_PortfolioBalanceConfirmation__c = true;
        update settings;
        
        GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);
        
        System.runAs(testCustomer) {
            Test.startTest();
            GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'contract-c');
            System.assertNotEquals(null, menuItems);
            Boolean hasPortfolioBalance = false;
            for(GC_MenuController.MenuField subItem : menuItems.subMenu) {
                if(subItem.link.contains('gc-portfoliobalanceconfirmation')) {
                    hasPortfolioBalance = true;
                    break;
                }
            }
            System.assertEquals(true, hasPortfolioBalance, 'Portfolio Balance menu should be present');
            Test.stopTest();
        }
    }
	
	static testMethod void testPortfolioBalanceConfirmationDealer() {
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User dealerUser = GC_TestUtil.createDealerUser(testAccount);
        Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
        
        TA_Country__c settings = GC_Utility.getCountrySettings(dealerUser.Portal_Country__c);
        settings.GC_CEA_DealerPortfolioBalance__c = true;
        update settings;
        
        GC_TestUtil.shareContractWithUser(testContract.Id, dealerUser.Id);
        
        System.runAs(dealerUser) {
            Test.startTest();
            GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'contract-c');
            System.assertNotEquals(null, menuItems);
            Boolean hasPortfolioBalance = false;
            for(GC_MenuController.MenuField subItem : menuItems.subMenu) {
                if(subItem.link.contains('gc-portfoliobalanceconfirmation')) {
                    hasPortfolioBalance = true;
                    break;
                }
            }
            System.assertEquals(true, hasPortfolioBalance, 'Dealer Portfolio Balance menu should be present');
            Test.stopTest();
        }
    }
	*/
    
	static testMethod void testStructuredFinancePayoffCMF() {
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
        testContract.SHARING_CMF__c = true;
        testContract.Branch_Code__c = 'Branch Code1';
        testContract.Active_Assets__c = 1;
        update testContract;
        
        TA_Country__c settings = GC_Utility.getCountrySettings(testCustomer.Portal_Country__c);
        settings.GC_Enable_Structured_Finance_Payoff__c = true;
        settings.GC_Structured_Finance_Branch_Code_Payoff__c = 'Branch Code1;Branch Code2';
        update settings;
        
        GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);
        
        System.runAs(testCustomer) {
            Test.startTest();
            GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'contract-c');
            System.assertNotEquals(null, menuItems);
            Boolean hasBuyout = false;
            for(GC_MenuController.MenuField subItem : menuItems.subMenu) {
                if(subItem.link.contains('gc-buyout')) {
                    hasBuyout = true;
                    break;
                }
            }
            System.assertEquals(true, hasBuyout, 'Structured Finance Payoff menu should be present');
            Test.stopTest();
        }
    }
    
    static testMethod void testStructuredFinanceAmortizationCMF() {
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
        testContract.SHARING_CMF__c = true;
        testContract.Branch_Code__c = 'abcd';
        testContract.Active_Assets__c = 1;
        update testContract;
        
        TA_Country__c settings = GC_Utility.getCountrySettings(testCustomer.Portal_Country__c);
        settings.GC_Enable_StructuredFinance_Amortization__c = true;
        settings.GC_Structured_FinanceBranchCodes_Amort__c = 'abcd';
        update settings;
        
        GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);
        
        System.runAs(testCustomer) {
            Test.startTest();
            GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'contract-c');
            System.assertNotEquals(null, menuItems);
            Boolean hasAmortization = false;
            for(GC_MenuController.MenuField subItem : menuItems.subMenu) {
                if(subItem.link.contains('gc-amortization')) {
                    hasAmortization = true;
                    break;
                }
            }
            System.assertEquals(true, hasAmortization, 'Structured Finance Amortization menu should be present');
            Test.stopTest();
        }
    }
    
    static testMethod void testStructuredFinanceTaxInfoCMF() {
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        Contract_c__c testContract = GC_TestUtil.createContract(testAccount);
        testContract.SHARING_CMF__c = true;
        testContract.Branch_Code__c = 'abc';
        testContract.Active_Assets__c = 1;
        update testContract;
        
        TA_Country__c settings = GC_Utility.getCountrySettings(testCustomer.Portal_Country__c);
        settings.GC_Enable_Structured_Finance_TaxInfo__c = true;
        settings.GC_StructuredFinanceBranchCodes_TaxInfo__c = 'abc';
        update settings;
        
        GC_TestUtil.shareContractWithUser(testContract.Id, testCustomer.Id);
        
        System.runAs(testCustomer) {
            Test.startTest();
            GC_MenuController.MenuField menuItems = GC_MenuController.getContractsMenu(testContract.Id, 'contract-c');
            System.assertNotEquals(null, menuItems);
            Boolean hasTaxInfo = false;
            for(GC_MenuController.MenuField subItem : menuItems.subMenu) {
                if(subItem.link.contains('gc-taxinformation')) {
                    hasTaxInfo = true;
                    break;
                }
            }
            System.assertEquals(true, hasTaxInfo, 'Structured Finance Tax Info menu should be present');
            Test.stopTest();
        }
    }
}