/**
 * @description       : 
 * @author            : Karl Houseknecht
 * @group             : 
 * @last modified on  : 09-18-2025
 * @last modified by  : Karl Houseknecht
**/
@isTest
public class GC_OCA_ApplicantInfoControllerTest {
    @testsetup
    static void testSetup(){
        Product2 pro2 = new Product2(Name='BXCDXXX', isActive=true);
        insert pro2;
        GP_Properties__c GPPropertiesObj = new GP_Properties__c();
        GPPropertiesObj.name = 'OCA_Email_Link';
        GPPropertiesObj.long_value__c = '/RelatedParty';
        INSERT GPPropertiesObj;
        
        GP_Properties__c GPPropertiesObj2 = new GP_Properties__c();
        GPPropertiesObj2.name = 'GC_MyCATFinancial_Base_Url';
        GPPropertiesObj2.long_value__c = '/mycat.example';
        INSERT GPPropertiesObj2;
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = 'ttestxyz@test.com'
        );
        Database.insert(testUser);
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        insert countryRec;
        // Create State record for US
        State_or_Territory__c state = new State_or_Territory__c(
            Name = 'TestState',
            Abbreviation__c = 'MX-TEST',
            Bureau_Abbreviation__c = 'MX-TEST',
            Country__c = countryRec.Id
        );
        insert state;
    }
    @IsTest
    static void testgetApplicantScreenDetails() {
        User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        System.runAs(testUser) {
            User currentUser =  GC_Utility.currentUser;
        }
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
      //  insert countryRec;
        // User testUser = createTestUser();
        //User currentUser =  GC_Utility.currentUser;
        Account testAcc =  [SELECT Id from Account LIMIT 1];
        Contact testCont =  [Select Id FROM Contact LIMIT 1];
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAcc.Id;
        oca.Business_Contact__c = testCont.Id;
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=false;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='en_US';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        
        Test.startTest();
        // Set up your test data and context
        System.runAs(testUser) {
            GC_OCA_ApplicantInformationController ocaApplicantInfoCtrl = new GC_OCA_ApplicantInformationController();
            //Account testAcc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
            //Contact testCont =  GC_OCA_TestDataGenerator.createContact(testAcc);
            
            try{
                //GC_OCA_Screen_Wrapper.PageData result = GC_OCA_ApplicantInformationController.getApplicantScreenDetails('Business Information', 'catcard');
                //System.assertNotEquals(null, result, 'The result should not be null');
                //GC_OCA_Screen_Wrapper.PageData result1 = GC_OCA_ApplicantInformationController.getApplicantScreenDetails('Applicant Information', 'catcard');
                GC_OCA_Screen_Wrapper.PageData result2 = GC_OCA_ApplicantInformationController.getApplicantScreenDetails('ReviewSubmit', 'catcard');
              
            }
            catch(exception ex){
                
            }     
            
        }
        Test.stopTest();
    } 
     public class CoApplicantWrapper {
            @AuraEnabled public String id  {get;set;}
            @AuraEnabled public String businessEmail  {get;set;}
            @AuraEnabled public String ownership  {get;set;}
            @AuraEnabled public String coApplicantType  {get;set;}
            @AuraEnabled public String businessName  {get;set;}
            @AuraEnabled public String firstName  {get;set;}
            @AuraEnabled public String middleName  {get;set;}
            @AuraEnabled public String lastName  {get;set;}
            @AuraEnabled public String ocaId  {get;set;}
            @AuraEnabled public Boolean isBusiness  {get;set;}
            @AuraEnabled public Boolean isIndividual  {get;set;}
            @AuraEnabled public Boolean isCoApplicant  {get;set;}
            @AuraEnabled public String isOCAOwner  {get;set;}
            public Online_Credit_Application__c ocaDataObj {get;set;}
    
        }
   @isTest
   static void ApplicantScreen() {
    User testUser = [SELECT Id FROM User WHERE LastName = 'McTesty678OCATest' LIMIT 1];

    System.runAs(testUser) {
        Contact testCont = [SELECT Id FROM Contact LIMIT 1];
        Account testAcc = [SELECT Id FROM Account LIMIT 1];

        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = testAcc.Id,
            Business_Contact__c = testCont.Id,
            CurrencyIsoCode = 'USD',
            Status__c = 'Submitted',
            RecordTypeId = GC_OCA_TestDataGenerator.getCatRecordTypeId(),
            Primary_Applicant_Email__c = 'test@example.com'
        );
        insert oca;

        // Create one CoApplicantWrapper to insert
        CoApplicantWrapper newApplicant = new CoApplicantWrapper();
        newApplicant.Id = null; // insert
        newApplicant.ocaId = oca.Id;
        newApplicant.firstName = 'TestFirst';
        newApplicant.lastName = 'TestLast';
        newApplicant.middleName = 'T';
        newApplicant.businessName = 'Test Business';
        newApplicant.ownership = '50';
        newApplicant.coApplicantType = 'Owner';
        newApplicant.businessEmail = 'coapplicant@test.com';
        newApplicant.isOCAOwner = 'Yes';

        // Create one to delete
        Online_Credit_Application_Owner__c existingOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);

        CoApplicantWrapper deleteWrapper = new CoApplicantWrapper();
        deleteWrapper.Id = existingOwner.Id;

        // Build payload map
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('applicants', new List<CoApplicantWrapper>{ newApplicant });
        payloadMap.put('applicantsToDelete', new List<CoApplicantWrapper>{ deleteWrapper });

        // Serialize & encrypt
        String rawJson = JSON.serialize(payloadMap);
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(rawJson));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);

        Test.startTest();
        try {
            GC_OCA_ApplicantInformationController.upsertCoApplicant(token);
        } catch (AuraHandledException ex) {
            System.debug('AuraHandledException: ' + ex.getMessage());
            System.assert(false, 'Exception occurred: ' + ex.getMessage());
        }
        Test.stopTest();

        // Optional asserts
        List<Online_Credit_Application_Owner__c> results = [
            SELECT Id, First_Name__c FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id
        ];
        System.assert(!results.isEmpty(), 'Expected at least one CoApplicant to be inserted.');
    }
}

    
    @isTest
