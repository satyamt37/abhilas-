@isTest
private class NA_PayoffController_UT {
	@testSetup
    static void setupTestData() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        CP_TestData.addCountrySettingsForTests();
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();

		TA_Country__c testCountry = new TA_Country__c();
        testCountry.Name = 'test';
        testCountry.Country_Code__c ='test';
        testCountry.GP_Telephone1__c = '0445632145';
        testCountry.GP_Telephone2__c = '125478963';
        testCountry.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        testCountry.GP_Available_Language_Codes__c ='en_US';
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
        testCountry.GP_Primary_OU_Code__c = 'US';
        testCountry.GP_Related_Receipts__c = true;
        testCountry.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        testCountry.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        testCountry.GP_SupportPhone__c ='400-810-3322';
        testCountry.GP_WU_Payment__c = false;
        testCountry.Source_DB__c = 'US';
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
		testCountry.Product_Codes_not_allowed_for_AutoPayoff__c = 'CFSL.DF.FXD';
        insert testCountry;
    }

	static testMethod void runTest(){
		generateTestData();
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
		system.debug('test contract = ' + testContract);
		Contract_Letter__c letterListItem = new Contract_Letter__c(Contract__c = testContract.Id);
    	insert letterListItem;
		Contract_Letter__c obj = new Contract_Letter__c(Contract__c = testContract.Id);
		obj.Letter_Type__c ='None';
		PageReference ref = Page.NA_Payoff;
		Test.setCurrentPageReference(ref);
		ApexPages.currentPage().getParameters().put('contractId',testContract.id);
		NA_PayoffController controller2 = new NA_PayoffController();
		//Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());
		//insert new CP_CountrySettings__c(name='ERROR',WU_Speedpay_URL__c = 'https://www.test.com',security_key__c = '8HPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Fake=', CP_WU_SpeedPay_Services__c = true); 
        
        // Added for ALM 2412
        generateTestData2();
		Contract_c__c testContract1 = [select Id from Contract_c__c where Name = 'test contract1' limit 1];
		system.debug('test contract = ' + testContract1);
		Contract_Letter__c letterListItem1 = new Contract_Letter__c(Contract__c = testContract1.Id);
    	insert letterListItem1;
		Contract_Letter__c obj1 = new Contract_Letter__c(Contract__c = testContract1.Id);
		obj1.Letter_Type__c ='None';
		PageReference ref1 = Page.NA_Payoff;
		Test.setCurrentPageReference(ref1);
		ApexPages.currentPage().getParameters().put('contractId',testContract1.id);
		NA_PayoffController controller1 = new NA_PayoffController();
		Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());
		insert new CP_CountrySettings__c(name='ERROR',WU_Speedpay_URL__c = 'https://www.test.com',security_key__c = '8HPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Fake=', CP_WU_SpeedPay_Services__c = true); 
        
        List<NA_PayoffController> lst = new List<NA_PayoffController>{controller2, controller1};
        // ALM 2412 Ends
        test.startTest();
        for(NA_PayoffController controller : lst) {
            
            controller.createdDate = Date.today() - 10;
			controller.generateletter();
            controller.selectedLetterType = 'Canada Auto Partial Payoff - English';
            controller.selectLetter();
            list<NA_PayoffController.assetwrapper> assetList = controller.getAssetList();
            boolean containsAsset = controller.getContainsAsset();
            system.assertEquals(true, containsAsset);
            ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
            controller.sortAssetByField();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
            controller.sortAssetByField();
            ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
            controller.sortAssetByField();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
            controller.sortAssetByField();
            ApexPages.currentPage().getParameters().put('srtColumn','DispositionDate');
            controller.sortAssetByField();
            ApexPages.currentPage().getParameters().put('srtColumn','Inventorydate');
            controller.sortAssetByField();
            
            PageReference assetPagebuttons = controller.BeginningAsset();
            assetPagebuttons = controller.NextAsset();
            //system.assertequals(2, controller.currentPageAsset);
            assetPagebuttons = controller.PreviousAsset();
            //system.assertequals(1, controller.currentPageAsset);
            assetPagebuttons = controller.EndAsset();
            //system.assertequals(3, controller.currentPageAsset);
            boolean disablevariable = controller.getDisablePreviousAsset();
            system.assertequals(false, disablevariable);
            disablevariable = controller.getDisableNextAsset();
            system.assertequals(true, disablevariable);
            integer pageNumber = controller.getPageNumberAsset();
            system.assertequals(3, pageNumber);
            pageNumber = controller.getTotalPagesAsset();
            system.assertequals(3, pageNumber);
            controller.generateletter();
            assetList[0].selected = true;
            controller.generateletter();
            controller.payoffReason = 'None';
            controller.generateletter();
            controller.payoffReason = 'Trading In';
            controller.generateletter();
            controller.payoffDate.Total_Past_Due__c = null;
            controller.generateletter();
            controller.payoffDate.Total_Past_Due__c = 0;
            controller.generateletter();
            controller.payoffDate.Total_Past_Due_Unpaid__c = null;
            controller.generateletter();
            controller.payoffDate.Total_Past_Due_Unpaid__c = 0;
            controller.generateletter();
            controller.payoffDate.Date__c = system.today();
            controller.generateLetter();
            
            controller.selectedLetterType = 'Canada Payoff Letter – English';
            controller.selectLetter();
            list<SelectOption> options = controller.getReasonList();
            list<SelectOption> letterTypes = controller.getLetterType();
            pageReference contractPage = controller.GoToContract();
            pageReference manualPayoffPage = controller.returnMaunalPayoff();
            boolean hasLetter = controller.getContainsLetterList();
            List<NA_PayoffController.ContractLetterVO> letterlist = controller.getLetterList();
            controller.payoffReason = 'Trading In';
            controller.payoffDate.Total_Past_Due__c = 0;
            controller.payoffDate.Total_Past_Due_Unpaid__c = 0;
            controller.payoffDate.Date__c = system.today();
            system.debug('payoff Date = ' + controller.payoffDate.Date__c);
            PageReference result = controller.generateLetter();
            controller.saveAttachment('dGVzdCBkb2N1bWVudA==');
            integer attCount = [select count() from Attachment where parentId IN (select Id from Contract_Letter__c where Contract__c =: testContract.Id)];
            system.assertEquals (true, attcount > 0);
            letterlist = controller.getLetterList();
            controller.selectedLetterType = 'IT Test';
            controller.selectLetter();
            controller.generateletter();
			Boolean sourceTest = controller.getValidSoruce();
            Boolean isItalian = controller.getItalianPayoffLetter();
            Boolean isMedLetter = controller.getIsMedLetter();
            Boolean isBillableDate = controller.getIsBillableDate();
			Pagereference goToTest = controller.GoToContract();
                              
        }
        NA_PayoffController objReference = new NA_PayoffController();
        PageReference reference = objReference.toredirect();
        test.stopTest();  
	}
	
	public static void generateTestData(){
		Profile p = [select Id from Profile where Name = 'System Administrator'];
		User user = new User(Alias = 'standt', Email='tester.McTester@test.org', 
		                    EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', FederationIdentifier='TestData1',
		                    LocaleSidKey='en_US', ProfileId = p.Id, Country__c = 'US', FPD_Office__c = 'NABC', Business_Division__c = 'Collections',
		                    TimeZoneSidKey='America/Los_Angeles', UserName='tester.McTester@test.org');
		insert user;
		Account testAccount = new Account (Name = 'test account');
		insert testAccount;
		Contract_c__c testContract = new Contract_c__c (Name = 'test contract', Account__c = testAccount.Id, Oldest_Reportable_Open_Billable_Date__c = system.today(), Source__c='Test', Product_Name__c = 'CFSL.DF.FXD');
		insert testContract;
		system.debug('test contract inserted');
        Covenant__c testCov = new Covenant__c (Account__c = testAccount.Id);
		insert testCov;
		Asset__c testAsset = new Asset__c (Name = 'test Asset', Contract_Number__c = testContract.Id, Account__c = testAccount.Id);
		insert testAsset;
		RecordType NoteRecordType = [select Id from RecordType where Name = 'General Note'];
		Task testnote = new Task (Description = 'test note', OwnerId = user.Id, RecordTypeId = NoteRecordType.Id , WhatId = testAccount.Id);
		insert testnote;
		insert new SB_Ref_Table__c(Name = 'test letter type', Country_Code__c = 'test', Object__c = 'test object',
		                            Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'test', Class__c = 'test');
		insert new SB_Ref_Table__c(Name = 'test account letter class 2', Country_Code__c = 'test', Object__c = 'test object',
		                            Company_Code__c = 'testcode', Letter_Code__c = 'testcode 2', Letter_Description__c = 'test', Class__c = '2');
		insert new Admin_Setting__c(name = 'WPS URL', text_value__c = 'wps url');
		insert new Admin_Setting__c(name = 'Att URL', text_value__c = 'att url');
		insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');
		Account testacct = [select Id from Account where Name = 'test account'];
		list<Asset__c> assetList = new list<Asset__c>();
		for(integer i=0; i<25; i++){
		    Asset__c a = new Asset__c(Contract_Number__c = testContract.Id, Account__c = testacct.Id);
		    assetList.add(a);
		}
		insert assetList;
		insert new SB_Ref_Table__c(Name = 'Canada Payoff Letter – English', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'TEST1', Letter_Description__c = 'test', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'Canada Auto Partial Payoff - English', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'Test2', Letter_Description__c = 'test', Class__c = '1');
        insert new SB_Ref_Table__c(Name = 'IT Test', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'ITAPPTRMPARLTR', Letter_Description__c = 'test', Class__c = '1', Manual_Fields__c = 'MED');
		
		
		insert new contract_letter__c( contract__c = testContract.Id, Letter_Type__c = 'Canada Payoff Letter');
	}
    
    public static void generateTestData2(){
		Profile p = [select Id from Profile where Name = 'System Administrator'];
		User user = new User(Alias = 'standt', Email='tester.McTester@test.org', 
		                    EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', FederationIdentifier='TestData2', 
		                    LocaleSidKey='en_US', ProfileId = p.Id, Country__c = 'US', FPD_Office__c = 'NABC', Business_Division__c = 'Collections',
		                    TimeZoneSidKey='America/Los_Angeles', UserName='tester1.McTester@test.org');
		insert user;
		Account testAccount = new Account (Name = 'test account');
		insert testAccount;
		Contract_c__c testContract = new Contract_c__c (Name = 'test contract1', Account__c = testAccount.Id, Oldest_Reportable_Open_Billable_Date__c = system.today(), Source__c='US', Net_Investment__c =99);
		insert testContract;
		system.debug('test contract inserted');
        Covenant__c testCov = new Covenant__c (Account__c = testAccount.Id);
		insert testCov;
		Asset__c testAsset = new Asset__c (Name = 'test Asset', Contract_Number__c = testContract.Id, Account__c = testAccount.Id);
		insert testAsset;
		RecordType NoteRecordType = [select Id from RecordType where Name = 'General Note'];
		Task testnote = new Task (Description = 'test note', OwnerId = user.Id, RecordTypeId = NoteRecordType.Id , WhatId = testAccount.Id);
		insert testnote;
		/*insert new SB_Ref_Table__c(Name = 'test letter type1', Country_Code__c = 'test1', Object__c = 'test object',
		                            Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'test', Class__c = 'test');
		insert new SB_Ref_Table__c(Name = 'test account letter class 21', Country_Code__c = 'test', Object__c = 'test object',
		                            Company_Code__c = 'testcode', Letter_Code__c = 'testcode 2', Letter_Description__c = 'test', Class__c = '2');
		insert new Admin_Setting__c(name = 'WPS URL', text_value__c = 'wps url');
		insert new Admin_Setting__c(name = 'Att URL', text_value__c = 'att url');
		insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');*/
		Account testacct = [select Id from Account where Name = 'test account' limit 1];
		list<Asset__c> assetList = new list<Asset__c>();
		for(integer i=0; i<25; i++){
		    Asset__c a = new Asset__c(Contract_Number__c = testContract.Id, Account__c = testacct.Id);
		    assetList.add(a);
		}
		insert assetList;
		/*insert new SB_Ref_Table__c(Name = 'Canada Payoff Letter – English', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'TEST1', Letter_Description__c = 'test', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'Canada Auto Partial Payoff - English', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'Test2', Letter_Description__c = 'test', Class__c = '1');
		
		
		insert new contract_letter__c( contract__c = testContract.Id, Letter_Type__c = 'Canada Payoff Letter');*/
	}
}