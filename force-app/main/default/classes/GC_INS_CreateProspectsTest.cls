@isTest
private class GC_INS_CreateProspectsTest {
    @TestSetup
    static void setupTestData() {
        GC_INS_TestUtility.generateTestDealer();
        TA_Country__c country = new TA_Country__c();
        country.GP_Currency_Code__c = 'USD';
        country.Country_Code__c = 'US';
        insert country;
        GC_TestUtil.createGPProperties();
    }

    @isTest
    static void testInitProspect() {
        B2CRegistrationHandler handler = new B2CRegistrationHandler();

        Auth.UserData sampleData = new Auth.UserData('testId', 'testFirst', 'testLast',
        'testFirst testLast', 'testuser@example.org', null, 'testuserlong', 'en_US', 'facebook',
        null, new Map < String, String > {
            'language' => 'en',
            'catloginid' => 'testuserlong@salesforce.com',
            'email' => 'testuserlong@salesforce.com',
            'catrecid' => 'fun2test',
            'sfdc_networkid' => 'test',
            'preferredLanguage' => 'en',
            'company' => 'en',
            'country' => 'US',
            'family_name' => 'testLast',
            'given_name' => 'testFirst'
        });

        User cust = handler.createUser(null, sampleData);
        GC_INS_TestUtility.assignCeDirectPermissionSet(cust.Id);
        Account prospect = new Account();

        Test.startTest();
        System.runAs(cust) {
            prospect = GC_INS_CreateProspects.initProspect();
            System.assertEquals('en', prospect.Name);
        }
        Test.stopTest();
    }

    @isTest
    static void testCreateInsuranceProspect() {
        User cust = GC_INS_TestUtility.getTestDealer();
        Account accE = new Account(
            Name = 'Test Account 1',
            RecordTypeId = GC_INS_Utility.insProspectRecTypeId,
            Account_Ship_To_Address1__c = '123 Fake Street',
            Account_Ship_To_City__c = 'Fake City',
            Account_Ship_To_State_Province__c = 'ND',
            Account_Ship_To_Zip_Postal_Code__c = '58123',
            Account_Ship_To_Country__c = 'US',
            Account_AR_Address__c = '123 Fake Street',
            Account_AR_City__c = 'Fake City',
            Account_AR_State__c = 'ND',
            Account_AR_Zip__c = '58123',
            Account_AR_Country__c = 'US'
        );
        insert accE;

        GC_INS_RequestModels.INSRequestContact cont = new GC_INS_RequestModels.INSRequestContact();
        cont.firstName = 'testFirst';
        cont.lastName = 'testLast';
        cont.phone = '17012006543';
        cont.email = 'rudeboy@invalid.com';

        GC_INS_RequestModels.INSRequestAddress phys = new GC_INS_RequestModels.INSRequestAddress();
        GC_INS_RequestModels.INSRequestAddress bill = new GC_INS_RequestModels.INSRequestAddress('123 Street Ave', 'Faketon', 'ND', '58321', 'US');
        phys.street = '123 Street Ave';
        phys.city = 'Faketon';
        phys.state = 'ND';
        phys.postalCode = '58321';
        phys.country = 'US';

        GC_INS_RequestModels.INSRequestAccount acc = new GC_INS_RequestModels.INSRequestAccount();
        //acc.accountId = accE.Id;
        acc.accountName = 'Another Ins Prospect';
        acc.shipToAddress = phys;
        acc.billingAddress = bill;

        Test.startTest();
        System.runAs(cust) {
            GC_INS_CreateProspects.ResponseWrapper results = GC_INS_CreateProspects.createInsuranceProspect(cont, acc);
            Account createdAcc = [SELECT Id, Name FROM Account WHERE Id = :results.accountId];
            System.assertEquals('Another Ins Prospect', createdAcc.Name);
            //System.assertNotEquals(null, results.accountId);
            //System.assertNotEquals(null, results.contactId);
        }
        Test.stopTest();
    }

