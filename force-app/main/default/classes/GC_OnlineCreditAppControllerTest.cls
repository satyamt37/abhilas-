/**
 * @author  dbacher, salesforce.com
 * @date    7/10/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 7/10/18      dbacher             US432 - add get settings functions
 */

 @isTest
 private class GC_OnlineCreditAppControllerTest {
     @testSetup
     static void setupTestData(){
         GC_TestUtil.createGPProperties();
 
         GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
                 GP_Country_Code__c = 'US',
                 GP_Dealer_Locator_Link__c = 'http://testlocator.com',
                 GP_Dealer_Locator_Link2__c = 'http://testlocator.com',
                 Name = 'United States');
         
         insert countrySetting;
 
         Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
         testAccount.source__c = 'US';
         testAccount.Account_Country__c = 'US';
         testAccount.Billingstreet = 'Street';
        testAccount.Billingcity = 'city';
        testAccount.Billingstate = 'Alabama';
        testAccount.Billingpostalcode = '666666';
        testAccount.Billingcountry = 'US';
         insert testAccount;
         
     /*    Group objG = new Group();
         objG.Name = 'CS_Error_Creation';
         objG.Type = 'Queue';
         objG.email = 'test@test.com';
         insert objG;
         
         QueueSobject mappingObject = new QueueSobject(QueueId = objG.Id, SobjectType = 'Case');
         System.runAs(new User(Id = UserInfo.getUserId()))
         {insert mappingObject;}*/
            
         //pull the group and if email is blank, set something there and update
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
         
         Contact testContact = new Contact(firstname ='Con',LastName = 'Test', AccountId = testAccount.Id,email='test12345@test.com', MobilePhone='(484) 291-8946');
         insert testContact;
 
         Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
 
         //Create user
         User testUser = new User(
             Username = System.now().millisecond() + 'test12345@test.com',
             ContactId = testContact.Id,
             ProfileId = p.Id,
             Alias = 'test1234',
             Email = 'test12345@test.com',
             FederationIdentifier = 'ttest123453232@test.com',
             EmailEncodingKey = 'UTF-8',
             LastName = 'McTesty',
             MCF_Home__c = 'temp',
             CommunityNickname = 'test12345',
             TimeZoneSidKey = 'America/Los_Angeles',
             LocaleSidKey = 'en_US',
             LanguageLocaleKey = 'en_US',
             Portal_Country__c = 'US'
         );
         Database.insert(testUser);
         Product2 prod= new Product2();
         prod.Name = 'PMP 345675';
         prod.ProductCode='424D';
         prod.Family='BACKHOE LOADERS';
         insert prod;
        
         Pricebook2 pricepb = new Pricebook2();
         pricepb.Name = 'Cat Card';
         insert pricepb;
        
         GC_TestUtil.createTestDataCountry();
         
         // Created dealer Test Account
         Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
         Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
         dealer.source__c = 'US';
         insert dealer;
         
         Opportunity opp = new Opportunity(Name = 'test opp', AccountId = testAccount.Id, NextStep = 'next', currencyISOcode = 'USD', closeDate = system.today(), Dealer__c = dealer.Id,
                                             AccountCountry__c = 'test', Term_in_Months__c = 10, Origination_System__c = 'CS', Transaction_Status__c = 'test', StageName = 'test',PriceBook2Id =pricepb.Id );
         insert opp;        
         
        
     }
 
     static testMethod void testGetCreditApplicationSetting() {
         GC_Credit_App_Setting__mdt settings = GC_OnlineCreditAppController.getCreditApplicationSetting();
         System.assertNotEquals(null, settings, 'Missing US General Setting');
 
         //GC_Credit_App_Prelim_Questions_Setting__mdt prelimQuestionsSetting = GC_OnlineCreditAppController.getPrelimQuestionsSetting(settings.Id);
         //System.assertNotEquals(null, prelimQuestionsSetting, 'Missing US Prelim Question Setting');
 
         //GC_Credit_App_Business_Contact_Setting__mdt businessContactSetting = GC_OnlineCreditAppController.getBusinessContactSetting(settings.Id);
        // System.assertNotEquals(null, businessContactSetting, 'Missing US Business Contact Setting');
 
        // GC_Credit_App_Business_Bkgrd_Setting__mdt businessBkgrdSetting = GC_OnlineCreditAppController.getBusinessBackgroundSetting(settings.Id);
        // System.assertNotEquals(null, businessBkgrdSetting, 'Missing US Business Background Setting');
 
         GC_Credit_App_Ownership_Setting__mdt ownershipSetting = GC_OnlineCreditAppController.getOwnershipSetting(settings.Id, '');
         System.assertNotEquals(null, ownershipSetting, 'Missing US Ownership Setting');
 
         GC_Credit_App_References_Setting__mdt referencesSetting = GC_OnlineCreditAppController.getReferencesSetting(settings.Id);
         System.assertNotEquals(null, referencesSetting, 'Missing US References Setting');
 
         GC_Credit_App_Sign_Submit_Setting__mdt signSubmitSetting = GC_OnlineCreditAppController.getSignSubmitSetting();
         System.assertNotEquals(null, signSubmitSetting, 'Missing US Sign Submit Setting');
     }
     
     static  testMethod void testGetSaveApplicationWithNewOCA(){
         GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_DPENV',long_value__c='123');
         GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_URL',long_value__c='123');
         insert new GP_Properties__c[]{pro,pro2};
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id,Email, FirstName, LastName from Contact Limit 1];
         
         User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
         
         System.runas(testUser){
             Test.startTest();
             Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE2));
             
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplication(true);
             System.assert(response.oca.Id != null);
             response.oca.Status__c = 'Submitted';
             response.oca.OCA_Submitted_Date__c = Date.today();
             response.oca.OCA_Locale__c = 'en_US';
             response.oca.Business_Type__c =  'Sole Proprietor';
             response.oca.Primary_Contact_Name__c =  'Tony';
             
       
             //response.oca.Dealer_Name__c=testDealerAccount.id;
             response = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response.oca), GC_OnlineCreditAppController.SECTION_BUSINESS_CONTACT_NAME, JSON.serialize(response.ocaOwners), JSON.serialize(response.ocaBankReferences),true,true);
 
             //update OCA and Save
             List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
             Contact owner1 = new Contact(
                 FirstName = 'Owner 1 first', 
                 LastName = 'owner 1 last',
                 Email = 'Owner1@test.com'
                 );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__c = owner1.Id));
 
             Contact owner2 = new Contact(
                 FirstName = 'Owner 2 first', 
                 LastName = 'owner 2 last',
                 Email = 'Owner2@test.com'
                 );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__c = owner2.Id));
 
             Contact owner3 = new Contact(
                 FirstName = 'Owner 3 first', 
                 LastName = 'owner 3 last',
                 Email = 'Owner3@test.com'
                 );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__c = owner3.Id));
 
             Contact owner4 = new Contact(
                 FirstName = 'Owner 4 first', 
                 LastName = 'owner 4 last',
                 Email = 'Owner4@test.com'
                 );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__c = owner4.Id));
 
             response = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response.oca), GC_OnlineCreditAppController.SECTION_OWNERSHIP_NAME, JSON.serialize(ocaOwners), JSON.serialize(response.ocaBankReferences),true,true);
             System.assertEquals(4, response.ocaOwners.size());
 
             //submit OCA and validate an opportunity is created
             system.debug('response 197' + response.oca);
             system.debug('response 198' + response.ocaOwners);
 
            // response = GC_OnlineCreditAppController.submitApplication(response.oca, response.ocaOwners);
             system.debug('response 198' + response);
             //System.assert(response.oca.Opportunity__c != null);
             
             Test.stopTest();
         }
     }
 
     static  testMethod void testSubmitApplication(){
         Account testAccount = [Select Id from Account Limit 1];
         
         Contact testContact = new Contact(firstname ='Con',LastName = 'Test', AccountId = testAccount.Id,email='test12345@test.com', MobilePhone='(484) 291-8946');
         insert testContact;
         
         Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
 
         //Create user
         User testUser = new User(
             Username = System.now().millisecond() + 'test12345@test.com',
             ContactId = testContact.Id,
             ProfileId = p.Id,
             Alias = 'test123',
             Email = 'test12345@test.com',
             FederationIdentifier = 'ttest1234532321@test.com',
             EmailEncodingKey = 'UTF-8',
             LastName = 'McTesty',
             CommunityNickname = 'test1234566',
             TimeZoneSidKey = 'America/Los_Angeles',
             LocaleSidKey = 'en_US',
             LanguageLocaleKey = 'en_GB',
             Portal_Country__c = 'GB'
         );
 
         Account testDealerAccount = new Account(
                 Name = 'Dealer Account',
                 RecordTypeId = AdminUtility.getAccountRecordTypeId('Dealer_Account_Type'),
                 Dealer_Code_del__c = 'M610',
                 Supplier_Number__c = 'M610',
             SOURCE__c='UK',
             Enabled_for_OCA__c = true
         );
          testDealerAccount.BillingStreet='Test1';
        testDealerAccount.BillingCity='Test1';
        testDealerAccount.BillingState='Test1';
         testDealerAccount.BillingCountry = 'UK';
         testDealerAccount.BillingPostalCode = '13238';
         insert testDealerAccount;
         
         insert new GP_Properties__c(
             Name = 'GC_OCA_DealerLocatorAPIToken',
             long_value__c = 'Basic bhdkdkuj'
         );         
 
         System.runas(testUser){
                  
             Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                 Account__c = testAccount.Id,
                 Business_Contact__c = testContact.Id,
                 // OwnerId = testUser.Id,
                 Status__c = 'Submitted',
                 Retail_Pay_History__c = '',
              Business_Type__c = 'Partnership');
             insert existingOCA;
        GP_Properties__c pro = new GP_Properties__c(Name='GC_OCA_DL_URI',long_value__c='/catDigital/dealerLocator/v4/masterCountries/search');
		 GP_Properties__c pro4 = new GP_Properties__c(Name='GC_OCA_DealerLocatorAPIToken',long_value__c='Basic bhdkdkuj');
         insert new GP_Properties__c[]{pro,pro4};

             Test.startTest();
             Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE1));
             GC_OnlineCreditAppController.dealerAccountWrapper A = GC_OnlineCreditAppController.locateDealerAccount('13238');
             GC_OnlineCreditAppController.dealerWrapper dealWrap = new GC_OnlineCreditAppController.dealerWrapper();
             Account testAccount1 = [Select Id from Account Limit 1];     
             
             dealWrap.dealer = testAccount;
             dealWrap.dealerAddress ='1233';
             dealWrap.dealerCity ='Pune'; 
             dealWrap.dealerState ='Maharashtra';
             dealWrap.dealerCountry ='US';
             dealWrap.dealerCountryCode ='344';
             dealWrap.dealerPostal='US';
             dealWrap.phone = '8092827676';
             dealWrap.distance = '2000';
             dealWrap.unit = '100';
             dealWrap.dealerSFDCAddress = 'TestAddress';
             
             System.assertNotEquals(null, A);
             
             Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE2));
             String dealerLocatorURL = GC_OnlineCreditAppController.getDealerLocatorLink();
             
            // System.assertNotEquals(null, dealerLocatorURL);
 
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplication(true);
             System.assert(response.oca.Id != null);
 
             //submit OCA and validate an opportunity is created
             response = GC_OnlineCreditAppController.submitApplication(response.oca, response.ocaOwners);
          //   System.assert(response.oca.Opportunity__c != null);
            // system.debug('In 274 response.oca.Opportunity__c'+ response.oca.Opportunity__c);
 
             // ensure the oppty got the dealer
              //if(response.oca.Opportunity__c != null){
                // system.debug('In 278');
             //	Opportunity opptyOCA = [SELECT Id, Dealer__c FROM Opportunity WHERE Id = :response.oca.Opportunity__c];
              //}
             //System.assertEquals(testDealerAccount.Id, opptyOCA.Dealer__c);
             Test.stopTest();
         }
     }
 
     static testMethod void testGetApplicationWithExistingOCA(){
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
 
         Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
             Account__c = TestAccount.Id,
             Business_Contact__c = testContact.Id,
             Status__c = 'Submitted',
             OwnerId = testUser.Id,
             Business_Type__c = 'Partnership'
         );
         insert existingOCA;
 
         System.runas(testUser){
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplication(true);
             System.assert(response.oca.Id != null);
             System.assert(response.ocaOwners.isEmpty());
            
             GC_OnlineCreditAppController.searchedItem wrapsearch = new  GC_OnlineCreditAppController.searchedItem();
             wrapsearch.name = 'name';
             wrapsearch.BillingCity = 'GB';
             wrapsearch.BillingState = 'USA';
             
             
         }
     }
 
     static testMethod void testGetApplicationWithPriorOCA(){
         Account testAccount = [Select Id from Account Limit 1];
         Contact testContact = [Select Id from Contact Limit 1];
         User testUser = [Select Id from User where ContactId =: testContact.Id];
         
         System.runas(testUser){
         Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                 Account__c = testAccount.Id,
                 Business_Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                 Status__c = GC_OnlineCreditAppController.OCA_STATUS_EXPIRED,
                    Business_Type__c = 'Partnership'
                
         );
         insert existingOCA;
 
         Online_Credit_Application_Owner__c existingOCAOwner = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = existingOCA.Id,
                 Contact__c = testContact.Id,
                 OwnerId = testUser.Id
         );
         insert existingOCAOwner;
 
         
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplication(false);
             System.assert(response.oca.Id == null);
            System.assert(!response.ocaOwners.isEmpty());
         }
     }
 
     static testMethod void testPicklistOptionGetMethods(){
         
 
         System.assert(GC_OnlineCreditAppController.getCountrySettings('CN') != null);
         System.assert(GC_OnlineCreditAppController.getCountryList().size() > 0);
         System.assert(GC_OnlineCreditAppController.getStateList().size() > 0);
         System.assert(GC_OnlineCreditAppController.getAccountIndustryList().size() > 0);
         System.assert(GC_OnlineCreditAppController.getBusinessTypesList().size() > 0);
     }
 //##################################################################################################//
     static  testMethod void testGetSaveApplicationWithNewOCA_BackwardsProgression(){
          try{
         Account testAccount = [Select Id,Name from Account Limit 1];
 
         Contact testContact = [Select Id,firstname,lastname,email from Contact   Limit 1];
         testContact.firstname='cont';
         testContact.lastname='test';
         testContact.email='test12345@test.com';
         update testContact;
         
           Contact testContact1 = [Select Id, FirstName, LastName, Email from Contact WHERE Firstname!=null AND  Lastname!=null AND Email!=null Limit 1];
         
         User testUser = [Select Id from User where ContactId =: testContact.Id];
         
 
        System.runas(testUser){
 
         
             Test.startTest();
             Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE2));
     
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplication(true);
             System.assert(response.oca.Id != null);
             response.oca.Status__c = 'Submitted';
                response.oca.Business_Type__c = 'Partnership';
            
            response.oca.Business_Contact__r = testContact1;
            response.oca.Are_you_oca_owner__c = true;
            response.oca.Business_Contact__r.Email = testContact1.Email;
            response.oca.Business_Contact__r.FirstName = testContact1.FirstName;
            response.oca.Business_Contact__r.LastName = testContact1.LastName;
             response = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response.oca), GC_OnlineCreditAppController.SECTION_BUSINESS_CONTACT_NAME, JSON.serialize(response.ocaOwners), JSON.serialize(response.ocaBankReferences),true,true);
 
             //update OCA and Save
              List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
             Contact owner1 = new Contact(
                     FirstName = 'Owner 1 first',
                     LastName = 'owner 1 last',
                     Email = 'Owner1@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner1, Related_Party_Type__c = 'Owner1' ));
 
             Contact owner2 = new Contact(
                     FirstName = 'Owner 2 first',
                     LastName = 'owner 2 last',
                     Email = 'Owner2@test.com'
                
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner2, Is_Primary__c=true , Related_Party_Type__c = 'Primary'));
 
             Contact owner3 = new Contact(
                     FirstName = 'Owner 3 first',
                     LastName = 'owner 3 last',
                     Email = 'Owner3@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner3, Related_Party_Type__c = 'Owner2' ));
 
             Contact owner4 = new Contact(
                     FirstName = 'Owner 4 first',
                     LastName = 'owner 4 last',
                     Email = 'Owner4@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner4, Related_Party_Type__c = 'Resource Provider' ));
 
             response = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response.oca), 'GC_OCA_Preliminary_Questions', JSON.serialize(ocaOwners), JSON.serialize(response.ocaBankReferences), true,true);
             Online_Credit_Application__c delOCA = new Online_Credit_Application__c(id=response.oca.id);
             delete delOCA;
             System.assertEquals(0, response.ocaOwners.size());
                         Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                 Account__c = testAccount.Id,
                 Business_Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                 // Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION,
                 Status__c = 'Submitted',
                 Are_you_oca_owner__c=true,
                   Business_Type__c = 'Partnership'
             );
             insert existingOCA;
       
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner4, Related_Party_Type__c = 'Resource Provider' ));
            //GC_OCA_DetailController.OCAInformationWrapper response1 = GC_OnlineCreditAppController.getApplication(true);
            GC_OCA_DetailController.OCAInformationWrapper response1 = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response.oca), GC_OnlineCreditAppController.SECTION_PRIMARY_NAME, JSON.serialize(ocaOwners), JSON.serialize(response.ocaBankReferences),true,true);
             Test.stopTest();
        }
          }
