//ALM 3336 - sagid
@istest
public class Pushtocstest {
    
       @testSetup
    static void setupTestData(){
        GC_TestUtil.createGPProperties();

        GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
                GP_Country_Code__c = 'US',
                GP_Dealer_Locator_Link__c = 'http://testlocator.com',
                GP_Dealer_Locator_Link2__c = 'http://testlocator.com',
                Name = 'United States');
        insert countrySetting;

        Account testAccount = new Account(Name = 'test account CS', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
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
        
        Contact testContact = new Contact(firstname ='Con Cs',LastName = 'Test', AccountId = testAccount.Id,email='test12345@test.com', MobilePhone='(484) 291-8946');
        insert testContact;

        Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];

        //Create user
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
            Portal_Country__c = 'US'
        );
        Database.insert(testUser);
                      
        Product2 prod= new Product2();
        prod.Name = 'PMP 34567';
        prod.ProductCode='424D';
        prod.Family='BACKHOE LOADERS';
        insert prod;
        
        GC_TestUtil.createTestDataCountry();
        
        // Created dealer Test Account
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
        dealer.source__c = 'US';
        insert dealer;
        
        Opportunity opp = new Opportunity(Name = 'test opp push to cs', AccountId = testAccount.Id, NextStep = 'next', currencyISOcode = 'USD', closeDate = system.today(), Dealer__c = dealer.Id,
                                            AccountCountry__c = 'test', Term_in_Months__c = 10, Origination_System__c = 'CS', Transaction_Status__c = 'test', StageName = 'test');
        insert opp;   
        
      
     
   
    }
     @isTest static void onLoadTestMethod() {

     Opportunity opp = [select id,Name from opportunity where Name = 'test opp push to cs'];    
         
    PushtoCS.wrapData resultCS = PushtoCS.OnloadReq(opp.Id);  
         
     }
    
    @isTest static void createOpportunityTestMethod() {
        
         boolean IsError;

   Account testAccountCS = [Select id from Account where Name = 'test account CS' LIMIT 1];
          Contact testContactCs = [Select Id from Contact where AccountId = :testAccountCS.id  LIMIT 1];
         System.debug('ContactList===' +testContactCs);
            User testUSerCS = [Select Id from user where ContactId = :testContactCs.Id limit 1];    
       
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAccountCS.Id;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED;
        oca.ownerId = testUSerCs.Id;
        insert oca;

        Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContactCs.Id
        );
        insert ocaOwner;
        
   Online_Credit_Application__c ocaCs = [select id,Account__r.Name from Online_Credit_Application__c where Account__r.id = :testAccountCS.Id LIMIT 1];  
   Online_Credit_Application_Owner__c OcaOwnerCs = [select id,Contact__r.name from Online_Credit_Application_Owner__c where Contact__r.id = :testContactCs.Id LIMIT 1];   
          Opportunity opp = [select id,Name from opportunity where Name = 'test opp push to cs' LIMIT 1];    
          System.debug('OcaOwnerCs===' +OcaOwnerCs);
   
   PushtoCS.wrapData resultCS = PushtoCS.CreateOpportunity(ocaCs.Id);
        
            }
        
    
}