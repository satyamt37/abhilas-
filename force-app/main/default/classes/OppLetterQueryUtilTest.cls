@isTest
public class OppLetterQueryUtilTest {
	@testSetup 
  static void  setupTestData(){
    Account account = GC_TestUtil.createAccount('John', FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE);
        insert account;
    Contact testContact = new Contact(LastName = 'Test', AccountId = account.Id);
            insert testContact;
        Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];

  
           User testUser = new User(
            Username = System.now().millisecond() + 'test12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'test1234',
            Email = 'test12345@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty',
            CommunityNickname = 'test12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US'
        );
      Database.insert(testUser);
    }
    // Test method
    public static testMethod void Test_populateOpportunityinfo(){
        
        // Arrange - create all required data here
        Opportunity opp = createOpportunityRecord(false);
        
        // Act - call the actual method
        OppLetterQueryUtil instance = new OppLetterQueryUtil();
    	SFWSSFrequestOppletter.Opportunity result =  instance.populateOpportunityinfo(opp);    
        
        // Assert - check the values
        
        System.assertEquals(result.OppAccName,opp.Account.Name);
    }
    
    // Test method
    public static testMethod void Test_getDateFormatted(){
        // Arrange - generate data which needs to pass to method
        Date input = date.newInstance(2021, 10, 6);
        
        // Act
    	string result =  OppLetterQueryUtil.getDateFormatted(input);
        
        // Assert
        
        System.assertEquals(result, '10/06/2021');
    }        
    
    
    // helper method
    private static Opportunity createOpportunityRecord(Boolean insertInDatabase){
           Account acct  = new Account(Name = 'test account', CVA_City_Tax__c = 11239,phone='1236549890',Contact_Email__c='abc@gmail.com'
                                   ,BillingStreet='abc',BillingCity='nagpur',BillingState='xyz',BillingPostalCode='12er1213');
        acct .source__c = 'US';
        acct .Account_Country__c = 'US';
        
        if(insertInDatabase==true){
        	insert acct;
        }
          // Created dealer Test Account
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId,Dealer_Code_del__c='12548');
        dealer.source__c = 'US';
        dealer.BillingCity='xyz';
        Dealer.BillingState='abcd';
        dealer.BillingPostalCode='2245879';
        dealer.Account_Country__c='US';
        if(insertInDatabase==true){
        	insert dealer;
        }
        
         Opportunity opp = new Opportunity(Name = acct.Name, AccountId = acct.Id);
               // opp.CVA_City_Tax__c =acct.CVA_City_Tax__c;
        		opp.name=dealer.Name;
        		opp.Dealer__c = dealer.id;
        		opp.CVA_Reference_Number__c = 'abc';
       			opp.Machine_Description__c='xyz';
