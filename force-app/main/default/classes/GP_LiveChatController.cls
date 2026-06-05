public with sharing class GP_LiveChatController {
 static final String CUSTOMER_PORTAL = 'CustomerPortal';
 static final String INTERNAL_USER = '**Internal User**';
 static final String DEALER_USER = '**Dealer User**';
 public string language {
  get;
  set;
 }
 public string chatKey1 {
  get;
  set;
 }
 public string sl {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }

 private boolean isDealerUser() {
  if (ApexPages.currentPage().getHeaders().get('Referer') != null) {
   string referer = ApexPages.currentPage().getHeaders().get('Referer');
   return (referer.contains('dealer'));
  }
  return false;
 }

 public GP_LiveChatController() {
  isMobileDetect = GP_Utility.detectDevice();
  System.debug('1');
  language = GP_Utility.getLocale();
  System.debug('2:' + language);
 }

 public string getCustomerName() {
  System.debug('3');
  if (UserInfo.getFirstName() == CUSTOMER_PORTAL) {
   return null;
  } else {
   return UserInfo.getFirstName() + ' ' + UserInfo.getLastName();
  }
 }
 public string getCustomerEmail() {
  if (UserInfo.getFirstName() == CUSTOMER_PORTAL) {
   return null;
  } else {
   return [select email from User where id = : UserInfo.getUserId()].email;
  }
 }

 public string getLastItem() {
  System.debug('4');
  GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
  string lastItem;

  if (userData.Last_Contract__c != null) {
   lastItem = userData.Last_Contract__c;
   if (lastItem.startsWith('CS')) {
    lastItem = lastItem.replace('CS', '');
   }
   return lastItem;
  } else if (userData.Comm_Acct_Num__c != null) {
   return userData.Comm_Acct_Num__c;
  } else {
   return null;
  }
 }

 public string getCCans() {
  System.debug('5');
  list < Account > accts = new list < Account > ();
  string ccans = '';

  if (GP_Utility.isCustomerPortalUser()) {
   accts = [select ccan__c, source__c from account
    where recordTypeId != : GP_Utility.getCARecordType()
   ];

   if (accts.size() > 0) {
    for (Account acct: accts) {
     if (acct.ccan__c != null) {
      ccans += acct.ccan__c + ' (' + acct.source__c + ')' + ' | ';
     }
    }
   }
   return ccans;
  } else {
   ccans = INTERNAL_USER;
   if (isDealerUser()) {
    ccans = DEALER_USER;
   }
   return ccans;
  }
 }

 public string getCommAccts() {
  System.debug('6');
  list < Account > accts = new list < Account > ();
  string comAccts = '';

  if (GP_Utility.isCustomerPortalUser()) {
   accts = [select Comm_Acct_Num__c from account where recordTypeId = : GP_Utility.getCARecordType()];

   if (accts.size() > 0) {
    for (Account acct: accts) {
     if (acct.Comm_Acct_Num__c != null) {
      comAccts += acct.Comm_Acct_Num__c + ' | ';
     }
    }
   }
   return comAccts;
  } else {
   comAccts = INTERNAL_USER;
   if (isDealerUser()) {
    comAccts = DEALER_USER;
   }
   return comAccts;
  }
 }


}