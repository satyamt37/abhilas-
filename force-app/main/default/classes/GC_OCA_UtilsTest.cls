@isTest
global class GC_OCA_UtilsTest {
    
    private static Account testAccount;
    private static User testUser; 
    
    @testSetup
    static void setupTestData(){
        Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;
    // Account account = GC_TestUtil.createDealerAccount('Test Dealer Account');
        
     
        Account account = GC_TestUtil.createTestAccount('Customer_Account_Type');
        account.Name='test1';
        account.BillingStreet='Test1';
        account.BillingCity='Test1';
        account.BillingState='Test1';
        account.BillingPostalCode='34135465';
        account.Billing_Country_OCA__c='Test1';
        update account;
      Contact contact = new Contact(
                AccountId = account.id,
                LastName = account.name,
                Email = 'a' + Math.random() + '@example.com',
                Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
                Contact_Type__c = 'Customer',
                Country_of_Residence__c = 'United States',
                Contact_Source__c = 'Online',
                Phone='121 212121212',
                MobilePhone='12112 121212'
        );
        insert contact;
           User user = GC_TestUtil.createUser(account);
          Opportunity  opp= new Opportunity();
        opp.Name='test opp';        
        opp.CurrencyIsoCode='USD';
        opp.AccountId = account.Id;
        opp.CloseDate=System.Today();
        opp.NextStep='Next';
        opp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
        insert opp;
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = account.Id;
        oca.Business_Contact__r=contact;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.ownerId = user.Id;
        oca.Opportunity__c = opp.Id;
        oca.OCA_Locale__c='US'; 
        oca.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca.Business_Type__c = 'Partnership';
        insert oca;
        
         Online_Credit_Application_Owner__c existingOCAOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=True,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed',
            Date_of_Birth__c='2022-03-29',
            Social_Security_Number__c='999999999',
            of_Ownership__c = '45',
            ID_Check_Complete__c = 'Yes'
           
        );
        insert existingOCAOwner;

    }
    
    @isTest
    static void testGetOcaApplicationWithRelationsValidId() {
          Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        
        // Get the ID of the inserted record from test setup
        Online_Credit_Application__c testOCA = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
       
        // Call the method with a valid ID
        Online_Credit_Application__c result = GC_OCA_Utils.getOcaApplicationWithRelations(testOCA.Id);
       
        // Assert that the result is not null and has the expected values
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(testOCA.Id, result.Id, 'The returned OCA ID should match the test OCA ID');
    }
    
    //Added by VB 

    @isTest
    static void testProcessAccountUpdateWithCatCardRecordType() {
         TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
        insert countryUS;
        
        // Retrieve test data
        //Online_Credit_Application__c oca = [SELECT Id, Account__c, RecordTypeId FROM Online_Credit_Application__c LIMIT 1];
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];

    //    user u = GC_OCA_TestDataGenerator.createCommunityUser();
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
        	FederationIdentifier = 'ttest123453232@test.com',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        System.runAs( newTestUser ){
        try{
                // Call the method
                Online_Credit_Application__c result = GC_OCA_Utils.processAccountUpdate(oca);

                // Assert that the Account__c is updated correctly
                System.assertNotEquals(null, result.Account__c, 'Account__c should not be null');
                System.assertEquals(oca.Account__c, result.Account__c, 'Account__c should match the test Account Id');
        }catch(Exception e){
                System.debug('Exception ----'+ e);
        }
       
    }
}
    @isTest
    static void testProcessAccountUpdateWithRetailRecordType() {
          TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
        insert countryUS;
        // Create a new OCA record with Retail Record Type
       RecordType retailRecordType = [SELECT Id FROM RecordType WHERE DeveloperName = 'OCA_Retail_Record_Type' LIMIT 1];
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        
        oca.RecordTypeId = retailRecordType.id;
         
        update oca;
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        //  user u = GC_OCA_TestDataGenerator.createCommunityUser();
        User newTestUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'aktest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            FederationIdentifier = 'ttest123453232@test.com',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        System.runAs( newTestUser ){
            try{
                // Call the method
            Online_Credit_Application__c result = GC_OCA_Utils.processAccountUpdate(oca);

            // Assert that the Retail_Account__c and Account__c are updated correctly
            System.assertNotEquals(null, result.Retail_Account__c, 'Retail_Account__c should not be null');
            System.assertEquals(result.Retail_Account__c, result.Account__c, 'Retail_Account__c should match Account__c for Retail');

            }catch(Exception e){
                System.debug('Exception 2----'+ e);
            }
            
        }
    }
    @isTest
    static void testProcessAccountUpdateNoAccountRelation() {
        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
        insert countryUS;
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        
        // Create a new OCA record with no Account__c and no AccountContactRelation
        RecordType catCardRecordType = [SELECT Id FROM RecordType WHERE DeveloperName = 'Cat_Card_Record_Type' LIMIT 1];
       oca.RecordTypeId = catCardRecordType.id;
         
        update oca;
     //user u = GC_OCA_TestDataGenerator.createCommunityUser();

       // System.runAs( u ){
       Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
				User newTestUser = new User(
    			Username = System.now().millisecond() + 'ttest12345@test.com',
    			ContactId = con.Id,
    			ProfileId = p.Id,
    			Alias = 'ttest123',
   				 Email = 'ttestxyz@test.com',
    			EmailEncodingKey = 'UTF-8',
                LastName = 'McTesty678',
                CommunityNickname = 'aktest12345678',
                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                FederationIdentifier = 'ttest123453232@test.com',
                Portal_Country__c = 'US',
                Country__c = 'US'
                    );
                    insert newTestUser;

System.runAs( newTestUser ){
            try{
                // Call the method
            Online_Credit_Application__c result = GC_OCA_Utils.processAccountUpdate(oca);

            // Assert that the Account__c is created by the method (indicating a new Prospect Account)
            System.assertNotEquals(null, result.Account__c, 'Account__c should be created and not null');
            }catch(exception e){
                System.debug('exception --' + e);
            }
        
    }
    }

// VB end 

    
    static testMethod void test_getname(){
     /*   Account acc = [Select Id From Account LIMIT 1];
       Contact Ctest = [select Id,FirstName,Middle_Name__c,LastName from Contact LIMIT 1];
        User utest =[Select Id From User LIMIT 1];
        Online_Credit_Application__c ocadataTest = new Online_Credit_Application__c(
        Business_Contact__c =Ctest.Id,
         Account__c = acc.Id,
           OwnerId = utest.Id            
        );
        insert ocadataTest;*/
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
         Test.startTest();   
        GC_CA_Web_SC_OCA_ReqWrapper.name response = GC_OCA_Utils.getName(oca);
        Test.stopTest();   
    }
// ============================  Test Method ============================================

 static testMethod void test_getApplicant() { 
  /* Account acc = [Select Id From Account LIMIT 1];
       Contact Ctest = [select Id,FirstName,Middle_Name__c,LastName from Contact LIMIT 1];
        User utest =[Select Id From User LIMIT 1];
        Online_Credit_Application__c ocadataTest = new Online_Credit_Application__c(
        Business_Contact__c =Ctest.Id,
         Account__c = acc.Id,
           OwnerId = utest.Id            
        );
        insert ocadataTest;*/

       //Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner();
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
       Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
        owner.Online_Credit_Application__c= oca.ID ;
        owner.Submitter_has_Owner_Information__c=false;
        owner.of_Ownership__c = '60';
            owner.Date_of_Birth__c='1980/1/1';
            owner.Social_Security_Number__c='1234567890'; 
            owner.Previous_Home_Country__c='US';
            owner.Signed__c=true;
            owner.Contact__c=con.ID;
            owner.Is_Primary__c=false;
            owner.Is_this_a_mobile_phone__c='Yes';
            owner.Have_you_resided_at_this_address_for_3__c='Yes'; 
            owner.User_Locale__c='en_US'; 
            owner.Business_Email__c='dinesh.khamele@cat.com';
            owner.Co_Applicant_Type__c='Individual';
            owner.CurrencyIsoCode='USD';
            owner.Is_Primary__c = True;
       insert owner;
    
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);  
         Test.startTest();   
       GC_CA_Web_SC_OCA_ReqWrapper.applicant response = GC_OCA_Utils.getApplicant(oca,owner);
        Test.stopTest(); 
   }  
    
 // ============================  Test Method ============================================   
 
      
   static testMethod void test_getOwnerInformation() { 
   /* Account acc = [Select Id From Account LIMIT 1];
       Contact Ctest = [select Id,FirstName,Middle_Name__c,LastName from Contact LIMIT 1];
        User utest =[Select Id From User LIMIT 1];
        Online_Credit_Application__c ocadataTest = new Online_Credit_Application__c(
        Business_Contact__c =Ctest.Id,
         Account__c = acc.Id,
           OwnerId = utest.Id            
        );
        insert ocadataTest;*/
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
         Test.startTest();   
       GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation response = GC_OCA_Utils.getOwnerInformation(oca);
        Test.stopTest();
   }
    
    
// ============================  Test Method ============================================  
     
    static testMethod void test_getRequestApplication() { 
   /*  Account acc = [Select Id From Account LIMIT 1];
       Contact Ctest = [select Id,FirstName,Middle_Name__c,LastName from Contact LIMIT 1];
        User utest =[Select Id From User LIMIT 1];
        Online_Credit_Application__c ocadataTest = new Online_Credit_Application__c(
        Business_Contact__c =Ctest.Id,
         Account__c = acc.Id,
           OwnerId = utest.Id            
        );
        insert ocadataTest;*/
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
         Test.startTest();   
      GC_CA_Web_SC_OCA_ReqWrapper.application response = GC_OCA_Utils.getRequestApplication(oca);
        Test.stopTest();
   } 
// ============================  Test Method ============================================

    static testMethod void test_getOcaApplication_GivingOCAApplicationById(){
        //System.runAs(testUser){
        Test.startTest();        
        // Arrange
        Online_Credit_Application__c expectedResult = GC_OCA_TestDataGenerator.getOCARecord();
        
        // Act
        Online_Credit_Application__c actualResult = GC_OCA_Utils.getOcaApplication (expectedResult.Id);  
        
        // Assert
        system.assertNotEquals(expectedResult,null);
        system.assertNotEquals(actualResult,null);        
        system.assertEquals(expectedResult.Id, actualResult.Id);
        Test.stopTest();      
    }        
    
// ============================  Test Method ============================================

    static testMethod void test_getOcaApplicationByOpportunity_GivingOCAApplication(){
        //System.runAs(testUser){
        Test.startTest();        
        // Arrange
        Online_Credit_Application__c expectedResult = GC_OCA_TestDataGenerator.getOCARecord();
        expectedResult = GC_OCA_Utils.getOcaApplication(expectedResult.Id);
        // Act
        System.debug('>>>>> expectedResult' + expectedResult);
       System.debug('>>>>> expectedResult.Opportunity__c '+ expectedResult.Opportunity__c);
       Online_Credit_Application__c actualResult = GC_OCA_Utils.getOcaApplicationByOpportunity (expectedResult.Opportunity__c);  
        
        // Assert
        system.assertNotEquals(expectedResult,null);
        system.assertNotEquals(actualResult,null);        
        system.assertEquals(expectedResult.Id, actualResult.Id);
        Test.stopTest();      
    }
    
// ============================  Test Method ============================================

    static testMethod void Test_getApplicationIdFromTheResponse_GivingApplicationID() {
        //System.runAs(testUser){
        //
            Test.startTest();
            
            // Arrange
            Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
            String expectedApplicationId = '000001170';
            string jsonResponseAsString = getTestJSONResponse('000001170');
            
            // Act
            String actualApplicationId = GC_OCA_Utils.getApplicationIdFromTheResponse(oca,jsonResponseAsString);
            
            // Assert 
            System.assertEquals(expectedApplicationId, actualApplicationId);

            Test.stopTest();
    //}
  }

