@isTest
public class TA_Cls_GenericUtility_Test{
    static Account acc,parentaccount,childaccount;
    static Contact testContact;  
    static User user1 ;
    static CP_Properties__c cpProper;
    static TA_Languagecode__C langCode;
    static TA_Country__c countr;
    static TA_QuoteSetting__c newquoteSetting;
    static{
      //setting up Account
      insertAccount();
      //inserting a contact
      insertContact();     
      ///kjhb - Get the profile id for 'FPD-Dealer Partner'
      id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id;  //kjhb 6/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
           CP_Properties__c properties = new CP_Properties__c();
      properties.Name = 'Dealer Logged-In Profile ID'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
      properties.value__c = profileId;
      insert properties;
        
      //Insert CP_Properties Portal Manager Overage ID 
      id prId = [select id from profile where Name = 'FPD-Portal Manager Overage'].id;
      CP_Properties__c prop = new CP_Properties__c();
      prop.Name = 'Portal Manager Overage ID';
      prop.value__c = prId;
      insert prop;     
    
      //setting up TA_Languagecode__C Custom Setting
      insertLangCodeCustomSetting();
      //setting up TA_Countries
      insertCountries();
      //setting up TA_QuoteSetting__c 
      insertQuoteSetting();

    }
    static testMethod void genericUtilTest(){
        System.assertEquals(TA_Cls_GenericUtility.getCountry('en_US'),'US');
        //System.assertEquals(TA_Cls_GenericUtility.getUserLanguage(),'en');
        System.assertEquals(TA_Cls_GenericUtility.getLanguageName('en'),'English'); 
        System.assertEquals(TA_Cls_GenericUtility.getCountryCode('en_US'),'US');
        System.assertEquals(TA_Cls_GenericUtility.getRTypesBySobjName('Account') <> null,true);
        System.assertEquals(TA_Cls_GenericUtility.getRatesByPrecision('23.450',3) ,'23.45');
        System.assertEquals(TA_Cls_GenericUtility.getCountryDetails('US') <> null,true);
        System.assertEquals(TA_Cls_GenericUtility.getRTypeIdAccounts() <> null,true);
        Id countryId=TA_Cls_GenericUtility.getCountryId('US');
        System.assertNotEquals(countryId, null);
        
        countryId=TA_Cls_GenericUtility.getCountryId('TEST_US');
        TA_Cls_GenericUtility.getRatesByPrecision('23.450',25);
        TA_Cls_GenericUtility.getRatesByPrecision('23',25);
    }
    /*  static testMethod void genericUtilCATuserTest(){
        TA_Cls_GenericUtility.isCATInternalUser();
        TA_Cls_GenericUtility.getUserRole();
        */
    static testMethod void genericUtilCATuserTest(){
          String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        List<Account> accList = new List<Account>();

         Account a = new Account (Name = 'Test Account');
         accList.add(a);
         insert accList; 
         System.debug('***Inserted accounts:'+accList); 
        Contact c1 = new Contact(lastName = 'contact1' , firstName = 'Test1', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'    , AccountId = accList[0].id);
         insert c1;
         System.debug('***Inserted Contacts:'+c1); 
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner'];  //ss 12/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'     
    
         User u = new User(Alias = 'standt', contactId =c1.Id , Email='standarduser@testorg.com',EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US',       LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles', UserName='TestUsertest@TestClasstest.com');      
         insert u; 
        System.runAs(u){
       TA_Cls_GenericUtility.isCATInternalUser();
       TA_Cls_GenericUtility.getUserRole();            
       TA_Cls_GenericUtility.getUsertype();
        }
    }
    static testMethod void genericUtiluserRoleTest(){
        String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        List<Account> accList = new List<Account>();

         Account a = new Account (Name = 'Test Account');
         accList.add(a);
         insert accList; 
         System.debug('***Inserted accounts:'+accList); 
         
         Contact c1 = new Contact(lastName = 'contact1' , firstName = 'Test1', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'    ,AccountId = accList[0].id);
         insert c1;
         System.debug('***Inserted Contacts:'+c1);   
         
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner'];  //ss 12/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'     
    
         User u = new User(Alias = 'standt', contactId =c1.Id , Email='standarduser@testorg.com',EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US',       LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles', UserName='TestUsertest@TestClasstest.com');      
         insert u;     
                  System.debug('****Inseretd user:'+u); 
         
        Set<String> dlrsId= TA_Cls_GenericUtility.getAllDealersIds('00aabb');
        Set<String> childdlrsId= TA_Cls_GenericUtility.getAllDealersIds(parentaccount.Id);
    List<TA_QuoteSetting__c> quoSetting= TA_Cls_GenericUtility.getQuoteSettingsByCountry('Albania');  
                System.runAs(u) { 
            Test.startTest();
                
            TA_Cls_GenericUtility.getUserRole();
            Id parentDId= TA_Cls_GenericUtility.getDealerParentAccount();
            String dlrId = TA_Cls_GenericUtility.getDealerAccount();
            System.assertNotEquals(parentDId, null);
            TA_Cls_GenericUtility.isCATInternalUser();
            //TA_Cls_GenericUtility.getGeoRegionCountries(u.LocaleSidKey);
           // TA_Cls_GenericUtility.isCATInternalUser();
            TA_Cls_GenericUtility.getUserRole();                    
            Test.stopTest();    
        }
    }

    static testMethod void dealerAdminuserTest(){
        String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        List<Account> accList = new List<Account>();

         Account a = new Account (Name = 'Test Account');
         accList.add(a);
         insert accList;
        Contact c1 = new Contact(lastName = 'contact1' , firstName = 'Test1',Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'    , AccountId = accList[0].id);
                 insert c1;
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 12/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        User u = new User(Alias = 'standt', contactId =c1.Id , Email='standarduser@testorg.com',EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US',       LocaleSidKey='en_US', ProfileId = p.Id, TimeZoneSidKey='America/Los_Angeles', UserName='TestClasUser@TestClass.com');      
                 insert u;
        /*PermissionSet ps = new PermissionSet(name = 'Dealer_Admin_Permissions', label = 'Dealer Admin Permissions');
        insert ps;*/
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];    
        PermissionSetAssignment psa = new PermissionSetAssignment();
        //ps.Name = 'Dealer_Admin_Permissions';
        psa.PermissionSetId=ps.Id;
        psa.AssigneeId = u.Id;
        //insert psa;
        System.runAs(u) { 
        String role=TA_Cls_GenericUtility.getUserRole();
        }
    }

    static void insertAccount(){
       /*acc= new Account();
       acc.Name='testDealer';
       acc.CurrencyIsoCode='USD';
       //acc.ParentId=;           
       insert acc;*/    
       
       parentaccount = new Account();
       parentaccount.Name='testparentAccount';
       parentaccount.CurrencyIsoCode='USD';        
       insert parentaccount ;    
       
       acc= new Account();
       acc.Name='testDealer';
       acc.CurrencyIsoCode='USD';
       acc.ParentId=parentaccount.id;           
       insert acc;
       
       childaccount = new Account();
       childaccount.Name = 'childAccount';
       childaccount.CurrencyIsoCode='USD';
       childaccount.ParentId=parentaccount.Id; 
       insert childaccount;              
    } 
    
    static void insertContact() {
    testContact = new Contact(FirstName='Test',LastName= 'Contact',Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'    ,AccountId = acc.Id);      
    insert testContact;
    }
   
    static void insertLangCodeCustomSetting(){
           langCode = new TA_Languagecode__C();
           langCode.Name='en';
           langCode.Language__c='English';
           insert langCode;
       }
       
       static void insertCPProfileFPD(){
          Id profileId=[SELECT Id from Profile WHERE Name = 'FPD-Dealer Partner'].Id; //ss 12/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
          cpProper= new CP_Properties__c();
          cpProper.Name='Dealer Logged-In Profile ID'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
          cpProper.Value__c=profileId;
          insert cpProper;
       }
    static void insertCountries(){
           countr= new TA_Country__c();
           countr.Name='US';
           countr.Country_Code__c='US';
           countr.Geo_Region__c='North America';
           insert countr;
       }
    static void insertQuoteSetting(){
        newquoteSetting = new TA_QuoteSetting__c();
        newquoteSetting.Country_Field__c = countr.id;
        //newquoteSetting.Dealer_Account__c=acc.Id;
        newquoteSetting.English_Field_Name__c = 'Sample English' ;
        newquoteSetting.Field_Type__c = 'Free Form – Amount';
        newquoteSetting.Default_Value__c = 'Default Test';
        //newquoteSetting.RecordTypeId = dealerquoterecordtypeid;
        insert newquoteSetting;
    }
  static testMethod void testUpdateContact(){
        Account testAcct = new Account(Name = 'Test Account',
                                        Cust_Number_of_Contracts__c = 3,
                                        Cust_Type_of_Business__c = 'test', 
                                        Website = 'testweb',
                                        Total_Active_Assets__c = 3,
                                        Total_Net_Investment__c = 30000,
                                        phone = '88838271',
                                        Description = 'test'
                                        );
        insert testAcct;
        Contact testcontact = new Contact(LastName = 'test', FirstName = 'test', Phone = '8888888', AccountId = testAcct.Id, Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',Contact_Type__c ='Customer',Country_of_Residence__c ='Australia',Contact_Source__c ='Online');
        insert testcontact;
    
    
        User testUser = new User();
        testUser.LastName = 'tester';
        testUser.email = 'test.user@cat.com';
        testUser.alias = 'test';
        testUser.TimeZoneSidKey = 'America/Chicago';
        testUser.EmailEncodingKey = 'ISO-8859-1';
        testUser.ProfileId = '00eA0000000WhE0IAK';
        testUser.LanguageLocaleKey = 'en_US';
        testUser.LocaleSidKey = 'en_US';
        testUser.username = 'test.user@cat.com';
        testUser.FederationIdentifier = 'test.user@cat.com';
        insert testUser;
         Map<Id, Id> newusr = new Map<Id, Id>();
         newusr.put(testcontact.id, testUser.id);
         
        set<Id> newusrMap =new set<id>();
        newusrMap.add(testUser.id);
        TA_Cls_GenericUtility.UpdateContact(newusr,newusrMap);
        
        Account objAcc = [SELECT Id, ParentId FROM Account WHERE ParentId != null LIMIT 1];
        
        Account objAccUpdate = new Account(id=objAcc.ParentId);
        objAccUpdate.ParentId = testAcct.Id;
        update objAccUpdate;
        
        TA_Cls_GenericUtility.getAllDealerLinkwithMaster(objAcc.ParentId);
      }
}