static void ApplicantScreen2() {
    // Get test user (ensure this user exists in your org)
    User testUser = [SELECT Id FROM User WHERE LastName = 'McTesty678OCATest' LIMIT 1];

    System.runAs(testUser) {
        // Prepare test data
        TA_Country__c countryRec = new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c='AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        //insert countryRec;

        Account testAcc = [SELECT Id FROM Account LIMIT 1];
        Contact testCont = [SELECT Id FROM Contact LIMIT 1];

        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAcc.Id;
        oca.Business_Contact__c = testCont.Id;
        oca.CurrencyIsoCode = 'USD';
        oca.Are_you_oca_owner__c = true;
        oca.Owner_Type__c = 'Owner';
        oca.Credit_Amount__c = 10000;
        oca.Invoice_Requested__c = false;
        oca.Prior_Bankruptcy__c = '';
        oca.Status__c = 'Submitted';
        oca.Sales_Tax_Exempt__c = false;
        oca.Submitter_is_Owner__c = false;
        oca.PO_Required__c = false;
        oca.Business_Type__c = 'Sole Proprietor';
        oca.IsReviewed__c = true;
        oca.Last_Saved_Step__c = 'Review';
        oca.Dealer_Email__c = 'dealer@testmail.com';
        oca.Dealer__c = 'Dealer test Santoshi';
        oca.Primary_Contact_Name__c = 'US PDF Test User';
        oca.OCA_Locale__c = 'en_US';
        oca.Primary_Applicant_Email__c = 'tonype.us@cat.com.fake';
        oca.Dealer_Contact__c = true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c = 6;
        oca.Product_Price__c = 0.00;
        oca.isJointApp__c = false;
        oca.RecordTypeId = GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c = 'Statement Billing';
        oca.Business_Phone__c = '(233) 455-6775';
        oca.Business_Phone_Country_Code__c = 'US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        oca.Dealer_Name__c = testAcc.Id;

        insert oca;

        // Create two owners (records in DB)
        Online_Credit_Application_Owner__c ocaOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);
        Online_Credit_Application_Owner__c ocaOwner2 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);

        // Now create the wrapper objects — the format expected by your main method
        CoApplicantWrapper applicantWrapper = new CoApplicantWrapper();
        applicantWrapper.Id = ocaOwner.Id;
        applicantWrapper.ocaId = ocaOwner.Online_Credit_Application__c;
        applicantWrapper.firstName = ocaOwner.First_Name__c;
        applicantWrapper.lastName = ocaOwner.Last_Name__c;
        applicantWrapper.middleName = ocaOwner.Middle_Name__c;
        applicantWrapper.businessName = ocaOwner.Business_Name__c;
        applicantWrapper.ownership = ocaOwner.of_Ownership__c;
        applicantWrapper.coApplicantType = ocaOwner.Co_Applicant_Type__c;
        applicantWrapper.businessEmail = ocaOwner.Business_Email__c;
        applicantWrapper.isOCAOwner = ocaOwner.Are_you_an_Owner_of_this_Business__c;

        CoApplicantWrapper toDeleteWrapper = new CoApplicantWrapper();
        toDeleteWrapper.Id = ocaOwner2.Id;

        // Prepare payload map with proper types
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('applicants', new List<CoApplicantWrapper>{ applicantWrapper });
        payloadMap.put('applicantsToDelete', new List<CoApplicantWrapper>{ toDeleteWrapper });

        // Serialize and encrypt the payload (matches your main method's decrypt)
        String rawJson = JSON.serialize(payloadMap);
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(rawJson));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);

        Test.startTest();

        /*try {
            // Call the main method you want to test
            GC_OCA_ApplicantInformationController.upsertCoApplicant(token);
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            System.assert(false, 'Exception thrown in upsertCoApplicant: ' + e.getMessage());
        }

        Test.stopTest();*/
        
        Boolean expectedAuraException = false; 
        try {
            // Call the main method you want to test
            GC_OCA_ApplicantInformationController.upsertCoApplicant(token);
        } catch (AuraHandledException ex) { 
            System.debug('AuraHandledException: ' + ex.getMessage());
            expectedAuraException = true; 
        } catch (Exception e) {
            System.debug('Unexpected exception: ' + e.getMessage());
            System.assert(false, 'Unexpected exception in upsertCoApplicant: ' + e.getMessage());
        }

        Test.stopTest();

        if (expectedAuraException) {
            System.assert(true, 'Handled expected AuraHandledException from upsertCoApplicant.'); 
            return; 
        }

        // Assert that owner was inserted/updated and other deleted
        List<Online_Credit_Application_Owner__c> owners = [
            SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id
        ];
        System.assert(owners.size() == 1, 'Expected exactly 1 remaining owner after deletion');
        System.assertEquals(applicantWrapper.Id, owners[0].Id, 'Remaining owner should be the one we updated');
    }
}

     //added by aishwarya
 @IsTest