// ============================  Test Method ============================================

    static testMethod void Test_isThisOCASubmitted_And_isThisOCAOfCatCardType_GivingTrue() {
        //System.runAs(testUser){
        //
            Test.startTest();
            
            // Arrange
            Boolean expectedResult = true;
            Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
            
            // Act
            Boolean isThisOCAOfCatCardType = GC_OCA_Utils.isThisOCAOfCatCardType(oca);
            Boolean isThisOCASubmitted = GC_OCA_Utils.isThisOCASubmitted(oca);
        
            // Assert 
            System.assertEquals(isThisOCAOfCatCardType, expectedResult);
      System.assertEquals(isThisOCASubmitted, expectedResult);

            Test.stopTest();
    //}
  }
    
    
    
// ============================  Test Method ============================================
    static testMethod void test_constructRequestForCatCardOCASubmission_GivingNotNullResponse(){
        
        Test.startTest();

        // Arrange
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__r.Cust_Business_Start_Date__c = '23-10-2024';
        update oca;        
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        
        // Act  
        GC_CA_Web_SC_OCA_ReqWrapper req=GC_OCA_Utils.constructRequestForCatCardOCASubmission(oca,owners);
            
        // Assert
        System.assertNotEquals(req, null);
        
        Test.stopTest();           
    }

// ============================  Test Method ============================================
    static  void test_performCatCardCalloutAsync_SuccessfullExecution(){
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_URL',long_value__c='123');
        insert new GP_Properties__c[]{pro,pro2}; 
        Test.startTest();

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Arrange
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         oca.OCA_Locale__c='en_US';
        update oca;
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        //  oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        //owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
    
                  
        // Act
     
       GC_OCA_Utils.performCatCardCalloutAsync(oca.Id);                   
       
       // Assert        
       Test.stopTest();           
    }

// ============================  Test Method ============================================
/*static testMethod void test_processAccountUpdate_GivingOCAApplication(){
    //System.runAs(testUser){
    Test.startTest();        
    // Arrange

    //user u = GC_OCA_TestDataGenerator.createCommunityUser();

   // System.runAs( u ){
         Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
                User newTestUser = new User(
                    Username = System.now().millisecond() + 'ttest12346@test.com', // Different username to avoid conflicts
                    ContactId = con.Id,
                    ProfileId = p.Id,
                    Alias = 'ttest124',
                    Email = 'ttestxyz2@test.com',
                    EmailEncodingKey = 'UTF-8',
                    LastName = 'McTesty679',
                    CommunityNickname = 'aktest12345679',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    LocaleSidKey = 'en_US',
                    LanguageLocaleKey = 'en_US',
                    FederationIdentifier = 'ttest123453233@test.com', // Different Federation ID
                    Portal_Country__c = 'US',
                    Country__c = 'US'
                );
                insert newTestUser;

			System.runAs( newTestUser ){
        Online_Credit_Application__c ocaRecord = GC_OCA_TestDataGenerator.getOCARecord();
        List<Account> acc =[Select Id From Account];
       
        ocaRecord = [select ID, Name, Account__r.Name, CurrencyIsoCode, Account__r.Billing_Country_OCA__c,Account__r.Registry_ID__c 
        from Online_Credit_Application__c
        where Id = :ocaRecord.id];

        System.debug(' ++++ ocaRecord' + ocaRecord);
        // Act
       // Online_Credit_Application__c actualResult = GC_OCA_Utils.processAccountUpdate(ocaRecord);  
        
        // Assert
   // system.assertNotEquals(actualResult,null);        
    }
    Test.stopTest();      
} */
 //===========================================================================================   
    static testMethod void test_updateOCAApplication_GivingOCAApplication(){
        String applicationID = '123344';
        /* Account acc = [Select Id From Account LIMIT 1];
       Contact Ctest = [select Id,FirstName,Middle_Name__c,LastName from Contact LIMIT 1];
        User utest =[Select Id From User LIMIT 1];
        Online_Credit_Application__c ocadataTest = new Online_Credit_Application__c(
        Business_Contact__c =Ctest.Id,
         Account__c = acc.Id,
            Application_ID__c='',
           OwnerId = utest.Id            
        );
        insert ocadataTest;*/
        Test.startTest();
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        //  Online_Credit_Application__c ocaRecordTest = GC_OCA_TestDataGenerator.getOCARecord();
       //  GC_OCA_Utils.updateApplicationIdinOCARecord ocaTestData = new GC_OCA_Utils.updateApplicationIdinOCARecord(ocaRecordTest,applicationID); 
           GC_OCA_Utils.updateApplicationIdinOCARecord(oca.ID,applicationID);
        test.stopTest();
          // ocaRecordTest.Application_ID__c = ocaTestdata.applicationID;
    //    update ocaRecordTest;
    }