    @isTest
    static void testCreateInsuranceProspectFromExisting() {
        User cust = GC_INS_TestUtility.getTestDealer();
        
        Account accE = new Account(
            Name = 'Test Account',
            RecordTypeId = GC_INS_Utility.unisonCustomerRecordTypeId,
            Account_Ship_To_Address1__c = '123 Fake Street',
            Account_Ship_To_City__c = 'Fake City',
            Account_Ship_To_State_Province__c = 'ND',
            Account_Ship_To_Zip_Postal_Code__c = '58123',
            Account_Ship_To_Country__c = 'US',
            Account_AR_Address__c = '123 Fake Street',
            Account_AR_City__c = 'Fake City',
            Account_AR_State__c = 'ND',
            Account_AR_Zip__c = '58123',
            Account_AR_Country__c = 'US'
        );
        insert accE;

        GC_INS_RequestModels.INSRequestContact cont = new GC_INS_RequestModels.INSRequestContact();
        cont.firstName = 'testFirst';
        cont.lastName = 'testLast';
        cont.phone = '17012006543';
        cont.email = 'rudeboy@invalid.com';

        GC_INS_RequestModels.INSRequestAddress phys = new GC_INS_RequestModels.INSRequestAddress();
        GC_INS_RequestModels.INSRequestAddress bill = new GC_INS_RequestModels.INSRequestAddress('123 Street Ave', 'Faketon', 'ND', '58321', 'US');
        phys.street = '123 Street Ave';
        phys.city = 'Faketon';
        phys.state = 'ND';
        phys.postalCode = '58321';
        phys.country = 'US';

        GC_INS_RequestModels.INSRequestAccount acc = new GC_INS_RequestModels.INSRequestAccount();
        //acc.accountId = accE.Id;
        acc.accountName = 'Test Account';
        acc.accountId = accE.Id;
        acc.shipToAddress = phys;
        acc.billingAddress = bill;

        Test.startTest();
        System.runAs(cust) {
            GC_INS_CreateProspects.ResponseWrapper results = GC_INS_CreateProspects.createInsuranceProspect(cont, acc);
            Account createdAcc = [SELECT Id, Name FROM Account WHERE Id = :results.accountId];
            System.assertEquals('Test Account', createdAcc.Name);
        }
        Test.stopTest();
    }

