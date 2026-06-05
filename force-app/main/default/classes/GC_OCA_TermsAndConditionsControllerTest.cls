@isTest
private class GC_OCA_TermsAndConditionsControllerTest {
    @testSetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();
        
        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        
        //create test user
        User user = GC_TestUtil.createUser(acc);
        
        // shashi 
        Contact testContact = [Select Id from Contact Limit 1];
        //System.debug('*****testContact :' +testContact);
        Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
        online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
            Account__c = acc.Id,
            Business_Contact__c = testContact.Id,
            OwnerId = user.Id,
            Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED
        );
        insert existingOCA;
        //System.debug('*****existingOCA :' +existingOCA);
    }
    
    @isTest 
    static void testGetInitializationData() {
        Id CatCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('Cat Card Record Type').getRecordTypeId();
        Id dualCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('OCA Dual Record Type').getRecordTypeId();
        Id retailRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('OCA Retail Record Type').getRecordTypeId();
        
        //System.debug('Line No. 30'+CatCardRecordType);
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        Online_Credit_Application__c OCA = new Online_Credit_Application__c();
        OCA.Account__c = testAccount.Id;
        OCA.Business_Contact__c=con.Id;
        
        OCA.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        OCA.OCA_Locale__c='US'; 
        OCA.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        OCA.Business_Type__c = 'Partnership';
        insert OCA;
        
        //create test account 
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        dealacc.Billingstreet = 'Street';
        dealacc.Billingcity = 'city';
        dealacc.Billingstate = 'Alabama';
        dealacc.Billingpostalcode = '666666';
        dealacc.Billingcountry = 'US';
        update dealacc;
        
        TA_Country__c tc =[ SELECT id FROM TA_Country__c WHERE TA_Locale__c =:testUser.LanguageLocaleKey];
        
        
        
        
        //Online_Credit_Application__c OCA = [select id From Online_Credit_Application__c WHERE Account__c =: testAccount.Id limit 1];      
        string TcsInfo='TEST';
        Online_Credit_Application_Owner__c ocaOwn= new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,Contact__c = testUser.contactid,is_Primary__c=true);
        insert ocaOwn;
        
        Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.Id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
        ta.Country__c =tc.Id;
        ta.Language__c = testUser.LanguageLocaleKey;
        ta.isCatCard__c =true;
        insert ta; 
        
        Terms_and_Agreement__c taDual = new Terms_and_Agreement__c(
            Account__c =dealacc.Id,
            Agreement_Body__c ='Dual terms',
            is_active__c =true,
            Country__c = tc.Id,
            Language__c = testUser.LanguageLocaleKey,
            isDual__c = true
        );
        insert taDual;
        
        Terms_and_Agreement__c taRetail = new Terms_and_Agreement__c(
            Account__c =dealacc.Id,
            Agreement_Body__c ='Retail terms',
            is_active__c =true,
            Country__c = tc.Id,
            Language__c = testUser.LanguageLocaleKey,
            isRetail__c = true
        );
        insert taRetail;
        
        Terms_and_Agreement__c dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                where Language__c =: testuser.LanguageLocaleKey and Account__c =: dealacc.id and is_active__c = true limit 1];
        dealerTCSList.Agreement_Body__c = 'Test';
        update dealerTCSList;
        //system.assertEquals(dealerTCSList.size(), 1);
        
        insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'SomeLoginURL');
        insert new GP_Properties__c(name = 'OCA_Sublink', Long_Value__c = 'SomeLoginURL');
        
        System.runAs(testUser){
            Test.startTest();
            GC_OCA_TermsAndConditionsController.getRunningUser();
            GC_OCA_TermsAndConditionsController.InitializationWrapper response = GC_OCA_TermsAndConditionsController.getInitializatedData(dealacc.Id, testUser.LanguageLocaleKey);
            GC_OCA_TermsAndConditionsController.InitializationWrapper response1 = GC_OCA_TermsAndConditionsController.getInitializationDataFromSignAndSubmit(dealacc.Id, testUser.LanguageLocaleKey,true);
            GC_OCA_TermsAndConditionsController.InitializationWrapper response2 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, testUser.LanguageLocaleKey,true,oca.Id);
            testUser.LanguageLocaleKey ='';
            GC_OCA_TermsAndConditionsController.InitializationWrapper response3 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, testUser.LanguageLocaleKey,true,oca.Id);
            GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA(oca.id,TcsInfo, 'Test', null, 'Test', true);
            GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA(oca.id,TcsInfo, 'Test', null, 'Test', true);
            //GC_OCALandingController.userResponse resp =GC_OCA_TermsAndConditionsController.getRunningUser();
            GC_OCA_TermsAndConditionsController.InitializationWrapper response4 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, 'fr_CA', true, oca.Id);
            GC_OCA_TermsAndConditionsController.InitializationWrapper response5 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, 'es_ES', true, oca.Id);
            GC_OCA_TermsAndConditionsController.InitializationWrapper response6 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, null, true, null);
            GC_OCA_TermsAndConditionsController.InitializationWrapper response7 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, 'en_US', true, null);
            GC_OCA_TermsAndConditionsController.InitializationWrapper response8 = GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(dealacc.Id, 'en_US', true, 'a00000000000000');
            
            Test.stopTest();
        }
    } 
    
    //This test method added to cover exception part of CreateAttachmentOnOCA
    @isTest
    static void CreateAttachmentOnOCATest(){
        
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest123456',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        System.runAs(testUser){
            Test.startTest();
            GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA('','TcsInfo', 'Test', null, 'Test', true);
            Test.stopTest();
        }
    }           
    
    
    //============================================================================
    @isTest 
    static void testGetInitializationData1() {
        Account testAccount = [Select id from Account];
        User testUser = [Select Id, LanguageLocaleKey,contactid from user where AccountId =: testAccount.Id limit 1];
        TA_Country__c tc =[ SELECT id FROM TA_Country__c WHERE TA_Locale__c =:testuser.LanguageLocaleKey];
        
        //create test account 
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        
        Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
        ta.Country__c =tc.id;
        ta.Language__c = testuser.LanguageLocaleKey;
        insert ta;  
        list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                      where Language__c =: testuser.LanguageLocaleKey and Account__c =: dealacc.id and is_active__c = true limit 1];
        system.assertEquals(dealerTCSList.size(), 1);
        string TcsInfo;
        //System.debug('*****TcsInfo :' +TcsInfo);
        System.runAs(testUSer){
            GC_OCA_TermsAndConditionsController.InitializationWrapper response = GC_OCA_TermsAndConditionsController.getInitializatedData(dealacc.Id, testUser.LanguageLocaleKey);
            //System.debug('*****TcsInfo :' +TcsInfo);
            TcsInfo = Response.TCS;
            //System.debug('*****TcsInfo :' +TcsInfo);
            //System.assert(response.isSuccess);
            //System.assert(response.tcs != null);
            
        }
        //shashi - File Record         
        Online_Credit_Application__c OCA = [select id From Online_Credit_Application__c WHERE Account__c =: testAccount.Id limit 1];
        Online_Credit_Application_Owner__c ocaOwn= new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = testUser.contactid,
            is_Primary__c=true);
        insert ocaOwn;
        
        // System.debug('*****OCA :' +OCA);
        //  GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA(OCA.id,TcsInfo, 'Test', null, 'Test', true);
        //system.assert(!string.isblank(Fileid));
    }   
    
    
    //==================================================================================================================    
    @isTest 
    static void testGetInitializationDataWithSecondaryLanguage() {
        Account testAccount = [Select id from Account];
        User testUSer = [Select Id, LanguageLocaleKey, Portal_Country__c from user where AccountId =: testAccount.Id limit 1];  
        
        //update TA Country object so that secondary OCA language matches user's language
        TA_Country__c countrySetting = [select Id FROM TA_Country__c
                                        WHERE country_Code__c = :testUSer.Portal_Country__c];
        countrySetting.OCA_Terms_Conditions_Secondary__c = 'test secondary tcs';
        countrySetting.OCA_TCS_Language_Code_Secondary__c = testUSer.LanguageLocaleKey;
        update countrySetting;
        
        
        System.runAs(testUSer){
            GC_OCA_TermsAndConditionsController.InitializationWrapper response = GC_OCA_TermsAndConditionsController.getInitializatedData(testAccount.Id, testUser.LanguageLocaleKey);
            //System.assert(response.isSuccess);
            //System.assert(response.tcs == 'test secondary tcs');
            
        }
    }
    
    @isTest 
    static void generatePdfFromSignAndSubmitTest() {
        
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Opportunity' AND Name = 'Partner Opportunity' LIMIT 1];
        
        Account newAccount = new Account(Name = 'Test Account',
                                         RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
                                         Source__c = 'US',
                                         Account_Country__c = 'US'
                                        );
        insert newAccount;
        Contact testContact = new Contact(LastName = 'Test', AccountId = newAccount.Id);
        insert testContact;  
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        insert testUser;
        
        SB_Ref_Table__c table = new SB_Ref_Table__c();
        table.Company_Code__c='CFSC';
        table.Country_Code__c='USSF';
        table.CurrencyIsoCode='USD';        
        table.Is_Audit__c=false;
        table.Is_Monthly_Audit__c=false;
        table.Is_Repo__c=false;
        table.Language__c='English';
        table.Letter_Code__c='USOCACATDLLTR';
        table.Letter_Description__c='OCA_First_Financial_Disclosure_en_US';
        table.Manual_Fields_Type__c='None';
        table.Name='Dealer ltr';
        table.Object__c='Opportunity';
        insert table;
        
        Pricebook2 priceB = new Pricebook2();
        priceB.Name = 'UnitTestPriceBook';
        priceB.isActive = true;
        priceB.CurrencyIsoCode = 'USD';
        insert priceB;
        
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.Pricebook2Id = Test.getStandardPricebookId();
        pbe1.Product2Id =prod1.id;
        pbe1.UnitPrice = 10000;
        pbe1.IsActive = false;
        pbe1.UseStandardPrice = false;
        pbe1.CurrencyIsoCode = 'USD';
        
        //pbe.name = productId.name;
        insert pbe1;
        PricebookEntry pbe = new PricebookEntry();
        pbe.Pricebook2Id = priceB.id;//Test.getStandardPricebookId();
        pbe.Product2Id =prod1.id;
        pbe.UnitPrice = 10000;
        pbe.IsActive = true;
        pbe.UseStandardPrice = false;
        pbe.CurrencyIsoCode = 'USD';
        insert pbe;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
        /*Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            //RecordTypeId = rt.Id,
            AccountId = newAccount.Id,
            StageName = 'Prospecting', 
            CloseDate = System.today().addDays(30),
            Amount = 1000 
        );*/
        try {
            insert opp;
            //System.debug('After insert - Opportunity Id: ' + opp.Id);
        } catch (Exception e) {
            //System.debug('Insert failed: ' + e.getMessage());
        }
        
        Quote q = new Quote(); 
        String hashString =  String.valueOf(Datetime.now().formatGMT('yyyyMMddHHmmss'));
        q.name = 'CVA-'+hashString+'';
        q.Product__c   =prod1.id;
        q.opportunityId = opp.id;
        q.Scenarios__c = 1;
        q.CVA_Serial_Number__c ='12345678';
        q.PriceBook2Id  = priceB.Id;
        q.RecordTypeid = [SELECT Id from RecordType WHERE Name = 'Aftermarket Quote Type' and SobjectType = 'Quote'].id;
        insert q;
        
        QuoteLineItem qli = new QuoteLineItem(
            QuoteId = q.Id,
            //PriceBookEntryId =priceBookList[0].id,
            PriceBookEntryId =pbe.id,
            product2Id = prod1.id,
            UnitPrice=100, 
            digital__c= '100',
            terms__c= '100',
            hours__c= '100',
            epp__c= 'DESC',
            prevmainparts__c= 'DESC',
            Quantity=1,
            Customer_Selection__c = false,
            ServiceDate = Date.today()
        );
        insert qli;
        List<QuoteLineItem> QLIList = new List<QuoteLineItem> ();
        List<Quote> QL = new List<Quote>();
        QLIList.add(qli);
        QL.add(q);
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__c = newAccount.Id;
        oca.Business_Contact__c=testContact.Id;
        oca.Financial_Disclosure__c = true;
        update oca;
        SB_Ref_Table__c ocaLetter = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                     Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c ='OCA_First_Financial_Disclosure_en_US'];
        
        
        // Mock the HTTP Callout response
        //Test.setMock(HttpCalloutMock.class, new MockHttpCallout());
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // GC_OCA_TermsAndConditionsController.downloadedDocWrapper dn = new GC_OCA_TermsAndConditionsController.downloadedDocWrapper();
        Test.startTest();
        String methodName = 'First';
        string error = '';
        System.runAs(testUSer){ 
            try{
                GC_OCA_TermsAndConditionsController.downloadedDocWrapper dn =  GC_OCA_TermsAndConditionsController.generatePdfFromSignAndSubmit(oca.Id,methodName);
                GC_OCA_TermsAndConditionsController.generateLetter('OCA Customer Letter',oca.Id,null,QLIList,ocaLetter,methodName);
                GC_OCA_TermsAndConditionsController.saveLetter('OCA Customer Letter',oca.Id,qli.Id,QLIList,ocaLetter,'test1234',methodName);
                GC_Utility.DetailedResponse resp = GC_OCA_TermsAndConditionsController.saveLetter(
                    'OCA Customer Letter', oca.Id, qli.Id, QLIList, ocaLetter, 'test1234', methodName
                );
                System.assertEquals(true, resp.isSuccess, 'Expected successful saveLetter result');
                //System.assert(resp.message != null || resp.message == '', 'Expected message to be returned or empty');
                
            }     
            catch(exception e){}   
        }
        Test.stopTest();
        // System.assertEquals(true, saveResponse.isSuccess);
        // System.assertEquals('mocked_document_response', saveResponse.message);
        
    }
    
    @isTest 
    static void getPDFIdTest() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        
        /*ContentDocumentLink contentlink=new ContentDocumentLink();
contentlink.LinkedEntityId= oca.Id;
contentlink.ShareType= 'I';
contentlink.ContentDocumentId= testContent.ContentDocumentId;
contentlink.Visibility = 'AllUsers'; 
insert contentlink;*/
        Test.startTest();
        //GC_OCA_TermsAndConditionsController.downloadedDocWrapper pdf = GC_OCA_TermsAndConditionsController.getPDFID(oca.Id);
        Test.stopTest();
        
    }
    @isTest
    static void submitFlagDatabaseUpdateTest(){
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        System.runAs(testUser){
            Test.startTest();   
            try
            {
                Online_Credit_Application__c OCA = new Online_Credit_Application__c();
                OCA.Account__c = testAccount.Id;
                OCA.Business_Contact__c=con.Id;
                OCA.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
                OCA.OCA_Locale__c='US'; 
                OCA.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
                OCA.Business_Type__c = 'Partnership';
                insert OCA;
                GC_OCA_TermsAndConditionsController.submitFlagDatabaseUpdate(OCA.Id);         
            }
            catch (exception e)
            {
                system.debug('error encountered in submit database update: ' + e.getMessage());
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void saveAttachmentTest(){
        Account newAccount = new Account(Name = 'Test Account',
                                         RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
                                         Source__c = 'US',
                                         Account_Country__c = 'US'
                                        );
        insert newAccount;
        Contact testContact = new Contact(LastName = 'Test', AccountId = newAccount.Id);
        insert testContact;  
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            AccountId = newAccount.Id,
            StageName = 'Prospecting', 
            CloseDate = System.today().addDays(30), 
            Amount = 1000 
        );
        try {
            insert opp;
            //System.debug('After insert - Opportunity Id: ' + opp.Id);
        } catch (Exception e) {
            //System.debug('Insert failed: ' + e.getMessage());
        }
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord(); 
        Opportunity_Letter__c ol = new  Opportunity_Letter__c();
        ol.Letter_Type__c = 'Cat Internal OCA CA PDF US English';
        ol.Opportunity__c = opp.id;
        insert ol;
        
        //Simulate a base64-encoded PDF string
        String base64Data = EncodingUtil.base64Encode(Blob.valueOf('Sample test PDF content'));
        
        List<Online_Credit_Application_Owner__c> ocao=  [Select id from Online_Credit_Application_Owner__c Limit 1];
        
        Test.startTest();
        GC_Utility.DetailedResponse response = GC_OCA_TermsAndConditionsController.saveAttachment(base64Data,ol,oca.Id, UserInfo.getUserId(),'TestMethod');
        Test.stopTest();
        
        
        System.assertNotEquals(null, response, 'Response should not be null');
        System.assertNotEquals(null, response.message, 'ContentDocument ID should be returned');
        
        List<ContentDocument> docs = [SELECT Id, Title FROM ContentDocument WHERE Id = :response.message];
        System.assertEquals(1, docs.size(), 'One content document should have been created');
        
    }
    @isTest
    static void savePDFToSignAgreementTest(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
        Test.startTest();  
        GC_OCA_TermsAndConditionsController.savePDFToSignAgreement(oca.Id,'5402','Test');
        GC_OCA_TermsAndConditionsController.savePDFToSignAgreement('123213213213','5402','Test');
        Test.stopTest();
    }
    
    @isTest
    static void createRecordOnSignAgreementTest(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
        Test.startTest();  
        GC_OCA_TermsAndConditionsController.createRecordOnSignAgreement(oca.Id,'5402','Test');
        Test.stopTest();
    }    
    
    @isTest
    static void getSignedDisclosureDocTest(){
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord(); 
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c=con.Id;
        update oca;
        
        Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c
            (Online_Credit_Application__c=oca.Id,Is_Primary__c = true,Contact__c =Con.Id ,Signed_Disclosure__c ='TestSign' );
        insert primeOwner;   
        List<Online_Credit_Application_Owner__c> ocao=   GC_OnlineCreditAppController.getOwnersByOCAId(oca.Id);
        String ocaId = String.valueOf(oca.Id);     
        Test.startTest(); 
        System.runAs(testUSer){
            GC_OCA_TermsAndConditionsController.getSignedDisclosureDoc(ocaId,'TestSign');
        }
        Test.stopTest();
    }    
    
    
    @isTest
    static void getSignDisclosurePdfTest() {
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Opportunity' AND Name = 'Partner Opportunity' LIMIT 1];
        
        // Create necessary data
        Account testAccount = GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');
        Contact con = GC_OCA_TestDataGenerator.createContact(testAccount);
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
        
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        insert testUser;
        //System.debug('After insert testUser ' + testUser);
        
        Contact cont = new Contact(Id=testUser.ContactId);
        
        // Create OCA record
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__c = con.AccountId;
        oca.Business_Contact__c = cont.Id;
        oca.OCA_Locale__c = 'US';
 
        try {
            update oca;
           // System.debug('After insert - Opportunity Id: ' + oca);
        } catch (Exception e) {
           // System.debug('Insert failed: ' + e.getMessage());
        }
        
        GC_OCA_Callout_Mapping__mdt mockMapping = 
            (GC_OCA_Callout_Mapping__mdt) GC_OCA_Callout_Mapping__mdt.getSObjectType().newSObject(null, true);
        mockMapping.Country_Name__c = 'US';
        mockMapping.Label = 'Credit Limit';
        mockMapping.Inactive__c = false;
        mockMapping.DeveloperName = 'Test_Mapping';
        
        // Mock GC_OCA_Callout_Static_Value__mdt
        GC_OCA_Callout_Static_Value__mdt mockStaticValue = 
            (GC_OCA_Callout_Static_Value__mdt) GC_OCA_Callout_Static_Value__mdt.getSObjectType().newSObject(null, true);
        mockStaticValue.GC_OCA_Callout_Mapping__c = mockMapping.Id;
        mockStaticValue.DeveloperName = 'CA';
        mockStaticValue.Attribute_Name__c = 'CA';
        mockStaticValue.Attribute_Value__c = '50000';
        //System.debug('Calling getSignDisclosurePdf with OCA Id: ' + oca.Id);
        
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            RecordTypeId = rt.Id,
            StageName = 'Prospecting', 
            CloseDate = System.today().addDays(30), 
            Amount = 1000 
        );
        try {
            insert opp;
            //System.debug('After insert - Opportunity Id: ' + opp.Id);
        } catch (Exception e) {
           // System.debug('Insert failed: ' + e.getMessage());
        }
        
        
        // Create SB_Ref_Table__c record
        SB_Ref_Table__c table = new SB_Ref_Table__c(
            Company_Code__c = 'CFSC',
            Country_Code__c = 'USSF',
            CurrencyIsoCode = 'USD',
            Is_Audit__c = false,
            Is_Monthly_Audit__c = false,
            Is_Repo__c = false,
            Language__c = 'English',
            Letter_Code__c = 'USOCACATDLLTR',
            Letter_Description__c = 'OCA_First_Financial_Disclosure_en_US',
            Manual_Fields_Type__c = 'None',
            Name = 'Dealer ltr',
            Object__c = 'Opportunity'
        );
       // System.debug('DEBUG: SB_Ref_Table__c ' + table);

insert table;

//System.debug('DEBUG: SB_Ref_Table__c  ' + table.Id);

// Optional: Query to confirm it's retrievable (in tests or if needed for logic)
SB_Ref_Table__c insertedTable = [SELECT Id, Letter_Description__c FROM SB_Ref_Table__c WHERE Id = :table.Id];
//System.debug('DEBUG: Queried inserted SB_Ref_Table__c: ' + insertedTable);
        
        // Mock Web Service Callout
        String mockWSResponse = '<DocumentResponse>Sample Document Content</DocumentResponse>';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockWSResponse));
        
        // Insert test content
        ContentVersion cv = new ContentVersion(
            Title = 'Test PDF',
            PathOnClient = 'Test.pdf',
            VersionData = Blob.valueOf('PDF test content'),
            IsMajorVersion = true
        );
        insert cv;
        
        //  Query the related ContentDocument ID
        ContentVersion insertedVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        Id contentDocId = insertedVersion.ContentDocumentId;
        
        //  Insert ContentDistribution (public link)
        ContentDistribution cd = new ContentDistribution(
            Name = 'Test Dist',
            ContentVersionId = cv.Id,
            PreferencesAllowViewInBrowser = true,
            PreferencesLinkLatestVersion = true
        );
        insert cd;
        
        //  Mock the saveAttachment method
        GC_Utility.DetailedResponse mockSaveResponse = new GC_Utility.DetailedResponse();
        mockSaveResponse.message = contentDocId;
        
        Online_Credit_Application__c ocaList =[Select Id,Business_Contact__r.Id,OCA_Locale__c from Online_Credit_Application__c where Id =:oca.Id];
        // String ocaId = oca.Id;
        GC_OCA_Callout_Mapping__mdt mdt= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c, Screens_Custom_Metadata_Name__c,Country_Name__c,Type__c from GC_OCA_Callout_Mapping__mdt where Inactive__c = false and Country_Name__c ='US' and Label =:'Credit Limit' Limit 1];		
        List<GC_OCA_Callout_Static_Value__mdt> mdt1 = new List<GC_OCA_Callout_Static_Value__mdt> ([Select id,Attribute_Value__c,Attribute_Name__c from GC_OCA_Callout_Static_Value__mdt Where GC_OCA_Callout_Mapping__c =: mdt.Id]);
        
        // Start test and run as test user
        Test.startTest();
        System.runAs(testUser) {
            try {
                
                
                //  GC_OCA_TermsAndConditionsController.downloadedDocWrapper result = 
                //    GC_OCA_TermsAndConditionsController.getSignDisclosurePdf(oca.Id);  
                
                //      GC_OCA_TermsAndConditionsController.downloadedDocWrapper  result = new GC_OCA_TermsAndConditionsController.downloadedDocWrapper();
                //  result.docPublicUrl = 'https://catfinancial--ocaagile.sandbox.my.salesforce.com/sfc/p/dx000001chEf/a/dx000000B83t/DOCnUe2QqSrRwUe66lxD2E6V_xgTZ9bcVUEjOT97P24&type=invoice_pdf';
                //   result.isSuccess = true;
                GC_OCA_TermsAndConditionsController.downloadedDocWrapper result1 = 
                    GC_OCA_TermsAndConditionsController.getSignDisclosurePdf(ocaList.Id);  
                System.assertNotEquals(null, result1, 'Result should not be null');
                System.assertEquals(true, result1.isSuccess, 'Should indicate success');
                System.assertNotEquals(null, result1.docPublicUrl, 'Should return public URL');
            } catch (Exception e) {
               // System.debug('Exception in getSignDisclosurePdf:' + e.getMessage() + ' at line: ' + e.getLineNumber() + ' is caused by: ' + e.getCause());
            }
        }
        Test.stopTest();
    }
    
    @isTest
    static void getSignAgreementRecordTest(){
        
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        
        Account testAccount1 =  GC_OCA_TestDataGenerator.createAccount('Applicant Account1', 'Customer_Account_Type');  
        Contact con1 =  GC_OCA_TestDataGenerator.createContact(testAccount1);
        
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        TA_Country__c tc =[ SELECT id FROM TA_Country__c WHERE TA_Locale__c =:testuser.LanguageLocaleKey];
        
        
        Online_Credit_Application__c oca1 = new Online_Credit_Application__c();
        oca1.Account__c = testAccount.Id;
        oca1.Business_Contact__c=con.Id;
        oca1.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca1.OCA_Locale__c='US'; 
        oca1.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca1.Business_Type__c = 'Partnership';
        insert oca1;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca1.Id LIMIT 1];
        Online_Credit_Application_Owner__c primeOwner = new Online_Credit_Application_Owner__c
            (Online_Credit_Application__c=ocaDataList.Id,Is_Primary__c = true,Contact__c =Con.Id,Signed__c = true );
        
        insert primeOwner;   
        
        Online_Credit_Application__c oca2 = new Online_Credit_Application__c();
        oca2.Account__c = testAccount1.Id;
        oca2.Business_Contact__c=con1.Id;
        oca2.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca2.OCA_Locale__c='US'; 
        oca2.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca2.Business_Type__c = 'Partnership';
        insert oca2;
        Online_Credit_Application__c ocaDataList1 = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca1.Id LIMIT 1];
        
        List<Online_Credit_Application_Owner__c> primeOwerlist = [select id, Signed__c, Online_Credit_Application__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaDataList.Id and is_Primary__c = true];  
        Signed_Agreement__c sag = new Signed_Agreement__c(OCA_Related_Party__c=primeOwner.Id);
        insert sag;
        String BodyTest = 'filebody';
        Blob BodyTest1 = Blob.valueOf(BodyTest);
        attachment att = new attachment(Name = 'CA First Financial Disclosure' , ParentId = sag.Id , Body = BodyTest1);
        insert att;
        attachment att1 = new attachment(Name = 'CA Second Financial Disclosure' , ParentId = sag.Id , Body = BodyTest1);
        insert att1;
        String ocaId = String.valueOf(ocaDataList.Id);     
        Test.startTest(); 
        System.runAs(testUSer){
            GC_OCA_TermsAndConditionsController.getSignAgreementRecord(ocaDataList.Id);
            GC_OCA_TermsAndConditionsController.getSignAgreementRecord(ocaDataList1.Id);
        }
        Test.stopTest();
    }    
    
    @isTest
    static void updateFinancialDisclosureTest(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord(); 
        Account testAccount = [Select id from Account LIMIT 1];
        User testUSer = [Select Id, LanguageLocaleKey, Portal_Country__c from user where AccountId =: testAccount.Id limit 1];
        String ocaId = String.valueOf(oca.Id);     
        Test.startTest(); 
        GC_OCA_TermsAndConditionsController.updateFinancialDisclosure(ocaId);
        Test.stopTest();
    }    
    @isTest
    static void getLabelTranslationTest(){
        List<String> sfdclabels=new List<String>{'new'};
            Test.startTest(); 
        List<GC_OCA_TermsAndConditionsController.LabelTranslations> labelTranslations = GC_OCA_TermsAndConditionsController.getLabelTranslation(sfdclabels,'fr_CA'); 
        Test.stopTest();
    }
    
    @isTest 
    static void testGetInitializationDataDual() {
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        TA_Country__c tc =[ SELECT id FROM TA_Country__c WHERE TA_Locale__c =:testuser.LanguageLocaleKey];
        
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        dealacc.Billingstreet = 'Street';
        dealacc.Billingcity = 'city';
        dealacc.Billingstate = 'Alabama';
        dealacc.Billingpostalcode = '666666';
        dealacc.Billingcountry = 'US';
        update dealacc;
        
        Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
        ta.isRetail__c = true;
        ta.Language__c = testuser.LanguageLocaleKey;
        ta.Country__c = tc.Id;
        insert ta;  
        //System.debug('ta is'+ ta + 'Testaccount:' +testAccount);
        
        Online_Credit_Application__c oca1 = new Online_Credit_Application__c();
        oca1.Account__c = testAccount.Id;
        oca1.Business_Contact__c=con.Id;
        oca1.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca1.OCA_Locale__c='US'; 
        oca1.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca1.Business_Type__c = 'Partnership';
        // oca1.RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId('Online_Credit_Application__c','OCA Dual Record Type');
        insert oca1;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca1.Id LIMIT 1];
        
        Online_Credit_Application_Owner__c ocaOwn= new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca1.Id,
            Contact__c = testUser.contactid,
            is_Primary__c=true);
        // Boolean RecordType = GC_OCA_Utils.isThisOCAOfDualType(oca1.RecordTypeId);
        // System.debug('record type is: ' + RecordType);
        list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                      where Language__c =: testuser.LanguageLocaleKey and Account__c =: dealacc.id and is_active__c = true and isRetail__c = true and Country__c =:tc.Id  limit 1];
        system.assertEquals(dealerTCSList.size(), 1);
        //System.debug('*****dealerTCSList 631 :' +dealerTCSList);
        //System.debug('*****ocaDataList :' +ocaDataList);
        
        insert ocaOwn;  
        
        string TcsInfo;
        System.runAs(testUser)
        {
            Test.startTest(); 
            
            GC_OCA_TermsAndConditionsController.InitializationWrapper response = GC_OCA_TermsAndConditionsController.getInitializationDataDual(dealacc.Id, testUser.LanguageLocaleKey,oca1.Id);
            TcsInfo = response.TCS;
            //System.debug('response is:' + response.TCS);
            Test.stopTest();
            
        }      
    }
    @isTest 
    static void testGetInitializationDataDual1() {
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        TA_Country__c tc =[ SELECT id FROM TA_Country__c WHERE TA_Locale__c =:testuser.LanguageLocaleKey];
        
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        dealacc.Billingstreet = 'Street';
        dealacc.Billingcity = 'city';
        dealacc.Billingstate = 'Alabama';
        dealacc.Billingpostalcode = '666666';
        dealacc.Billingcountry = 'US';
        update dealacc;
        
        Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
        ta.isRetail__c = true;
        ta.Language__c = testuser.LanguageLocaleKey;
        ta.Country__c = tc.Id;
        insert ta;  
        //System.debug('ta is'+ ta + 'Testaccount:' +testAccount);
        
        Terms_and_Agreement__c taCat = new Terms_and_Agreement__c();
        taCat.is_active__c = true;
        taCat.isCatCard__c = true;
        taCat.Language__c = testUser.LanguageLocaleKey;
        taCat.Country__c = tc.Id;
        taCat.Agreement_Body__c = 'CatCard T&C Body';
        insert taCat;
        
        Online_Credit_Application__c oca1 = new Online_Credit_Application__c();
        oca1.Account__c = testAccount.Id;
        oca1.Business_Contact__c=con.Id;
        oca1.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca1.OCA_Locale__c='US'; 
        oca1.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca1.Business_Type__c = 'Partnership';
        
        // oca1.RecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId('Online_Credit_Application__c','OCA Dual Record Type');
        insert oca1;
        Online_Credit_Application__c ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :oca1.Id LIMIT 1];
        
        Online_Credit_Application_Owner__c ocaOwn= new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca1.Id,
            Contact__c = testUser.contactid,
            is_Primary__c=true);
        // Boolean RecordType = GC_OCA_Utils.isThisOCAOfDualType(oca1.RecordTypeId);
        // System.debug('record type is: ' + RecordType);
        list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                      where Language__c =: testuser.LanguageLocaleKey and Account__c =: dealacc.id and is_active__c = true and isRetail__c = true and Country__c =:tc.Id  limit 1];
        system.assertEquals(dealerTCSList.size(), 1);
        //System.debug('*****dealerTCSList 631 :' +dealerTCSList);
        //System.debug('*****ocaDataList :' +ocaDataList);
        
        insert ocaOwn;  
        
        string TcsInfo;
        System.runAs(testUser)
        {
            Test.startTest(); 
            GC_OCA_TermsAndConditionsController.InitializationWrapper response1 = GC_OCA_TermsAndConditionsController.getInitializationDataDual(dealacc.Id,null,oca1.Id);
            GC_OCA_TermsAndConditionsController.getInitializationDataDual(dealacc.Id, '', oca1.Id);
            GC_OCA_TermsAndConditionsController.getInitializationDataDual(null, null, '001XXXXXXXXXXXX'); // bad OCA Id
            
            Test.stopTest();
        }   
    }
    
    @isTest 
    static void testGetInitializationDataDual2() {
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
        // Account testAccount = [Select id from Account];
        // User testUser = [Select Id, LanguageLocaleKey,contactid from user where AccountId =: acc.Id limit 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c=con.Id;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.OCA_Locale__c='US'; 
        oca.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca.Business_Type__c = 'Partnership';
        insert oca;
        
        // Account testAccount = [Select id from Account];
        // User testUser = [Select Id, LanguageLocaleKey,contactid from user where AccountId =: testAccount.Id limit 1];
        TA_Country__c tc =[ SELECT id FROM TA_Country__c WHERE TA_Locale__c =:testuser.LanguageLocaleKey];
        
        //create test account 
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        
        Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
        ta.Country__c =tc.id;
        ta.Language__c = testuser.LanguageLocaleKey;
        insert ta;  
        list<Terms_and_Agreement__c> dealerTCSList = [select Id, Agreement_Body__c, Account__r.name from Terms_and_Agreement__c 
                                                      where Language__c =: testuser.LanguageLocaleKey and Account__c =: dealacc.id and is_active__c = true limit 1];
        system.assertEquals(dealerTCSList.size(), 1);
        string TcsInfo;
        //System.debug('*****TcsInfo :' +TcsInfo);
        System.runAs(testUSer){
            //  GC_OCA_TermsAndConditionsController.InitializationWrapper response = GC_OCA_TermsAndConditionsController.getInitializationDataDual(dealacc.Id, testUser.LanguageLocaleKey,oca.Id);
            //System.debug('*****TcsInfo :' +TcsInfo);
            // TcsInfo = Response.TCS;
            //System.debug('*****TcsInfo :' +TcsInfo);
            //System.assert(response.isSuccess);
            //System.assert(response.tcs != null);
            
        }
        Online_Credit_Application_Owner__c ocaOwn= new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = testUser.contactid,
            is_Primary__c=true);
        insert ocaOwn;
        
        //System.debug('*****OCA :' +OCA);
        //    System.runAs(testUser){
        //      GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA(OCA.id,TcsInfo, 'Test', null, 'Test', true);
        //    }
        //system.assert(!string.isblank(Fileid));
    }   
    
    //===    
    @isTest 
    static void testGetInitializationDataWithSecondaryLanguageDual() {
        // Account testAccount = [Select id from Account];
        // User testUSer = [Select Id, LanguageLocaleKey, Portal_Country__c from user where AccountId =: testAccount.Id limit 1];  
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
        // Account testAccount = [Select id from Account];
        // User testUser = [Select Id, LanguageLocaleKey,contactid from user where AccountId =: acc.Id limit 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        //update TA Country object so that secondary OCA language matches user's language
        TA_Country__c countrySetting = [select Id FROM TA_Country__c
                                        WHERE country_Code__c = :testUSer.Portal_Country__c];
        countrySetting.OCA_Terms_Conditions_Secondary__c = 'test secondary tcs';
        countrySetting.OCA_TCS_Language_Code_Secondary__c = testUSer.LanguageLocaleKey;
        update countrySetting;
        
        
        System.runAs(testUSer){
            // GC_OCA_TermsAndConditionsController.InitializationWrapper response = GC_OCA_TermsAndConditionsController.getInitializationDataDual(testAccount.Id, testUser.LanguageLocaleKey,oca.Id);
            
        }
    }
    
    //=======================================================================================
    @isTest
    static void SubmitFieldsUpdateTest(){
        
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord(); 
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c=con.Id;
        update oca;
        Test.startTest();
        System.runAs(testUSer){
            GC_OCA_TermsAndConditionsController.SubmitFieldsUpdate(oca);
        }
        Test.stopTest();
    }
    //===============================================================================================================================
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        private String responseBody;
         
        public MockHttpResponseGenerator(String responseBody) {
            this.responseBody = responseBody;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/xml');
            res.setBody('<?xml version="1.0"?><DocumentResponse>mocked_document_response</DocumentResponse>');
            res.setStatusCode(200);
            return res;
        }
    }
    
    //==============================================================================================================================
    
    // Mock for saveAttachment method
    public class MockSaveAttachment {
        public GC_Utility.DetailedResponse saveAttachment(String att, Opportunity_Letter__c oppLetter, String ocaID, String param1, String param2) {
            GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
            response.message = 'mockContentDocId';
            return response;
        }    
    }    
    
    //=================================================================================================================================
    
    @isTest
    static void getCatCardCustomerAgreementTest1() {
        // Create test data
        Account testAccount = GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con = GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        insert testUser;
        
        TA_Country__c tc = [SELECT id FROM TA_Country__c WHERE TA_Locale__c = :testUser.LanguageLocaleKey];
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        
        // Create and INSERT the Terms_and_Agreement__c record
        Terms_and_Agreement__c ta = new Terms_and_Agreement__c();
        ta.Account__c = dealacc.id;
        ta.Agreement_Body__c = 'test text';
        ta.is_active__c = true;
        ta.Country__c = tc.id;
        ta.Language_Locale__c = testUser.LanguageLocaleKey; 
        ta.Cat_Card_Customer_Agreement__c = true;
        insert ta; 
        Test.startTest();
        System.runAs(testUser) {
            GC_OCA_TermsAndConditionsController.InitializationWrapper result = 
                GC_OCA_TermsAndConditionsController.getCatCardCustomerAgreement(testUser.LanguageLocaleKey);
            
            // Add assertions to validate the result
            System.assertEquals(true, result.isSuccess, 'Should have succeeded');
            System.assertEquals(ta.Agreement_Body__c, result.tcs, 'Agreement body should match');
            System.assertEquals(ta.Id, result.catAgreementId, 'Agreement ID should match');
        }
        Test.stopTest();
    }
    
    @isTest
    static void getCatCardCustomerAgreementTest2(){
        
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(testAccount);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            FederationIdentifier = 'ttest12345@test.com',
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        //this will cover the false part
        Test.startTest();
        System.runAs(testUSer){
            GC_OCA_TermsAndConditionsController.InitializationWrapper result;
            try{
                result = GC_OCA_TermsAndConditionsController.getCatCardCustomerAgreement(testUser.LanguageLocaleKey);
                System.assertEquals(false, result.isSuccess, 'Should have failed'); 
            }catch(Exception ex){
                // Add assertions to validate the result
                System.assertEquals(false, result.isSuccess, 'Should have failed'); 
            }
        }
        Test.stopTest();
    }
}