public with sharing class GC_ContractViewController {
    @AuraEnabled
    public static InitDataWrapper getInitializationData(ID cId) {
        InitDataWrapper wrapper = new InitDataWrapper();
        list<sObject> accCheck = AccessControllUtil.AccessCheck(cId);
        if (accCheck.size() == 0){
            return wrapper;
        }else{
            cId = accCheck[0].Id;
       
            wrapper.countrySetting = getSettings();
            wrapper.isDealerUser = GC_Utility.isDealerPortalUser();
            wrapper.contract = GC_Utility.getContract(cId);
            wrapper.country = GC_Utility.getCountry();
        
            wrapper.response = checkNavigate(cId);
            
            // Check that country has operating lease product codes set
            if (wrapper.countrySetting.Operating_Lease_Product_Codes__c != null) {
                set <String> opset = new Set <String>((wrapper.countrySetting.Operating_Lease_Product_Codes__c).split(';'));
                wrapper.opLeaseList = opset;
            }
            
            // If not, send blank
            else {
                set <String> opset = new Set <String>();
                wrapper.opLeaseList = opset;
            }
            if (wrapper.countrySetting.GP_ContractView9__c == true) {
                    wrapper.contract.Next_Invoice_Date__c = wrapper.contract.Next_Invoice_Date__c;
                        } 
            else if (wrapper.contract.Payment_due_date_Account_Summary__c != null && !wrapper.countrySetting.Off_Systems_Next_Invoice_Date__c) {
                    wrapper.contract.Next_Invoice_Date__c = wrapper.contract.Payment_due_date_Account_Summary__c;
                    } 
            else if (!wrapper.countrySetting.Off_Systems_Next_Invoice_Date__c) {
                        wrapper.contract.Next_Invoice_Date__c = null;
                        }
            return wrapper;
        }
    }
    
    @AuraEnabled
    public static TA_Country__c getSettings() {
        return GC_Utility.getCountrySettings();
    }
	
    @AuraEnabled
    public static Contract_c__c getContractDetails(ID cId) {
        list<sObject> accCheck = AccessControllUtil.AccessCheck(cId);
        if (accCheck.size() == 0){
            return null;
        }else{
            cId = accCheck[0].Id;
            return GC_Utility.getContract(cId);
        }        
    }
    
    public class InitDataWrapper implements GC_Aattributeable{
        @AuraEnabled
        public TA_Country__c countrySetting {get;set;}
        @AuraEnabled
        public Boolean isDealerUser {get;set;}
        @AuraEnabled
        public Contract_c__c contract {get;set;}
        @AuraEnabled
        public string country {get;set;}
        @AuraEnabled
        public GC_Utility.DetailedResponse response {get;set;}
        @AuraEnabled
        public Set<String> opLeaseList {get;set;}
       
    }
    
    /*Method called when user releases focus of the input on the form. It saves the updated user information and responds with
	appropriate status.*/
	@AuraEnabled
	public static GC_Utility.DetailedResponse updateContractInfo(string contractTitle, string contractId) {
		
        GC_Utility.DetailedResponse responseCall = new GC_Utility.DetailedResponse();
		try {
            list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
            if (accCheck.size() == 0){
                responseCall.isSuccess = false;
                responseCall.message = 'Access denied';
                return responseCall;
            }else{
                contractId = accCheck[0].Id;            	
                responseCall = GC_AccountSummaryContractUpdate.updateContractInfo(contractTitle, contractId);                
                responseCall.isSuccess = true;
                responseCall.message = Label.GP_Information_successfully_changed;
            }
		}
		catch (Exception e) {
			throw new AuraHandledException(Label.GP_Unable_to_process);
		}

		return responseCall;
	}


    private static GC_Utility.DetailedResponse checkNavigate(String contractId) {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
            if (accCheck.size() == 0){
                response.isSuccess = false;
                response.message = 'Access denied';
                return response;
            }else{
                contractId = accCheck[0].Id;
                Contract_c__c con = GC_Utility.getContract(contractId);
                if (!GC_Utility.isElgibleContractToView(con)) {
                    String phone = GP_Utility.getCountrySupportPhone(GP_Utility.getUsersPortalCountry());
                    response.isSuccess = false;
                    response.message = System.Label.GP_Issue_looking_up_your_contracts + ' ' + phone + '.';
                }
                else {
                    response.isSuccess = true;
                }
            }

        return response;
    }
}