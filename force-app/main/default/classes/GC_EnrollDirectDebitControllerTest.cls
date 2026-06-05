@isTest
private class GC_EnrollDirectDebitControllerTest {
	
	@testSetup
	static void setupTestData(){
		GC_TestUtil.createTestDataCountry();

		GC_TestUtil.createGPProperties();

		//create test account 
		Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');


		//create test user
		User user = GC_TestUtil.createUser(acc);

		List<Contract_c__c> testContracts = new List<Contract_c__c>();
		for(Integer i=0; i<100 ; i++){
			Contract_c__c contract = new Contract_c__c();
			contract.Account__c = acc.id;
			contract.Name = '999-999-999' + Math.random();
			contract.Branch__c = '11 Nashville';
			contract.Commencement_Date__c = Date.newInstance(2010, 1, 1);
			contract.Active_Assets__c = 1;
			contract.Source__c = 'CN_CFLS_OU';
			contract.OwnerId = user.Id;
			contract.Direct_Debit__c = true;
			if(i >= 50){
				contract.Direct_Debit__c = false;
			}
			testContracts.add(contract); 
		}
		insert testContracts;


		GC_TestUtil.createTetsGPCountrySettings();
		
	}

	@istest
	static void testGetInitializationData(){
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
		System.runAs(testUSer){
			GC_EnrollDirectDebitController.InitilizationResponse response = GC_EnrollDirectDebitController.getInitializationData(testAccount.Id);// Added Account id in parameter by Amol.
		}
	}

	@istest
	static void testCreateCancelCase(){
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id, AccountId, Phone from user where AccountId =: testAccount.Id limit 1];
        System.runAs(testUSer){
            
            Contract_c__c contract = GC_TestUtil.createContract(testAccount);
			GC_Utility.DetailedResponse  response = GC_EnrollDirectDebitController.createCancelCase(contract.Name);
		}
	}
    
    @istest
	static void testCreateCancelCase1(){
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id, AccountId, Phone from user where AccountId =: testAccount.Id limit 1];
            
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        
        Id caserecordid = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
        Case c = new Case();
        c.RecordTypeid = caserecordid;
        c.AccountId = testUSer.Accountid;
        c.Subject = 'Direct Debit Cancellation Request';
        c.Type = 'Cash Apps Instructions';
        c.Sub_Type__c = 'Direct Debit/WU – US';
        c.Sub_Type_1__c = 'DD Cancellation Form';
        c.Date_Due__c = System.Today();
        c.Origin = 'Portal';
        c.Country__c = 'US'; 
        c.Office__c = 'NABC';
        c.Business_Division__c = 'Customer Relations';
        insert c;
        GC_Utility.DetailedResponse  response = GC_EnrollDirectDebitController.createCancelCase(contract.Id);
	}
    
    // Newly added to cover getAccounts() method By amol
    @istest
	static void testGetAccounts(){
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
		System.runAs(testUSer){
			List<Contract_c__c> accountNameList = GC_EnrollDirectDebitController.getAccounts();
			System.assert(accountNameList != null);
			
		}
	}
     // Newly added to cover getAccounts() method By amol
    
    @isTest
    static void testGetContracts(){
        Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];
        System.runAs(testUSer){
			Boolean result = GC_EnrollDirectDebitController.getContracts();
			 System.assertEquals(true, result);
			
		}
   }
   
    @isTest
    static void getLocale(){
        Account acc = [SELECT id FROM Account]; 
		User testUSer = [Select Id,Name,Email,FirstName from user WHERE AccountId =: acc.Id Limit 1];
        System.runAs(testUSer){
			Boolean result = GC_EnrollDirectDebitController.getLocale();
			 System.assertEquals(false, result);
			
		}
   }
    
    @isTest
	static void testGetCatcardAccountDetails_NoAccounts() {
		
        Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];

        Boolean result = GC_EnrollDirectDebitController.getCatcardAccountDetails();
    }
    @isTest
	static void testfindExistingCaseForContract() {
		
        Account testAccount = [Select id from Account];
		User testUSer = [Select Id,AccountId from user where AccountId =: testAccount.Id limit 1];
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        Id caserecordid = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
        Case c = new Case();
        c.RecordTypeid = caserecordid;
        c.AccountId = testUSer.Accountid;
        c.Subject = 'Direct Debit Cancellation Request';
        c.Type = 'Cash Apps Instructions';
        c.Sub_Type__c = 'Direct Debit/WU – US';
        c.Sub_Type_1__c = 'DD Cancellation Form';
        c.Date_Due__c = System.Today();
        c.Origin = 'Portal';
        c.Country__c = 'US'; 
        c.Office__c = 'NABC';
        c.Description ='Contract Number: '+ contract.Name;
        c.Business_Division__c = 'Customer Relations';
        insert c;
        Boolean result = GC_EnrollDirectDebitController.findExistingCaseForContract(contract.Name,'Direct Debit Cancellation Request','');
        System.assertEquals(TRUE,result);
    }
}