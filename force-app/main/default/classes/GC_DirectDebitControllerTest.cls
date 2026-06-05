@isTest
private class GC_DirectDebitControllerTest {
	@testSetup
	static void setupTestData(){
		GC_TestUtil.createTestDataCountry();

		GC_TestUtil.createGPProperties();

		//create test account 
		Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');

		//create test user
		User user = GC_TestUtil.createUser(acc);


		GC_TestUtil.createTetsGPCountrySettings();
		
	}
	
	
	@isTest 
	static void testGetInitializationData() {
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		

		System.runAs(testUSer){
			GC_DirectDebitController.InitializationWrapper initializationData = GC_DirectDebitController.getInitializationData(null, 'xyz;123', 'true');
			System.assert(initializationData.isSuccess);
		}
	}

	@isTest 
	static void testGetInitializationDataWithContract() {
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		

		System.runAs(testUSer){
			Contract_c__c contract = GC_TestUtil.createContract(testAccount);

			GC_DirectDebitController.InitializationWrapper initializationData = GC_DirectDebitController.getInitializationData(contract.Id, null, null);
			System.assert(initializationData.isSuccess);
		}
	}
	
	@isTest 
	static void testEncrypt() {
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		

		System.runAs(testUSer){
			String encryptedAccountNumber = GC_Utility.encryptParameters('1123456788');
			String maskedAccountNumber = GC_Utility.mask('1123456788');
			System.assertNotEquals(null, encryptedAccountNumber);
			System.assertEquals('XXXXXX6788', maskedAccountNumber);
		}
	}

	@isTest 
	static void testSubmit() {
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		

		System.runAs(testUSer){
			string accountNumber = '111223344';
			string accountNumberEncrypted = GC_Utility.encryptParameters('1123456788');

			GC_Utility.DetailedResponse response = GC_DirectDebitController.submit(accountNumberEncrypted, accountNumberEncrypted, 
    						'Test Account', 'Test bank', '00001125', null,
    						null, '001;002;003', true, 'some notes');
			System.assert(response.isSuccess);
			
		}
	}

	@isTest 
	static void testSubmitWithMissMatchedAccountNumbers() {
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		

		System.runAs(testUSer){
			string accountNumber = '111223344';
			string accountNumber2 = '111223345';
			string accountNumberEncrypted = GC_Utility.encryptParameters(accountNumber);
			string accountNumberEncrypted2 = GC_Utility.encryptParameters(accountNumber2);

			GC_Utility.DetailedResponse response = GC_DirectDebitController.submit(accountNumberEncrypted, accountNumberEncrypted2, 
    						'Test Account', 'Test bank', '00001125', null,
    						null, '001;002;003', true, 'some notes');
			System.assert(response.isSuccess == false);
			
		}
	}

	@isTest 
	static void testSubmitWithContract() {
		Account testAccount = [Select id from Account];
		User testUSer = [Select Id from user where AccountId =: testAccount.Id limit 1];		

		System.runAs(testUSer){
			Contract_c__c contract = GC_TestUtil.createContract(testAccount);
			string accountNumber = '111223344';
			
			string accountNumberEncrypted = GC_Utility.encryptParameters(accountNumber);
			

			GC_Utility.DetailedResponse response = GC_DirectDebitController.submit(accountNumberEncrypted, accountNumberEncrypted, 
    						'Test Account', 'Test bank', '00001125', 'test contract',
    						String.valueof(testAccount.Id), null, true, 'some notes');
			System.assert(response.isSuccess);
			
		}
	}
	
}