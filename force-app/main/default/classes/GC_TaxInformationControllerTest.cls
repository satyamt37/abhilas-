@istest
private class GC_TaxInformationControllerTest {
    @testsetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();

        GC_TestUtil.createTetsGPCountrySettings();

        /*SB_Ref_Table__c refTableEntry = new SB_Ref_Table__c(Name = 'Tax Letter', Country_Code__c = 'CN', Object__c = 'Call_Plan', 
                                                            Language__c = 'English', Company_Code__c = 'testcode', Letter_Code__c = 'testcode', 
                                                            Letter_Description__c = 'test', Class__c = 'test');
        insert refTableEntry;
        */

        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        
        //create test user
        User user1 = GC_TestUtil.createUser(acc);
        
        //create test contracts
        Contract_c__c testContract = GC_TestUtil.createContract(acc);
        testContract.Country_code__C = 'CN';
        Contract_c__c testContract2 = GC_TestUtil.createContract(acc);

        //create test assets
        Asset__c testAsset = GC_TestUtil.createAsset(testContract, '000001');
        Asset__c testAssets = GC_TestUtil.createAsset(testContract2, '000002');
    }

    @istest
    static void testGet_Assets(){
        List<Contract_c__c> testContracts = [Select Id from Contract_c__c];

        GC_TaxInformationController.Get_Assets getAssets = new GC_TaxInformationController.Get_Assets();
        list<Asset__c> assets = getAssets.getAssets(testContracts);
        System.assert(assets.size() == 2);
    }

    @istest
    static void testgetTaxInformationWithInvalidDate(){
        List<Contract_c__c> testContracts = [Select Id,Name,Account__c from Contract_c__c];
        Date futureDate = Date.today().addMonths(1);

        GC_TaxInformationController.TaxInformationResponse response = GC_TaxInformationController.getTaxInformation(testContracts[0].Id, 
            String.valueof(futureDate.year()), String.valueof(futureDate.month()), testContracts[0].Account__c);
        System.assert(response.isSuccess == false);
        
    }

    @istest
    static void testgetTaxInformationWithValidDate(){
        List<Contract_c__c> testContracts = [Select Id,Name,Account__c from Contract_c__c];
        Date futureDate = Date.today().addMonths(-1);

        Test.setMock(WebServiceMock.class, new CP_TaxInfoControllerCallMock()); 
        Test.startTest();
        GC_TaxInformationController.TaxInformationResponse response = GC_TaxInformationController.getTaxInformation(testContracts[0].Id, 
            String.valueof(futureDate.year()), String.valueof(futureDate.month()), testContracts[0].Account__c);
        Test.stopTest();
       // System.assert(response.isSuccess == true);
       System.assertNotEquals(null, response);
    }
    
    @istest
    static void testcontract(){
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acc.Id;
        insert cont;
        SB_Account_Letter__c objAcc = new SB_Account_Letter__c(Account__c = acc.Id);
        insert objAcc;
        Letter_Reference_Table__mdt testLetter;
            testLetter = [
                SELECT Letter_Name__c, Letter_Code__c,Company_Code__c,Country_Code__c,Class__c FROM 

                Letter_Reference_Table__mdt 
                LIMIT 1
            ];
        
        Asset__c testAsset =[select id,SerialNumber__c,Asset__c.Contract_Number__c from Asset__c where SerialNumber__c='000001'];
        
        Test.startTest();
                
        Contract_c__c queryContract = GC_TaxInformationController.getContractInfo(cont.Id);
       // GC_TaxInformationController.getAccnts();
        GC_TaxInformationController.Load_Assets(new List<Asset__c>{testAsset},objAcc,testLetter,new List<Asset__c>{testAsset});
        Test.stopTest();
    }
    
        @istest
    static void testgetTaxInformationWithEmptyLetterType(){

        User portalUser = GP_TestData.createTestPortalUser();







        List<GP_CountrySettings__c> vals = GP_CountrySettings__c.getAll().values();
        list<GP_CountrySettings__c> updatecountry = new list<GP_CountrySettings__c>();
        for (GP_CountrySettings__c con: vals) {
            con.GP_Tax_Letter_Type__c = '';
            updatecountry.add(con);
        }
         update updatecountry;
        
        List<Contract_c__c> testContracts = [Select Id,Name,Account__c from Contract_c__c];
        Date futureDate = Date.today().addMonths(-1);

        System.runAs(portalUser){
            Test.setMock(WebServiceMock.class, new CP_TaxInfoControllerCallMock()); 
            Test.startTest();

            GC_TaxInformationController.TaxInformationResponse response = GC_TaxInformationController.getTaxInformation(testContracts[0].Id, 
                String.valueof(futureDate.year()), String.valueof(futureDate.month()), testContracts[0].Account__c);
                List<Account> accounts = GC_TaxInformationController.getAccnts();
                System.assert(accounts.size() > 0);
            Test.stopTest();
        }
        
       // System.assert(response.isSuccess == false);
    }




}