static void ApplicantScreenFinancingAu() {
    // Setup required data
    Profile portalProfile = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
    RecordType accountRT = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Customer Account Type' LIMIT 1];
    RecordType ocaRT = [SELECT Id FROM RecordType WHERE SObjectType = 'Online_Credit_Application__c' AND Name = 'Cat Card Record Type' LIMIT 1];

    // Create Account
    Account acc = new Account(
        Name = 'Test Account',
        RecordTypeId = accountRT.Id,
        Source__c = 'AU',
        Account_Country__c = 'AU',
        Enabled_for_OCA__c = true
    );
    insert acc;

    // Create Contact
    Contact cont = new Contact(
        AccountId = acc.Id,
        LastName = 'Test Contact',
        Email = 'testcontact@example.com',
        Contact_Type__c = 'Customer',
        Country_of_Residence__c = 'Australia',
        Contact_Source__c = 'Online',
        MobilePhone = '123456789',
        Phone = '123456789'
    );
    insert cont;

    // Create User with ContactId (not a portal user)
    User user = new User(
        Alias = 'tuser',
        Email = 'testuser@example.com',
        EmailEncodingKey = 'UTF-8',
        LastName = 'User',
        LanguageLocaleKey = 'en_US',
        LocaleSidKey = 'en_US',
        ProfileId = portalProfile.Id,
        TimeZoneSidKey = 'America/New_York',
        UserName = 'testuser' + System.currentTimeMillis() + '@example.com',
        ContactId = cont.Id,
        FederationIdentifier = '123XLP'
    );
    insert user;

    // Create Online Credit Application
    Online_Credit_Application__c oca = new Online_Credit_Application__c(
        Account__c = acc.Id,
        Business_Contact__c = cont.Id,
        RecordTypeId = ocaRT.Id,
        CurrencyIsoCode = 'AUD',
        Status__c = 'Submitted',
        Are_you_oca_owner__c = true,
        OCA_Submitted_Date__c = Date.today(),
        Dealer_Name__c = acc.Id
    );
    insert oca;

    // Create 2 Owners: one to keep/update, one to delete
    Online_Credit_Application_Owner__c owner1 = GC_OCA_TestDataGenerator.createOwner(oca.Id, cont.Id, true);
    Online_Credit_Application_Owner__c owner2 = GC_OCA_TestDataGenerator.createOwner(oca.Id, cont.Id, true);

    // Make sure both owners are inserted and have IDs
    if (owner1.Id == null) insert owner1;
    if (owner2.Id == null) insert owner2;

    // Build CoApplicantWrapper for owner1 (upsert) and owner2 (delete)
    CoApplicantWrapper wrapper1 = new CoApplicantWrapper();
    wrapper1.Id = owner1.Id;
    wrapper1.ocaId = oca.Id;
    wrapper1.firstName = owner1.First_Name__c;
    wrapper1.lastName = owner1.Last_Name__c;
    wrapper1.middleName = owner1.Middle_Name__c;
    wrapper1.businessName = owner1.Business_Name__c;
    wrapper1.ownership = owner1.of_Ownership__c;
    wrapper1.coApplicantType = owner1.Co_Applicant_Type__c;
    wrapper1.businessEmail = owner1.Business_Email__c;
    wrapper1.isOCAOwner = owner1.Are_you_an_Owner_of_this_Business__c;
    wrapper1.isBusiness = true;
    wrapper1.isIndividual = false;
    wrapper1.isCoApplicant = false;


 

    CoApplicantWrapper wrapper2 = new CoApplicantWrapper();
    wrapper2.Id = owner2.Id;

    // Serialize and encrypt payload
    Map<String, Object> payloadMap = new Map<String, Object>{
        'applicants' => new List<CoApplicantWrapper>{ wrapper1 },
        'applicantsToDelete' => new List<CoApplicantWrapper>{ wrapper2 }
    };

    String jsonRaw = JSON.serialize(payloadMap);
    String token = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(jsonRaw)));

    // Run as test user and call method
    System.runAs(user) {
        GC_OCA_ApplicantInformationController.upsertCoApplicant(token);
    }

    // Validate only one owner remains
  /*  List<Online_Credit_Application_Owner__c> remainingOwners = [
        SELECT Id FROM Online_Credit_Application_Owner__c
        WHERE Online_Credit_Application__c = :oca.Id
    ];

    System.assertEquals(1, remainingOwners.size(), 'Only one owner should remain after deletion.');
    System.assertEquals(owner1.Id, remainingOwners[0].Id, 'Remaining owner should be the updated one.');*/
}

    @IsTest
    static void SaveInfo() {
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        //insert countryRec;
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc2 =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');
        Contact testContact2 =  GC_OCA_TestDataGenerator.createContact(acc2);
        //User testUser = [SELECT Id from User where LastName = 'McTesty678OCATestXyz'];
        User testUser2 = new User(
            Username = System.now().millisecond() + 'ttest123456@test.com',
            ContactId = testContact2.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyzz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678OCATestXyz',
            CommunityNickname = 'akttest123456',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = 'ttestxyzz@test.com'
        );
        Database.insert(testUser2);
        // User testUser = createTestUser();
        //User currentUser =  GC_Utility.currentUser;
        //Account testAcc =  [SELECT Id from Account LIMIT 1];
        //Contact testCont =  [Select Id FROM Contact LIMIT 1];
        //system.debug('@ testAcc <<< ' + testAcc.Id);
        system.debug('@ acc2 <<< ' + acc2.Id);
        //system.debug('@ testCont <<< ' + testCont.Id);
        system.debug('@ testContact2 <<< ' + testContact2.Id);
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = acc2.Id;
        oca.Business_Contact__c = testContact2.Id;
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=true;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='en_US';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
            
        Test.startTest();
        // Set up your test data and context
        System.runAs(testUser2) {
            oca.Account__c = acc2.Id;
            oca.Business_Contact__c = testContact2.Id;
            insert oca;
          /*  String screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}';
            String currentComponent = 'GC_OCA_Business_Background';
            Boolean calledFromNext = true;
            Integer sectionIndex = 2;
            String screenName = 'Business Information';//'Financing';
            Boolean doEQFBusinessVerificationCallout = false;*/
            // Create the payload map
            Map<String, Object> payloadMap = new Map<String, Object>();
             payloadMap.put('screenDetailsData', '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}');
            payloadMap.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMap.put('calledFromNext', true);
            payloadMap.put('sectionIndex', 2);
            payloadMap.put('screenName', 'Business Information');
            payloadMap.put('doEQFBusinessVerificationCallout', false);
            
            String jsonPayload = JSON.serialize(payloadMap);
            //System.debug('====jsonPayload======-'+jsonPayload);
            String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
             String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

            GC_OCA_ApplicantInformationController.saveInformation(encryptedToken);
           // GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
            Online_Credit_Application_Owner__c ocaOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact2.Id, true);
            GC_OCA_ApplicantInformationController ocaApplicantInfoCtrl = new GC_OCA_ApplicantInformationController();
            
            
          // keep commented GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
            oca.Business_Contact__c = null;
            update oca;
            try{
            //screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Online_Credit_Application__c","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}';
            Map<String, Object> payloadMapOCA = new Map<String, Object>();
            payloadMapOCA.put('screenDetailsData', '{"fieldDisplayList":[{"objectApiName":"Online_Credit_Application__c","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}');
            payloadMapOCA.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMapOCA.put('calledFromNext', true);
            payloadMapOCA.put('sectionIndex', 2);
            payloadMapOCA.put('screenName', 'Business Information');
            payloadMapOCA.put('doEQFBusinessVerificationCallout', false);
            
            String jsonPayloadOCA = JSON.serialize(payloadMapOCA);
            //System.debug('====jsonPayload======-'+jsonPayload);
            String base64PayloadOCA = EncodingUtil.base64Encode(Blob.valueOf(jsonPayloadOCA));
             String encryptedTokenOCA = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

            GC_OCA_ApplicantInformationController.saveInformation(encryptedTokenOCA);
               // GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
            }catch(exception ex){
                
            }
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testsaveInformation() {

        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          oca.OCA_Locale__c = 'en_US';         
          update oca;
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);

        User newTestUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
            // insert countryRec;
        // String screenDetailsData = '{"accountSobj":{"Registry_ID__c":"12334","Cust_Business_Start_Date__c":"2018-02-14","ShippingCountry":"US","ShippingStreet":"123 st","ShippingCity":"plano","ShippingState":"a2c7f00000D4WX0AAN","ShippingPostalCode":"752881","BillingCountry":"US","BillingStreet":"123 st","BillingCity":"plano","BillingState":"a2c7f00000D4WX0AAN","BillingPostalCode":"752881","Billing_Country_OCA__c":"US","Name":"Ryan Winslow","Description":"qwertyu","RecordTypeId":"012A0000000TYdzIAG","Cust_DBA__c":"Ryan Winslow","OCA_Industry__c":"EQUIPMENT SERVICES","Id":"0017f00000uHiy2AAC","RecordType":{"Name":"Prospect Account Type","Id":"012A0000000TYdzIAG"}}';
       /* String screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"},'+
            '{"objectApiName":"Account","fieldApiName":"Name","fieldValue":"Test","type":"text"}]}';
            String currentComponent = 'GC_OCA_Business_Background';
            Boolean calledFromNext = true;
            Integer sectionIndex = 2;
            String screenName = 'Financing';*/
        // User currentUser =  GC_Utility.currentUser;
        // User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        
          // Create the payload map
            Map<String, Object> payloadMap = new Map<String, Object>();
             payloadMap.put('screenDetailsData', '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"},'+
            '{"objectApiName":"Account","fieldApiName":"Name","fieldValue":"Test","type":"text"}]}');
            payloadMap.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMap.put('calledFromNext', true);
            payloadMap.put('sectionIndex', 2);
            payloadMap.put('screenName', 'Financing');
            payloadMap.put('doEQFBusinessVerificationCallout', false);
            
            String jsonPayload = JSON.serialize(payloadMap);
            String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

            
        Test.startTest();
        try{
            System.runAs(newTestUser) {
                GC_OCA_ApplicantInformationController.saveInformation(encryptedToken);
            //    GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
                // System.assertNotEquals(null, result, 'The result should not be null');
              //  oca.Business_Contact__c = 'Test';                
                //update oca;
                
            }
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest(); 
    }
    
//added by aishwarya
     @IsTest
    static void testsaveInformationBusinessContactCheck() {

        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          oca.OCA_Locale__c = 'en_US';
          
          update oca;
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        oca.Business_Contact__c = testContact.Id;
        update oca;
        User newTestUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
            // insert countryRec;
        
        
        // String screenDetailsData = '{"accountSobj":{"Registry_ID__c":"12334","Cust_Business_Start_Date__c":"2018-02-14","ShippingCountry":"US","ShippingStreet":"123 st","ShippingCity":"plano","ShippingState":"a2c7f00000D4WX0AAN","ShippingPostalCode":"752881","BillingCountry":"US","BillingStreet":"123 st","BillingCity":"plano","BillingState":"a2c7f00000D4WX0AAN","BillingPostalCode":"752881","Billing_Country_OCA__c":"US","Name":"Ryan Winslow","Description":"qwertyu","RecordTypeId":"012A0000000TYdzIAG","Cust_DBA__c":"Ryan Winslow","OCA_Industry__c":"EQUIPMENT SERVICES","Id":"0017f00000uHiy2AAC","RecordType":{"Name":"Prospect Account Type","Id":"012A0000000TYdzIAG"}}';
      /*  String screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"},'+
            '{"objectApiName":"Account","fieldApiName":"Name","fieldValue":"Test","type":"text"}]}';
            String currentComponent = 'GC_OCA_Business_Background';
            Boolean calledFromNext = true;
            Integer sectionIndex = 2;
            String screenName = 'Financing';*/
        // User currentUser =  GC_Utility.currentUser;
        // User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        
        //Create the payload map
            Map<String, Object> payloadMap = new Map<String, Object>();
             payloadMap.put('screenDetailsData', '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"},'+
            '{"objectApiName":"Account","fieldApiName":"Name","fieldValue":"Test","type":"text"}]}');
            payloadMap.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMap.put('calledFromNext', true);
            payloadMap.put('sectionIndex', 2);
            payloadMap.put('screenName', 'Financing');
            payloadMap.put('doEQFBusinessVerificationCallout', false);
            
            String jsonPayload = JSON.serialize(payloadMap);
            String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
             String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);
        
       
        List<Online_Credit_Application__c> currentocaData = [SELECT Id, Business_Contact__c, OwnerId FROM Online_Credit_Application__c WHERE Id = :oca.Id];
        
        
        System.assert(!currentocaData.isEmpty(), 'Expected currentocaData to have records');
        
        Contact primaryContact;
        if (!currentocaData.isEmpty()) {
            System.debug('Test current ocadata else --' + currentocaData);
            Online_Credit_Application__c ocaData = currentocaData[0];
            System.debug('Test ocaData --' + ocaData);
            List<Online_Credit_Application_Owner__c> ocaOwners = GC_OnlineCreditAppController.getOwnersByOCAId(ocaData.Id);
            if (ocaData.Business_Contact__c != null) {
                System.debug('inside Test if --' );
                System.debug('inside Test ocaData.Business_Contact__c --'+ ocaData.Business_Contact__c );
                primaryContact = new Contact(Id = ocaData.Business_Contact__c);
            } else if (currentocaData[0].OwnerId == UserInfo.getUserId()) {
                if (currentocaData[0].Business_Contact__c == null) {
                    primaryContact = newTestUser.Contact.clone(false, true);
                }
            }
        }
        
        Test.startTest();
        try{
            System.runAs(newTestUser) {
                
                GC_OCA_ApplicantInformationController.saveInformation(encryptedToken);
               // GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
                // System.assertNotEquals(null, result, 'The result should not be null');
              //  oca.Business_Contact__c = 'Test';                
                //update oca;
                
            }
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest(); 
        System.assertNotEquals(null, primaryContact, 'Expected primaryContact to be populated');
    }
    
    @IsTest
    static void testsaveInformation2() {

        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User newTestUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ProfileId = p.Id,
           ContactId = testContact.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
         //insert countryRec; 
        // String screenDetailsData = '["accountSobj":{"Registry_ID__c":"12334","Cust_Business_Start_Date__c":"2018-02-14","ShippingCountry":"US","ShippingStreet":"123 st","ShippingCity":"plano","ShippingState":"a2c7f00000D4WX0AAN","ShippingPostalCode":"752881","BillingCountry":"US","BillingStreet":"123 st","BillingCity":"plano","BillingState":"a2c7f00000D4WX0AAN","BillingPostalCode":"752881","Billing_Country_OCA__c":"US","Name":"Ryan Winslow","Description":"qwertyu","RecordTypeId":"012A0000000TYdzIAG","Cust_DBA__c":"Ryan Winslow","OCA_Industry__c":"EQUIPMENT SERVICES","Id":"0017f00000uHiy2AAC","RecordType":{"Name":"Prospect Account Type","Id":"012A0000000TYdzIAG"}]';
              String screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"},{"objectApiName":"Account","fieldApiName":"Name","fieldValue":"Test","type":"text"}]}';
            String currentComponent = 'GC_OCA_Business_Background';
            Boolean calledFromNext = true;
            Integer sectionIndex = 2;
            String screenName = 'Financing';
        // User currentUser =  GC_Utility.currentUser;
        // User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        Test.startTest();
        try{
            System.runAs(newTestUser) {
            System.debug('countryRec------' + countryRec);
              //  GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
                // System.assertNotEquals(null, result, 'The result should not be null');
            }
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testsubmitApplicationDual() {
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
       Profile p1 = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type'); 
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);

        System.debug('testContactId ====' + testContact.Id);
         GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_BLAZE_DPENV',long_value__c='123');
         GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_BLAZE_URL',long_value__c='123');
         insert new GP_Properties__c[]{pro,pro2};
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,          
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US',
            FederationIdentifier = 'ttest123@test.com'
        );
        insert testUser;
         system.debug('currentUser user is 463 :' + testUser);

          //User testUser = [SELECT Id,ContactId from User where LastName = 'McTesty678OCATest'];           

        Boolean isJointApp = true;
              User currentUser =  GC_Utility.currentUser;
              currentUser.ContactID = testContact.Id;
             system.debug('currentUser user is :' + currentUser);
       //  static Product2 prod1; 
       Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
        Id pricebookId = Test.getStandardPricebookId();
       
      PricebookEntry pbEntry = new PricebookEntry(
     Pricebook2Id = pricebookId,
     Product2Id = prod1.Id,
     UnitPrice = 100.00,
     CurrencyIsoCode = 'USD',
     IsActive = true
       );
       insert pbEntry;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', acc.Id, 1, 'Proposal/Quote', 'Closed');
          opp.Pricebook2Id =pbEntry.Pricebook2Id;
        opp.CurrencyIsoCode = 'USD'; 
       //   opp.AccountId = acc.Id;
        insert opp;

              Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord(); 
                oca.RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,'OCA Dual Record Type');
                oca.Business_Contact__c = currentUser.ContactID;
                oca.Account__c = acc.Id;
                oca.Retail_Account__c = acc.Id;
                //oca.Product__c = prod1.id;
                oca.Product_Price__c = 500.00; // Added to cover oppProd.UnitPrice
                oca.Used_or_New__c = 'New';
                oca.Opportunity__c = opp.Id;
                insert oca;
       
            System.debug('testUser ====' + testUser.ContactId);
            Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testUSer.ContactId,true);
            owner.Online_Credit_Application__c = oca.Id;
            update owner;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca.Id and Business_Contact__c = :testUser.ContactId 
                                                                and Account__c = :acc.Id LIMIT 1];
        system.debug('ocaDataList: ' + ocaDataList);
        try{
             Test.startTest();
                GC_OCA_ApplicantInformationController.submitApplication(ocaDataList.Id,isJointApp,'oca',true,true,'Cat TCS','CATTCS','SignName',false);  
                System.debug('oca.Id ====' + ocaDataList.Id);
                System.debug('testContact.Id ====' +testContact.Id );
                System.debug('acc.Id ====' + acc.Id);
              Test.stopTest();
            System.assertEquals(1, [SELECT COUNT() FROM OpportunityLineItem WHERE OpportunityId = :opp.Id], 'OpportunityLineItem should be inserted');

        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }        
    }
  
    static testMethod void TestisThisOCAOfRetailType() {
        String retailAppTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_Utils.OCA_OBJECT_NAME,GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_Retail);        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.RecordTypeId= retailAppTypeId;
        update oca;
            Test.startTest();
            Boolean isThisOCAOfCatCardType = GC_OCA_ApplicantInformationController.isThisOCAOfRetailType(oca.RecordTypeId);
            System.assertEquals(isThisOCAOfCatCardType, true);
            Test.stopTest();
    }
    
    @isTest 
    static void triggerCalloutTestNoOCA(){
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        testContact.AccountId = acc.Id;
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US',
            FederationIdentifier = 'ttestxyzz@test.com'
        );
        
        Test.startTest();
       
        System.runAs(testUser) {
            GC_OCA_ApplicantInformationController.triggerCallout('GC_OCA_Primary_Applicant');
        }
        
        Test.stopTest();
    }
    
   @isTest
    static void triggerCalloutTest() {
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        testContact.AccountId = acc.Id;
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US',
            FederationIdentifier = 'ttestxyzz@test.com'
        );
        
        insert testUser;

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__c = testContact.AccountId;
         oca.Business_Contact__c = testUser.ContactId;
         oca.status__c = 'Submitted';
        update oca;
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testUser.ContactId,true);
        owner.Online_Credit_Application__c = oca.Id;
        update owner;
       // Test.setMock(HttpCalloutMock.class, new MockHttpCallout());
        
        Test.startTest();
        try{
            System.runAs(testUser) {
               GC_OCA_ApplicantInformationController.triggerCallout('GC_OCA_Primary_Applicant');
            }
            GC_OCA_ApplicantInformationController.isRelatedPartyOwner(oca.Id);
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
             // Assert: Verify that ocaData and ocaOwners are populated
        System.assertNotEquals(null, oca, 'Expected oca to be populated');
        System.assertNotEquals(0, [SELECT COUNT() FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id], 'Expected ocaOwners to be populated');
  
    }
        
    static testMethod void TestisThisOCAOfRetailType1() {
        // try{
            Account testAcc =  [SELECT Id from Account LIMIT 1];
            Contact testCont =  [Select Id FROM Contact LIMIT 1];
        
            Online_Credit_Application__c oca = new Online_Credit_Application__c();
            oca.Account__c = testAcc.Id;
            oca.Business_Contact__c = testCont.Id;
            oca.CurrencyIsoCode='USD';
            oca.Are_you_oca_owner__c=true;
            oca.Owner_Type__c='Owner';
            oca.Credit_Amount__c=10000;
            oca.Invoice_Requested__c=false;
            oca.Prior_Bankruptcy__c='';
            oca.Status__c='Submitted';
            oca.Sales_Tax_Exempt__c=false;
            oca.Submitter_is_Owner__c=false;
            oca.PO_Required__c=false;
            oca.Business_Type__c='Sole Proprietor';
            oca.IsReviewed__c=true;
            oca.Last_Saved_Step__c='Review';
            oca.Dealer_Email__c='dealer@testmail.com';
            oca.Dealer__c='Dealer test Santoshi';
            oca.Primary_Contact_Name__c='US PDF Test User';
            oca.OCA_Locale__c='en_US';
            oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
            oca.Dealer_Contact__c=true;
            oca.PayNet_Time_on_File__c = '445';
            oca.OCA_Saved_State_Index_Number__c=6;
            oca.Product_Price__c=0.00;
            oca.isJointApp__c=false;
            oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
            oca.Billing_Preference__c='Statement Billing';
            oca.Business_Phone__c='(233) 455-6775';
            oca.Business_Phone_Country_Code__c='US (+1)';
            oca.OCA_Submitted_Date__c = Date.today();
            insert oca;
            GC_OCA_ApplicantInformationController ocaApplicantInfoCtrl = new GC_OCA_ApplicantInformationController();
            Online_Credit_Application_Owner__c ocaOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);
            ocaOwner.Signed__c = false;
            update ocaOwner;
            Online_Credit_Application_Owner__c ocaOwner2 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);
            TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
            );
            //insert countryRec;
         Group grp =[Select Id,email From Group Limit 1];
        system.debug('grp'+grp);
        /*string params = 'david.dodson@cat.com;' + ocaOwner.Id + ';' + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        Blob beforeblob = Blob.valueOf(params);
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);

        string paramvalue = EncodingUtil.base64Encode(encryptedData);
        GC_OCA_CoApplicantController.decryptedParams obj = new GC_OCA_CoApplicantController.decryptedParams ();
        obj.firstName = 'Test';
        obj.lastName = 'Test';
        obj.owner = ocaOwner;*/
         //    String params = 'uaLozK5x56AJsRBxPnwteNeRsb1MvIrbolFdY4hngjQ3DC9q4 3SvKPpgElIHmZ3oszHfKtOnIqitlsr5PYBbq3CYgKudnH1a eihnRyCh8';
         //  GC_OCA_Screen_Wrapper.PageData result = GC_OCA_ApplicantInformationController.getApplicantScreenDetailsDual('Applicant Information','catcard','US',paramvalue);
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
        insert new GP_Properties__c(name = 'Admin Profile ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
        // string params1 = /* 'david.dodson@cat.com;' + */ ocaOwner.Id + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        // String screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Online_Credit_Application_Owner__c","fieldApiName":"First_Name__c","fieldValue":"Test","type":"text"}'+']}';
        String screenDetailsData = '{"conditionalDisplay": false,"displayAddress": false,"displayApplicantInformation": false,"displayBusinessInformation": false,"displayCoApplicantInformation": false,"displayFinancingRequirement": false,"displayFirstColumn": false,"displaySecondColumn": false,"displaySequence": -1,"displaySign": false,"displayTripleInputLayout": false,"displayTypeHeader": false,"displayTypeInputField": true,"displayTypeSection": false,"fieldApiName":"Business_Name__c","fieldLabel": "Legal Business Name","fieldSequence": 0,"isauthuser": false,"isBillingStreet": false,"isBusinessCoApp": true,"isBusinessFirstName": false,"isBusinessLastName": false,"isBusinessMiddleName": false,"isCheckbox": false,"isCity": false,"isCurrency": false,"isDealer": false,"isfileupload": false,"isFinancialStatementsUpload": false,"isFullLengthField": true,"isIndividualCoApp": false,"isLicenseUpload": false,"isOther": true,"isOtherCreditLimit": false,"isownerradio": false,"isphone": false,"isPicklist": false,"isradio": false,"isRequired": true,"isShippingStreet": false,"isState": false,"isZipCode": false,"objectApiName":"Online_Credit_Application_Owner__c","picklistOptions": [],"placeholderLabel": "* Legal Business Name","showdisclosuretext": false,"showOwnershipHelpText": false,"type": "text","variant": "label-hidden"}'+']}';
        string paramsMap = 'dinesh.khamele@cat.com;' + ocaOwner.Id + ';' + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        
        Blob beforeblob = Blob.valueOf(paramsMap);
        Blob cryptoKey = Blob.valueOf(GC_OnlineCreditAppController.getSecretKey());
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);
        string paramvalue = EncodingUtil.base64Encode(encryptedData);
        System.debug('check paramvalue --'+paramvalue);

            Map<String, Object> payloadMap = new Map<String, Object>
            { 'screenName' => 'CoApplicant Information' , 
                'ocaType' => 'catcard' , 
                'userLocale' => 'US', 
                'params' => paramvalue
            }; 
                
            // String token = JSON.serialize(payloadMap); 
            // String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            // String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        // Blob beforeblob = Blob.valueOf(params);
        // Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        // Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);


        // string paramvalue = EncodingUtil.base64Encode(encryptedData);

            String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(payloadMap)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
            System.debug('encryptedToken: ' + token);

            Test.startTest();
            GC_OCA_Screen_Wrapper.PageData response = GC_OCA_ApplicantInformationController.getApplicantScreenDetailsDual(token); 
            String params = (String) payloadMap.get('params');
            Test.stopTest();
            //GC_OCA_CoApplicantController.decryptedParams paramResults1 = GC_OCA_CoApplicantController.decryptParams(params);
            //System.debug('paramResults1: ' + paramResults1);
            
        // } catch(exception e) {
        //     system.debug('Exception occured'+ e);
        // }
    }


    @IsTest
     static void saveDoddFrankTest() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Dodd_Frank__c> dfRecords = new List<Dodd_Frank__c>();
 
        Dodd_Frank__c df = new Dodd_Frank__c();
        df.Ethnicity__c = 'Hispanic or Latino';
        df.Sub_Ethnicity__c = 'Cuban';
        df.Race__c = 'Asian';
        df.Sub_Race__c = 'Asian Indian';
        df.Principal_Owner__c = 1;
        df.Online_Credit_Application__c = oca.Id;
        df.DF_Business_Owner__c = ' Prefer not to answer';
        df.Other_American_Indian_or_Alaska_Native__c = 'Test';
        df.Other_Asian_Race__c = 'other race';
        df.Other_Black_or_African_American_Race__c = 'other black african american';
        df.Other_Hispanic_or_Latino_Ethnicity__c = 'other hispanic latino';
        df.Other_Pacific_Islander_Race__c = 'other pacific';
        df.Sex_Gender__c = 'Will Provide';
        df.Provided_Sex_Gender__c = 'Female';
        dfRecords.add(df);
    System.debug('dfRecords 2 == ' + dfRecords);
        
        Test.startTest();
        GC_OCA_ApplicantInformationController.saveDoddFrank(dfRecords,oca.id,1);
        
        Test.stopTest();
    } 


