@isTest
public class GC_TestUtil {

    public static void createGPProperties() {
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW'));
        gpProperties.add(new GP_Properties__c(Name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG'));
        gpProperties.add(new GP_Properties__c(Name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'));
        gpProperties.add(new GP_Properties__c(Name = 'Admin Profile ID', value__c = '00eA0000000WhE0'));
        gpProperties.add(new GP_Properties__c(Name = 'NABC Profile ID', value__c = '00eF0000000FYdTIAW'));
        
        gpProperties.add(new GP_Properties__c(Name ='GC_customtile_Base_Url', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/sms/v1/queueMO'));
        gpProperties.add(new GP_Properties__c(Name = 'GP_CreateCWSAPI', Long_Value__c = 'createCwsApi'));
        gpProperties.add(new GP_Properties__c(Name = 'GP_GetCWSUserDataAPI', Long_Value__c = 'getUserCwsApi'));
        gpProperties.add(new GP_Properties__c(Name = 'Global_Registeration_URL', Long_Value__c = 'registrationURL'));
        gpProperties.add(new GP_Properties__c(Name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'cwsloginURL'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_MyCATFinancial_Base_Url', Long_Value__c = 'mycatfinancialURL'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_LiveAgentEndpointURL', Long_Value__c = 'chatEndpointURL'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_LiveAgentDeploymentURL', Long_Value__c = 'deploymentJSURL'));
        gpProperties.add(new GP_Properties__c(Name = 'EIS_Decrypt', Long_Value__c = 'eisDecryptApi'));
        
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2ContentType', Long_Value__c = 'application/x-www-form-urlencoded'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));        
		gpProperties.add(new GP_Properties__c(Name = 'PC_SMSQMO_ContentType', Long_Value__c = 'application/x-www-form-urlencoded'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_SMSQMO_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/sms/v1/queueMO'));
		gpProperties.add(new GP_Properties__c(Name = 'PC_SMSQMO_ShortCode1', Long_Value__c = 'JOINUS'));        
        gpProperties.add(new GP_Properties__c(Name = 'PC_SMSQMO_mText1', Long_Value__c = 'Whatever fake message the SMS has'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2_GrantType', Long_Value__c = 'implict'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2_ClientId', Long_Value__c = '12345'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2_ClientSecret', Long_Value__c = '1234567890'));
        gpProperties.add(new GP_Properties__c(Name = 'OCA_Sublink', Long_Value__c = '/mycatfinancial/s/gc-online-credit-application'));

        insert gpProperties;
    }

    public static Contract_c__c createContract(Account account) {
        Contract_c__c contract = new Contract_c__c();
        contract.Account__c = account.id;
        contract.Name = '999-999-999' + Math.random();
        contract.Branch__c = '11 Nashville';
        contract.Commencement_Date__c = Date.newInstance(2010, 1, 1);
        contract.Active_Assets__c = 1;
        contract.Source__c = 'CN_CFLS_OU';
        contract.Branch_Code__c = 'XXXX';
        contract.Product_Name__c = 'CFAL.OL.FXD';

        insert contract;
        return contract;
    }

    public static Asset__c createAsset(Contract_c__c contract, String serial) {
        Asset__c asset = createAsset(contract);
        asset.SerialNumber__c = serial;
        update asset;
        return asset;
    }

    public static Asset__c createAsset(Contract_c__c contract) {
        Asset__c asset = new Asset__c();
        asset.Contract_Number__c = contract.Id;
        insert asset;
        return asset;
    }

    public static Contact createContact(Account account) {
        Contact contact = new Contact(
                AccountId = account.id,
                LastName = account.name,
                Email = 'a' + Math.random() + '@example.com',
                Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
                Contact_Type__c = 'Customer',
                Country_of_Residence__c = 'United States',
                Contact_Source__c = 'Online',
                Phone='121 212121212',
                CommunityUserValidation__c = true,
                MobilePhone='12112 121212'
        );
        insert contact;
        return contact;
    }

    public static Contact createUserContact(String lastName, String firstName, String accountId, String email) {
        Contact userContact = new Contact(
            LastName = lastName,
            FirstName = firstName,
            AccountId = accountId,
            Email = email
        );
        insert userContact;
        return userContact;
    }

    public static Account createUserAccount(String name, String accountNumber){
        Account userAccount = new Account();
        userAccount.Name = name;
        userAccount.AccountNumber = accountNumber;
        insert userAccount;
        return userAccount;
    }

    public static Account createAccount(String name, String recordTypeName){
        Account newAccount = new Account(
                Name = name,
                RecordTypeId = AdminUtility.getAccountRecordTypeId(recordTypeName),
                Source__c = 'US',
                Account_Country__c = 'US',
                Enabled_for_OCA__c = true 
        );
        return newAccount;
    }

    public static Account createCardAccount(String name, String accountNumber, String recordTypeName, String arCountry, String ccan, String ownerId){
        Account cardAccount = new Account(
                Name = name,
                AccountNumber = accountNumber,
                RecordTypeId = AdminUtility.getAccountRecordTypeId(recordTypeName),
                Account_AR_Country__c = arCountry,
                Source__c = arCountry,
                Account_Country__c = arCountry,
                CCAN__c = ccan, 
                OwnerId = ownerId
        );
        insert cardAccount;
        return cardAccount;
    }

    public static Account createDealerAccount(String dealerCode) {
        Account dealerAccount = createAccount(dealerCode, 'Dealer_Account_Type');
        dealerAccount.dealer_code_del__c = dealerCode;
        insert dealerAccount;
        return dealerAccount;
    }

    public static Account createCustomerAccount(String name) {
        Account account = createAccount(name, 'Customer_Account_Type');
        insert account;

        User user1 = createUser(account);

        return account;
    }

     public static Account createCustomerAccountAU(String name) {
        Account account = createAccount(name, 'Customer_Account_Type');
        insert account;

        User user1 = createUserAU(account);

        return account;
    }
    public static Account createProspectAccount(String name) {
        Account account = createAccount(name, 'Prospect_Account_Type');
        insert account;

        User user1 = createUser(account);

        return account;
    }

    public static User createUSUser(Account account) {
        Contact contact = createContact(account);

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
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'US',
                Portal_Locale__c = 'en_US',
                cws_Id__c = '123'
        );
        insert user;
        return user;
    }

    public static User createCustomerUser(Contact contact, String locale, String portalCountry) {
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = contact.Email,
            FederationIdentifier = username,
            FirstName = contact.FirstName,
            LastName = contact.LastName,
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = locale,
            LanguageLocaleKey = locale,
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = portalCountry,
            Portal_Locale__c = locale,
            FPD_Division__c='Support',
            FPD_Office__c='Support',
            IsActive = true
        );
        insert user;
        return user;
    }

    public static User createUser(Account account) {
        Contact contact = createContact(account);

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
                LocaleSidKey = 'zh_CN',
                LanguageLocaleKey = 'zh_CN',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'CN',
                Country__c = 'CN',
                Portal_Locale__c = 'zh_CN'
        );
        insert user;
        return user;
    }

     public static User createUserAU(Account account) {
        Contact contact = createContact(account);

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
                LocaleSidKey = 'en_AU',
                LanguageLocaleKey = 'en_AU',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'AU',
                Country__c = 'AU',
                Portal_Locale__c = 'en_AU'
        );
        insert user;
        return user;
    }

    public static User createDealerUser(Account account) {
        Contact contact = createContact(account);

        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User user = new User(
                ContactId = contact.Id,
                Username = username,
                Email = 'testemail@cat.com',
                FederationIdentifier = 'fpdportaltestDealer',
                FirstName = 'Portal',
                LastName = 'Test',
                Alias = 'porttest',
                CommunityNickname = 'fpdporttest',
                ProfileID = profileId,
                Portal_Challenge_Question__c = 'Question',
                PortalRole = 'Manager',
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Portal_Country__c ='CN',
                Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }

    public static User createUSDealerUser(Account account) {
        Contact contact = createContact(account);

        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User user = new User(
                ContactId = contact.Id,
                Username = username,
                Email = 'testemail@cat.com',
                FederationIdentifier = 'fpdportaltestDealer',
                FirstName = 'Portal',
                LastName = 'Test',
                Alias = 'porttest',
                CommunityNickname = 'fpdporttest',
                ProfileID = profileId,
                Portal_Challenge_Question__c = 'Question',
                PortalRole = 'Manager',
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Portal_Country__c ='US',
                Portal_Locale__c ='en_US'
        );
        insert user;
        return user;
    }

    public static User createStandardUser(string username){
        Account acct = new Account(
                    Name = 'Test Portal Account',
                    recordTypeId = AdminUtility.getAccountRecordTypeId('Special_Dealer_Account_Type'),
                    Cust_Type_of_Business__c = 'C',
                    ccan__c = '13245',
                    dealer_code_del__c = '00140000',
                    source__c = 'CN',
                    Active_OCA_Status__c=  'Primary Application',
                    Account_Country__c = 'CN' // Data added...
            );
            insert acct;

            Contact contact = new Contact(
                    AccountId = acct.Id,
                    FirstName = 'Test',
                    LastName = 'Contact',
                    Email = 'testemail@cat.com',
                    Reason_for_No_Email__c = 'Does not have email address',
                    Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
                    Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
                    Contact_Source__c = 'Online'
            );
            insert contact;
            System.debug('The AccountId for Contact is ' + contact.AccountId);
        User user = new User(
                Username = username + '@cat.com',
                Email = username + '@cat.com',
                FederationIdentifier = username,
                FirstName = 'Standard',
                LastName = 'User',
                contactId = contact.Id,
                Alias = 'stdtestt',
                CommunityNickname = username,
                ProfileID = [Select id from Profile where Name = 'FPD-Dealer Partner' limit 1].id,
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'zh_CN',
                LanguageLocaleKey = 'zh_CN',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Country__c = 'CHINA',
                Portal_Country__c ='CN',
                Portal_Locale__c ='zh_CN'
        );
        insert user;
        System.debug('The contactId for the User is ' + user.contactId);
        return user;
    }

    public static User createStandardUSUser(string username){
        User user = new User(
                Username = username + '@cat.com',
                Email = username + '@cat.com',
                FederationIdentifier = username,
                FirstName = 'Standard',
                LastName = 'User',
                Alias = 'stdtestt',
                CommunityNickname = username,
                ProfileID = [Select id from Profile where UserType = 'Standard' limit 1].id,
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Country__c = 'US',
                Portal_Country__c ='US',
                Portal_Locale__c ='en_US'
        );
        insert user;
        return user;
    }
    
     public static User createOEBSUser(string username){
        User user = new User(
                Username = username + '@cat.com',
                Email = username + '@cat.com',
                FederationIdentifier = username,
                FirstName = 'Standard',
                LastName = 'User',
                Alias = 'stdtestt',
                CommunityNickname = username,
                ProfileID = [Select id from Profile where name = 'OEBS Standard Users' limit 1].id,
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Country__c = 'US',
                Portal_Country__c ='US',
                Portal_Locale__c ='en_US'
        );
        insert user;
        return user;
    }

    
    public static TA_Country__c createTestDataCountry() {
        TA_Country__c chinaSettings = new TA_Country__c();
        chinaSettings.Name = 'China';
        chinaSettings.Country_Code__c ='CN';
        chinaSettings.GP_Telephone1__c = '0445632145';
        chinaSettings.GP_Telephone2__c = '125478963';
        chinaSettings.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        chinaSettings.GP_Available_Language_Codes__c ='en_US;zh_CN';
        chinaSettings.GP_Case_List__c = true;
        chinaSettings.GP_Chat_Button_ID__c ='573290000000043.zh_CN';
        chinaSettings.GP_Chat_Buttons__c ='573290000000043.zh_CN';
        chinaSettings.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        chinaSettings.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        chinaSettings.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        chinaSettings.GP_CorpAddress1__c = '北京市朝阳区望京街8号 卡特彼勒大厦1701室 100102';
        chinaSettings.GP_Currency_Code__c ='CNY';
        chinaSettings.GP_Currency_Format__c = 'CNY : ###,##0.00';
        chinaSettings.GP_Customer_Relations_Queue__c = 'China_Customer_Inquires';
        chinaSettings.GP_Payoff_or_Disposed_Contract_Queue__c = 'China_Customer_Inquires';
        chinaSettings.GP_Insurance_Queue__c = 'China_Customer_Inquires';
		chinaSettings.GC_CA_CustRelationsQueue__c = 'CFCA_Customer_Relations';
        chinaSettings.GP_Date_Format__c = 'yyyy/MM/dd';
        chinaSettings.GP_Date_Format_2__c = 'yyyy/MM/dd';
        chinaSettings.GP_Exclude_Terminated_Assets__c = true;
        chinaSettings.GP_financialCorporationName__c ='卡特彼勒（中国）融资租赁有限公司';
        chinaSettings.GP_HOVReportID__c = 'CAT3';
        chinaSettings.GP_InterestLetter__c = false;
        chinaSettings.GP_InvoiceDelivery__c = true;
        chinaSettings.GP_isAddress_Change_Physical_Form_Req__c = true;
        chinaSettings.GP_is_late_change_group_required__c = false;
        chinaSettings.GP_is_Portal_Allowed_to_View__c = true;
        chinaSettings.GP_Is_Receipt_date_required__c = false;
        chinaSettings.GP_Legal_Case_Enabled__c =false;
        chinaSettings.GP_DisableAddressChangeSelectContarct__c = false;
        chinaSettings.TA_Locale__c = 'zh_CN';
        chinaSettings.Enable_Dealer_Access__c = TRUE;
        chinaSettings.GP_OpenItemDetails__c = true;
        chinaSettings.GP_Operating_Unit__c = 'CN_CCFL_OU;CN_CFLS_OU';
        chinaSettings.GP_Primary_OU_Code__c = 'CN';
        chinaSettings.GP_Related_Receipts__c = true;
        chinaSettings.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        chinaSettings.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        chinaSettings.GP_SupportPhone__c ='400-810-3322';
        chinaSettings.GP_WU_Payment__c = false;
        chinaSettings.Source_DB__c = 'CN_CCFL_OU';
        chinaSettings.OCA_Terms_Conditions__c = 'test terms';
        chinaSettings.GC_Credit_Application_Enabled__c = true;
        chinaSettings.GP_Financial_Product_Codes__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        chinaSettings.GC_Make_a_Payment_Enabled__c = true;
        chinaSettings.GP_Amortization__c = true;
        chinaSettings.GP_Financial_Product_Codes_Amortization__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        chinaSettings.GP_Invoice__c = true;
        chinaSettings.GP_InterestLetter__c = true;
        chinaSettings.Off_Systems_Invoice_Page__c = true;
        chinaSettings.GP_TaxInformation__c = true;
        chinaSettings.GP_WU_Payment__c = true;
        chinaSettings.GP_is_late_change_group_required__c = true;
        chinaSettings.GP_Is_Receipt_date_required__c = true;
        chinaSettings.GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Invoice Bill';
        chinaSettings.GC_CA_Enable_Cat_Card__c = false;
        chinaSettings.GC_CP_CatCredits_Intl__c = false;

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
        unitedStatesSettings.Enable_Make_Payment_Case__c = true;
        unitedStatesSettings.GC_CP_CatCredits_Intl__c = true;
        
        insert new List<TA_Country__c>{chinaSettings, unitedStatesSettings};

        Attachment a1 = new Attachment();
        a1.name='test-zh_CN';
        a1.Description = 'test';
        a1.body = Blob.valueOf('test');
        a1.parentId = chinaSettings.id;

        Attachment a2 = new Attachment();
        a2.name='test-en_US';
        a2.Description = 'test';
        a2.body = Blob.valueOf('test');
        a2.parentId = unitedStatesSettings.id;
        
        Attachment a3 = new Attachment();
        a3.name='GC_CA_test-zh_CN';
        a3.Description = 'test';
        a3.body = Blob.valueOf('test');
        a3.parentId = chinaSettings.id;

        Attachment a4 = new Attachment();
        a4.name='GC_CA_test-en_US';
        a4.Description = 'test';
        a4.body = Blob.valueOf('test');
        a4.parentId = unitedStatesSettings.id;

        insert new List<Attachment> {a1, a2, a3, a4};

        return chinaSettings;
    }

    public static TA_Country__c createTestCountry(String countryName, String countryCode, String currencyCode) {
        TA_Country__c country = new TA_Country__c();
        country.Name = countryName;
        country.Country_Code__c = countryCode;
        country.GP_Currency_Code__c = currencyCode;
        insert country;
        return country;
    }

    public static Account createTestAccount(string recordType) {
        if (recordType != 'Commercial_Account_Type') {
            Account acct = new Account(
                    Name = 'Test Portal Account',
                    recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
                    Cust_Type_of_Business__c = 'C',
                    ccan__c = '13245',
                    dealer_code_del__c = '00140000',
                    source__c = 'CN',
                    Active_OCA_Status__c=  'Primary Application',
                    Account_Country__c = 'CN' // Data added...
            );
            insert acct;

            Contact contact = new Contact(
                    AccountId = acct.Id,
                    FirstName = 'Test',
                    LastName = 'Contact',
                    Email = 'testemail@cat.com',
                    Reason_for_No_Email__c = 'Does not have email address',
                    Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
                    Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
                    Contact_Source__c = 'Online'
            );
            insert contact;

            return acct;
        }
        else {
            Account acct = new Account(
                    Name = 'Test Commercial Account',
                    recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
                    Cust_Type_of_Business__c = 'C',
                    ccan__c = '13245',
                    dealer_code_del__c = '00140000',
                    source__c = 'CN',
                    Active_OCA_Status__c=  'Primary Application',
                    account_ext_id__c = 'PORTAL_CA_13245',
                    SIC_Code__c = 'IBU'
                    //Account_Country__c = 'CN'
            );
            insert acct;

            Contact contact = new Contact(
                    AccountId = acct.Id,
                    FirstName = 'Test',
                    LastName = 'Contact',
                    Email = 'testemail@cat.com',
                    Reason_for_No_Email__c = 'Does not have email address',
                    Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
                    Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
                    Contact_Source__c = 'Online'
            );
            insert contact;

            return acct;
        }
    }

    public static Asset__c createTestPortalAsset(Contract_c__c contract) {
        Asset__c asset = createTestPortalAsset();
        asset.Contract_Number__r = contract;
        update asset;
        return asset;
    }

    public static Asset__c createTestPortalAsset() {
        Asset__c asset = new Asset__c();
        asset.name = 'test asset' + Math.random();
        asset.SerialNumber__c = '1234' + Math.random();
        insert asset;
        return asset;
    }

    public static Contract_c__c createTestPortalContract() {
        Contract_c__c cont = new Contract_c__c(
                Name = '001-test-000' + Math.random(),
                Source__c = 'CN_CCFL_OU',
                Branch__c = '11 Nashville',
                HOV_Invoices__c = '12345,678910',
                Country_Code__c = 'CN'
        );
        insert cont;
        return cont;
    }

    public static void createTetsGPCountrySettings(){
        GP_CountrySettings__c gpSettings = new GP_CountrySettings__c(
                Name = 'China',
                GP_Country_Code__c ='CN',
                security_key__c = '9XPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Ezzw=',
                GP_Dealer_Locator_Link__c = 'http://www.cat.com/zh_CN/support/dealer-locator.html#',
                GP_Dealer_Locator_Link2__c = 'http://www.cat.com/zh_CN/support/dealer-locator.html#',
                GP_Available_languages__c = 'en',
                GC_Community_Languages__c = 'en',
                Native_Country_Name__c = 'Canada',
                HOV_Use_Prefix__c = false,
                GP_Region__c = 'Region',
                GP_Tax_Letter_Type__c = 'Tax Letter'
        );

        GP_CountrySettings__c gpSettingsUS = new GP_CountrySettings__c(
                Name = 'United States',
                GP_Country_Code__c ='US',
                security_key__c = '9XPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Ezzw=',
                GP_Dealer_Locator_Link__c = 'http://www.cat.com/en_US/support/dealer-locator.html#',
                GP_Dealer_Locator_Link2__c = 'http://www.cat.com/en_US/support/dealer-locator.html#',
                GP_Available_languages__c = 'en',
                GC_Community_Languages__c = 'en',
                Native_Country_Name__c = 'United States',
                HOV_Use_Prefix__c = false,
                GP_Region__c = 'Region',
                GP_Tax_Letter_Type__c = 'Tax Letter'
        );

        insert new List<GP_CountrySettings__c>{gpSettings, gpSettingsUS};
    }

    public static void createTetsCPCountrySettings() {
        CP_CountrySettings__c cpSettings = new CP_CountrySettings__c(
                Name = 'China',
                security_key__c = '9XPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Ezzw=',
                WireAddress__c = 'TEST ADDRESS',
                WU_Speedpay_URL__c = 'http://speedpay'
        );

        CP_CountrySettings__c cpSettingsUS = new CP_CountrySettings__c(
                Name = 'US',
                security_key__c = '9XPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Ezzw=',
                WireAddress__c = 'TEST ADDRESS',
                WU_Speedpay_URL__c = 'http://speedpay'
        );
        insert new List<CP_CountrySettings__c>{
                cpSettings, cpSettingsUS
        };
    }

    public static void shareContractWithUser(String contractId, String userId) {
        Contract_c__Share  contractShare = new Contract_c__Share();
        contractShare.ParentId = contractId;
        contractShare.UserOrGroupId = userId;
        contractShare.AccessLevel = 'Read';
        insert contractShare;
    }

    public static void shareAccountWithUser(String accountId, String userId) {
        AccountShare accountShare = new AccountShare();
        accountShare.AccountId = accountId;
        accountShare.AccountAccessLevel = 'Read';
        accountShare.OpportunityAccessLevel = 'Read';
        accountShare.UserOrGroupId = userId;
        insert accountShare;
    }

    public static List<TA_QuoteSetting__c> createQuoteSettings(Id taCountryId){
        Map<String, Schema.RecordTypeInfo> quoteSettingRecordTypes = Schema.SObjectType.TA_QuoteSetting__c.getRecordTypeInfosByDeveloperName();

        Integer i = 0;
        Map<String, TA_QuoteSetting__c> quoteSettings = new Map<String, TA_QuoteSetting__c>();

        for (Schema.PicklistEntry ple : TA_QuoteSetting__c.Database_Field__c.getDescribe().getPicklistValues()) {
            TA_QuoteSetting__c qs = new TA_QuoteSetting__c();

            if (ple.value.contains('Dealer')) {
                qs.RecordTypeId = quoteSettingRecordTypes.get('TA_RT_Dealer_Quote_Settings_Record_Type').getRecordTypeId();
            }
            else if (ple.value.contains('FinanceLease') || ple.value.contains('Loan') || ple.value.contains('OperatingLease')) {
                qs.RecordTypeId = quoteSettingRecordTypes.get('TA_RT_Financial_Product_Record_Type').getRecordTypeId();
            }
            else if (ple.value.contains('Quote')) {
                qs.RecordTypeId = quoteSettingRecordTypes.get('TA_RT_Quote_Result_Record_Type').getRecordTypeId();
            }
            else {
                qs.RecordTypeId = quoteSettingRecordTypes.get('TA_RT_Quote_Input_Record_Type').getRecordTypeId();
            }

            qs.Country_Field__c = taCountryId;
            qs.Database_Field__c = ple.value;
            qs.English_Field_Name__c = ple.label;
            qs.Override__c = true;
            qs.Visible_to_Dealer__c = qs.Database_Field__c == 'OperatingLease' ? false : true;
            qs.Visible_To_Employee__c = true;
            qs.Sequence_Number__c = i;

            switch on Math.mod(i, 5) {
                when 0 {
                    qs.Field_Type__c = 'Free Form – Amount';
                    qs.Default_Value__c = '100';
                }
                when 1 {
                    qs.Field_Type__c = 'Free Form – Percent';
                    qs.Default_Value__c = '50%';
                }
                when 2 {
                    qs.Field_Type__c = 'Free Form – Amount or Percent';
                    qs.Default_Value__c = '50%';
                }
                when 3 {
                    qs.Field_Type__c = 'Choice';
                    qs.Choices__c = 'A,B,C,D,E,F';
                    qs.Default_Value__c = 'A,B';
                }
                when 4 {
                    qs.Field_Type__c = 'Other';
                    qs.Default_Value__c = 'Text';
                }
            }

            quoteSettings.put(ple.value, qs);
            i++;
        }

        quoteSettings.put('JPCTaxAmount', new TA_QuoteSetting__c(
                Country_Field__c = taCountryId,
                RecordTypeId = quoteSettingRecordTypes.get('TA_RT_Quote_Input_Record_Type').getRecordTypeId(),
                Database_Field__c = 'JPCTaxAmount',
                English_Field_Name__c = 'JPCTaxAmount',
                Field_Type__c = 'Other',
                IncludeinAPRcalculation__c = true,
                Include_in_Payment__c = 'Last',
                Default_value__c = '1%')
        );

        insert quoteSettings.values();

        List<TA_QuoteTranslation__c> quoteSettingTranslations = new List<TA_QuoteTranslation__c>();
        for (TA_QuoteSetting__c qs : quoteSettings.values()) {
            TA_QuoteTranslation__c qt = new TA_QuoteTranslation__c();
            qt.QuoteSetting__c = qs.Id;
            qt.English_Field_Name__c = qs.English_Field_Name__c;
            qt.Translated_Value__c = qs.Database_Field__c;
            qt.Translated_Choices__c = qs.Choices__c;
            qt.Language__c = 'en_US';
            quoteSettingTranslations.add(qt);
        }
        insert quoteSettingTranslations;

        return quoteSettings.values();
    }

    public static Id oppPartnerOpportunityRecordTypeId{
        get{
            if(String.isBlank(oppPartnerOpportunityRecordTypeId)){
                Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Opportunity;
                Map<String, Schema.RecordTypeInfo> oppRecordTypeInfo = cfrSchema.getRecordTypeInfosByDeveloperName();
                oppPartnerOpportunityRecordTypeId = oppRecordTypeInfo.get('Partner_Opportunity').getRecordTypeId();
            }
            return oppPartnerOpportunityRecordTypeId;
        }
        set;
    }

    public static Opportunity newPartnerOpportunity(String name, Id accountId, Integer expirationOffset, String stageName, String forecastCategoryName){
        Opportunity opp = new Opportunity();
        opp.Name = name;
        opp.CurrencyIsoCode = 'USD';
        opp.AccountId = accountId;
        opp.RecordTypeId = oppPartnerOpportunityRecordTypeId;
        opp.CloseDate = System.today().addDays(expirationOffset);
        opp.Expiration_Date__c = System.today().addDays(expirationOffset);
        opp.Amount = 600.00;
        opp.NextStep = 'Next';
        opp.StageName = stageName;
        opp.ForecastCategoryName = forecastCategoryName;
        opp.Detailed_Reason_for_Loss__c = 'DelayInInvoice';
        opp.Description = 'test description';
        opp.is_Competitive_Data_Available__c ='No';//Udhay
        return opp;
    }

    public static OpportunityLineItem newOpportunityLineItem(Id oppId, Id pbeId){
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.OpportunityId = oppId;
        oli.PricebookEntryId = pbeId;
        oli.Quantity = 2;
        oli.TotalPrice = 100.00;

        return oli;
    }

    public static IST__SuperTRUMP_Pricing_Quote__c newPricingQuote(Id oppId){
        IST__SuperTRUMP_Pricing_Quote__c pq = new IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        pq.put(opportunityField,oppId);
        //pq.Opportunity__c = oppId;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c = 5.4;
        pq.Net_Financed_Amount__c = 34356;
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly';
        pq.IST_Standard_Rate__c = 7.2;
        pq.Annual_Flat_Interest_Rate__c = 3.032;
        pq.IST__Payment_Timing__c = '20';
        pq.Hourly_Equivalent__c = 20;
        pq.Total_Interest_Paid__c = 100;
        pq.IST_Option__c = '50';
        pq.IST__Residual__c = 100;

        return pq;
    }

    public static Product2 newProduct(String name, String family, String prodCode){
        Product2 prod = new Product2();
        prod.Name = name;
        prod.Family = family;
        prod.ProductCode = prodCode;

        return prod;
    }

    public static Pricebook2 createPricebook(){
        Pricebook2 priceB = new Pricebook2();
        priceB.Name = 'UnitTestPriceBook';
        priceB.isActive = true;
        priceB.CurrencyIsoCode = 'USD';

        insert priceB;
        return priceB;
    }

    public static PricebookEntry newPricebookEntry(Id productId){
        PricebookEntry pbe = new PricebookEntry();
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = productId;
        pbe.UnitPrice = 10000;
        pbe.IsActive = true;
        pbe.UseStandardPrice = false;
        pbe.CurrencyIsoCode = 'USD';

        return pbe;
    }

    public static List<TA_QuoteTemplate__c> createQuoteTemplates(Integer count, Id accountId, List<Product2> products){
        List<TA_QuoteTemplate__c> templateList = new List<TA_QuoteTemplate__c>();
        for (Integer i = 0; i < count; i++) {
            TA_QuoteTemplate__c newQuoteTemplate = new TA_QuoteTemplate__c();
            newQuoteTemplate.Name = 'Template-' + i;
            newQuoteTemplate.Start_Date__c = System.Today();
            newQuoteTemplate.Expiration_Date__c = System.Today() + 10;
            newQuoteTemplate.Dealer_Account__c = accountId;
            newQuoteTemplate.Total_Price__c = 20;
            newQuoteTemplate.Tax_1__c = '100';
            newQuoteTemplate.Tax_2__c = '200';
            newQuoteTemplate.Tax_3__c = '300';
            newQuoteTemplate.Additional_Costs__c = '1000';
            newQuoteTemplate.Additional_Fees__c = '5000';
            newQuoteTemplate.Dealer_Notes__c = 'Example Note';
            newQuoteTemplate.Description__c = 'Examle Description';

            templateList.add(newQuoteTemplate);
        }
        insert templateList;

        List<TA_TemplateProduct__c> templateProducts = new List<TA_TemplateProduct__c>();
        for(TA_QuoteTemplate__c qt : templateList){
            for(Product2 prod : products){
                TA_TemplateProduct__c newTemplateProduct = new TA_TemplateProduct__c();

                newTemplateProduct.QuoteTemplate__c = qt.Id;
                newTemplateProduct.Product__c = prod.Id;
                newTemplateProduct.CurrencyIsoCode='USD';

                templateProducts.add(newTemplateProduct);
            }
        }
        insert templateProducts;

        return templateList;
    }

    public static AccountTeamMember createAccountTeamMember(Id accountId, Id userId){
        AccountTeamMember atm = new AccountTeamMember(
                AccountId = accountId,
                UserId = userId,
                TeamMemberRole = 'Territory Manager');
        insert atm;
        return atm;
    }
    
      //CPC Project Sprint 1

    public static List<Account> createCPCProgramsList (Integer count) {
        List<Account> tstProgramList = new List<Account>();
        for (Integer i = 0; i < count; i++) {

            Account tstProgram = new Account();
            tstProgram.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
            tstProgram.Name = 'Test Program ' + i;
            tstProgram.AccountNumber = String.valueOf(Math.random()) + i;
            tstProgram.Credit_Limit__c = 50000;
            tstProgram.Outstanding_Balance__c = 25000;
            tstProgramList.add(tstProgram);

        }

        insert tstProgramList;
        return tstProgramList;

    }
    
    public static MCF_Secure_Message_Center__c createSecureMessageCenter (Account testAccount , Contact testContact) {
        
        MCF_Secure_Message_Center__c testmessage = new MCF_Secure_Message_Center__c( Account__c = testAccount.Id,
                                                        Contact__c= testContact.Id,
                                                        Read__c = false,
                                                        Source_Database__c = testAccount.SOURCE__c,
                                                        Email_Address__c = 'test@gmail.com',
                                                        Date_and_Time_Sent_to_Inbox__c = DateTime.now(),
                                                        Message_Body__c='This is a sample message body',
                                                        Message_Subject__c = 'test subject',
                                                        Mobile_Number__c='999-888-0000'
                                                      );
          insert testMessage;
          Return testMessage;
        
        

    }
    
    public static Id testcreateContentDocumentLink (Id testMessageId , String title) {
       
          ContentVersion testContentVersion = new ContentVersion(PathOnClient = 'testfile.txt',
                                                               Title = title,
                                                              VersionData = Blob.valueOf('Test file contents.'));
          insert testContentVersion;
       
         ContentDocument testContentDocument = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE title =: title];
       
            ContentDocumentLink testContentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = testMessageId,
            ContentDocumentId = testContentDocument.Id,
            Visibility = 'AllUsers'
        );
        
        insert testContentDocumentLink;
       
       
        
        return testContentDocument.LatestPublishedVersionId;
       
       
        

    }
    
}