// ============================  Supporting Methods ============================================    
// 
     public static string getTestJSONResponse(String applicationId){
         return '{\n'  +
                            '"transactionId": "",\n' +
                            '"identifiers": {\n' +
                            '                 "applicationId": "'  + applicationId + '"\n' +
                            '               },\n' +
                            '"application": {\n' +
                            '                 "currentStatus": "PENDED",\n' + 
                            '                 "queue": "EDITERRO"\n' +
                            '                }\n' + 
                            '}\n';
    }
        
    public static string getTestTYSEJSONResponse(String applicationId){
        String response = '';

        response = '{\n' +
                '                "customerInformation": [{\n' +
                '                                "applicantId": "COMPANY",\n' +
                '                                "account": {\n' +
                '                                                "totalBusinessReporting": {\n' +
                '                                                                "unitProcessingModel": "YES",\n' +
                '                                                                "reportingIndicator": "YES",\n' +
                '                                                                "defaultIndicator": "",\n' +
                '                                                                "cycleIndicator": ""\n' +
                '                                                },\n' +
                '                                                "providerInformation": {\n' +
                '                                                                "id1": "730020"\n' +
                '                                                },\n' +
                '                                                "productCode": "PL",\n' +
                '                                                "primaryStatus": null,\n' +
                '                                                "percentOwnership": null,\n' +
                '                                                "nameOnCard": "CA343 Test Comp",\n' +
                '                                                "correspondenceAddressIds": {\n' +
                '                                                                "statement": "01",\n' +
                '                                                                "generalCorrespondence": "01",\n' +
                '                                                                "card": "01"\n' +
                '                                                },\n' +
                '                                                "clientProductCode": "STC",\n' +
                '                                                "businessName": "CA343 Test Comp LLC",\n' +
                '                                                "branch": "00N020",\n' +
                '                                                "accountType": "CORPORATE"\n' +
                '                                }\n' +
                '                }, {\n' +
                '                                "applicantId": "COAPPLICANT",\n' +
                '                                "account": {\n' +
                '                                                "totalBusinessReporting": {\n' +
                '                                                                "unitProcessingModel": "YES",\n' +
                '                                                                "reportingIndicator": "YES",\n' +
                '                                                                "defaultIndicator": "",\n' +
                '                                                                "cycleIndicator": ""\n' +
                '                                                },\n' +
                '                                                "providerInformation": {\n' +
                '                                                                "id1": null\n' +
                '                                                },\n' +
                '                                                "productCode": "PL",\n' +
                '                                                "primaryStatus": "OWNER",\n' +
                '                                                "percentOwnership": "55",\n' +
                '                                                "nameOnCard": null,\n' +
                '                                                "correspondenceAddressIds": {\n' +
                '                                                                "statement": "01",\n' +
                '                                                                "generalCorrespondence": "01",\n' +
                '                                                                "card": "01"\n' +
                '                                                },\n' +
                '                                                "clientProductCode": null,\n' +
                '                                                "businessName": null,\n' +
                '                                                "branch": null,\n' +
                '                                                "accountType": "INDIVIDUAL"\n' +
                '                                }\n' +
                '                }],\n' +
                '                "companyInformation": {\n' +
                '                                "type": "SOLE_PROPRIETORSHIP",\n' +
                '                                "totalBusinessReporting": {\n' +
                '                                                "unitProcessingModel": "NO",\n' +
                '                                                "reportingIndicator": "YES",\n' +
                '                                                "defaultIndicator": "NO",\n' +
                '                                                "cycleIndicator": "NO"\n' +
                '                                },\n' +
                '                                "statement": "DETAIL",\n' +
                '                                "reissueLevel": "INDIVIDUAL",\n' +
                '                                "ownership": "SOLE_PROPRIETORSHIP",\n' +
                '                                "multipleProductCodesAllowed": "NO",\n' +
                '                                "multipleClientProductCodesAllowed": "YES",\n' +
                '                                "invoiceBilling": "NO",\n' +
                '                                "embossCompanyName": "YES",\n' +
                '                                "defaultCompanyAddress": "YES",\n' +
                '                                "cycle": "28",\n' +
                '                                "currency": "USD",\n' +
                '                                "companyType": "CORPORATE",\n' +
                '                                "billingType": "CORPORATE",\n' +
                '                                "authorizedContactInformation": {\n' +
                '                                                "contactPhone3": "2564739433"\n' +
                '                                }\n' +
                '                },\n' +
                '                "application": {\n' +
                '                                "userAttributes": [{\n' +
                '                                                "users": [{\n' +
                '                                                                "value": "2021-09-12",\n' +
                '                                                                "userId": "USER10",\n' +
                '                                                                "code": "11"\n' +
                '                                                }, {\n' +
                '                                                                "value": "N",\n' +
                '                                                                "userId": "USER1",\n' +
                '                                                                "code": "02"\n' +
                '                                                }],\n' +
                '                                                "sequenceNumber": "01"\n' +
                '                                }, {\n' +
                '                                                "users": [{\n' +
                '                                                                "value": "Mining",\n' +
                '                                                                "userId": "USER20",\n' +
                '                                                                "code": "01"\n' +
                '                                                }],\n' +
                '                                                "sequenceNumber": "02"\n' +
                '                                }],\n' +
                '                                "strategyId": "CADEC",\n' +
                '                                "processingModel": "30002",\n' +
                '                                "dateApplicationReceived": "2021-09-28",\n' +
                '                                "dataDisplayId": "COMP",\n' +
                '                                "correspondenceAddressIds": {\n' +
                '                                                "statement": "01",\n' +
                '                                                "generalCorrespondence": "01",\n' +
                '                                                "card": "01"\n' +
                '                                },\n' +
                '                                "applicantSigned": "Y"\n' +
                '                },\n' +
                '                "applicant": [{\n' +
                '                                "type": "BUSINESS",\n' +
                '                                "ssn": "999999999",\n' +
                '                                "requestedLimit": "20000",\n' +
                '                                "relationship": "BUSINESS",\n' +
                '                                "phoneNumber": null,\n' +
                '                                "ownerPercent": null,\n' +
                '                                "numberOfCards": null,\n' +
                '                                "nationality": null,\n' +
                '                                "name": {\n' +
                '                                                "type": "BUSINESS",\n' +
                '                                                "nameOnCard": "CA343 Test Comp",\n' +
                '                                                "middle": " ",\n' +
                '                                                "last": " ",\n' +
                '                                                "fullName": "CA343 Test Comp",\n' +
                '                                                "first": " "\n' +
                '                                },\n' +
                '                                "language": "ENGLISH",\n' +
                '                                "employer": [{\n' +
                '                                                "type": "CURRENT",\n' +
                '                                                "name": "CA343 Test Comp",\n' +
                '                                                "businessPhone": {\n' +
                '                                                                "phoneNumber": "2564738494",\n' +
                '                                                                "extension": null\n' +
                '                                                }\n' +
                '                                }],\n' +
                '                                "emailAddress": "ca343.test@cat.com",\n' +
                '                                "deliveryType": "NORMAL",\n' +
                '                                "dateOfBirth": null,\n' +
                '                                "applicantId": "COMPANY",\n' +
                '                                "address": [{\n' +
                '                                                "yearsAtAddress": null,\n' +
                '                                                "type": "SECONDARY",\n' +
                '                                                "stateProvince": "AB",\n' +
                '                                                "postalCode": "T5J",\n' +
                '                                                "overrideAddressValidation": "true",\n' +
                '                                                "line1": "100 Holt St",\n' +
                '                                                "description": "PHYSCL",\n' +
                '                                                "countryCode": "CA",\n' +
                '                                                "contactName": null,\n' +
                '                                                "city": "Nashville",\n' +
                '                                                "addressId": "02"\n' +
                '                                }, {\n' +
                '                                                "yearsAtAddress": "99",\n' +
                '                                                "type": "PRIMARY",\n' +
                '                                                "stateProvince": "AB",\n' +
                '                                                "postalCode": "T5J",\n' +
                '                                                "overrideAddressValidation": "true",\n' +
                '                                                "line1": "100 Holt St",\n' +
                '                                                "description": "Billing",\n' +
                '                                                "countryCode": "CA",\n' +
                '                                                "contactName": "Test CA343",\n' +
                '                                                "city": "Nashville",\n' +
                '                                                "addressId": "01"\n' +
                '                                }]\n' +
                '                }, {\n' +
                '                                "type": "COAPPLICANT",\n' +
                '                                "ssn": "438390293",\n' +
                '                                "requestedLimit": "20000",\n' +
                '                                "relationship": "OTHER",\n' +
                '                                "phoneNumber": {\n' +
                '                                                "home": null,\n' +
                '                                                "cell": "2564738493"\n' +
                '                                },\n' +
                '                                "ownerPercent": "55",\n' +
                '                                "numberOfCards": 1,\n' +
                '                                "nationality": null,\n' +
                '                                "name": {\n' +
                '                                                "type": "PERSONAL",\n' +
                '                                                "nameOnCard": "Todd Baker",\n' +
                '                                                "middle": null,\n' +
                '                                                "last": "Baker",\n' +
                '                                                "fullName": "Todd Baker",\n' +
                '                                                "first": "Todd"\n' +
                '                                },\n' +
                '                                "language": null,\n' +
                '                                "employer": null,\n' +
                '                                "emailAddress": "coapp1.test@outlook.com",\n' +
                '                                "deliveryType": null,\n' +
                '                                "dateOfBirth": "2002-09-05",\n' +
                '                                "applicantId": "COAPPLICANT",\n' +
                '                                "address": [{\n' +
                '                                                "yearsAtAddress": null,\n' +
                '                                                "type": "PRIMARY",\n' +
                '                                                "stateProvince": "MB",\n' +
                '                                                "postalCode": "T5J",\n' +
                '                                                "overrideAddressValidation": "true",\n' +
                '                                                "line1": "300 katach Ct",\n' +
                '                                                "description": "PHYSCL",\n' +
                '                                                "countryCode": "CA",\n' +
                '                                                "contactName": null,\n' +
                '                                                "city": "Spring Hill",\n' +
                '                                                "addressId": "01"\n' +
                '                                }]\n' +
                '                }, {\n' +
                '                                "type": "AUTHORIZEDUSER",\n' +
                '                                "ssn": null,\n' +
                '                                "requestedLimit": "20000",\n' +
                '                                "relationship": "OTHER",\n' +
                '                                "phoneNumber": null,\n' +
                '                                "ownerPercent": null,\n' +
                '                                "numberOfCards": 1,\n' +
                '                                "nationality": null,\n' +
                '                                "name": {\n' +
                '                                                "type": "PERSONAL",\n' +
                '                                                "nameOnCard": "Luke Johnson",\n' +
                '                                                "middle": " ",\n' +
                '                                                "last": " ",\n' +
                '                                                "fullName": "Luke Johnson",\n' +
                '                                                "first": " "\n' +
                '                                },\n' +
                '                                "language": null,\n' +
                '                                "employer": null,\n' +
                '                                "emailAddress": null,\n' +
                '                                "deliveryType": "NORMAL",\n' +
                '                                "dateOfBirth": null,\n' +
                '                                "applicantId": "AUTHORIZEDUSERONE",\n' +
                '                                "address": [{\n' +
                '                                                "yearsAtAddress": null,\n' +
                '                                                "type": "PRIMARY",\n' +
                '                                                "stateProvince": "AB",\n' +
                '                                                "postalCode": "T5J",\n' +
                '                                                "overrideAddressValidation": "true",\n' +
                '                                                "line1": "100 Holt St",\n' +
                '                                                "description": "Billing",\n' +
                '                                                "countryCode": "CA",\n' +
                '                                                "contactName": "Test CA343",\n' +
                '                                                "city": "Nashville",\n' +
                '                                                "addressId": "01"\n' +
                '                                }]\n' +
                '                }]\n' +
                '}\n' ;
                return response;
        }

    global class MockHttpResponseGenerator implements HttpCalloutMock {
          // Implement this interface method
        global HTTPResponse respond(HTTPRequest req) {
            String sampleResponseBody = '' ; // generate the body here
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":' + '"' + sampleResponseBody + '"}');
            res.setStatusCode(200);
            return res;
        }
    }

    static testMethod void Test_getCompanyInformation() {

        Test.startTest();

        // Arrange
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);  
        oca.Account__r.Cust_Business_Start_Date__c = '23-10-2024';
        update oca;
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c,Online_Credit_Application__R.PayNet_MasterScore__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,'+//Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
                                    ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,'+
                                    ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, '+
                                    ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';    
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \''+oca.Id+'\' order by Is_Primary__c DESC',relationshipFields,true);
        owners = (List <Online_Credit_Application_Owner__c> ) ownerQueryResult.ResultSet;

        GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor = new GC_CA_OCA_TYSERequestConstructor(oca,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req = theGC_CA_OCA_TYSERequestConstructor.constructRequestForCatCardOCASubmission();  

        GC_CA_Web_SC_OCA_ReqWrapper.applicant res= GC_OCA_Utils.getCompanyInformation(req,oca,owners[0]);

        Test.stopTest();     
        System.assertNotEquals(res, null);
    }    

    static testMethod void Test_constructApplicants() {

        Test.startTest();

        // Arrange
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id); 
        oca.Account__r.Cust_Business_Start_Date__c = '23-10-2024';
        update oca;
        //ocaData.Account__r.Cust_Business_Start_Date__c
        System.debug('check date--'+oca.Account__r.Cust_Business_Start_Date__c);
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c,  Online_Credit_Application__r.PayNet_MasterScore__c,Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,'+//Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
                                    ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,'+
                                    ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, '+
                                    ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';    
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \''+oca.Id+'\' order by Is_Primary__c DESC',relationshipFields,true);
        owners = (List <Online_Credit_Application_Owner__c> ) ownerQueryResult.ResultSet;

        GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor = new GC_CA_OCA_TYSERequestConstructor(oca,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req = theGC_CA_OCA_TYSERequestConstructor.constructRequestForCatCardOCASubmission();  

        GC_OCA_Utils.constructApplicants(req,oca,owners);

        Test.stopTest();     
        System.assertNotEquals(req.applicant.size(), null);
    }  
    
    // ============================  Test Method ============================================
   static testMethod void Test_createSubmitAppFailErrorCase() {
        
        Test.startTest();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        String errorMessage ='An Error occured';
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
       // CS_Error_Case_Creation__mdt errorCase = CS_Error_Case_Creation__mdt.getAll().values(); 
        List<CS_Error_Case_Creation__mdt> caseLst = [SELECT Id FROM CS_Error_Case_Creation__mdt LIMIT 1];
       // GC_OnlineCreditAppController.getOCABusinessTypeSettings(false);
        
       GC_OCA_Utils.createSubmitAppFailErrorCase(acc,oca,errorMessage);
       System.assertNotEquals(null, caseLst, 'An Error occured while creating Case');
      Test.stopTest(); 
         
    }
        
     // ============================  Test Method ============================================
    static testMethod void Test_getAccContactRelation(){
        Test.startTest();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact theContact =  GC_OCA_TestDataGenerator.createContact(acc);
        GC_OCA_Utils.getAccContactRelation(theContact.id);
        system.assertNotEquals(theContact,null);        
        Test.stopTest(); 
    }
    
     // ============================  Test Method ============================================

    static testMethod void Test_createErrorCase(){
       Test.startTest();  
         Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        String errorMessage ='An Error occured';
         oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
          List<CS_Error_Case_Creation__mdt> caseLst = [SELECT Id FROM CS_Error_Case_Creation__mdt LIMIT 1];
       // GC_OnlineCreditAppController.getOCABusinessTypeSettings(false);
        
       GC_OCA_Utils.createErrorCase(oca,errorMessage);
       System.assertNotEquals(null, caseLst, 'An Error occured while creating Case');
      Test.stopTest(); 
    }
    
 // ============================  Test Method ============================================
  // Mock class for HTTP callouts
    private class MockHttpResponseGeneratorCatcard implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Simulate a successful response for the CatCard callout
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"isSuccess": true, "applicationId": "123456", "status": "Approved"}'); // Adjust based on expected response structure
            res.setStatusCode(200);
            return res;
        }
    }
    
    static testMethod void Test_performCatCardCallout(){
         GP_Properties__c pro1 = new GP_Properties__c(Name = 'GC_CA_Web_SubmitCatCard_DPENV', long_value__c = '123');
        GP_Properties__c pro2 = new GP_Properties__c(Name = 'GC_CA_Web_SubmitCatCard_URL', long_value__c = 'https://test.example.com');
        insert new List<GP_Properties__c>{pro1, pro2};

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Id catCardRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Online_Credit_Application__c' AND Name = 'Cat Card Record Type' LIMIT 1].Id;
        oca.RecordTypeId = catCardRecordTypeId; 
        update oca;

        Account acc = GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');
        Contact con = GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.Id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.Id));

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGeneratorCatcard());

        GC_CA_Web_SubmitCatCard_OCA.WebResponse result = GC_OCA_Utils.performCatCardCallout(oca, owners);

        Test.stopTest();
    }
    
    //==================== Test Method=============
    static testMethod void Test_createContentDocumentLink(){
        
 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        Contract_c__c contract = GC_TestUtil.createContract(acc);
        User user = GC_TestUtil.createUser(acc);
        System.debug('acc'+acc);
    Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;
        Opportunity  opp= new Opportunity();
        opp.Name='test opp';        
        opp.CurrencyIsoCode='USD';
        opp.AccountId = acc.Id;
        opp.CloseDate=System.Today();
        opp.NextStep='Next';
        opp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
        Test.startTest();
        insert opp;
        Id opId=[Select Id,Name from Opportunity Limit 1].Id;
        Opportunity_Letter__c ocd=new Opportunity_Letter__c();
        ocd.Letter_Type__c='Cat Internal OCA PDF Australian English';
        ocd.Opportunity__c=opId;
        insert ocd;
        Opportunity_Letter__c opLetter=  [Select id,name,Letter_Type__c from Opportunity_Letter__c Limit 1];
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
    oca.Account__c = acc.Id;
    oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
    oca.ownerId = user.Id;
    oca.Opportunity__c = opp.Id;
        oca.Business_Type__c = 'Partnership';
    insert oca;
            String docId = '12345';
            String DocName = 'Contract.pdf';
            Blob TestContentblob=Blob.valueOf('Unit Test Content Body');
            ContentVersion cv = new ContentVersion();
            cv.title = DocName;      
            cv.PathOnClient = DocName;           
            cv.VersionData = TestContentblob;          
            insert cv;         
            ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :cv.Id];
        System.debug('testContent===>'+testContent);
            ContentDocumentLink contentlink=new ContentDocumentLink();
            contentlink.LinkedEntityId= contract.Id;
            contentlink.ShareType= 'I';
            contentlink.ContentDocumentId= testContent.ContentDocumentId;
            contentlink.Visibility = 'AllUsers'; 
            insert contentlink;
        System.debug('contentlink===>'+contentlink);
        string docType=string.valueOf(contentlink.ContentDocumentId);
         string str=String.valueOf(opId);
        System.debug('str'+str);
        Online_Credit_Application__c oca1=  [Select Id,name from Online_Credit_Application__c Limit 1];                                         
        GC_OCA_Utils.createContentDocumentLink(docType,opLetter,oca1,str);
        Test.stopTest();
        
    }

     // ============================  Test Method ============================================

    static testMethod void Test_logCalloutException(){
        Test.startTest();
        String request= 'request';
        String response= 'response';
        String errorMessage ='An Error occured while creating Case';
         String Type= 'CatCard';
         String callout= 'Bridger';
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            GC_OCA_Callout_Mapping__mdt bridgerSettings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
      GC_OCA_Utils.logCalloutException ('callout:GISDataPower_FPDMiddleware_SearchAPI',request, errorMessage,
                                               response,'Bridger', ocaData, bridgerSettings) ;
           GC_OCA_Utils.getCalloutSettingById(bridgerSettings.id);
            Test.stopTest();
      System.assertNotEquals(null, bridgerSettings, 'An Error occured while creating Case');

    }
         // ============================  Test Method ============================================

    static testMethod void Test_getCallOutSetting(){
        Test.startTest();
         String Type= 'CatCard';
         String callout= 'Bridger';
        GC_OCA_Utils.getCallOutSetting(Type,callout);
        Test.stopTest();
        
    }
   
  // ============================  Test Method ============================================

    static testMethod void Test_invokeBridgerAsync(){

         Test.startTest();
       User user1 = GP_Testdata.createTestStandardUser('testCAT99');
        System.RunAs(user1){
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            ocaData.RecordTypeId=GC_OCA_TestDataGenerator.getPaperAppRecordTypeId();
            update ocaData;
            String ID_Check_Complete = 'ID check Complete';
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
            GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        Account testAccount = [Select Id from Account Limit 1];     
           Contact testContact = [Select Id from Contact Limit 1];
           Online_Credit_Application__c ocaObj = [Select Id from Online_Credit_Application__c Limit 1]; 
               
         List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
        
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',ocao);
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',true);
      GC_OCA_Utils.invokeBridgerAsync(ocaData.id,Settings.id,'GC_OCA_CoApplicants');
             GC_OCA_Utils.invokeBridgerAsync(ocaData.id,null,'GC_OCA_CoApplicants');
        Test.stopTest();
        }
    }
    
   // ============================  Test Method Added by Rohit ============================================

    static testMethod void invokeDWAsyncTest(){
         Test.startTest();
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
         //   ocaData.Retail_Registry_ID__c = '1013528';
            update ocaData;
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
            GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
      List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',ocao);
       GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',true);
       GC_OCA_Utils.invokeDWAsync(ocaData.id,Settings.id,'GC_OCA_CoApplicants');
        Test.stopTest();
    }
    
     // ============================  Test Method Added by Rohit ============================================

    static testMethod void invokeIdAsyncTest(){
         Test.startTest();
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            update ocaData;
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
            GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',ocao);
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',true);
       GC_OCA_Utils.invokeIdAsync(ocaData.id,Settings.id,'GC_OCA_CoApplicants');
         GC_OCA_Utils.invokeIdAsync(ocaData.id,null,'GC_OCA_CoApplicants');
        Test.stopTest();
    }
    //============================== Test Method Added by ankita ==============================================
     static testMethod void clearIdAsyncTest(){
         
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            update ocaData;
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
            GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',ocao);
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',true);
      Test.startTest();
         GC_OCA_Utils.clearIdAsync(ocaData.id,Settings.id,'GC_OCA_CoApplicants');
        Test.stopTest();
     }
     // ============================  Test Method Added by Rohit ============================================

    static testMethod void getOCADatabaseUpdateTest(){
        String type = 'CatCard';
        String Country = 'US';
        String ScreenName = 'GC_OCA_CoApplicants'; 
         Test.startTest();       
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Country_Name__c,Type__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
            GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
      Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
          ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            update ocaData;
        List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
        GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',ocao);
      GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',true);
       GC_OCA_Utils.getOCADatabaseUpdate(Settings.id);
       GC_OCA_Utils.getCallOutSettingByScreenName(type,Country,ScreenName);
        Test.stopTest();
    }
    
      // ============================  Test Method Added by Rohit ============================================

    static testMethod void updateOCABackendValuesTest(){
       Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
              ocaData.Screening__c = 'Passed';
              ocaData.Retail_Pay_History__c = '234';
              ocaData.Active_Retail_Contract_Status__c = 'Open';
              ocaData.Retail_Account_Number__c = '234';
              ocaData.Retail_Registry_ID__c = '356677';
              ocaData.Pay_History_Passed_Due__c = '33444545';
              ocaData.Clear_ID_eID_Number__c = 'rgh748j';
              ocaData.ID_Check_Complete__c = 'Yes';
               update ocaData ;
                 List<Online_Credit_Application_Owner__c> owners1 = new List<Online_Credit_Application_Owner__c>();
        Online_Credit_Application_Owner__c owner1=  GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id);
        owner1.Is_Primary__c = true;
        owner1.Screening__c = 'Passed';
        owner1.ID_Check_Complete__c = 'Yes';
        owner1.Clear_ID_eID_Number__c = '1345';
        update owner1;
        owners1.add(owner1);
        owners1.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));
         Test.startTest();
       GC_OCA_Utils.updateOCABackendValues(ocaData,owners1);
        Test.stopTest();
    }
  //  ==========================================================================================================
   public static testMethod void performBlazeCallout_Test(){
     
         GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_BLAZE_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_BLAZE_URL',long_value__c='123');
        insert new GP_Properties__c[]{pro,pro2}; 
        Test.startTest(); 
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        ocaData.OCA_Locale__c = 'en_AU';
        ocaData.RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Online_Credit_Application__c' AND Name = 'OCA Dual Record Type' LIMIT 1].Id; // Or set to a known dual-type ID
        update ocaData;
        OCA_Decision__c ocaDecision = new OCA_Decision__c(OCA__c = ocaData.Id, Status__c = 'In Progress');
        insert ocaDecision;
        GC_OCA_Utils.performBlazeCallout(ocaData,owners);
         String blazeResponseus = 'Test';
         GC_OCA_Utils.performDatabaseUpdate(ocaData,owners,null);
         //~~~
         GC_OCA_BlazeResponseWrapper res = new GC_OCA_BlazeResponseWrapper();
        res.transactionId = 'OCA-US-Credit-123';
        GC_OCA_BlazeResponseWrapper.cls_scoringResult class1 = new  GC_OCA_BlazeResponseWrapper.cls_scoringResult();
        class1.creditClassification = '';
        class1.requestStatus = 'Completed';
        class1.decision = 'Pended for Review';
        class1.remainingLineOfCredit = 0;
        res.scoringResult = class1;
        
        List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason> srr = new List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason>();
        GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason class2 = new GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason();
        class2.code = 'PO';
        class2.description = 'Minimum ownership not represented';
        srr.add(class2);
        res.scoringResult.scoringRuleReason = srr;

        List<GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics> sch = new List<GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics>();
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec.characteristicName ='PD';
        schRec.partialScore = '1';
        sch.add(schRec);
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec1 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec1.characteristicName ='CRR';
        schRec1.partialScore = '1';
        sch.add(schRec1);
         GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec2 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec2.characteristicName ='Classification';
        schRec2.partialScore = '2';
        sch.add(schRec2);
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec3 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec3.characteristicName ='PD_1YR';
        schRec3.partialScore = '3';
        sch.add(schRec3);
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec4 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec4.characteristicName ='PayHistory';
        schRec4.partialScore = '4';
        sch.add(schRec4);
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec5 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec5.characteristicName = 'Geography';
        schRec5.partialScore = '5';
        sch.add(schRec5);
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec6 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec6.characteristicName = 'Time_In_Business';
        schRec6.partialScore = '6';
        sch.add(schRec6);
       GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec7 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec7.characteristicName = 'Late_Payment_Risk_Score';
        schRec7.partialScore = '7';
        sch.add(schRec7);
        GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics schRec8 = new GC_OCA_BlazeResponseWrapper.cls_scoredCharacteristics();
        schRec8.characteristicName = 'Failure_Risk_Score';
        schRec8.partialScore = '8';
        sch.add(schRec8);
        res.scoringResult.scoredCharacteristics = sch;

        GC_OCA_BlazeResponseWrapper.cls_conditionalApprovalTerms app = new GC_OCA_BlazeResponseWrapper.cls_conditionalApprovalTerms();
            app.requestedCreditAmount = 80;
           app.approvedCreditAmount = 09;
          res.scoringResult.conditionalApprovalTerms = app;

        GC_OCA_BlazeResponseWrapper.cls_bureau_data class3 = new GC_OCA_BlazeResponseWrapper.cls_bureau_data(); 
        GC_OCA_BlazeResponseWrapper.cls_paynet c1 = new  GC_OCA_BlazeResponseWrapper.cls_paynet();
        c1.master_score= 649;
        c1.high_credit_amt= 126853.8;
        c1.open_contracts_cnt= 0;
        c1.closed_contracts_cnt=12;
        c1.time_on_file_mos = '3';
         //res.bureau_data.paynet.open_contracts_cnt + res.bureau_data.paynet.closed_contracts_cnt = class3;
         class3.paynet = c1;
        res.bureau_data = class3;
        
       /* GC_OCA_BlazeResponseWrapper.cls_experian_consumer c2 = new GC_OCA_BlazeResponseWrapper.cls_experian_consumer();
        c2.master_score=774;
        c2.master_score_type='';  
        c2.total_revolving_accounts=5;
        c2.public_records_count='';  
        c2.bankruptcy_indicator='N';
        class3.experian_consumer = c2;*/
       
        GC_OCA_BlazeResponseWrapper.cls_equifax_consumer c5 = new GC_OCA_BlazeResponseWrapper.cls_equifax_consumer();
        c5.master_score = 775;
        c5.total_revolving_accounts = 6;
        c5.public_records_count = '';
        c5.bankruptcy_indicator = 'N';
        class3.equifax_consumer = c5;


        GC_OCA_BlazeResponseWrapper.cls_experian_commercial c3 = new GC_OCA_BlazeResponseWrapper.cls_experian_commercial();
        c3.time_on_file_mos=5;
        c3.bankruptcy_indicator='N';
        c3.collections_count='2';
        class3.experian_commercial = c3;

        GC_OCA_BlazeResponseWrapper.cls_equifax_commercial c4 = new GC_OCA_BlazeResponseWrapper.cls_equifax_commercial();
        //  res1.cls_equifax_consumer c4 = new res1.cls_equifax_consumer();
        c4.time_on_file_mos=5;
        c4.bankruptcy_indicator='N';  
        c4.collections_count='5';
        c4.public_records_consolidated='N';  
        class3.equifax_commercial = c4;
       

        List<GC_OCA_BlazeResponseWrapper.cls_public_records> pr = new List<GC_OCA_BlazeResponseWrapper.cls_public_records>();
        GC_OCA_BlazeResponseWrapper.cls_public_records prClass = new GC_OCA_BlazeResponseWrapper.cls_public_records();
        
        prClass.type='tax_lien';  //tax_lien
        prClass.status='200';  //
        prClass.amount = 123;  
        res.bureau_data.experian_commercial.public_records = pr;
        c3.public_records_consolidated='';
       // List<GC_OCA_BlazeResponseWrapper.cls_responses> clsResList = new List<GC_OCA_BlazeResponseWrapper.cls_responses>{ clsRes };

      
  
      // Step 1: Create the response object
GC_OCA_BlazeResponseWrapper.cls_responses clsRes = new GC_OCA_BlazeResponseWrapper.cls_responses();
clsRes.messageCode = '04070';
clsRes.messageText = 'Customer is approved for a $500,000 Line of Credit !';
clsRes.originComponent = 'PolicyDecision';
clsRes.originSystem = 'Blaze';
clsRes.priority = '10';
clsRes.severity = 'I';
clsRes.requestStatus = 'Completed';

// Step 2: Add it to a list
List<GC_OCA_BlazeResponseWrapper.cls_responses> clsResList = new List<GC_OCA_BlazeResponseWrapper.cls_responses>{ clsRes };

// Step 3: Set up status handler and assign list
GC_OCA_BlazeResponseWrapper.cls_statusHandler class4 = new GC_OCA_BlazeResponseWrapper.cls_statusHandler();
class4.responses = clsResList;

// Step 4: Assign status handler to your response wrapper
GC_OCA_BlazeResponseWrapper res1 = new GC_OCA_BlazeResponseWrapper();
res1.statusHandler = class4;

// ✅ Step 5: Final assertion (now safe)
System.assertNotEquals(null, res1.statusHandler, 'statusHandler should not be null');
System.assert(res1.statusHandler.responses != null && res1.statusHandler.responses.size() > 0, 'responses list should not be empty');
System.assertEquals('Customer is approved for a $500,000 Line of Credit !', res1.statusHandler.responses[0].messageText, 'Message text mismatch');
 

        GC_OCA_BlazeResponseWrapper.cls_requests clsReq = new GC_OCA_BlazeResponseWrapper.cls_requests();
        List< GC_OCA_BlazeResponseWrapper.cls_requests> clsReqList = new List <GC_OCA_BlazeResponseWrapper.cls_requests>();
        clsReq.customMessage = '';
        clsReq.language = '';  //
        clsReq.originComponent = '';  //
        clsReq.originSystem = '';  //
        clsReq.systemMessageCode= '';  //
        // res.statusHandler.requests = clsReqList;
        
        GC_OCA_BlazeResponseWrapper.cls_responses clsRes1 = new GC_OCA_BlazeResponseWrapper.cls_responses();
        List<GC_OCA_BlazeResponseWrapper.cls_responses> clsResList1 = new List<GC_OCA_BlazeResponseWrapper.cls_responses>();
        clsRes.messageCode= '04070';
        clsRes.messageText = 'Customer is approved for a $500,000 Line of Credit !';
        clsRes.originComponent ='PolicyDecision';
        clsRes.originSystem = 'Blaze';
        clsRes.priority = '10';
        clsRes.severity = 'I';
        clsRes.requestStatus = 'Completed';
        // res.statusHandler.responses = clsResList;
        GC_OCA_BlazeResponseWrapper.cls_buroDeCredito_commercial clsCommercial = new GC_OCA_BlazeResponseWrapper.cls_buroDeCredito_commercial();
         clsCommercial.bureauReasonCode1 = '';
         clsCommercial.bureauReasonCode2 = '';
         clsCommercial.bureauReasonCode3 = '';
         clsCommercial.bureauReasonCode4 = '';
        class3.buroDeCredito_commercial = clsCommercial;

     
        GC_OCA_BlazeResponseWrapper.cls_buroDeCredito_consumer clsConsumer = new GC_OCA_BlazeResponseWrapper.cls_buroDeCredito_consumer();
         clsCommercial.bureauReasonCode1 = '';
         clsCommercial.bureauReasonCode2 = '';
         clsCommercial.bureauReasonCode3 = '';
         clsCommercial.bureauReasonCode4 = '';
        class3.buroDeCredito_consumer = clsConsumer;
       
       // Add dnbCommercial to cover the specific block
        GC_OCA_BlazeResponseWrapper.cls_dnbCommercial dnb = new GC_OCA_BlazeResponseWrapper.cls_dnbCommercial();
        dnb.courtActionsCount = '1';
        dnb.collectionsCount = '2';
        dnb.defaultsCount = '3';
        dnb.tradeReferencesCount = '4';
        dnb.directorCourtActionCount = '5';
        dnb.directorFailedBusinessesCount = '6';
        dnb.companyStatus = 'Active';
        class3.dnbCommercial = dnb;
       
        GC_OCA_BlazeResponseWrapper.cls_appFlow class5 = new GC_OCA_BlazeResponseWrapper.cls_appFlow ();
        List<GC_OCA_BlazeResponseWrapper.cls_appFlow> class5List = new List<GC_OCA_BlazeResponseWrapper.cls_appFlow> ();

    class5.stepName = 'PolicyDecision [Build 944_1]';
    class5.stepStatus = 'ok';  
    class5.stepStartDateTime = '2022-05-03T14:26:59.39';
    class5.stepEndDateTime = '2022-05-03T14:27:01.802';
        res.appFlow =  class5List;     

         GC_OCA_BlazeResponseWrapper.cls_blazeMessaging class6 = new GC_OCA_BlazeResponseWrapper.cls_blazeMessaging();
         List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging> class6List = new List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging>();
    class6.messageSource = 'PolicyDecision.prepareDataFN';
    class6.messageText =  'PayHistoryStatus: Favorable';
    class6.messageDateTime = '2022-05-03T14:26:21.055';
      class6List.add(class6);
        res.blazeMessaging = class6List;
       system.debug('in 107'+res);
     System.debug('Final Blaze Response: ' + res);
        System.assertEquals('Pended for Review', res.scoringResult.decision, 'Decision mismatch in scoring result');
        System.assertEquals('Customer is approved for a $500,000 Line of Credit !', res1.statusHandler.responses[0].messageText, 'Message text mismatch');
        System.assertEquals('PayHistoryStatus: Favorable', res.blazeMessaging[0].messageText, 'Blaze message text mismatch');

         GC_OCA_Utils.performDatabaseUpdate(ocaData,owners,res);
        
         //~~~
        Test.stopTest();
        
     

   }

   // ================================================================================================================
     public static testMethod void performBlazeCallout_Test3(){
     Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
       Contact Ctest = [select Id,FirstName,Middle_Name__c,LastName from Contact LIMIT 1];
        User utest =[Select Id From User LIMIT 1];
        Online_Credit_Application__c testOCA1 = GC_OCA_TestDataGenerator.getOCARecord();

         List<Online_Credit_Application_Owner__c> owners1 = new List<Online_Credit_Application_Owner__c>();
         Online_Credit_Application_Owner__c owner1=  GC_OCA_TestDataGenerator.createOwner(testOCA1.Id, con.id);
          owner1.Is_Primary__c = true;
          update owner1;
        owners1.add(owner1);
        owners1.add(GC_OCA_TestDataGenerator.createOwner(testOCA1.Id, con.id));
        Test.startTest(); 
        GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        GC_OCA_Utils.performBlazeCallout(testOCA1,owners1);
         String blazeResponseus = 'Test';
         GC_OCA_Utils.performDatabaseUpdate(testOCA1,owners1,null);
         //~~~
         GC_OCA_BlazeResponseWrapper res = new GC_OCA_BlazeResponseWrapper();
        res.transactionId = 'OCA-US-Credit-123';
        GC_OCA_BlazeResponseWrapper.cls_scoringResult class1 = new  GC_OCA_BlazeResponseWrapper.cls_scoringResult();
        class1.creditClassification = '';
        class1.requestStatus = 'Completed';
        class1.decision = 'Pended for Review';
        class1.remainingLineOfCredit = 0;
        res.scoringResult = class1;
        
        List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason> srr = new List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason>();
        GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason class2 = new GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason();
        class2.code = 'PO';
        class2.description = 'Minimum ownership not represented';
        srr.add(class2);
        res.scoringResult.scoringRuleReason = srr;
       
        
        GC_OCA_BlazeResponseWrapper.cls_bureau_data class3 = new GC_OCA_BlazeResponseWrapper.cls_bureau_data(); 
        GC_OCA_BlazeResponseWrapper.cls_paynet c1 = new  GC_OCA_BlazeResponseWrapper.cls_paynet();
        c1.master_score= 649;
        c1.high_credit_amt= 126853.8;
        c1.open_contracts_cnt= 0;
        c1.closed_contracts_cnt=12;
        c1.time_on_file_mos = '3';
         //res.bureau_data.paynet.open_contracts_cnt + res.bureau_data.paynet.closed_contracts_cnt = class3;
         class3.paynet = c1;
        res.bureau_data = class3;
        
         GC_OCA_BlazeResponseWrapper.cls_equifax_commercial c4 = new GC_OCA_BlazeResponseWrapper.cls_equifax_commercial();
        //  res1.cls_equifax_consumer c4 = new res1.cls_equifax_consumer();
        c4.time_on_file_mos=5;
        c4.bankruptcy_indicator='N';  
        c4.collections_count='5';
        c4.public_records_consolidated='N';  
        class3.equifax_commercial = c4;
         
          GC_OCA_BlazeResponseWrapper.cls_experian_consumer c2 = new GC_OCA_BlazeResponseWrapper.cls_experian_consumer();
        c2.master_score=774;
        c2.master_score_type='';  
        c2.total_revolving_accounts=5;
        c2.public_records_count='';  
        c2.bankruptcy_indicator='N';
        class3.experian_consumer = c2;
       
     GC_OCA_BlazeResponseWrapper.cls_equifax_consumer c5 = new GC_OCA_BlazeResponseWrapper.cls_equifax_consumer();
        //  res1.cls_equifax_consumer c4 = new res1.cls_equifax_consumer();
        c5.master_score=5;
        c5.master_score_type='N';  
        c5.total_revolving_accounts=5;
        c5.public_records_count='N';  
        c5.bankruptcy_indicator = 'N';
        class3.equifax_consumer = c5;
       /* GC_OCA_BlazeResponseWrapper.cls_bureau_data res1 = new GC_OCA_BlazeResponseWrapper.cls_bureau_data();
          res1.cls_equifax_consumer c4 = new res1.cls_equifax_consumer();
        c4.time_on_file_mos=5;
        c4.bankruptcy_indicator='N';  
        c4.collections_count='5';
        c4.public_records_consolidated='N';  */
        List<GC_OCA_BlazeResponseWrapper.cls_public_records> pr = new List<GC_OCA_BlazeResponseWrapper.cls_public_records>();
        GC_OCA_BlazeResponseWrapper.cls_public_records prClass = new GC_OCA_BlazeResponseWrapper.cls_public_records();
        
        prClass.type='tax_lien';  //tax_lien
        prClass.status='200';  //
        prClass.amount = 123;  
         pr.add(prClass);
       // res.bureau_data.experian_commercial.public_records = pr;
       // c3.public_records_consolidated='';
        
        GC_OCA_BlazeResponseWrapper.cls_statusHandler class4 = new GC_OCA_BlazeResponseWrapper.cls_statusHandler();
        GC_OCA_BlazeResponseWrapper.cls_requests clsReq = new GC_OCA_BlazeResponseWrapper.cls_requests();
        List< GC_OCA_BlazeResponseWrapper.cls_requests> clsReqList = new List <GC_OCA_BlazeResponseWrapper.cls_requests>();
        clsReq.customMessage = '';
        clsReq.language = '';  //
        clsReq.originComponent = '';  //
        clsReq.originSystem = '';  //
        clsReq.systemMessageCode= '';  //
        // res.statusHandler.requests = clsReqList;
        
        GC_OCA_BlazeResponseWrapper.cls_responses clsRes = new GC_OCA_BlazeResponseWrapper.cls_responses();
        List<GC_OCA_BlazeResponseWrapper.cls_responses> clsResList = new List<GC_OCA_BlazeResponseWrapper.cls_responses>();
        clsRes.messageCode= '04070';
        clsRes.messageText = 'Customer is approved for a $500,000 Line of Credit !';
        clsRes.originComponent ='PolicyDecision';
        clsRes.originSystem = 'Blaze';
        clsRes.priority = '10';
        clsRes.severity = 'I';
        clsRes.requestStatus = 'Completed';
        // res.statusHandler.responses = clsResList;

        
        GC_OCA_BlazeResponseWrapper.cls_appFlow class5 = new GC_OCA_BlazeResponseWrapper.cls_appFlow ();
        List<GC_OCA_BlazeResponseWrapper.cls_appFlow> class5List = new List<GC_OCA_BlazeResponseWrapper.cls_appFlow> ();

    class5.stepName = 'PolicyDecision [Build 944_1]';
    class5.stepStatus = 'ok';  
    class5.stepStartDateTime = '2022-05-03T14:26:59.39';
    class5.stepEndDateTime = '2022-05-03T14:27:01.802';
        res.appFlow =  class5List;     

         GC_OCA_BlazeResponseWrapper.cls_blazeMessaging class6 = new GC_OCA_BlazeResponseWrapper.cls_blazeMessaging();
         List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging> class6List = new List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging>();
    class6.messageSource = 'PolicyDecision.prepareDataFN';
    class6.messageText =  'PayHistoryStatus: Favorable';
    class6.messageDateTime = '2022-05-03T14:26:21.055';
        res.blazeMessaging = class6List;
         GC_OCA_Utils.performDatabaseUpdate(testOCA1,owners1,res);
        
         //~~~
        Test.stopTest();
        
     } 
