@isTest
public with sharing class GP_ContractSharing_UT {
    public static testMethod void testGetUsersWhenNoUsers(){
        List<User> users = new GP_ContractSharing().getUsers(new List<Account>());
        system.assertEquals(0, users.size());
    }
    
    private static void createCoutries(){
        List<TA_Country__c> countryList = new List<TA_Country__c>();
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            Source_DB__c = 'MX_CFMS_OU',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill'
        );
        
        
        TA_Country__c countryRec2=new TA_Country__c(
            Name='CA',
            Country_Code__c='CA',
            GC_CA_Blocked_Comm_Acct_Statuses__c='',
            Source_DB__c = 'CA_CFSLU_OU;CA_CFSL_OU;CA',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill'
        );
        
        TA_Country__c countryRec3=new TA_Country__c(
            Name='NZ',
            Country_Code__c='NZ',
            Source_DB__c = 'US;FCC;US_CFSC_OU',
            GC_CA_Blocked_Comm_Acct_Statuses__c='',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill'
        );
        
        countryList.add(countryRec);
        countryList.add(countryRec2);
        countryList.add(countryRec3);
        insert countryList;
    }

    public static testMethod void testGetUsersWhenThereAreUsers(){
        GP_TestData.addPortalManagerOverageIDForTests();
        Account account = createDealerAccount('00Z56700000');
        User user = createUser(account);
        User user2 = createUser(account);
        
        List<Account> accounts = new List<Account>();
        accounts.add(account);
        List<User> users = new GP_ContractSharing().getUsers(accounts);
        system.assertEquals(2, users.size());
    } 
    
    public static testMethod void testCreateAccountShare(){
        GP_TestData.addPortalManagerOverageIDForTests();
        Account account = createDealerAccount('00Z56700000');
        User user = createUser(account);
        new GP_ContractSharing().createAccountShare(user, account.id);
        List<AccountShare> accountShares = [SELECT Id FROM AccountShare WHERE UserOrGroupId =:user.id];
        system.assertEquals(1, accountShares.size());
    }
    
    public static testMethod void testCreateAccountShares(){
        GP_TestData.addPortalManagerOverageIDForTests();

        Account account = createDealerAccount('00Z56700000');
        Account account1 = createDealerAccount('00Z56700001');
        User user = createUser(account);
        List<Account> acList = new list<Account>();
        acList.add(account);
        acList.add(account1);
        
        new GP_ContractSharing().createAccountShares(user, acList);
        List<AccountShare> accountShares = [SELECT Id FROM AccountShare WHERE UserOrGroupId =:user.id];
        system.assertEquals(2, accountShares.size());
    }
    
    
    
    
    public static testMethod void testgetSiblingDealers(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        Account account = createDealerAccountCN('00Z56700000');
        Account account1 = createDealerAccountCN('00Z56700001');
        User user = createUser(account);
        List<Account> acList = new list<Account>();
        acList.add(account);
        acList.add(account1);
        new GP_ContractSharing().getSiblingDealers(account.Id);
        System.assertnotEquals(null,new GP_ContractSharing().getUsers(acList));
        GP_TestData.createCountrySettingsForChina();
        User u = GP_TestData.createTestPortalUser();
        Contract_c__c con1 = createContractCN(account);
        insert new Contract_c__Share(ParentId = con1.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        Asset__c testAsset = new Asset__c (Name = 'test Asset', Contract_Number__c = con1.Id, Account__c = account.Id, serialNumber__c = '12345',source__c = 'CN_CCFL_OU'); //added source__c - Suprotim
        insert testAsset;
        System.runas(u){
            System.assertNotEquals(null,new GP_ContractSharing().getContractNumber('12345'));
            System.assertnotEquals(null,new GP_ContractSharing().getDealerContracts(user.Id,con1.Id));
        }
    }
    
    public static testMethod void testDeleteDisposableContact(){
        
        Account firstAccount = createDealerAccount('00A1200000000');
        Contact firstDealer = createContact(firstAccount);
            new GP_ContractSharing().deleteDisposableContact(firstDealer);
    }
    
    
    public static testMethod void testaddCommercialAccountChildren(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        Account account = createDealerAccountCN('00Z56700000');
        Account account1 = createDealerAccountCN('00Z56700001');
        User user = createUser(account);
        List<Account> acList = new list<Account>();
        acList.add(account);
        acList.add(account1);
        new GP_ContractSharing().getSiblingDealers(account.Id);        
        System.assertnotEquals(null,new GP_ContractSharing().getUsers(acList));
        GP_TestData.createCountrySettingsForChina();
        User u = GP_TestData.createTestPortalUser();
        Contract_c__c con1 = createContractCN(account);
        new GP_ContractSharing().getSiblingDealers(account.Id);
        insert new Contract_c__Share(ParentId = con1.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        Asset__c testAsset = new Asset__c (Name = 'test Asset', Contract_Number__c = con1.Id, Account__c = account.Id, serialnumber__c = '12345');
        insert testAsset;
        List<Contract_c__c> conList = new List<Contract_c__c>();
        conList.add(con1);  
        
        System.runas(u){
            new GP_ContractSharing().addCommercialAccountChildren(acList,user);
            new GP_ContractSharing().updateContractInvoices(con1,'123456789');            
            System.Assertnotequals(null,GP_ContractSharing.getAssets(con1.Id));
            System.Assertnotequals(null,GP_ContractSharing.getAssetsBySerial('12345',conList));
            System.Assertnotequals(null,GP_ContractSharing.checkContractCount(acList));
            System.Assertnotequals(null,GP_ContractSharing.checkCommAcctCount(acList));
        }
    }
    
    public static testMethod void testCreateContractShares(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        Account account = createDealerAccount('00Z56700000');
        Account account1 = createDealerAccount('00Z56700001');
        User user = createUser(account);
        List<Account> acList = new list<Account>();
        acList.add(account);
        acList.add(account1);
        
        new GP_ContractSharing().createContractShares(user, acList);
        List<Contract_c__Share> accountShares = [SELECT Id FROM Contract_c__Share WHERE UserOrGroupId =:user.id];
        system.assertEquals(0, accountShares.size());
    }
    
    public static testMethod void testCreateContractShareDealer(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        Account account = createDealerAccount('00Z56700000');
        Account account1 = createDealerAccount('00Z56700001');
        User user = createUser(account);
        Contract_c__c con1 = createContract(account);
        Contract_c__c con2= createContract(account1);
        List<Contract_c__c> conList = new List<Contract_c__c>();
        conlist.add(con1);
        conlist.add(con2);
        new GP_ContractSharing().CreateContractShareDealer(user, conlist);
        List<Contract_c__Share> accountShares = [SELECT Id FROM Contract_c__Share WHERE UserOrGroupId =:user.id];
        system.assertEquals(2, accountShares.size());
    }
    
    
    public static testMethod void testbackupManualSharing(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        //User user = GP_TestData.createTestPortalUser();
        User user =[select id from user where id =: userinfo.getuserid() limit 1];
         Account account = createDealerAccount('00Z56700000');
        account.ownerId = user.Id; 
        update account; 
        Account account1 = createDealerAccount('00Z56700001');
        account1.ownerId = user.Id;
        update account1;
        List<Account> acList = new list<Account>();
        acList.add(account);
        acList.add(account1);
        Map<Id, Account> acMap = new Map<Id, Account>();
        acMap.put(account.Id,account);
        acMap.put(account1.Id,account1);
        //new GP_ContractSharing().backupManualSharing(acList, acMap);
        
        
        User user1 = createUser(account);
        Account account3 = createDealerAccount('00Z56700003');
        account3.ownerId = user1.Id;
        account3.RecordTypeId = GP_ContractSharing.CUSTOMER_ACCOUNT;
        update account3; 
        Account account4 = createDealerAccount('00Z5670004');
        account4.ownerId = user1.Id;
        account4.RecordTypeId = GP_ContractSharing.UNISON_CUSTOMER_ACCOUNT;
        update account4;
        Map<Id, Account> acMap1 = new Map<Id, Account>();
        acMap1.put(account3.Id,account);
        acMap1.put(account4.Id,account1);
        List<Account> acList1 = new list<Account>();
        acList1.add(account3);
        acList1.add(account4);
        new GP_ContractSharing().backupManualSharing(acList1, acMap1);
    }
    
    
     public static testMethod void testrestoreManualSharing(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        //User user = GP_TestData.createTestPortalUser();
        User user =[select id from user where id =: userinfo.getuserid() limit 1];
         Account account = createDealerAccount('00Z56700000');
        account.ownerId = user.Id; 
        account.RecordTypeId = GP_ContractSharing.CUSTOMER_ACCOUNT;
        account.transfer_tech__c='AccountShare:{AccountId='+account.Id+', UserOrGroupId='+user.Id+', AccountAccessLevel=All, OpportunityAccessLevel=All}';
        update account; 
        Account account1 = createDealerAccount('00Z56700001');
        account1.ownerId = user.Id;
        account1.RecordTypeId = GP_ContractSharing.UNISON_CUSTOMER_ACCOUNT;
        account1.transfer_tech__c='AccountShare:{AccountId='+account.Id+', UserOrGroupId='+user.Id+',AccountAccessLevel=All, OpportunityAccessLevel=All}';
        update account1;
        List<Account> acList = new list<Account>();
        acList.add(account);
        acList.add(account1);
        Map<Id, Account> acMap = new Map<Id, Account>();
        acMap.put(account.Id,account);
        acMap.put(account1.Id,account1);
        //new GP_ContractSharing().restoreManualSharing(acList, acMap);
        
        
        
        User user1 = createUser(account);
        Account account3 = createDealerAccount('00Z56700003');
        account3.ownerId = user.Id;
        account3.RecordTypeId = GP_ContractSharing.CUSTOMER_ACCOUNT;
        account3.transfer_tech__c='AccountShare:{AccountId='+account3.Id+', UserOrGroupId='+user.Id+', AccountAccessLevel=All, pportunityAccessLevel=All}';
        update account3; 
        Account account4 = createDealerAccount('00Z5670004');
        account4.ownerId = user1.Id;
        account4.RecordTypeId = GP_ContractSharing.UNISON_CUSTOMER_ACCOUNT;
        account4.transfer_tech__c='AccountShare:{AccountId='+account4.Id+',UserOrGroupId='+user1.Id+',AccountAccessLevel=All, OpportunityAccessLevel=All}';
        update account4;
        Map<Id, Account> acMap1 = new Map<Id, Account>();
        acMap1.put(account3.Id,account);
        acMap1.put(account4.Id,account1);
        List<Account> acList1 = new list<Account>();
        acList1.add(account3);
        acList1.add(account4);
        new GP_ContractSharing().restoreManualSharing(acList1, acMap1);
    } 
    //Calling createTestDataCountry() to execute testCreateContractShare() - Suprotim
    public static testMethod void testCreateContractShare(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        Account account = createDealerAccount('00Z56700000');
        createContract(account);
        User user = createUser(account);
        createTestDataCountry();        
        new GP_ContractSharing().createContractShare(user, account.id);
        List<Contract_c__Share> contractShares = [SELECT Id FROM Contract_c__Share WHERE UserOrGroupId =:user.id];
        system.assertNotEquals(NULL, contractShares.size());
    }   

	public static testMethod void testCreateContractShareWithCvaAsset(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        Account account = createDealerAccount('00Z56700000');
		List<Contract_c__c> contractList = new List<Contract_c__c>();
        String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
		Id aftermarketContractRecordTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = account.Id,
			RecordTypeId = aftermarketContractRecordTypeId,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'CN_CCFL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        contractList.add(contract1);
        Contract_c__c contract2 = new Contract_c__c(
            Account__c = account.Id,
			RecordTypeId = aftermarketContractRecordTypeId,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'CN_CCFL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423222',
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        
        contractList.add(contract2);
        insert contractList;
		List<Asset__c> assetList = new List<Asset__c>();
		Integer i = 0;
		for(Contract_c__c c : contractList){
			assetList.add(
				new Asset__c(
					Contract_Number__c = c.Id, 
					Account__c=c.Account__c,
					CVA_Status__c = 'Active',
					Agreement_Type__c = 'Used Asset',
					SerialNumber__c = 'ABC1234'+String.valueOf(i)
				)
			);
			i+=1;
		}
		insert assetList;
        User user = createUser(account);
        createTestDataCountry();
		System.runAs(user){
			new GP_ContractSharing().createContractShare(user, account.id);
		}
        List<Contract_c__Share> contractShares = [SELECT Id FROM Contract_c__Share WHERE UserOrGroupId =:user.id AND ParentId IN :contractList];
		List<Asset__Share> assetShares = [SELECT Id FROM Asset__Share WHERE UserOrGroupId =:user.id AND ParentId IN :assetList];
        System.assertEquals(contractList.size(), contractShares.size());
		System.assertEquals(assetList.size(), assetShares.size());
    }   
    
    /*public static testMethod void testCreateAccountAndContractShare(){
        createCoutries();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        Account account = createDealerAccount('00Z56700000');
        Contract_c__c con = createContract(account);
        User user = createUser(account,'en_US','US');
        
        new GP_ContractSharing().createAccountAndContractShare(user, con);
        List<Contract_c__Share> contractShares = [SELECT Id FROM Contract_c__Share WHERE UserOrGroupId =:user.id];
        system.assertEquals(1, contractShares.size());
    }*/
    
    private static void createTestData(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        
        //create account for dealer
        Account firstAccount = createDealerAccount('00A1200000000');
        Contact firstDealer = createContact(firstAccount);
        
        createDealerAccount('00A1210000000');
        createDealerAccount('00A1220000000');
        
        createContract(firstAccount);
        createContract(firstAccount);
            
    }
    
    private static Contract_c__c createContract(Account account){
        Contract_c__c contract = new Contract_c__c();
        //contract.Dealer_Name__c = account.id;
        contract.Account__c = account.id;
        contract.Branch__c = '11 Nashville';
        insert contract;
        return contract;
    }
    
    private static Contract_c__c createContractCN(Account account){
        Contract_c__c contract = new Contract_c__c();
        //contract.Dealer_Name__c = account.id;        
        contract.Account__c = account.id;
        contract.Branch__c = '11 Nashville';
        contract.Source__c = 'CN_CCFL_OU';
        insert contract;
        contract.name= contract.id;
        update contract;
        return contract;
    }
    
    private static User createUser(Account account, String localSidKey, String portalCountry){
        Contact contact = createContact(account);
        
        String username = 'a'+Math.random() + '@example.com';
        
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = GP_AddCCANController.FPD_Portal_Manager,
            PortalRole = 'Manager',
            LocaleSidKey = localSidKey,
            LanguageLocaleKey = localSidKey,
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Portal_Country__c =portalCountry,
            Portal_Locale__c =localSidKey
        );
        insert user;
        return user;
    }
    
    private static User createUser(Account account){
        Contact contact = createContact(account);
        
        String username = 'a'+Math.random() + '@example.com';
        
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = GP_AddCCANController.FPD_Portal_Manager,
            PortalRole = 'Manager',
            LocaleSidKey = 'zh_CN',
            LanguageLocaleKey = 'zh_CN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
    
    
    
    private static Account createDealerAccount(String dealerCode){
        Account dealerAccount = new Account();
        dealerAccount.name = dealerCode;
        dealerAccount.recordtypeid = GP_ContractSharing.DEALER_RECORD_TYPE;
        dealerAccount.dealer_code_del__c = dealerCode;
        dealerAccount.RecordTypeId = GP_Utility.getCARecordType();
        dealerAccount.source__c='US';
        dealerAccount.Account_Country__c='US';// thanij
        insert dealerAccount;
        return dealerAccount;
    }
    
    private static Account createDealerAccountCN(String dealerCode){
        Account dealerAccount = new Account();
        dealerAccount.name = dealerCode;
        dealerAccount.recordtypeid = GP_ContractSharing.DEALER_RECORD_TYPE;
        dealerAccount.dealer_code_del__c = dealerCode;
        dealerAccount.RecordTypeId = GP_Utility.getCARecordType();
        dealerAccount.source__c='CN';
        dealerAccount.Account_Country__c='CN';//thanij
        insert dealerAccount;
        return dealerAccount;
    }
        
    private static Contact createContact(Account account){
        Contact contact = new Contact(
            AccountId = account.id, 
            LastName = account.name,
            Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        return contact;
    }
    //Test data for TA_Country__c added - Suprotim
    private static void createTestDataCountry(){
        TA_Country__c ta = new TA_Country__c(
        Name = 'China',
        Country_Code__c = 'CN',
        GP_Telephone1__c = '0445632145',
        GP_Telephone2__c = '125478963',
        GP_ContactUs_EMail__c = 'testcountry@cat.com',
        Source_DB__c = 'CN_CCFL_OU',
        GP_Operating_Unit__c = 'CN_CFLS_OU'
        );
        insert ta;
        
    }
}