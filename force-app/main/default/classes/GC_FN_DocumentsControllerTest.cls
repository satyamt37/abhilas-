@isTest
public class GC_FN_DocumentsControllerTest {
    @testSetup
    static void setupTestData() {
        Account testAccount = GC_TestUtil.createCustomerAccount('test');
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        
        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
        insert testContact;
        
        Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];
        
        User testUser = new User(
            Username = 'MCFFNtest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'test123',
            FederationIdentifier = 'fpdportaltest1',
            Email = 'MCFFNtest12345@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'MCFTest',
            CommunityNickname = 'test12345',
            TimeZoneSidKey = 'America/Chicago',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            country__c = 'France',//this is mandatory
            Portal_Country__c = 'FR'
        );
        Database.insert(testUser);
        
        Contact testContactUS = new Contact(LastName = 'USTest', AccountId = testAccount.Id);
        insert testContactUS;
        User testUserUS = new User(
            Username = 'MCFFNtest123US@test.com',
            ContactId = testContactUS.Id,
            ProfileId = p.Id,
            Alias = 'testUS12',
            FederationIdentifier = 'fpdportaltest2',
            Email = 'MCFFNtest123US@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'MCFTestUS',
            CommunityNickname = 'testUS12345',
            TimeZoneSidKey = 'America/Chicago',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            country__c = 'US',
            Portal_Country__c = 'US'//this is mandatory
        );
        Database.insert(testUserUS);

        Contact testContactBR = new Contact(LastName = 'BRTest', AccountId = testAccount.Id);
        insert testContactBR;
        User testUserBR = new User(
            Username = 'MCFFNtest123BR@test.com',
            ContactId = testContactBR.Id,
            ProfileId = p.Id,
            Alias = 'testUS12',
            FederationIdentifier = 'fpdportaltest4',
            Email = 'MCFFNtest123BR@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'MCFTestBR',
            CommunityNickname = 'testUS123456',
            TimeZoneSidKey = 'America/Chicago',
            LocaleSidKey = 'pt_BR',
            LanguageLocaleKey = 'pt_BR',
            country__c = 'BR',
            Portal_Country__c = 'BR'//this is mandatory
        );
        Database.insert(testUserBR);

        
        // Set sharing so user can see the contract
        GC_TestUtil.shareAccountWithUser(testAccount.id, testUser.id);
        GC_TestUtil.shareContractWithUser(contract.id, testUser.id);
        GC_TestUtil.shareContractWithUser(contract.id, testUserUS.id);
        GC_TestUtil.shareContractWithUser(contract.id, testUserBR.id);
        GC_TestUtil.createTestDataCountry();
        