catch(exception e) {
      system.debug('Exception occured'+ e);
 }
     }
     
     
     
     
 //##################################################################################################//
     static  testMethod void testGetSaveApplicationWithNewOCA_BackwardsProgression_One(){
          try{
         Account testAccount = [Select Id,Name from Account Limit 1];
 
         Contact testContact = [Select Id,firstname,lastname,email from Contact   Limit 1];
         testContact.firstname='cont';
         testContact.lastname='test';
         testContact.email='test12345@test.com';
         update testContact;
         
         Contact testContact1 = [Select Id, FirstName, LastName, Email from Contact WHERE Firstname!=null AND  Lastname!=null AND Email!=null Limit 1];
         System.debug('LOG:' + testContact1.Id);
              System.debug('LOG:' + testContact1.Email);
              System.debug('LOG:' + testContact1.LastName);
              System.debug('LOG:' + testContact1.FirstName);
              
         User testUser = [Select Id from User where ContactId =: testContact.Id];
         
 
        System.runas(testUser){
 
         
             Test.startTest();
             Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE1));
     
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplication(true);
             System.assert(response.oca.Id != null);
             response.oca.Status__c = 'Submitted';
                response.oca.Business_Type__c = 'Partnership';
            response.oca.Business_Contact__r = testContact1;
            response.oca.Are_you_oca_owner__c = true;
            response.oca.Business_Contact__r.Email = testContact1.Email;
            response.oca.Business_Contact__r.FirstName = testContact1.FirstName;
            response.oca.Business_Contact__r.LastName = testContact1.LastName;
            
            System.debug('LOG:' + response.oca.Business_Contact__c);
           
            
            List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
             Contact owner1 = new Contact(
                     FirstName = 'Owner 1 first',
                     LastName = 'owner 1 last',
                     Email = 'Owner1@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner1, Related_Party_Type__c = 'Owner1' ));
 
             Contact owner2 = new Contact(
                     FirstName = 'Owner 2 first',
                     LastName = 'owner 2 last',
                     Email = 'Owner2@test.com'
                
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner2, Is_Primary__c=true , Related_Party_Type__c = 'Primary'));
 
             Contact owner3 = new Contact(
                     FirstName = 'Owner 3 first',
                     LastName = 'owner 3 last',
                     Email = 'Owner3@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner3, Related_Party_Type__c = 'Owner2' ));
 
             Contact owner4 = new Contact(
                     FirstName = 'Owner 4 first',
                     LastName = 'owner 4 last',
                     Email = 'Owner4@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner4, Related_Party_Type__c = 'Resource Provider' ));
 
            
            
       
             //ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = testContact, Related_Party_Type__c = 'Resource Provider' ));
            //GC_OCA_DetailController.OCAInformationWrapper response1 = GC_OnlineCreditAppController.getApplication(true);
            GC_OCA_DetailController.OCAInformationWrapper response1 = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response.oca), GC_OnlineCreditAppController.SECTION_PRIMARY_NAME, JSON.serialize(ocaOwners), JSON.serialize(response.ocaBankReferences),true,true);
             Test.stopTest();
        }
          }
