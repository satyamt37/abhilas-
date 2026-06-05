public virtual with sharing class GC_ContractController {
//
//    public GC_ContractController(CP_PayHistoryController controller) {
//
//    } 
//
//
//    public GC_ContractController(CP_CA_SummaryController controller) {
//
//    }
//
//    public string contractId {get; set;}
//    public Contract_c__c contract {get; set;}
//    public CP_CountrySettings__c settings {get; set;}
//    public string pageLocale {get;set;}
//
    public GC_ContractController(){
//        this('');
//        pageLocale = CP_Utility.getLocale();
    }
//
//    public GC_ContractController(String additionalParametersForContract){
//    }
//
//    public GC_ContractController(String additionalParametersForContract, String vContractId){
//        system.debug('additional parameters is '+additionalParametersForContract);
//        //  string param = ApexPages.CurrentPage().getParameters().get('contractId');
//
//        contractId = vContractId;
//
//        if (contractId !=null ){
//            contract = Database.query('select '+ additionalParametersForContract + ' source__c, branch__c,name,currencyisocode,Account__r.name,Account__r.RecordType.Name,Active_Assets__c from contract_c__c where id = \''+ contractId + '\'');//lankas 8/11/017 ALM 1838 Excluding Dealer's Tax Information.Added recordtype to retrieve the value.
//            system.debug('contract is '+contract);
//            string country = GC_Utility.getPortalCountry(contract.source__c , contract.branch__c);
//            settings = CP_CountrySettings__c.getInstance(country);
//        }
//    }
}