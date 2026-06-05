global with sharing class GC_NA_TaxInformationController  {

    @AuraEnabled
    public static Contract_c__c getContract(String contractId) {
         
        try{
	    if (contractId != null) {

			return [SELECT Id,
			Name, Account__r.Name
			FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE LIMIT 1];
		}

		return null;
        }
        catch(DmlException e){
           throw new AuraHandledException(e.getMessage());
        }
    }

	@AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(Id contractId){
        contractId = String.escapeSingleQuotes(contractId);
        Id acctId = [SELECT Account__c FROM Contract_c__c WHERE id =: contractId WITH USER_MODE].Account__c;
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        if (acctId != null){
            result = GC_Utility.getAccountInfo(acctId);
        }
        return result;
    }
	
	@AuraEnabled
	public static GC_TaxInformationController.TaxInformationResponse getTaxInformation(String contractId, String selectedYear, String selectedMonth, String accountId){
		return GC_TaxInformationController.getTaxInformation(contractId, selectedYear, selectedMonth, accountId);
	}
	
	@AuraEnabled(cacheable=true)
    public static NRLAWrapper isNRLACountry(){
		NRLAWrapper result = new NRLAWrapper();
       	try {
			// Metadata record containing all NRLA country codes
			GC_TaxInformationConfig_NRLA__mdt nrlaConfig = [
				SELECT NRLA_Country_Codes__c, DeveloperName FROM GC_TaxInformationConfig_NRLA__mdt WITH USER_MODE LIMIT 1
			];

			if (nrlaConfig == null || String.isBlank(nrlaConfig.NRLA_Country_Codes__c)) {
				return result;
			}
			String userCountry = GC_Utility.getUsersPortalCountry(); 
			if (String.isBlank(userCountry)) {
				return result;
			}
			// Check if user's country exists in NRLA country list
			List<String> nrlaCountries = nrlaConfig.NRLA_Country_Codes__c.split(';');
			result.isNRLA = nrlaCountries.contains(userCountry);
			result.isMX = userCountry.toLowerCase() == 'mx' || userCountry.toLowerCase() == 'mexico';
			return result;
    	} catch (Exception e) {
			System.debug('Error in isNRLACountry: ' + e.getMessage());
			return result;
    	}
   }

   public inherited sharing class NRLAWrapper {
		@AuraEnabled public Boolean isNRLA {get;set;}
		@AuraEnabled public Boolean isMX{get;set;}
		public NRLAWrapper(){
			this.isNRLA = false;
			this.isMX = false;
		}
   }

}