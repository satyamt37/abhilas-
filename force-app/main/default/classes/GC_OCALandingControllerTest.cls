/**
* @author  dbacher, salesforce.com
* @date    8/1/18
* @group   
*
* @description
* Tests:   GC_OCALandingController
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 8/1/18      dbacher     
*/

@isTest
private class GC_OCALandingControllerTest {
    public static final String CountryCode= 'US';    
    @testSetup
    static void setupTestData(){
        GP_Properties__c GPPropertiesObj = new GP_Properties__c();
        GPPropertiesObj.name = 'GC_CA_Web_submitDocuSign_DPENV';
        GPPropertiesObj.long_value__c = '/PRE';
        INSERT GPPropertiesObj;
        
        GP_Properties__c GPPropertiesObj2 = new GP_Properties__c();
        GPPropertiesObj2.name = 'GC_CA_Web_submitDocuSign_URL';
        GPPropertiesObj2.long_value__c = '/signdocumentsf';
        INSERT GPPropertiesObj2;
        
        Account testAccount = new Account(Name = 'test account');
        insert testAccount;
        
        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
        insert testContact;
        
        Opportunity testOpp = new Opportunity(name ='Test', AccountId = testAccount.ID, StageName = 'Closed Won', CloseDate = System.TODAY());
        insert testOpp;
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        GC_TestUtil.createGPProperties();
        // Create user
        User testUser4 = new User(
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
            Portal_Country__c = 'US',
            Country__c = 'US',
            FederationIdentifier = 'tytu3'
        );
        Database.insert(testUser4);
        
        Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
            Account__c = testAccount.Id,
            Business_Contact__c = testContact.Id,
            OwnerId = testUser4.Id,
            Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED,
            OCA_Locale__c='en_US',
            Opportunity__c = testOpp.Id
        );
        insert existingOCA;
        
        String mylocale =[select id , Portal_Locale__c from user where id = :  UserInfo.getuserid()].Portal_Locale__c;
        TA_Country__c countr1= new TA_Country__c();
        system.debug('mylocale---->'+mylocale) ;
        if(mylocale != null && mylocale.length() == 5)
        {
            String loca = mylocale.substring(3, 5);
            countr1.Name=loca;
            countr1.Country_Code__c=loca;
        }       
        else if(mylocale != null && mylocale.contains('Canada'))
        {
            countr1.Name='CA';
            countr1.Country_Code__c='CA';
            countr1.Geo_Region__c='North America';
        }
        else
        {
            countr1.Name='US';
            countr1.Country_Code__c='US';
            countr1.Geo_Region__c='North America';
        }
        insert countr1;
        
        TA_Country__c countr2 = new TA_Country__c(Name='CA',Country_Code__c='CA',Geo_Region__c='North America', OCA_View_Card_Info_Button__c=true );
        insert  countr2;
        
