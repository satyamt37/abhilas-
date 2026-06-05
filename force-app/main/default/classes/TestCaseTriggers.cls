/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class TestCaseTriggers {
 /*       static User user1 ;
        static UserRole userRole1 ;
        static UserRole userRole2 ;
    
    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
        user1.Country = 'US';
        user1.Business_Division__c = 'Collections';
        user1.FPD_Office__c = 'CIS';
        update user1;
    }
        
    static testMethod void TestCaseInsert() {
        
        insertTestData();
        
        System.runAs(user1){
            Account testAccount = new Account (Name = 'Test Account');
            testAccount.RecordTypeId = '012A0000000TYdpIAG';
            testAccount.CurrencyIsoCode = 'USD';
            insert testAccount;
        

        
            Case newCase1 = new Case(AccountId = testAccount.Id);
            newCase1.CurrencyIsoCode = 'USD';
            newCase1.Type = 'Default';
            newCase1.Status = 'Closed';
            newCase1.Country__c = 'US';

            insert newCase1;
        
     
            Account insertedAccount = [select Name, Last_Created_Case_Type__c, Repossession__c, Legal__c from Account
                                        where Id =: testAccount.Id];
        
        
            system.assertEquals(insertedAccount.Last_Created_Case_Type__c, newCase1.Type);
            system.assertEquals(false, insertedAccount.Repossession__c);
            system.assertEquals(false, insertedAccount.Legal__c);
        
        Case newCase3 = new Case(AccountId = testAccount.Id);
        newCase3.CurrencyIsoCode = 'USD';
        newCase3.Type = 'Repossession';
        newCase3.Status = 'Cancelled';
        
        
        insert newCase3;
        
     
        insertedAccount = [select Name, Last_Created_Case_Type__c, Repossession__c, Legal__c from Account
                                        where Id =: testAccount.Id];
        
        system.assertEquals(insertedAccount.Last_Created_Case_Type__c, newCase3.Type);
        system.assertEquals(true, insertedAccount.Repossession__c);
        system.assertEquals(false, insertedAccount.Legal__c);
        
        Case newCase4 = new Case(AccountId = testAccount.Id);
        newCase4.CurrencyIsoCode = 'USD';
        newCase4.Type = 'Legal';
        newCase4.Status = 'Closed';
        
        insert newCase4;
        
     
        insertedAccount = [select Name, Last_Created_Case_Type__c, Repossession__c, Legal__c from Account
                                        where Id =: testAccount.Id];
        
        system.assertEquals(insertedAccount.Last_Created_Case_Type__c, newCase4.Type);
        system.assertEquals(false, insertedAccount.Legal__c);
        
     /* Contract_c__c testContract = new Contract_c__c();
        testContract.Account__c = testAccount.Id;
        testContract.Name = 'Test Contract';
        testContract.CurrencyIsoCode = 'USD';
        
        insert testContract;
        
        Asset__c testAsset = new Asset__c();
        testAsset.Account__c = testAccount.Id;
        testAsset.Contract_Number__c = testContract.Id;
        testAsset.Name = 'Test Asset';
        
        insert testAsset;
        
        Case newCase5 = new Case(AccountId = testAccount.Id);
        newCase5.CurrencyIsoCode = 'USD';
        newCase5.Type = 'Collections';
        newCase5.Status = 'New';
        
        insert newCase5;
        
        CaseContract__c testCC = new CaseContract__c();
        testCC.Case__c = newCase5.Id;
        testCC.Contract__c = testContract.Id;
        
        insert testCC;
        
        CaseAssets__c testCA = new CaseAssets__c();
        testCA.Case__c = newCase5.Id;
        testCA.Asset__c = testAsset.Id;
        
        insert testCA;*/
    /*    }
        
     }

     static testMethod void TestCaseUpdate() {
         
        insertTestData();
        
       System.runAs(user1){
        Account testAccount = new Account (Name = 'Test Account');
        testAccount.RecordTypeId = '012A0000000TYdpIAG';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        

        
        Case testCase = new Case(AccountId = testAccount.Id);
        testCase.CurrencyIsoCode = 'USD';
        testCase.Type = 'Repossession';
        testCase.Status = 'New';

        insert testCase;
        
        Account insertedAccount = [Select Repossession__c, Legal__c from Account where Id =: testAccount.Id];
        
        system.assertEquals(true, insertedAccount.Repossession__c);
        
        Contract_c__c testContract = new Contract_c__c();
        testContract.Account__c = testAccount.Id;
        testContract.Name = 'Test Contract';
        testContract.CurrencyIsoCode = 'USD';
        
        insert testContract;
        
        Asset__c testAsset = new Asset__c();
        testAsset.Account__c = testAccount.Id;
        testAsset.Contract_Number__c = testContract.Id;
        testAsset.Name = 'Test Asset';
        
        insert testAsset;
            
        CaseContract__c testCC = new CaseContract__c();
        testCC.Case__c = testCase.Id;
        testCC.Contract__c = testContract.Id;
        
        insert testCC;
        
        CaseAssets__c testCA = new CaseAssets__c();
        testCA.Case__c = testCase.Id;
        testCA.Asset__c = testAsset.Id;
        
        insert testCA;
        
        testCA.Model__c = 'Test';
        update testCA;
        
        testCase.Status = 'Closed';
        update testCase;
        
        insertedAccount = [Select Repossession__c, Legal__c from Account where Id =: testAccount.Id];
        Contract_c__c insertedContract = [Select Repossession__c, Legal__c from Contract_c__c where Id =: testContract.Id];
        Asset__c insertedAsset = [Select Repossession__c, Legal_Flag__c from Asset__c where Id =: testAsset.Id];
        system.assertEquals(false, insertedAccount.Repossession__c);
        system.assertEquals(false, insertedContract.Repossession__c);
        system.assertEquals(false, insertedAsset.Repossession__c);
        
        //testCase.Type = 'Legal';
        testCase.Status = 'Closed - First Call';
        update testCase;
        
        /*testCase = new Case(AccountId = testAccount.Id);
        testCase.CurrencyIsoCode = 'USD';
        testCase.Type = 'Collections';
        testCase.Status = 'New';

        insert testCase;
        
        testCC = new CaseContract__c();
        testCC.Case__c = testCase.Id;
        testCC.Contract__c = testContract.Id;
        
        insert testCC;
        
        testCC.Payment_Amount__c = 3;
        testCC.Check_Conf__c = '123';
        testCC.Payment_Type__c = 'Wire';
        update testCC;*/
     /*   }
        
     
     }
     
      static testMethod void TestDelete() {
         
        insertTestData();
        
        System.runAs(user1){
            
    
        Account testAccount = new Account (Name = 'Test Account');
        testAccount.RecordTypeId = '012A0000000TYdpIAG';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        
        Case testCase = new Case(AccountId = testAccount.Id);
        testCase.CurrencyIsoCode = 'USD';
        testCase.Type = 'Repossession';
        testCase.Status = 'New';

        insert testCase;
        
        Account insertedAccount = [Select Repossession__c, Legal__c from Account where Id =: testAccount.Id];
        
        system.assertEquals(true, insertedAccount.Repossession__c);
        
        Contract_c__c testContract = new Contract_c__c();
        testContract.Account__c = testAccount.Id;
        testContract.Name = 'Test Contract';
        testContract.CurrencyIsoCode = 'USD';
        
        insert testContract;
        
        Asset__c testAsset = new Asset__c();
        testAsset.Account__c = testAccount.Id;
        testAsset.Contract_Number__c = testContract.Id;
        testAsset.Name = 'Test Asset';
        
        insert testAsset;
        
        CaseContract__c testCC = new CaseContract__c();
        testCC.Case__c = testCase.Id;
        testCC.Contract__c = testContract.Id;
        
        
        insert testCC;
        
        CaseAssets__c testCA = new CaseAssets__c();
        testCA.Case__c = testCase.Id;
        testCA.Asset__c = testAsset.Id;
        
        insert testCA;
        
        //testCase.Status = 'Closed';
        //update testCase;
        
        delete testCA;
        delete testCC;
        
        Contract_c__c insertedContract = [Select Repo_Case_Open__c, Repossession__c, Legal__c from Contract_c__c where Id =: testContract.Id];
        Asset__c insertedAsset = [Select Repossession__c, Legal_Flag__c from Asset__c where Id =: testAsset.Id];

        system.assertEquals(true, insertedContract.Repo_Case_Open__c);
        system.assertEquals(true, insertedAsset.Repossession__c);
        
        testCase = new Case(AccountId = testAccount.Id);
        testCase.CurrencyIsoCode = 'USD';
        testCase.Type = 'Legal';
        testCase.Status = 'New';
        testCase.Origin = 'Internal';
        
        insert testCase;
        
        
        testCA = new CaseAssets__c();
        testCA.Case__c = testCase.Id;
        testCA.Asset__c = testAsset.Id;
        
        insert testCA;
        
        delete testCA;
        
        
        
        insertedAsset = [Select Repossession__c, Legal_Flag__c, Legal_Case_Open__c from Asset__c where Id =: testAsset.Id];

        system.assertEquals(true, insertedAsset.Legal_Flag__c);
        system.assertEquals(true, insertedAsset.Legal_Case_Open__c);
        }
        
      }*/
}