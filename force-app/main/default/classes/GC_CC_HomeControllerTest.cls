@isTest
private class GC_CC_HomeControllerTest {

	@testSetup
	static void setup() {
		GC_TestUtil.createGPProperties();
		TA_Country__c country = GC_TestUtil.createTestDataCountry();

		Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
		Contract_c__c contract = GC_TestUtil.createContract(account);
	}

	static testMethod void testGetContracts() {
		Test.startTest();
		List<GC_Utility.contractWrapper> contractWrappers = GC_CC_HomeController.getContracts();

		System.assert(contractWrappers.size()<=5, 'List size should be less than or equal to 5');
		GC_CC_HomeController.checkNavigate(contractWrappers[0].Id);
		Test.stopTest();
	}

	static testMethod void testGetLoggedOutTiles(){
		Test.startTest();

		GC_Logged_Out_Landing_Tiles__mdt settings = GC_CC_HomeController.getLoggedOutTiles('US');
		System.assertNotEquals(null, settings);

		Test.stopTest();
	}
    
  private static testMethod void testShareContracts() {
        User testUserContracts = GP_TestData.createTestPortalUser();
        System.runAs(testUserContracts) {
           GC_CC_HomeController.shareContracts();
        }
	}
	
	@IsTest
	static void testShareContractsWithCvaAssets(){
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

        System.runAs(testUserContracts) {
            GC_CC_HomeController.shareContracts();
        }

		List<Contract_c__Share> contractShares = [SELECT Id FROM Contract_c__Share WHERE ParentId IN :contractList AND UserOrGroupId = :testUserContracts.Id];
		List<Asset__Share> assetShares = [SELECT Id FROM Asset__Share WHERE ParentId IN :assetList AND UserOrGroupId = :testUserContracts.Id];
		System.assertEquals(contractList.size(), contractShares.size());
		System.assertEquals(assetList.size(), contractShares.size());
	}

}