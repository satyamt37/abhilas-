public with sharing class GP_PreferencesController {
 public boolean showLeaseLoanOptions {
  get {
   return GP_Session_Data__c.getInstance().isLeaseLoanUser__c;
  }
  set;
 }

 public boolean showInvDeliveryOptions {
  get;
  set;
 }

 public GP_PreferencesController() {
  TA_Country__c countrySettings = GP_Utility.getCountrySettings();

  if (countrySettings.GP_InvoiceDelivery__c)
   showInvDeliveryOptions = countrySettings.GP_InvoiceDelivery__c;
 }



 public boolean showComAcctNotification {
  get {
   return GP_Session_Data__c.getInstance().isCommAcctUser__c;
  }
  set;
 }

 public List < Contract_c__c > contracts {
  get {
   contracts = Database.query('select Name, Contract_Type__c, Contract_Address__c, Contract_City__c, Contract_Country__c, Contract_State_Province__c, Contract_Zip_Postal_Code__c ' +
    'from Contract_c__c limit 3');
   return contracts;
  }
  set;
 }
}