catch(exception e) {
      system.debug('Exception occured'+ e);
 }
     }
 //########################################################################################//////////////
   /*  static  testMethod void testGetSaveApplicationWithNewOCA_BackwardsProgression1(){
          Account testAccount = [Select Id,Name from Account Limit 1];
      
 
         Contact testContact = [Select Id,firstname,lastname,email from Contact   Limit 1];
    User testUser = [Select Id from User where ContactId =: testContact.Id];
         testContact.firstname='cont';
         testContact.lastname='test';
         testContact.email='test12345@test.com';
         update testContact;
             List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
               Contact owner4 = new Contact(
                     FirstName = 'Owner 4 first',
                     LastName = 'owner 4 last',
                     Email = 'Owner4@test.com'
             );
             ocaOwners.add(new Online_Credit_Application_Owner__c(Contact__r = owner4, Related_Party_Type__c = 'Resource Provider' ));
 
                Test.startTest();
             Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE2));
 
             GC_OCA_DetailController.OCAInformationWrapper response1 = GC_OnlineCreditAppController.getApplication(true);
              Online_Credit_Application__c delOCA1 = new Online_Credit_Application__c(id=response1.oca.id);
             delete delOCA1;
             System.assertEquals(0, response1.ocaOwners.size());
              Online_Credit_Application__c existingOCA1 = new Online_Credit_Application__c(
                 Account__c = testAccount.Id,
                 Business_Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                 // Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION,
                 Status__c = 'Submitted',
                 Are_you_oca_owner__c=true,
                   Business_Type__c = 'Partnership'
             );
             insert existingOCA1;
              GC_OCA_DetailController.OCAInformationWrapper response2 = GC_OnlineCreditAppController.getApplication(true);
              response2 = GC_OnlineCreditAppController.saveApplication(JSON.serialize(response2.oca), GC_OnlineCreditAppController.SECTION_MODEL_NAME, JSON.serialize(ocaOwners), JSON.serialize(response2.ocaBankReferences),true,true);
 
             Test.stopTest();
         }*/
     
 
     static  testMethod void testConversionFunctions(){
         Test.startTest();
         System.assertEquals('BVI', GC_OnlineCreditAppController.convertBillingCountryForValidation('Virgin Islands, British'));
         System.assertEquals('UAE', GC_OnlineCreditAppController.convertBillingCountryForValidation('United Arab Emirates'));
         System.assertEquals('GB', GC_OnlineCreditAppController.convertBillingCountryForValidation('United Kingdom'));
         System.assertEquals('US', GC_OnlineCreditAppController.convertBillingCountryForValidation('United States'));
         System.assertEquals('USVI', GC_OnlineCreditAppController.convertBillingCountryForValidation('Virgin Islands, US'));
         System.assertEquals('JP', GC_OnlineCreditAppController.convertBillingCountryForValidation('Japan'));
         System.assertEquals('SVG', GC_OnlineCreditAppController.convertBillingCountryForValidation('Saint Vincent and the Grenadines'));
         System.assertEquals('CHRISTMAS ISLAND', GC_OnlineCreditAppController.convertBillingCountryForValidation('Christmas Island'));
         System.assertEquals('SOUTH GEORGIA AND THE SOUTH SANDWICH ISLANDS', GC_OnlineCreditAppController.convertBillingCountryForValidation('South Georgia and the South Sandwich Islands'));
         System.assertEquals('US MINOR OUTLYING ISLANDS', GC_OnlineCreditAppController.convertBillingCountryForValidation('US Minor Outlying Islands'));
         System.assertEquals('', GC_OnlineCreditAppController.convertBillingCountryForValidation(''));
         System.assertEquals(null, GC_OnlineCreditAppController.convertBillingCountryForValidation(null));
 
         System.assertEquals('BVI', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('BVI'));
         System.assertEquals('UAE', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('UAE'));
         System.assertEquals('GB', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('GB'));
         System.assertEquals('US', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('US'));
         System.assertEquals('USVI', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('USVI'));
         System.assertEquals('JP', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('JP'));
         System.assertEquals('SVG', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('SVG'));
         System.assertEquals('CHRISTMAS ISLAND', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('CHRISTMAS ISLAND'));
         System.assertEquals('SOUTH GEORGIA AND THE SOUTH SANDWICH ISLANDS', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('SOUTH GEORGIA AND THE SOUTH SANDWICH ISLANDS'));
         System.assertEquals('US MINOR OUTLYING ISLANDS', GC_OnlineCreditAppController.unconvertBillingCountryForValidation('US MINOR OUTLYING ISLANDS'));
         System.assertEquals('', GC_OnlineCreditAppController.unconvertBillingCountryForValidation(''));
         System.assertEquals(null, GC_OnlineCreditAppController.unconvertBillingCountryForValidation(null));
 
         System.assertEquals(null, GC_OnlineCreditAppController.toTitleCase(''));
         System.assertEquals(null, GC_OnlineCreditAppController.toTitleCase(null));
          GC_OnlineCreditAppController.toTitleCase('US');
         Test.stopTest();
     }
     
     static  testMethod void unitTestMethod1(){
         Account testAccount = [SELECT Id FROM Account LIMIT 1];
         
         Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
         
         // insert a new OCA and verify Account OCA status is set
         Online_Credit_Application__c oca = new Online_Credit_Application__c(
                 Account__c = testAccount.Id,
                 Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW,
                 Opportunity__c = opp.Id,
              Business_Type__c = 'Partnership',
         Are_you_oca_owner__c = true,
             OCA_Locale__c = 'es_MX'
         );
         insert oca;
         
         Contact testContact1 = [SELECT Id FROM Contact LIMIT 1];
         
         Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
         objOCAOwner.Online_Credit_Application__c = oca.Id;
         objOCAOwner.Contact__c = testContact1.Id;
         objOCAOwner.Last_Name__c = 'Test';
         objOCAOwner.Co_Signer_Type__c='Individual';
         objOCAOwner.Co_Applicant_Type__c ='Owner';
         objOCAOwner.Is_Primary__c = true;
         insert objOCAOwner;
         
         List<GC_Credit_App_Setting__mdt> lstGCASetting = [SELECT Id FROM GC_Credit_App_Setting__mdt LIMIT 1];
         GC_OnlineCreditAppController.getOCABusinessTypeSettings(false);
          User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact1.Id AND Portal_Country__c != null];
         
         System.runAs(testUser) {
         	GC_OnlineCreditAppController.resetUser();
         }
         
         GC_OnlineCreditAppController.getCoApplicantSetting(lstGCASetting[0].Id);
         
         GC_OnlineCreditAppController.getOCAModelSettings();
         
         GC_OnlineCreditAppController.getOCAPriceSettings();
         
         GC_OnlineCreditAppController.getModelSettings();
         
         Product2 objProd = [SELECT Id, Family FROM Product2 LIMIT 1];
         GC_OnlineCreditAppController.getOCAModelList(objProd.Family);
         
         GC_OnlineCreditAppController.getPrimaryApplicantSettings(lstGCASetting[0].Id);
        
         User testU = GC_Utility.currentUser ;
         GC_OnlineCreditAppController.getReviewSetting(lstGCASetting[0].Id, 'Sole Proprietor',true);
         
         List<TA_Country__c> lstTACountries = [SELECT Id FROM TA_Country__c WHERE Country_Code__c =: testUser.Portal_Country__c];
         lstTACountries[0].OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GOVERNMENT (PUBLIC SERVICES);INDUSTRIAL;LARGE CONTRACTOR;LOCAL CONTRACTOR;MARINE;MINING;OIL & GAS;PIPELINE;QUARRY and AGGREGATES;SURFACE TRANSPORTATION SERVICES;WASTE';
         update lstTACountries;
         
         System.runas(testUser){
             //GC_OnlineCreditAppController.getOCAIndustrycountry();
         }
         
         GC_OnlineCreditAppController.getOCAIndustry('US');
         
         Online_Credit_Application__c objOCA  = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];            
         GC_OnlineCreditAppController.getUpdatedOCAInfo(objOCA.Id, 'GC_OCA_Primary_Applicant');
        Online_Credit_Application__c objOCA2  = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
          objOCA2.Are_you_oca_owner__c = false;
             objOCA2.OCA_Locale__c = 'es_MX';
 
       //  GC_OnlineCreditAppController.getUpdatedOCAInfo(objOCA2.Id, 'GC_OCA_Primary_Applicant');
        
         GC_OnlineCreditAppController.queryOwnerList(objOCAOwner.Id, TRUE);
         
         GC_OnlineCreditAppController.getUpdatedOwnerList(oca, 'GC_OCA_Primary_Applicant');
         
         GC_OnlineCreditAppController.getApplicantList(oca, TRUE);
         
         GC_OnlineCreditAppController.getApplicantList(oca, FALSE);
         
         Online_Credit_Application_Owner__c owner = [SELECT Id,Co_Applicant_Type__c,First_Name__c,Last_Name__c,Middle_Name__c,Business_Email__c, Online_Credit_Application__c  FROM Online_Credit_Application_Owner__c LIMIT 1];
         
         GC_OnlineCreditAppController.upsertApplicant(owner, owner.Online_Credit_Application__c);
         
         GC_OnlineCreditAppController.getOwnersByOCAId_Minimal(oca.Id);
         
         GC_OnlineCreditAppController.getSalesforceInstanceUrl();  
         // dealerSearch now requires encrypted token (WARDISE_US_ENCRYPT_03/17/26)
         String dsPayload = JSON.serialize(new Map<String, String>{'SearchText' => 'Test', 'countryCode' => 'US'});
         String dsToken = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(dsPayload)));
         GC_OnlineCreditAppController.dealerSearch(dsToken);
         // Verify getsignedEncryption proxy
         String proxyToken = GC_OnlineCreditAppController.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf('testPayload')));
         System.assertNotEquals(null, proxyToken, 'getsignedEncryption should return encrypted token');
         GC_OnlineCreditAppController.userPortalCountry();
         // Confirm Applicant is available for delete
         List<Online_Credit_Application_Owner__c> lstOCAOwner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Id =: owner.Id];
         system.assert(lstOCAOwner.size() == 1);
         
         GC_OnlineCreditAppController.deleteApplicant(owner);
         // Confirm Applicant has been deleted successfully.
         lstOCAOwner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Id =: owner.Id];
         system.assert(lstOCAOwner.size() == 0);
     }
 
     static testMethod void testgetApplicationByID(){
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
 
         Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
             Account__c = TestAccount.Id,
             Status__c = 'Submitted',
             OwnerId = testUser.Id,
              Business_Type__c = 'Partnership'
         );
         insert existingOCA;
 
         System.runas(testUser){
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplicationByID(existingOCA.Id);
             System.assert(response.oca.Id != null);
             
         }
     }
 
     static testMethod void testgetRunningUser(){
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
 
         System.runas(testUser){
             GC_OCALandingController.userResponse response = GC_OnlineCreditAppController.getRunningUser();
             System.assert(response != null);            
         }
     }
     
     static testMethod void testGetDualDesignDetails() {
         User testUser = createTestUser(true);
         Account acc = [SELECT Id FROM Account where Name='test account' LIMIT 1];
		 Contact existingContact = [SELECT Id FROM Contact where Email='testuser@example.com' LIMIT 1];
         Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
             Account__c = acc.Id,
             Business_Contact__c = existingContact.Id,
             Status__c = 'Submitted',
             OwnerId = testUser.Id,
              Business_Type__c = 'Partnership'
         );
         insert existingOCA;
         try {
             Test.startTest();
             System.runas(testUser){
                 GC_OnlineCreditAppController.getDualDesignDetails();    
             }
             Test.stopTest();
         } catch(Exception ex) {}
     }
    
     static testMethod void testcreateNewCase(){
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
 
         Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
             Account__c = TestAccount.Id,
             Business_Contact__c = testContact.Id,
             Status__c = 'Submitted',
             OwnerId = testUser.Id,
              Business_Type__c = 'Partnership'
         );
         insert existingOCA;
 
         System.runas(testUser){
             GC_OnlineCreditAppController.createNewCase( JSON.serialize(existingOCA));
          
         }
     }
     
     static testMethod void testgetDLStateList(){
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
 
         System.runas(testUser){
             list<State_or_Territory__c> state= GC_OnlineCreditAppController.getDLStateList();
             System.assert(state != null);                   
         }
     }
 
     static testMethod void testgetOCAIndustrycountry(){
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
 
         System.runas(testUser){
             List <GC_OnlineCreditAppController.PicklistOption>  result= GC_OnlineCreditAppController.getOCAIndustrycountry();
             System.assert(result!= null);                   
         }
     }
 
     static testMethod void  testgetOCAOwnerRecordTypeId(){
          Account testAccount = [Select Id from Account Limit 1];  
       
         Contact testContact = [Select Id from Contact Limit 1];
            User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
        
         Product2 testProd = [Select Id from Product2 Limit 1];
           Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
             Account__c = TestAccount.Id,
             Business_Contact__c = testContact.Id,
             Status__c = 'Submitted',
             OwnerId = testUser.Id,
             Product__c = testProd.id
             
         );
         
           Pricebook2 testPriceBook = [Select Id from Pricebook2 Limit 1];
          Opportunity testOpp = [Select Id ,PriceBook2Id,CurrencyIsoCode from Opportunity Limit 1];
         
         /*PricebookEntry pb = new PricebookEntry();
         pb.PriceBook2Id= testOpp.PriceBook2Id;
         pb.Product2Id = existingOCA.Product__c;
         pb.CurrencyIsoCode = testOpp.CurrencyIsoCode;
         pb.UnitPrice = 263;
         insert pb;
         PricebookEntry testpb = [Select Id from PricebookEntry Limit 1];*/
     //   User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
        System.runas(testUser){
            Id theId = GC_OnlineCreditAppController.getOCAOwnerRecordTypeId('Owner');
            System.assert(theId != null);
        }    
    }
 
 
     
     static testMethod void testuserPortalCountry(){
         User testUser = [Select Id,MCF_Home__c from User LIMIT 1];
         Test.startTest();
             GC_OnlineCreditAppController.userPortalCountry();
  Test.stopTest();
         
     }
 
     static testMethod void testConstants(){
 
         system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION , 'Primary Application');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS , 'Waiting on Co-Applicants');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED , 'Submitted');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW , 'In Review');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_APPROVED , 'Approved');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_APPROVED_CONDITIONS , 'Approved with Conditions');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_DECLINED , 'Declined');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_EXPIRED , 'Expired');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_CANCELLED , 'Cancelled');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_ABANDONED , 'AbANDoned');
 system.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_DELETE , 'To be Deleted');
 system.assertEquals(GC_OnlineCreditAppController.OCA_OBJECT_NAME , 'Online_Credit_Application__c');
 system.assertEquals(GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_CATCARD , 'Cat Card Record Type');
 system.assertEquals(GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_RETAIL , 'OCA Retail Record Type');
 system.assertnotEquals(GC_OnlineCreditAppController.DEALER_VIEW_OCA_STATUSES , null);
 system.assertEquals(GC_OnlineCreditAppController.US_Cat_Card_Queue , 'US Cat Card');
 system.assertnotEquals(GC_OnlineCreditAppController.ACTIVE_OCA_STATUS_VALUES,null);
 system.assertnotEquals(GC_OnlineCreditAppController.INACTIVE_OCA_STATUS_VALUES , null);
 system.assertnotEquals(GC_OnlineCreditAppController.HIDDEN_OCA_STATUS_VALUES , null);
 system.assertEquals(GC_OnlineCreditAppController.DEFAULT_OPPORTUNITY_STAGENAME , 'Online Credit Application');
 system.assertEquals(GC_OnlineCreditAppController.DEFAULT_OPPORTUNITY_FORECAST , 'Omitted');
 system.assertEquals(GC_OnlineCreditAppController.DEFAULT_OPPORTUNITY_LEADSOURCE , 'Online Credit App');
 system.assertEquals(GC_OnlineCreditAppController.SECTION_BUSINESS_CONTACT_NAME , 'GC_OCA_Business_Contact');
 system.assertEquals(GC_OnlineCreditAppController.SECTION_OWNERSHIP_NAME , 'GC_OCA_Ownership');
 system.assertEquals(GC_OnlineCreditAppController.SECTION_REFERENCES_NAME , 'GC_OCA_References');
 system.assertEquals(GC_OnlineCreditAppController.SECTION_PRIMARY_NAME , 'GC_OCA_Primary_Applicant');   
 system.assertEquals(GC_OnlineCreditAppController.SECTION_COAPP_NAME , 'GC_OCA_CoApplicants');
 system.assertEquals(GC_OnlineCreditAppController.SECTION_MODEL_NAME , 'GC_OCA_Model');
 system.assertEquals(GC_OnlineCreditAppController.APPROVED , 'Approved');
 system.assertEquals(GC_OnlineCreditAppController.DECLINED , 'Declined');
 system.assertEquals(GC_OnlineCreditAppController.newOwner , 'Owner1');
 system.assertEquals(GC_OnlineCreditAppController.realPropreitator , 'Real Propreitator');
 system.assertEquals(GC_OnlineCreditAppController.resourceProvider , 'Resource Provider');
 system.assertEquals(GC_OnlineCreditAppController.Owner2 , 'Owner2');
 system.assertEquals(GC_OnlineCreditAppController.Owner3 , 'Owner3');
 system.assertEquals(GC_OnlineCreditAppController.Owner4 , 'Owner4');
 
 
 
 
         
     }
     static testMethod void testConditionalApprovalDatabaseUpdate(){
            GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_DPENV',long_value__c='123');
         GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_URL',long_value__c='123');
         GP_Properties__c pro3 = new GP_Properties__c(name = 'Bypass_Call_History_Check', Checkbox_value__c = true);
         insert new GP_Properties__c[]{pro,pro2,pro3};
         Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
         
   //     Contact testAccountContact = [Select Id From Contact where AccountId =: testAccount.id];
             Test.startTest();
             
               Online_Credit_Application__c oca = new Online_Credit_Application__c(
                 Account__c = testAccount.Id,
                 Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW,
                Business_Type__c = 'Partnership'
         );
         insert oca;
             //response.oca.Dealer_Name__c=testDealerAccount.id;

            
                GC_OnlineCreditAppController.callOutResponse();
         Test.stopTest();
     }
     
     static testMethod void test_EIDSecondCallout (){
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
            FederationIdentifier = 'ttest1234532322@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        insert testUser;

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__c = testContact.AccountId;
         oca.Business_Contact__c = testUser.ContactId;
         oca.status__c = 'Submitted';
        update oca;
      string questionAnswerList = '{"interactiveQueryId":"1","questions":[{"answerChoice":[{"answerId":"1","answerText":"FORD MOTOR CREDIT","correctAnswer":"false"},{"answerId":"2","answerText":"LAND ROVER FIN SERV","correctAnswer":"false","selectedOption":true},{"answerId":"3","answerText":"ROYAL BANK","correctAnswer":"false"},{"answerId":"4","answerText":"VOLVO FINANCE","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"true"}],"questionId":"1","questionText":"Your credit file indicates you may have an auto loan/lease which was opened approximately April 2022. Please choose the credit provider for this account from the following options.","answerSelected":"2"},{"answerChoice":[{"answerId":"1","answerText":"IMPERIAL OIL ","correctAnswer":"false"},{"answerId":"2","answerText":"MOHAWK OIL","correctAnswer":"false","selectedOption":true},{"answerId":"3","answerText":"SUNCOR ENERGY INC.","correctAnswer":"true"},{"answerId":"4","answerText":"WILSON FUEL COMPANY","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"false"}],"questionId":"2","questionText":"Your credit file indicates you may have a gas card or account which was opened approximately January 2017. Please choose the credit provider for this account from the following options.","answerSelected":"2"},{"answerChoice":[{"answerId":"1","answerText":"AMICUS BANK","correctAnswer":"false","selectedOption":true},{"answerId":"2","answerText":"MBNA BANK","correctAnswer":"false"},{"answerId":"3","answerText":"PC FINANCIAL ","correctAnswer":"false"},{"answerId":"4","answerText":"THE TORONTO-DOMINION BANK","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"true"}],"questionId":"3","questionText":"Your credit file indicates you may have a line of credit which was opened approximately July 2019. Please choose the credit provider for this account from the following options.","answerSelected":"1"},{"answerChoice":[{"answerId":"1","answerText":"AMEX BANK","correctAnswer":"false"},{"answerId":"2","answerText":"BANK OF TOKYO","correctAnswer":"false","selectedOption":true},{"answerId":"3","answerText":"CHASE SEARS","correctAnswer":"false"},{"answerId":"4","answerText":"LAURENTIAN BANK","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"true"}],"questionId":"4","questionText":"Your credit file indicates you may have a credit / store card which was opened approximately July 2020. Please choose the credit provider for this account from the following options.","answerSelected":"2"}],"status":{"message":"SUCCESS","statusCode":"200","subStatusCode":"200"},"transactionId":"OCA-000033600","transactionKey":"0000000006628000000100199"}';
      Test.startTest();
           System.runAs(testUser) {
      GC_OnlineCreditAppController.EIDSecondCallout(oca.Id,questionAnswerList);
           }
      Test.stopTest();
     }
     
     static testMethod void test_getApplicationConfirmation(){
          Account testAccount = [Select Id from Account Limit 1];     
 
         Contact testContact = [Select Id from Contact Limit 1];
         
         User testUser = [Select Id,MCF_Home__c from User where ContactId =: testContact.Id];
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          System.runas(testUser){
             GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplicationConfirmation();
             //System.assert(response.oca.Id == null);
             //System.assert(response.ocaOwners.isEmpty());
          }
     }
     
     static testMethod void test_getApplicationConfirmationForPaperApp(){
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
            Test.startTest();
         GC_OCA_DetailController.OCAInformationWrapper response = GC_OnlineCreditAppController.getApplicationConfirmationForPaperApp(oca.id);
            Test.stopTest();
     }
     
     static testMethod void test_EIDCallout(){
           Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        con.AccountId = acc.Id;
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532323@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        
        insert testUser;

        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        ocaData.Account__c = con.AccountId;
         ocaData.Business_Contact__c = testUser.ContactId;
         ocaData.status__c = 'Submitted';
        update ocaData;
         
         List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
         owners.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));
         //owners.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));       
         // String ocaRec = String.valueOf(ocaData);
         // String ocaOwner = String.valueOf(owners);
         String ocaRecord = json.serialize(ocaData);
         String ocaOwners = json.serialize(Owners);
         Test.startTest();
            System.runAs(testUser) {
         GC_OCA_CA_EIDFirstCallout_RespWrap RespWrap = GC_OnlineCreditAppController.EIDCallout(ocaRecord,ocaOwners);
            }
          Test.stopTest();
 
     }
     
     // Added for to cover new mwthod UpdateOCAFromFlow 
      static testMethod void test_UpdateOCAFromFlow(){
          Test.startTest();
          Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            insert new GP_Properties__c(name = 'Bypass_Call_History_Check', Checkbox_value__c = true);
           Account testAccount = [Select Id from Account Limit 1];     
           Contact testContact = [Select Id from Contact Limit 1];
           User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
          
           Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = ocaData.Id,
                 Contact__c = testContact.Id,
                 OwnerId = testUser.Id
         );
         insert ocaOwner;
         ocaOwner.Signed__c = True;
         update ocaOwner;
         Online_Credit_Application__c ocafromflow= GC_OnlineCreditAppController.UpdateOCAFromFlow(ocaData.Id);
         Test.stopTest();
      }
     
     static testMethod void test_GetLabelTranslation() {
     List<String> sfdclabels = new List<String>{'Label1', 'Label2'};
     String locale = 'fr_CA';
     Test.startTest();
     GC_OnlineCreditAppController.getLabelTranslation(sfdclabels,locale);
     Test.stopTest();
 }
 static testMethod void test_additionalOwnerData(){
         
     Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
     Account testAccount = [Select Id from Account Limit 1];     
     Contact testContact = [Select Id from Contact Limit 1];
     User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
   Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = ocaData.Id,
                 Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                  Related_Party_Type__c = 'Resource Provider'
         );
         insert ocaOwner;
     Map<String, Object> fieldsMap = new Map<String, Object>();
     
     Map<String, Object> ownerData = new Map<String, Object>();
     ownerData.put('ownerFirstName', 'ankita');
     ownerData.put('ownerLastName', 'padole');
     // Add other owner fields as needed
     
     Map<String, Object> realProprietorData = new Map<String, Object>();
     realProprietorData.put('realFirstName', 'testicon');
     realProprietorData.put('realLastName', 'con');
   // realProprietorData.put('realLastName', 'con'); 
     
     // Add other realProprietor fields as needed
     
     Map<String, Object> resourcesProviderData = new Map<String, Object>();
     resourcesProviderData.put('resourcesFirstName', 'eee');
     resourcesProviderData.put('resourcesLastName', 'dddd');
     // Add other resourcesProvider fields as needed
     
     fieldsMap.put('owner', ownerData);
     fieldsMap.put('realPropreitator', realProprietorData);
     fieldsMap.put('resourcesProvider', resourcesProviderData);
     
     String fieldsJson = JSON.serialize(fieldsMap);
     Test.startTest();
     GC_OnlineCreditAppController.additionalOwnerData(ocaData.Id,fieldsJson);
   GC_OnlineCreditAppController.additionalOwnerCreation(ocaData.Id,fieldsJson);
     Test.stopTest();
    }
 static testMethod void test_getAdditionalOwner(){
         
     Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
     Account testAccount = [Select Id from Account Limit 1];     
     Contact testContact = [Select Id from Contact Limit 1];
     User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
   Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = ocaData.Id,
                 Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                  Related_Party_Type__c = 'Owner1'
         );
         insert ocaOwner;
      Test.startTest();
     GC_OnlineCreditAppController.getAdditionalOwners(ocaData.Id);
     Test.stopTest();
    }
    static testMethod void test_getAdditionalOwnerRealProperiator(){
         
     Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
     Account testAccount = [Select Id from Account Limit 1];     
     Contact testContact = [Select Id from Contact Limit 1];
     User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
   Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = ocaData.Id,
                 Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                  Related_Party_Type__c = 'Real Propreitator'
         );
         insert ocaOwner;
    Online_Credit_Application_Owner__c ocaOwner2 = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = ocaData.Id,
                 Contact__c = testContact.Id,
                 OwnerId = testUser.Id,
                  Related_Party_Type__c = 'Resource Provider'
         );
         insert ocaOwner2;
      Test.startTest();
     GC_OnlineCreditAppController.getAdditionalOwners(ocaData.Id);
   //  GC_OnlineCreditAppController.getAdditionalOwners(ocaData.Id);
 
     Test.stopTest();
      
    }
     
     static testMethod void testcreateOwner(){
     Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
      Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                 Online_Credit_Application__c = ocaData.Id,
                  Related_Party_Type__c = 'Owner1',
                 Is_Primary__c = false
         );
         insert ocaOwner;
     Test.startTest();
      GC_OnlineCreditAppController.createOwner(ocaData.Id,'GC_OCA_Primary',true);
      Test.stopTest();
     }
     static testMethod void testgetCountrySettingvalue(){
     Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
     Test.startTest();
     TA_Country__c  county =  GC_OnlineCreditAppController.getCountrySettingvalue();
     
     }
 
     @isTest
     static void testAdditionalOwnerResourcesProviderInsertion() {
         Account testAccount = [Select Id from Account Limit 1];  
         Contact testContact = [Select Id from Contact Limit 1];
         User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
         Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
         testOcaData.Account__c = testAccount.Id;
         testOcaData.Business_Contact__c = testContact.Id;
         update testOcaData;
 
         Map<String, Object> testResourcesProviderMap = new Map<String, Object>();
         testResourcesProviderMap.put('resourceProviderVerbiage', 'Yes');
         testResourcesProviderMap.put('resourcesFirstName', 'John');
         testResourcesProviderMap.put('resourcesLastName', 'Doe');
         // Add other required fields to testResourcesProviderMap
 
         List<Online_Credit_Application_Owner__c> testOcaOwnerList = new List<Online_Credit_Application_Owner__c>();
         // testOcaOwnerList.Online_Credit_Application__c = testOcaData.Id;
         // update testOcaOwnerList;                 
         Test.startTest();
         GC_OnlineCreditAppController.additionalOwnerResourcesProviderInsertion(testResourcesProviderMap, testOcaOwnerList, testOcaData);
         Online_Credit_Application_Owner__c testOwner = new Online_Credit_Application_Owner__c(Online_Credit_Application__c = testOcaData.Id,OwnerId = testUser.Id, Related_Party_Type__c = 'Resource Provider');
         testOcaOwnerList.add(testOwner);
         insert testOcaOwnerList;
         testContact.Second_Last_Name__c = 'TestContact';
         update testContact;
         Test.stopTest();
 
         List<Contact> createdContacts = [SELECT Id FROM Contact WHERE Id =: testContact.Id LIMIT 1];
         System.assertNotEquals(0, createdContacts.size(), 'Contact should be created or updated');
 
         List<Online_Credit_Application_Owner__c> createdOwners = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :testOcaData.Id LIMIT 1];
         System.assertNotEquals(0, createdOwners.size(), 'Owner record should be created or updated');
     }
   @isTest
     static void testAdditionalMultipleOwnerSecInsertion() {
         Account testAccount = [Select Id from Account Limit 1];  
         Contact testContact = [Select Id from Contact Limit 1];
         User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
         Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
         testOcaData.Account__c = testAccount.Id;
         testOcaData.Business_Contact__c = testContact.Id;
         update testOcaData;
        
         Map<String, Object> ownersecMap = new Map<String, Object>();
        ownersecMap.put('1', new Map<String, Object>{
             'ownerSecondLastName' => 'Smith',
             'ownerRFC' => 'ABC123',
             'owenerPercentage' => '50%',
             'owenerPoliticalyExpose' => false,
               'ownerLastName' => 'smith'
         });
          ownersecMap.put('2', new Map<String, Object>{
             'ownerSecondLastName' => 'Smith2',
             'ownerRFC' => 'ABC1232',
             'owenerPercentage' => '50%',
             'owenerPoliticalyExpose' => false,
              'ownerLastName' => 'smith'
         });
         // Add other required fields to testResourcesProviderMap
               List<Online_Credit_Application_Owner__c> testOcaOwnerList = new List<Online_Credit_Application_Owner__c>();
            Online_Credit_Application_Owner__c testOwner = new Online_Credit_Application_Owner__c(Online_Credit_Application__c = testOcaData.Id,OwnerId = testUser.Id, Related_Party_Type__c = 'Owner3');
         testOcaOwnerList.add(testOwner);
         insert testOcaOwnerList;
         String relatedPartyType = 'Owner' + 2;             
         Test.startTest();
         GC_OnlineCreditAppController.additionalMultipleOwnerSecInsertion(ownersecMap, testOcaOwnerList, testOcaData);
       
         testContact.Second_Last_Name__c = 'TestContact';
         update testContact;
         Test.stopTest();
 
         List<Contact> createdContacts = [SELECT Id FROM Contact WHERE Id =: testContact.Id LIMIT 1];
         System.assertNotEquals(0, createdContacts.size(), 'Contact should be created or updated');
 
         List<Online_Credit_Application_Owner__c> createdOwners = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :testOcaData.Id LIMIT 1];
         System.assertNotEquals(0, createdOwners.size(), 'Owner record should be created or updated');
     }
  
     @isTest
     static void testCreateOrUpdateContact() {
         // Create test Account
         Account testAccount = new Account(Name = 'Test Account');
         insert testAccount;
 
         Map<String, Object> ownerSecFields = new Map<String, Object>{
             'ownerFirstName' => 'John',
             'ownerLastName' => 'Doe'
              
         };
 
         Contact existingContact = new Contact(
             FirstName = 'ExistingFirstName',
             LastName = 'ExistingLastName',
             AccountId = testAccount.Id
         );
         insert existingContact;
         Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
 
         Test.startTest();
         Id updatedContactId = GC_OnlineCreditAppController.createOrUpdateContact(ownerSecFields,testOcaData, existingContact.Id, testAccount.Id);
         Test.stopTest();
         System.assertEquals(existingContact.Id, updatedContactId, 'Contact should be updated');
     }
         @isTest
         static void testDeleteOwnerRecord() {
             // Create test data
             Account testAccount = new Account(Name = 'Test Account');
             insert testAccount;
             Contact testContact = [Select Id from Contact Limit 1];
              User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
             Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
             Online_Credit_Application_Owner__c ownerRecord1 = new Online_Credit_Application_Owner__c(
                 Related_Party_Type__c = 'Owner1',
                 Online_Credit_Application__c = testOcaData.Id,
                OwnerId = testUser.Id
             );
       
             Online_Credit_Application_Owner__c ownerRecord2 = new Online_Credit_Application_Owner__c(
                 Related_Party_Type__c = 'Owner2',
                 Online_Credit_Application__c = testOcaData.Id,
                 OwnerId = testUser.Id
             );
        List<Online_Credit_Application_Owner__c> ownerlist = new List<Online_Credit_Application_Owner__c>();
       ownerlist.add(ownerRecord1);
        ownerlist.add(ownerRecord2);     
        insert ownerlist;
    List<Online_Credit_Application_Owner__c> ownerRecords = [Select Id From Online_Credit_Application_Owner__c
                                         where Online_Credit_Application__c =:testOcaData.Id ];
             // Call the method to be tested
             Test.startTest();
            
           
              System.debug('ownerRecords 1059:' + ownerRecords);
             System.assertEquals(2, ownerRecords.size(), 'List of owners should not be empty.');
             //GC_OnlineCreditAppController.getOwnersByOCAId(testOcaData.Id);
              GC_OnlineCreditAppController.deleteOwnerRecord('Owner1', '1', testOcaData.Id);
     
              Test.stopTest();
         }
 /////#############################################################///////////////////
       @isTest
         static void testgetOcaDataWithRelations()
         {
                 // Create a test account
               Account testAccount = [Select id from Account Limit 1];
               Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
               insert testContact;    
               Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
             User testUser = new User(
             ProfileId = p.Id,
             FirstName = 'Test',
             LastName = 'User',
             Email = 'testuser@example.com',
             FederationIdentifier = 'ttest1234532324@test.com',
             Alias = 'tuser',
             CommunityNickname = 'testuser123',
             TimeZoneSidKey = 'GMT',
             LocaleSidKey = 'en_US',
             EmailEncodingKey = 'UTF-8',
             LanguageLocaleKey = 'en_US',
             ContactId = testContact.Id,
            Username = System.now().millisecond() + 'test12345@test.com'
         );
         insert testUser;
                 Online_Credit_Application__c testOcaRecord = new Online_Credit_Application__c();
                 testOcaRecord.Account__c = testAccount.Id;
                 testOcaRecord.Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED;
                 testOcaRecord.ownerId = testUser.Id;
                 insert testOcaRecord;
         
                 // Call the method to be tested
                 List<String> accIdSet = new List<String>{testAccount.Id};
                 Test.startTest();
                 List<Online_Credit_Application__c> result = GC_OnlineCreditAppController.getOcaDataWithRelations(testUser, accIdSet);
                 Test.stopTest();
                 // Assert that the result is not null and contains the expected record
                // System.assertNotEquals(null, result);
                // System.assertEquals(1, result.size());
                // System.assertEquals(testOcaRecord.Id, result[0].Id);
             }
 //#########################################################//
           @isTest
         static void testgetOwnerlistForMx()
         {
          Account testAccount = [Select id from Account Limit 1];
         Contact existingContact = new Contact(
             FirstName = 'ExistingFirstName',
             LastName = 'ExistingLastName',
             AccountId = testAccount.Id
         );
         insert existingContact;    
          List<Contact> contList = [Select Id From Contact Where Id =: existingContact.Id ];
                Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
                     Online_Credit_Application_Owner__c ownerRecord1 = new Online_Credit_Application_Owner__c(
                Is_Primary__c = true,
                 Online_Credit_Application__c = testOcaData.Id
             );
     
             Online_Credit_Application_Owner__c ownerRecord2 = new Online_Credit_Application_Owner__c(
                 Related_Party_Type__c = 'Primary',
                 Is_Primary__c = false,
                 Online_Credit_Application__c = testOcaData.Id
             );
     
             insert new List<Online_Credit_Application_Owner__c>{ ownerRecord1, ownerRecord2 };
           
            Test.startTest();
         String ownerRecord2String = JSON.serialize(ownerRecord2);
         List<Online_Credit_Application_Owner__c> ownerListForUpsert = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Owner__c> primaryOwnerToUpdate = new List<Online_Credit_Application_Owner__c>();
           Online_Credit_Application_Owner__c ownerRecord = new Online_Credit_Application_Owner__c(
         Related_Party_Type__c = 'Primary',
            Online_Credit_Application__c = testOcaData.Id
         );
          insert ownerRecord;
 
          // Update an existing owner record
         ownerRecord.Related_Party_Type__c = 'Secondary'; // Assuming 'Secondary' is a different value than 'Primary'
         update ownerRecord;
           
             // Add the records to the lists for upsert and update
          ownerListForUpsert.add(ownerRecord);
              primaryOwnerToUpdate.add(ownerRecord);
                 List<Online_Credit_Application_Owner__c> result = GC_OnlineCreditAppController.getOwnerlistForMx(testOcaData);
            
                // GC_OnlineCreditAppController.updateOwnerForMx(testOcaData.Id,ownerRecord2String,true,contList);
              Test.stopTest();
         }
     //###############################################//
    @isTest
     static void testupdateOwnerForMx(){
         Account testAccount = [Select id from Account Limit 1];
         Contact existingContact = new Contact(
             FirstName = 'ExistingFirstName',
             LastName = 'ExistingLastName',
             Second_Last_Name__c = 'ExistingSecondName',
             MobilePhone = '8092837873',
             AccountId = testAccount.Id
         );
         insert existingContact;    
          List<Contact> contList = [Select Id,FirstName,LastName,Middle_Name__c,Second_Last_Name__c From Contact Where Id =: existingContact.Id ];
                Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
                   testOcaData.Business_Contact__c =contList[0].Id ;
                //  testOcaData.Business_Contact__r.LastName = 'john';
                //  testOcaData.Business_Contact__r.Middle_Name__c = 'smith';
                  update testOcaData;
                
         //     Online_Credit_Application_Owner__c ownerRecord1 = [Select Id From Online_Credit_Application_Owner__c where Online_Credit_Application__c=:testOcaData.Id];
              Online_Credit_Application_Owner__c ownerRecord1 = new Online_Credit_Application_Owner__c(
                Is_Primary__c = true,
                Related_Party_Type__c = 'Owner1',
                 Online_Credit_Application__c = testOcaData.Id
             );
             
             Online_Credit_Application_Owner__c ownerRecord2 = new Online_Credit_Application_Owner__c(
                 Related_Party_Type__c = 'Primary',
                 Is_Primary__c = false,
                 Online_Credit_Application__c = testOcaData.Id
             );
 
               Online_Credit_Application__c testOcaData1 = GC_OCA_TestDataGenerator.getOCARecord();
              Online_Credit_Application_Owner__c ownerRecord3 = new Online_Credit_Application_Owner__c(
                Is_Primary__c = false,
                Related_Party_Type__c = '',
                  Online_Credit_Application__c = testOcaData1.Id
               //  Online_Credit_Application__c = testOcaData.Id
             );
              List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>();
              ownerList.add(ownerRecord1);
              ownerList.add(ownerRecord2);
            insert ownerList;
             List<Online_Credit_Application_Owner__c> ownerList1 = new List<Online_Credit_Application_Owner__c>();
                 ownerList.add(ownerRecord3);
               insert ownerList1;
              List<Online_Credit_Application_Owner__c> ownerRecordList1 = [Select Id From Online_Credit_Application_Owner__c where Online_Credit_Application__c=:testOcaData1.Id]; 
                List<Online_Credit_Application_Owner__c> ownerRecordList = [Select Id From Online_Credit_Application_Owner__c where Online_Credit_Application__c=:testOcaData.Id];
                 Online_Credit_Application_Owner__c[] ownerArray = ownerRecordList;
                     Online_Credit_Application_Owner__c[] ownerArray1 = ownerRecordList1;
         //   Online_Credit_Application_Owner__c[] ownerArray = ownerList.toArray(new Online_Credit_Application_Owner__c[0]);
             Test.startTest();
             String ownerRecord2String = JSON.serialize(ownerArray);
              String ownerRecord2String1 = JSON.serialize(ownerArray1);
              GC_OnlineCreditAppController.updateOwnerForMx(testOcaData.Id,ownerRecord2String,false,contList,'next');
               GC_OnlineCreditAppController.updateOwnerForMx(testOcaData.Id,ownerRecord2String,true,contList,'next');
           //    GC_OnlineCreditAppController.updateOwnerForMx(testOcaData.Id,ownerRecord2String1,false,contList,'next');
     
           Test.stopTest();
     }
 //////////########################################/////////////////
 
   @isTest
     static void testupdateOwnerForMxSecond(){
         Account testAccount = [Select id from Account Limit 1];
         Contact existingContact = new Contact(
             FirstName = 'ExistingFirstName',
             LastName = 'ExistingLastName',
             AccountId = testAccount.Id,
             Second_Last_Name__c = 'den'
         );
         insert existingContact;    
          List<Contact> contList = [Select Id,FirstName,LastName,Middle_Name__c,Second_Last_Name__c From Contact Where Id =: existingContact.Id ];
                Online_Credit_Application__c testOcaData = GC_OCA_TestDataGenerator.getOCARecord();
                   testOcaData.Business_Contact__c =contList[0].Id ;
                //  testOcaData.Business_Contact__r.LastName = 'john';
                //  testOcaData.Business_Contact__r.Middle_Name__c = 'smith';
                  update testOcaData;
                
         //     Online_Credit_Application_Owner__c ownerRecord1 = [Select Id From Online_Credit_Application_Owner__c where Online_Credit_Application__c=:testOcaData.Id];
              Online_Credit_Application_Owner__c ownerRecord1 = new Online_Credit_Application_Owner__c(
                Is_Primary__c = true,
                Related_Party_Type__c = '',
                 Online_Credit_Application__c = testOcaData.Id
             );
            List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>();
              ownerList.add(ownerRecord1);           
           insert ownerList;
         Online_Credit_Application_Owner__c[] ownerArray = ownerList;
          String ownerRecord2String = JSON.serialize(ownerArray);
        GC_OnlineCreditAppController.updateOwnerForMx(testOcaData.Id,ownerRecord2String,false,contList,'next');
       GC_OnlineCreditAppController.updateOwnerForMx(testOcaData.Id,ownerRecord2String,true,contList,'next');
 
     }
  //###############################################################################//           
 @isTest
        static  void testEncryptString() {
         // Set up test data
         Online_Credit_Application_Owner__c testOwner = new Online_Credit_Application_Owner__c(
             Business_Email__c = 'test@example.com'
             // Add other required fields
         );
         
         // Insert the test record
         insert testOwner;
 
         // Call the encryptString method
         String encryptedString = GC_OnlineCreditAppController.encryptString(testOwner);
 
         // Assert that the encryptedString is not null
         System.assertNotEquals(null, encryptedString);
     }
     
     
     
     
     private static User createTestUser(Boolean withAccount) {
        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
         testAccount.source__c = 'US';
         testAccount.Account_Country__c = 'US';
         insert testAccount;
        
        Contact contact = new Contact(FirstName = 'Test', LastName = 'User', Email = 'testuser@example.com');
        if (withAccount) contact.AccountId = testAccount.Id;
        insert contact;

        
        
 		Profile p = [SELECT Id FROM Profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
             User testUser = new User(
             ProfileId = p.Id,
             FirstName = 'Test',
             LastName = 'User',
             Email = 'testuser@example.com',
             FederationIdentifier = 'ttest1234532326@test.com',
             Alias = 'tuser',
             CommunityNickname = 'testuser123',
             TimeZoneSidKey = 'GMT',
             LocaleSidKey = 'en_US',
             EmailEncodingKey = 'UTF-8',
             LanguageLocaleKey = 'en_US',
             ContactId = contact.Id,
             Contact = contact,
            Username = System.now().millisecond() + 'test12345@test.com'
         );
         insert testUser;        
         return testUser;
    }

    private static void setupCountrySetting(Boolean enableDualDesign) {
        TA_Country__c countrySetting = new TA_Country__c();
           countrySetting.Name='CA';
           countrySetting.Country_Code__c='CA';
           countrySetting.Geo_Region__c='Canada';
        insert countrySetting;
    }

    @isTest
    static void test_getApplications_catcard() {
        
        User u = createTestUser(true);
        Account acc = [SELECT Id FROM Account where Name='test account' LIMIT 1];
		Contact existingContact = [SELECT Id FROM Contact where Email='testuser@example.com' LIMIT 1];
		Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                Account__c = acc.Id,
                Business_Contact__c = existingContact.Id,
                OwnerId = u.Id,
                Status__c = 'Submitted',
                Are_you_oca_owner__c = false,
               OCA_Locale__c = 'es_MX',
             Business_Type__c = 'Partnership');
        insert existingOCA;
        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
         objOCAOwner.Online_Credit_Application__c = existingOCA.Id;
         objOCAOwner.Contact__c = existingContact.Id;
         objOCAOwner.Last_Name__c = 'Test';
         objOCAOwner.Co_Signer_Type__c='Individual';
         objOCAOwner.Co_Applicant_Type__c ='Owner';
         objOCAOwner.Is_Primary__c = true;
         insert objOCAOwner;
        
        
        TA_Country__c  county =  GC_OnlineCreditAppController.getCountrySettingvalue();
     	TA_Country__Share shareRecord = new TA_Country__Share();
     	shareRecord.ParentId = county.Id;
		shareRecord.UserOrGroupId = u.Id;
		shareRecord.AccessLevel = 'Edit';
		shareRecord.RowCause = Schema.TA_Country__Share.RowCause.Manual; // Required

		insert shareRecord;
        
        System.debug('LOG:: ' + county);
        
        System.runAs(u) {			
            Test.startTest();
            GC_OCA_DetailController.OCAInformationWrapper result = GC_OnlineCreditAppController.getApplications('catcard');
            Test.stopTest();
            System.assertNotEquals(null, result);
        }
    }

    @isTest
    static void test_getApplications_dual_withCountrySettingEnabled() {
        setupCountrySetting(true); // enable dual

        User u = createTestUser(true);
        Account acc = [SELECT Id FROM Account where Name='test account' LIMIT 1];
		Contact existingContact = [SELECT Id FROM Contact where Email='testuser@example.com' LIMIT 1];
		Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                Account__c = acc.Id,
                Business_Contact__c = existingContact.Id,
                OwnerId = u.Id,
                Status__c = 'Submitted',
                Are_you_oca_owner__c = false,
               OCA_Locale__c = 'es_MX',
             Business_Type__c = 'Partnership');
        insert existingOCA;
        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
         objOCAOwner.Online_Credit_Application__c = existingOCA.Id;
         objOCAOwner.Contact__c = existingContact.Id;
         objOCAOwner.Last_Name__c = 'Test';
         objOCAOwner.Co_Signer_Type__c='Individual';
         objOCAOwner.Co_Applicant_Type__c ='Owner';
         objOCAOwner.Is_Primary__c = true;
         insert objOCAOwner;
        
        System.runAs(u) {
            
            Test.startTest();
            GC_OCA_DetailController.OCAInformationWrapper result = GC_OnlineCreditAppController.getApplications('dual');
            Test.stopTest();
            System.assertNotEquals(null, result);
        }
    }

    @isTest
    static void test_getApplicationRecord_OCAExistsOwnedByUser() {
        setupCountrySetting(true);
        User u = createTestUser(true);
        Account acc = [SELECT Id FROM Account where Name='test account' LIMIT 1];
		Contact existingContact = [SELECT Id FROM Contact where Email='testuser@example.com' LIMIT 1];

        Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                Account__c = acc.Id,
                Business_Contact__c = existingContact.Id,
                OwnerId = u.Id,
                Status__c = 'Submitted',
                Are_you_oca_owner__c = false,
               OCA_Locale__c = 'es_MX',
             Business_Type__c = 'Partnership');
        insert existingOCA;
        Online_Credit_Application_Owner__c objOCAOwner = new Online_Credit_Application_Owner__c();
         objOCAOwner.Online_Credit_Application__c = existingOCA.Id;
         objOCAOwner.Contact__c = existingContact.Id;
         objOCAOwner.Last_Name__c = 'Test';
         objOCAOwner.Co_Signer_Type__c='Individual';
         objOCAOwner.Co_Applicant_Type__c ='Owner';
         objOCAOwner.Is_Primary__c = true;
         insert objOCAOwner;
        

        System.runAs(u) {
            
            Test.startTest();
            GC_OCA_DetailController.OCAInformationWrapper result = GC_OnlineCreditAppController.getApplicationRecord('dual');
            Test.stopTest();
            System.assertNotEquals(null, result);
            
        }
    }

    
     
     
