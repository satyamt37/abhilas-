@IsTest
public with sharing class GC_CP_CatCreditsSummaryControllerTest {
   @TestSetup
   static void makeData(){
    // Create GP_Properties__c records
    GP_Properties__c adminProfileProperty = new GP_Properties__c(Name = 'Admin Profile ID', value__c = '00e1I0000008i2iQAA');
    GP_Properties__c nacbProfileProperty = new GP_Properties__c(Name = 'NABC Profile ID', value__c = '00e1I0000008i2jQAA');
 	GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00e1I0000008i2iQAA');
	insert new List<GP_Properties__c>{adminProfileProperty, nacbProfileProperty, portalProfileProperty};
        
    // Loyalty Account
    Account loyaltyAcct = new Account(
        Name = 'testAccount',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
        SOURCE__c = 'MX_LTY',
        AccountNumber = '908767899',
        RR_Loyalty_Account_Status__c = 'Active',
        CurrencyIsoCode = 'MXN'
    );
    insert loyaltyAcct; 
       
    // Customer User
    Contact con = new Contact();
    con.AccountId = loyaltyAcct.ID;
    con.FirstName = 'test';
    con.LastName = 'test';
    con.email = 'test@test.com';
    con.Role__c='Rewards';
    con.Contact_Type__c = 'Other';
    con.Role__c = 'Rewards';
    con.Inactive__c = false;
    Insert con;
    
    String username1 = 'a' + Math.random() + '@example.com';
    String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;

    User user1 = new User(
        ContactId = con.Id,
        Username = 'testuser' + System.currentTimeMillis() + '@example.com',
        Email = 'us@example.com',
        FederationIdentifier = username1,
        FirstName = 'Rob',
        LastName = 'example',
        Alias = 'Rob',
        CommunityNickname = 'a' + Math.random(),
        ProfileID = profileId,
        PortalRole = 'Manager',
        LocaleSidKey = 'es_MX',
        LanguageLocaleKey = 'es_MX',
        TimeZoneSidKey = 'America/Los_Angeles',
        EmailEncodingKey = 'UTF-8',
        Portal_Country__c = 'MX',
        Portal_Locale__c = 'es_MX',
        FPD_Division__c = 'Support',
        FPD_Office__c = 'Support',
        Business_Division__c = 'Support',
        Country__c = 'Mexico',
        Cat_Affiliation_Org_Code__c='1234567'
    );
    insert user1;
       

    // Mexico Source Account
    Account mxAcct = new Account(
        Name = 'testMxAccount',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
        SOURCE__c = 'MX_CPC',
        CurrencyIsoCode = 'MXN',
        //RR_Loyalty_Account_ID__c = loyaltyAcct.id,
        RR_Loyalty_Account_Status__c = 'Active',
        CCAN__c = '123456789'
    );
    insert mxAcct;
       
    //Cat Credits
	
       
       Contact con2 = new Contact();
        con2.AccountId = mxAcct.Id;
        con2.FirstName = 'testContact';
        con2.LastName = 'testContact';
        con2.Email = 'testcontact@test.com';
        con2.Role__c='Rewards';
        con2.Contact_Type__c = 'Other';
        con2.Role__c = 'Rewards';
        con2.Inactive__c = false;
        con2.GC_MCF_Created_Contact__c = true;
        Insert con2;
   /*    
    AccountContactRelation accContactRel = new AccountContactRelation();
	accContactRel.AccountId = mxAcct.Id;
	accContactRel.ContactId = con2.Id;
	//accContactRel.Roles = 'Rewards';
	accContactRel.IsActive = true;
	insert accContactRel;*/
       
    //Prospect account
	Account prospectAcct = new Account(
        Name = 'prospectMXAccount',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type'),
        //RR_Loyalty_Account_ID__c = loyaltyAcct.id,
        RR_Loyalty_Account_Status__c = 'Active'
    );
    insert prospectAcct;    
    
    CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
    	Name = 'MX CPC Program',
        Source__c = 'MX_CPC',
        Country__c = 'MX',
        Program_Owner__c = '',
        //Facility_Code__c = 'SB',
        FPD_Legal_Entity__c = 'XYZ',
        //Distribution_Expense_Code_Fees__c = 'Test',
        Distribution_Expense_Code__c =''          
       );
       insert prepaidProgram;
	/*
    CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
        Name = 'MX CPC Program',
        SOURCE__c = 'MX_CPC',
        Country__c = 'Mexico',
        Program_Owner__c = 'Cat Financial',
        Facility_Code__c = 'SB',
   	    FPD_Legal_Entity__c = 'XYZ'
    );
    Insert prepaidProgram;*/

    CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(
        Account__c = mxAcct.Id,
        Source__c = 'MX_CPC',
        CPC_Credit_Type__c	= 'Rewards',
        CPC_Amount_Issued__c = 200,
        CPC_Prepaid_Program__c = prepaidProgram.Id,
        CPC_Expiration_Date__c	= System.Today() + 365,
        CurrencyIsoCode = 'MXN',
       	CPC_Email_Certificate_Status__c = '',
        CPC_Effective_Start_Date__c = System.Today()
    );
    Insert catCredit;
       
       Account cpcMX = new Account(
        Name='cpc Account MX',
      	GC_CA_Email_Certificate_Status__c = 'Certificate Send',
        RR_Loyalty_Account_ID__c = null,
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
        SOURCE__c='MX_CPC',
        Account_Country__c='MX',
        AccountNumber='123987456',
        CurrencyIsoCode = 'MXN'
    );
    Insert cpcMX;
       
       User user2 = new User(
        ContactId = con2.Id,
        Username = username1,
        Email = 'user2@example.com',
        FederationIdentifier = 'johns',
        FirstName = 'John',
        LastName = 'Smith',
        Alias = 'john',
        CommunityNickname = 'a' + Math.random(),
        ProfileID = profileId,
        PortalRole = 'Manager',
        LocaleSidKey = 'es_MX',
        LanguageLocaleKey = 'es_MX',
        TimeZoneSidKey = 'America/Los_Angeles',
        EmailEncodingKey = 'UTF-8',
        Portal_Country__c = 'MX',
        Portal_Locale__c = 'es_MX',
        FPD_Division__c = 'Support',
        FPD_Office__c = 'Support',
        Business_Division__c = 'Support',
        Country__c = 'Mexico',
        IsActive = true
    );
    insert user2;
    
    TA_Country__c countryRec=new TA_Country__c(
        Name='MX',
        Country_Code__c='MX',
        GP_Currency_Code__c='MXN',
        GP_Available_Language_Codes__c = 'es_MX',
        GP_Date_Format__c = 'MM/dd/yyyy'
    );
    Insert countryRec;

    // US CPC Account
    Account cpcAccount = new Account(
        Name='US Test Consolidated Account',
        VAN__c = '1234567890123456',
      	GC_CA_Email_Certificate_Status__c = 'Certificate Send',
        RR_Loyalty_Account_ID__c = null,
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
        SOURCE__c='US_CPC',
        Account_Country__c='US',
        AccountNumber='123987456',
        CurrencyIsoCode = 'USD'
    );
    Insert cpcAccount;

    // US Virtual Account
    Account virtualAcc = new Account(
        Cat_Credit_Account_ID__c = cpcAccount.Id,
        AccountNumber = '77792756301948',
        CCAN__c = '77792756301948',
        VAN__c = '444444',
        PAN__c = '444444',
        Cust_Type_of_Business__c='C',
        SOURCE__c ='TSYS_VPP_US',
        Name='Muriel Bagge',
        Program_ID__c = '123456789',
        Program_Name__c = 'Cat Vantage Rewards PGM',
        Available_Amount__c= 10.00,
        Email_to_send_Certificate__c = 'murielbagge@hotmail.com',
        GC_CA_Email_Certificate_Status__c = 'Certificate Send',
        Effective_Start_Date__c = System.Today(),
        Credit_Expiration_Date__c = System.Today()+365, 
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
    );
    insert virtualAcc;

    Account virtualAcc2 = new Account(
        Cat_Credit_Account_ID__c = cpcAccount.Id,
        AccountNumber = '77792756301948',
        CCAN__c = '77792756301948',
        VAN__c = '333333',
        PAN__c = '333333',
        Cust_Type_of_Business__c='C',
        SOURCE__c ='TSYS_VPP_US',
        Program_ID__c = '123456789',
        Program_Name__c = 'Cat Vantage Rewards PGM',
        Name='Muriel Bagge',
        Available_Amount__c= 5.00,
        Email_to_send_Certificate__c = 'murielbagge@hotmail.com',
        GC_CA_Email_Certificate_Status__c = 'Certificate Send',
        Effective_Start_Date__c = System.Today(),
        Credit_Expiration_Date__c = System.Today()+365, 
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
    );
    insert virtualAcc2;

    // insert new List<Account>{virtualAcc, virtualAcc2};

   } 
   
   @IsTest
   static void getVirtualAccountDataTest(){
    Account cpcAcc = [SELECT Id, Available_Amount__c, CurrencyISOCode FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name='US Test Consolidated Account'];
    List<Account> virtualAcc = [SELECT Id, Name, Cat_Credit_Account_ID__c, Available_Amount__c, CurrencyISOCode FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND Name = 'Muriel Bagge'];
	
       	Contact con = new Contact();
        con.AccountId = cpcAcc.Id;
        con.FirstName = 'testContact';
        con.LastName = 'testContact';
        con.Email = 'testcontact@test.com';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        con.Eligible_for_SMC__c = false;
        con.GC_MCF_Created_Contact__c = true;
        Insert con;
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User u = new User(
            ContactId = con.Id,
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'testcontact@test.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Rob',
            LastName = 'example',
            Alias = 'Rob',
            CommunityNickname = 'a' + Math.random(),
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert u;
       
        List<AccountContactRelation> existingACRs = [SELECT Id FROM AccountContactRelation WHERE AccountId = :cpcAcc.Id AND ContactId = :con.Id];
     	if (existingACRs.isEmpty()) {
        	insert new AccountContactRelation(AccountId = cpcAcc.Id, ContactId = con.Id);
        }
       	System.RunAs(u){     
            Test.startTest();
            
            if(!virtualAcc.isEmpty()){
                System.assertEquals(10.00, virtualAcc[0].Available_Amount__c, 'Available_Amount__c should be 10.00');
                System.assertEquals(5.00, virtualAcc[1].Available_Amount__c, 'Available_Amount__c should be 5.00');
            }
            
            // For getConsolidatedDetails
            GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper resDetails = GC_CP_CatCreditsSummaryController.getConsolidatedDetails(cpcAcc.Id);
    		
            // Only with Virtual Account ID
            GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper result = GC_CP_CatCreditsSummaryController.getVirtualAccountData(cpcAcc.Id, '');
            System.assertNotEquals(null, result, 'Virtual Account should not be null');
            System.assertNotEquals(null, result.totalSum, 'Total Sum Amount should not be null');
            System.assertEquals('USD', result.currencyIsoCode, 'Currency should be USD');
           
            // Blank Check
            GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper res = GC_CP_CatCreditsSummaryController.getVirtualAccountData('', '');
            system.AssertEquals(null, res, 'No Data');
               
            // When only Contact Id is present
            GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper sharedData = GC_CP_CatCreditsSummaryController.getVirtualAccountData('', con.Id);
    
            Test.stopTest(); 
       }
   }   

   @IsTest
    static void getCatCreditAccountDataTest(){        
    //Account loyaltyAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND Name = 'testAccount'];
    //Account cpcAcc = [SELECT Id, Available_Amount__c, CurrencyISOCode FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name='testMxAccount'];
      
    //Contact con = [SELECT Id, LastName FROM Contact WHERE LastName = 'test'];
    User u = [SELECT Id, Name FROM User WHERE FirstName = 'John' AND LastName = 'Smith' LIMIT 1];
    
        
        System.RunAs(u){
             // Mexico Source Account
             Account mxAcct = new Account(
                Name = 'testMxAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                SOURCE__c = 'MX_CPC',
                CurrencyIsoCode = 'MXN',
                //RR_Loyalty_Account_ID__c = loyaltyAcct.id,
                RR_Loyalty_Account_Status__c = 'Active',
                CCAN__c = '123456711'
             );
            insert mxAcct;
            System.debug('mxAcct: ' + mxAcct.id);  
            // Customer User
                Contact con = new Contact();
                con.AccountId = mxAcct.ID;
                con.FirstName = 'test';
                con.LastName = 'testmx';
                con.email = 'testmx@test.com';
                con.Role__c='Rewards';
                con.Contact_Type__c = 'Other';
                con.Role__c = 'Rewards';
                con.Inactive__c = false;
                Insert con;
            
            List<AccountContactRelation> existingACRs = [SELECT Id FROM AccountContactRelation WHERE AccountId = :mxAcct.Id AND ContactId = :con.Id];
     	if (existingACRs.isEmpty()) {
        	insert new AccountContactRelation(AccountId = mxAcct.Id, ContactId = con.Id);
        }
            Test.startTest();
                GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper response = GC_CP_CatCreditsSummaryController.getCatCreditAccountData(mxAcct.Id,con.Id);
                if(response != null){
                    System.AssertEquals(0.00, response.totalSum, 'Zero Cat Credit Balance');
                }
            
                // For getConsolidatedDetails
                GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper resDetails = GC_CP_CatCreditsSummaryController.getConsolidatedDetails(mxAcct.Id);
            
                //Only with Contact ID
                GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper resp = GC_CP_CatCreditsSummaryController.getCatCreditAccountData('',con.Id);
                System.AssertEquals(0.0, resp.totalSum, 'Zero Cat Credit Balance');
            
                //Blank check
                GC_CP_CatCreditsSummaryController.VirtualAccountDetailsWrapper res = GC_CP_CatCreditsSummaryController.getCatCreditAccountData('','');
                system.AssertEquals(null, res, 'No Data');
            Test.stopTest();
        }
    }

    @IsTest
    static void getCatCreditsDataTest(){
    // Mexico Source Account
    Account mxAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'testMxAccount']; 

        List<CPC_Prepaid_Credit__c> result;
        Test.startTest();
        result = GC_CP_CatCreditsSummaryController.getCatCreditsData(mxAcct.Id);
        System.assertNotEquals(null, result, 'Cat credit should not be null');
        Test.stopTest();
    }

    @IsTest
    static void getCatCreditsDataNegativeTest(){
        List<CPC_Prepaid_Credit__c> result;
        Test.startTest();
        result = GC_CP_CatCreditsSummaryController.getCatCreditsData('');
        System.assertEquals(true, result == null, 'Result should not be null');
        Test.stopTest();
    }
    
    @IsTest
    static void getCatCreditsDataTestNA(){
    // US Source Account
    Account acct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'US Test Consolidated Account']; 

        List<Account> result;
        Test.startTest();
        result = GC_CP_CatCreditsSummaryController.getCatCreditDataNA(acct.Id);
        System.assertNotEquals(null, result, 'Cat credit NA - VPP should not be null');
        Test.stopTest();
    }
    
    @IsTest
    static void testgetExportActiveData(){
    // Mexico Source Account
    Account mxAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'US Test Consolidated Account']; 

        List<CPC_Prepaid_Credit_Transaction__c> result;
        Test.startTest();
        result = GC_CP_CatCreditsSummaryController.getExportData(mxAcct.Id);
        Test.stopTest();
    }
    
    @IsTest
    static void testgetExportActiveDataNegative(){
        List<CPC_Prepaid_Credit_Transaction__c> result;
        Test.startTest();
        result = GC_CP_CatCreditsSummaryController.getExportData('');
        System.AssertEquals(true, result == null);
        Test.stopTest();
    }

   	// ExportData Method for North America
	@IsTest
    static void testgetExportActiveData_NA(){
    // US Source Account
    Account acct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'testMxAccount']; 

        List<Transaction_History__c> result;
        Test.startTest();
        result = GC_CP_CatCreditsSummaryController.getExportDataNA(acct.Id);
        Test.stopTest();
    }
    
    static testMethod void testIsINTCountry(){
    Account mxAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'testMxAccount']; 
        try{
            Boolean result = GC_Utility.isInternalPortalUser();
            Test.startTest();
            GC_CP_CatCreditsSummaryController.countryDetails('WF',mxAcct.Id);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
    }
    
    @isTest
    static void testGetCPCAccountContactDetails_Internal() {
        Account mxAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'testMxAccount'];   
        CPC_Prepaid_Credit__c catCredit = [SELECT Id, Name, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c FROM CPC_Prepaid_Credit__c WHERE CPC_Prepaid_Program__r.Name = 'MX CPC Program'];
        
        Contact con1 = new Contact();
        con1.AccountId = mxAcct.Id;
        con1.FirstName = 'testContact';
        con1.LastName = 'testContact';
        con1.Email = 'testcontact@test.com';
        con1.Contact_Type__c = 'Other';
        con1.Role__c = 'Rewards';
        con1.Inactive__c = false;
        con1.GC_MCF_Created_Contact__c = true;
        Insert con1;
            
        Contact con2 = new Contact();
        con2.AccountId = mxAcct.Id;
        con2.FirstName = 'testContact';
        con2.LastName = 'testContact';
        con2.Email = 'testcontact@test.com';
        con2.Contact_Type__c = 'Other';
        con2.Role__c = 'Rewards';
        con2.Inactive__c = false;
        con2.GC_MCF_Created_Contact__c = false;
        Insert con2;

        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'System Administrator'][0].Id;

        User user1 = new User(
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Rob',
            LastName = 'example',
            Alias = 'Rob',
            CommunityNickname = 'a' + Math.random(),
            ProfileID = profileId1,
            PortalRole = 'Manager',
            LocaleSidKey = 'es_US',
            LanguageLocaleKey = 'es_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'MX',
            Portal_Locale__c = 'es_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'Mexico',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert user1;
        
        Test.startTest();
        System.runAs(user1) {
            Boolean result = GC_Utility.isInternalPortalUser();
            System.assert(result, 'The user should be recognized as internal.');
                       
             List<Contact> associatedContacts = [
                SELECT Id, FirstName, LastName, Email
                FROM Contact
                WHERE Id IN (
                    SELECT ContactId 
                    FROM AccountContactRelation 
                    WHERE AccountId = :mxAcct.Id
                )
            ];
            
            if (result != null) {
                // getDetails InternalUser call
            	GC_CP_CatCreditsSummaryController.ContactDetailsWrapper results = GC_CP_CatCreditsSummaryController.getCPCAccountContactDetails(mxAcct.Id, catCredit.Id);
            	System.assertNotEquals(null, results, 'contacts Returned successfully');
                
                // CreateSMC InternalUser Call - negative scenario
                GC_CP_CatCreditsSummaryController.createSMC(catCredit.Id, con1.Id, false, false);
    			
                CPC_Prepaid_Credit__c updatedCatCredit = [SELECT CPC_Email_Certificate_Status__c FROM CPC_Prepaid_Credit__c WHERE Id =: catCredit.Id];
                System.assertEquals('Certificate Resend', updatedCatCredit.CPC_Email_Certificate_Status__c, 'Certificate status should not be null.');
    
                Contact updatedContact = [SELECT Eligible_for_SMC__c FROM Contact WHERE Id = :con1.Id];
                System.assertEquals(false, updatedContact.Eligible_for_SMC__c, 'Eligible_for_SMC should not get updated.');
            }
            
		}
        Test.stopTest();
    }
    
    @isTest
    static void testGetCPCAccountContactDetails_NA() {
        Account usCCCAcct = [SELECT Id, Name, VAN__c, AccountNumber, GC_CA_Email_Certificate_Status__c, RR_Loyalty_Account_ID__c FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'US Test Consolidated Account'];   
        Account catCreditNA = [SELECT Id, Name, GC_CA_Email_Certificate_Status__c, Effective_Start_Date__c, Credit_Expiration_Date__c, Email_to_send_Certificate__c, Cat_Credit_Account_ID__c FROM Account WHERE Cat_Credit_Account_ID__c =: usCCCAcct.Id AND RecordType.DeveloperName = 'Virtual_Account_Type' LIMIT 1];
        Contact con = new Contact();
        con.AccountId = catCreditNA.Id;
        con.FirstName = 'testContact';
        con.LastName = 'testContact';
        con.Email = 'testcontact@test.com';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        con.Eligible_for_SMC__c = false;
        con.GC_MCF_Created_Contact__c = true;
        Insert con;

        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;

        User u = new User(
            ContactId = con.Id,
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Rob',
            LastName = 'example',
            Alias = 'Rob',
            CommunityNickname = 'a' + Math.random(),
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert u;
        
        AccountShare accShareCCC = New AccountShare(
        	accountId = usCCCAcct.Id,
            UserOrGroupId = u.Id,
            AccountAccessLevel = 'Edit',
            OpportunityAccessLevel = 'Read'
        );
        Insert accShareCCC;
        
        AccountShare accShare = New AccountShare(
        	accountId = catCreditNA.Id,
            UserOrGroupId = u.Id,
            AccountAccessLevel = 'Edit',
            OpportunityAccessLevel = 'Read'
        );
        Insert accShare;
        
        System.runAs(u) {                       
        	Test.startTest();
        	GC_CP_Countries_Config__mdt countryData = GC_CP_CatCreditsSummaryController.isInternationalCountry(u.Portal_Country__c);
            Boolean isNAUser = countryData.Is_North_America_Enabled__c;
            GC_CP_CatCreditsSummaryController.ContactDetailsWrapper result = GC_CP_CatCreditsSummaryController.getCPCAccountContactDetails(usCCCAcct.Id, catCreditNA.Id);
           	System.assertNotEquals(null, result, 'contact Returned successfully');
                
            //CreateSMC - negative scenario(Marketing) - user email does not match with contact email/ and config is false
            GC_CP_CatCreditsSummaryController.createSMC(catCreditNA.Id, con.Id, true, true);
    		
        	Test.stopTest();
        }
    }
    
    @isTest
    static void testSMC_NA() {
        Account usCCCAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'US Test Consolidated Account'];   
        Account catCreditNA = [SELECT Id, Name, GC_CA_Email_Certificate_Status__c, Effective_Start_Date__c, Credit_Expiration_Date__c, Email_to_send_Certificate__c, Cat_Credit_Account_ID__c FROM Account WHERE Cat_Credit_Account_ID__c =: usCCCAcct.Id AND RecordType.DeveloperName = 'Virtual_Account_Type' LIMIT 1];

        Contact con = new Contact();
        con.AccountId = catCreditNA.Id;
        con.FirstName = 'testContact';
        con.LastName = 'testContact';
        con.Email = 'testcontact@test.com';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        con.Eligible_for_SMC__c = false;
        con.GC_MCF_Created_Contact__c = true;
        Insert con;
        
        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GP_Available_Language_Codes__c = 'en_US';
        countryUS.GP_Date_Format__c = 'MM/dd/yyyy';
        insert countryUS;

        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;

        User u = new User(
            ContactId = con.Id,
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'testcontact@test.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Rob',
            LastName = 'example',
            Alias = 'Rob',
            CommunityNickname = 'a' + Math.random(),
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = countryUS.Name,
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert u;
        
        AccountShare accShare = New AccountShare(
        	accountId = catCreditNA.Id,
            UserOrGroupId = u.Id,
            AccountAccessLevel = 'Edit',
            OpportunityAccessLevel = 'Read'
        );
        Insert accShare;
        
        System.runAs(u) {                       
        	Test.startTest();
            List<TA_Country__c> testCountries = [SELECT ID, Country_Code__c, GP_Date_Format__c FROM TA_Country__c WHERE Country_Code__c = 'US'];
        	GC_CP_Countries_Config__mdt countryData = GC_CP_CatCreditsSummaryController.isInternationalCountry(u.Portal_Country__c);
            Boolean isNAUser = countryData.Is_North_America_Enabled__c;
            GC_CP_CatCreditsSummaryController.ContactDetailsWrapper result = GC_CP_CatCreditsSummaryController.getCPCAccountContactDetails(usCCCAcct.Id, catCreditNA.Id);
           	System.assertNotEquals(null, result, 'contact Returned successfully');
                
            //CreateSMC - Positive scenario(SMC) - user email matched with contact email/ and config is true
            GC_CP_CatCreditsSummaryController.createSMC(catCreditNA.Id, con.Id, true, true);
    			
        	Test.stopTest();
        }
    }
    
    @IsTest
    static void testGetCPCAccountContactDetails_Customer(){
    // Mexico Source Account
    Account mxAcct = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'testMxAccount']; 
    CPC_Prepaid_Credit__c catCredit = [SELECT Id, Name, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c FROM CPC_Prepaid_Credit__c WHERE Account__c =: mxAcct.Id];

    User u2 = [SELECT Id, ContactId, Username, FirstName, LastName FROM User WHERE LastName = 'Smith' AND Email = 'user2@example.com' AND IsActive = true AND ContactId != null LIMIT 1];
	Contact contact = [SELECT Id, Name FROM Contact WHERE LastName = 'testContact'];
        
        Test.startTest();
            System.runAs(u2){
                List<TA_Country__c> testCountries = [SELECT ID, Country_Code__c, GP_Date_Format__c FROM TA_Country__c WHERE Country_Code__c = 'MX'];
                //getDetails Customer call
                GC_CP_CatCreditsSummaryController.ContactDetailsWrapper result = GC_CP_CatCreditsSummaryController.getCPCAccountContactDetails(mxAcct.Id, catCredit.Id);
                //System.assertNotEquals(null, result.contacts[0].Email, 'Contact Email should not be null');
               
                //CreateSMC Customer call
                GC_CP_CatCreditsSummaryController.createSMC(catCredit.Id, contact.Id, true, false);
                
                catCredit = [SELECT CPC_Email_Certificate_Status__c FROM CPC_Prepaid_Credit__c WHERE Id = :catCredit.Id];
        		System.assertEquals(GC_Constants.CERTIFICATE_RESENT, catCredit.CPC_Email_Certificate_Status__c, 'Status should be updated to CETIFICATE_RESENT');
        
                contact = [SELECT Eligible_for_SMC__c FROM Contact WHERE Id = :contact.Id];
                System.assert(contact.Eligible_for_SMC__c, 'Contact should be eligible for SMC');
				
            }
        Test.stopTest();
    }
    
    //Negative Test
	@IsTest
    static void isIntlCountry(){
        Test.StartTest();
        GC_CP_CatCreditsSummaryController.isInternationalCountry(null);
        Test.StopTest();
    }
}