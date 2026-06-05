public with sharing class GP_ChangeAddressController extends GP_ContractsController {
 public Boolean business {
  get;
  set;
 }
 public Boolean billing {
  get;
  set;
 }
 public Boolean equipmentLocation {
  get;
  set;
 }
 public String firstName {
  get;
  set;
 }
 public String lastName {
  get;
  set;
 }
 public String emailAddress {
  get;
  set {
   emailAddress = value == null ? value : value.trim();
  }
 }
 public String emailAddressVerification {
  get;
  set {
   emailAddressVerification = value == null ? value : value.trim();
  }
 }
 public String phone {
  get;
  set;
 }
 public String street1 {
  get;
  set;
 }
 public String street2 {
  get;
  set;
 }
 public String city {
  get;
  set;
 }
 public String state {
  get;
  set;
 }
 public String zip {
  get;
  set;
 }
 public String contractsString {
  get;
  set;
 }
 public List < String > contractList {
  get;
  set;
 }
 public String contractNumber {
  get;
  set;
 }
 public boolean showAddress {
  get;
  set;
 }
 public boolean showContracts {
  get;
  set;
 }
 public Boolean allContracts {
  get;
  set;
 }
 public String user_locale {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public Boolean showAddressChangeForm {
  get;
  set;
 }
 public Boolean DisableAddressChangeSelectContarct {
  get;
  set;
 }
 public Boolean EnableAddressChangeSelectContarct {
  get;
  set;
 }

 public String nooptiondesktop {
  get;
  set;
 }

 public List < SelectOption > getStateOptions() {
  String country = GP_Utility.getUsersPortalCountry();
  return AdminUtility.getAllStatesAbbrev(country);
 }

 public List < SelectOption > getAllContractsOptions() {
  List < SelectOption > options = new List < SelectOption > ();
  options.add(new SelectOption('true', system.Label.GP_Yes));
  options.add(new SelectOption('false', system.Label.GP_No));
  return options;
 }

 public GP_ChangeAddressController() {

  settings = GP_Utility.getCountrySettings();
  system.debug('if(settings.GP_isAddress_Change_Physical_Form_Req__c)' + (settings.GP_isAddress_Change_Physical_Form_Req__c));
  if (settings.GP_isAddress_Change_Physical_Form_Req__c) {

   showAddressChangeForm = true;
   showAddress = false;
   showContracts = false;
   DisableAddressChangeSelectContarct = false;
   allContracts = false;
   street2 = '';
   user_locale = GP_Utility.getLocale();
  } else if (settings.GP_DisableAddressChangeSelectContarct__c) {
   DisableAddressChangeSelectContarct = true;
   showAddress = true;
   showContracts = false;
   allContracts = true;
   street2 = '';
   user_locale = GP_Utility.getLocale();
  } else {
   EnableAddressChangeSelectContarct = true;
   showAddress = true;
   showContracts = false;
   allContracts = true;
   street2 = '';
   user_locale = GP_Utility.getLocale();

  }


 }
 public boolean isValidEmail() {
  return emailAddress == emailAddressVerification && GP_Utility.isValidEmail(emailAddress);
 }

 public boolean isAddressValid() {
  boolean addressValid = true;
  if (firstName == null || firstName.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_First_name_is_required);
   ApexPages.addMessage(msg);
   addressValid = false;
  }
  if (lastName == null || lastName.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Last_name_is_required);
   ApexPages.addMessage(msg);
   addressValid = false;
  }

  if (street1 == null || street1.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Street_Required);
   ApexPages.addMessage(msg);
   addressValid = false;
  }

  if (city == null || city.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_City_Required);
   ApexPages.addMessage(msg);
   addressValid = false;
  }

  if (state == null || state.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_StateisRequired);
   ApexPages.addMessage(msg);
   addressValid = false;
  }
  if (phone == null || phone.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Phone_Number_Required);
   ApexPages.addMessage(msg);
   addressValid = false;
  }

  if (emailAddress == null || emailAddress.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_is_required);
   ApexPages.addMessage(msg);
   addressValid = false;
  } else if (!isValidEmail()) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_does_not_match_or_is_invalid);
   ApexPages.addMessage(msg);
   addressValid = false;
  }

  if (!((business != null && business) || (billing != null && billing) || (equipmentLocation != null && equipmentLocation))) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Address_Type_is_required));
   addressValid = false;
  }
  return addressValid;
 }


 public void next() {
  if (isAddressValid()) {
   showAddress = false;
   showContracts = true;
  } else {
   showAddress = true;
   showContracts = false;
  }
 }

 public void back() {
  showAddress = true;
  showContracts = false;
 }
 public string ChangeAddressFormLinkURL {
  get {
   return GP_Utility.getChangeAddressFormLink(GP_Utility.getUsersPortalCountry());
  }
  set {}
 }
 public PageReference changeAddress() {
  if (!isAddressValid()) {
   return null;
  }
  System.debug(' I am in changeAddress..');
  String name = firstName + ' ' + lastName;



  // change for desktop checkbox
  system.debug('nooptiondesktop =' + nooptiondesktop);
  system.debug('activeContractList  =' + activeContractList);


  if (nooptiondesktop == 'YES') {
   allContracts = true;
  } else if (nooptiondesktop == 'NO') {
   allContracts = false;
   if (activeContractList != null && activeContractList.trim().length() != 0) {
    contractsString = activeContractList;
   }
   if (inactiveContractList != null && inactiveContractList.trim().length() != 0) {
    contractsString = contractsString + inactiveContractList;
   }

  }
  system.debug('contractsString =' + contractsString);


  /// end
  String addressType = getAddressType();

  String country = GP_Utility.getUsersPortalCountry();
  String locale = country;
  GP_SiebelServiceRequest service = new GP_SiebelServiceRequest();

  system.debug('nooptiondesktop' + nooptiondesktop);

  if (!GP_Utility.isCustomerPortalUser()) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, system.Label.GP_Preferences_only_saved_for_customer_users));
   return null;
  } else if (allContracts) {
   service.addressChangeByCCANSR(getCCANs(), getActiveAndInactiveContracts()[0].name, name, emailAddress, phone, addressType, street1, street2, city, state, zip, country, locale);
  } else if (contractsString == null || contractsString.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Please_select_at_least_one_contract);
   ApexPages.addMessage(msg);
   return null;
  } else {
   system.debug('updating contractsString ' + contractsString);
   contractList = contractsString.split(',');
   service.addressChangeSR(contractList, name, emailAddress, phone, addressType, street1, street2, city, state, zip, country, locale);
  }

  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, system.Label.GP_Your_Address_change));

  nooptiondesktop = 'YES';


  return ApexPages.currentpage();
 }

