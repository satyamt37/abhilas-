@IsTest
public class GC_ValidateContractControllerTest {
	@testSetup
	static void setup() {
		GC_TestUtil.createGPProperties();
		TA_Country__c country = GC_TestUtil.createTestDataCountry();
        
		Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
                Id deleteAccount = account.Id;

		Contract_c__c contract = GC_TestUtil.createContract(account);
		String serialNumber = '1234578';
        //CN_CCFL_OU,31 - Tax and Legal Issues
		Asset__c asset = GC_TestUtil.createAsset(contract, serialNumber);
	}

	private static testMethod void testValidateContract_CustomerUser() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
        Id deleteAccount = account.Id;

		Date commencementDate = contract.Commencement_Date__c;

		User user = GC_TestUtil.createUSUser(account);
        
		System.runAs(user) {
            	Test.startTest();
            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => asset.SerialNumber__c }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 
           
			 
			System.assertEquals(true, response.isSuccess);

			Test.stopTest();
		}
	}
    
    
    private static testMethod void testValidateContract_CustomerUserInvalidAsset() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        contract.Active_Assets__c = 0;
        update contract;
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
        Id deleteAccount = account.Id;

		Date commencementDate = contract.Commencement_Date__c;

		User user = GC_TestUtil.createUSUser(account);
        
		System.runAs(user) {
            	Test.startTest();
            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => asset.SerialNumber__c }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 
           
			 
			System.assertEquals(false, response.isSuccess);

			Test.stopTest();
		}
	}
    
    
    private static testMethod void testValidateContract_CustomerUserValidLegalStatus() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        contract.Legal_Status_Code__c = '31 - Tax and Legal Issues';
        update contract;
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
        Id deleteAccount = account.Id;

		Date commencementDate = contract.Commencement_Date__c;

		User user = GC_TestUtil.createUSUser(account);
        
		System.runAs(user) {
            	Test.startTest();
            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => asset.SerialNumber__c }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 
           
			 
			System.assertEquals(false, response.isSuccess);

			Test.stopTest();
		}
	}
    
    
    private static testMethod void testValidateContract_CustomerUserInvalidSource() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        contract.SOURCE__c = 'CN_CCFL_PU';
        update contract;
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
        Id deleteAccount = account.Id;

		Date commencementDate = contract.Commencement_Date__c;

		User user = GC_TestUtil.createUSUser(account);
        
		System.runAs(user) {
            	Test.startTest();
            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => asset.SerialNumber__c }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 
           
			 
			System.assertEquals(false, response.isSuccess);

			Test.stopTest();
		}
	}
    
    
    private static testMethod void testValidateContract_CustomerUserInvalid() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        contract.Blocked_From_Portal__c = true;
        update contract;
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
        Id deleteAccount = account.Id;

		Date commencementDate = contract.Commencement_Date__c;

		User user = GC_TestUtil.createUSUser(account);
        
		System.runAs(user) {
            	Test.startTest();
            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => asset.SerialNumber__c }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 
           
			 
			System.assertEquals(false, response.isSuccess);

			Test.stopTest();
		}
	}
    
    
    private static testMethod void testValidateContract_CustomerUserInvalidTwo() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
        
        account.CCAN__c = '36487';
        update account;
        
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        
		Asset__c asset = [SELECT Id, SerialNumber__c,CCAN_Unformatted__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
        
        Id deleteAccount = account.Id;

		Date commencementDate = contract.Commencement_Date__c;

		User user = GC_TestUtil.createUSUser(account);
        
		System.runAs(user) {
            	Test.startTest();
            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => '36487' }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 
           
			 
			System.assertEquals(false, response.isSuccess);

			Test.stopTest();
		}
	}

	private static testMethod void testValidateContract_ProspectUserNoOCA() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];

		Date commencementDate = contract.Commencement_Date__c;
        Id deleteAccount = account.Id;

		Account prospectAccount = GC_TestUtil.createProspectAccount('00Z567Y0000' + Math.random());
		User user = GC_TestUtil.createUSUser(prospectAccount);

		System.runAs(user) {
			Test.startTest();
            
 			Map<String, Object> payloadMap = new Map<String, Object>{ 
														'contractNum' => contract.Name , 
														'effectiveMonth' => String.valueOf(commencementDate.month())  , 
														'effectiveYear' => String.valueOf(commencementDate.year()), 
														'serialNum' => asset.SerialNumber__c
													}; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 

			System.assertEquals(null, response.message);
			System.assertEquals(true, response.isSuccess); 

			Test.stopTest();
		}

		User updatedUser = [SELECT AccountId FROM User WHERE Id = :user.Id];
	}

	private static testMethod void testValidateContract_ProspectUserHasOCA() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        
        Contact contact = new Contact(
            AccountId = account.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online',
            CommunityUserValidation__c = true

            
        );
        insert contact;
                Id deleteAccount = account.Id;

		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];
	    //contact__c con = [select id, account.id, CommunityUserValidation__c from contact where id = :contact.Id limit 1];

		Date commencementDate = contract.Commencement_Date__c;

		Account prospectAccount = GC_TestUtil.createProspectAccount('00Z567Y0000' + Math.random());
		User user = GC_TestUtil.createUSUser(prospectAccount);

		Online_Credit_Application__c oca = new Online_Credit_Application__c(
				OwnerId = user.Id,
				Account__c = prospectAccount.Id
		);
		insert oca;

		System.runAs(user) {
			Test.startTest();

            Map<String, Object> payloadMap = new Map<String, Object>{ 'contractNum' => contract.Name , 'effectiveMonth' => String.valueOf(commencementDate.month())  , 'effectiveYear' => String.valueOf(commencementDate.year()), 'serialNum' => asset.SerialNumber__c }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_Utility.DetailedResponse response = GC_ValidateContractController.addContract(encryptedToken); 

            
            
            
            
			System.assertEquals(null, response.message);
			System.assertEquals(true, response.isSuccess); 

			Test.stopTest();
		}
	}

	private static testMethod void test_delacc() {
		Account account = [SELECT Id, Name FROM Account LIMIT 1];
		Contract_c__c contract = [
				SELECT Id, Name, Commencement_Date__c
				FROM Contract_c__c
				WHERE Account__c = :account.Id
				LIMIT 1
		];
        
          Contact contact = new Contact(
            AccountId = account.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
            Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online',
            CommunityUserValidation__c = true
            
        );
        insert contact;
        Id deleteAccount = account.Id;
        
		Asset__c asset = [SELECT Id, SerialNumber__c FROM Asset__c WHERE Contract_Number__c = :contract.Id LIMIT 1];

		Date commencementDate = contract.Commencement_Date__c;
        
		User testUser = GC_TestUtil.createUSUser(account);
        
		System.runAs(testUser){
			Test.startTest();
			GC_ValidateContractController.updateContact(contact.Id);
			
            Account deletedAccount = [SELECT Id, IsDeleted FROM Account WHERE Id = :account.Id];
			Test.stopTest();
		}
	}
  
}