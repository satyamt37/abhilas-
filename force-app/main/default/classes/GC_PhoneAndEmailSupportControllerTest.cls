@IsTest
public with sharing class GC_PhoneAndEmailSupportControllerTest {
    @TestSetup
    public static void setup(){ 
        Account testDealer = GC_TestUtil.createDealerAccount('XX Test Dealer');
        Contact contactDealer = GC_TestUtil.createContact(testDealer);
        
        TA_Country__c unitedStatesSettings = new TA_Country__c();
        unitedStatesSettings.Name = 'United States';
        unitedStatesSettings.Country_Code__c ='US';
        unitedStatesSettings.GP_Telephone1__c = '0445632145';
        unitedStatesSettings.GP_Telephone2__c = '125478963';
        unitedStatesSettings.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        unitedStatesSettings.GP_Available_Language_Codes__c ='en_US';
        unitedStatesSettings.GP_Case_List__c = true;
        unitedStatesSettings.GP_Chat_Button_ID__c ='5732A000000Cd1q.en_US';
        unitedStatesSettings.GP_Chat_Buttons__c ='5732A000000Cd1q.en_US';
        unitedStatesSettings.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        unitedStatesSettings.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        unitedStatesSettings.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        unitedStatesSettings.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        unitedStatesSettings.GP_Currency_Code__c ='USD';
        unitedStatesSettings.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        unitedStatesSettings.GP_Customer_Relations_Queue__c = 'China_Customer_Inquires';
        unitedStatesSettings.GP_Payoff_or_Disposed_Contract_Queue__c = 'China_Customer_Inquires';
        unitedStatesSettings.GP_Insurance_Queue__c = 'China_Customer_Inquires';
        unitedStatesSettings.GC_CA_CustRelationsQueue__c = 'CFCA_Customer_Relations';
        unitedStatesSettings.GP_Date_Format__c = 'yyyy/MM/dd';
        unitedStatesSettings.GP_Date_Format_2__c = 'yyyy/MM/dd';
        unitedStatesSettings.GP_Exclude_Terminated_Assets__c = true;
        unitedStatesSettings.GP_financialCorporationName__c ='Financial Name';
        unitedStatesSettings.GP_HOVReportID__c = 'CAT3';
        unitedStatesSettings.GP_InterestLetter__c = false;
        unitedStatesSettings.GP_InvoiceDelivery__c = true;
        unitedStatesSettings.GP_isAddress_Change_Physical_Form_Req__c = true;
        unitedStatesSettings.GP_is_late_change_group_required__c = false;
        unitedStatesSettings.GP_is_Portal_Allowed_to_View__c = true;
        unitedStatesSettings.GP_Is_Receipt_date_required__c = false;
        unitedStatesSettings.GP_Legal_Case_Enabled__c =false;
        unitedStatesSettings.GP_DisableAddressChangeSelectContarct__c = false;
        unitedStatesSettings.TA_Locale__c = 'en_US';
        unitedStatesSettings.Enable_Dealer_Access__c = TRUE;
        unitedStatesSettings.GP_OpenItemDetails__c = true;
        unitedStatesSettings.GP_Operating_Unit__c = 'CN_CCFL_OU;CN_CFLS_OU';
        unitedStatesSettings.GP_Primary_OU_Code__c = 'US';
        unitedStatesSettings.GP_Related_Receipts__c = true;
        unitedStatesSettings.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        unitedStatesSettings.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        unitedStatesSettings.GP_SupportPhone__c ='400-810-3322';
        unitedStatesSettings.GP_WU_Payment__c = false;
        unitedStatesSettings.Source_DB__c = 'US';
        unitedStatesSettings.OCA_Terms_Conditions__c = 'test terms';
        unitedStatesSettings.GC_Credit_Application_Enabled__c = false;
        unitedStatesSettings.GP_Financial_Product_Codes__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        unitedStatesSettings.GC_Make_a_Payment_Enabled__c = true;
        unitedStatesSettings.GP_Amortization__c = true;
        unitedStatesSettings.GP_Financial_Product_Codes_Amortization__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        unitedStatesSettings.GP_Invoice__c = true;
        unitedStatesSettings.Operating_Lease_Product_Codes__c = 'CFSLU.TL.FXD';
        unitedStatesSettings.GP_InterestLetter__c = true;
        unitedStatesSettings.Off_Systems_Invoice_Page__c = true;
        unitedStatesSettings.GP_TaxInformation__c = true;
        unitedStatesSettings.GP_WU_Payment__c = true;
        unitedStatesSettings.GP_is_late_change_group_required__c = true;
        unitedStatesSettings.GP_Is_Receipt_date_required__c = true;
        unitedStatesSettings.Phone_Country_Code__c = '1';
        unitedStatesSettings.GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Invoice Bill';
        unitedStatesSettings.GC_CA_Enable_Cat_Card__c = true;
        unitedStatesSettings.OCA_Industry__c='FORESTRY';
        unitedStatesSettings.GC_CVA_Support_Phone__c='877-373-9550';
        unitedStatesSettings.GP_SupportPhone__c='1-800-651-0567';
        unitedStatesSettings.GC_CA_Commercial_Account_Phone__c='1-877-373-9511';
        unitedStatesSettings.GC_CAT_Credits_Support_Phone__c='1-877-373-9510';
        unitedStatesSettings.Disable_CatCard_emailUs_Link__c=true;
        unitedStatesSettings.Disable_CatCredit_emailUs_Link__c=true;
        insert unitedStatesSettings;
        Account testAccount = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        Contact contact = GC_TestUtil.createContact(testAccount);
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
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
            LanguageLocaleKey = 'en_us',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        insert user;
    }
    
    @IsTest
    static void testGetPhoneNumbers() {
        Account testAccount = [SELECT Id, Name, dealer_code_del__c FROM Account WHERE dealer_code_del__c = 'XX Test Dealer'];
        Contact contactDealer=[SELECT id,Name,AccountId from Contact WHERE AccountId =: testAccount.Id];
        
        User user = [SELECT Id, Name FROM User WHERE  Email = 'bob@example.com' LIMIT 1];
        Test.startTest();
        System.runAs(user){
            List<gc_PhoneAndEmailSupportController.Phonenumber> numbers = gc_PhoneAndEmailSupportController.getPhoneNumbers('gc-cva-hub');
            
            System.assertEquals(1, numbers.size());
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testGetContactUsPhoneNumber() {
        Id CommercialAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type')?.getRecordTypeId();
        Account testAccount = [SELECT Id, Name, dealer_code_del__c FROM Account WHERE RecordTypeId =: CommercialAccountRTId LIMIT 1];
        // Contact contactDealer=[SELECT id,Name,AccountId from Contact WHERE AccountId =: testAccount.Id];
        User user = [SELECT Id, Name FROM User WHERE  Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        System.runAs(user){
            List<gc_PhoneAndEmailSupportController.Phonenumber> numbers = gc_PhoneAndEmailSupportController.getPhoneNumbers('contactsupport');
            System.assert(numbers.size() > 0);
        }
        Test.stopTest();
    }
    @IsTest
    static void testGetContactUsPhoneNumberTwo() {
        Id CommercialAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type')?.getRecordTypeId();
        Account testAccount = [SELECT Id, Name, dealer_code_del__c FROM Account WHERE RecordTypeId =: CommercialAccountRTId LIMIT 1];
        User user = [SELECT Id, Name FROM User WHERE  Email = 'bob@example.com' LIMIT 1];
        Test.startTest();
        System.runAs(user){
            List<gc_PhoneAndEmailSupportController.Phonenumber> numbers = gc_PhoneAndEmailSupportController.getPhoneNumbers('gc-oca-application');
            System.assert(numbers.size() > 0);
        }
        Test.stopTest();
    }
    @IsTest
    static void testGetContactUsPhoneNumberThree() {
        Id CommercialAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type')?.getRecordTypeId();
        Account testAccount = [SELECT Id, Name, dealer_code_del__c FROM Account WHERE RecordTypeId =: CommercialAccountRTId LIMIT 1];
        User user = [SELECT Id, Name FROM User WHERE  Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        System.runAs(user){
            List<gc_PhoneAndEmailSupportController.Phonenumber> numbers = gc_PhoneAndEmailSupportController.getPhoneNumbers('gc-insurance');
            System.assert(numbers.size() > 0);
        }
        Test.stopTest();
    }
    @isTest 
    static void testCaseGetCatCardDisableEmail() {
        TA_Country__c countryRecord=[Select Id,Name,Disable_CatCard_emailUs_Link__c,Country_Code__c from TA_Country__c where Country_Code__c ='US']; 
        User user = [SELECT Id, Name FROM User WHERE  Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        System.runAs(user){
            Boolean resultView=gc_PhoneAndEmailSupportController.getCatCardEmailVisiblity();
            System.assertEquals(resultView,true);
            Test.stopTest();
        }
    }
    @isTest 
    static void testCaseGetCatCreditDisableEmail() {
        TA_Country__c countryRecord=[Select Id,Name,Disable_CatCredit_emailUs_Link__c,Country_Code__c from TA_Country__c where Country_Code__c ='US']; 
        User user = [SELECT Id, Name FROM User WHERE  Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        System.runAs(user){
            Boolean resultView=gc_PhoneAndEmailSupportController.getCatCreditEmailVisiblity();
            System.assertEquals(resultView,true);
            Test.stopTest();
        }
    }
    
}