global class B2CRegistrationHandler implements Auth.RegistrationHandler {

  global boolean canCreateUser(Auth.UserData data) {
    return true;
  }

  global User createUser(Id portalId, Auth.UserData data) {
    if (!canCreateUser(data)) {
      //Returning null or throwing an exception fails the SSO flow
      return null;
    }
    if (data.attributeMap.containsKey('sfdc_networkid')) {

        String sub = data.attributeMap.get('catrecid');      
        String username = data.attributeMap.get('catloginid');      

        //Global Directory informations
        String company = data.attributeMap.get('company'); //company name
        String catafltnorgcode = data.attributeMap.get('catafltnorgcode');     //ccid
        String cattoplevelorgcode = data.attributeMap.get('cattoplevelorgcode');  //top level ccid
        String catafltncode = data.attributeMap.get('catafltncode'); //004 0r 003
        String catafltnclass = data.attributeMap.get('catafltnclass'); //Cust

      List < User > userList = [SELECT id from User where FederationIdentifier =: sub];

      if (userList.size() > 0) {
        return userList[0];
      } else {

        Id contactId;
        contactId = createContact(data);
        Profile p = [SELECT Id FROM profile WHERE name = 'FPD-Global Portal Manager Overage'];
        User u = createUser(data, p);
        u.contactId = contactId;
        return u;
      }
      } else {
      User u = new User();
      Profile p = [SELECT Id FROM profile WHERE name = 'Standard User'];
      u.profileId = p.Id;
      return u;
      }
  }

  private Id createContact(Auth.UserData data) {
  
      system.debug(data + 'data');

      String browserslanguage = data.attributeMap.get('language');
      String email = data.attributeMap.get('email');
      String sub = data.attributeMap.get('catrecid');
      String username = data.attributeMap.get('catloginid');    

      //Global Directory informations
      String company = data.attributeMap.get('company'); //company name
      
      system.debug(browserslanguage + 'browserslanguage');
      system.debug(email + 'email');
      system.debug(sub + 'sub');
      system.debug(username + 'username');
      system.debug(company + 'company');
      

      string ocacompany;
      
     if (company != null && company.contains('oca')){        
        ocacompany = company.substring(company.length()-3);        
        
        system.debug(ocacompany + 'ocacompany');

        }        
        
      String catafltnorgcode = data.attributeMap.get('catafltnorgcode');     //ccid
      String cattoplevelorgcode = data.attributeMap.get('cattoplevelorgcode');  //top level ccid
      String catafltncode = data.attributeMap.get('catafltncode'); //004 0r 003
      String catafltnclass = data.attributeMap.get('catafltnclass'); //Cust


            
    if (Pattern.matches('[a-zA-Z0-9.+_-]+@[a-zA-Z]+.[a-zA-Z]{2,4}', username)) {
      username = username;
    } else {
      username = email;
    }

    String preferredLanguage = data.attributeMap.get('preferredLanguage');
    String countryq = data.attributeMap.get('country');
      String telephoneNumber = data.attributeMap.get('telephoneNumber');
      string mobilenumber;
      string mobilecountrycode;
      String regexmobilenumber;
      if (telephoneNumber != null) {
          Integer result = telephoneNumber.indexOf(')');
          mobilecountrycode = telephoneNumber.substring(0, result + 1);
          mobilenumber = telephoneNumber.substring(result + 1, telephoneNumber.length());
          regexmobilenumber = mobilenumber.replaceAll('\\D', '');
      }
    if (countryq != null) {
      countryq = countryq;
    } else {
      countryq = 'US';
    }

    string preferredlocale;
    if (preferredLanguage != null) {
      if (preferredLanguage.contains('zh')) {
        preferredlocale = 'zh';
      } else if (preferredLanguage.contains('pt')) {
        preferredlocale = 'pt';
      } else if (preferredLanguage == 'id') {
        preferredlocale = 'in';
      } else {
        preferredlocale = preferredLanguage;
      }
        
    }
      
    
      

    if (preferredlocale == null) {
      preferredlocale = browserslanguage;
    }

    string combineportallang = preferredlocale + '_' + countryq;    
    String family_name = data.attributeMap.get('family_name');
    String given_name = data.attributeMap.get('given_name');
   
    //string langSelect = GC_Utility.reMapLocale(combineportallang, true);
    string langSelect = GC_Utility.reMapLocaleNew(combineportallang, true);

    Contact contact = new Contact();
    contact.LastName = family_name;
    contact.FirstName = given_name;
    contact.Email = username;
    contact.GC_MCF_Created_Contact__c = true;
    contact.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
    contact.Role__c = 'Other';
    contact.Contact_Type__c = 'CUSTOMER';
	contact.MobilePhone = regexmobilenumber;
    //Global Directory informations

    /*contact.RR_CCID__c = catafltnorgcode;
    contact.Cat_Affiliation_Class__c = catafltnclass;
    contact.Cat_Affiliation_Code__c = catafltncode;
    contact.Cat_Affiliation_Org_Code__c = catafltnorgcode;
    contact.Cat_Top_Level_Organization_Code__c = cattoplevelorgcode;
    contact.Company_Associated_in_B2C__c = company;*/


    if (ocacompany != null) {
      contact.CommunityUserValidation__c = false;
    } else {
      contact.CommunityUserValidation__c = true;
    }
    contact.PC_Email_Alert_7__c = true;//Added this as part of INC9375528
    contact.GC_MCF_Created_Contact__c = true;
    contact.Portal_Locale__c = combineportallang; //correct 

    // Create Account and set Account Id
    String CurrencyIsoCode;
    Account a;
    String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Prospect_Account_Type' LIMIT 1].Id;
    a = new Account();
    
    if(ocacompany != null){
       a.Name = company;
    } else if (company != null) {
      a.Name = company;
    } else {    
      a.Name =  family_name + given_name;
    }
    
    if (Test.isRunningTest()) {
      a.CurrencyIsoCode = GC_Utility.getCurrencyCode(countryq);
    } else {
      a.CurrencyIsoCode = GC_Utility.getCurrencyCode(countryq);
    }

    a.RecordTypeId = accrecordtypeId;
    a.Billing_Country_OCA__c = countryq;
    a.Account_Country__c = countryq;
    a.My_Account__c = true;
    a.SOURCE__c = countryq + '_Prospect'; 
    insert a;   

    contact.accountId = a.Id;
    insert contact;

    return contact.id;
  }

  /**
   * Create and initialize the User but don't save it yet
   * 
   * @param data - the provided User context from FaceBook
   * @param p - the Profile we are going to assign to this user
   * 
   * @return User that has been initialized but not Saved
   **/
  private User createUser(Auth.UserData data, Profile p) {
      


    String preferredLanguage = data.attributeMap.get('preferredLanguage');
    String email = data.attributeMap.get('email');
    String countryq = data.attributeMap.get('country');

    if (countryq != null) {
      countryq = countryq;
    } else {
      countryq = 'US';
    }

    String sub = data.attributeMap.get('catrecid');
    String provider = data.attributeMap.get('provider');
    String username = data.attributeMap.get('catloginid');

    /*if (Pattern.matches('[a-zA-Z0-9.+_-]+@[a-zA-Z]+.[a-zA-Z]{2,4}', username)) {
      username = username;
    } else {
      username = email;
    }*/
    username = data.attributeMap.get('catrecid')+'@catportal.com';


    String family_name = data.attributeMap.get('family_name');
    String given_name = data.attributeMap.get('given_name');    
    String telephoneNumber = data.attributeMap.get('telephoneNumber');
    String countrycountry = data.attributeMap.get('country');
    String browserslanguage = data.attributeMap.get('language');
    String locale2 = data.attributeMap.get('locale');
    String catrecidcatrecid = data.attributeMap.get('catrecid');
    String catloginidcatloginid = data.attributeMap.get('catloginid');   
    String emailaddress = data.attributeMap.get('emailaddress');
    String emailaddress2 = data.attributeMap.get('email_address');
    string languagelocale = UserInfo.getLanguage();

    string countryfromlocale;
    if (languagelocale.contains('_')) {
      string[] locale = languagelocale.split('_');
      countryfromlocale = locale[1].toUpperCase();
    }

    string preferredlocale;
    if (preferredLanguage != null) {
      if (preferredLanguage.contains('zh')) {
        preferredlocale = 'zh';
      } else if (preferredLanguage.contains('pt')) {
        preferredlocale = 'pt';
      } else if (preferredLanguage == 'id') {
        preferredlocale = 'in';
      }else {
        system.debug('232 == ');
        preferredlocale = preferredLanguage;
      }
    }
    
    if (preferredlocale == null) {
      preferredlocale = browserslanguage;
    }
      
    //Global Directory informations
    String company = data.attributeMap.get('company'); //company name
    string ocacompany;
      if (company != null && company.contains('oca')){        
       ocacompany = company.substring(company.length()-3);       
        
        system.debug(ocacompany + 'ocacompany');

        } 
    String catafltnorgcode = data.attributeMap.get('catafltnorgcode');     //ccid
    String cattoplevelorgcode = data.attributeMap.get('cattoplevelorgcode');  //top level ccid
    String catafltncode = data.attributeMap.get('catafltncode'); //004 0r 003
    String catafltnclass = data.attributeMap.get('catafltnclass'); //Cust

    string combineportallang = preferredlocale + '_' + countryq;
    //string langSelect = GC_Utility.reMapLocale(combineportallang, true);    
    string langSelect = GC_Utility.reMapLocaleNew(combineportallang, true);
    string localeSelect = langSelect;
    if (langSelect == 'in_Id'){
      langSelect = 'in_ID';
      localeSelect = 'in';
    }
    if (langSelect == 'en_Id'){
      localeSelect = 'en_MY';
    }
    string mobilenumber;
    string mobilecountrycode;
    String regexmobilenumber;

    if (telephoneNumber != null) {
      Integer result = telephoneNumber.indexOf(')');
      mobilecountrycode = telephoneNumber.substring(0, result + 1);
      mobilenumber = telephoneNumber.substring(result + 1, telephoneNumber.length());
      regexmobilenumber = mobilenumber.replaceAll('\\D', '');
    }
    
    User u = new User();
    u.username = username;
    u.email = email;
    u.lastName = family_name;
    u.firstName = given_name;
    u.FederationIdentifier = sub;

   //Global Directory informations

    u.CCID__C = catafltnorgcode;
    u.Cat_Affiliation_Class__c = catafltnclass;
    u.Cat_Affiliation_Code__c = catafltncode;
    u.Cat_Affiliation_Org_Code__c = catafltnorgcode;
    u.Cat_Top_Level_Organization_Code__c = cattoplevelorgcode;
    u.Company_Associated_in_B2C__c = company;
    //added by ankita 55204  
  
    //US 10717
    if((ocacompany != null) && (countryq == 'US')){
      u.MCF_Home__c = B2C_Login__mdt.getInstance('USCARDOCA').value__c;
    }
      else if((ocacompany != null) && (countryq == 'AU')){
      u.MCF_Home__c = B2C_Login__mdt.getInstance('AUCARDOCA').value__c;
    }
   else if ((ocacompany != null) && (countryq == 'CA')) {
      u.MCF_Home__c = B2C_Login__mdt.getInstance('CARDOCA').value__c;
    }
     else if((ocacompany != null) && ( countryq == 'GB' || countryq == 'FR'))  {
      u.MCF_Home__c = B2C_Login__mdt.getInstance('NEWOCA').value__c;
    }
      else {
      u.MCF_Home__c = B2C_Login__mdt.getInstance('Home').value__c;
    }

    String alias = given_name + family_name;
    String nickname;
  
   if (username.length() > 40) {
      nickname = username.substring(0, 40);
    }

    //Alias must be 8 characters or 2 less
    if (alias.length() > 8) {
      alias = alias.substring(0, 8);
    }
      


    u.alias = alias;
    u.languagelocalekey = localeSelect;
    u.localesidkey = langSelect;
    u.Portal_Language__c = combineportallang;
    u.Portal_Locale__c = combineportallang; //correct 
    u.Portal_Country__c = countryq;
    u.FPD_Division__c = 'FPD';
    u.FPD_Office__c = 'Support';
    u.Business_Division__c = 'Support';
    u.Country__c = countryq;
    u.DefaultCurrencyIsoCode = GC_Utility.getCurrencyCode(countryq);
    u.emailEncodingKey = 'UTF-8';
    u.timeZoneSidKey = 'GMT';
    u.profileId = p.Id;
    u.MobilePhone = regexmobilenumber;
    u.Mobile_Country_Code__c = mobilecountrycode;
    u.CWS_ID__c = username;
    u.CommunityNickname = nickname;
    u.AlertsEmail1__c = true;
    u.AlertsEmail2__c = true;
    u.AlertsEmail4__c = true;
    u.AlertsEmail5__c = true; //CA_7117.
    u.AlertsEmail7__c = true; //CA_7117. Marketing Cloud should have logic to avoid email if they dont actually have a card

    system.debug('u.MCF_Home__c' + u.MCF_Home__c );

    return u;

  }

  global void updateUser(Id userId, Id portalId, Auth.UserData data) {

    String email = data.attributeMap.get('email');
    String sub = data.attributeMap.get('catrecid');
    String provider = data.attributeMap.get('provider');
    String username = data.attributeMap.get('catloginid');
    String telephoneNumber = data.attributeMap.get('telephoneNumber');
    String emailaddress = data.attributeMap.get('emailaddress');
    String browserslanguage = data.attributeMap.get('language');
    String preferredLanguage = data.attributeMap.get('preferredLanguage');
    String country = data.attributeMap.get('country');
    String family_name = data.attributeMap.get('family_name');
    String given_name = data.attributeMap.get('given_name');

    //Global Directory informations
    String company = data.attributeMap.get('company'); //company name
    String catafltnorgcode = data.attributeMap.get('catafltnorgcode');     //ccid
    String cattoplevelorgcode = data.attributeMap.get('cattoplevelorgcode');  //top level ccid
    String catafltncode = data.attributeMap.get('catafltncode'); //004 0r 003
    String catafltnclass = data.attributeMap.get('catafltnclass'); //Cust
   
    System.debug(JSON.serialize(data));

    User u = [SELECT ID, ccid__C, Cat_Affiliation_Class__c, Cat_Affiliation_Code__c, Cat_Affiliation_Org_Code__c, Cat_Top_Level_Organization_Code__c, Company_Associated_in_B2C__c FROM User Where FederationIdentifier =: sub];
        
    u.CCID__C = catafltnorgcode;
    u.Cat_Affiliation_Class__c = catafltnclass;
    u.Cat_Affiliation_Code__c = catafltncode;
    u.Cat_Affiliation_Org_Code__c = catafltnorgcode;
    u.Cat_Top_Level_Organization_Code__c = cattoplevelorgcode;
    u.Company_Associated_in_B2C__c = company;

    update(u);
  }
}