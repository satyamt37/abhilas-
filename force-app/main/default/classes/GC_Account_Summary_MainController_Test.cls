@IsTest
public class GC_Account_Summary_MainController_Test {   
    public static final String PENDING = 'Pending';
    @testSetup
    static void setup() {
        GC_TestUtil.createGPProperties();
        TA_Country__c country = GC_TestUtil.createTestDataCountry();
        
        Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
       // Contract_c__c contract = GC_TestUtil.createContract(account);
        
         List<Contract_c__c> contractList = new List<Contract_c__c>();
        
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Mandate_Status__c = PENDING,
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000,
            Next_Payment_Amount__c = 144643.64
        );
        contractList.add(contract1);
        Contract_c__c contract2 = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423222',
            Mandate_Status__c = PENDING,
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        
        contractList.add(contract2);
        insert contractList;     
    }
    
    static testmethod void testGetCountrySettings() {
        User testUser = GP_TestData.createTestPortalUser();
        Contact testContact = [SELECT Id, AccountId FROM Contact WHERE Id = :testUser.ContactId];
        Account testAccount = [SELECT Id FROM Account WHERE Id = :testContact.AccountId];

        List<Contract_c__c> contractList = new List<Contract_c__c>();
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = testAccount.Id,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Mandate_Status__c = PENDING,
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        contractList.add(contract1);
        Contract_c__c contract2 = new Contract_c__c(
            Account__c = testAccount.Id,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423222',
            Mandate_Status__c = PENDING,
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        
        contractList.add(contract2);
        insert contractList; 

        Account testAcc2 = GP_TestData.createTestAccount('Commercial_Account_Type');
        Contract_c__c testCont2 = GC_TestUtil.createContract(testAcc2);
        List<Contract_c__c> initializeData = [SELECT Id, Account__c, Account__r.UserRecordAccess.HasReadAccess, Account__r.Name, CCAN__c, Total_Net_Investment_for_Account__c, CurrencyIsoCode FROM Contract_c__c LIMIT 10000];
        System.debug(initializeData);

        //System.runAs(testUser) {
            
            TA_Country__c countrySettings = GC_Account_Summary_MainController.getSettings();
            system.assert(countrySettings != null);
            
            GC_Account_Summary_MainController.InitDataWrapper response = GC_Account_Summary_MainController.getInitializationData();
            system.assert(response != null);
            
            List<Contract_c__c> acctList = GC_Account_Summary_MainController.getAccounts();
            System.assert(acctList != null);
            
        //}
    }
    
    private static testMethod void testShareContracts() {
        User testUserContracts = GP_TestData.createTestPortalUser();
        Contact testUserContact = [SELECT Id, AccountId FROM Contact WHERE Id = :testUserContracts.ContactId LIMIT 1];

        List<Contract_c__c> contractList = new List<Contract_c__c>();
        String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
		Id aftermarketContractRecordTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
				
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = testUserContact.AccountId,
			RecordTypeId = aftermarketContractRecordTypeId,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'CN_CCFL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Mandate_Status__c = PENDING,
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        contractList.add(contract1);
        Contract_c__c contract2 = new Contract_c__c(
            Account__c = testUserContact.AccountId,
			RecordTypeId = aftermarketContractRecordTypeId,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'CN_CCFL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423222',
            Mandate_Status__c = PENDING,
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000,
            Next_Payment_Amount__c = 144643.64
        );
        
        contractList.add(contract2);
        insert contractList;
        Contract_c__Share conshare = new Contract_c__Share();
        conshare.ParentId = contractList[0].Id;
        conshare.AccessLevel = 'Read';
        conshare.UserOrGroupId = testUserContracts.Id;
        insert conshare;
            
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

        System.runAs(testUserContracts) {
            GC_Account_Summary_MainController.shareContracts();
        }

		List<Contract_c__Share> contractShares = [SELECT Id FROM Contract_c__Share WHERE ParentId IN :contractList AND UserOrGroupId = :testUserContracts.Id];
		List<Asset__Share> assetShares = [SELECT Id FROM Asset__Share WHERE ParentId IN :assetList AND UserOrGroupId = :testUserContracts.Id];
		System.assertEquals (contractList.size(), contractShares.size());
		System.assertEquals (assetList.size(), contractShares.size());
    }
    //Start added new to cover sumOfBalanceRemaining bye Amol
    static testMethod void testSumOfBalanceRemaining() {
        Test.startTest();
        Decimal totalBalanceRemainingSum=0.0;
        List<Contract_c__c> contractList = [SELECT ID,Account__c,Net_Investment__c,Balance_Remaining__c  FROM Contract_c__c LIMIT 100];
        totalBalanceRemainingSum = GC_Account_Summary_MainController.sumOfBalanceRemaining(contractList[0].Account__c);
        // System.assert(!String.isBlank(countryCode));
        Test.stopTest();
    }
    
    //Start added new to cover sumOfNetInvestment bye Amol
    static testMethod void testsumOfNetInvestment() {
        Test.startTest();
        Decimal totalBalanceRemainingSum=0.0;
        List<Contract_c__c> contractList = [SELECT ID,Account__c,Net_Investment__c,Balance_Remaining__c  FROM Contract_c__c LIMIT 100];
        totalBalanceRemainingSum = GC_Account_Summary_MainController.sumOfNetInvestment(contractList[0].Account__c);
        // System.assert(!String.isBlank(countryCode));
        Test.stopTest();
    }
   /* static testMethod void testSumOfBalanceRemainingNullAccountId() {
        Test.startTest();
        Decimal totalBalanceRemainingSum=0.0;
        try{
            totalBalanceRemainingSum = GC_Account_Summary_MainController.sumOfBalanceRemaining(null);
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            GC_CA_DomainLayer.logError(e,'testSumOfBalanceRemainingNullAccountId','');
            throw new AuraHandledException(e.getMessage());
        }
        // System.assert(!String.isBlank(countryCode));
        Test.stopTest();
    } */
    //End added new to cover sumOfBalanceRemaining bye Amol
    //Start Added by Dipeeka for US-17160
    static testMethod void testgetAccountCurrentPaymentDue() {
        Test.startTest();
        List<Account> acc =[Select Id, Account_Current_Payment_Due__c, CurrencyIsoCode FROM Account];
        Map<String, Decimal> paymentDueMap = GC_Account_Summary_MainController.getAccountCurrentPaymentDue(acc[0].Id);
        System.assert(!paymentDueMap.isEmpty());
        Test.stopTest();
    }
    @isTest
    static void testsocoTotalPaymentDueNoContract() {
        Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());

        Test.startTest();
        List<GC_Account_Summary_MainController.currentPayDueWrapper> results = 
            GC_Account_Summary_MainController.socoTotalPaymentDue(account.Id);
        Test.stopTest();

        // Assert the results
        System.assertEquals(0, results.size(), 'There should be no payment dues');
    }
    @isTest
    static void testSoCoTotalPaymentDue() {
        List<Account> acc =[Select Id, Account_Current_Payment_Due__c, CurrencyIsoCode FROM Account];
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = acc[0].Id,
            Active_Assets__c = 1,
            Contract_Current_Payment_Due__c = 100.50,
          //  Total_OEBS_Contract_Due__c = 50.25,
            CurrencyIsoCode = 'USD'
        );
        Contract_c__c contract2 = new Contract_c__c(
            Account__c = acc[0].Id,
            Active_Assets__c = 1,
            Contract_Current_Payment_Due__c = 200.75,
           // Total_OEBS_Contract_Due__c = 100.50,
            CurrencyIsoCode = 'CLP'
        );
        Contract_c__c contract3 = new Contract_c__c(
            Account__c = acc[0].Id,
            Active_Assets__c = 1,
            Contract_Current_Payment_Due__c = 300.25,
           // Total_OEBS_Contract_Due__c = 150.75,
            CurrencyIsoCode = 'USD'
        );
        insert new List<Contract_c__c> { contract1, contract2, contract3 };

        Test.startTest();
        List<GC_Account_Summary_MainController.currentPayDueWrapper> results = 
            GC_Account_Summary_MainController.socoTotalPaymentDue(acc[0].Id);

        Test.stopTest();

        // Assert the results
        System.assertEquals(2, results.size(), 'There should be two currencies');
        
        Map<String, Decimal> expectedSums = new Map<String, Decimal>{
            'USD' => 601.50, 
            'CLP' => 301.25  
        };
        
        for (GC_Account_Summary_MainController.currentPayDueWrapper result : results) {
            System.assert(expectedSums.containsKey(result.payDueCurrency), 'Unexpected currency found: ' + result.payDueCurrency);
        }
    }
}