//Added by DP
 
 public PageReference changeAddressforMobile() {
  
  showAddress = true;
  showContracts = false;
  changeAddress();
   return ApexPages.currentpage();
  /*
  if (!isAddressValid()) {
   return null;
  }
  System.debug(' I am in changeAddress..');
  String name = firstName + ' ' + lastName;
   

  // change for desktop checkbox
  system.debug('nooptiondesktop =' + nooptiondesktop);
  system.debug('activeContractList  =' + activeContractList);


  if (nooptiondesktop == 'YES') {
      
   allContracts = true;
  } else if (nooptiondesktop == 'NO') {
   allContracts = false;
   
   if (activeContractList != null && activeContractList.trim().length() != 0) {
    contractsString = activeContractList;
   }
   if (inactiveContractList != null && inactiveContractList.trim().length() != 0) {
    contractsString = contractsString + inactiveContractList;
   }

  }
  system.debug('contractsString =' + contractsString);


  /// end
  String addressType = getAddressType();

  String country = GP_Utility.getUsersPortalCountry();
  String locale = country;
  GP_SiebelServiceRequest service = new GP_SiebelServiceRequest();

  system.debug('nooptiondesktop' + nooptiondesktop);

  if (!GP_Utility.isCustomerPortalUser()) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, system.Label.GP_Preferences_only_saved_for_customer_users));
   return null;
  } else if (allContracts) {
   service.addressChangeByCCANSR(getCCANs(), getActiveAndInactiveContracts()[0].name, name, emailAddress, phone, addressType, street1, street2, city, state, zip, country, locale);
  } else if (contractsString == null || contractsString.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Please_select_at_least_one_contract);
   ApexPages.addMessage(msg);
   return null;
  } else {
   system.debug('updating contractsString ' + contractsString);
   contractList = contractsString.split(',');
   service.addressChangeSR(contractList, name, emailAddress, phone, addressType, street1, street2, city, state, zip, country, locale);
  }

  ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, system.Label.GP_Your_Address_change));

  nooptiondesktop = 'YES';


  return ApexPages.currentpage();
  */
 }
 
 public String getAddressType() {
  String addressType = '';

   if (business != null && business) {
   addressType += system.Label.GP_Business;//'BUSINESS ';
  }
  if (billing != null && billing) {
   addressType += system.Label.GP_Billing;// 'BILLING ';
  }
  if (equipmentLocation != null && equipmentLocation) {
   addressType += system.Label.GP_EquipLocation;//'EQUIPMENT';
  }
  return addressType;
 }
}