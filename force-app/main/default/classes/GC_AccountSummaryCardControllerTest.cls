@IsTest
public class GC_AccountSummaryCardControllerTest {
	 @testSetup
    static void setup() {
        GC_TestUtil.createGPProperties();
      
        Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
        Contract_c__c contract = GC_TestUtil.createContract(account);
        contract.Source__c = 'US';
        contract.Blocked_From_Portal__c = true;
        update contract;
        String accountID = account.Id;

        TA_Country__c testCountry = new TA_Country__c();
        testCountry.Name = 'Test Brazil';
        testCountry.Country_Code__c ='BR';
        testCountry.GP_Telephone1__c = '0445632145';
        testCountry.GP_Telephone2__c = '125478963';
        testCountry.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        testCountry.GP_Available_Language_Codes__c ='pt_BR';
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
        testCountry.GP_Primary_OU_Code__c = 'BR';
        testCountry.GP_Related_Receipts__c = true;
        testCountry.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        testCountry.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        testCountry.GP_SupportPhone__c ='400-810-3322';
        testCountry.GP_WU_Payment__c = false;
        testCountry.Source_DB__c = 'BR';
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
        testCountry.GP_ContractView5__c = true;
        testCountry.GC_Enable_Payment_History_Button__c = true;
        testCountry.GC_Enable_Open_Item_Button__c = true;
        testCountry.GC_Enable_Payment_in_Full_Button__c = true;
        testCountry.GC_Enable_Payment_in_Full__c = true;
        testCountry.GC_Enable_Clearance_Letter_Button__c = true;
        testCountry.GC_Enable_Clearance_Letter__c = true;
        testCountry.GP_Enable_invoices_button__c = true;
		insert testCountry;
        
        TA_Country__c testCountryUS = new TA_Country__c();
        testCountryUS.Name = 'Test US';
        testCountryUS.Country_Code__c ='US';
        testCountryUS.GP_Telephone1__c = '0445632145';
        testCountryUS.GP_Telephone2__c = '125478963';
        testCountryUS.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        testCountryUS.GP_Available_Language_Codes__c ='en_US';
        testCountryUS.GP_Case_List__c = true;
        testCountryUS.GP_Chat_Button_ID__c ='5732A000000Cd1q.en_US';
        testCountryUS.GP_Chat_Buttons__c ='5732A000000Cd1q.en_US';
        testCountryUS.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        testCountryUS.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        testCountryUS.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        testCountryUS.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        testCountryUS.GP_Currency_Code__c ='USD';
        testCountryUS.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        testCountryUS.GP_Customer_Relations_Queue__c = 'China_Customer_Inquires';
        testCountryUS.GP_Payoff_or_Disposed_Contract_Queue__c = 'China_Customer_Inquires';
        testCountryUS.GP_Insurance_Queue__c = 'China_Customer_Inquires';
        testCountryUS.GC_CA_CustRelationsQueue__c = 'CFCA_Customer_Relations';
        testCountryUS.GP_Date_Format__c = 'yyyy/MM/dd';
        testCountryUS.GP_Date_Format_2__c = 'yyyy/MM/dd';
        testCountryUS.GP_Exclude_Terminated_Assets__c = true;
        testCountryUS.GP_financialCorporationName__c ='Financial Name';
        testCountryUS.GP_HOVReportID__c = 'CAT3';
        testCountryUS.GP_InterestLetter__c = false;
        testCountryUS.GP_InvoiceDelivery__c = true;
        testCountryUS.GP_isAddress_Change_Physical_Form_Req__c = true;
        testCountryUS.GP_is_late_change_group_required__c = false;
        testCountryUS.GP_is_Portal_Allowed_to_View__c = true;
        testCountryUS.GP_Is_Receipt_date_required__c = false;
        testCountryUS.GP_Legal_Case_Enabled__c =false;
        testCountryUS.GP_DisableAddressChangeSelectContarct__c = false;
        testCountryUS.TA_Locale__c = 'en_US';
        testCountryUS.Enable_Dealer_Access__c = TRUE;
        testCountryUS.GP_OpenItemDetails__c = true;
        testCountryUS.GP_Operating_Unit__c = 'CN_CCFL_OU;CN_CFLS_OU';
        testCountryUS.GP_Primary_OU_Code__c = 'US';
        testCountryUS.GP_Related_Receipts__c = true;
        testCountryUS.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        testCountryUS.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        testCountryUS.GP_SupportPhone__c ='400-810-3322';
        testCountryUS.GP_WU_Payment__c = false;
        testCountryUS.Source_DB__c = 'US';
        testCountryUS.OCA_Terms_Conditions__c = 'test terms';
        testCountryUS.GC_Credit_Application_Enabled__c = false;
        testCountryUS.GP_Financial_Product_Codes__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        testCountryUS.GC_Make_a_Payment_Enabled__c = true;
        testCountryUS.GP_Amortization__c = true;
        testCountryUS.GP_Financial_Product_Codes_Amortization__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        testCountryUS.GP_Invoice__c = true;
        testCountryUS.Operating_Lease_Product_Codes__c = 'CFSLU.TL.FXD';
        testCountryUS.GP_InterestLetter__c = true;
        testCountryUS.Off_Systems_Invoice_Page__c = true;
        testCountryUS.GP_TaxInformation__c = true;
        testCountryUS.GP_WU_Payment__c = true;
        testCountryUS.GP_is_late_change_group_required__c = true;
        testCountryUS.GP_Is_Receipt_date_required__c = true;
        testCountryUS.Phone_Country_Code__c = '1';
		testCountryUS.GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Invoice Bill';
        testCountryUS.GC_CA_Enable_Cat_Card__c = true;
        testCountryUS.OCA_Industry__c='FORESTRY';
		testCountryUS.Enable_VAT_Schedule__c = true;
		testCountryUS.GP_Financial_Product_Codes_VAT__c = 'CFFS.OL.FXD';
        testCountryUS.GP_ContractView5__c = false;
        testCountryUS.GC_Enable_Payment_History_Button__c = true;
        testCountryUS.GC_Enable_Open_Item_Button__c = true;
        testCountryUS.GC_Enable_Payment_in_Full_Button__c = true;
        testCountryUS.GC_Enable_Payment_in_Full__c = true;
        testCountryUS.GC_Enable_Clearance_Letter_Button__c = true;
        testCountryUS.GC_Enable_Clearance_Letter__c = true;
        testCountryUS.GC_Enable_Contract_Documents_Button__c = true;
        testCountryUS.Enable_Documents__c = true;
        testCountryUS.GP_Dealer_Buyout__c = true;
        testCountryUS.GP_Buyout__c = true;
        testCountryUS.GP_Enable_Payoff_button__c = true;
        testCountryUS.GC_Enable_Amortization_Button__c =true;
        testCountryUS.Enable_Make_a_Payment_button__c = true;
        testCountryUS.GC_ContractBalance_label_Settings__c = 'GC_ModelNumber';
		insert testCountryUS;
    }