        // Insert property for webservice request
        //GP_Properties__c property = new GP_Properties__c(name = 'GP_OpenItemsEISIIBURL', Long_Value__c = 'DWH/PRE/getebsopenbillables');
        //insert property;
        
    }
    static TestMethod Void testGetContractDetails() {
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];
        
        Contract_c__c testContract = GC_FN_DocumentsController.getContract(contract.Id);
        system.assertEquals(testContract.Id, contract.Id);
        system.assertEquals(testContract.Name, contract.Name);
        system.assertEquals(testContract.Account__r.Name, contract.Account__r.Name);
    }

    static TestMethod Void testGetCountry() {
        String userCountry = GC_FN_DocumentsController.getCountry();
        system.assert(userCountry!= null);
    }
    
    Static TestMethod void getDocumentsTest() 
    {
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];
        Test.startTest();
        Test.setMock(httpcalloutmock.class, new GC_FN_DocumentsControllerMock());
        
        User user = [select id from user where Username = 'MCFFNtest12345@test.com' and isActive = true];
        System.runAs(user){
            GC_FN_DocumentsController.getDocumentsList(contract.Id);
        }
        Test.stopTest();
        
        // Added by SP 30-7-2019 starts
        system.assert(contract!=NULL);
        // Added by SP 30-7-2019 ends
        
    }
    
    Static TestMethod void getDocumentsForCountryBR() 
      {
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];
        Test.startTest();
        Test.setMock(httpcalloutmock.class, new GC_FN_DocumentsControllerMock());
        
        User user = [select id from user where Username = 'MCFFNtest123BR@test.com' and isActive = true];
        System.runAs(user){
        GC_FN_DocumentsController.getDocumentsList(contract.Id);
        }
        Test.stopTest();
	} 
    
    Static TestMethod void testDownloadDocWebservice()
        
        // Added by SP 30-7-2019 ends 
    {
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        //content.LinkedEntityId=sub.id;
        content.origin = 'H';
        insert content;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=contract.id;
        contentlink.contentdocumentid=documents[0].id;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        
        
        insert contentlink;
        String docId = '12345';
        String DocName = 'Contract.pdf';
        
        Test.startTest();
        Test.setMock(httpcalloutmock.class, new GC_FN_DocumentsControllerMock());
        
        User user = [select id,Username from user where Username = 'MCFFNtest12345@test.com' and isActive = true];
        System.runAs(user){
            GC_FN_DocumentsController.downloadDocument(docId, DocName, contract.Id);
        }
        Test.stopTest();
        // Added by SP 30-7-2019 starts
        System.assertEquals('mcffntest12345@test.com', user.Username);
        
        
    }
    Static TestMethod void testRunDownloadDocWebservice() 
    {
        String docId = '12345';
        String DocName = 'Contract.pdf';
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];
        Test.startTest();
        Test.setMock(httpcalloutmock.class, new GC_FN_DocumentsControllerMock());
        
        User user = [select id,Username,LocaleSidKey,country__c,Portal_Country__c from user where Username = 'MCFFNtest12345@test.com' and isActive = true];
        System.runAs(user){
            GC_FN_DocumentsController.runDownloadDocument(docId, DocName, contract.Id);
        }
        Test.stopTest();
        // Added by SP 30-7-2019 starts
        System.assertEquals('mcffntest12345@test.com', user.Username);
        
        // Added by SP 30-7-2019 ends
        
        
    }
    Static TestMethod void testDownloadDocSFcache(){
        
        Profile p = [SELECT id, Name FROM Profile where name = 'System Administrator' ].get(0);  
        User mUser = new User(firstname= 'test_assdvfgsd',
                          lastname='XXXX',
                          Alias='423ffd', 
                          email = 'davd@XXX.XX',
                          username= 'savXXXXXX@dsd.com', 
                          profileId= p.id, 
                          emailencodingkey='UTF-8',
                          languagelocalekey='en_US',
                          localesidkey='en_US',
                              FederationIdentifier = 'fpdportaltest5',
                          timezonesidkey='America/Los_Angeles');
        insert mUser;	 
        System.runAs(mUser) {
            String docId = '12345';
            String DocName = 'Contract.pdf';
            Blob TestContentblob=Blob.valueOf('Unit Test Content Body');
            
            ContentVersion cv = new ContentVersion();
            cv.title = DocName;      
            cv.PathOnClient = DocName;           
            cv.VersionData = TestContentblob;          
            insert cv;         
            
            ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :cv.Id];
            
            Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];   
            test.startTest();   
            GC_FN_DocumentsController.saveAttachment('admashfihfusdgfusdbv', DocName, contract.Id);  
            test.stopTest();
            System.assertEquals('Contract.pdf', cv.title);
        }
        
    }
     @IsTest
    static void test_getAccountInfo() {
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];
        Test.startTest();
        Test.setMock(httpcalloutmock.class, new GC_FN_DocumentsControllerMock());   
        User user = [select id from user where Username = 'MCFFNtest123BR@test.com' and isActive = true];
        System.runAs(user){
        GC_Utility.GtmAcctInfo acctInfo = GC_FN_DocumentsController.getAccountInfo(contract.Id);
        Test.stopTest();
       }
    }
}