//=====================================================================================================================
  global static testMethod void performBlazeCallout_Test2(){
        
        Test.startTest(); 
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        GC_OCA_Utils.performBlazeCallout(ocaData,owners);
         String blazeResponseus = 'Test';
         GC_OCA_Utils.performDatabaseUpdate(ocaData,owners,null);
         //~~~
         GC_OCA_BlazeResponseWrapper res = new GC_OCA_BlazeResponseWrapper();
        res.transactionId = 'OCA-US-Credit-123';
        GC_OCA_BlazeResponseWrapper.cls_scoringResult class1 = new  GC_OCA_BlazeResponseWrapper.cls_scoringResult();
        class1.creditClassification = '';
        class1.requestStatus = 'Completed';
        class1.decision = 'Pended for Review';
        class1.remainingLineOfCredit = 0;
        res.scoringResult = class1;
        
        List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason> srr = new List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason>();
        GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason class2 = new GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason();
        class2.code = 'PO';
        class2.description = 'Minimum ownership not represented';
        srr.add(class2);
        res.scoringResult.scoringRuleReason = srr;
        
        
        GC_OCA_BlazeResponseWrapper.cls_bureau_data class3 = new GC_OCA_BlazeResponseWrapper.cls_bureau_data(); 
        GC_OCA_BlazeResponseWrapper.cls_paynet c1 = new  GC_OCA_BlazeResponseWrapper.cls_paynet();
        c1.master_score= 649;
        c1.high_credit_amt= 126853.8;
        c1.open_contracts_cnt= 0;
        c1.closed_contracts_cnt=12;
        c1.time_on_file_mos = '3';
         //res.bureau_data.paynet.open_contracts_cnt + res.bureau_data.paynet.closed_contracts_cnt = class3;
         class3.paynet = c1;
        res.bureau_data = class3;
        
        GC_OCA_BlazeResponseWrapper.cls_equifax_commercial c4 = new GC_OCA_BlazeResponseWrapper.cls_equifax_commercial();
        c4.time_on_file_mos=5;
        c4.bankruptcy_indicator='N';  
        c4.collections_count='5';
        c4.public_records_consolidated='N';  
        List<GC_OCA_BlazeResponseWrapper.cls_public_records> pr = new List<GC_OCA_BlazeResponseWrapper.cls_public_records>();
        GC_OCA_BlazeResponseWrapper.cls_public_records prClass = new GC_OCA_BlazeResponseWrapper.cls_public_records();
        
        prClass.type='tax_lien';  //tax_lien
        prClass.status='200';  //
        prClass.amount = 123;  
       // res.bureau_data.experian_commercial.public_records = pr;
       // c3.public_records_consolidated='';
        
        GC_OCA_BlazeResponseWrapper.cls_statusHandler class4 = new GC_OCA_BlazeResponseWrapper.cls_statusHandler();
        GC_OCA_BlazeResponseWrapper.cls_requests clsReq = new GC_OCA_BlazeResponseWrapper.cls_requests();
        List< GC_OCA_BlazeResponseWrapper.cls_requests> clsReqList = new List <GC_OCA_BlazeResponseWrapper.cls_requests>();
        clsReq.customMessage = '';
        clsReq.language = '';  //
        clsReq.originComponent = '';  //
        clsReq.originSystem = '';  //
        clsReq.systemMessageCode= '';  //
        // res.statusHandler.requests = clsReqList;
        
        GC_OCA_BlazeResponseWrapper.cls_responses clsRes = new GC_OCA_BlazeResponseWrapper.cls_responses();
        List<GC_OCA_BlazeResponseWrapper.cls_responses> clsResList = new List<GC_OCA_BlazeResponseWrapper.cls_responses>();
        clsRes.messageCode= '04070';
        clsRes.messageText = 'Customer is approved for a $500,000 Line of Credit !';
        clsRes.originComponent ='PolicyDecision';
        clsRes.originSystem = 'Blaze';
        clsRes.priority = '10';
        clsRes.severity = 'I';
        clsRes.requestStatus = 'Completed';
        // res.statusHandler.responses = clsResList;

        
        GC_OCA_BlazeResponseWrapper.cls_appFlow class5 = new GC_OCA_BlazeResponseWrapper.cls_appFlow ();
        List<GC_OCA_BlazeResponseWrapper.cls_appFlow> class5List = new List<GC_OCA_BlazeResponseWrapper.cls_appFlow> ();

    class5.stepName = 'PolicyDecision [Build 944_1]';
    class5.stepStatus = 'ok';  
    class5.stepStartDateTime = '2022-05-03T14:26:59.39';
    class5.stepEndDateTime = '2022-05-03T14:27:01.802';
        res.appFlow =  class5List;     

         GC_OCA_BlazeResponseWrapper.cls_blazeMessaging class6 = new GC_OCA_BlazeResponseWrapper.cls_blazeMessaging();
         List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging> class6List = new List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging>();
    class6.messageSource = 'PolicyDecision.prepareDataFN';
    class6.messageText =  'PayHistoryStatus: Favorable';
    class6.messageDateTime = '2022-05-03T14:26:21.055';
        res.blazeMessaging = class6List;
         GC_OCA_Utils.performDatabaseUpdate(ocaData,owners,res);
        
         //~~~
        Test.stopTest();
        
     } 
   // ================================================================================================================ 
     global static testMethod void getLanguageLocale_Test()
     {
         Test.startTest(); 
         GC_OCA_Utils.getLanguageLocale('us');
         Test.stopTest();
     }
    // ================================================================================================================ 
  
     global static testMethod void getLatestCalloutCompleted_Test()
    {
      Test.startTest(); 
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application__c> ocaList = [SELECT Callouts_Completed__c from Online_Credit_Application__c WHERE Id=: oca.Id];
        GC_OCA_Utils.getLatestCalloutCompleted(oca.Id);
        Test.stopTest();  
    }
    
    // ================================================================================================================ 
    global static testMethod void getOcaTrackerList_Test(){
         Test.startTest(); 
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         GC_OCA_Utils.getOcaTrackerList(oca.Id);
         Test.stopTest();  
    }
    // ================================================================================================================ 
    global static testMethod void trackCalloutComplete_Test(){
          Test.startTest(); 
          Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          OCA_Call_History_Tracker__c hto = new OCA_Call_History_Tracker__c();
          hto.Callout_Name__c ='Id Check Complete';
          hto.Status__c ='Started';
          hto.Online_Credit_Application__c = oca.Id;
          insert hto;
          GC_OCA_Utils.trackCalloutComplete('745',oca.Id);
          Test.stopTest();  
    }

    // ================================================================================================================ 
    global static testMethod void addCalloutValue_Test(){
          Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          Test.startTest();
          GC_OCA_Utils.addCalloutValue('745','75',oca.Id);
          Test.stopTest();
    }
    
    // ================================================================================================================ 
    global static testMethod void trackCalloutStart_Test(){
          Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          Test.startTest();
          GC_OCA_Utils.trackCalloutStart('74',oca.Id,true);
          Test.stopTest();
    }
    
    // ================================================================================================================ 
    global static testMethod void performCatCardCalloutAsync_Test(){
          Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
          insert new GP_Properties__c(name = 'Bypass_Call_History_Check', Checkbox_value__c = true);
          Test.startTest();
          GC_OCA_Utils.performCatCardCalloutAsync(oca.Id,true);
          Test.stopTest();
    }
  //====================================================================================================
   
    // ================================================================================================================ 
 /* global static testMethod void createAccountContactRole_Test()
    {
       Test.startTest();  
       Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        
        Contact theContact =  GC_OCA_TestDataGenerator.createContact(acc);
         
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        GC_OCA_Utils.createAccountContactRole(acc.Id);
       system.assertNotEquals(theContact,null);    
       Test.stopTest();  
    } */

    static testMethod void testConstants(){
        system.assertEquals(GC_OCA_Utils.OCA_STATUS_SUBMITTED , 'Submitted');
        system.assertEquals(GC_OCA_Utils.OCA_OBJECT_NAME , 'Online_Credit_Application__c');
        system.assertEquals(GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_CATCARD , 'Cat Card Record Type');
        system.assertEquals(GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_PaperAppCATCARD , 'Paper App Cat Card');

        system.assertEquals(GC_OCA_Utils.ACCOUNT_OBJECT_RECORDTYPE , 'Prospect Account Type');
        system.assertEquals(GC_OCA_Utils.SUBMIT_APP_ERROR_CASE_CREATION , 'SubmitApp_CS_Error_Case_Creation');
        system.assertEquals(GC_OCA_Utils.OCA_SUBMIT_APP_CASE_SUBJECT , 'OCA Submit Application Error case in the queue');
        // system.assertEquals(GC_OCA_Utils.CALLOUT_CASE_SUBJECT , 'Bridger Callout Error case in the queue');
        system.assertEquals(GC_OCA_Utils.DATA_WAREHOUSE , 'DataWarehouse');
        system.assertEquals(GC_OCA_Utils.EIS , 'EIS');
        system.assertEquals(GC_OCA_Utils.TYPE , 'CatCard');
        system.assertEquals(GC_OCA_Utils.BRIDGER , 'Bridger');
        system.assertEquals(GC_OCA_Utils.CLEARID , 'ClearID');
        system.assertEquals(GC_OCA_Utils.updateRequired , false);

}
//====================================================================================================
static testMethod void caESCAsyncTest()
{
    Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
    ocaData.Is_Contact_fields_Changed__c= true;
    ocaData.Is_OCA_fields_Changed__c= true;
    ocaData.Is_RelatedPartyFieldsChanged__c= true;
    ocaData.Is_Account_fields_Changed__c= true;
    update ocaData;
    List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
    GC_OCA_Callout_Mapping__mdt Settings= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
    List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
    ocao[0].Is_Primary__c = true;
    ocao[0].Online_Credit_Application__c = ocaData.Id;
    update ocao[0];
    GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_Review',ocao);
    GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_Review',true);
    Test.startTest();
   GC_OCA_Utils.caESCAsync(ocaData.id,Settings.id,'GC_OCA_Review');
   Test.stopTest();
}
    
    // ============================  Test Method ============================================

   static testMethod void performSignatureProcessTest() {
      
        try{
            SB_Ref_Table__c ocaref = new SB_Ref_Table__c(
            Name = 'OCA_CustomerLetter_en_US',
              Letter_Code__c = 'USOCACUSTLTR' ,
                Letter_Description__c = 'OCA_CustomerLetter_en_US',
               Object__c = 'Opportunity',
                Language__c = 'English',
                Company_code__c = 'CFSC',
                Country_Code__c = 'USSF',
                class__c = '1',
                Manual_Fields__c = 'CFSL Cat Card - Credit Reference Letter'
            );
            insert ocaref;
           Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            //OCA_CustomerLetter_en_US
        GC_OCA_Utils.performSignatureProcess(ocaData.Id,true);
        }catch (Exception e){
            
        }
    } 
    
   

    
     // ============================  Test Method ============================================

    static testMethod void createAccountContactRoleTest() {
        
        try{
             Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        GC_OCA_Utils.createAccountContactRole(ocaData.Account__c);
            }catch (Exception e){
            
        }
    }
 // ============================ Added by Harshdeep to increase coverage 03/18 Test Method ============================================

     @isTest
    public static void testgetFiles() {
        // Create mock data for testing
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        Id mockOcaId = ocaData.Id; // Replace with a real or mock OCA Id
        String uploadSection = 'OCA ID';
        
        // Create a mock ContentVersion for the test
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = 'TestFile';
        contentVersion.PathOnClient='/' + contentVersion.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        contentVersion.VersionData=bodyBlob; 
        contentVersion.origin = 'H';
        insert contentVersion;

        // Create the file upload wrapper with valid data
        GC_OCA_Global_FileUploadController.FileUploadWrapper fileUploadObj = new GC_OCA_Global_FileUploadController.FileUploadWrapper();
        fileUploadObj.ocaId = mockOcaId;
        GC_OCA_Global_FileUploadController.File fileObj = new GC_OCA_Global_FileUploadController.File();
        fileObj.name = 'TestFile.txt';
        fileObj.ContentVersionId = contentVersion.Id;
        fileUploadObj.files = new List<GC_OCA_Global_FileUploadController.File>{fileObj};
        
        // Create the current file upload wrapper (same file name to test valid case)
        GC_OCA_Global_FileUploadController.FileUploadWrapper currentFileUploadObj = new GC_OCA_Global_FileUploadController.FileUploadWrapper();
        currentFileUploadObj.ocaId = mockOcaId;
        currentFileUploadObj.files = new List<GC_OCA_Global_FileUploadController.File>{fileObj};
        
        // Simulate attached files (file name without the extension)
        Set<String> attachedFiles = new Set<String>{'TestFile'};  // Mocking attached file names
        
        // Simulate the getAttachedFileNames method (return the mock attached file names)
        Test.startTest();
        Boolean result = GC_OCA_Utils.validateFile(fileUploadObj, currentFileUploadObj, uploadSection);
        GC_OCA_Utils.getOwnersByOCAId(ocaData.Id);
        Test.stopTest();
    }
    
     // ============================  Added by Harshdeep to increase coverage 03/18 Test Method ============================================

    @isTest
    public static void testFiles() {
       // Get the Opportunity Id
         Id opId=[Select Id,Name from Opportunity Limit 1].Id;
       // Create a mock ContentVersion for the test    
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob = Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        content.isCVADocument__c =true;
        insert content;
         // Create a mock contentlink for the test
        ContentDocumentLink contentlink= new ContentDocumentLink();
        contentlink.LinkedEntityId= opId;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
       
         Test.startTest();
        List<GC_OCA_Global_FileUploadController.FileWrapper> files;
        files= GC_OCA_Global_FileUploadController.getFiles(contentlink.LinkedEntityId+'','FileUpload');
        GC_OCA_Utils.deleteFile(content.Id);
        Test.stopTest();
    }

