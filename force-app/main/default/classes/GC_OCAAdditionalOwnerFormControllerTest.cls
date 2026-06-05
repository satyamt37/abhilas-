@IsTest
global class GC_OCAAdditionalOwnerFormControllerTest {
    @TestSetup
    static void setupTestData(){
        GC_TestUtil.createGPProperties();
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_DPENV',long_value__c='123');
        
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_URL',long_value__c='123');
        
        insert new GP_Properties__c[]{pro,pro2};
            Account testAccount = new Account(Name = 'test account');
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        Group objG = new Group();
        objG.Name = 'CS_Error_Creation';
        objG.Type = 'Queue';
        objG.email = 'test@test.com';
        insert objG;
        
        QueueSobject mappingObject = new QueueSobject(QueueId = objG.Id, SobjectType = 'Case');
        System.runAs(new User(Id = UserInfo.getUserId()))
        {insert mappingObject;}
        
        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id, Phone='121 212121212',
                                          MobilePhone='12112 121212');
        insert testContact;
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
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
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '123451';
        opp.Name = 'New Opportunity1';
        opp.AccountId = testAccount .ID;
        opp.CloseDate=System.Today()+10;
        opp.StageName='Dealer Quote';
        insert opp;
        
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW;
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c = testContact.Id;
        oca.Opportunity__c = opp.Id;
        insert oca;
        
        
        
    }
    
    @IsTest
    static void testGetCreditApplicationSetting() {
        GC_Credit_App_Setting__mdt settings = GC_OCAAdditionalOwnerFormController.getCreditApplicationSetting();
        System.assertNotEquals(null, settings, 'Missing US General Setting');
        string businesstype = 'CORPORATION';
        GC_Credit_App_Ownership_Setting__mdt ownershipSetting = GC_OCAAdditionalOwnerFormController.getOwnershipSetting(settings.Id, businesstype);
        System.assertNotEquals(null, ownershipSetting, 'Missing US Ownership Setting');
        
        GC_Credit_App_Sign_Submit_Setting__mdt signSubmitSetting = GC_OCAAdditionalOwnerFormController.getSignSubmitSetting();
        System.assertNotEquals(null, signSubmitSetting, 'Missing US Sign Submit Setting');
    }
    
    @IsTest
    static void testPicklistOptionGetMethods(){
        System.assert(GC_OCAAdditionalOwnerFormController.getCountryList().size() > 0);
        System.assert(GC_OCAAdditionalOwnerFormController.getStateList().size() > 0);
    }
    
   /* @IsTest
    static void testSF2CSService(){
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity1';
        opp.AccountId = acc.ID;
        opp.CloseDate=System.Today()+10;
        opp.StageName='Dealer Quote';
        insert opp;
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__c = acc.Id;
        oca.Business_Contact__c = con.Id;
        oca.Opportunity__c = opp.Id;
        update oca;
        
        Test.startTest();
        try{
           GC_OCAAdditionalOwnerFormController.SF2CSService(opp.Id, oca.Id);
        }catch(Exception e){
            
        }
        Test.stopTest();
        
    } */
    
    
    @isTest
    static void testOCAAdditionalOwnerResponseWrapper() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        GC_OCAAdditionalOwnerFormController.OCAAdditionalOwnerResponseWrapper responseWrapper = new GC_OCAAdditionalOwnerFormController.OCAAdditionalOwnerResponseWrapper();
        
        responseWrapper.isSuccess = true;
        responseWrapper.errorMessage = null; // Assuming success means no error
        responseWrapper.ocaOwnerName = 'John Doe';
        responseWrapper.oca = oca;
        responseWrapper.ownerContactInfo = owners[0];
        
        System.assertEquals(true, responseWrapper.isSuccess, 'Expected isSuccess to be true');
        System.assertEquals(null, responseWrapper.errorMessage, 'Expected errorMessage to be null on success');
        System.assertEquals('John Doe', responseWrapper.ocaOwnerName, 'Expected ocaOwnerName to be John Doe');
        System.assertEquals(oca.Id, responseWrapper.oca.Id, 'Expected oca to match the inserted OCA');
        System.assertEquals(owners[0].Id, responseWrapper.ownerContactInfo.Id, 'Expected ownerContactInfo to match the inserted owner');
    }
    
  /*  @IsTest
    static void testpopulateOCAOwnerName() {
        Test.startTest();
        GC_OCAAdditionalOwnerFormController.OCAAdditionalOwnerResponseWrapper wrapper = new  GC_OCAAdditionalOwnerFormController.OCAAdditionalOwnerResponseWrapper();
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        //GC_OCAAdditionalOwnerFormController.populateOCAOwnerName(oca, wrapper);
        Test.stopTest();
    } */
    
    /*@IsTest
    static void testAdditionalOwnerCanEditOCA() {
        Test.startTest();
        
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        system.debug( 'testAccount ' + testAccount );
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        User testUser = [SELECT Id FROM User WHERE ContactId =: testContact.Id];
        Opportunity opp =[SELECT Id FROM Opportunity LIMIT 1];
        testAccount = [SELECT Id FROM Account LIMIT 1];
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAccount.Id;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS;
        insert oca;
        
        Online_Credit_Application_Owner__c ocaOwner1 = new Online_Credit_Application_Owner__c(
            
            Online_Credit_Application__c = oca.Id,
            Contact__c = testContact.Id
        );
        insert ocaOwner1;
      
        
        GC_OCAAdditionalOwnerFormController.additionalOwnerCanEditOCA(oca, testContact.Id, testUser.Id, new List<Online_Credit_Application_Owner__c>{ocaOwner1});
        Test.stopTest();
    } */
    
    // @IsTest
    // static void testAsOwner() {
    //     Test.startTest();
    //         Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());       
    
    //     Account testAccount = [SELECT Id FROM Account LIMIT 1];
    //     system.debug( 'testAccount ' + testAccount );
    //     Contact testContact = [SELECT Id FROM Contact LIMIT 1];
    //     User testUser = [SELECT Id FROM User WHERE ContactId =: testContact.Id];
    //     Opportunity opp =[SELECT Id FROM Opportunity LIMIT 1];
    //     testAccount = [SELECT Id FROM Account LIMIT 1];
    //    /* Online_Credit_Application__c oca = new Online_Credit_Application__c();
    //     oca.Account__c = testAccount.Id;
    //     oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW;
    //     insert oca;*/
    //    Online_Credit_Application__c oca =[SELECT Id FROM Online_Credit_Application__c LIMIT 1];
    //     Online_Credit_Application_Owner__c ocaOwner1 = new Online_Credit_Application_Owner__c(
    
    //             Online_Credit_Application__c = oca.Id,
    //             Contact__c = testContact.Id
    //     );
    //     insert ocaOwner1;
    
    //  /*  Opportunity  opp= new Opportunity();
    //     opp.CS_Transaction_ID__c = '123451';
    //     opp.Name = 'New Opportunity1';
    //     opp.AccountId = testAccount .ID;
    //     opp.CloseDate=System.Today()+10;
    //     opp.StageName='Dealer Quote';
    //     insert opp;*/
    //     oca.opportunity__c = opp.id;
    //     oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS;
    //     update oca;
    // System.runAs(testUser){
    //      //oca.opportunity__c = opp.id;
    //      //upsert oca;
    //         GC_OCAAdditionalOwnerFormController.OCAAdditionalOwnerResponseWrapper retrievedOCAWrapper = GC_OCAAdditionalOwnerFormController.getApplication(oca.Id);
    //         //System.assert(retrievedOCAWrapper.isSuccess == true, retrievedOCAWrapper.errorMessage);
    //        //save application
    //         retrievedOCAWrapper = GC_OCAAdditionalOwnerFormController.saveOwnershipInfo(oca.Id, retrievedOCAWrapper.ownerContactInfo);
    //        //System.assert(retrievedOCAWrapper.isSuccess == true, retrievedOCAWrapper.errorMessage);
    //          //submitApplication
    //         retrievedOCAWrapper = GC_OCAAdditionalOwnerFormController.submitAdditionalOwnerForm(oca.Id, retrievedOCAWrapper.ownerContactInfo);
    //         //System.assert(retrievedOCAWrapper.isSuccess == true, retrievedOCAWrapper.errorMessage);
    //        //refetch application after signing, should fail as it is already signed
    //         retrievedOCAWrapper = GC_OCAAdditionalOwnerFormController.getApplication(oca.Id);
    //        // System.assert(retrievedOCAWrapper.isSuccess == false, retrievedOCAWrapper.errorMessage);
    //     }
    //     Test.stopTest();
    // }
    
    // @IsTest
    // static void testGetApplicationWithInvalidOCAId() {
    //     GC_OCAAdditionalOwnerFormController.OCAAdditionalOwnerResponseWrapper retrievedOCAWrapper = GC_OCAAdditionalOwnerFormController.getApplication('xyz');
    //         System.assert(retrievedOCAWrapper.isSuccess == false);
    // }
    
    global class MockHttpResponseGenerator implements HttpCalloutMock {
        
        //Implement this interface method
        global HTTPResponse respond(HTTPRequest req) {           
            String sampleResponseBody = '' ; // generate the body here
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":' + '"' + sampleResponseBody + '"}');
            res.setStatusCode(200);
            return res;
        }
    }
}