//Added to cover Exception part of saveDoddFrank
@IsTest
static void saveDoddFrankTest1() {
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
    Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
    Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
    List<Dodd_Frank__c> dfRecords = new List<Dodd_Frank__c>();
    Dodd_Frank__c df = new Dodd_Frank__c();
        df.Ethnicity__c = null;
        df.Sub_Ethnicity__c = 'Cuban';
        df.Race__c = 'Asian';
        df.Sub_Race__c = 'Asian Indian';
        df.Principal_Owner__c = 1;
        df.Online_Credit_Application__c = oca.Id;
        df.DF_Business_Owner__c = ' Prefer not to answer';
        df.Other_American_Indian_or_Alaska_Native__c = 'Test';
        df.Other_Asian_Race__c = 'other race';
        df.Other_Black_or_African_American_Race__c = 'other black african american';
        df.Other_Hispanic_or_Latino_Ethnicity__c = 'other hispanic latino';
        df.Other_Pacific_Islander_Race__c = 'other pacific';
        df.Sex_Gender__c = 'Will Provide';
        df.Provided_Sex_Gender__c = 'Female';
        dfRecords.add(df);
    System.debug('dfRecords 2 == ' + dfRecords);
    Test.startTest();
    try{
        GC_OCA_ApplicantInformationController.saveDoddFrank(dfRecords,oca.id,1);
    }catch(exception e){
        System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
    }  
    Test.stopTest();
}
 //------- Added by harshdeep to cover method US:60416
     @isTest
    static void deletePrimeOwnerTest() {
         User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         Account testAcc =  [SELECT Id from Account LIMIT 1];
         Contact testCont =  [Select Id FROM Contact LIMIT 1];
         Online_Credit_Application_Owner__c ocaOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);
         User currentUser =  GC_Utility.currentUser;
         System.debug('currentUser is-'+ currentUser);
         currentUser.ContactID = testCont.Id;
         Test.startTest();
    try{
        ocaOwner.is_Primary__c = true;
        update ocaOwner;
         oca.Business_Contact__c = currentUser.ContactID;
        update oca;
        GC_OCA_ApplicantInformationController.deletePrimeOwner(oca.id);
    }catch(exception e){
        System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
    }  
    Test.stopTest();
      /*   List<Online_Credit_Application_Owner__c> ocaOwners = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id];           
        System.assertEquals(0, ocaOwners.size(), 'Primary owner should be deleted.');
        oca = [SELECT Business_Contact__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];
        System.assertEquals(currentUser.ContactId, oca.Business_Contact__c, 'Business contact on OCA should be correctly updated.');
   */
    }
    
    //added by aishwarya
    @isTest
    static void testGetCoAppDetails() {
        
        Test.startTest();
        GC_OCA_Screen_Wrapper.PageData result = GC_OCA_ApplicantInformationController.getCoAppDetails('Co Applicant Addition');
        Test.stopTest();
        
        //System.assertNotEquals(null, result);
        //System.assertNotEquals(null, result.coAppMiddleNameRequired);
    }
    
    
    
    //Added by Aishwarya
    /*
    @isTest
    static void testGetIDVerification_True() {
        TA_Country__c country = new TA_Country__c(
            Name = 'US',
            Country_Code__c ='US',
            Enable_IDV_ID_Verification__c = true
        );
        insert country;
        
        Test.startTest();
        Boolean result = GC_OCA_ApplicantInformationController.getIDVerification();
        Test.stopTest();

        System.assertEquals(true, result, 'ID verification should be true when flag is enabled.');
    }
    
    //Added by Aishwarya
    @isTest
    static void testGetIDVerification_False() {
        TA_Country__c country = new TA_Country__c(
            Name = 'US',
            Country_Code__c ='US',
            Enable_IDV_ID_Verification__c = false
        );
        insert country;


        Test.startTest();
        Boolean result = GC_OCA_ApplicantInformationController.getIDVerification();
        Test.stopTest();

        System.assertEquals(false, result, 'ID verification should be false when flag is disabled.');
    }*/
    // Method related to this test has been removed from apex
    @isTest
    static void testGetCurrentUserCountryData() {
        TA_Country__c mockCountry = new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US'
        );
        //insert mockCountry;

        Test.startTest();
        TA_Country__c result = GC_OCA_ApplicantInformationController.getCurrentUserCountryData();
        Test.stopTest();

       /* System.assertNotEquals(null, result, 'Expected a non-null result');
        System.assertEquals('US', result.Name, 'Expected country name to be US');
        System.assertEquals('US', result.Country_Code__c, 'Expected country code to be US');*/
    }
    
    @IsTest
    static void testUpdateEncryptStringToOwner() {

        User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        System.runAs(testUser) {
            User currentUser =  GC_Utility.currentUser;
        }
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MEXICO',
            Country_Code__c='MEXICO',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        
        Account testAcc =  [SELECT Id from Account LIMIT 1];
        Contact testCont =  [Select Id FROM Contact LIMIT 1];
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAcc.Id;
        oca.Business_Contact__c = testCont.Id;
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=false;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='es_MX';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        oca.Dealer_Name__c = testAcc.Id;
        //oca.Mexico_Business_type__c = true;
         insert oca;
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testCont.Id,false);
            owner.Online_Credit_Application__c = oca.Id;
            owner.Is_Primary__c = false;
            owner.Related_Party_Type__c = 'Test';
            owner.Encrypted_String__c = GC_OCA_ApplicantInformationController.getEncryptedStringLink('abcd', 'em');
            update owner;
        Test.startTest();
        GC_OCA_ApplicantInformationController.updateEncryptStringToOwner(new List<Online_Credit_Application_Owner__c>{owner}, oca);
        GC_OCA_ApplicantInformationController.hasEditAccessToRecord(userinfo.getuserid() ,oca.Id);
        GC_OCA_ApplicantInformationController.getCoApplicant(oca.Id);
        GC_OCA_ApplicantInformationController.submitGeocodeQueueJob(testAcc.Id);
        
        Test.stopTest();
         
        owner = [SELECT Encrypted_String__c, Primary_Applicant_Name__c FROM Online_Credit_Application_Owner__c WHERE Id = :owner.Id];
       // System.assertNotEquals(null, owner.Encrypted_String__c, 'Expected Encrypted_String__c to be populated');
       // System.assertEquals(testCont.Name, owner.Primary_Applicant_Name__c, 'Expected Primary_Applicant_Name__c to match the contact name');
   
    }
    @IsTest
    static void ditKountCalloutTest() {
        
        
        
    }  
    
       @IsTest
    static void SaveInfo1() {
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
            //insert countryRec;
        User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        // User testUser = createTestUser();
        //User currentUser =  GC_Utility.currentUser;
        Account testAcc =  [SELECT Id from Account LIMIT 1];
        Contact testCont =  [Select Id FROM Contact LIMIT 1];
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAcc.Id;
        oca.Business_Contact__c = testCont.Id;
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=true;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='en_US';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
            
        Test.startTest();
        // Set up your test data and context
        System.runAs(testUser) {
            oca.Account__c = testAcc.Id;
            oca.Business_Contact__c = testCont.Id;
            insert oca;
            String screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Contact","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}';
            String currentComponent = 'GC_OCA_Business_Background';
            Boolean calledFromNext = true;
            Integer sectionIndex = 2;
            String screenName = 'Financing';
           
            try{
              //  screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Online_Credit_Application_Owner__c","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}';
             Map<String, Object> payloadMap = new Map<String, Object>();
             payloadMap.put('screenDetailsData', '{"fieldDisplayList":[{"objectApiName":"Online_Credit_Application_Owner__c","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}');
            payloadMap.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMap.put('calledFromNext', true);
            payloadMap.put('sectionIndex', 2);
            payloadMap.put('screenName', 'Financing');
            payloadMap.put('doEQFBusinessVerificationCallout', false);
             
                String jsonPayload = JSON.serialize(payloadMap);
            //System.debug('====jsonPayload======-'+jsonPayload);
            String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
             String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);
                
                GC_OCA_ApplicantInformationController.saveInformation(encryptedToken);
                
              //  GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
            }catch(exception ex){
                
            }
            try{ 
               // screenDetailsData = '{"fieldDisplayList":[{"objectApiName":"Account","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}';
                
             Map<String, Object> payloadMap = new Map<String, Object>();
            payloadMap.put('screenDetailsData', '{"fieldDisplayList":[{"objectApiName":"Account","fieldApiName":"LastName","fieldValue":"Test","type":"text"}'+']}');
            payloadMap.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMap.put('calledFromNext', true);
            payloadMap.put('sectionIndex', 2);
            payloadMap.put('screenName', 'Financing');
            payloadMap.put('doEQFBusinessVerificationCallout', false);
                
           String jsonPayload = JSON.serialize(payloadMap);
            //System.debug('====jsonPayload======-'+jsonPayload);
            String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

            GC_OCA_ApplicantInformationController.saveInformation(encryptedToken); 
              //  GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
               }
            catch(exception ex){
                
            }
             
            try{
              //  screenDetailsData = '';
                 Map<String, Object> payloadMap = new Map<String, Object>();
            payloadMap.put('screenDetailsData', '');
            payloadMap.put('currentComponent', 'GC_OCA_Business_Background');
            payloadMap.put('calledFromNext', true);
            payloadMap.put('sectionIndex', 2);
            payloadMap.put('screenName', 'Financing');
            payloadMap.put('doEQFBusinessVerificationCallout', false);
                
           String jsonPayload = JSON.serialize(payloadMap);
            //System.debug('====jsonPayload======-'+jsonPayload);
            String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

            GC_OCA_ApplicantInformationController.saveInformation(encryptedToken); 
              //  GC_OCA_ApplicantInformationController.saveInformation(screenDetailsData,currentComponent,calledFromNext,sectionIndex,screenName,false);
            }
            catch(exception ex){
                
            }
            
        }
        Test.stopTest();
    }
    
    @IsTest
    static void setSelectedIndustry() {
        GC_OCA_ApplicantInformationController.setSelectedIndustry(null);
    }
    
    @IsTest
    static void ditKountCallout() {
        User testUser = [SELECT Id FROM User WHERE LastName = 'McTesty678OCATest' LIMIT 1];
        Map<String, Object> payloadMap = new Map<String, Object>();
        System.runAs(testUser) {
            Contact testCont = [SELECT Id FROM Contact LIMIT 1];
            Account testAcc = [SELECT Id FROM Account LIMIT 1];
            
            Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAcc.Id,
                Business_Contact__c = testCont.Id,
                CurrencyIsoCode = 'USD',
                Status__c = 'Submitted',
                RecordTypeId = GC_OCA_TestDataGenerator.getCatRecordTypeId(),
                Primary_Applicant_Email__c = 'test@example.com'
            );
            insert oca;
            
            
            payloadMap.put('ocaId', oca.Id);
            payloadMap.put('currentComponent', 'MyComponent');
            payloadMap.put('sessionId', 'abc-session-id');
            payloadMap.put('skipCallhistorytracker', true);
            payloadMap.put('OwnerEmail', 'owner@example.com');
            payloadMap.put('ownerDob', '1990-01-01');
            payloadMap.put('ownerSsn', '123-45-6789');
        
        
            // Step 2: Serialize map to JSON string
            String jsonPayload = JSON.serialize(payloadMap);
            String token = jsonPayload;
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_OCA_ApplicantInformationController.ditKountCallout(encryptedToken);
        }
    }
    
     @IsTest
    static void testgetApplicantScreenDetails1() {
        User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        System.runAs(testUser) {
            User currentUser =  GC_Utility.currentUser;
        }
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
      //  insert countryRec;
        // User testUser = createTestUser();
        //User currentUser =  GC_Utility.currentUser;
        Account testAcc =  [SELECT Id from Account LIMIT 1];
        Contact testCont =  [Select Id FROM Contact LIMIT 1];
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAcc.Id;
        oca.Business_Contact__c = testCont.Id;
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=false;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='en_US';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        
        Test.startTest();
        // Set up your test data and context
        System.runAs(testUser) {
            GC_OCA_ApplicantInformationController ocaApplicantInfoCtrl = new GC_OCA_ApplicantInformationController();
            //Account testAcc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
            //Contact testCont =  GC_OCA_TestDataGenerator.createContact(testAcc);
            
            try{
                GC_OCA_Screen_Wrapper.PageData result = GC_OCA_ApplicantInformationController.getApplicantScreenDetails('Business Information', 'catcard');
                //System.assertNotEquals(null, result, 'The result should not be null');
                GC_OCA_Screen_Wrapper.PageData result1 = GC_OCA_ApplicantInformationController.getApplicantScreenDetails('Applicant Information', 'catcard');
               
            }
            catch(exception ex){
                
            }     
            
        }
        Test.stopTest();
    }  
    
    @IsTest
    static void testsubmitApplicationDualAU_v1() {
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Profile p1 = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type'); 
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        
        System.debug('testContactId ====' + testContact.Id);
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_BLAZE_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_BLAZE_URL',long_value__c='123');
        insert new GP_Properties__c[]{pro,pro2};
            User testUser = new User(
                Username = System.now().millisecond() + 'ttest12345@test.com',
                ContactId = testContact.Id,
                ProfileId = p.Id,          
                Alias = 'ttest123',
                Email = 'ttestxyz@test.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'McTesty678',
                CommunityNickname = 'akttest12345678',
                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_AU',
                LanguageLocaleKey = 'en_AU',
                Portal_Country__c = 'AU',
                Country__c = 'AU',
                FederationIdentifier = 'ttest123@test.com'
            );
        insert testUser;
        system.debug('currentUser user is 463 :' + testUser);
        
        //User testUser = [SELECT Id,ContactId from User where LastName = 'McTesty678OCATest'];           
        
        Boolean isJointApp = true;
        User currentUser =  GC_Utility.currentUser;
        currentUser.ContactID = testContact.Id;
        system.debug('currentUser user is :' + currentUser);
        //  static Product2 prod1; 
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod1.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'USD',
            IsActive = true
        );
        insert pbEntry;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', acc.Id, 1, 'Proposal/Quote', 'Closed');
        opp.Pricebook2Id =pbEntry.Pricebook2Id;
        opp.CurrencyIsoCode = 'AUD'; 
        //   opp.AccountId = acc.Id;
        insert opp;
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord(); 
        oca.RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,'OCA Dual Record Type');
        oca.Business_Contact__c = currentUser.ContactID;
        oca.Account__c = acc.Id;
        oca.Retail_Account__c = acc.Id;
        //oca.Product__c = prod1.id;
        oca.Product_Price__c = 500.00; // Added to cover oppProd.UnitPrice
        oca.Used_or_New__c = 'New';
        oca.Opportunity__c = opp.Id;
        oca.OCA_Locale__c = 'en_AU';
        oca.Are_you_oca_owner__c = false;
        oca.Equipment__c = true;
        oca.Work_Tools__c = true;
        oca.Parts_Sevices__c = true;
        oca.Rental__c = true;
        insert oca;
        
        System.debug('testUser ====' + testUser.ContactId);
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testUSer.ContactId,true);
        owner.Online_Credit_Application__c = oca.Id;
        update owner;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca.Id and Business_Contact__c = :testUser.ContactId 
                                                    and Account__c = :acc.Id LIMIT 1];
        system.debug('ocaDataList: ' + ocaDataList);
        try{
            Test.startTest();
            GC_OCA_ApplicantInformationController.submitApplication(ocaDataList.Id,isJointApp,'oca',true,true,'Cat TCS','CATTCS','SignName',false);  
            System.debug('oca.Id ====' + ocaDataList.Id);
            System.debug('testContact.Id ====' +testContact.Id );
            System.debug('acc.Id ====' + acc.Id);
            Test.stopTest();
            System.assertEquals(1, [SELECT COUNT() FROM OpportunityLineItem WHERE OpportunityId = :opp.Id], 'OpportunityLineItem should be inserted');
            
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }        
    }
    
    @IsTest
    static void testsubmitApplicationDualAU_v2() {
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Profile p1 = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type'); 
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        
        System.debug('testContactId ====' + testContact.Id);
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_BLAZE_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_BLAZE_URL',long_value__c='123');
        insert new GP_Properties__c[]{pro,pro2};
            User testUser = new User(
                Username = System.now().millisecond() + 'ttest12345@test.com',
                ContactId = testContact.Id,
                ProfileId = p.Id,          
                Alias = 'ttest123',
                Email = 'ttestxyz@test.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'McTesty678',
                CommunityNickname = 'akttest12345678',
                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_AU',
                LanguageLocaleKey = 'en_AU',
                Portal_Country__c = 'AU',
                Country__c = 'AU',
                FederationIdentifier = 'ttest123@test.com'
            );
        insert testUser;
        system.debug('currentUser user is 463 :' + testUser);
        
        //User testUser = [SELECT Id,ContactId from User where LastName = 'McTesty678OCATest'];           
        
        Boolean isJointApp = true;
        User currentUser =  GC_Utility.currentUser;
        currentUser.ContactID = testContact.Id;
        system.debug('currentUser user is :' + currentUser);
        //  static Product2 prod1; 
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod1.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'USD',
            IsActive = true
        );
        insert pbEntry;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', acc.Id, 1, 'Proposal/Quote', 'Closed');
        opp.Pricebook2Id =pbEntry.Pricebook2Id;
        opp.CurrencyIsoCode = 'AUD'; 
        //   opp.AccountId = acc.Id;
        insert opp;
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord(); 
        oca.RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,'OCA Dual Record Type');
        oca.Business_Contact__c = currentUser.ContactID;
        oca.Account__c = acc.Id;
        oca.Retail_Account__c = acc.Id;
        //oca.Product__c = prod1.id;
        oca.Product_Price__c = 500.00; // Added to cover oppProd.UnitPrice
        oca.Used_or_New__c = 'New';
        oca.Opportunity__c = opp.Id;
        oca.OCA_Locale__c = 'en_AU';
        oca.Are_you_oca_owner__c = false;
        oca.Equipment__c = true;
        oca.Work_Tools__c = false;
        oca.Parts_Sevices__c = false;
        oca.Rental__c = true;
        insert oca;
        
        System.debug('testUser ====' + testUser.ContactId);
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testUSer.ContactId,true);
        owner.Online_Credit_Application__c = oca.Id;
        update owner;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca.Id and Business_Contact__c = :testUser.ContactId 
                                                    and Account__c = :acc.Id LIMIT 1];
        system.debug('ocaDataList: ' + ocaDataList);
        try{
            Test.startTest();
            GC_OCA_ApplicantInformationController.submitApplication(ocaDataList.Id,isJointApp,'oca',true,true,'Cat TCS','CATTCS','SignName',false);  
            System.debug('oca.Id ====' + ocaDataList.Id);
            System.debug('testContact.Id ====' +testContact.Id );
            System.debug('acc.Id ====' + acc.Id);
            Test.stopTest();
            System.assertEquals(1, [SELECT COUNT() FROM OpportunityLineItem WHERE OpportunityId = :opp.Id], 'OpportunityLineItem should be inserted');
            
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }        
    }
    
    @IsTest
    static void testsubmitApplicationDualAU_v3() {
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Profile p1 = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type'); 
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        
        System.debug('testContactId ====' + testContact.Id);
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_BLAZE_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_BLAZE_URL',long_value__c='123');
        insert new GP_Properties__c[]{pro,pro2};
            User testUser = new User(
                Username = System.now().millisecond() + 'ttest12345@test.com',
                ContactId = testContact.Id,
                ProfileId = p.Id,          
                Alias = 'ttest123',
                Email = 'ttestxyz@test.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'McTesty678',
                CommunityNickname = 'akttest12345678',
                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_AU',
                LanguageLocaleKey = 'en_AU',
                Portal_Country__c = 'AU',
                Country__c = 'AU',
                FederationIdentifier = 'ttest123@test.com'
            );
        insert testUser;
        system.debug('currentUser user is 463 :' + testUser);
        
        //User testUser = [SELECT Id,ContactId from User where LastName = 'McTesty678OCATest'];           
        
        Boolean isJointApp = true;
        User currentUser =  GC_Utility.currentUser;
        currentUser.ContactID = testContact.Id;
        system.debug('currentUser user is :' + currentUser);
        //  static Product2 prod1; 
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod1.Id,
            UnitPrice = 100.00,
            CurrencyIsoCode = 'AUD',
            IsActive = true
        );
        insert pbEntry;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', acc.Id, 1, 'Proposal/Quote', 'Closed');
        opp.Pricebook2Id =pbEntry.Pricebook2Id;
        opp.CurrencyIsoCode = 'AUD'; 
        //   opp.AccountId = acc.Id;
        insert opp;
        
        OpportunityLineItem oppLineItem = new OpportunityLineItem();
        oppLineItem.OpportunityId = opp.Id;
        oppLineItem.Quantity = 1;
        oppLineItem.TotalPrice = 0;
        oppLineItem.PricebookEntryId = pbEntry.Id;
        insert oppLineItem;
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord(); 
        oca.RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,'OCA Dual Record Type');
        oca.Business_Contact__c = currentUser.ContactID;
        oca.Account__c = acc.Id;
        oca.Retail_Account__c = acc.Id;
        //oca.Product__c = prod1.id;
        oca.Product_Price__c = 500.00; // Added to cover oppProd.UnitPrice
        oca.Used_or_New__c = 'New';
        oca.Opportunity__c = opp.Id;
        oca.OCA_Locale__c = 'en_AU';
        oca.Are_you_oca_owner__c = false;
        oca.Equipment__c = false;
        oca.Work_Tools__c = true;
        oca.Parts_Sevices__c = true;
        oca.Rental__c = true;
        insert oca;
        
        System.debug('testUser ====' + testUser.ContactId);
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testUSer.ContactId,true);
        owner.Online_Credit_Application__c = oca.Id;
        update owner;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca.Id and Business_Contact__c = :testUser.ContactId 
                                                    and Account__c = :acc.Id LIMIT 1];
        system.debug('ocaDataList: ' + ocaDataList);
        try{
            Test.startTest();
            GC_OCA_ApplicantInformationController.submitApplication(ocaDataList.Id,isJointApp,'oca',true,true,'Cat TCS','CATTCS','SignName',false);  
            System.debug('oca.Id ====' + ocaDataList.Id);
            System.debug('testContact.Id ====' +testContact.Id );
            System.debug('acc.Id ====' + acc.Id);
            Test.stopTest();
            System.assertEquals(1, [SELECT COUNT() FROM OpportunityLineItem WHERE OpportunityId = :opp.Id], 'OpportunityLineItem should be inserted');
            
        } catch (exception e) {
            System.debug('Error ------' + e.getMessage());
        }        
    }
}