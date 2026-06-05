public virtual with sharing class GP_ContractController extends GP_Pagination {
 public string contractId {
  get;
  set;
 }
 public Contract_c__c contract {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public string pageLocale {
  get;
  set;
 }

 public GP_ContractController() {
  this('');
  pageLocale = GP_Utility.getLocale();
 }
  public GP_ContractController(Integer param) {
  //this('');
 }
 public GP_ContractController(String additionalParametersForContract) {
  string param = ApexPages.CurrentPage().getParameters().get('contractId');

  if (String.isNotBlank(param)) {
   contractId = param;
   //Verify that the param is a valid ID
   integer contCount = [select count() from Contract_c__c where id = : param]; // 09/2017 SOQL Injection - Smaran Molugu
   if (contCount > 0) {
    contractId = param;
   } else {
    contractId = GP_Utility.getFallBackContract();
   }
  } else {
   //If someone knocks off the URL, pick the last contract viewed
   contractId = GP_Utility.getFallBackContract();
  }

  if (contractId != null) {
   contract = Database.query('select ' + additionalParametersForContract + ' Country_Code__c, source__c, branch__c, Branch_Code__c, name, currencyisocode, Active_Assets__c from contract_c__c where id = \'' + String.escapeSingleQuotes(contractId) + '\''); // SOQL Injection - SM
   string country = GP_Utility.getCountryBySource(contract.source__c, contract.Country_Code__c);
   system.debug('***********contract.Country_Code__c' + contract.Country_Code__c);
   settings = GP_Utility.getCountrySettings(country);
  }
 }
}