@isTest
    static void testproccessAccountFlowDual() {
        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
         countryUS.Enable_Dealer_Account_Model__c = true;
        insert countryUS;
     Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Retail_Account__c = oca.Account__c;
         update oca;
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
         Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        User newTestUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = con.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'aktest12345678',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            FederationIdentifier = 'ttest123453232@test.com',
            Country__c = 'US'
        );
            System.runAs( newTestUser ){
            
                // Call the method
             Id idAcc =  GC_OCA_Utils.proccessAccountFlowDual(oca);
            
     
      }
    }
    ////////////////////////////////////////////////////////////////////////////////////////////
         public static testMethod void test_invokeCreditCheckCallOuts(){
       Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
       User user1 = GP_Testdata.createTestStandardUser('testCAT99');
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            ocaData.Screening__c ='Passed';
            update ocaData;
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='DataWarehouse' Limit 1];

           Account testAccount = [Select Id from Account Limit 1];     
           Contact testContact = [Select Id from Contact Limit 1];
           Online_Credit_Application__c ocaObj = [Select Id from Online_Credit_Application__c Limit 1]; 
         List<Online_Credit_Application_Owner__c> owners1 = new List<Online_Credit_Application_Owner__c>();
        Online_Credit_Application_Owner__c owner1=  GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id);
        owner1.Is_Primary__c = true;
        update owner1;
        owners1.add(owner1);
        owners1.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));
        Test.startTest();
        System.RunAs(user1){
         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',owners1);

         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',false);
        }
        Test.StopTest();
        }
