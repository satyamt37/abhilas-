@isTest
public class GC_AccountSummaryContractUpdateTest {

    static testMethod void testUpdateContracts() {
        GC_TestUtil.createGPProperties();
        TA_Country__c country = GC_TestUtil.createTestDataCountry();

        Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
        
        Contract_c__c contract = new Contract_c__c();
        contract.Account__c = account.id;
        contract.Name = '999-999-999' + Math.random();
        contract.Branch__c = '11 Nashville';
        contract.Commencement_Date__c = Date.newInstance(2010, 1, 1);
        contract.Active_Assets__c = 1;
        contract.Source__c = 'CN_CFLS_OU';
        contract.Branch_Code__c = 'XXXX';
        contract.Product_Name__c = 'CFAL.OL.FXD';
        contract.MCF_Custom_Contract_Title__c = '';

        insert contract;
        
		Test.startTest();
        String title = 'test';
        String contractId = String.valueOf(contract.Id);
        
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response = GC_AccountSummaryContractUpdate.updateContractInfo(title, contractId);
		
		System.assert(response.isSuccess, 'Contract title updated'); 
        
        try {
            response = GC_AccountSummaryContractUpdate.updateContractInfo(null, null);
        }
        catch (Exception e) {
        	System.assertEquals(!response.isSuccess, false);
        }
		Test.stopTest();
	}
}