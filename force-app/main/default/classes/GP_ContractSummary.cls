public with sharing class GP_ContractSummary {/*extends GP_Pagination {
 public boolean isPastDue {
  get;
  set;
 }
  private static TA_Country__c cntysettings = null; 
  private static String cnty = null;   
 public boolean isDealerUser {
  get
  {
  return GP_Utility.isDealerPortalUser();
  }
  set;
 }
 public boolean isAmtDue {
  get;
  set;
 }
 public string currencyCode {
  get;
  set;
 }
 public Integer daysTilDue {
  get;
  set;
 }
 public boolean termLease {
  get;
  set;
 }
 public boolean showBuyout {
  get;
  set;
 }
 public boolean invoicesLoaded {
  get;
  set;
 }
 public string invoiceNum {
  get;
  set;
 }
 public Account acct {
  get;
  set;
 }
 public string ContractView{
 get;
 set;
 }
 public string invoiceNums {
  get;
  set;
 }
 public boolean pdfError {
  get;
  set;
 }
 public boolean badStatus {
  get;
  set;
 }
 public boolean isDisposedContract {
  get;
  set;
 }
 public decimal iDisposedCurrentBalance {
  get;
  set;
 }
 public decimal conBalance {
  get;
  set;
 }
 public string contractType {
  get;
  set;
 }
 public string country {
  get;
  set;
 }
 public string date_format {
  get;
  set;
 }
 public string number_format {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }
 public string user_locale {
  get;
  set;
 }
 public decimal possible_amount_due {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }

 public GP_ContractSummary() {

  isMobileDetect = GP_Utility.detectDevice();

  user_locale = GP_Utility.getLocale();
    settings = getSettings();//GP_Utility.getCountrySettings(); 
  //settings = GP_Utility.getCountrySettings();
  
  //date_format = settings.GP_Date_Format__c;
   date_format = GP_Utility.getDualDateFormat();

  try {

   super('Account__r.Name,Balance_Remaining_Local_gap__c,Legal_Status_Code__c,UnisonDealer__c, ccan__c,Balance_Remaining__c,Commencement_date__c, Payment_Amount__c, Next_Due_Date__c,Principal_Balance__c, Net_investment__c, Last_Payment_Date__c, ' +
    'Invoice_Date__c, Contract_Type__c, Final_Payment_Date__c, Term__c, Gross_Equipment_Cost__c, Past_Due_Total__c, Variable_Payment__c, Contract_status_code__c, ' +
    'Active_Assets__c, Past_Due_Rental__c, Program_Type__c, Next_Invoice_Date__c,Termination_Date__c, Oldest_Reportable_Open_Billable_Date__c, Contract_Status__c,');
   if(contract.Balance_Remaining__c != null){
       conBalance = contract.Balance_Remaining__c;
   }
    else{
       conBalance = contract.Balance_Remaining_Local_gap__c;
   }
   //conBalance = contract.Balance_Remaining__c;
   System.debug('CAT1:' + conBalance);
   System.debug('CAT2:' + contract.Balance_Remaining__c);
   System.debug('Contract Status:' + contract.Contract_Status__c);
   System.debug('currency format = ' + settings.GP_Currency_Format__c);
   number_format = GP_Utility.getCurrencyFormat(contract.currencyIsoCode, settings.GP_Currency_Format__c);
   contractType = translateText(contract.contract_type__c);
   
   system.debug('#@Account Name: ' + contract.Account__r.Name);

  currencyCode = contract.CurrencyIsoCode;

   //kjhb
   possible_amount_due = contract.Payment_Amount__c;
   system.debug('# kjhb Payment Amount' + possible_amount_due);
   //kjhb

   isDisposedContract = false;
   //country = GP_Utility.getUsersPortalCountry(); //GP_Utility.getCountryFromCookie();
   country = getCnty(); //GP_Utility.getUsersPortalCountry(); //GP_Utility.getCountryFromCookie(); country = GP_Utility.getUsersPortalCountry(); //GP_Utility.getCountryFromCookie();
system.debug(country +'settings@@@@@@@@@@@@@@@@@@@@@@'+settings );


   System.debug('contract.Oldest_Reportable_Open_Billable_Date__c:' + contract.Oldest_Reportable_Open_Billable_Date__c);
   System.debug('contract.Final_Payment_Date__c:' + contract.Final_Payment_Date__c);
   System.debug('contract.Active_Assets__c:' + contract.Active_Assets__c);

   System.debug('contract.contract_status_code__c:' + contract.contract_status_code__c);
   System.debug('GP_Utility.isElgibleContractToView(contract):' + GP_Utility.isElgibleContractToView(contract));
   if (!GP_Utility.isElgibleContractToView(contract)) {
    system.debug('Bad status detected');
    badStatus = true;
    String phone = null;
    System.debug('4');
    phone = GP_Utility.getCountrySupportPhone(country);
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Issue_looking_up_your_contracts + ' ' + phone + '.'));
   } else {
    //Figure out what kind of message to put at the top of the page
    if (contract.Next_Due_Date__c != null) {
     daysTilDue = Date.today().daysBetween(contract.Next_Due_Date__c);
     system.debug('# daysTilDue = ' + daysTilDue);
     if (daysTilDue < 0) {
      termLease = true;
      daysTilDue = 0;
     }
     //kjhb
     possible_amount_due = contract.Payment_Amount__c;
     system.debug('# kjhb Payment Amount' + possible_amount_due);
     //kjhb
    }

    if (contract.Past_Due_Total__c > 0 && (contract.Next_Due_Date__c != null && date.today() > contract.Next_Due_Date__c.addDays(12) && contract.Active_Assets__c > 0)) {
     isPastDue = true;
    }

    showBuyout = false;

    //Doesn't seem to be a way to really capture this through the contract object, so we have to do a separate query to Account.
    System.debug('contract.account__c:' + contract.account__c);
    acct = [select name, ccan__c from Account where id = : contract.account__c];

    system.debug('#@Name: ' + acct.name);
    system.debug('#@Account CCAN: ' + acct.ccan__c);
   }
  } catch (Exception e) {
   string error = 'Summary constructor: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
   system.debug('Error: ' + error);
   GP_Utility.sendEmail(error);
  }

 }
 public boolean iscontractview1 {
  get {
   return settings.GP_ContractView1__c;
  }
  set {}
 }
  public boolean iscontractview2 {
  get {
   return settings.GP_ContractView2__c;
  }
  set {}
 }
  public boolean iscontractview3 {
  get {
   return settings.GP_ContractView3__c;
  }
  set {}
 }
  public boolean iscontractview4 {
  get {
   return settings.GP_ContractView4__c;
  }
  set {}
 }
 
 //Added by DP.
 public boolean iscontractview5 {
  get {
   return settings.GP_ContractView5__c;
  }
  set {}
 }

public static TA_Country__c getSettings(){
    if(cntysettings == null) 
        cntysettings = GP_Utility.getCountrySettings();
       return cntysettings ;
  }

 public static String getCnty(){
    if(cnty == null) 
        cnty = GP_Utility.getUsersPortalCountry();
       return cnty;
  }

 public PageReference getPDF() {
  try {
   system.debug('invoiceNum: ' + invoiceNum);
   CP_hovIntegration HI = new CP_hovIntegration();
   PageReference PageRef = HI.getPDF(invoiceNum, contract.source__c);
   if (PageRef == null) {
    system.debug('Unable to load PDF: problem parsing binary');
    pdfError = true;
   }
   return HI.getPDF(invoiceNum, contract.source__c);
  } catch (Exception e) {
   string error = 'getPDF : ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
   system.debug('Error: ' + error);
   GP_Utility.sendEmail(error);
   pdfError = true;
   return null;
  }

 }
 

  public static void sortList(List < CP_hovIntegration.hovDocument > items, String sortField, String order) {
  try {
   List < CP_hovIntegration.hovDocument > resultList = new List < CP_hovIntegration.hovDocument > ();

   //Create a map that can be used for sorting
   Map < object, List < CP_hovIntegration.hovDocument >> objectMap = new Map < object, List < CP_hovIntegration.hovDocument >> ();
   system.debug('the sortField' + ' ' + sortField + ' ' + ' the sort order ' + ' ' + order);

   if (sortField == 'amount') {
    for (CP_hovIntegration.hovDocument ob: items) {
     if (objectMap.get(ob.getValDecimal(sortField)) == null) { // For non Sobject use obj.ProperyName
      objectMap.put(ob.getValDecimal(sortField), new List < CP_hovIntegration.hovDocument > ());
     }
     objectMap.get(ob.getValDecimal(sortField)).add(ob);
     system.debug('the list adding' + ' ' + ob);
    }
   } else if (sortField == 'invDate') {
    for (CP_hovIntegration.hovDocument ob: items) {
     if (objectMap.get(ob.getValDate(sortField)) == null) { // For non Sobject use obj.ProperyName
      objectMap.put(ob.getValDate(sortField), new List < CP_hovIntegration.hovDocument > ());
     }
     objectMap.get(ob.getValDate(sortField)).add(ob);
     system.debug('the list adding' + ' ' + ob);
    }
   } else {
    for (CP_hovIntegration.hovDocument ob: items) {
     if (objectMap.get(ob.getValString(sortField)) == null) { // For non Sobject use obj.ProperyName
      objectMap.put(ob.getValString(sortField), new List < CP_hovIntegration.hovDocument > ());
     }
     objectMap.get(ob.getValString(sortField)).add(ob);
     system.debug('the list adding' + ' ' + ob);
    }
   }
   //Sort the keys
   List < object > keys = new List < object > (objectMap.keySet());
   keys.sort();
   system.debug('the keys' + ' ' + keys);

   for (object key: keys) {
    resultList.addAll(objectMap.get(key));
   }
   system.debug('the resultList ' + ' ' + resultList + ' one more time the order ' + order.toLowerCase());
   //Apply the sorted values to the source list
   items.clear();
   system.debug('the resultList ' + ' ' + items);
   if (order.toLowerCase() == 'asc') {
    for (CP_hovIntegration.hovDocument ob: resultList) {
     items.add(ob);
     system.debug('in ascending ' + ' ' + items);
    }
   } else if (order.toLowerCase() == 'desc') {
    for (integer i = resultList.size() - 1; i >= 0; i--) {
     items.add(resultList[i]);
     system.debug('in descending' + ' ' + items);
    }
   }
  } catch (Exception e) {
   string error = 'sort : ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
   system.debug('Error: ' + error);
   CP_Utility.sendEmail(error);
  }
 }
 public void runQuery() {
  try {
   System.debug('the page size selected at runquery' + ' ' + page_size_select);
   recalculatePage();
  } catch (Exception e) {
   string error = 'runQuery : ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
   system.debug('Error: ' + error);
   GP_Utility.sendEmail(error);
  }
 }

 public List < Asset__c > assets {
  get {
   try {
    if (assets == null) {
     assets = GP_ContractSharing.getAssets(contractId);
    }
   } catch (Exception e) {
    string error = 'Get Assets: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
    system.debug('Error: ' + error);
    GP_Utility.sendEmail(error);
    return null;
   }
   return assets;
  }
  set;
 }

 public void placeHolder() {}

 public static string translateText(string text) {
  if (string.isBlank(text)) {
   return text;
  }
  text = text.toLowerCase();
  if (text == 'conditional sale') {
   return System.Label.GP_Conditional_Sale;
  } else if (text == 'lease purchase') {
   return System.Label.GP_Lease_Purchase;
  } else if (text == 'operating lease') {
   return System.Label.GP_Operating_Lease;
  } else if (text == 'revolving lease') {
   return System.Label.GP_Revolving_Lease;
  } else if (text == 'true lease') {
   return System.Label.GP_True_Lease;
  } else {
   return text.trim();  
   }
 }*/
}