        List<GP_Properties__c> lstProp = new List<GP_Properties__c>();
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_NonDual_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_NonDual_Retail_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_NonDual_CatCard_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_Dual_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_Dual_Retail_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_Dual_CatCard_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));          
        insert lstProp;
        /* GC_Credit_App_Setting__mdt creditMetadta = new GC_Credit_App_Setting__mdt(
Country_Code__c = 'US';
);
insert creditMetadta;*/
    }
    
    static testMethod void testGetRunningUser() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE ContactId =: testContact.Id];
        GP_Properties__c gp =new GP_Properties__c(Name = 'OCA_Sublink', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token');        
        insert gp;
        Test.startTest();
        System.runAs(testUser){
            GC_OCALandingController.userResponse  runningUser = GC_OCALandingController.getRunningUser();
            //System.assertEquals(testUser.Id, runningUser.Id);
        }
        Test.stopTest();
    }
    
    static testMethod void testGetApplication() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE ContactId =: testContact.Id];
        
        Test.startTest();
        System.runAs(testUser){
            GC_OCA_DetailController.OCAInformationWrapper response = GC_OCALandingController.getApplication();
            System.assertNotEquals(null, response.oca);
            //      System.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION, response.oca.Status__c);
        }
        Test.stopTest();
    }
    
    static testMethod void testCancelApplication() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE ContactId =: testContact.Id];
        
        Test.startTest();
        System.runAs(testUser){
            GC_OCA_DetailController.OCAInformationWrapper response = GC_OCALandingController.getApplication();
            System.assertNotEquals(null, response.oca);
            //System.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_IN_PROGRESS, response.oca.Status__c);
            
            GC_Utility.DetailedResponse detailedResponse = GC_OCALandingController.cancelApplication(response.oca.Id);
         //   System.assertEquals(true, detailedResponse.isSuccess);
            
            response = GC_OCALandingController.getApplication();
            //System.assertEquals(null, response.oca);
            
            //detailedResponse = GC_OCALandingController.cancelApplication(null);                
            //System.assertEquals(false, detailedResponse.isSuccess);      
               
        }
        Test.stopTest();
    }
    
    
    static testMethod void testHasCoApp(){   
        String testLocale = 'US';      
        Boolean hasCoApplicant = GC_OCALandingController.hasCoApp(testLocale);     
        System.assertEquals(false, hasCoApplicant);    
    }   
    
    
    static testMethod void testUpdateEmail() {
        Account testAccount = [Select Id from Account Limit 1];
        Opportunity testOpp = [Select Id from Opportunity Limit 1];
        //  Contact testContact = [SELECT Id,accountid FROM Contact LIMIT 1];
        //   User testUser = [SELECT Id, Portal_Language__c FROM User WHERE ContactId =: testContact.Id];
        Contact testContact = new Contact(firstname ='Con',LastName = 'Test', AccountId = testAccount.Id,email='test12345@test.com', MobilePhone='(484) 291-8946');
        insert testContact;
        
        //  Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
        GP_Properties__c gp =new GP_Properties__c(Name = 'OCA_Sublink', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token');        
        insert gp;
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        GC_TestUtil.createGPProperties();
        //Create user
        User testUser1 = new User(
            Username = System.now().millisecond() + 'test1234566@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'testt',
            Email = 'test1234566@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty67',
            CommunityNickname = 'test123458888',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US',
            FederationIdentifier = 'tytu'

        );
        Database.insert(testUser1);
        
        Test.startTest();
        System.runAs(testUser1){
            Account acc = new Account(Name = 'test account SEND Email');
            insert acc;
            
            Opportunity opp = new Opportunity(name ='Test', AccountId = acc.ID, StageName = 'Closed Won', CloseDate = System.TODAY());
            insert opp;
            
           // System.assertNotEquals(acc.id, null);
            Id CatCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('Cat Card Record Type').getRecordTypeId();
            Online_Credit_Application__c OCA = new Online_Credit_Application__c(
                Account__c = acc.id,
                Business_Contact__c = testContact.Id,
                OwnerId = testUser1.Id,
                Opportunity__c = opp.Id,
                // Id RecordTypeId = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('Cat Card Record Type').getRecordTypeId(),
                RecordTypeId = CatCardRecordType,
                Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW
            );
            insert OCA;
            insert new SB_Ref_Table__c(Name = 'OCA_CustomerLetter_en_AU', Country_Code__c = 'US', Object__c = 'test object',
                                       Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'OCA_CustomerLetter_en_AU', Class__c = 'test');
            
            // insert new SB_Ref_Table__c(Name = 'OCA_CustomerLetter_en_AU', Country_Code__c = 'US', Object__c = 'test object',
            //                       Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'OCA_CustomerLetter_en_AU', Class__c = 'test');
            
            
            Online_Credit_Application_Owner__c onlincApp = new Online_Credit_Application_Owner__c();
            onlincApp.Contact__c                         = testContact.id;
            onlincApp.Encrypted_String__c                ='encryptString dasd';
            onlincApp.Activated_Flag__c                  =true;
            insert onlincApp;
           // System.assertNotEquals(onlincApp.id, null);
            
            onlincApp.Online_Credit_Application__c = OCA.id;
            onlincApp.Activated_Flag__c            = false;
            update onlincApp;
            
            
            String emailResult = GC_OCALandingController.updateEmail([SELECT id, Online_Credit_Application__c FROM Online_Credit_Application_Owner__c]);   
           // System.assertEquals('success', emailResult);   
            
            
            String resendCoApEmailResult = GC_OCALandingController.resendCoApEmail([SELECT id,Encrypted_String__c,Activated_Flag__c,Activated_Timestamp__c, Business_Email__c FROM Online_Credit_Application_Owner__c][0]);   
           // System.assertEquals('success', resendCoApEmailResult);     
            //GC_OCALandingController.downloadedDocWrapper  dc =GC_OCALandingController.generateOCALetter(OCA,'en_US');
            GC_OCALandingController.hasCoApp('US');     
            
            
            list<Online_Credit_Application_Owner__c> ownerList = new list<Online_Credit_Application_Owner__c>();
            onlincApp.id = null;
            ownerList.add(onlincApp);
            
            String emailResultFail = GC_OCALandingController.updateEmail(ownerList);   
           // System.assertEquals('update failed', emailResultFail);   
            
            
            // GC_OCALandingController.resendCoApEmail(null);   
            
        } 
        Test.stopTest();
    }
    
     static testMethod void unitTestMethod1() {
        
        Account testAccount = new Account(Name = 'test account testuser5');
        insert testAccount;
        
        Contact testContact = new Contact(LastName = 'Test5', AccountId = testAccount.Id);
        insert testContact;
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        GC_TestUtil.createGPProperties();
        
        User testUser5 = new User(
            Username = System.now().millisecond() + 'test12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'test1233',
            Email = 'test1234567@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty1',
            CommunityNickname = 'test1234',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_CA',
            LanguageLocaleKey = 'en_CA',
            Portal_Country__c = 'CA',
            Country__c = 'CA',
            FederationIdentifier = 'tytu1'

             
        );
        
        Test.startTest();
       // Online_Credit_Application__c objOCA = [SELECT Id,Account__r.BillingPostalCode FROM Online_Credit_Application__c LIMIT 1];
          Online_Credit_Application__c objOCA = GC_OCA_TestDataGenerator.getOCARecord();
          objOCA.status__c = 'Approved';
           objOCA.OCA_Locale__c = 'en_US';
      Account ocaAccount = [SELECT Id, BillingPostalCode FROM Account WHERE Id =:objOCA.Account__c];
    ocaAccount.BillingPostalCode = '453';
    update ocaAccount;
      //  oca.Id = objOCA.Id;
        update objOCA;
        
        
        
        Online_Credit_Application_Owner__c onlincApp = new Online_Credit_Application_Owner__c();
        onlincApp.Contact__c = testContact.id;
        onlincApp.Encrypted_String__c ='encryptString dasd'; 
        insert onlincApp;
        System.assertNotEquals(onlincApp.id, null);        
        onlincApp.Online_Credit_Application__c = objOCA.id;
        update onlincApp;
        
        GC_OCALandingController.deleteApplication(objOCA.Id);
        
        
        //GC_OCALandingController.saveCoApEmail(null);   
        //GC_OCALandingController.deleteApplication(null);   
        
        
        Online_Credit_Application_Owner__c owner = [SELECT Id, Online_Credit_Application__c FROM Online_Credit_Application_Owner__c LIMIT 1];    
        String saveCoAppEmailResult = GC_OCALandingController.saveCoApEmail(owner);   
        System.assertEquals('success', saveCoAppEmailResult);   
       // Online_Credit_Application__c oca = new Online_Credit_Application__c();
       // oca.status__c = 'Approved';
       // oca.OCA_Locale__c = 'en_US';
      //  oca.Id = objOCA.Id;
      //  update oca;
        //System.runAs(testUser5){
            GC_OCALandingController.getCardInfo(objOCA.id);
        //}
        Test.stopTest();
    }

    
	static testMethod void testGetCardInfo() {   
        //Contact testContact = [SELECT Id FROM Contact LIMIT 1];   
        //User testUser = [SELECT Id FROM User WHERE ContactId =: testContact.Id];  
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        ocaData.Account__c = acc.Id;
        ocaData.Business_Contact__c = con.Id;
        
       	update ocaData; 
       	//Database.insert(ocaData);
        //user testUser = GC_OCA_TestDataGenerator.createCommunityUser();
 			User newTestUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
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
            FederationIdentifier = 'tytu2'

        );

        Test.startTest();   
        System.runAs(newTestUser){
            try{
             //Online_Credit_Application__c ocaDatanew = [SELECT Id from Online_Credit_Application__c where id =:ocaData.Id];
            //System.debug('ocaDatanew ==' + ocaDatanew);
            GC_OCALandingController.CardInfoWrapper cardWrapper = GC_OCALandingController.getCardInfo(ocaData.Id);  
            //System.debug('cardWrapper ==' + cardWrapper);
            //System.assertNotEquals(null, cardWrapper); 
            }catch(exception e){
                System.debug('e ==' + e);
            }            
        }   
        Test.stopTest();   
    }   

    
    static testMethod void Test_getApplicationAccessInformation_gettingCatCard(){   
        Test.startTest();
        // Arrange
        GC_Credit_App_Setting__mdt creditApp = [Select ID,Country_Code__c,CatCard__c,OCA_Retail__c From GC_Credit_App_Setting__mdt Limit 1];
        GC_OCALandingController.getApplicationAccessInformation();          
        Test.stopTest();
    }
    
    static testMethod void Test_getFieldAccountChange(){
        Test.startTest();
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        GC_OCALandingController.getFieldAccountChange(oca.Id);
        Test.stopTest();
    }
    static testMethod void Test_fetchB2CLoginURL(){
        Test.startTest();
        B2C_Login__mdt objB2CLogin = [SELECT Id,value__c FROM B2C_Login__mdt WHERE DeveloperName = 'Login_URL'limit 1];
        GC_OCALandingController.fetchB2CLoginURL();
        Test.stopTest();
    }
    static testMethod void Test_fetchB2CopenregisterURL(){
        Test.startTest();
        B2C_Login__mdt objB2CLogin = [SELECT Id, value__c FROM B2C_Login__mdt WHERE DeveloperName = 'openregisterURL' limit 1];
        GC_OCALandingController.fetchB2CopenregisterURL();
        Test.stopTest();
    }
