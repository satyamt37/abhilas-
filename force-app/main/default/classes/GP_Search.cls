public with sharing class GP_Search {
 public string contNum {
  get;
  set;
 }
 public string ccan {
  get;
  set;
 }
 public string caNum {
  get;
  set;
 }
   public boolean isMobileDetect{get;set;}      

  public String language {
  get;
  set;
 }
 public boolean invalidCont {
  get;
  set;
 }
 public boolean invalidCA {
  get;
  set;
 }
 public boolean showcontResults {
  get;
  set;
 }
  public boolean showCommercial {   
  get;
  set;
 }
 public id searchContractId {
  get;
  set;
 } //Used on later screen to highlight
 private User user;
 public list < Contract_c__c > conts {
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

 public GP_Search() {
 
                isMobileDetect=GP_Utility.detectDevice();
                system.debug ('Searching isMobileDetect: ' + isMobileDetect);

  user = [Select id, ContactId from User where id = : UserInfo.getUserId()];
  
  
   /* showCommercial = [select id,Commercial_Account_Enable__c from ta_country__c where Country_Code__c = : GP_Utility.getUsersPortalCountry()].Commercial_Account_Enable__c;
*/
 }

 public pageReference searchContracts() {
  ccan = null;
  conts = new list < Contract_c__c > ();
  contNum = contNum.trim();
  system.debug('Searching for input: ' + contNum);

  //Send dealer users to their own search
  if (GP_Utility.isDealerPortalUser()) {
   conts = searchContractsDealer();

   if (conts.size() == 0) {
    system.debug('#Contracts Size: ' + '0');
   }

   if (conts.size() > 0) {
    ccan = conts[0].account__c;
   }
  } else {
   //Search by cont #
   if (GP_Utility.isContract(contNum)) {
    system.debug('Cont # detected. Searching by contract');
    conts = [select id, name, source__c, account__c from Contract_c__c where name = : contNum.replace(' ', '')];

    if (conts.size() > 0) {
     if (conts.size() > 1) {
      showcontResults = true;
      return ApexPages.currentPage();
     }
     ccan = conts[0].account__c;
     searchContractId = conts[0].id;
    }
   } else {
    //try by serial number instead
    system.debug('Serial # detected. Searching by serial');
    Asset__c[] assets = [Select account__c, contract_number__c From Asset__c where serialNumber__c = : contNum.replace(' ', '')];

    if (assets.size() == 0) {
     system.debug('#Asset Size: ' + '0');
    }

    if (assets.size() > 0) {
     ccan = assets[0].Account__c;
     searchContractId = assets[0].contract_number__c;
    }
   }
  }

  if (ccan == null) {
   invalidCont = true;
   return ApexPages.CurrentPage();
  }

  return sendToContractResults();
 }

 public PageReference sendToContractResults() {
  showcontResults = true;
  PageReference pageRef = Page.GP_Contracts;

  //Store values in cookie so we can remember search results from any other page
  Cookie acctCookie = new cookie('searchAccount', ccan, null, -1, false);
  Cookie contCookie = new cookie('searchContract', searchContractId, null, -1, false);

  pageRef.setCookies(new Cookie[] {
   acctCookie,
   contCookie
  });
  return pageRef;
 }

 public list < Contract_c__c > searchContractsDealer() {
  //Use sharing class to grant permission or dealer if user should be able to see the contract
  //Good to check sharing every time in case an account has new contracts added to it
  GP_ContractSharing contShare = new GP_ContractSharing();
  list < Contract_c__c > conts = new list < Contract_c__c > ();

  //Lookup by contract #
  if (GP_Utility.isContract(contNum)) {
   system.debug('Cont # detected. Searching by contract');
   conts = contShare.getDealerContracts(Userinfo.getUserId(), contNum);
   system.debug('#Userid: ' + Userinfo.getUserId());
   system.debug('#Contract Number: ' + contNum);
   system.debug('#Contract2 Size: ' + conts.size());

   if (conts != null && conts.size() > 0) {
    searchContractId = [select id from Contract_c__c where name = : contNum and id in : conts limit 1].Id;
   }
  } else {
   //try by serial number instead
   system.debug('Serial # detected. Searching by serial: ' + contNum);
   Contract_c__c contractNumberForSerial = contShare.getContractNumber(contNum);
   if (contractNumberForSerial != null) {
    conts = contShare.getDealerContracts(Userinfo.getUserId(), contractNumberForSerial.Name);
    if (conts != null && conts.size() > 0) {
     searchContractId = contractNumberForSerial.Id;
    }
   }
  }
  return conts;
 }


/* public pageReference searchComAccts() {
  list < Account > accts = new list < Account > ();
  caNum = caNum.replace('-', '');
  caNum = caNum.replace(' ', '');
  string extId = 'PORTAL_CA_' + caNum;

  //Get the account so we can pull all children in the results
  accts = [select id, parentid, Cust_Type_of_Business__c from account where account_ext_id__c = : extId
   and recordtypeid = : AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
  ];
  if (accts.size() == 0) {
   invalidCA = true;
   return ApexPages.CurrentPage();
  } else {
   ccan = accts[0].id;

   //If this is an individual account, grab the parent instead
   if (accts[0].Cust_Type_of_Business__c == 'I') {
    system.debug('Individual account detected. Use parent ID instead: ' + accts[0].parentid);
    ccan = accts[0].parentid;
   }
   PageReference pageRef = Page.GP_CA_List;

   //Store values in cookie so we can remember search results from any other page
   Cookie acctCookie = new cookie('commAcctNum', ccan, null, -1, false);
   pageRef.setCookies(new Cookie[] {
    acctCookie
   });

   return pageRef;
  }
 }*/

 //Make sure internal users always see the full menu
 // Use try/catch because occasionally this hits a locking error
 public void updateUserData() {
  try {
   GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
   userData.isCommAcctUser__c = true;
   userData.isLeaseLoanUser__c = true;
   upsert userdata;
  } catch (Exception e) {
   string error = 'CP Search updateUser: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
   system.debug('Error: ' + error);
  }
 }

 public pageReference selectContract() {
  return sendToContractResults();
 }
}