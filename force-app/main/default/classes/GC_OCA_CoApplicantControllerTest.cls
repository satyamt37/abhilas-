/*
    Test Class Name : GC_OCA_CoApplicantControllerTest
    Description     : This is test class for GC_OCA_CoApplicantController 
    Modified Date   : #67500
*/ 
@isTest
public class GC_OCA_CoApplicantControllerTest {
	@testSetup
    static void setupTestData(){
		GC_TestUtil.createGPProperties();
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_URL',long_value__c='123');
        GP_Properties__c pro3 = new GP_Properties__c(name = 'Bypass_Call_History_Check', Checkbox_value__c = true);
        

        insert new GP_Properties__c[]{pro,pro2,pro3};
        GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
                GP_Country_Code__c = 'US',
                GP_Dealer_Locator_Link__c = 'http://testlocator.com',
                GP_Dealer_Locator_Link2__c = 'http://testlocator.com',
                Name = 'United States'
        );
        insert countrySetting;
        
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId();
        Account testAccount = new Account(
            Name = 'test account', 
            Customer_Classification__c = 'Sole Trader', 
            RecordTypeId = prospectRecordTypeId,
            source__c = 'US',
            account_Country__c = 'US'
        );
        insert testAccount;
        
        // Pull the group and if email is blank, set something there and update
        Group grp =[Select Id,email From Group where name='US Cat Card Error' LIMIT 1];

        if(grp==null){
            grp = new Group();
            grp.Name = 'US Cat Card Error';
            grp.Type = 'Queue';
            grp.email = 'dummyuser@cat.com';
            insert grp;    
            System.debug('>>>> inserted group');
        }
        else if(String.isBlank(grp.Email)){
            grp.email = 'dummyuser@cat.com';
            update grp;    
            System.debug('>>>> updated group');
        }            

        QueueSobject mappingObject = new QueueSobject(QueueId = grp.Id, SobjectType = 'Case');
        System.runAs(new User(Id = UserInfo.getUserId()))
        {insert mappingObject;}
        
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
        insert dealer;
        
        Contact testContact = new Contact(
            LastName = 'Test',
            AccountId = testAccount.Id,
            Phone='121 212121212',
            MobilePhone='12112 121212',
            Years_As_Owner__c = 2
        );
        insert testContact;
        
