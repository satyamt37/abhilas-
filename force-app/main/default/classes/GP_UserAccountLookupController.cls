public with sharing class GP_UserAccountLookupController {
 public string searchField {
  get;
  set;
 }
 public string searchChoice {
  get;
  set;
 }
 public string databaseChoice {
  get;
  set;
 }
  public string date_format {
  get;
  set;
 }
 public string language{
  get;
  set;
 }
 public list < User > userSearch {
  get;
  set;
 }
 public list < AEUser__c > AEUsers {
  get;
  set;
 }
 public list < Account > primaryAcct {
  get;
  set;
 }
 public list < Account > accts {
  get;
  set;
 }
 public list < Account > commAccts {
  get;
  set;
 }
 public list < Contract_c__c > conts {
  get;
  set;
 }
 public list < ContractDetail > badConts {
  get;
  set;
 }
 public list < User > accessUsers {
  get;
  set;
 }
 public boolean noUsers {
  get;
  set;
 }
 public boolean isBadBranch {
  get;
  set;
 }
 public string badBranch {
  get;
  set;
 }
 public boolean isLegal {
  get;
  set;
 }
 public string legalStatus {
  get;
  set;
 }
 public boolean isBlocked {
  get;
  set;
 }
 public ID removeAcctId {
  get;
  set;
 }
 public ID searchUserId {
  get;
  set;
 }



 //Main Drop-Down
 public List < SelectOption > getSearchOptions() {
  List < SelectOption > options = new List < SelectOption > ();
  options.add(new SelectOption('Username', system.Label.GP_Username));
  options.add(new SelectOption('Contract', system.Label.GP_Contract));
  options.add(new SelectOption('CCAN', system.Label.GP_CCAN));
  options.add(new SelectOption('Email', system.Label.GP_Email));
  return options;
 }

 public GP_UserAccountLookupController() {
  accts = new list < Account > ();
  commAccts = new list < Account > ();
  conts = new list < Contract_c__c > ();
  badConts = new list < ContractDetail > ();
  accessUsers = new list < User > ();
  

   /* string country = GP_Utility.getCountryBySource(contract.Source__c, contract.Country_Code__c);
    settings = GP_Utility.getCountrySettings(country);
    date_format = settings.GP_Date_Format__c;*/

    date_format = GP_Utility.getDualDateFormat();
 system.debug('country date_format = ' + date_format); 
}
 public pageReference doSearch() {
  clearLists();
  system.debug('Choice is: ' + searchChoice);
  if (searchChoice == 'Username') {
   searchByUsername();
  } else if (searchChoice == 'Contract') {
   searchByContract();
  } else if (searchChoice == 'CCAN') {
   searchByCCAN();
  } else if (searchChoice == 'Email') {
   searchByEmail();
  }

  return ApexPages.currentPage();
 }
 
  

 private void searchByUsername() {
  system.debug('Searching Username');
  //Get the user record
  userSearch = [select id, name, username, email, federationIdentifier, CreatedDate, LastLoginDate, ContactId from user
   where isactive = true and usertype = 'PowerCustomerSuccess'
   and(username = : GP_Utility.addPortalSuffix(searchField) or federationidentifier = : searchField) limit 1
  ];
  system.debug('RESET' + userSearch);
  if (userSearch.size() > 0) {
   User user = userSearch[0];
   searchUserId = user.Id;

   //Get the Account under which the user's contact record is located
   primaryAcct = [Select name, ccan__c, source__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c from Account where id in
    (Select accountId from Contact where id = : user.contactId)
   ];

   if (primaryAcct.size() > 0) {
    //Get other LL Accounts to which user has access
    accts = [select name, ccan__c, source__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c from Account
     where id in (select accountId from AccountShare where userorgroupid = : user.id)
     and recordTypeId != : GP_Utility.getCARecordType()
     and id != : primaryAcct[0].Id
     order by recordtypeid, source__c
    ];

    //Get other Commercial Accounts to which user has access
    commAccts = [select name, Comm_Acct_Num__c, Cust_Type_of_Business__c from Account
     where id in (select accountId from AccountShare where userorgroupid = : user.id)
     and recordTypeId = : GP_Utility.getCARecordType() and Cust_Type_of_Business__c != 'I'
     and id != : primaryAcct[0].Id
     order by recordtypeid, source__c
    ];

    //Get all contracts from all accounts, including the primary account
    conts = [select name, source__c, contract_status__c, contract_status_code__c, account__c from Contract_c__c where account__c in : accts
     or account__c = : primaryAcct[0].Id LIMIT 999
    ];


    //Build a map of Account CCANs to use later...
    map < ID, string > acctMap = new map < ID, string > ();
    for (Account acct: accts) {
     acctMap.put(acct.Id, acct.ccan__c);
    }
    acctMap.put(primaryAcct[0].Id, primaryAcct[0].ccan__c);
    //Loop over the contracts to mark off any that are in bad legal status
    badConts = new list < ContractDetail > ();
    for (Contract_c__c cont: conts) {
     string allowedCodes = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
     //if (cont.contract_status_code__c != null && !allowedCodes.Contains(cont.contract_status_code__c)) {
      ContractDetail badCont = new ContractDetail();
      badCont.contNum = cont.Name;
      badCont.source = cont.source__c;
      badCont.status = cont.contract_status__c;
      badCont.acctNum = acctMap.get(cont.account__c); //Include the account CCAN for convenience
      badConts.add(badCont);
    //} 
    }
   }
  } else {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Username_not_found_in_Portal));
  }

  //Check for previous AE permissions
  AEUsers = [select name, ccan__c, source__c from AEUser__c where name = : searchField];
 }

 private void searchByEmail() {
  system.debug('Searching Email');
  userSearch = [select name, email, username, federationIdentifier, CreatedDate, LastLoginDate from user
   where isactive = true and usertype = 'PowerCustomerSuccess'
   and email = : searchField
  ];
  if (userSearch.size() < 1) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_address_not_found));
  }

 }

 private void searchByContract() {
  system.debug('Searching Contract');
  //Get the contract 
  list < Contract_c__c > conts = [select name, account__c, source__c, Branch__c, Branch_Code__c, Branch_Code_Short__c, contract_status__c, blocked_from_portal__c
   from Contract_c__c where name = : searchField
  ];
  if (conts.size() == 0) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Contract_not_found));
  } else {
   Contract_c__c cont = conts[0];

   //Take note if it's an ineligible branch
   string allowedBranches = GP_Properties__c.getInstance('Allowed Branch Codes').Long_Value__c;

   System.debug('cont.source__c:' + cont.source__c);
   System.debug('cont.source__c:' + cont);
   List < TA_Country__c > settings = [select country_code__c, GP_Restricted_Legal_Status_Codes__c, GP_Restricted_Branch_Code__c, Source_DB__c from TA_Country__c];
   System.debug('settings:' + settings);

   TA_Country__c setting = [select country_code__c, GP_Restricted_Legal_Status_Codes__c, GP_Restricted_Branch_Code__c from TA_Country__c where Source_DB__c includes(: cont.source__c)];

   system.debug('country code = ' + setting.country_code__c);
   system.debug('legal codes = ' + setting.GP_Restricted_Legal_Status_Codes__c);
   system.debug('branch codes = ' + setting.GP_Restricted_Branch_Code__c);

   Set < String > restrictedBranchCodes = new Set < String > ();
   if (setting.GP_Restricted_Branch_Code__c != null) {
    restrictedBranchCodes = new Set < String > ((setting.GP_Restricted_Branch_Code__c).split(';'));
   }
   system.debug('restricted branch Codes = ' + restrictedBranchCodes);

   if (restrictedBranchCodes != null && restrictedBranchCodes.contains(cont.Branch__c)) {
    badBranch = cont.Branch__c;
    isBadBranch = true;
   }

   //if (cont.branch__c != null && !allowedBranches.Contains(cont.Branch__c)){
   //  badBranch = cont.Branch__c;
   //  isBadBranch = true;
   //}

   //Take note if it's in bad legal status
   string allowedCodes = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
   Set < String > restrictedLegalCodes = new Set < String > ();
   if (setting.GP_Restricted_Legal_Status_Codes__c != null) {
    restrictedLegalCodes = new Set < String > ((setting.GP_Restricted_Legal_Status_Codes__c).split(';'));
   }
   system.debug('restricted legal Codes = ' + restrictedLegalCodes);

   if (restrictedLegalCodes != null && restrictedLegalCodes.Contains(cont.contract_status__c)) {
    legalStatus = cont.contract_status__c;
    isLegal = true;
   }

   //if (cont.contract_status__c != null && !allowedCodes.Contains(cont.contract_status__c)){
   //  legalStatus = cont.contract_status__c;
   //  isLegal = true;
   //}

   //Take note if it's blocked
   if (cont.blocked_from_portal__c == true) {
    isBlocked = true;
   }

   //Grab any users who have automatic visibility from their primary Contact record
   list < Contact > portalContacts = [select id from Contact where accountId = : cont.Account__c];
   list < User > primaryUsers = [select id from User where ContactId in : portalContacts];
   system.debug('portal contacts = ' + portalContacts);
   system.debug('primary users =' + primaryUsers);

   //Get any other users who have access via accountshares
   list < AccountShare > shares = [select userorgroupid from AccountShare where accountId = : conts[0].account__c];
   system.debug('account id = ' + conts[0].account__c);
   system.debug('account shares = ' + shares);
   getAccessUsers(primaryUsers, shares);
  }
 }


 private void searchByCCAN() {
  system.debug('Searching CCAN');
  list < Account > accts = [select id from Account
   where recordTypeId != : GP_Utility.getCARecordType() and ccan__c = : searchField
  ];
  if (accts.size() == 0) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_CCAN_not_found));
  } else {
   //Grab any users who have automatic visibility from their primary Contact record
   list < Contact > portalContacts = [select id from Contact where accountId IN: accts];
   list < User > primaryUsers = [select id from User where ContactId in : portalContacts];

   //Get any other users who have access via accountshares
   list < AccountShare > shares = [select userorgroupid from AccountShare where accountId IN: accts];
   getAccessUsers(primaryUsers, shares);
  }
 }


 private void getAccessUsers(list < User > primaryUsers, list < AccountShare > shares) {
  list < ID > UserIds = new list < ID > ();
  for (AccountShare share: shares) {
   UserIds.add(share.userorgroupid);
  }
  system.debug('User Ids = ' + UserIds);
  accessUsers = [select name, email, username, federationIdentifier, CreatedDate, LastLoginDate from User
   where(id in : UserIds or id in : primaryUsers) and usertype = 'PowerCustomerSuccess'
   and isactive = true
  ];
  system.debug('access users = ' + accessUsers);
  if (accessUsers.size() == 0) {
   noUsers = true;
  }
 }

 public void removeAccount() {

  GP_RemoveSharing remover = new GP_RemoveSharing();
  remover.removeAccount(removeAcctId, searchUserId);
  /*system.debug('in remove acct: ' + removeAcctId + ' user: ' + searchUserId);
  AccountShare acctShare = [select id from AccountShare where accountId = :removeAcctId and userOrGroupId = :searchUserId];
  delete acctShare;
        
  list<Contract_c__c> acctConts = [select id from Contract_c__c where account__c = :removeAcctId];
  list<Contract_c__share> contShares = [select id from Contract_c__share 
                                      where userOrGroupId = :searchUserId and parentId in :acctConts];
  delete contShares;*/
  system.debug('about to do search again');
  doSearch();
  system.debug('account list =' + accts);
 }

 private void clearLists() {
  userSearch = new list < User > ();
  AEUsers = new list < AEUser__c > ();
  primaryAcct = new list < Account > ();
  accts = new list < Account > ();
  commAccts = new list < Account > ();
  conts = new list < Contract_c__c > ();
  badConts = new list < ContractDetail > ();
  accessUsers = new list < User > ();
  noUsers = null;
  isBadBranch = null;
  badBranch = null;
  isLegal = false;
  isBlocked = false;
 }

 private class ContractDetail {
  public string contNum {
   get;
   set;
  }
  public string source {
   get;
   set;
  }
  public string status {
   get;
   set;
  }
  public string acctNum {
   get;
   set;
  }
 }

}