//====================================================================================================================================
 /* static testMethod void Test_performeDocsProcess(){
  
        Test.startTest();
        TA_Country__c cntry= new TA_Country__c();
        cntry.Name='US';
        cntry.Country_Code__c='NA';
        cntry.Geo_Region__c='North America';
        insert cntry; 
 
        insert testAccount;
        //Online_Credit_Application__c objOCA = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        Online_Credit_Application__c objOCA = new Online_Credit_Application__c(
            Account__c = testAccount.Id);
            insert objOCA;
          insert new SB_Ref_Table__c(Name = 'OCA_CustomerLetter_en_US', Country_Code__c = 'test', Object__c = 'test object', Is_Repo__c = false,
                                        Company_Code__c = 'testcode', Letter_Code__c = 'CNDEMANDEGUAR', Letter_Description__c = 'OCA_CustomerLetter_en_US', Class__c = '');
        GC_OCALandingController.performeDocsProcess(objOCA.Id,true);
        Test.stopTest();
    } */
    static testMethod void Test_performeDocsProcess() {
        Test.startTest();

        User currentUser = [SELECT Id, Portal_Language__c, Portal_Locale__c,LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(currentUser) {
            currentUser.Portal_Language__c = 'en_US';
            currentUser.Portal_Locale__c = 'en_US';
            update currentUser;

            TA_Country__c cntry = new TA_Country__c();
            cntry.Name = 'US';
            cntry.Country_Code__c = 'NA';
            cntry.Geo_Region__c = 'North America';
            insert cntry;

            Account testAccount = new Account(
                Name = 'Test Account'
            );
            insert testAccount;

            Opportunity testOpportunity = new Opportunity(
                Name = 'Test Opportunity',
                StageName = 'Prospecting',
                CloseDate = Date.today(),
                AccountId = testAccount.Id 
            );
            insert testOpportunity;
           Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');
        dealacc.Billingstreet = 'Street';
        dealacc.Billingcity = 'city';
        dealacc.Billingstate = 'Alabama';
        dealacc.Billingpostalcode = '666666';
        dealacc.Billingcountry = 'US';
        dealacc.Enabled_for_OCA__c = true;
        update dealacc;

            Online_Credit_Application__c objOCA = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Opportunity__c = testOpportunity.Id,
                OwnerId = currentUser.Id,
                Dealer_Name__c =  dealacc.Id
            );
            insert objOCA;

            insert new SB_Ref_Table__c(
                Name = 'OCA_CustomerLetter_en_US', 
                Country_Code__c = 'US', 
                Object__c = 'Online_Credit_Application__c', 
                Is_Repo__c = false,
                Company_Code__c = 'testcode', 
                Letter_Code__c = 'CNDEMANDEGUAR', 
                Letter_Description__c = 'OCA_CustomerLetter_en_US', 
                Class__c = '',
                Manual_Fields__c = 'test_fields'
            );
       

         Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.Id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
        ta.Country__c =cntry.Id;
        ta.Language__c = currentUser.LanguageLocaleKey;
        ta.isCatCard__c =true;
        insert ta; 
            ContentDocumentLink contentlink=new ContentDocumentLink();
            contentlink.LinkedEntityId=ta.id;
           // contentlink.contentdocumentid=documents[0].id;
            contentlink.ShareType = 'I';
            contentlink.Visibility = 'AllUsers'; 

            GC_OCALandingController.performeDocsProcess(objOCA.Id, true);
             GC_OCALandingController.changeStatusOldOca(objOCA.Id);
         GC_OCALandingController.downloadedDocWrapper docWrap = GC_OCALandingController.generateOCALetter(objOCA,'en_US');
               GC_OCALandingController.sendOCAdetail(objOCA);
           GC_OCALandingController.enableDealerTermAgreement(objOCA);
           GC_OCALandingController.createCookie('button');


        }
        
        Test.stopTest();
    }

    @isTest
    static void testCardInfoWrapper() {
        // Create an instance of the inner class
        GC_OCALandingController.CardInfoWrapper wrapper = new GC_OCALandingController.CardInfoWrapper();

        // Assert the default values (from the constructor)
        System.assertEquals('', wrapper.cardNameValue, 'Card Name Value should be empty by default');
        System.assertEquals('', wrapper.applicantNameValue, 'Applicant Name Value should be empty by default');
        System.assertEquals('', wrapper.cardExpDateValue, 'Card Expiry Date should be empty by default');
        System.assertEquals('', wrapper.postalCodeValue, 'Postal Code Value should be empty by default');
        System.assertEquals('', wrapper.status, 'Status should be empty by default');
        System.assertEquals('', wrapper.ocaLocale, 'Locale should be empty by default');
        System.assertEquals(false, wrapper.isVisible, 'IsVisible should be false by default');
        System.assertEquals(null, wrapper.cardDecisionDate, 'Card Decision Date should be null by default');

        // Set values to properties
        wrapper.cardNameValue = 'Visa Platinum';
        wrapper.applicantNameValue = 'John Doe';
        wrapper.cardExpDateValue = '12/2030';
        wrapper.postalCodeValue = '12345';
        wrapper.status = 'Approved';
        wrapper.ocaLocale = 'en_US';
        wrapper.isVisible = true;
        wrapper.cardDecisionDate = DateTime.now();

        // Assert the values after setting them
        System.assertEquals('Visa Platinum', wrapper.cardNameValue, 'Card Name Value did not match');
        System.assertEquals('John Doe', wrapper.applicantNameValue, 'Applicant Name Value did not match');
        System.assertEquals('12/2030', wrapper.cardExpDateValue, 'Card Expiry Date did not match');
        System.assertEquals('12345', wrapper.postalCodeValue, 'Postal Code Value did not match');
        System.assertEquals('Approved', wrapper.status, 'Status did not match');
        System.assertEquals('en_US', wrapper.ocaLocale, 'Locale did not match');
        System.assertEquals(true, wrapper.isVisible, 'IsVisible should be true');
        System.assertNotEquals(null, wrapper.cardDecisionDate, 'Card Decision Date should not be null');

    }
    
    @isTest
    static void testGetCountrySettings() {
        TA_Country__c testCountry = new TA_Country__c(Country_Code__c = 'EE');
        insert testCountry;
        
        GC_OCALandingController.downloadedDocWrapper docWrap = new GC_OCALandingController.downloadedDocWrapper();
        docWrap.isSuccess = true;
        docWrap.docPublicUrl = 'tes';
        
        Test.startTest();
        TA_Country__c result = GC_OCALandingController.getCurrentUserCountryData();
        Test.stopTest();
        System.assertNotEquals(null, result);
        
    }
  
    @isTest
    static void ocaDecisionTest(){
        Test.startTest();
        Account acc = [SELECT Id, Name FROM Account WHERE Name = 'test account' LIMIT 1];
        Online_Credit_Application__c oca = [SELECT Id, Account__c FROM Online_Credit_Application__c WHERE Account__c =: acc.Id LIMIT 1];
        OCA_Decision__c ocad = new OCA_Decision__c();
        ocad.OCA__c = oca.Id;
        insert ocad;
        
        OCA_Decision__c result = GC_OCALandingController.getDecision(oca.Id);
        Test.stopTest();
        System.assertNotEquals(null, result);
    }
}