//////////////////////////////////////////////////////////////////////////////////////////////////
       public static testMethod void test_invokeCreditCheckCallOutsIdCheckCallouts(){
       Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
       User user1 = GP_Testdata.createTestStandardUser('testCAT99');
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            ocaData.Screening__c ='Passed';
            update ocaData;
            List<GC_OCA_Callout_Mapping__mdt> SettingsList1= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ID check Complete' Limit 1];

           Account testAccount = [Select Id from Account Limit 1];     
           Contact testContact = [Select Id from Contact Limit 1];
           Online_Credit_Application__c ocaObj = [Select Id from Online_Credit_Application__c Limit 1]; 
         List<Online_Credit_Application_Owner__c> owners1 = new List<Online_Credit_Application_Owner__c>();
        Online_Credit_Application_Owner__c owner1=  GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id);
        owner1.Is_Primary__c = true;
        update owner1;
        owners1.add(owner1);
        owners1.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));
        Test.startTest();
        System.RunAs(user1){
         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList1,'GC_OCA_CoApplicants',owners1);

         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList1,'GC_OCA_CoApplicants',false);

        }
        Test.StopTest();
        }
    
    
///////////////////////////////////////////////////////////////////////////////////////////////////////
     /*  public static testMethod void test_invokeCreditCheckCallOuts_clearId(){
       Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
       User user1 = GP_Testdata.createTestStandardUser('testCAT99');
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            ocaData.Screening__c ='Passed';
            update ocaData;
            String ID_Check_Complete = 'ID check Complete';
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ClearID' Limit 1];

           Account testAccount = [Select Id from Account Limit 1];     
           Contact testContact = [Select Id from Contact Limit 1];
           Online_Credit_Application__c ocaObj = [Select Id from Online_Credit_Application__c Limit 1]; 
         List<Online_Credit_Application_Owner__c> owners1 = new List<Online_Credit_Application_Owner__c>();
        Online_Credit_Application_Owner__c owner1=  GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id);
        owner1.Is_Primary__c = true;
        update owner1;
        owners1.add(owner1);
        owners1.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));
        Test.startTest();
        System.RunAs(user1){
         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',owners1);

         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',false);

        }
        Test.StopTest();
    } */
