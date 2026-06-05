@isTest
private class GC_SearchControllerTest {
    
    @isTest 
    static void testSearchWithContractNumber() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();

        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Account__c = acct.Id;
        cont.Name = '001-1234567-000';
        update cont;

        
        GC_SearchController.SearchResponse response = GC_SearchController.searchContracts('001-1234567-000');
        System.assert(response.isSuccess);
        System.assert(!response.conts.isEmpty());
        
        //Duplicate cont #'s'
        Contract_c__c cont2 = GP_TestData.createTestPortalContract();
        cont2.Account__c = acct.Id;
        cont2.Name = '001-1234567-000';
        cont2.source__c = 'FCC';
        update cont2;

        response = GC_SearchController.searchContracts('001-1234567-000');
        System.assert(response.conts.size() == 2);
        
    }
    @isTest
    static void testisCatCard(){
         Account acct = new Account(
            Name = 'Test Portal Account',
           // recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            AccountNumber= '1234',
            Account_Country__c = 'CN' // Data added...
        );
        insert acct;
        
        GC_SearchController.SearchResponse response = GC_SearchController.searchCatcard('1234');
        System.assert(response.sendToAccountResults == true);
    }

    @isTest
    static void testisVanatageCard(){
         Account acct = new Account(
            Name = 'Test Portal Account',
           // recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            AccountNumber= '1234',
            Account_Country__c = 'CN' // Data added...
        );
        insert acct;
        
        GC_SearchController.SearchResponse response = GC_SearchController.searchCatcard2('1234');
        //System.assert(response.sendToAccountResults == true);
    }
    
    @isTest
    static void testCatCreditCard(){
    	Account acct = new Account(
            Name = 'Test Portal Account',
           // recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US',
            AccountNumber= '1234567890123456',
            Account_Country__c = 'US' // Data added...
        );
        insert acct;
        
        Account ltyMX = new Account(
            Name = 'Test MX lty Account',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            source__c = 'MX_LTY',
            AccountNumber= '1234567890123456',
            Account_Country__c = 'MX',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert ltyMX;
        
        Account acctMX = new Account(
            Name = 'Test Portal Account',
           // recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'MX_CPC',
            AccountNumber= '1234567890123111',
            Account_Country__c = 'MX',
            RR_Loyalty_Account_ID__c = ltyMX.Id
        );
        insert acctMX;
        
        Account accVPP = new Account(
            Name = 'Test Portal Account',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            source__c = 'TSYS_VPP_MX',
            VAN__c= '1234567890123222',
            Account_Country__c = 'MX',
            RR_Loyalty_Account_ID__c = ltyMX.Id
        );
        insert accVPP;
        
        List<GC_CP_Countries_Config__mdt> countryConfigs = [Select Id, Label, Is_North_America_Enabled__c From GC_CP_Countries_Config__mdt];
        
        Test.startTest();
        GC_SearchController.SearchResponse response = GC_SearchController.searchCatCredit('1234567890123456');
        GC_SearchController.SearchResponse responseMX = GC_SearchController.searchCatCredit('1234567890123111');
        GC_SearchController.SearchResponse responseVPP = GC_SearchController.searchCatCredit('1234567890123222');
        Test.stopTest();
        System.assert(response.isSuccess == true);
    }

    @isTest 
    static void testupdateUserData() {
        GC_SearchController.updateUserData();

        //assert user data is updated
        GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
        System.assert(userData.isCommAcctUser__c == true);
        System.assert(userData.isLeaseLoanUser__c == true);
    }
    
        @isTest 
    static void testUserInfo() {
        
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();

        User u = GP_TestData.createTestDealerUser();
        u = [select contactId from user where id = :u.id];
                Test.startTest();
        system.runAs(u){
        GC_SearchController.CustomMCF_Data data = GC_SearchController.getUserInfo();

        //assert user data is updated
        GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
        //System.assert(data.isCommAcctUser__c == true);
            }
         Test.stopTest();
    }

    @isTest 
    static void testInvalidContractNumber() {
        GC_SearchController.SearchResponse response = GC_SearchController.searchContracts('001-1234567-000'); 
        System.assert(response.invalidCont == true);
    }

    @isTest 
    static void testSearchContractDealerSerial() {
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();

        User u = GP_TestData.createTestDealerUser();
        u = [select contactId from user where id = :u.id];
        Account acct = [select id from account where id in (select accountId from contact where id = :u.contactId)];
        acct.RecordTypeID = AdminUtility.getAccountRecordTypeId('Unison_Dealer_Account_Type');
        update acct;
        
        
        //Move contract underneath dealer account
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Name = '001-1234567-000';
        cont.Account__c = acct.Id;
        cont.Dealer_Name__c = acct.Id;
        update cont;
        
        insert new Asset__c (Name = 'A', contract_number__c = cont.Id, account__c = acct.Id, serialnumber__c = '12345');
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        Test.startTest();
        system.runAs(u){
          GC_SearchController.SearchResponse response = GC_SearchController.searchContracts('001-1234567-000');     
               
        }
        Test.stopTest();
    }

    //method to cover search by serial number logic
    @isTest 
    static void testSearchContractByAssetSerialNumber() {
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();

        User u = GP_TestData.createTestDealerUser();
        u = [select contactId from user where id = :u.id];
        Account acct = [select id from account where id in (select accountId from contact where id = :u.contactId)];
        acct.RecordTypeID = AdminUtility.getAccountRecordTypeId('Unison_Dealer_Account_Type');
        update acct;
        
        
        //Move contract underneath dealer account
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Name = '001-1234567-000';
        cont.Account__c = acct.Id;
        cont.Dealer_Name__c = acct.Id;
        update cont;
        
        insert new Asset__c (Name = 'A', contract_number__c = cont.Id, account__c = acct.Id, serialNumber__c = '12345');
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        GC_SearchController.SearchResponse response;
        Test.startTest();
        system.runAs(u){
            System.debug('***running serial number logic');
          response = GC_SearchController.searchContracts('12345');            
        }
        Test.stopTest();
        System.assert(response.searchContractId != null);
    }
    
       @isTest 
    static void testSearchContractsByAssetSerialNumberWithAContract() {
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.InsertCustomerSiteProfileId();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        //User u = GP_TestData.createTestAdminUser('testUser');
        
        User u = new User(
            email = 'testuser@test.com',
            Username = 'testcontractuser@test.com',
            FederationIdentifier = 'test123',
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtest',
            CommunityNickname = 'testu',
            ProfileID = [Select id from Profile where Name = 'System Administrator' limit 1].id,
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert u;
        
        //Move contract underneath dealer account
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Name = '001-1234567-000';
        cont.Account__c = acct.Id;
        update cont;
       
        Asset__c asset = new Asset__c (Name = 'A', contract_number__c = cont.Id, account__c = acct.Id, serialNumber__c = '12345');
        insert asset;
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        GC_SearchController.SearchResponse response;
       Test.startTest();
        system.runAs(u){
            System.debug('***running serial number logic');
          	response = GC_SearchController.searchContracts('12345');     
        }
       Test.stopTest();
       System.assert(response.searchContractId != null);
    } 
    
          @isTest 
    static void testSearchContractsByAssetSerialNumberWithMultipleContracts() {
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.InsertCustomerSiteProfileId();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        //User u = GP_TestData.createTestAdminUser('testUser');
        
        User u = new User(
            email = 'testuser@test.com',
            Username = 'testcontractuser@test.com',
            FederationIdentifier = 'test123',
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtest',
            CommunityNickname = 'testu',
            ProfileID = [Select id from Profile where Name = 'System Administrator' limit 1].id,
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert u;        
        
        //Move contract underneath dealer account
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Name = '001-1234567-000';
        cont.Account__c = acct.Id;
        cont.contract_status__c = 'Active';
        update cont;
        
        Contract_c__c cont1 = GP_TestData.createTestPortalContract();
        cont1.Name = '002-1234567-000';
        cont1.Account__c = acct.Id;
        cont1.contract_status__c = 'Active';
        update cont1;
       
        List<Asset__c> assets = new List<Asset__c>();
        Asset__c asset1 = new Asset__c (Name = 'A', contract_number__c = cont.Id, account__c = acct.Id, serialNumber__c = '12345');
        assets.add(asset1);
        Asset__c asset2 = new Asset__c (Name = 'B', contract_number__c = cont1.Id, account__c = acct.Id, serialNumber__c = '12345');
        assets.add(asset2);
        insert assets;
        
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        insert new Contract_c__Share(ParentId = cont1.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        GC_SearchController.SearchResponse response;
        Test.startTest();
        system.runAs(u){
            System.debug('***running serial number logic');
          	response = GC_SearchController.searchContracts('12345');       
        }
       Test.stopTest();
       System.assert(response.searchContractId != null);
    }
     
    @isTest 
    static void testSearchCVAContract() { 
       // String recordTypeDeveloperName = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);  
        String CVA_SOURCEDB =GC_CVA_Setting__mdt.getInstance('CVA_Source_Database').Value__c;
        
        Account acct = GC_TestUtil.createCustomerAccount('test');
  
        Contract_c__c cont1 = new Contract_c__c(
            Name = '001-test-000',
            Source__c = 'US_CFAS_OU',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            Country_Code__c = 'US',
            CVA_Status__c = 'Active',
            Account__c = acct.Id
        );
        insert cont1;
        Id contractrecordtype = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();        
        cont1.RecordTypeId = contractrecordtype;
        update cont1;
        
        Contract_c__c cont2 = new Contract_c__c(
            Name = '002-test-000',
            Source__c = 'US_CFAS_OU',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            Country_Code__c = 'US',
            CVA_Status__c = 'Active'
        );
        insert cont2;
        cont2.RecordTypeId = contractrecordtype;
        update cont2;
        
		Id aftermarketRecordTypeId = Asset__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket').getRecordTypeId();
        List<Asset__c> assets = new List<Asset__c>();
        Asset__c asset1 = new Asset__c (Name = 'A', contract_number__c = cont1.Id, account__c = acct.Id, SerialNumber__c = '12345', CVA_Status__c = 'Active', RecordtypeId = aftermarketRecordTypeId, SOURCE__c='US_CFAS_OU');
        assets.add(asset1);
        Asset__c asset2 = new Asset__c (Name = 'B', contract_number__c = cont2.Id, account__c = acct.Id, SerialNumber__c = '123456', CVA_Status__c = 'Active', RecordtypeId = aftermarketRecordTypeId, SOURCE__c='US_CFAS_OU');
        assets.add(asset2);
        insert assets;

		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');

		System.runAs(testUser){
			Test.startTest();
            GC_SearchController.SearchResponse response1 = GC_SearchController.searchCVAContracts('001-test-000');
            GC_SearchController.SearchResponse response2 = GC_SearchController.searchCVAContracts('12345');
            GC_SearchController.SearchResponse response3 = GC_SearchController.searchCVAContracts('002-test-000');
			Test.stopTest();
			System.assert(response1.isSuccess);
            System.assert(!response1.conts.isEmpty());
            System.assert(response2.searchAssetId != null); 
            System.assert(response3.ccan == null);
            System.assertEquals(true, response3.invalidCont);
		}
    }
    // End  
}