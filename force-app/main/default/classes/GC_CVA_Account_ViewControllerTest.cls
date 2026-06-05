@isTest
public class GC_CVA_Account_ViewControllerTest {

    @testSetup
    static void setupTestData() {
        Id aftermarketRecordTypeId = Asset__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket').getRecordTypeId();
        Account testAccount = GC_TestUtil.createCustomerAccount('test');
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        Asset__c asset = new Asset__c(Name = 'test asset', 
                                        RecordtypeId = aftermarketRecordTypeId,
                                        Contract_Number__c = contract.Id,
                                        CVA_Status__c = 'Active',
                                        Agreement_Type__c = 'Used Asset',
                                        SerialNumber__c = '12345',
                                        Equipment_Configuration__c = 'test',
                                        Preventative_Maintenance__c = 'test',
                                        Model__c = 'test', 
                                        Product_Family__c = 'test', 
                                        Description__c = 'test', 
                                        Generation__c = 'test'
                                    );
        insert asset;
        List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
        for(integer p = 1; p<4; p++){
            string completed = 'NO';
            if (p > 2){
                completed = 'YES';
            }
            pmList.add(
                new Preventative_Maintenance__c(
                    Asset__c = asset.Id,
                    Completed__c = completed,
                    Interval_Name__c = 'interval ' + string.valueof(p*500),
                    Interval_Sequence__c = p*500
                )
            );
        }
        insert pmList;
        
        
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
		insert testCountry;
    }
    static testMethod void getContractAssetInfo() {
        Test.startTest();
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account];
        Contract_c__c contract =[select Id, Name, Payment_due_date_Account_Summary__c, CVA_Status__c, RecordType.DeveloperName, Active_Assets__c from Contract_c__c];
        contract.CVA_Status__c='ACTIVE';
        Id recTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
        contract.RecordTypeId = recTypeId;
        update contract;
        Asset__c asset=[SELECT Id, SerialNumber__c, CVA_Years__c, Model__c, Description__c,CVA_Hours__c,Current_Hours__c, Contract_Number__c,
                        (SELECT id, Interval_Sequence__c, Completed__c from Preventative_Maintenances__r order by Interval_Sequence__c asc)
                        from Asset__c];
        asset.Contract_Number__c=contract.Id;
        asset.SerialNumber__c='TESTAST';
        asset.Model__c='TESTAST';
        asset.CVA_Years__c ='20';
        asset.Description__c ='Hydralic Excavator';
        update asset;
        GC_CVA_Account_ViewController.accountContractAssetsWrapper res = GC_CVA_Account_ViewController.getContractAssetInfo(true,testAccount.Id);
        system.debug('res###'+ res.contractAssets);
       
        Test.stopTest();
        system.assert(res != NULL);
    }
    
     static testMethod void testgetCountryDetails() {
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
             GC_CVA_Account_ViewController.getCountryDetails(); 
         }
		Test.stopTest();
    }
}