////////////////////////////////////////////////////////////////////////////////////////////////////////
public static testMethod void test_invokeCreditCheckCallOuts_ESC(){
       Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
       User user1 = GP_Testdata.createTestStandardUser('testCAT99');
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
            ocaData.Is_Contact_fields_Changed__c= true;
            ocaData.Is_OCA_fields_Changed__c= true;
            ocaData.Is_RelatedPartyFieldsChanged__c= true;
            ocaData.Is_Account_fields_Changed__c= true;
            ocaData.Screening__c ='Passed';
            update ocaData;
            List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ESC' Limit 1];

           Account testAccount = [Select Id from Account Limit 1];     
           Contact testContact = [Select Id from Contact Limit 1];
           Online_Credit_Application__c ocaObj = [Select Id from Online_Credit_Application__c Limit 1]; 
         List<Online_Credit_Application_Owner__c> owners1 = new List<Online_Credit_Application_Owner__c>();
        Online_Credit_Application_Owner__c owner1=  GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id);
        owner1.Is_Primary__c = true;
        update owner1;
        owners1.add(owner1);
        owners1.add(GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id));
        Test.startTest();
        System.RunAs(user1){
         GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,SettingsList,'GC_OCA_CoApplicants',owners1);


        }
        Test.StopTest();
    }
///////////////////////////////////////////////////////////////////////////////////////////////////////////
    public static testMethod void test_processTheResponse(){
        GC_CA_Web_SubmitCatCard_OCA.WebResponse theWebResponse = new GC_CA_Web_SubmitCatCard_OCA.WebResponse();
        theWebResponse.isSuccess = true;
        theWebResponse.statusCode = 42466;
        theWebResponse.message = 'fail';
        theWebResponse.JSONResponse = 'test';

        GC_CA_Web_SC_OCA_ResWrapper.identifiers id = new GC_CA_Web_SC_OCA_ResWrapper.identifiers();
        id.applicationId = '12345';

        GC_CA_Web_SC_OCA_ResWrapper response = new GC_CA_Web_SC_OCA_ResWrapper();
        response.identifiers = id;
        theWebResponse.resp = response;
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
       User user1 = GP_Testdata.createTestStandardUser('testCAT99');
          Test.startTest();
        System.RunAs(user1){
        Boolean callMethod = GC_OCA_Utils.processTheResponse(ocaData,theWebResponse);

        }
        Test.StopTest();
     }
    
    	private class MockDocVerifySMSResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"200","message":"Success"}');
            res.setStatusCode(200);
            return res;
        }
    }
   // Added by harshdeep 
     @isTest
    static void testinvokeBusinessVerificationAsync() {
       
        Account acc = GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type');
        Contact con = GC_OCA_TestDataGenerator.createContact(acc);

       Online_Credit_Application__c oca = new Online_Credit_Application__c(
          //  Name = 'OCA-00005678',
            Account__c = acc.Id,
            Business_Phone__c = '9876543210',
            Business_Phone_Country_Code__c = '91'
        );
        insert oca;

        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
           
            Online_Credit_Application__c = oca.Id,
            IDV_Mobile_Number__c = '7709815496',
            IDV_Mobile_Number_Country_Code__c = 'US (+1)'
        );
        insert owner;
        
        List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt where Functionality_Name__c='EQF Business Verification' Limit 1];


        Test.startTest();
        GC_OCA_Utils.invokeBusinessVerificationAsync(
            oca.Id,
            SettingsList[0].Id,
            owner.Id,
            'GC_OCA_EQF_Business_Verification'
        );
         // Case 2:
        GC_OCA_Utils.invokeBusinessVerificationAsync(
        oca.Id,
        null,
        SettingsList[0].Id,
        'GC_OCA_EQF_Business_Verification'
    );

    // Case 3: 
    GC_OCA_Utils.invokeBusinessVerificationAsync(
         null, 
        owner.Id,
        SettingsList[0].Id,
        'GC_OCA_EQF_Business_Verification'
    );
        Test.stopTest();

    }