    static testMethod void testGetContracts() {
        Account testAccount = new Account(
            Name = 'Testing Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US'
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
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'US',
                Portal_Locale__c = 'en_US',
				Country__c = 'US'
        );
        insert testUser;
        
        System.runAs(testUser){ 
		Test.startTest();
            Account testAccount1 = new Account(
            Name = 'Testing Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US'
        );
        insert testAccount1;
            Contract_c__c contract = GC_TestUtil.createContract(testAccount1);
            contract.Source__c = 'US';
            contract.Blocked_From_Portal__c = true;
            contract.Legal_Status_Code__c = '53';
            update contract;
            
            String contractTitle = 'test';
            Boolean isLegalContract;
            String accountID = testAccount1.Id;
   
        List<GC_Utility.contractWrapper_CA> cw;
        cw = GC_AccountSummaryCardController.getContracts(true, accountID);
        
        GC_Utility.DetailedResponse responseCall = new GC_Utility.DetailedResponse();  
        if(cw.size()>0){
            GC_AccountSummaryCardController.checkNavigate(cw[0].Id);
        }
        for(GC_Utility.contractWrapper_CA c : cw)
            System.assert(c.Active_Assets>0, 'All contracts should be active');         
        cw = GC_AccountSummaryCardController.getContracts(false, accountID);
           
        if(cw.size()>0){
            GC_AccountSummaryCardController.checkNavigate(cw[0].Id);
        }
        for(GC_Utility.contractWrapper_CA c : cw)
            System.assert(c.Active_Assets==0, 'All contracts should be inactive');
        
        GC_AccountSummaryCardController.updateContractInfo(contractTitle,contract.Id);
        GC_AccountSummaryCardController.getContractDetails(contract.Id);
        
        GC_AccountSummaryCardController.contractTitleWrapper contw = new GC_AccountSummaryCardController.contractTitleWrapper();
        contw.Id = contract.Id;
        contw.Name = contract.Name;
        
        GC_AccountSummaryCardController.dueDateWrapper duedtw = new GC_AccountSummaryCardController.dueDateWrapper();
        duedtw.Id = contract.Id;
        duedtw.Name = contract.Name;
                
        GC_AccountSummaryCardController.contractWrapper contwp = new GC_AccountSummaryCardController.contractWrapper();
        contwp.ctw = contw;
        contwp.remaining_Balance = 10;
        contwp.duedate = duedtw;
        
        GC_AccountSummaryCardController.contractWrapper contw1p = new GC_AccountSummaryCardController.contractWrapper(contw,10,duedtw);
        
        GC_AccountSummaryCardController.ResponseWrapper resw = new GC_AccountSummaryCardController.ResponseWrapper();
        resw.isSuccess = true;
        resw.contractId = contract.Id;
        resw.contractTitle = 'Test Title';
        
        List<GC_Utility.contractWrapper> cw_list = new List<GC_Utility.contractWrapper>();
        GC_AccountSummaryCardController.cw_list = cw_list;
        }
		Test.stopTest();
	}

