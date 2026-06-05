public virtual with sharing class GP_ContractsController extends GP_Pagination {
 public date searchDate {
  get;
  set;
 }
 public decimal searchNumber {
  get;
  set;
 }
 public integer assets {
  get;
  set;
 }
 public string pss {
  get;
  set;
 }
 public boolean a {
  get;
  set;
 }
 public string searchContractId {
  get;
  set;
 } //The contract originally searched for; should get highlighted
 private list < contract_c__c > searchContract;
 private list < contract_c__c > fullContractList;
 public string highlightContract {
  get;
  set;
 }
 string accountID {
  get;
  set;
 }
 public integer contSize {
  get;
  set;
 }
 private boolean hasSorted {
  get;
  set;
 } //Tracks when user has manually sorted, triggers disabling of contract highlighting
 public string date_format {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public boolean showcustomer {
  get;
  set;
 }
 public list < contract_c__c > Activecontracts {
  get;
  set;
 }
 public list < contract_c__c > InActivecontracts {
  get;
  set;
 }
 public String mySearchInactive {
  get;
  set;
 }
 public string pageLocale {
  get;
  set;
 }
 public string country {
  get;
  set;
 }
 public string activeContractList {
  get;
  set;
 }
 public string inactiveContractList {
  get;
  set;
 }
 public boolean isDealerUser {      
   get       
   {     
         return GP_Utility.isDealerPortalUser();     
   }     
   set;      
  }      
   //Added by DP.
 public boolean isOffsysNextInvoiceDate {
  get;
  set;
 }

 public GP_ContractsController() {
  system.debug('activeContractListactiveContractList = ==' + activeContractList);
  Activecontracts = new list < contract_c__c > ();
  InActivecontracts = new list < contract_c__c > ();

  isMobileDetect = GP_Utility.detectDevice();
  settings = GP_Utility.getCountrySettings();
  
  isOffsysNextInvoiceDate = settings.Off_Systems_Next_Invoice_Date__c;
  
  System.debug('isOffsysNextInvoiceDate@@@:' + isOffsysNextInvoiceDate);
  
    //dual date format development   

  date_format = GP_Utility.getDualDateFormat();
  
  /*
  //dual date format development   
    if(GP_Utility.isInternalPortalUser()){
           pageLocale = GP_Utility.getInternalUsrLang();
         }   
        else
        {
          pageLocale = GP_Utility.getLocale();
        }  
  List<String> langCode= settings.GP_Available_Language_Codes__c.split(';');
  if(langCode.size()> 0 && langCode[0] == pageLocale)
  {
      date_format = settings.GP_Date_Format__c;
  }
  else if(langCode.size()> 1 && langCode[1] == pageLocale)
  {
      date_format = settings.GP_Date_Format_2__c;
  }
  system.debug(' Current Date Format ====> '+date_format);
    system.debug(' Current pageLocale  ====> '+pageLocale); */
    

  country = GP_Utility.getUsersPortalCountry(); //GP_Utility.getCountryFromCookie();

  if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
   //Check for searched contract (internal users)
   Cookie contCookie = ApexPages.currentPage().getCookies().get('searchContract');
   System.debug('contCookie:' + contCookie);
   if (contCookie != null) {
    searchContractId = contCookie.getValue();
    System.debug('searchContractId:' + searchContractId);
   }

   //Get searched-for account (internal users)
   Cookie acctCookie = ApexPages.currentPage().getCookies().get('searchAccount');
   if (acctCookie != null) {
    accountID = acctCookie.getValue();
   } else {
    if (Schema.sObjectType.Account.isAccessible()) {
      Account[] accounts = [select id from account limit 1];
      if (accounts.size() > 0) {
       accountID = accounts[0].id;
      }
    }
   }

   showcustomer = true;
  } else {
   showcustomer = true;
  }

  //Initialize sort
  sortExpression = 'Commencement_Date__c';
  sortDirection = 'DESC';
 }

 List < List < SObject >> mysearchList = new List < List < SObject >> ();
 //used for Preferences Change Address view of GP_Contracts.component
 public boolean showCheckboxes {
  get {
   if (ApexPages.currentPage().getUrl().toLowerCase().contains('gp_changeaddress')) {
    return true;
   } else {
    return false;
   }
  }
  set;
 }

 public boolean fromPreferences {
  get;
  set;
 }

 public List < Contract_c__c > contracts {
  get {


   //String where_clause1 = getWhereClause();
   //String sort_str1 = ' ORDER BY ' + String.escapeSingleQuotes(sortExpression) + ' ' + sortDirection + ' '; // SOQL Injection - SM
   //fullContractList = Database.query('select id, name from contract_c__c' + where_clause1 + String.escapeSingleQuotes(sort_str1) + 'NULLS LAST'); // SOQL Injection - SM
   
    //  P --> SOQL Injection
   	String where_clause1 = getWhereClause();
    String sort_str1 = where_clause1 +' ORDER BY ' + sortExpression + ' ' + sortDirection + ' NULLS LAST';
    fullContractList = Database.query(String.escapeSingleQuotes('SELECT Id, Name FROM Contract_c__c' + sort_str1));


   list < Contract_c__c > contractList = new list < Contract_c__c > (); //local variable

   if (contracts == null || contracts.size() == 0) {
    system.debug('Fresh start!');
    contracts = new List < Contract_c__c > ();

    //for Preferences Home Page to select contract for edit address
    if ((ApexPages.currentPage().getUrl().contains('contract=')) && fromPreferences != true) {
     {
      mySearch = (ApexPages.CurrentPage().getParameters().get('contract'));
      if (mySearch != null) {
       executeSearch();
       fromPreferences = true;
      }
     }
     mySearchInactive = (ApexPages.CurrentPage().getParameters().get('contract'));
     if (mySearchInactive != null) {
      executeSearch();
      fromPreferences = true;
     }
    }
    String where_clause = getWhereClause();

    String sort_str = ' ORDER BY ' + String.escapeSingleQuotes(sortExpression) + ' ' + sortDirection + ' '; // SOQL Injection - SM
    system.debug('sort str: ' + sort_str);
    system.debug('page: ' + page);
    system.debug('page size: ' + page_size);
    system.debug('page num: ' + page_num);
    system.debug('page lim: ' + page_lim);

    //For the first page, store 10 as value to compare later

    integer contPageSize = integer.valueOf(page_size);
    if (contPageSize == 0) {
     contPageSize = 10;
    }

    string contractWhere = where_clause;

    // P--> SOQL Injection
    // total = Database.countQuery('select count() from contract_c__c ' + contractWhere + ' limit 10000');
    //String countQuery = 'SELECT COUNT() FROM contract_c__c ' + contractWhere + ' LIMIT 10000';
    //total = Database.countQuery(countQuery);
    total = Database.countQuery(String.escapeSingleQuotes('SELECT COUNT() FROM contract_c__c ' + contractWhere + ' LIMIT 10000'));

    integer contLim = page_lim;
    if (total > 0 || searchContract.size() > 0) {

     //If highlighting search, pull back 1 less contract so we still have 10 on the first page
     system.debug('contlim: ' + contLim + ' pagenum ' + page_num + 'total ' + total + 'contpagesize: ' + contPageSize);
     if ((hasSorted == null || !hasSorted) && contLim > 1 && ( /*searchContract != null ||*/ searchContract.size() > 0) && total >= contPageSize) {
      system.debug('subtracting 1 for searched contract');

      contLim--;

     }


     //string baseQuery = 'select id, name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,' +
      //'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,' +
      //'Program_Type__c, Past_Due_Rental__c,Mask_NetInvestment__c from Contract_c__c ';

      // P--> SOQL Injection
      // contractList = Database.query(baseQuery + contractWhere + String.escapeSingleQuotes(sort_str)+ 'NULLS LAST LIMIT ' + contLim + ' OFFSET ' + ((page - 1) * contLim)); // SOQL Injection - SM
        //String dynamicContractQuery = baseQuery + contractWhere + String.escapeSingleQuotes(sort_str) + ' NULLS LAST LIMIT ' + contLim + ' OFFSET ' + ((page - 1) * contLim);
        //contractList = Database.query(dynamicContractQuery);

        contractList = Database.query(String.escapeSingleQuotes('select id, name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,' + 'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,' + 'Program_Type__c, Past_Due_Rental__c,Mask_NetInvestment__c from Contract_c__c' + contractWhere + sort_str + ' NULLS LAST LIMIT ' + contLim + ' OFFSET ' + ((page - 1) * contLim)));

     //Keep a copy of the full list of contracts across all pages for searching
     	// P--> SOQL Injection
    	//  fullContractList = Database.query('select id, name from contract_c__c' + contractWhere + String.escapeSingleQuotes(sort_str)+ 'NULLS LAST'); // SOQL Injection - SM
        //String dynamicfullContractQuery = 'SELECT Id, Name FROM Contract_c__c ' + contractWhere + String.escapeSingleQuotes(sort_str) + ' NULLS LAST';
		//fullContractList = Database.query(dynamicfullContractQuery);
		fullContractList = Database.query(String.escapeSingleQuotes('SELECT Id, Name FROM Contract_c__c ' + contractWhere + sort_str + ' NULLS LAST'));


     //Internal users: Adjust for searched contract (from GP_Search)
     if (searchContract != null && searchContract.size() > 0) {
      total++;
      highlightContract = searchContract[0].name;

      //Add searchContract to full contract list
      if (contractList.size() == 0) {
       fullContractList.add(searchContract[0]);
      } else {
       fullContractList.add(0, searchContract[0]);
      }

      //Float the searched for contract to the top for the 1st page
      if (page_num == '1') {
       system.debug('Add it to the top!' + searchContract);
       if (contractList.size() == 0) {
        contractList.add(searchContract[0]);
        fullContractList.add(searchContract[0]);
       } else {
        contractList.add(0, searchContract[0]);
        fullContractList.add(0, searchContract[0]);
       }
      }
     }
    }


    //If there are any contracts with bad status, clear out that data
    integer legalCount = 0;
    if (accountID != null) { //Internal users & dealers
     legalCount = [select count() from contract_c__c where account__c = : accountID and
      contract_status__c != null and(NOT contract_status_code__c in : GP_Utility.getAllowedLegalStatus())
     ];
    } else { //Customers
     legalCount = [select count() from contract_c__c where contract_status__c != null and(NOT contract_status_code__c in : GP_Utility.getAllowedLegalStatus())];
    }

    if (legalCount > 0) {
     system.debug('Clear out bad contracts');
     TA_Country__c settings = GP_Utility.getCountrySettings();
     for (Contract_c__c cont: contractList) {
      if (GP_Utility.isBadLegalStatus(cont.Contract_Status_Code__c, settings)) {
       cont.active_assets__c = null;
       cont.commencement_date__c = null;
       cont.Next_Due_Date__c = null;
       cont.Net_Investment__c = null;

      }
     }
     system.debug('Done with Bad contracts');
    }

    contSize = contractList.size();
    contracts = contractList;

   }

   return contracts;
  }
  set;
 }

 public Set < String > getCCANs() {
  Set < String > ccans = new Set < String > ();
  list < Account > accounts;
  if (Schema.sObjectType.Account.isAccessible()) {
    accounts = [select CCAN__c from Account where recordtypeid != : GP_Utility.getCARecordType() limit 10000];
  }
  for (Account account: accounts) {
   ccans.add(account.ccan__c);
  }
  return ccans;
 }

 public List < Contract_c__c > getActiveAndInactiveContracts() {
  String sort_str = ' ORDER BY ' + String.escapeSingleQuotes(sortExpression) + ' ' + sortDirection + ' '; // SOQL Injection - SM
  if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
    // P--> SOQL Injection
  //  contracts = Database.query('select id, name, Active_Assets__c, Commencement_Date__c, Balance_Remaining__c, Next_Due_Date__c, ' +
  //   'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode,' +
  //   'Past_Due_Total__c, Past_Due_Rental__c, Contract_status_code__c, Program_Type__c, Mask_NetInvestment__c,Next_Invoice_Date__c,Oldest_Reportable_Open_Billable_Date__c,Term__c,Contract_Type__c,Final_Payment_Date__c from Contract_c__c ' +
  //   'WHERE account__c = \'' + accountID + '\'' + String.escapeSingleQuotes(sort_str)+ 'NULLS LAST LIMIT 10000'); // SOQL Injection - SM
    //  String dynamicQuery = 'SELECT Id, Name, Active_Assets__c, Commencement_Date__c, Balance_Remaining__c, Next_Due_Date__c, ' +
    //'Net_Investment__c, Principal_Balance__c, Contract_AR_Country__c, Source__c, CurrencyIsoCode,' +
    //'Past_Due_Total__c, Past_Due_Rental__c, Contract_Status_Code__c, Program_Type__c, Mask_NetInvestment__c, Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c, Term__c, Contract_Type__c, Final_Payment_Date__c FROM Contract_c__c ' +
    //'WHERE Account__c = :accountID ' + String.escapeSingleQuotes(sort_str) + ' NULLS LAST LIMIT 10000';

  if (Schema.sObjectType.Contract_c__c.isAccessible()) {
    //contracts = Database.query(dynamicQuery);
    contracts = Database.query('SELECT Id, Name, Active_Assets__c, Commencement_Date__c, Balance_Remaining__c, Next_Due_Date__c, ' +
    'Net_Investment__c, Principal_Balance__c, Contract_AR_Country__c, Source__c, CurrencyIsoCode,' +
    'Past_Due_Total__c, Past_Due_Rental__c, Contract_Status_Code__c, Program_Type__c, Mask_NetInvestment__c, Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c, Term__c, Contract_Type__c, Final_Payment_Date__c FROM Contract_c__c ' +
    'WHERE Account__c = :accountID ' + String.escapeSingleQuotes(sort_str) + ' NULLS LAST LIMIT 10000');
  }

  } else {
   contracts = Database.query('select id, name, Active_Assets__c, Commencement_Date__c, Next_Due_Date__c, Balance_Remaining__c,' +
    'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode,' +
    'Past_Due_Total__c, Past_Due_Rental__c, Contract_status_code__c, Program_Type__c, Mask_NetInvestment__c,Next_Invoice_Date__c,Oldest_Reportable_Open_Billable_Date__c,Term__c,Contract_Type__c,Final_Payment_Date__c from Contract_c__c ' +
    +String.escapeSingleQuotes(sort_str)+ 'NULLS LAST LIMIT 10000'); // SOQL Injection - SM

  }



  return contracts;
 }


 public String getWhereClause() {
  String where_clause;
  searchContract = new list < Contract_c__c > ();

  //For GP_Home, don't filter by active or inactive
  String strurl = ApexPages.currentPage().getUrl();
  if (strurl.toLowerCase().contains('gp_home')) {
   return '';
  }

  //Baseline where clause; gets overwritten based on scenario
  where_clause = ' WHERE Active_Assets__c' + (active ? '>' : '=') + 0;

  //If table search has been done...
  if (contractsSearch != null && contractsSearch.size() > 0) {
   system.debug('Using filtered search list');
   where_clause = ' WHERE Id in :contractsSearch AND Active_Assets__c' + (active ? '>' : '=') + 0;

   //SOSL does not search date/currency/state fields. Have to check these manually in where clause
  } else if (string.isNotBlank(mySearch)) {
   system.debug('Checking manual fields for: ' + ' ' + mySearch);
   pattern datePattern = pattern.compile('^([1-9]|0[0-9]|1[012])[\\/\\-]([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-](((19|20)\\d\\d)|(\\d\\d))$');
   matcher dateMatcher = datePattern.matcher(mySearch);
   pattern assetsPattern = pattern.compile('^\\d+$');
   matcher assetsMatcher = assetsPattern.matcher(mySearch);
   system.debug('dateMatcher: ' + dateMatcher);
   if (dateMatcher.matches()) {
    system.debug('Valid date detected');
    page_num = '1';
    //searchDate=date.parse(dateMatcher.group(1) + '/' + dateMatcher.group(2) + '/' + dateMatcher.group(3));
    where_clause = ' WHERE (Commencement_Date__c =:searchDate OR Next_Invoice_Date__c=:searchDate OR Oldest_Reportable_Open_Billable_Date__c=:searchDate) AND  Active_Assets__c' + (active ? '>' : '=') + 0;
   } else {
    system.debug('Checking for numbers');
    string numberString = mySearch.replace(',', '');

    //Check for decimal value for netInvestment
    if (numberString.countMatches('.') == 1 || numberString.isNumeric()) {
     system.debug('Number/Decimal detected');
     searchNumber = decimal.valueOf(numberString);
     where_clause = ' WHERE (Net_Investment__c =:searchNumber or Active_Assets__c =:searchNumber) AND Active_Assets__c' + (active ? '>' : '=') + 0;
    }

   }
  } else if (string.isNotBlank(mySearchInactive)) {
   system.debug('Checking manual fields for: ' + ' ' + mySearchInactive);
   pattern datePattern = pattern.compile('^([1-9]|0[0-9]|1[012])[\\/\\-]([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-](((19|20)\\d\\d)|(\\d\\d))$');
   matcher dateMatcher = datePattern.matcher(mySearchInactive);
   pattern assetsPattern = pattern.compile('^\\d+$');
   matcher assetsMatcher = assetsPattern.matcher(mySearchInactive);
   system.debug('dateMatcher: ' + dateMatcher);
   if (dateMatcher.matches()) {
    system.debug('Valid date detected');
    page_num = '1';
    searchDate = date.parse(dateMatcher.group(1) + '/' + dateMatcher.group(2) + '/' + dateMatcher.group(3));
    where_clause = ' WHERE (Commencement_Date__c =:searchDate OR Next_Invoice_Date__c=:searchDate OR Oldest_Reportable_Open_Billable_Date__c=:searchDate) AND  Active_Assets__c' + (active ? '>' : '=') + 0;
   } else {
    system.debug('Checking for numbers');
    string numberString = mySearchInactive.replace(',', '');

    //Check for decimal value for netInvestment
    if (numberString.countMatches('.') == 1 || numberString.isNumeric()) {
     system.debug('Number/Decimal detected');
     searchNumber = decimal.valueOf(numberString);
     where_clause = ' WHERE (Net_Investment__c =:searchNumber or Active_Assets__c =:searchNumber) AND Active_Assets__c' + (active ? '>' : '=') + 0;
    }
   }

  }
  //Used for internal employees (GP_Search)
  if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
   system.debug('session data ' + accountID);
   where_clause = where_clause.replace('WHERE', '');
   where_clause = ' WHERE account__c = \'' + accountID + '\' AND ' + where_clause;
  }

  //Take note of the contract searched for. Don't include this initially...will float to top later
  if (searchContractId != null) {
   system.debug('Checking for searched contract...');
   // P--> SOQL Injection
  //  searchContract = Database.query('select id, name, Active_Assets__c, Commencement_Date__c, Balance_Remaining__c, Next_Due_Date__c,Principal_Balance__c, contract_status_code__c, Net_Investment__c,' +
  //   'Contract_AR_Country__c, source__c, Past_Due_Total__c, Past_Due_Rental__c, Program_Type__c, currencyisocode, Mask_NetInvestment__c,Next_Invoice_Date__c,Oldest_Reportable_Open_Billable_Date__c,Term__c from contract_c__c ' + where_clause + 'and id = :searchContractId');
    //String dynamicsearchQuery = 'SELECT Id, Name, Active_Assets__c, Commencement_Date__c, Balance_Remaining__c, Next_Due_Date__c, Principal_Balance__c, Contract_Status_Code__c, Net_Investment__c,' +
//      'Contract_AR_Country__c, Source__c, Past_Due_Total__c, Past_Due_Rental__c, Program_Type__c, CurrencyIsoCode, Mask_NetInvestment__c, Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c, Term__c FROM Contract_c__c ' + where_clause + ' AND Id = :searchContractId';

//    searchContract = Database.query(dynamicsearchQuery);
    searchContract = Database.query(String.escapeSingleQuotes('SELECT Id, Name, Active_Assets__c, Commencement_Date__c, Balance_Remaining__c, Next_Due_Date__c, Principal_Balance__c, Contract_Status_Code__c, Net_Investment__c,' + 'Contract_AR_Country__c, Source__c, Past_Due_Total__c, Past_Due_Rental__c, Program_Type__c, CurrencyIsoCode, Mask_NetInvestment__c, Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c, Term__c FROM Contract_c__c ' + where_clause + ' AND Id = :searchContractId'));

   if (searchContract.size() > 0) {
    system.debug('Searched contract fits within criteria. Exclude it initially so we can float to top later.');
    where_clause += ' and id != :searchContractId';
   }
  }



  return where_clause;
 }

 public String mySearch {
  get;
  set;
 }
 public List < Contract_c__c > contractsSearch {
  get;
  set;
 }
 public Boolean dateMatch {
  get {
   system.debug('entering dateMatch getter');
   if (mySearch != null) {
    pattern datePattern = pattern.compile('^([1-9]|0[0-9]|1[012])[\\/\\-]([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-](((19|20)\\d\\d)|(\\d\\d))$');
    matcher dateMatcher = datePattern.matcher(mySearch);
    if (dateMatcher.matches()) {
     dateMatch = true;

    } else {
     dateMatch = false;

    }
   }

   if (mySearchInactive != null) {
    pattern datePattern = pattern.compile('^([1-9]|0[0-9]|1[012])[\\/\\-]([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-](((19|20)\\d\\d)|(\\d\\d))$');
    matcher dateMatcher = datePattern.matcher(mySearchInactive);
    if (dateMatcher.matches()) {
     dateMatch = true;
    } else {
     dateMatch = false;
    }
   }

   return dateMatch;
  }
  set;
 }

 public void executeSearch() {
  system.debug('entering executeSearch');
  system.debug('<<<<<<<<<<<<<fullContractList' + fullContractList); {

   if (mySearchInactive.length() > 1 && dateMatch == false) {

    mySearchInactive = mySearchInactive.trim();
    mySearchInactive = mySearchInactive.toUppercase();
    List < List < SObject >> mySearchList = null;

    //Adding logic to handle searches for individual contract numbers
    if (mySearchInactive.length() == 15 && mySearchInactive.substring(3, 4).contains('-') && mySearchInactive.substring(11, 12).contains('-')) {
     String mySearch2 = mySearchInactive;
     mySearchList = [FIND: mySearch2 IN NAME FIELDS RETURNING Contract_c__c(id where name = : mySearchInactive)];
     system.debug('<<<<<<<<<<<<<mySearch2' + mySearchInactive);

    } else {
     String mySearch2 = mySearchInactive + '*';
     system.debug('<<<<<<<<<<<<<mySearchInactive' + mySearchInactive);

     mySearchList = [FIND: mySearch2 IN NAME FIELDS RETURNING Contract_c__c(id where id IN: fullContractList)];
    }

    System.debug('search list: ' + mySearchList);

    if (mySearchList[0].isEmpty()) {
     //Try search by serial number
     list < Asset__c > assts = GP_ContractSharing.getAssetsBySerial(mySearchInactive, fullContractList);

     if (!assts.isEmpty()) {
      //Grab the contract
      mySearchList[0] = [select id from Contract_c__c where id = : assts[0].Contract_Number__c];
     }
    }

    if (mySearchList != null) {
     getInActivecontract();
    }
   }
  }


  if (mySearch != null && mySearch.length() > 1 && dateMatch == false) {

   mySearch = mySearch.trim();
   mySearch = mySearch.toUppercase();

   List < List < SObject >> mySearchList = null;

   //Adding logic to handle searches for individual contract numbers
   if (mySearch.length() == 15 && mySearch.substring(3, 4).contains('-') && mySearch.substring(11, 12).contains('-')) {

    String mySearch3 = mySearch;
    mySearchList = [FIND: mySearch3 IN NAME FIELDS RETURNING Contract_c__c(id where name = : mySearch)];
    system.debug('<<<<<<<<<<<<<mySearch3' + mySearch);

   } else {


    String mySearch3 = mySearch + '*';
    system.debug('<<<<<<<<<<<<<mySearch' + mySearch);
    mySearchList = [FIND: mySearch3 IN NAME FIELDS RETURNING Contract_c__c(id where id in : fullContractList)];
   }

   System.debug('search list: ' + mySearchList);

   if (mySearchList[0].isEmpty()) {
    //Try search by serial number
    list < Asset__c > assts = GP_ContractSharing.getAssetsBySerial(mySearch, fullContractList);

    if (!assts.isEmpty()) {
     //Grab the contract
     mySearchList[0] = [select id from Contract_c__c where id = : assts[0].Contract_Number__c];
    }
   }

   if (mySearchList != null) {
    getactivecontract();
   }
  }


 }

 public void clearSearch() {
  dateMatch = false;
  page_num = '1';
  page_size = page_size_select;
  mySearch = null;
  mySearchInactive = null;
  contractsSearch = null;
  contracts = null;
 }

 public Boolean active {
  get {
   if (active == null) {
    active = true;
   }
   return active;
  }
  set;
 }
 //FIXME - code used for pagination, should be integrated into GP_Pagination.cls
 //the Issue - the search variables for pages using pagination vary - see 6 lines down
 //9/6/2012 - LO   
 public void runQuery() {
  System.debug('page_num:' + page_num);
  System.debug('the page size selected at runquery' + ' ' + 'page_size_select: ' + page_size_select);
  recalculatePage();
  contracts = null;
 }


 public void doSortAndReload() {
  super.doSort();
  contracts = null;
  searchContractId = null; //Once sorting starts, stop floating the searched to the top
  searchContract = null;
  hasSorted = true;
 }

 public void sortingFilter() {
  if (mySearch != null && mySearch.length() > 1)
   getActivecontract();
  if (mySearchInactive.length() > 1)
   getInActivecontract();

 }

 public PageReference navigate() {
  string paramval = ApexPages.CurrentPage().getParameters().get('contractId');

  if (paramval != null) {
    Contract_c__c con;
    if (Schema.sObjectType.Contract_c__c.isAccessible()) {
        con = [select Account__r.Name, Legal_Status_Code__c, UnisonDealer__c, Balance_Remaining__c, Commencement_date__c,
        Payment_Amount__c, Next_Due_Date__c, Net_investment__c,Principal_Balance__c, Last_Payment_Date__c, Invoice_Date__c, Contract_Type__c, Final_Payment_Date__c,
        Term__c, Gross_Equipment_Cost__c, Past_Due_Total__c, Variable_Payment__c, Past_Due_Rental__c, Program_Type__c, Termination_Date__c,
        Oldest_Reportable_Open_Billable_Date__c, Next_Invoice_Date__c,source__c, branch__c, Branch_Code__c, Active_Assets__c, Contract_status_code__c from Contract_c__c where id = : paramval
      ];
    }
   if (!GP_Utility.isElgibleContractToView(con)) {
    String phone = GP_Utility.getCountrySupportPhone(GP_Utility.getUsersPortalCountry());
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Issue_looking_up_your_contracts + ' ' + phone + '.'));
   } else {
    PageReference pageRef = new PageReference('');
    if (System.URL.getSalesforceBaseUrl().getHost().contains('catfinancialna')) {
     pageRef = new PageReference('/GP_ContractSummary');
    } else {
     pageRef = new PageReference('/apex/GP_ContractSummary');
    }
    pageRef.getParameters().put('contractId', con.Id);
    return pageRef;
   }
  }
  System.debug('paramval:' + paramval);
  return null;
 }

 public List < Contract_c__c > getActivecontract() {
  system.debug('entering getActivecontract');
  List < Contract_c__c > allcon = new List < Contract_c__c > ();
  allcon = getActiveAndInactiveContracts();
  // if part is to display active contracts  when contracts are being searched
  if (mysearch != null && mysearch != '') {
   system.debug('@@@@@@@@@@@@@' + mySearch);

   Activecontracts.clear();
   // date mydate ;
   pattern datePattern = null;
   if (date_format == 'dd/MM/yy')
    datePattern = pattern.compile('^([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-]([1-9]|0[0-9]|1[012])[\\/\\-]((\\d\\d))$');
   else if (date_format == 'yyyy/MM/dd')
    datePattern = pattern.compile('^(((19|20)\\d\\d)|(\\d\\d))[\\/\\-]([1-9]|0[0-9]|1[012])[\\/\\-]([0-9]|0[0-9]]|[012]\\d|3[01])$');
   else if (date_format == 'dd/MM/yyyy')
    datePattern = pattern.compile('^([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-]([1-9]|0[0-9]|1[012])[\\/\\-](((19|20)\\d\\d)|(\\d\\d))$');



   matcher dateMatcher = datePattern.matcher(mySearch);
   String sfdcDate = '';
   system.debug(' mySearch ' + mySearch);
   system.debug(date_format);

   boolean datesearch = false;
   if (dateMatcher.matches()) {
    datesearch = true;
   }
   system.debug(' datesearch ' + datesearch);

   for (Contract_c__c c: allcon) {

    if (c.Active_Assets__c > 0) {


     if (datesearch) {

      sfdcDate = convertDateToSFDC(date_format, mySearch);

      system.debug(' User Date Format ' + mySearch);

      system.debug(' Salesforce Date Format ' + pageLocale);

      system.debug(' Salesforce Date Format Search ' + sfdcDate);


      if (c.Oldest_Reportable_Open_Billable_Date__c== date.parse(sfdcDate) && isOffsysNextInvoiceDate ==false) {
       Activecontracts.add(c);
      }
      if (c.Next_Invoice_Date__c== date.parse(sfdcDate) && isOffsysNextInvoiceDate ){
       Activecontracts.add(c);
      }

     } else {
      if (c.name.contains(mysearch)) {
       Activecontracts.add(c);

      }

     }
    }
   }

   return Activecontracts;
  }

  // else part is to display all active contracts    
  else {
   Activecontracts.clear();

   for (Contract_c__c c: allcon) {

    if (c.Active_Assets__c > 0) {
     Activecontracts.add(c);

    }
   }

   return Activecontracts;


  }



 }

 private String convertDateToSFDC(String date_format, String mySearch) {

  //String sfdcFormat = GP_Properties__c.getInstance(pageLocale).Long_Value__c;





  String[] myStr = mySearch.split('/');

  integer day, mon, year;

  if (date_format == 'dd/MM/yy' || date_format == 'dd/MM/yyyy') {
   day = Integer.valueof(myStr[0]);
   mon = Integer.valueof(myStr[1]);
   year = Integer.valueof(myStr[2]);

  } else if (date_format == 'yyyy/MM/dd') {
   year = Integer.valueof(myStr[0]);
   mon = Integer.valueof(myStr[1]);
   day = Integer.valueof(myStr[2]);

  }


  Date d = Date.newInstance(year, mon, day);

  String s = d.format(); //(sfdcFormat) ;
  return s;
 }



 /* To get all inactive contracts.
 This method will also work as a search functionality in Inactive contract list */
 public List < Contract_c__c > getInActivecontract() {
  system.debug('entering getInActivecontract');
  List < Contract_c__c > allcon = new List < Contract_c__c > ();
  allcon = getActiveAndInactiveContracts();

  // if part is to display inactive contracts  when contracts are being searched
  if (mySearchInactive != null && mySearchInactive != '') {

   InActivecontracts.clear();
   // date mydate ;
   pattern datePattern = null;
   if (date_format == 'dd/MM/yy')
    datePattern = pattern.compile('^([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-]([1-9]|0[0-9]|1[012])[\\/\\-]((\\d\\d))$');
   else if (date_format == 'yyyy/MM/dd')
    datePattern = pattern.compile('^(((19|20)\\d\\d)|(\\d\\d))[\\/\\-]([1-9]|0[0-9]|1[012])[\\/\\-]([0-9]|0[0-9]]|[012]\\d|3[01])$');
   else if (date_format == 'dd/MM/yyyy')
    datePattern = pattern.compile('^([0-9]|0[0-9]]|[012]\\d|3[01])[\\/\\-]([1-9]|0[0-9]|1[012])[\\/\\-](((19|20)\\d\\d)|(\\d\\d))$');


   matcher dateMatcher = datePattern.matcher(mySearchInactive);
   String sfdcDate = '';
   system.debug(' mySearchInactive in getInActivecontract(): ' + mySearchInactive);
   system.debug('date format = ' + date_format);

   boolean datesearch = false;
   if (dateMatcher.matches()) {
    datesearch = true;
   }
   system.debug(' datesearch ' + datesearch);


   for (Contract_c__c c: allcon) {

    if (c.Active_Assets__c == 0) {



     if (datesearch) {

      sfdcDate = convertDateToSFDC1(date_format, mySearchInactive);

      system.debug(' User Date Format ' + mySearchInactive);

      system.debug(' Salesforce Date Format ' + pageLocale);

      system.debug(' Salesforce Date Format Search ' + sfdcDate);


      
      if (c.Oldest_Reportable_Open_Billable_Date__c== date.parse(sfdcDate) && isOffsysNextInvoiceDate == false) {
       InActivecontracts.add(c);
      }
      if (c.Next_Invoice_Date__c == date.parse(sfdcDate) && isOffsysNextInvoiceDate ) {
       InActivecontracts.add(c);
      }

     } else {
      if (c.name.contains(mySearchInactive)) {
       InActivecontracts.add(c);

      }

     }
    }
   }

   return InActivecontracts;
  }

  // else part is to display all active contracts    
  else {
   InActivecontracts.clear();

   for (Contract_c__c c: allcon) {

    if (c.Active_Assets__c == 0) {
     InActivecontracts.add(c);

    }
   }

   return InActivecontracts;


  }



 }

 private String convertDateToSFDC1(String date_format, String mySearchInactive) {

  //String sfdcFormat = GP_Properties__c.getInstance(pageLocale).Long_Value__c;





  String[] myStr = mySearchInactive.split('/');

  integer day, mon, year;

  if (date_format == 'dd/MM/yy' || date_format == 'dd/MM/yyyy') {
   day = Integer.valueof(myStr[0]);
   mon = Integer.valueof(myStr[1]);
   year = Integer.valueof(myStr[2]);

  } else if (date_format == 'yyyy/MM/dd') {
   year = Integer.valueof(myStr[0]);
   mon = Integer.valueof(myStr[1]);
   day = Integer.valueof(myStr[2]);

  }


  Date d = Date.newInstance(year, mon, day);

  String s = d.format(); //(sfdcFormat) ;
  return s;
 }
}