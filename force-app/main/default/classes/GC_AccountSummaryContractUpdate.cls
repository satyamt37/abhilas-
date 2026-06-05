public with sharing class GC_AccountSummaryContractUpdate {
    public static GC_Utility.DetailedResponse updateContractInfo(string contractTitle, string contractId) {
		
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();       
		try {
            /*Contract_c__c contract = [SELECT Id, MCF_Custom_Contract_Title__c from Contract_c__c WHERE Id =: contractId WITH USER_MODE LIMIT 1];

             system.debug('this is the contract title ' + contractTitle);
             contract.MCF_Custom_Contract_Title__c = contractTitle;   
    
             update contract;  */
			updateContract uc = new updateContract();
			uc.updateContractInfo(contractTitle, contractId);
			response.isSuccess = true;
			response.message = Label.GP_Information_successfully_changed;
		}
		catch (Exception e) {
			throw new AuraHandledException(Label.GP_Unable_to_process);
		}
	return response;
	}
	private without sharing class updateContract{
		private void updateContractInfo(string contractTitle, string contractId){
			Contract_c__c contract = [SELECT Id, MCF_Custom_Contract_Title__c from Contract_c__c WHERE Id =: contractId LIMIT 1];

             system.debug('this is the contract title ' + contractTitle);
             contract.MCF_Custom_Contract_Title__c = contractTitle;   
    
             update contract;  
		}
	}
}