    @isTest
    static void testCreateInsuranceProspectBadAccountInternalUser() {
        User cust = GC_INS_TestUtility.generateTestUserForCountry('US');
        
        Account accE = new Account(
            Name = 'Test Account',
            RecordTypeId = GC_INS_Utility.unisonCustomerRecordTypeId,
            Account_Ship_To_Address1__c = '123 Fake Street',
            Account_Ship_To_City__c = 'Fake City',
            Account_Ship_To_State_Province__c = 'ND',
            Account_Ship_To_Zip_Postal_Code__c = '58123',
            Account_Ship_To_Country__c = 'US',
            Account_AR_Address__c = '123 Fake Street',
            Account_AR_City__c = 'Fake City',
            Account_AR_State__c = 'ND',
            Account_AR_Zip__c = '58123',
            Account_AR_Country__c = 'US'
        );
        insert accE;
        String accId = (String) accE.Id;
        String badId = accId.replaceFirst('001', '005');

        GC_INS_RequestModels.INSRequestContact cont = new GC_INS_RequestModels.INSRequestContact();
        cont.firstName = 'testFirst';
        cont.lastName = 'testLast';
        cont.phone = '17012006543';
        cont.email = 'rudeboy@invalid.com';

        GC_INS_RequestModels.INSRequestAddress phys = new GC_INS_RequestModels.INSRequestAddress();
        GC_INS_RequestModels.INSRequestAddress bill = new GC_INS_RequestModels.INSRequestAddress('123 Street Ave', 'Faketon', 'ND', '58321', 'US');
        phys.street = '123 Street Ave';
        phys.city = 'Faketon';
        phys.state = 'ND';
        phys.postalCode = '58321';
        phys.country = 'US';

        GC_INS_RequestModels.INSRequestAccount acc = new GC_INS_RequestModels.INSRequestAccount();
        //acc.accountId = accE.Id;
        acc.accountName = 'Test Account';
        acc.accountId = (Id) badId;
        acc.shipToAddress = phys;
        acc.billingAddress = bill;

        Test.startTest();
        System.runAs(cust) {
            try{
                GC_INS_CreateProspects.ResponseWrapper results = GC_INS_CreateProspects.createInsuranceProspect(cont, acc);
                Assert.isFalse(true, 'should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'should throw an exception');
            }
        }
        Test.stopTest();
    }
    
    @isTest
    static void testCreateInsuranceProspectNewAccountCustomer() {
        B2CRegistrationHandler handler = new B2CRegistrationHandler();

        Auth.UserData sampleData = new Auth.UserData('testId2', 'testFirst2', 'testLast2',
        'testFirst2 testLast2', 'testuser2@example.org', null, 'testuserlong2', 'en_US', 'facebook',
        null, new Map < String, String > {
            'language' => 'en',
            'catloginid' => 'testuserlong2@salesforce.com',
            'email' => 'testuserlong2@salesforce.com',
            'catrecid' => 'fun2test',
            'sfdc_networkid' => 'test2',
            'preferredLanguage' => 'en',
            'company' => 'en',
            'country' => 'US',
            'family_name' => 'testLast2',
            'given_name' => 'testFirst2'
        });

        User cust = handler.createUser(null, sampleData);
        if(cust.Id==null){
            System.runAs(new User(Id = UserInfo.getUserId())){
                insert cust;
            }
        }
        GC_INS_TestUtility.assignCeDirectPermissionSet(cust.Id);

        GC_INS_RequestModels.INSRequestContact cont = new GC_INS_RequestModels.INSRequestContact();
        cont.firstName = 'testFirst';
        cont.lastName = 'testLast';
        cont.phone = '17012006543';
        cont.email = 'rudeboy@invalid.com';

        GC_INS_RequestModels.INSRequestAddress phys = new GC_INS_RequestModels.INSRequestAddress();
        GC_INS_RequestModels.INSRequestAddress bill = new GC_INS_RequestModels.INSRequestAddress('123 Street Ave', 'Faketon', 'ND', '58321', 'US');
        phys.street = '123 Street Ave';
        phys.city = 'Faketon';
        phys.state = 'ND';
        phys.postalCode = '58321';
        phys.country = 'US';

        GC_INS_RequestModels.INSRequestAccount acc = new GC_INS_RequestModels.INSRequestAccount();
        acc.accountName = 'Test Account';
        acc.shipToAddress = phys;
        acc.billingAddress = bill;

        Test.startTest();
        System.runAs(cust) {
            GC_INS_CreateProspects.ResponseWrapper results = GC_INS_CreateProspects.createInsuranceProspect(cont, acc);
            Account createdAcc = [SELECT Id, Name FROM Account WHERE Id = :results.accountId];
            System.assertEquals('Test Account', createdAcc.Name);
        }
        Test.stopTest();
    }
    
    @isTest
    static void testCreateInsuranceProspectExistingAccountCustomer() {
        B2CRegistrationHandler handler = new B2CRegistrationHandler();

        Auth.UserData sampleData = new Auth.UserData('testId2', 'testFirst2', 'testLast2',
        'testFirst2 testLast2', 'testuser2@example.org', null, 'testuserlong2', 'en_US', 'facebook',
        null, new Map < String, String > {
            'language' => 'en',
            'catloginid' => 'testuserlong2@salesforce.com',
            'email' => 'testuserlong2@salesforce.com',
            'catrecid' => 'fun2test',
            'sfdc_networkid' => 'test2',
            'preferredLanguage' => 'en',
            'company' => 'en',
            'country' => 'US',
            'family_name' => 'testLast2',
            'given_name' => 'testFirst2'
        });

        User cust = handler.createUser(null, sampleData);
        if(cust.Id==null){
            System.runAs(new User(Id = UserInfo.getUserId())){
                insert cust;
            }
        }
        GC_INS_TestUtility.assignCeDirectPermissionSet(cust.Id);
        
        Account accE = new Account(
            Name = 'Test Account',
            RecordTypeId = GC_INS_Utility.insProspectRecTypeId,
            Account_Ship_To_Address1__c = '123 Fake Street',
            Account_Ship_To_City__c = 'Fake City',
            Account_Ship_To_State_Province__c = 'ND',
            Account_Ship_To_Zip_Postal_Code__c = '58123',
            Account_Ship_To_Country__c = 'US',
            Account_AR_Address__c = '123 Fake Street',
            Account_AR_City__c = 'Fake City',
            Account_AR_State__c = 'ND',
            Account_AR_Zip__c = '58123',
            Account_AR_Country__c = 'US'
        );
        insert accE;

        insert new AccountShare(
            AccountId=accE.Id, 
            UserOrGroupId=cust.Id,
            AccountAccessLevel='Edit',
            OpportunityAccessLevel='Edit', 
            CaseAccessLevel='Edit',
            RowCause='Manual'
        );

        Contact contE = new Contact(
            FirstName = 'testFirst',
            LastName = 'testLast',
            Phone = '17012006543',
            Email = 'rudeboy@invalid.com',
            AccountId = accE.Id
        );
        insert contE;

        GC_INS_RequestModels.INSRequestContact cont = new GC_INS_RequestModels.INSRequestContact();
        cont.firstName = 'testFirst';
        cont.lastName = 'testLast';
        cont.phone = '17012006543';
        cont.email = 'rudeboy@invalid.com';
        cont.contactId = contE.Id;

        GC_INS_RequestModels.INSRequestAddress phys = new GC_INS_RequestModels.INSRequestAddress();
        GC_INS_RequestModels.INSRequestAddress bill = new GC_INS_RequestModels.INSRequestAddress('123 Street Ave', 'Faketon', 'ND', '58321', 'US');
        phys.street = '123 Street Ave';
        phys.city = 'Faketon';
        phys.state = 'ND';
        phys.postalCode = '58321';
        phys.country = 'US';

        GC_INS_RequestModels.INSRequestAccount acc = new GC_INS_RequestModels.INSRequestAccount();
        //acc.accountId = accE.Id;
        acc.accountName = 'Test Account';
        acc.accountId = accE.Id;
        acc.shipToAddress = phys;
        acc.billingAddress = bill;

        Test.startTest();
        System.runAs(cust) {
            GC_INS_CreateProspects.ResponseWrapper results = GC_INS_CreateProspects.createInsuranceProspect(cont, acc);
            Account createdAcc = [SELECT Id, Name FROM Account WHERE Id = :results.accountId];
            System.assertEquals('Test Account', createdAcc.Name);
        }
        Test.stopTest();
    }

    @isTest
    static void testRelativeRelatedAccts(){
    Account acc = new Account(
        Name = 'Test Account 1',
        RecordTypeId = GC_INS_Utility.insProspectRecTypeId,
        Account_Ship_To_Address1__c = '123 Fake Street',
        Account_Ship_To_City__c = 'Fake City',
        Account_Ship_To_State_Province__c = 'ND',
        Account_Ship_To_Zip_Postal_Code__c = '58123',
        Account_Ship_To_Country__c = 'US',
        Account_AR_Address__c = '123 Fake Street',
        Account_AR_City__c = 'Fake City',
        Account_AR_State__c = 'ND',
        Account_AR_Zip__c = '58123',
        Account_AR_Country__c = 'US'
    );
    insert acc;
    Contact con = new Contact(FirstName = 'Test',
        LastName = 'Contact 1',
        Phone = '17012004321',
        Email = 'test1@invalid.com',
        AccountId = acc.Id
    );
    insert con;
  
    Test.startTest();
    List<Account> accRL = GC_INS_CreateProspects.retrieveRelatedAccounts(con.Id);
    Test.stopTest();
    System.assertEquals(1, accRL.size(), 'Related Account');
    System.assertEquals(acc.Id, accRL[0].Id, 'Matched Account');
  }
}