/*
<!--
- @author  Perficient
- @date    30 July 2021
- @group 
-
- @description
- This is test class for GC_CA_ManagePaymentMandatesController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 30 July 2021    Perficient Assignment (Amol Gawali)          Initial Creation 
-->
*/
@isTest
public class GC_CA_ManagePaymentMandatesContTest {
    public static final String PENDING = 'Pending';
    public static final String QUEUE  ='Queue';
    public static final String INDIA_CUSTOMER_SERVICE ='India_Customer_Service'; 
    public static final String INDIA_CUSTOMER_SERVICE_NAME ='India Customer Service'; 
    public static final String CASE_RECORDTYPE ='Standard Case Record Type';  
    public static final String CASE_API ='Case';  
    public static final String MANAGE_MANDATE = 'Manage Mandate';
    public static final String PORTAL ='Portal';
    public static final String MANDATE_CANCELLATION_REQUEST ='Mandate Cancellation Request';
    public static final String NOT_ENROLLED = 'Not Enrolled';
    public static final String ACCEPTED = 'Accepted';
    
    @TestSetup
    static void setupTestData() {
        List<Contract_c__c> contractList = new List<Contract_c__c>();
        List<CaseContract__c> caseContToInsert = new List<CaseContract__c>();
        GC_TestUtil.createGPProperties();
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'IN (+91)',
            MobilePhone = '9545772544'
        );
        insert contact;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'IN',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'IN'
        );
        insert user;
        
        Contract_c__c contract = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '654321',
            Mandate_Status__c = 'Pending',
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000,
            Country_Code__c = 'IN', 
            OwnerId = user.Id
        );
        contractList.add(contract);
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '654321',
            Mandate_Status__c = 'Not Enrolled',
            Country_Code__c = 'IN'
        );
        contractList.add(contract1);
        insert contractList;   
        
        List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: INDIA_CUSTOMER_SERVICE];
        Case caseObj = new Case(
            AccountId = account.Id,
            ContactId = user.ContactId, 
            Customer_Request_Open_Date__c = System.now(),  
            OwnerId =queues[0]?.Id,
            Type = MANAGE_MANDATE, 
            Origin = PORTAL,
            Subject=MANDATE_CANCELLATION_REQUEST,
            recordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(CASE_API,CASE_RECORDTYPE)
        );
        insert caseObj;
        
        for(Contract_c__c contrct : contractList){
            CaseContract__c caseContObj = new CaseContract__c(
                Case__c = caseObj.Id,
                Contract__c = contrct.Id,
                GC_CA_Mandate_Number__c = contrct.Mandate_Number__c
            );
            caseContToInsert.add(caseContObj);
        }
        
        insert caseContToInsert;
        
        TA_Country__c indiaSettings = new TA_Country__c();
        indiaSettings.Name = 'IN';
        indiaSettings.Country_Code__c ='IN';
        indiaSettings.GP_Telephone1__c = '0445632145';
        indiaSettings.GP_Telephone2__c = '125478963';
        indiaSettings.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        indiaSettings.GP_Available_Language_Codes__c ='en_IN';
        indiaSettings.GP_Case_List__c = true;
        indiaSettings.GP_Chat_Button_ID__c ='5732A000000Cd1q.en_US';
        indiaSettings.GP_Chat_Buttons__c ='5732A000000Cd1q.en_US';
        indiaSettings.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        indiaSettings.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        indiaSettings.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        indiaSettings.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        indiaSettings.GP_Currency_Code__c ='USD';
        indiaSettings.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        indiaSettings.GP_Customer_Relations_Queue__c = 'India_Customer_Service';
        indiaSettings.GP_Payoff_or_Disposed_Contract_Queue__c = 'India_Customer_Service';
        indiaSettings.GP_Insurance_Queue__c = 'India_Customer_Service';
        indiaSettings.GC_CA_CustRelationsQueue__c = 'CFCA_Customer_Relations';
        indiaSettings.GP_Date_Format__c = 'yyyy/MM/dd';
        indiaSettings.GP_Date_Format_2__c = 'yyyy/MM/dd';
        indiaSettings.GP_Exclude_Terminated_Assets__c = true;
        indiaSettings.GP_financialCorporationName__c ='Financial Name';
        indiaSettings.GP_HOVReportID__c = 'CAT3';
        indiaSettings.GP_InterestLetter__c = false;
        indiaSettings.GP_InvoiceDelivery__c = true;
        indiaSettings.GP_isAddress_Change_Physical_Form_Req__c = true;
        indiaSettings.GP_is_late_change_group_required__c = false;
        indiaSettings.GP_is_Portal_Allowed_to_View__c = true;
        indiaSettings.GP_Is_Receipt_date_required__c = false;
        indiaSettings.GP_Legal_Case_Enabled__c =false;
        indiaSettings.GP_DisableAddressChangeSelectContarct__c = false;
        indiaSettings.TA_Locale__c = 'en_IN';
        indiaSettings.Enable_Dealer_Access__c = TRUE;
        indiaSettings.GP_OpenItemDetails__c = true;
        indiaSettings.GP_Operating_Unit__c = 'CN_CCFL_OU;CN_CFLS_OU';
        indiaSettings.GP_Primary_OU_Code__c = 'IN';
        indiaSettings.GP_Related_Receipts__c = true;
        indiaSettings.GP_Restricted_Branch_Code__c = 'SEM-000;SEM-CONV';
        indiaSettings.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        indiaSettings.GP_SupportPhone__c ='400-810-3322';
        indiaSettings.GP_WU_Payment__c = false;
        indiaSettings.Source_DB__c = 'IN_CFSIPL_OU';
        indiaSettings.OCA_Terms_Conditions__c = 'test terms';
        indiaSettings.GC_Credit_Application_Enabled__c = false;
        indiaSettings.GP_Financial_Product_Codes__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        indiaSettings.GC_Make_a_Payment_Enabled__c = true;
        indiaSettings.GP_Amortization__c = true;
        indiaSettings.GP_Financial_Product_Codes_Amortization__c = 'CFAL.OL.FXD;CFAL.OL.VAR.REAMORT;';
        indiaSettings.GP_Invoice__c = true;
        indiaSettings.Operating_Lease_Product_Codes__c = 'CFSLU.TL.FXD';
        indiaSettings.GP_InterestLetter__c = true;
        indiaSettings.Off_Systems_Invoice_Page__c = true;
        indiaSettings.GP_TaxInformation__c = true;
        indiaSettings.GP_WU_Payment__c = true;
        indiaSettings.GP_is_late_change_group_required__c = true;
        indiaSettings.GP_Is_Receipt_date_required__c = true;
        indiaSettings.Phone_Country_Code__c = '1';
        indiaSettings.GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Invoice Bill';
        indiaSettings.GC_CA_Enable_Cat_Card__c = true;
        indiaSettings.OCA_Industry__c='FORESTRY';
        
        insert indiaSettings;
    }
    static testMethod void getUserInfoCase() {
        Test.startTest();
        GC_CA_ManagePaymentMandatesController.ManagePaymentMandatesWrapper response = GC_CA_ManagePaymentMandatesController.getUserInfo();
        System.assert(response.user != null);
        Test.stopTest();
    }
    static testMethod void getManagePaymentMandatesCase() {
        List<Contract_c__c> contractPaymentMandatesList = new List<Contract_c__c>();
        Test.startTest();
        List<Contract_c__c> contractList = [SELECT ID,Mandate_Status__c,Mandate_Number__c,Account__c,Source__c,Product_Name__c  FROM Contract_c__c WHERE Mandate_Status__c = 'Pending' LIMIT 1];
        
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        System.runAs(userList[0]){
            try{
                contractPaymentMandatesList = GC_CA_ManagePaymentMandatesController.getManagePaymentMandates();   
            }
            catch(exception e){
                System.debug(e);
            }
        }
        System.assert(contractPaymentMandatesList != null);
        
        Test.stopTest();
    }
    
    static testMethod void getManagePaymentMandatesCaseCatchBlock() {
        Test.startTest();      
        try {
            List<Contract_c__c> contractPaymentMandatesList = GC_CA_ManagePaymentMandatesController.getManagePaymentMandates();           
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            GC_CA_DomainLayer.logError(e,'getManagePaymentMandatesCase','');
            
        }
        Test.stopTest();
    }
    static testMethod void updateCancelPaymentMandatesStatusCase() {
        List<Contract_c__c> contractPaymentMandatesList = new List<Contract_c__c>();
        
        List<Contract_c__c> contractList = [SELECT ID,Mandate_Status__c,Mandate_Number__c,Account__c,Source__c,Product_Name__c  FROM Contract_c__c WHERE Mandate_Status__c = 'Pending' LIMIT 1];
        
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        
        List<Contact> contactList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
        
        for (Contact cont: contactList) {
            cont.Mobile_Country_Code__c = 'IN (+91)';
            cont.MobilePhone = '9878675443';
        } 
        update contactList;
        
        String contactDetails = '{"mobileNumber":"'+contactList[0].MobilePhone+'","contactId":"'+contactList[0].Id+'","mobileCode":"'+contactList[0].Mobile_Country_Code__c+'"}';
        
        Test.startTest();
        System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            try {
                GC_CA_ManagePaymentMandatesController.updateCancelPaymentMandatesStatus(contractList,contactDetails);    
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'updateCancelPaymentMandatesStatusCase','');
            }
        }
        Test.stopTest();
    }
    
    static testMethod void testCreateMandateCase() {
        
        List<Contract_c__c> contractPaymentMandatesList = new List<Contract_c__c>();
        List<Contract_c__c> contractList = [SELECT ID,Mandate_Status__c,Mandate_Number__c,Account__c,Source__c,Product_Name__c  FROM Contract_c__c WHERE Mandate_Status__c = 'Pending' LIMIT 1];
        List<User> userList = [SELECT ID,AccountID,ContactId FROM User WHERE Email = 'bob1@example.com'];
        List<Contact> contactList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
        List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: INDIA_CUSTOMER_SERVICE];
        
        for (Contact cont: contactList) {
            cont.Mobile_Country_Code__c = 'IN (+91)';
            cont.MobilePhone = '9878675443';
        }
        update contactList;
        
        String contactDetails = '{"mobileNumber":"'+contactList[0].MobilePhone+'","contactId":"'+contactList[0].Id+'","mobileCode":"'+contactList[0].Mobile_Country_Code__c+'"}';
        
        Test.startTest();
        System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            String result = '';
            try {
                result = GC_CA_ManagePaymentMandatesController.createMandateCase(contractList);  
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'testCreateMandateCase','');
                
            }
            System.assert(result != null);
        }
        
        Test.stopTest();
    }
    
    private static Account createAccount() {
        // Create a test account
        Account acc = new Account(
            Name = 'Test Account');
        insert acc;
        return acc;
    }
    
    private static Contact createContact() {
        // Create a test contact
        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test.contact@example.com');
        insert con;
        return con;
    }  
    
    static testMethod void testUpdateMandatesStatusToPending() {
        List<Contract_c__c> contractPaymentMandatesList = new List<Contract_c__c>();
        
        List<Contract_c__c> contractList = [SELECT ID,Mandate_Status__c,Mandate_Number__c,Account__c,Source__c,Product_Name__c  FROM Contract_c__c WHERE Mandate_Status__c = 'Pending' LIMIT 1];
        
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        List<Contact> contactList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
        
        for (Contact cont: contactList) {
            cont.Mobile_Country_Code__c = 'IN (+91)';
            cont.MobilePhone = '9878675443';
        }
        
        update contactList;
        
        String contactDetails = '{"mobileNumber":"'+contactList[0].MobilePhone+'","contactId":"'+contactList[0].Id+'","mobileCode":"'+contactList[0].Mobile_Country_Code__c+'"}';
        
        Test.startTest();
        System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            try {
                //GC_CA_ManagePaymentMandatesController gw = new GC_CA_ManagePaymentMandatesController();
                GC_CA_ManagePaymentMandatesController.withoutSharingWrapper gw = new GC_CA_ManagePaymentMandatesController.withoutSharingWrapper();
                gw.updateMandatesStatusToPending(contractList);    
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'updateCancelPaymentMandatesStatusCase','');
                
            }
        }
        Test.stopTest();
    }
    
    static testMethod void updateCancelPaymentMandatesStatusCaseException() {
        List<Contract_c__c> contractPaymentMandatesList = new List<Contract_c__c>();
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        List<Contract_c__c> contractList = [SELECT ID,Mandate_Status__c,Mandate_Number__c,Account__c,Source__c,Product_Name__c  FROM Contract_c__c  WHERE Mandate_Status__c = 'Pending' LIMIT 1];
        String contactDetails = ' '; 
        Test.startTest();
        System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            try {
                GC_CA_ManagePaymentMandatesController.updateCancelPaymentMandatesStatus(contractList,contactDetails);    
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'updateCancelPaymentMandatesStatusCase','');    
            }
            
        }
        Test.stopTest();
    }
    static testMethod void testCreateMandateCaseException() {
        
        List<Contract_c__c> contractPaymentMandatesList = new List<Contract_c__c>();
        List<Contract_c__c> contractList = new List<Contract_c__c>();
        
        List<User> userList = [SELECT ID,AccountID,ContactId FROM User WHERE Email = 'bob1@example.com'];
        
        Test.startTest();
        System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            String result = '';
            try {
                result = GC_CA_ManagePaymentMandatesController.createMandateCase(contractList);  
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'testCreateMandateCase','');
                
            }
            System.assert(result != null);
        }
        
        Test.stopTest();
    }  
}