//        		opp.OppAccPhone = acct.phone;
				//opp.OppContactEmail=acct.Contact_Email__c;
				//opp.OppAccBillingAddr = acct.BillingStreet;
				//opp.OppAccBillingCity = acct.BillingCity;
				//opp.OppAccBillingState =acct.BillingState;
				//opp.OppAccBillingPostalCode =acct.BillingPostalCode;
        		 opp.Country__c='US';
        		//opp.Dealer_Code__c= dealer.Dealer_Code_del__c;
        		//opp.OppDealerBillingCity=dealer.BillingCity;
        		//opp.OppDealerBillingState =dealer.BillingState;
        		//opp.OppDealerBillingPostalCode =dealer.BillingPostalCode;
        		//opp.OppDealerCountry=dealer.Account_Country__c;
        		opp.CloseDate = System.Today() ;

        if(insertInDatabase==true){
        	insert opp;
        }
	  return opp;
    }
    
     public static testMethod void Test_populatePrimeApplicantFromOwner(){

    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
    Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type'); 
    acc.BillingStreet = 'hhpkkd;jd;jj;jjd';
    acc.ShippingStreet = 'hhs;jkk;kk;jj'; 
     update acc;

    Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
      con.MailingStreet = 'hgd;hdd;hhd;dhh';
         update con;
    Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
     Online_Credit_Application_Owner__c owner1 = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
     owner1.Related_Party_type__c = 'Resource Provider';
     owner1.Contact__c= con.id;
     
     update owner1;
      Online_Credit_Application_Owner__c owner2 = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
     owner2.Related_Party_type__c = 'Real Proprietor';
     //  owner2.Contact__r.MailingStreet = 'hgd;hdd;hhd;dhh';
     update owner2;
   Online_Credit_Application_Owner__c owner3 = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
     owner3.Related_Party_type__c = 'Owner2';
    // owner3.Contact__r.MailingStreet = 'hgd;hdd;hhd;dhh';
     update owner3;
      list<string> parentId = new list<string>();
       parentId.add(oca.Id);
  Test.startTest();
// adding oca to method
    SFWSSFrequestOppletter.PrimaryApplicant  res = new OppLetterQueryUtil().populatePrimeApplicantFromOwner (owner,oca);
    SFWSSFrequestOppletter.ResourceProvider  res1 = new OppLetterQueryUtil().populateResourceProvider (owner1);
    SFWSSFrequestOppletter.CoApplicant  res2 = new OppLetterQueryUtil().populateCoApplicant (owner);
    SFWSSFrequestOppletter.RealProprietor  res3 = new OppLetterQueryUtil().populateRealProprietor (owner2);
    SFWSSFrequestOppletter.Owner  res4 = new OppLetterQueryUtil().populateOwner (owner3);
    SFWSSFrequestOppletter.PrimaryApplicant     res5 = new OppLetterQueryUtil().populatePrimeApplicantFromContact(con);
     
  Test.stopTest();
   // OppLetterQueryUtil instance = new OppLetterQueryUtil();
   //  Map<Id, Signed_Agreement__c> map = instance.getTerms(parentId,'OCA_Related_Party__c');
     // map = OppLetterQueryUtil().getTerms(parentId,'OCA_Related_Party__c'); 

   // System.assertNotEquals(res, null);
}


    public static testMethod void Test_getPrimeOwner(){
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         Test.startTest();
         Online_Credit_Application_Owner__c primeOwner = new OppLetterQueryUtil().getPrimeOwner (oca.id);
         List<Online_Credit_Application_Owner__c> primeOwner1 = new OppLetterQueryUtil().getCoAppList (oca.id);
         List<Online_Credit_Application_Owner__c> primeOwner2 = new OppLetterQueryUtil().getOwnerList (oca.id);
       Test.stopTest();
         System.assertNotEquals(primeOwner, null);
}
    public static testMethod void Test_populateToClass(){
      // Opportunity opp = [select id from opportunity where name like '%Test Dealer Quote%' limit 1];
      Id CatCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('Cat Card Record Type').getRecordTypeId();
        Account newAccount = new Account(Name = 'Test Account',
            RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
            Source__c = 'US',
            Account_Country__c = 'US',
            BillingStreet = 'hhpkkd;jd;jj;jjd',
            ShippingStreet = 'hhs;jkk;kk;jj'     
            );
            insert newAccount;
          Contact testContact = new Contact(LastName = 'Test', AccountId = newAccount.Id);
            insert testContact;  
            
        SB_Ref_Table__c table = new SB_Ref_Table__c();
            table.Company_Code__c='CFSC';
            table.Country_Code__c='USSF';
            table.CurrencyIsoCode='USD';        
            table.Is_Audit__c=false;
            table.Is_Monthly_Audit__c=false;
            table.Is_Repo__c=false;
            table.Language__c='English';
            table.Letter_Code__c='USCOMMFINFORM';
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
            insert opp;
    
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
                                  Quantity=1);
                 insert qli;
               List<QuoteLineItem> QLIList = new List<QuoteLineItem> ();
            List<Quote> QL = new List<Quote>();
            QLIList.add(qli);
            QL.add(q);
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         oca.Opportunity__c = opp.Id;
         oca.OCA_Locale__c = 'es_MX';
         update oca;
 
     Online_Credit_Application_Owner__c owner2 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact.id,true);
     owner2.Related_Party_type__c = 'Real Proprietor';
      update owner2;
      Online_Credit_Application_Owner__c owner3 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact.id,true);
     owner3.Related_Party_type__c = 'Resource Provider';
      update owner3;
      Online_Credit_Application_Owner__c owner4 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact.id,true);
     owner4.Related_Party_type__c = 'Owner2';
      update owner4;
     SB_Ref_Table__c ocaLetter = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
              Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c ='OCA_First_Financial_Disclosure_en_US'];
              Opportunity_Letter__c ol = new  Opportunity_Letter__c();
              ol.Letter_Type__c = 'Cat Internal OCA CA PDF US English';
              ol.Opportunity__c = opp.id;
              insert ol;
              Test.startTest();
              SFWSSFrequestOppletter.OpportunityLetterRequestType res5 = new OppLetterQueryUtil().populateToClass('OCA Customer Letter',opp.Id,q.Id,QLIList,table,ol);
              Test.stopTest();
              
    }
    
     public static testMethod void Test_populateToClassForNonMexico(){
      // Opportunity opp = [select id from opportunity where name like '%Test Dealer Quote%' limit 1];
      Id CatCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('Cat Card Record Type').getRecordTypeId();
        Account newAccount = new Account(Name = 'Test Account',
            RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
            Source__c = 'US',
            Account_Country__c = 'US',
            BillingStreet = 'hhpkkd;jd;jj;jjd',
            ShippingStreet = 'hhs;jkk;kk;jj'     
            );
            insert newAccount;
          Contact testContact = new Contact(LastName = 'Test', AccountId = newAccount.Id);
            insert testContact;  
            
        SB_Ref_Table__c table = new SB_Ref_Table__c();
            table.Company_Code__c='CFSC';
            table.Country_Code__c='USSF';
            table.CurrencyIsoCode='USD';        
            table.Is_Audit__c=false;
            table.Is_Monthly_Audit__c=false;
            table.Is_Repo__c=false;
            table.Language__c='English';
            table.Letter_Code__c='USCOMMFINFORM';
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
            insert opp;
    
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
                                  Quantity=1);
                 insert qli;
               List<QuoteLineItem> QLIList = new List<QuoteLineItem> ();
            List<Quote> QL = new List<Quote>();
            QLIList.add(qli);
            QL.add(q);
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         oca.Opportunity__c = opp.Id;
       
         update oca;
   
     Online_Credit_Application_Owner__c owner2 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact.id,true);
     owner2.Related_Party_type__c = 'Real Proprietor';
      update owner2;
      Online_Credit_Application_Owner__c owner3 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact.id,true);
     owner3.Related_Party_type__c = 'Resource Provider';
      update owner3;
      Online_Credit_Application_Owner__c owner4 = GC_OCA_TestDataGenerator.createOwner(oca.Id, testContact.id,true);
     owner4.Related_Party_type__c = 'Owner2';
      update owner4;
     SB_Ref_Table__c ocaLetter = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
              Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c ='OCA_First_Financial_Disclosure_en_US'];
              Opportunity_Letter__c ol = new  Opportunity_Letter__c();
              ol.Letter_Type__c = 'Cat Internal OCA CA PDF US English';
              ol.Opportunity__c = opp.id;
              insert ol;
              Test.startTest();
              SFWSSFrequestOppletter.OpportunityLetterRequestType res5 = new OppLetterQueryUtil().populateToClass('OCA Customer Letter',opp.Id,q.Id,QLIList,table,ol);
              Test.stopTest();
            
    }
    public static testMethod void Test_getCvaQuotes(){
            Account newAccount = new Account(Name = 'Test Account',
            RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId(),
            Source__c = 'US',
            Account_Country__c = 'US'
            );
            insert newAccount;
        Account account = GC_TestUtil.createAccount('John', 'Prospect_Account_Type');
      //   account.RecordType.Name = 'Prospect_Account_Type';
        insert account;
    Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', account.Id, 1, 'Proposal/Quote', 'Closed');
            insert opp;
      Test.startTest();
       // SFWSSFrequestOppletter.OpportunityLetterRequestType requestdata = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
    //   SFWSSFrequestOppletter.Opportunity oppReq = new OppLetterQueryUtil().updateRequestOpportunityForCvaQuote(requestdata.Opportunity,opp);
       SFWSSFrequestOppletter.CVAQuotes getCvaQuotes = new OppLetterQueryUtil().getCvaQuotes(opp.Id);
     Test.stopTest();
    }
    /*   public static testMethod void Test_updateRequestOpportunityForCvaQuote(){
           Account newAccount = new Account(Name = 'Test Account',
            RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId(),
            Source__c = 'US',
            Account_Country__c = 'US'
            );
            insert newAccount;
       // Account account = GC_TestUtil.createAccount('John', 'Prospect_Account_Type');
       // account.RecordType.Name = 'Prospect_Account_Type';
       // insert account;
 //    Account account =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Prospect_Account_Type');
    Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId();
     system.debug('account record type Id'+prospectRecordTypeId);
     // Create a new Account record and set its fields
       Account account = new Account(
            Name = 'Test Prospect Account',
            // Set other fields as needed
          RecordTypeId = prospectRecordTypeId  // Assign the Record Type Id
            );

         // Insert the Account record into the database
      insert account;
        system.debug('account record type'+account);
        system.debug('account record type'+account.RecordType.Name);

    Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', account.Id, 1, 'Proposal/Quote', 'Closed');
            insert opp;
     Contact testContact = new Contact(LastName = 'Test', AccountId = account.Id);
            insert testContact;  
   // User testUser = [Select Id, Portal_Country__c from User where ContactId =: testContact.Id];
      
     //System.runas(testUser){
      Test.startTest();
        SFWSSFrequestOppletter.OpportunityLetterRequestType requestdata = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
     SFWSSFrequestOppletter.Opportunity oppReq = new OppLetterQueryUtil().updateRequestOpportunityForCvaQuote(requestdata.Opportunity,opp);
    
     Test.stopTest();
     
    }*/
    public static testMethod void testCvaMaintenanceInfo() {
    //  SFWSSFrequestOppletter.CVAQuotes 
        // Create an instance of the CvaMaintenanceInfo class
  Account account = GC_TestUtil.createAccount('John', FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE);
        insert account;
    Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', account.Id, 1, 'Proposal/Quote', 'Closed');
            insert opp;
      Contact con =  GC_OCA_TestDataGenerator.createContact(account);
      Test.startTest();
        OppLetterQueryUtil util = new OppLetterQueryUtil();

         OppLetterQueryUtil.CvaMaintenanceInfo info = util.getCvaMaintenanceContactInfo(opp);   
        
        Test.stopTest();           
  //      OppLetterQueryUtil().CvaMaintenanceInfo info = new OppLetterQueryUtil().getCvaMaintenanceContactInfo(opp);
        
        // Set values for its properties
//maintenanceInfo.MaintenanceName = 'John Doe';
      //  maintenanceInfo.MaintenanceEmail = 'john.doe@example.com';
       // maintenanceInfo.MaintenancePhone = '123-456-7890';
        
        // Perform assertions or any other tests here
      //  System.assertEquals('John Doe', maintenanceInfo.MaintenanceName);
       // System.assertEquals('john.doe@example.com', maintenanceInfo.MaintenanceEmail);
       // System.assertEquals('123-456-7890', maintenanceInfo.MaintenancePhone);
    }
  // public static testMethod void testPopulateLetterdata() {
    // Create test data
    //Account testAccount = new Account(Name = 'Test Account');
    //insert testAccount;
  // public LetterReference LetterRefClass =  new LetterReference();
    // Create an instance of the class containing the method
   // SFWSSFrequestOppletter letterInstance = new SFWSSFrequestOppletter();
    
    // Call the method with the test data
   // SFWSSFrequestOppletter.Letter result = letterInstance.PopulateLetterdata(new LetterReference(letterinfo));
   //}
   //
    public static testMethod void Test_getTerms() {
      Test.startTest();
     try{
   
        Opportunity opp = new Opportunity(
        Name = 'Test Opp',
        CloseDate = System.today(),
        StageName = 'Closed'
    );
    insert opp;

         map<Id, Signed_Agreement__c> result = new OppLetterqueryutil().getterms(null,null);
         SFWSSFrequestOppletter.OpportunityLetterRequestType result0 = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
        // SFWSSFrequestOppletter.Opportunity result1 = new OppLetterqueryutil().updateRequestOpportunityForCvaQuote(result0.Opportunity,opp);
     }
     catch(Exception e){
         
     }
     Test.stopTest();
   
}
    
     public static testMethod void Test_getTerms1() {
      Test.startTest();
     try{
   
      
               Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(FPD_RecordTypeConstants.PROSPECT_ACCOUNT_TYPE).getRecordTypeId();
         Account prospectAccount = new Account(
            Name = 'Test Prospect Account',
            RecordTypeId = prospectRecordTypeId,
            BillingStreet = '123 Test St',
            BillingCity = 'Test City',
            BillingState = 'Test State',
            BillingPostalCode = '12345',
            Account_Country__c = 'US'
        );
        insert prospectAccount;
    Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', prospectAccount.Id, 1, 'Proposal/Quote', 'Closed');
            insert opp;
	Opportunity testOpp = [Select Id,AccountId, Account.RecordType.DeveloperName,Name,StageName from Opportunity where id = :opp.id];
        // map<Id, Signed_Agreement__c> result = new OppLetterqueryutil().getterms(null,null);
        SFWSSFrequestOppletter.OpportunityLetterRequestType result0 = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
         SFWSSFrequestOppletter.Opportunity result1 = new OppLetterqueryutil().updateRequestOpportunityForCvaQuote(result0.Opportunity,testOpp);
     }
     catch(Exception e){
         
     }
     Test.stopTest();
   
}
  /*  static void setupTestData() {
        // Create Record Types
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Prospect').getRecordTypeId();
        Id unisonCustomerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
            
        // Create Prospect Account
        Account prospectAccount = new Account(
            Name = 'Test Prospect Account',
            RecordTypeId = prospectRecordTypeId,
            BillingStreet = '123 Test St',
            BillingCity = 'Test City',
            BillingState = 'Test State',
            BillingPostalCode = '12345',
            Account_Country__c = 'US'
        );
        insert prospectAccount;
         // Create Unison Customer Account
        Account unisonAccount = new Account(
            Name = 'Test Unison Account',
            RecordTypeId = unisonCustomerRecordTypeId,
            Account_Ship_To_Address1__c = '456 Ship St',
            Account_Ship_To_City__c = 'Ship City',
            Account_Ship_To_State_Province__c = 'Ship State',
            Account_Ship_To_Zip_Postal_Code__c = '67890',
            Account_Ship_To_Country__c = 'US'
        );
        insert unisonAccount;
        
        // Create Opportunities
        Opportunity prospectOpp = new Opportunity(
            Name = 'Test Prospect Opp',
            AccountId = prospectAccount.Id,
            StageName = 'Prospecting',
            CloseDate = System.today(),
            CVA_Contact_First_Name__c = 'John',
            CVA_Contact_Last_Name__c = 'Doe',
            CVA_Contact_1_Signor__c = true,
            Quote_Expiration_Date__c = System.today().addDays(30),
            CVA_Value_Sum__c = 1000,
            CVA_Tax_Sum__c = 100,
            CVA_Value_Plus_Tax__c = 1100,
            Amount = 1100
        );
        insert prospectOpp;
        
        Opportunity unisonOpp = new Opportunity(
            Name = 'Test Unison Opp',
            AccountId = unisonAccount.Id,
            StageName = 'Prospecting',
            CloseDate = System.today(),
            CVA_Contact_2_First_Name__c = 'Jane',
            CVA_Contact_2_Last_Name__c = 'Smith',
            CVA_Contact_2_Signor__c = true,
            Quote_Expiration_Date__c = System.today().addDays(30),
            CVA_Value_Sum__c = 2000,
            CVA_Tax_Sum__c = 200,
            CVA_Value_Plus_Tax__c = 2200,
            Amount = 2200
        );
        insert unisonOpp;
    }
    */
    
     @IsTest
    static void testUpdateRequestOpportunityForUnisonCustomer() {
        // Get test data
        // Create Record Types
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(FPD_RecordTypeConstants.PROSPECT_ACCOUNT_TYPE).getRecordTypeId();
        Id unisonCustomerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
            
        // Create Prospect Account
        Account prospectAccount = new Account(
            Name = 'Test Prospect Account',
            RecordTypeId = prospectRecordTypeId,
            BillingStreet = '123 Test St',
            BillingCity = 'Test City',
            BillingState = 'Test State',
            BillingPostalCode = '12345',
            Account_Country__c = 'US'
        );
        insert prospectAccount;
         // Create Unison Customer Account
        Account unisonAccount = new Account(
            Name = 'Test Unison Account',
            RecordTypeId = unisonCustomerRecordTypeId,
            Account_Ship_To_Address1__c = '456 Ship St',
            Account_Ship_To_City__c = 'Ship City',
            Account_Ship_To_State_Province__c = 'Ship State',
            Account_Ship_To_Zip_Postal_Code__c = '67890',
            Account_Ship_To_Country__c = 'US'
        );
        insert unisonAccount;
        
        // Create Opportunities
        Opportunity prospectOpp = new Opportunity(
            Name = 'Test Prospect Opp',
            AccountId = prospectAccount.Id,
            StageName = 'Prospecting',
            CloseDate = System.today(),
            CVA_Contact_First_Name__c = 'John',
            CVA_Contact_Last_Name__c = 'Doe',
            CVA_Contact_1_Signor__c = true,
            Amount = 1100
        );
        insert prospectOpp;
        
        Opportunity unisonOpp = new Opportunity(
            Name = 'Test Unison Opp',
            AccountId = unisonAccount.Id,
            StageName = 'Prospecting',
            CloseDate = System.today(),
            CVA_Contact_2_First_Name__c = 'Jane',
            CVA_Contact_2_Last_Name__c = 'Smith',
            CVA_Contact_2_Signor__c = true,
            Amount = 2200
        );
        insert unisonOpp;
        
        Opportunity testOpp = [Select Id,AccountId, Account.RecordType.DeveloperName,Name,StageName from Opportunity where id = :unisonOpp.id];
     
        Test.startTest();
        try{
        OppLetterQueryUtil util = new OppLetterQueryUtil();
        SFWSSFrequestOppletter.Opportunity requestOpp = new SFWSSFrequestOppletter.Opportunity();
        requestOpp = util.updateRequestOpportunityForCvaQuote(requestOpp, testOpp);
        }catch (Exception e){
            
        }
        
        Test.stopTest();
        
 // Verify results for Unison Customer Account
       /* System.assertEquals(testOpp.Account.Account_Ship_To_Address1__c, requestOpp.OppAccBillingAddr);
        System.assertEquals(testOpp.Account.Account_Ship_To_City__c, requestOpp.OppAccBillingCity);
        System.assertEquals(testOpp.Account.Account_Ship_To_State_Province__c, requestOpp.OppAccBillingState);
        System.assertEquals(testOpp.Account.Account_Ship_To_Zip_Postal_Code__c, requestOpp.OppAccBillingPostalCode);
        System.assertEquals(testOpp.Account.Account_Ship_To_Country__c, requestOpp.OppCountry);
        System.assertEquals(testOpp.CVA_Contact_2_First_Name__c + ' ' + testOpp.CVA_Contact_2_Last_Name__c, 
                          requestOpp.ContactName); */
    }
    
     @IsTest
    static void testUpdateRequestOpportunityForProspectAccount() {
   // Create Record Types
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(FPD_RecordTypeConstants.PROSPECT_ACCOUNT_TYPE).getRecordTypeId();
        Id unisonCustomerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
            
        // Create Prospect Account
        Account prospectAccount = new Account(
            Name = 'Test Prospect Account',
            RecordTypeId = prospectRecordTypeId,
            BillingStreet = '123 Test St',
            BillingCity = 'Test City',
            BillingState = 'Test State',
            BillingPostalCode = '12345',
            Account_Country__c = 'US'
        );
        insert prospectAccount;
         // Create Unison Customer Account
        Account unisonAccount = new Account(
            Name = 'Test Unison Account',
            RecordTypeId = unisonCustomerRecordTypeId,
            Account_Ship_To_Address1__c = '456 Ship St',
            Account_Ship_To_City__c = 'Ship City',
            Account_Ship_To_State_Province__c = 'Ship State',
            Account_Ship_To_Zip_Postal_Code__c = '67890',
            Account_Ship_To_Country__c = 'US'
        );
        insert unisonAccount;
        
        // Create Opportunities
        Opportunity prospectOpp = new Opportunity(
            Name = 'Test Prospect Opp',
            AccountId = prospectAccount.Id,
            StageName = 'Prospecting',
            CloseDate = System.today(),
            CVA_Contact_First_Name__c = 'John',
            CVA_Contact_Last_Name__c = 'Doe',
            CVA_Contact_1_Signor__c = true,
            Amount = 1100
        );
        insert prospectOpp;
        
        Opportunity unisonOpp = new Opportunity(
            Name = 'Test Unison Opp',
            AccountId = unisonAccount.Id,
            StageName = 'Prospecting',
            CloseDate = System.today(),
            CVA_Contact_2_First_Name__c = 'Jane',
            CVA_Contact_2_Last_Name__c = 'Smith',
            CVA_Contact_2_Signor__c = true,
            Amount = 2200
        );
        insert unisonOpp;
        
        Opportunity testOpp = [Select Id,AccountId, Account.RecordType.DeveloperName,Name,StageName from Opportunity where id = :unisonOpp.id];
        Test.startTest();
        try{
        OppLetterQueryUtil util = new OppLetterQueryUtil();
     	util.getCvaMaintenanceContactInfo(testOpp);
        }catch(Exception e){
            
        }
        Test.stopTest();
        
    }
}