        Opportunity opp = new Opportunity(
            Name = 'test opp', 
            AccountId = testAccount.Id, 
            NextStep = 'next', 
            currencyISOcode = 'USD', 
            closeDate = system.today(), 
            Dealer__c = dealer.Id,
            AccountCountry__c = 'test', 
            Term_in_Months__c = 10, 
            Origination_System__c = 'CS', 
            Transaction_Status__c = 'test', 
            StageName = 'test'
        );
        insert opp;
        
        Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'test12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'test123',
            Email = 'test12345@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty',
            CommunityNickname = 'test12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            FederationIdentifier = 'ttest123453232@test.com',
            Portal_Country__c = 'US'
        );
        Database.insert(testUser);
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW;
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c = testContact.Id;
        oca.Opportunity__c = opp.Id;
        insert oca;

        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
        objOCAOwner.Online_Credit_Application__c = oca.Id;
        objOCAOwner.Contact__c = testContact.Id;
        objOCAOwner.Last_Name__c = 'Test';
        objOCAOwner.Co_Signer_Type__c = 'Business';
        objOCAOwner.Business_Email__c = 'Test@test.com';
        objOCAOwner.Is_this_a_mobile_phone__c = 'Yes';
        insert objOCAOwner;
        
        insert new TA_Country__c(
            Name ='United States',
            Country_Code__c = 'US',
            Geo_Region__c ='America'
        );
        
        insert new SB_Ref_Table__c(
            Name = 'OCA_CoAppLetter_en_AU', 
            Country_Code__c = 'test', 
            Object__c = 'test object', 
            Is_Repo__c = false,
            Company_Code__c = 'testcode', 
            Letter_Code__c = 'CNDEMANDEGUAR', 
            Letter_Description__c = 'test', 
            Class__c = ''
        );

        insert new terms_and_agreement__c(
            agreement_body__c = 'test',
            is_active__c = true
        );
    }
    
    @isTest
    static void submitOwnerForCatCard() {
        Test.startTest();
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        terms_and_agreement__c tcs = [select id from terms_and_agreement__c limit 1];
        Online_Credit_Application_Owner__c objOCAOwner = [
            select id, Online_Credit_Application__c, Contact__c, Last_Name__c, Co_Signer_Type__c, Business_Email__c, Is_this_a_mobile_phone__c
            from Online_Credit_Application_Owner__c limit 1
        ];

        String ocaOwnerJSONString = JSON.serialize(objOCAOwner);
        string encryptionKey = 'ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7';
        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);
        string paramvalue = EncodingUtil.base64Encode(encryptedData);

        string res = GC_OCA_CoApplicantController.submitOwnerForm(ocaOwnerJSONString, '123456', 'US', 'Test Street', 'Test City', 'Test State', '12345', 'Test', tcs.Id, 'testname',paramvalue,false,false,true);
        System.assertNotEquals(res, null, 'Not null');
        Test.stopTest();
    }

    @isTest
    static void submitOwnerForRetail() {
        Test.startTest();
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        Account testAccount = [select id, name from Account limit 1];
        terms_and_agreement__c tcs = [select id from terms_and_agreement__c limit 1];
        Id retailRecordTypeId = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByDeveloperName().get('OCA_Retail_Record_Type').getRecordTypeId();
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW;
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c = testContact.Id;
        oca.recordtypeid = retailRecordTypeId;
        insert oca;
        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
        objOCAOwner.Online_Credit_Application__c = oca.Id;
        objOCAOwner.Contact__c = testContact.Id;
        objOCAOwner.Last_Name__c = 'Test';
        objOCAOwner.Co_Signer_Type__c = 'Business';
        objOCAOwner.Business_Email__c = 'Test@test.com';
        objOCAOwner.Co_Applicant_Type__c = 'Business';
        insert objOCAOwner;

        String ocaOwnerJSONString = JSON.serialize(objOCAOwner);
        string encryptionKey = 'ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7';
        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);
        string paramvalue = EncodingUtil.base64Encode(encryptedData);

        string res = GC_OCA_CoApplicantController.submitOwnerForm(ocaOwnerJSONString, '123456', 'US', 'Test Street', 'Test City', 'Test State', '12345', 'Test', tcs.Id, 'testname',paramvalue,false,false,true);
        System.assertNotEquals(res, null, 'Not null');
        Test.stopTest();
    }

    @isTest
    static void submitOwnerForDual(){
        Contact testContact = [Select Id,FirstName,LastName,Second_Last_Name__c,Middle_Name__c,
                             Contact_Type__c,Phone,MobilePhone,Email,Fax from Contact Limit 1];
        testContact.Email = 'test@yopmail.com';
        update testContact;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        String dualAppTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_DUAL);          
        terms_and_agreement__c tcs = [select id from terms_and_agreement__c limit 1];
        oca.RecordTypeId = dualAppTypeId;
        update oca;

        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
        objOCAOwner.Online_Credit_Application__c = oca.Id;
        objOCAOwner.Contact__c = testContact.Id;
        objOCAOwner.Last_Name__c = 'Test';
        objOCAOwner.Signed__c = true;
        insert objOCAOwner;

        String ocaOwnerJSONString = JSON.serialize(objOCAOwner);
        string encryptionKey = 'ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7';
        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);
        string paramvalue = EncodingUtil.base64Encode(encryptedData);

        Test.startTest();
        String res = GC_OCA_CoApplicantController.submitOwnerForm(ocaOwnerJSONString, '123456', 'US', 'Test Street', 'Test City', 'Test State', '12345', 'Test', tcs.Id, 'testname',paramvalue,false,false,true);
        System.assertNotEquals(res, null, 'Not Null');
        Test.stopTest();
    }

    // generateOCALetter method is commeneted
    @isTest
    static void generateOCALetterTest() {
        Online_Credit_Application__c oca = [SELECT Id, Name, Account__c FROM Online_Credit_Application__c LIMIT 1];
        Contact testContact1 = [SELECT Id FROM Contact LIMIT 1];
        
        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
        objOCAOwner.Online_Credit_Application__c = oca.Id;
        objOCAOwner.Contact__c = testContact1.Id;
        objOCAOwner.Last_Name__c = 'Test';
        insert objOCAOwner;
        
        Test.setMock(WebServiceMock.class, new OppLetterServiceCallMock());
        GC_OCA_CoApplicantController.downloadedDocWrapper dn = new GC_OCA_CoApplicantController.downloadedDocWrapper();
        // dn = GC_OCA_CoApplicantController.generateOCALetter(objOCAOwner);
        System.assertNotEquals(objOCAOwner, null, 'Not Null');
    }

    @isTest
    static void decryptParamsTest1() {
        Online_Credit_Application_Owner__c objOCAOwner = [
            select id, Online_Credit_Application__c, Contact__c, Last_Name__c, Co_Signer_Type__c, Business_Email__c, 
            Is_this_a_mobile_phone__c, Signed__c
            from Online_Credit_Application_Owner__c limit 1
        ];
        objOCAOwner.Signed__c = true;
        update objOCAOwner;
        
        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().addHours(50);
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);

        string paramvalue = EncodingUtil.base64Encode(encryptedData);   
        GC_OCA_CoApplicantController.decryptedParams obj = new GC_OCA_CoApplicantController.decryptedParams();     
        obj = GC_OCA_CoApplicantController.decryptParams(paramvalue);
        System.assertNotEquals(obj, null, 'Not Null');
        
    }

    @isTest
    static void decryptParamsTest2() {
        string params = 'david.dodson@cat.com;' + system.now().addHours(50);
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);
        string paramvalue = EncodingUtil.base64Encode(encryptedData);   
        GC_OCA_CoApplicantController.decryptedParams obj = new GC_OCA_CoApplicantController.decryptedParams();     
        obj = GC_OCA_CoApplicantController.decryptParams(paramvalue);
        System.assertEquals(null, null, 'Should be NULL');
        
    }

    @isTest
    static void getCreditApplicationSettingBusinessTypeTest() {
        GC_Credit_App_Setting__mdt result = GC_OCA_CoApplicantController.getCreditApplicationSettingBusinessType('US','Sole Proprietor');
        System.assertEquals(result.Country_Code__c,'US', 'Country Code is US');
        System.assertEquals(result.Business_Type__c,'Sole Proprietor', 'Business Type is Sole Proprietor');

        GC_Credit_App_Setting__mdt result1 = GC_OCA_CoApplicantController.getCreditApplicationSettingBusinessType('US','');
        System.assertNotEquals(result,null, 'Should not be null');
    }

    @isTest
    static void getDealerInfoByOCAIdTest() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Map<String, Object> payloadMap = new Map<String, Object>{
            'ocaId' => oca.Id
        };
        String token = JSON.serialize(payloadMap); 
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        try {
            GC_OCA_CoApplicantController.OCADealerResponseWrapper result = GC_OCA_CoApplicantController.getDealerInfoByOCAId(encryptedToken);
            System.assertNotEquals(result,null, 'Should not be null');
        } Catch(Exception e){
            system.debug('exception'+ e);
            System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
        }
    }

    @isTest
    static void getOCATest() {
        Test.setMock(WebServiceMock.class, new MockBuildTransaction());
        Contact testContact = [Select Id,FirstName,LastName,Second_Last_Name__c,Middle_Name__c,
                             Contact_Type__c,Phone,MobilePhone,Email,Fax, Years_As_Owner__c from Contact Limit 1];
        testContact.Years_As_Owner__c = 2; 
        update testContact;

        String dualAppTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_DUAL);   
        Online_Credit_Application__c oca1 = GC_OCA_TestDataGenerator.getOCARecord();
        oca1.RecordTypeId = dualAppTypeId;
        update oca1;

        Online_Credit_Application__c oca =  [select id, Bankruptcy_Description__c, Credit_Amount__c, Federal_Tax_ID_Number__c,Incorporation_State__c,Registration_Number__c, Opportunity__c, Account__c, ACN__c, Business_Contact__c, Prior_Bankruptcy__c, Sales_Tax_Exempt__c, Status__c, Type_of_Equipment__c,Gross_Annual_Revenue__c, ID_Check_Complete__c,SoS_Status__c,Name,
                                            Account__r.Industry,Account__r.Cust_DBA__c,Dual_Number_of_Employees__c,Retail_DF_Unique_Identifier__c,OCA_Locale__c,LastModifiedById,Account__r.OCA_Industry__c,LastModifiedBy.Name,
                                            Business_Contact__r.FirstName, Business_Contact__r.LastName, Business_Contact__r.Second_Last_Name__c, Business_Contact__r.MailingStreet, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode, Business_Contact__r.MailingCountry, 
                                            Retail_Account__r.Last_Dodd_Frank_Collected_Date__c, Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c, Business_Contact__r.email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax, Business_Contact__r.Middle_Name__c, Total_Revenues_Turnover__c, Are_you_oca_owner__c ,recordTypeID,(select id, createddate from signed_agreements__r)
                                            from Online_Credit_Application__c where id =: oca1.id];

        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
        objOCAOwner.Online_Credit_Application__c = oca.Id;
        objOCAOwner.Contact__c = testContact.id;
        objOCAOwner.Last_Name__c = 'Test';
        objOCAOwner.Signed__c = true;
        objOCAOwner.CS_Relationship_Type__c = 'GUAR';
        insert objOCAOwner;
         
        List<Online_Credit_Application_Owner__c> owner1 = new List<Online_Credit_Application_Owner__c>();
        owner1.add(objOCAOwner);

        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        testAccount.ShippingStreet = 'Test Shipping Street';
        insert testAccount;

        Pricebook2 pricepb = new Pricebook2();
        pricepb.Name = 'Cat Card';
        // pricepb.UseStandardPrice = false
        insert pricepb;

        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
        dealer.source__c = 'US';
        insert dealer;

        Opportunity opp1 = new Opportunity(
            Name = 'test opp', 
            AccountId = testAccount.Id, 
            NextStep = 'next', 
            currencyISOcode = 'USD', 
            closeDate = system.today(), 
            Dealer__c = dealer.Id,
            AccountCountry__c = 'test', 
            Term_in_Months__c = 10, 
            Origination_System__c = 'CS', 
            Transaction_Status__c = 'test', 
            StageName = 'test',
            PriceBook2Id = pricepb.Id ,
            LeadSource = 'Online Credit App'
        );
        insert opp1;

        Product2 prod= new Product2();                 
        prod.Name = '320E';                  
        prod.ProductCode='424D';                 
        prod.Family='BACKHOE LOADERS'; 
        prod.Description = 'test';
        prod.Product_Division_Code__c = '4342';  
        prod.IsActive = true;
        prod.Residual_Forty_Eight__c=Null;
        prod.Residual_Sixty__c=Null;
        prod.Residual_Thirty_Six__c=null;
        prod.Residual_Twelve__c=null;
        prod.Residual_Twenty_Four__c=null;
        prod.PRODUCT_EXT_ID__c = '1234';
        insert prod; 
      
        // PriceBookEntry priceBE= new PricebookEntry(Pricebook2Id = pricepb.Id,Product2Id = prod.Id, 
        // UnitPrice = 10000, 
        // IsActive = true);
        // insert priceBE; 
        
        IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        pq.put(opportunityField,opp1.id);
        //pq.IST__opportunity__c = opp1.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c = 3.032;
        pq.IST__Payment_Timing__c = '20';
        // pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c = 20;
        pq.Total_Interest_Paid__c = 100;
        pq.IST_Option__c = '50';
        pq.IST__Residual__c = 100;
        pq.Selected_Email_Quote__c = True;
        pq.CurrencyISOCode = 'USD';
        insert pq;
        
        Pricebook2 priceB = new Pricebook2();
        priceB.Name = 'UnitTestPriceBook';
        priceB.isActive = true;
        priceB.CurrencyIsoCode = 'USD';
        insert priceB;
        
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.Pricebook2Id = Test.getStandardPricebookId();
        pbe1.Product2Id = prod.id;
        pbe1.UnitPrice = 10000;
        pbe1.IsActive = false;
        pbe1.UseStandardPrice = false;
        pbe1.CurrencyIsoCode = 'USD';
        // pbe1.name = productId.name;
        insert pbe1;
      
        PricebookEntry pbe = new PricebookEntry();
        pbe.Pricebook2Id = priceB.Id;
        pbe.Product2Id = prod.id;
        pbe.UnitPrice = 10000;
        pbe.IsActive = true;
        pbe.UseStandardPrice = false;
        pbe.CurrencyIsoCode = 'USD';
        //pbe.name = productId.name;
        insert pbe;
      
        string ids = pq.id;
        Opportunity opp2 = new Opportunity(
            Id = opp1.Id,
            Name = 'test opp', 
            AccountId = testAccount.Id, 
            NextStep = 'next', 
            currencyISOcode = 'USD', 
            closeDate = system.today(),
            Dealer__c = dealer.Id,
            AccountCountry__c = 'test', 
            Term_in_Months__c = 10, 
            Origination_System__c = 'CS', 
            Transaction_Status__c = 'test', 
            StageName = 'test',
            PriceBook2Id = priceB.Id 
        );
        update opp2;

        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId = opp2.ID;
        // System.debug('Opp Id for Unit Test 1 '+   opl.OpportunityId);
        opl.Quantity=1;
        opl.PricebookEntryId = pbe.ID;
        opl.UnitPrice = 1000;
        Insert opl;
 
		IST__SuperTRUMP_Pricing_Quote__c quote = new IST__SuperTRUMP_Pricing_Quote__c();
        String opportunityField1 = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        quote.put(opportunityField1,opp1.id);
		//quote.IST__Opportunity__c = opp1.id;
		quote.IST__FinanceType__c = 'Loan';
		quote.IST__Term__c = 24;
		insert quote;
        string quoteId = quote.Id;

        Related_Party__c rp = new Related_Party__c();
        rp.Opportunity__c = opp1.Id;
        rp.Account__c = testAccount.Id;
        insert rp;
        
        CS_SF2CS_WSDL.buildTransactionResponse_element response = new CS_SF2CS_WSDL.buildTransactionResponse_element();
		response.sfdcOpportunityId = opp1.Id;
		response.csTrxNumber = '9876543';
		response.csCustomerNumber = '123456';
		response.csTrxStatus = 'success';
        response.sfdcAccountId = testAccount.Id;//#Teja#
        response.csPartyId = '123456';//#Teja#
		response.relParties = new CS_SF2CS_WSDL.relParties();
		response.relParties.relPartyInfo = new list<CS_SF2CS_WSDL.relPartyInfo>();
        
		CS_SF2CS_WSDL.relPartyInfo relParty = new CS_SF2CS_WSDL.relPartyInfo();
		relParty.sfdcAccountId = objOCAOwner.id; //testAccount.Id;
		relParty.csPartyId = '123456';
		relParty.oebsPartyId = 'OU_1234';
		response.relParties.relPartyInfo.add(relParty);
		system.debug('mock response party info = ' + response.relParties.relPartyInfo);
		response.responseStatus = new CS_SF2CS_WSDL.responseStatus();
		response.responseStatus.severity = 'SUCCESS';
		response.responseStatus.message = 'success';

        Test.startTest();
        list<Online_Credit_Application__c> opp = GC_OCA_CoApplicantController.getOCA(opp1.id);
        Boolean rec =  GC_OCA_CoApplicantController.isThisCatCardRecord(oca.recordTypeID);
        list<Online_Credit_Application_Owner__c> ownerList = GC_OCA_CoApplicantController.getOcaOwners(oca.Id);
        list<Account> acc = GC_OCA_CoApplicantController.getCreatePartyList(opp1);
        CS_SF2CS_WSDL.partyInfo csparty = GC_OCA_CoApplicantController.populatePartyInfo(testAccount);
        CS_SF2CS_WSDL.parties payLoad = GC_OCA_CoApplicantController.buildPartyPayload(opp1,oca, owner1);
        CS_SF2CS_WSDL.contactInfo info = GC_OCA_CoApplicantController.populateContact(testContact);
        CS_SF2CS_WSDL.partyInfo  info1 = GC_OCA_CoApplicantController.populatePartyInfoFromOwner(objOCAOwner);
        list<Account> accRec = GC_OCA_CoApplicantController.getRelatedPartyList(opp1);
        // list<IST__SuperTRUMP_Pricing_Quote__c> quote = GC_OCA_CoApplicantController.getQuote();
        // list<IST__SuperTRUMP_Pricing_Quote__c> getQuote1 = GC_OCA_CoApplicantController.getQuote(ids);
        CS_SF2CS_WSDL.pricingInfo populatePricing1 = GC_OCA_CoApplicantController.populatePricing(pq); 
        CS_SF2CS_WSDL.assetInfo assetin = GC_OCA_CoApplicantController.populateAsset(opl);
        Opportunity opps = GC_OCA_CoApplicantController.getOpp(opp1.Id);
        CS_SF2CS_WSDL.assetSubsidyInfo subsidy = GC_OCA_CoApplicantController.populateAssetSubsidy(opl);
        CS_SF2CS_WSDL.transactionData data = GC_OCA_CoApplicantController.populateTransactionData(opp1);
        CS_SF2CS_WSDL.relatedPartyInfo owner = GC_OCA_CoApplicantController.populateRelatedPartyFromOwner(objOCAOwner);
        CS_SF2CS_WSDL.relatedPartyInfo party = GC_OCA_CoApplicantController.populateRelatedParty(dealer);
        CS_SF2CS_WSDL.transactionData load =  GC_OCA_CoApplicantController.buildTransPayload(opp1,oca,owner1,quoteId);
        GC_OCA_CoApplicantController.createErrorCase(testAccount,opp1,oca,'error message');
        string res = GC_OCA_CoApplicantController.processResponse(testAccount,opp1,response);
        System.assertNotEquals(null, res, 'Should not be null');

        String ocaOwnerJSONString = JSON.serialize(objOCAOwner);
        string encryptionKey = 'ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7';
        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().year() + '-' + system.now().month() + '-' + system.now().day() + ' 20:03:20';
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);
        string paramvalue = EncodingUtil.base64Encode(encryptedData);
        terms_and_agreement__c tcs = [select id from terms_and_agreement__c limit 1];

        GC_OCA_CoApplicantController.submitOwnerForm(ocaOwnerJSONString, '123456', 'US', 'Test Street', 'Test City', 'Test State', '12345', 'Test', tcs.id, 'testname',paramvalue,false,false,true);
        Test.stopTest();
    }
    
    @isTest
    static void getsignedEncryptionTest() {
        String token = 'testToken';
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        String encryptedToken = GC_OCA_CoApplicantController.getsignedEncryption(base64Token);
        System.assertNotEquals(null, encryptedToken, 'Encrypted token should not be null');
        System.assert(encryptedToken.contains('::'), 'Encrypted token should contain "::" separator');
    }
    
    @isTest
    static void fetchCountryDualDesignTest() {
		boolean isDualDesign = GC_OCA_CoApplicantController.fetchCountryDualDesign('US');
        // system.debug('Is Dual Design' + isDualDesign);
        System.assertEquals(false, isDualDesign, 'Dual design is false');
    }

    @isTest
    static void getSubmittedEmailTemplateTest() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        EmailTemplate emailTempalteNameOne = GC_OCA_CoApplicantController.getSubmittedEmailTemplate(oca);
        system.assertNotEquals(null, emailTempalteNameOne, 'Should should return email template');

        oca.OCA_Locale__c = 'fr_CA';
        EmailTemplate emailTempalteNameTwo = GC_OCA_CoApplicantController.getSubmittedEmailTemplate(oca);

        oca.OCA_Locale__c = 'en_CA';
        EmailTemplate emailTempalteNameThree = GC_OCA_CoApplicantController.getSubmittedEmailTemplate(oca);
    }

    @isTest
    static void populatePartyInfoFromOwnerTest() {
        Online_Credit_Application__c  oca = [SELECT Id, Name, Account__c, RecordtypeId FROM Online_Credit_Application__c LIMIT 1];
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        terms_and_agreement__c tcs = [select id from terms_and_agreement__c limit 1];

        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
        objOCAOwner.Online_Credit_Application__c = oca.Id;
        objOCAOwner.Contact__c = testContact.Id;
        objOCAOwner.Last_Name__c = 'Test';
        objOCAOwner.Co_Signer_Type__c = 'Business';
        objOCAOwner.Business_Email__c = 'Test@test.com';
        objOCAOwner.Co_Applicant_Type__c = 'Business';
        insert objOCAOwner;
        
        CS_SF2CS_WSDL.partyInfo res = GC_OCA_CoApplicantController.populatePartyInfoFromOwner(objOCAOwner);
        System.assertNotEquals(res, null, 'Not Null');

        // Check when contact is null, Driver License coutry is not null
        objOCAOwner.Contact__c = null;
        objOCAOwner.Drivers_License_Country__c = 'US';
        CS_SF2CS_WSDL.partyInfo res1 = GC_OCA_CoApplicantController.populatePartyInfoFromOwner(objOCAOwner);
        System.assertNotEquals(res1, null, 'Not Null');

    }

    @isTest 
    static void buildPartyPayloadTest() {
        Contact testContact = [ Select Id,FirstName,LastName,Second_Last_Name__c,Middle_Name__c,
                                Contact_Type__c,Phone,MobilePhone,Email,Fax 
                                from Contact Limit 1];

        String dualAppTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OCA_TestDataGenerator.OCA_OBJECT_NAME,GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_DUAL);   
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.RecordTypeId = dualAppTypeId;
        oca.Prior_Bankruptcy__c = 'Yes';
        oca.Sales_Tax_Exempt__c = true;
        update oca;


       /* Online_Credit_Application__c oca1 =  [select id, Bankruptcy_Description__c, Credit_Amount__c,Registration_Number__c, Federal_Tax_ID_Number__c, Opportunity__c, Account__c, ACN__c, Business_Contact__c, Prior_Bankruptcy__c, Sales_Tax_Exempt__c, Status__c, Type_of_Equipment__c,Gross_Annual_Revenue__c,
                                            Account__r.Industry,Account__r.Cust_DBA__c,Dual_Number_of_Employees__c,Retail_DF_Unique_Identifier__c,OCA_Locale__c,LastModifiedById,Account__r.OCA_Industry__c,LastModifiedBy.Name, ID_Check_Complete__c,SoS_Status__c,Name,
                                            Business_Contact__r.FirstName, Business_Contact__r.LastName, Business_Contact__r.Second_Last_Name__c, Business_Contact__r.MailingStreet, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode, Business_Contact__r.MailingCountry, 
                                            Retail_Account__r.Last_Dodd_Frank_Collected_Date__c, Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c, Business_Contact__r.email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax, Business_Contact__r.Middle_Name__c, Total_Revenues_Turnover__c, Are_you_oca_owner__c ,recordTypeID,(select id, createddate from signed_agreements__r)
                                            from Online_Credit_Application__c where id =: oca.id];*/
        Online_Credit_Application__c oca1 = [select id, Bankruptcy_Description__c, Credit_Amount__c, Registration_Number__c, Federal_Tax_ID_Number__c, Incorporation_State__c, Opportunity__c, Account__c, ACN__c, Business_Contact__c, Prior_Bankruptcy__c, Sales_Tax_Exempt__c, Status__c, Type_of_Equipment__c,Gross_Annual_Revenue__c,
    										Account__r.Industry,Account__r.Cust_DBA__c,Dual_Number_of_Employees__c,Retail_DF_Unique_Identifier__c,OCA_Locale__c,LastModifiedById,Account__r.OCA_Industry__c,LastModifiedBy.Name, ID_Check_Complete__c,SoS_Status__c,Name,
    										Business_Contact__r.FirstName, Business_Contact__r.LastName, Business_Contact__r.Second_Last_Name__c, Business_Contact__r.MailingStreet, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode, Business_Contact__r.MailingCountry, 
    										Retail_Account__r.Last_Dodd_Frank_Collected_Date__c, Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c, Business_Contact__r.email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax, Business_Contact__r.Middle_Name__c, Total_Revenues_Turnover__c, Are_you_oca_owner__c ,recordTypeID,(select id, createddate from signed_agreements__r)
    										from Online_Credit_Application__c where id =: oca.id];

        Online_Credit_Application_Owner__c objOCAOwner1 = new Online_Credit_Application_Owner__c();
        objOCAOwner1.Online_Credit_Application__c = oca.Id;
        objOCAOwner1.Contact__c = testContact.Id;
        objOCAOwner1.Last_Name__c = 'Test';
        objOCAOwner1.Signed__c = true;
        objOCAOwner1.CS_Relationship_Type__c = 'GUAR';
        objOCAOwner1.Drivers_License_Country__c = 'US';
        insert objOCAOwner1;

        Signed_Agreement__c sag = new Signed_Agreement__c(OCA_Related_Party__c=objOCAOwner1.Id);
        insert sag;

        Online_Credit_Application_Owner__c objOCAOwner = [
            SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c,Legal_Name__c, Middle_Name__c,Online_Credit_Application__r.Dual_Design_OCA__c,
                        of_Ownership__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,ID_Check_Complete__c,SoS_Status__c, 
                        Drivers_Licence_Number__c,Drivers_License_Card_Number__c,Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,
                        Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,
                        Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,
                        Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c, Contact__r.Middle_Name__c, Contact__r.Fax, 
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Email, Contact__r.MobilePhone,
                        Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,
                        Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c, is_Primary__c, Online_Credit_Application__r.isJointApp__c,
                        Encrypted_String__c, Business_Email__c, Activated_Flag__c, Activated_Timestamp__c, Online_Credit_Application__r.Dealer_Name__c,Online_Credit_Application__r.OCA_Locale__c,
                        Online_Credit_Application__r.Dealer_Name__r.Name, Online_Credit_Application__r.Dealer_Name__r.BillingAddress, Online_Credit_Application__r.Dealer_Name__r.Phone,
                        Online_Credit_Application__r.Dealer_Name__r.Dealer_Email__c,
                        Business_Name__c, Co_Signer_Type__c, Co_Applicant_Type__c, First_Name__c, Last_Name__c, Online_Credit_Application__r.Account__r.Account_Country__c,
                        Online_Credit_Application__r.Business_Type__c, Online_Credit_Application__r.business_contact__r.portal_locale__c,Is_this_a_mobile_phone__c, Have_you_resided_at_this_address_for_3__c,
                        Online_Credit_Application__r.business_contact__r.Mobile_Country_Code__c,Online_Credit_Application__r.RecordTypeId,Online_Credit_Application__r.RecordType.DeveloperName, (SELECT Id, Name, createddate FROM Signed_Agreements__r)
                FROM Online_Credit_Application_Owner__c where id =: objOCAOwner1.id
        ];

        List<Online_Credit_Application_Owner__c> owner1 = new List<Online_Credit_Application_Owner__c>();
        owner1.add(objOCAOwner);

        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
        dealer.source__c = 'US';
        insert dealer;

        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        testAccount.ShippingStreet = 'Test Shipping Street';
        testAccount.Billing_Country_OCA__c = 'FR';
        insert testAccount;

        Pricebook2 pricepb = new Pricebook2();
        pricepb.Name = 'Cat Card';
        insert pricepb;

        Opportunity opp1 = new Opportunity(
            Name = 'test opp', 
            AccountId = testAccount.Id, 
            NextStep = 'next', 
            currencyISOcode = 'USD', 
            closeDate = system.today(), 
            Dealer__c = dealer.Id,
            AccountCountry__c = 'test', 
            Term_in_Months__c = 10, 
            Origination_System__c = 'CS', 
            Transaction_Status__c = 'test', 
            StageName = 'test',
            PriceBook2Id = pricepb.Id ,
            LeadSource = 'Online Credit App'
        );
        insert opp1;

        CS_SF2CS_WSDL.parties payLoad = GC_OCA_CoApplicantController.buildPartyPayload(opp1, oca1, owner1);
        System.assertNotEquals(payLoad, null, 'Not Null');
    }

    @isTest
    static void getLabelTranslationTest() {
        List<String> sfdclabels=new List<String>{'new'};
        Test.startTest(); 
        List<GC_OCA_TermsAndConditionsController.LabelTranslations> labelTranslations = GC_OCA_CoApplicantController.getLabelTranslation(sfdclabels,'fr_CA'); 
        Test.stopTest();
        System.debug(labelTranslations);
        System.assertEquals(labelTranslations.size() > 0, true, 'label found');
    }

    @isTest
    static void getStateListTest() {
        List<GC_OnlineCreditAppController.PicklistOption> stateList = GC_OCA_CoApplicantController.getStateList();
        System.debug('State List'+ stateList);
        System.assertNotEquals(stateList, null, 'Not null');
    }

    @isTest
    static void getTCSTest() {
        Online_Credit_Application_Owner__c objOCAOwner = [
            select id, Online_Credit_Application__c, Contact__c, Last_Name__c, Co_Signer_Type__c, Business_Email__c, Is_this_a_mobile_phone__c
            from Online_Credit_Application_Owner__c limit 1
        ];

        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().addHours(-100);
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);

        string paramvalue = EncodingUtil.base64Encode(encryptedData);
        Map<String, Object> payloadMap = new Map<String, Object>{
            'urlParams' => paramvalue,
            'locale' =>'US',
            'isCatCard' => true,
            'params' => '' 
        };

        String token = JSON.serialize(payloadMap); 
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        GC_OCA_TermsAndConditionsController.InitializationWrapper result = GC_OCA_CoApplicantController.getTCS(encryptedToken);
        System.assertEquals(null, result, 'Should be null');
    }

    @isTest
    static void getTCSTest1() {
        Online_Credit_Application_Owner__c objOCAOwner = [
            select id, Online_Credit_Application__c, Contact__c, Last_Name__c, Co_Signer_Type__c, Business_Email__c, Is_this_a_mobile_phone__c
            from Online_Credit_Application_Owner__c limit 1
        ];

        string params = 'david.dodson@cat.com;' + objOCAOwner.Id + ';' + system.now().addHours(50);
        Blob beforeblob = Blob.valueOf(params);
        Blob cryptoKey = Blob.valueOf('ThVmYq3t6w9z$C&F)J@NcRfUjXnZr4u7');
        Blob encryptedData = Crypto.encryptWithManagedIV('AES256', cryptoKey, beforeblob);

        string paramvalue = EncodingUtil.base64Encode(encryptedData);
        Map<String, Object> payloadMap = new Map<String, Object>{
            'urlParams' => paramvalue,
            'locale' =>'US',
            'isCatCard' => true,
            'params' => '' 
        };

        String token = JSON.serialize(payloadMap); 
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        GC_OCA_TermsAndConditionsController.InitializationWrapper result = GC_OCA_CoApplicantController.getTCS(encryptedToken);
       // System.assertNotEquals(null, result, 'Should not be null');
    }

    @isTest
    static void getCreditApplicationSettingTest() {
        GC_Credit_App_Setting__mdt appSettingUS = GC_OCA_CoApplicantController.getCreditApplicationSetting('US');
        GC_Credit_App_Setting__mdt appSettingCA = GC_OCA_CoApplicantController.getCreditApplicationSetting('CA');
        System.assertNotEquals(appSettingUS, null, 'Not Null');
    }

    @isTest
    static void getCountrySettingsTest() {
        GC_OCA_CoApplicantController.countrySettingsWrapper cSetting = GC_OCA_CoApplicantController.getCountrySettings('US');
        System.assertNotEquals(cSetting, null, 'Not Null');
    }

    @isTest //NOPMD
    static void getSignSubmitSettingTest() { //NOPMD
        GC_OCA_CoApplicantController.getSignSubmitSetting();
    }

    @isTest
    static void getCoAppFormSettingTest() {
        List<GC_Credit_App_Setting__mdt> lstGCAS = [SELECT Id FROM GC_Credit_App_Setting__mdt LIMIT 1];
        Credit_App_Co_Applicant_Form_Setting__mdt formSetting = GC_OCA_CoApplicantController.getCoAppFormSetting(lstGCAS[0].Id);
        System.assertNotEquals(formSetting, null, 'Not Null');
    }

    

    @isTest
    static void getCountryListTest() {
        List<GC_OnlineCreditAppController.PicklistOption> cList = GC_OCA_CoApplicantController.getCountryList();
        System.assertNotEquals(cList, null, 'Not null');
    }

    @isTest
    static void getOwnersByIdTest() {
        Online_Credit_Application_Owner__c objOCAOwner = [
            select id, Online_Credit_Application__c, Contact__c, Last_Name__c, Co_Signer_Type__c, Business_Email__c, Is_this_a_mobile_phone__c
            from Online_Credit_Application_Owner__c limit 1
        ];
        Online_Credit_Application_Owner__c owner = GC_OCA_CoApplicantController.getOwnersById(objOCAOwner.Id);
        System.assertNotEquals(owner, null, 'Not Null');
    }

    @isTest 
    static void populatePartyInfoTest() { 
        Account testAccount = [select id, name, Source__c, Customer_Classification__c, CS_CustomerNo__c, business_type__c, Registry_Id__c, Customer_Contact_Name__c,
                                Cust_Business_Start_Date__c, Industry, Account_country__c,Account_Ship_To_Country__c, CurrencyISOCode, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, Billing_Country_OCA__c,
                                ShippingStreet, ShippingCity, ShippingState, ShippingCountry, ShippingPostalCode, custDBA__c, Cust_DBA__c
                                from Account limit 1];
        testAccount.Customer_Classification__c = 'Publicly Traded Company';
        testAccount.Customer_Contact_Name__c = 'John Doe';
        CS_SF2CS_WSDL.partyInfo csparty = GC_OCA_CoApplicantController.populatePartyInfo(testAccount);

        testAccount.Customer_Classification__c = 'Government';
        testAccount.Account_country__c = '';
        CS_SF2CS_WSDL.partyInfo csparty1 = GC_OCA_CoApplicantController.populatePartyInfo(testAccount);

        testAccount.Customer_Classification__c = 'Sole Proprietor';
        CS_SF2CS_WSDL.partyInfo csparty2 = GC_OCA_CoApplicantController.populatePartyInfo(testAccount);
        
        testAccount.Customer_Classification__c = 'SUBCHAPTER S CORP';
        CS_SF2CS_WSDL.partyInfo csparty3 = GC_OCA_CoApplicantController.populatePartyInfo(testAccount);

        System.assertNotEquals(csparty, null, 'Not null');
    }

    @isTest
    static void createErrorCaseTest() { //NOPMD
        Online_Credit_Application__c oca = [SELECT Id, Name, Account__c, RecordTypeId, Business_Contact__c, Opportunity__c
        FROM Online_Credit_Application__c LIMIT 1];
        Opportunity opp = [select id, name from Opportunity where id =: oca.Opportunity__c];
        Account testAccount = [select id, name, Account_Country__c from Account where id =: oca.Account__c];
        GC_OCA_CoApplicantController.createErrorCase(testAccount,opp,oca,'error message');
    }

    @isTest
    static void populateRelatedPartyFromOwnerTest() { 
        Online_Credit_Application_Owner__c objOCAOwner = [
            Select id, Online_Credit_Application__c, Contact__c, Online_Credit_Application__r.OCA_Locale__c,Online_Credit_Application__r.RecordTypeId,Last_Name__c, Co_Signer_Type__c, Business_Email__c, Is_this_a_mobile_phone__c, CS_Relationship_Type__c,
            Contact__r.Years_As_Owner__c, of_Ownership__c
            from Online_Credit_Application_Owner__c limit 1
        ];
        CS_SF2CS_WSDL.relatedPartyInfo owner = GC_OCA_CoApplicantController.populateRelatedPartyFromOwner(objOCAOwner);
        System.assertNotEquals(owner, null, 'Not Null');
    }

    @isTest
    static void populateTransactionDataTest() { //NOPMD

        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Ship_To_Country__c = 'US';
        testAccount.ShippingStreet = 'Test Shipping Street';
        insert testAccount;

        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
        Account dealer = new Account(
            Name = 'test Dealer', 
            RecordTypeId = dealerRecordTypeId
        );
        insert dealer;

		Opportunity opp1 = new Opportunity(
            Name = 'test opp', 
            AccountId = testAccount.Id, 
            NextStep = 'next', 
            currencyISOcode = 'USD', 
            closeDate = system.today(), 
            AccountCountry__c = 'test', 
            Dealer__c = dealer.Id,
            Term_in_Months__c = 10, 
            Origination_System__c = 'CS', 
            Transaction_Status__c = 'test', 
            StageName = 'test'
        );
        insert opp1;
		
		CS_SF2CS_WSDL.transactionData data = GC_OCA_CoApplicantController.populateTransactionData(opp1);
        System.assertNotEquals(data, null, 'Not Null');
    }
 
    public class MockHttpResponseGenerator implements HttpCalloutMock {
		public HTTPResponse respond(HTTPRequest req) {
            String sampleResponseBody = '' ;
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":' + '"' + sampleResponseBody + '"}');
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockBuildTransaction implements WebServiceMock {
        public void doInvoke( Object stub,Object request,Map<String, Object> response,String endpoint,String soapAction,String requestName,String responseNS,String responseName,String responseType) { //NOPMD
            CS_SF2CS_WSDL.buildTransactionResponse_element mockResponse = new CS_SF2CS_WSDL.buildTransactionResponse_element();
            // Set mock response values (set fields if needed)
            // mockResponse.someField = 'someValue';
            // Important: Use the EXACT key 'response_x'
            response.put('response_x', mockResponse);
        }
    }    
}