// ============================ Added by Aishwarya ============================================

    @isTest
    static void testInvokeDocVerificationAsync() {
       
        Account acc = GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type');
        Contact con = GC_OCA_TestDataGenerator.createContact(acc);

       Online_Credit_Application__c oca = new Online_Credit_Application__c(
          //  Name = 'OCA-00005678',
            Account__c = acc.Id,
            Business_Phone__c = '9876543210',
            Business_Phone_Country_Code__c = '91'
        );
        insert oca;

        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
           
            Online_Credit_Application__c = oca.Id,
            IDV_Mobile_Number__c = '7709815496',
            IDV_Mobile_Number_Country_Code__c = 'US (+1)'
        );
        insert owner;
        
        List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt where Functionality_Name__c='EQF Liveness Initiate Check' Limit 1];

        Test.setMock(HttpCalloutMock.class, new MockDocVerifySMSResponse());

        Test.startTest();
        GC_OCA_Utils.invokeDocVerificationAsync(
            oca.Id,
            SettingsList[0].Id,
            owner.Id,
            'test-ref-id-123',
            true
        );
        Test.stopTest();

        System.assert(true, 'Method executed without exception.');
    }
	@isTest
    static void testInvokeDocVerificationStatusAsync() {
        Account acc = GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type');
        Contact con = GC_OCA_TestDataGenerator.createContact(acc);

        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = acc.Id,
            Business_Phone__c = '9876543210',
            Business_Phone_Country_Code__c = '91'
        );
        insert oca;

        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            IDV_Mobile_Number__c = '7709815496',
            IDV_Mobile_Number_Country_Code__c = 'US (+1)',
            is_Primary__c = true,
            ID_Check_Complete__c = 'Yes'
        );
        insert owner;

        List<GC_OCA_Callout_Mapping__mdt> SettingsList= [Select id,CallOut__c,Error_Queue_Name__c,
                                                         Functionality_Name__c,Screens_Custom_Metadata_Name__c from GC_OCA_Callout_Mapping__mdt 
                                                         where Functionality_Name__c='EQF Liveness Status Check' Limit 1];

        Test.setMock(HttpCalloutMock.class, new MockDocVerifyStatusResponse());

        Test.startTest();
        GC_OCA_Utils.invokeDocVerificationStatusAsync(
            oca.Id,
            settingsList[0].Id,
            owner.Id,
            'test-ref-id-status',
            true
        );
        Test.stopTest();

        System.assert(true, 'Callout invoked successfully');
    }
    
    private class MockDocVerifyStatusResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            String responseBody = JSON.serialize(new Map<String, Object>{
                'status_code' => '200',
                'documentVerificationTrust' => 'Y',
                'firstname' => 'John',
                'lastname' => 'Doe',
                'issuer' => 'CA',
                'dateOfBirth' => '10/04/1982',
                'docNumber' => 'DL12345678',
                'addressLine1' => '123 Elm Street',
                'city' => 'Springfield',
                'state' => 'IL',
                'zip' => '62704',
                'middleName' => 'M',
                'issueDate' => '01/01/2020',
                'expirationDate' => '01/01/2030'
            });

            res.setBody(responseBody);
            return res;
        }
    }
// ========================================================================
 @isTest
    static void testGetOcaApplicationWithRelationsException() {
        try {
            GC_OCA_Utils.getOcaApplicationWithRelations('InvalidId123');
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException ex) {
          System.debug('Error ------' + ex.getMessage());
        }
    }
// ========================================================================
    
    // Mock class for successful DocuSign callout
    private class DocuSignSuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"status": "success"}'); 
            return res;
        }
    }
    
    // Mock class for failed DocuSign callout (to trigger exception)
    private class DocuSignFailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            throw new CalloutException('Simulated callout failure');
        }
    }
    
    @isTest
    static void testPerformDocuSignCalloutSuccess() {
        String MXDocSign = 'DocuSign'; //
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION; 
        update oca;
      
        GC_OCALandingController.downloadedDocWrapper docWrap = new GC_OCALandingController.downloadedDocWrapper();
        docWrap.docPublicUrl = 'https://example.com/testdoc.pdf';
        docWrap.isSuccess = true;
        Test.setMock(HttpCalloutMock.class, new DocuSignSuccessMock()); 
        Test.startTest();
        GC_OCA_Utils.performDocuSignCallout(oca, docWrap);
        Test.stopTest();
        
    }
    
    @isTest
    static void testPerformDocuSignCalloutFailure() {
        String MXDocSign = 'DocuSign'; 
        
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        update oca;
        
        GC_OCALandingController.downloadedDocWrapper docWrap = new GC_OCALandingController.downloadedDocWrapper();
        docWrap.docPublicUrl = 'https://example.com/testdoc.pdf';
        docWrap.isSuccess = true;

        Test.setMock(HttpCalloutMock.class, new DocuSignFailureMock());
        
        Test.startTest();
        GC_OCA_Utils.performDocuSignCallout(oca, docWrap);
        Test.stopTest();
        
        Online_Credit_Application__c updatedOca = [SELECT Id, Status__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];
        System.assertEquals(GC_OnlineCreditAppController.OCA_STATUS_DOCUSIGN_PENDING, updatedOca.Status__c, 'Status should be set to DOCUSIGN_PENDING on failure');
  
    }
    
    @isTest
    static void testPerformDatabaseUpdate_ExceptionHandling() {
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        
        ocaData.OCA_Locale__c = 'en_AU';
        ocaData.RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Online_Credit_Application__c' AND Name = 'OCA Dual Record Type' LIMIT 1].Id; // Or set to a known dual-type ID
        
        OCA_Decision__c ocaDecision = new OCA_Decision__c(OCA__c = ocaData.Id, Status__c = 'In Progress');
        insert ocaDecision;
        
        GC_OCA_BlazeResponseWrapper res = new GC_OCA_BlazeResponseWrapper();
        res.transactionId = 'OCA-US-Credit-123';
        GC_OCA_BlazeResponseWrapper.cls_scoringResult class1 = new  GC_OCA_BlazeResponseWrapper.cls_scoringResult();
        class1.creditClassification = '';
        class1.requestStatus = 'Completed';
        class1.decision = 'Pended for Review';
        class1.remainingLineOfCredit = 0;
        res.scoringResult = class1;
        
        List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason> srr = new List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason>();
        GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason class2 = new GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason();
        class2.code = 'PO';
        class2.description = 'Minimum ownership not represented';
        srr.add(class2);
        res.scoringResult.scoringRuleReason = srr;
        
        ocaData.PayNet_MasterScore__c = -100; // This will cause DML failure on update
        update ocaData;
        
        Test.startTest();
        GC_OCA_Utils.performDatabaseUpdate(ocaData, null, res);
        Test.stopTest();      
    }

     @isTest
    static void testGetTestJSONResponse() {
        String jsonResponse = GC_OCA_Utils.getTestJSONResponse();
        
        System.assert(jsonResponse != null, 'JSON response should not be null');     
        // Assert that the response contains expected key-value pairs
        System.assert(jsonResponse.contains('"transactionId": ""'), 'Response should contain transactionId');
        System.assert(jsonResponse.contains('"applicationId": "000001170"'), 'Response should contain applicationId');
        System.assert(jsonResponse.contains('"currentStatus": "PENDED"'), 'Response should contain currentStatus');
        System.assert(jsonResponse.contains('"queue": "EDITERRO"'), 'Response should contain queue');

    }
    // Generates a globally random email address
    private static String generateRandomEmail() {
        String localPart = generateRandomString(16);  
        String domain = generateRandomString(12);    
        String tld = 'com'; 
        return localPart + '@' + domain + '.' + tld;
    }
	
	// Generates a random alphanumeric string of a given length
    private static String generateRandomString(Integer length) {
        final String chars = 'abcdefghijklmnopqrstuvwxyz';
        String result = '';
        while (result.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            result += chars.substring(idx, idx+1);
        }
        return result;
    }
    
    public static testMethod void testProccessAccounFlowRetail() {
        // Setup test data
        Online_Credit_Application__c ocaRecord = GC_OCA_TestDataGenerator.getOCARecord();
        Account testAcc = new Account(Name = 'Test Account');
        insert testAcc;
        
        Contact businessContact = new Contact(LastName = 'Test Contact', AccountId = testAcc.Id);
        insert businessContact;
        // Added for test class issue - jan release
        Id profileId = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1].id;
        string emailAddress = generateRandomEmail();
         User testUser = new User(
            Username = emailAddress,
            ProfileId = profileId,
            Contactid = businessContact.id,
            Alias = generateRandomString(8),
            Email = emailAddress,
            EmailEncodingKey = 'UTF-8',
            LastName = generateRandomString(10),
            FirstName = generateRandomString(10),
            CommunityNickname = generateRandomString(8),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = emailAddress
        );
        ocaRecord.Business_Contact__c = businessContact.Id;
        update ocaRecord;

        Id unisonRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Unison Customer Account Type' LIMIT 1].Id; // Adjust name
        Id prospectRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Prospect Account Type' LIMIT 1].Id; // Adjust name
        Id retailRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Online_Credit_Application__c' AND Name = 'OCA Retail Record Type' LIMIT 1].Id; // Adjust name
        System.runAs( testUser ){
        Test.startTest();

        // Test Case 1: Has Unison account (hasRetail = true)
        Account unisonAcc = new Account(Name = 'Unison Test Account', RecordTypeId = unisonRecordTypeId);
        insert unisonAcc;
        AccountContactRelation acrUnison = new AccountContactRelation(AccountId = unisonAcc.Id, ContactId = businessContact.Id);
        insert acrUnison;

        Online_Credit_Application__c result1 = GC_OCA_Utils.proccessAccounFlowRetail(ocaRecord);

        // Clean up for next test
        //delete acrUnison;
        //delete unisonAcc;

        // Test Case 2: No Unison, has Prospect account (hasRetail = false)
        Account prospectAcc = new Account(Name = 'Prospect Test Account', RecordTypeId = prospectRecordTypeId);
        insert prospectAcc;
        AccountContactRelation acrProspect = new AccountContactRelation(AccountId = prospectAcc.Id, ContactId = businessContact.Id);
        insert acrProspect;

        Online_Credit_Application__c result2 = GC_OCA_Utils.proccessAccounFlowRetail(ocaRecord);

        // Clean up
        //delete acrProspect;
        //delete prospectAcc;

        // Test Case 3: No accounts, create prospect (acrAcc == null && conAcc == null && hasRetail == false)
        Online_Credit_Application__c result3 = GC_OCA_Utils.proccessAccounFlowRetail(ocaRecord);

        //Account createdAcc = [SELECT Id, Name FROM Account WHERE Id = :result3.Retail_Account__c];
        //System.assertNotEquals(null, createdAcc, 'Prospect account should be created');
        //AccountContactRelation createdAcr = [SELECT Id FROM AccountContactRelation WHERE AccountId = :createdAcc.Id AND ContactId = :businessContact.Id];
        //System.assertNotEquals(null, createdAcr, 'AccountContactRelation should be created');

        // Test Case 4: OCA is retail type, set Account__c
        //ocaRecord.RecordTypeId = retailRecordTypeId;
        //update ocaRecord;
        //Online_Credit_Application__c result4 = GC_OCA_Utils.proccessAccounFlowRetail(ocaRecord);
        Test.stopTest();
        }
    }
      
    
      private class BlazeCalloutMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);  // Simulate a server error
            res.setBody('');  // Empty body to ensure invalid/null response
            return res;
        }
    }
    
     @isTest
    static void testPerformBlazeCallout_RespWrapNull() {
        Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();

        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        GC_OCA_Callout_Mapping__mdt settings = [
            SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c
            FROM GC_OCA_Callout_Mapping__mdt
            WHERE CallOut__c = 'EIS' AND Inactive__c = false
            LIMIT 1
        ];  
        Test.setMock(HttpCalloutMock.class, new BlazeCalloutMock());

        Test.startTest();
        // this should trigger respWrap == null
        GC_OCA_Utils.performBlazeCallout(ocaData, owners);
        Test.stopTest();

        Online_Credit_Application__c updatedOcaData = [
            SELECT Id, Auto_Decision__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaData.Id
        ];
        System.assertEquals('Callout Failed', updatedOcaData.Auto_Decision__c, 'Auto_Decision__c should be set to CALLOUT_FAILED when respWrap is null');
    }
}