    static testMethod void testGetBRContracts() {
        Account testAccount = new Account(
            Name = 'Testing Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'BR',
            Account_Country__c = 'BR'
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
                LocaleSidKey = 'pt_BR',
                LanguageLocaleKey = 'pt_BR',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'BR',
                Portal_Locale__c = 'pt_BR',
				Country__c = 'BR'
        );
        insert testUser;

        Test.startTest();
        System.runAs(testUser) {
            Account testAccount1 = new Account(
            Name = 'Testing Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'BR',
            Account_Country__c = 'BR'
        );
        insert testAccount1;
            
            Contract_c__c contract = GC_TestUtil.createContract(testAccount1);
            contract.Source__c = 'BR';
            contract.Blocked_From_Portal__c = true;
            contract.Legal_Status_Code__c = '53';
            update contract;
            
            String contractTitle = 'test';
            Boolean isLegalContract;
            String accountID = testAccount1.Id;
            
            
            List<GC_Utility.contractWrapper_CA> cw;
            cw = GC_AccountSummaryCardController.getContracts(true, accountId);
            
            GC_Utility.DetailedResponse responseCall = new GC_Utility.DetailedResponse();
            
            if(cw.size()>0){
                GC_AccountSummaryCardController.checkNavigate(cw[0].Id);
            }

            for(GC_Utility.contractWrapper_CA c : cw)
                System.assert(c.Active_Assets>0, 'All contracts should be active');
            
                    
            cw = GC_AccountSummaryCardController.getContracts(false, accountID);
            
            if(cw.size()>0){
                GC_AccountSummaryCardController.checkNavigate(cw[0].Id);
            }

            for(GC_Utility.contractWrapper_CA c : cw)
                System.assert(c.Active_Assets==0, 'All contracts should be inactive');
            
            GC_AccountSummaryCardController.updateContractInfo(contractTitle,contract.Id);
            String contractTitlenew = null;
            GC_AccountSummaryCardController.updateContractInfo(contractTitlenew,contract.Id);
            GC_AccountSummaryCardController.getContractDetails(contract.Id);
            
            GC_AccountSummaryCardController.contractTitleWrapper contw = new GC_AccountSummaryCardController.contractTitleWrapper();
            contw.Id = contract.Id;
            contw.Name = contract.Name;
            
            GC_AccountSummaryCardController.dueDateWrapper duedtw = new GC_AccountSummaryCardController.dueDateWrapper();
            duedtw.Id = contract.Id;
            duedtw.Name = contract.Name;
                    
            GC_AccountSummaryCardController.contractWrapper contwp = new GC_AccountSummaryCardController.contractWrapper();
            contwp.ctw = contw;
            contwp.remaining_Balance = 10;
            contwp.duedate = duedtw;
            
            GC_AccountSummaryCardController.contractWrapper contw1p = new GC_AccountSummaryCardController.contractWrapper(contw,10,duedtw);
            
            GC_AccountSummaryCardController.ResponseWrapper resw = new GC_AccountSummaryCardController.ResponseWrapper();
            resw.isSuccess = true;
            resw.contractId = contract.Id;
            resw.contractTitle = 'Test Title';
            
            List<GC_Utility.contractWrapper> cw_list = new List<GC_Utility.contractWrapper>();
            GC_AccountSummaryCardController.cw_list = cw_list;
        }
		Test.stopTest();
    }
    
    //Start added new to cover GetUserCountryCode bye Amol
    static testMethod void testGetUserCountryCode() {
        User testUser = GP_TestData.createTestPortalUser();
        System.runAs(testUser){
        Test.startTest();
        String countryCode = GC_AccountSummaryCardController.getUserCountryCode();
        System.assert(!String.isBlank(countryCode));
        }
        Test.stopTest();
    }
      //End added new to cover GetUserCountryCode bye Amol
      
    static testMethod void testGetTooltip() {
        Test.startTest();
        String tooltip = GC_AccountSummaryCardController.getTooltip();
        System.assert(!String.isBlank(tooltip));
        Test.stopTest();
    }
    
    static testMethod void testgetSettings() {
        Test.startTest();
        GC_AccountSummaryCardController.InitDataWrapper wrap = GC_AccountSummaryCardController.getInitializationData();
        Test.stopTest();
    }
}