//#################################################################################################//
@isTest
     static void testGetApplications(){
    ///  Account testAccount = [Select id,Account_Country__c,Billing_Country_OCA__c,ShippingCountry,BillingCountry from Account Limit 1];
       //  testAccount.ShippingCountry = 'US';
         // testAccount.BillingCountry = 'US';
        //update testAccount;
        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
         testAccount.source__c = 'US';
         testAccount.Account_Country__c = 'US';
         insert testAccount;
         
         Contact existingContact = new Contact(
             FirstName = 'ExistingFirstName',
             LastName = 'ExistingLastName',
             AccountId = testAccount.Id,
             Second_Last_Name__c = 'den'
         );
         insert existingContact; 
     List<String> accId= new List<String>();
      accId.add(testAccount.Id);
 Profile p = [SELECT Id FROM Profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
             User testUser = new User(
             ProfileId = p.Id,
             FirstName = 'Test',
             LastName = 'User',
             Email = 'testuser@example.com',
             FederationIdentifier = 'ttest1234532326@test.com',
             Alias = 'tuser',
             CommunityNickname = 'testuser123',
             TimeZoneSidKey = 'GMT',
             LocaleSidKey = 'en_US',
             EmailEncodingKey = 'UTF-8',
             LanguageLocaleKey = 'en_US',
             ContactId = existingContact.Id,
             Contact = existingContact,
            Username = System.now().millisecond() + 'test12345@test.com'
         );
         insert testUser;
   // AccountContactRelation accCont = new AccountContactRelation();
      
     //accCont.ContactId =  existingContact.Id;
    //update accCont;
     //   GC_CA_DomainLayer.QueryEditor accountQueryResult = new GC_CA_DomainLayer.QueryEditor('AccountContactRelation', ' WHERE ContactId = \'' + String.escapeSingleQuotes(existingContact.Id) + '\'');
       //   system.debug('accountQueryResult='+accountQueryResult);
       TA_Country__c taCountry = GC_OnlineCreditAppController.getCountrySettingvalue();   
         taCountry.Enable_Dual_Design__c = false;
        update taCountry;

       //  GC_OnlineCreditAppController.getUpdatedOCAInfo(objOCA2.Id, 'GC_OCA_Primary_Applicant');
        // system.debug('testOcaData1='+testOcaData1);
         system.debug('testAccount='+testAccount.Id);
        Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Business_Contact__c = existingContact.Id,
                // OwnerId = testUser.Id,
                Status__c = 'Submitted',
                Are_you_oca_owner__c = false,
               OCA_Locale__c = 'es_MX',
             Business_Type__c = 'Partnership');
            insert existingOCA;
       
    //    System.runas(testUser){
        insert new GP_Properties__c(
            Name = 'OCA_Tab_Sublink' 
        ); 

        
       Test.startTest();
    //   Online_Credit_Application__c objOCA2  = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
         
          GC_OnlineCreditAppController.getUpdatedOCAInfo(existingOCA.Id, 'GC_OCA_Primary_Applicant');
           GC_OnlineCreditAppController.getOCATabURL();
         
           GC_OnlineCreditAppController.createSubmitAppFailErrorCase(existingOCA,'error message');
           GC_OnlineCreditAppController.conditionalApprovalDatabaseUpdate(existingOCA.Id,true);
           GC_OnlineCreditAppController.conditionalApprovalDatabaseUpdate(existingOCA.Id,false);
         
            Test.stopTest();
// }
}
 }