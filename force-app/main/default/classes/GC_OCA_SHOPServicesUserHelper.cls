/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesUserHelper
Created Date       : August 18, 2025
@description       : Create/Update --> Account, Contact, and User for the SHOP-OCA integration
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   08-18-2025   Karl Houseknecht         Initial Version
2.0   08-19-2025   Vishal Chaware           Modified Version
3.0   10-07-2025   Karl Houseknecht         Added standard billing and shipping address account mapping
3.1   10-08-2025   Karl Houseknecht         Added standard mailing address contact mapping
4.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count, insert/update vs upsert
*********************************************************
*/
public with sharing class GC_OCA_SHOPServicesUserHelper {
    public class CreateSHOPUserResponse{
        public User user;
        public Account account;
        public Contact contact;
    }
    
    public static CreateSHOPUserResponse createSHOPUser(GC_OCA_SHOPServices.CreateOcaRequestBody request){
        CreateSHOPUserResponse response = new CreateSHOPUserResponse();
        String userRecordId = request.customerDetails.catRecId;

        List<User> existingUser = [Select id, contactId, accountid, Username, Email, FirstName, LastName, FederationIdentifier, CCID__c, 
                                    Cat_Affiliation_Org_Code__c, Company_Associated_in_B2C__c, MCF_Home__c, Alias, languagelocalekey, localesidkey, 
                                    Portal_Language__c, Portal_Locale__c, Portal_Country__c,Country__c, DefaultCurrencyIsoCode, MobilePhone, Mobile_Country_Code__c,
                                    profileId, FPD_Division__c, FPD_Office__c, Business_Division__c,emailEncodingKey, timeZoneSidKey, CWS_ID__c, 
                                    CommunityNickname, AlertsEmail1__c, AlertsEmail2__c,AlertsEmail4__c,AlertsEmail5__c,AlertsEmail7__c,Contact.name,Contact.LastName,
                                    Contact.FirstName,Contact.Email,Contact.GC_MCF_Created_Contact__c,Contact.RecordTypeId,Contact.Role__c,Contact.Contact_Type__c,
                                    Contact.MobilePhone,Contact.CommunityUserValidation__c, Contact.Portal_Locale__c, Contact.Mobile_Country_Code__c, 
                                    Contact.PC_Email_Alert_6__c,Contact.Preferred_Language__c, Account.name,Account.CurrencyIsoCode, Account.RecordTypeId, 
                                    Account.Billing_Country_OCA__c, Account.Account_Country__c,Account.My_Account__c, Account.Account_Ship_To_Country__c, 
                                    Account.Account_Ship_To_State_Province__c, Account.Account_Ship_To_Zip_Postal_Code__c, Account.Customer_Classification__c, 
                                    Account.Source__c, Account.Registry_Id__c 
                                    from User where FederationIdentifier =: userRecordId limit 1];
        try{
            User user;
            if(existingUser != null && !existingUser.isEmpty()){
                user = existingUser[0];
            }
            else{
                user = new User();
            }

            Account account = createOrUpdateAccount(request, user);
            Contact contact = createOrUpdateContact(request, user, account);
            user = createOrUpdateUser(request, contact, user);
            
            response.contact = contact;
            response.account = account;
            response.user = user;
        }
        catch(Exception ex){
            throw new GC_Exception(ex.getMessage(), ex); 
        }
        return response;
    }
    
    private static Account createOrUpdateAccount(GC_OCA_SHOPServices.CreateOcaRequestBody request, User user){
        Account account = new Account();
        if(user.AccountId != null){
            account.id = user.AccountId;
        }

        String prospectAccountRecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId();
        String country;
        if(request.customerDetails.country == null || request.customerDetails.country == '') {
            country = 'US';
        } else {
            country = request.customerDetails.country;
        }
        //create account
        account.name = request.billingAddress.companyName;
        account.CurrencyIsoCode = GC_Utility.getCurrencyCode(country);
        if(account.id == null){
            account.RecordTypeId = prospectAccountRecordTypeId;
        }
        account.Billing_Country_OCA__c = request.customerDetails.country;
        account.Account_Country__c = request.customerDetails.country;
        account.My_Account__c = TRUE;
        account.Account_Ship_To_Country__c = request.billingAddress.address.country;

        string streetAddress = request.billingAddress.address.line1;
        if(string.isNotBlank(request.billingAddress.address.line2)){
            streetAddress += '\n';
            streetAddress += request.billingAddress.address.line2;
        }

        account.shippingstreet = streetAddress;
        account.shippingcity = request.billingAddress.address.city;
        account.Shippingstate = request.billingAddress.address.state;
        account.shippingpostalcode = request.billingAddress.address.zipCode;
        account.shippingcountry = request.customerDetails.country;

        account.billingstreet = streetAddress;
        account.billingcity = request.billingAddress.address.city;
        account.billingstate = request.billingAddress.address.state;
        account.billingpostalcode = request.billingAddress.address.zipCode;
        account.billingcountry = request.customerDetails.country;

        account.Account_Ship_To_Address1__c = request.billingAddress.address.line1;
        account.Account_Ship_To_Address2__c = request.billingAddress.address.line2;
        account.Account_Ship_To_City__c = request.billingAddress.address.city;
        account.Account_Ship_To_State_Province__c = request.billingAddress.address.state;
        account.Account_Ship_To_Zip_Postal_Code__c = request.billingAddress.address.zipCode;
        account.dealer_code_del__c = request.orderHeader.dealerCode;
        
        if(account.id == null){
            Database.insert(account, true, AccessLevel.USER_MODE);
        }
        else{
            Database.update(account, true, AccessLevel.USER_MODE);
        }

        return account;
    }
    
    private static Contact createOrUpdateContact(GC_OCA_SHOPServices.CreateOcaRequestBody request, User user, Account account){
        Contact contact = new Contact();
        if(user.ContactId != null){
            contact.id = user.ContactId;
        }

        String standardContactRecordTypeId = SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Standard_Contact_Record_Type').getRecordTypeId();
        //create contact
        contact.LastName = request.customerDetails.lastName;
		contact.FirstName = request.customerDetails.firstName;
		contact.Email = request.customerDetails.email;
		contact.GC_MCF_Created_Contact__c =  TRUE;
		contact.RecordTypeId = standardContactRecordTypeId;
		contact.Role__c = 'Other';
		contact.Contact_Type__c = 'CUSTOMER';
		contact.MobilePhone = request.billingAddress.address.phone;
		contact.CommunityUserValidation__c = (request.billingAddress.companyName == null) ? true : false;
        String language = request.customerDetails.language;
        String country = request.customerDetails.country ;
        String LanguageAndCountry = (language != null && country != null) ? language.toLowerCase() + '_' + country.toUpperCase() : '';
		contact.Portal_Locale__c = LanguageAndCountry;
		contact.AccountId = account.Id;
		contact.Mobile_Country_Code__c = null;
		contact.PC_Email_Alert_6__c = TRUE;
		contact.Preferred_Language__c = LanguageAndCountry;

        string streetAddress = request.billingAddress.address.line1;
        if(string.isNotBlank(request.billingAddress.address.line2)){
            streetAddress += '\n';
            streetAddress += request.billingAddress.address.line2;
        }

        contact.mailingstreet = streetAddress;
        contact.mailingcity = request.billingAddress.address.city;
        contact.mailingstate = request.billingAddress.address.state;
        contact.mailingpostalcode = request.billingAddress.address.zipCode;
        contact.mailingcountry = request.customerDetails.country;

        if(contact.id == null){
            Database.insert(contact, true, AccessLevel.USER_MODE);
        }
        else{
            Database.update(contact, true, AccessLevel.USER_MODE);
        }
       
        return contact;
    }
    
    private static User createOrUpdateUser(GC_OCA_SHOPServices.CreateOcaRequestBody request, Contact contact, User existingUser){
		User user = new User();
        if(existingUser != null){
            user.id = existingUser.id;
        }

        setUserMapping(request, user, contact);
        if (user.id != null) {
            Database.update(user, true, AccessLevel.USER_MODE);
        } else {
            Database.insert(user, true, AccessLevel.USER_MODE);
        }

        return user;
    }
    
    private static void setUserMapping(GC_OCA_SHOPServices.CreateOcaRequestBody request, User user, Contact contact) {
        String profileId = [SELECT Id FROM profile WHERE name = 'FPD-Global Portal Manager Overage' limit 1].id;
        String country = request.customerDetails.country;
        String preferredlocale = request.customerDetails.language;
		String given_name = request.customerDetails.firstName;
		String family_name = request.customerDetails.lastName;
        String username = request.customerDetails.cwsId;
        String alias;
        string preferredLanguage;
    	//create user
        if(user.id == null) {
            if(Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', username)) {
                user.Username = username;
                user.Email = request.customerDetails.email;
            } else {
                if(test.isRunningTest()){
                    user.username = username +  GC_OCA_SHOPServicesTestData.createRandomOrgDomainName();
                }
                else{
                    user.username = username + '@portal.catfinancial.com';
                }
                
                user.Email = request.customerDetails.email;
            }
            user.FederationIdentifier = request.customerDetails.catRecId;
            user.profileId = profileId;
            user.CWS_ID__c = request.customerDetails.cwsId; 
             user.ContactId =  contact.id;
        }

        user.FirstName = request.customerDetails.firstName;
        user.LastName = request.customerDetails.lastName;
        user.CCID__c = request.customerDetails.ccId;
        user.Cat_Affiliation_Org_Code__c = request.customerDetails.ccId;
        user.Company_Associated_in_B2C__c = request.billingAddress.companyName;
        setMCFHome(user,request.billingAddress.companyName, country);
        if(given_name != null && family_name  != null) {
        	alias = given_name + family_name;
            alias = (alias.length() > 8) ? alias.substring(0, 8): alias;
            user.Alias = alias;
		}
        string langSelect = GC_Utility.reMapLocaleNew(preferredlocale + '_' + country, true);
        string localeSelect = langSelect;
        if (langSelect == 'in_Id'){
            langSelect = 'in_ID';
            localeSelect = 'in';
        }
        if(langSelect == 'en_Id'){
            localeSelect = 'en_MY';
        }
        user.languagelocalekey = localeSelect;
        preferredLanguage = preferredlocale != null ? preferredlocale.toLowerCase() : preferredLanguage;
        if (preferredLanguage != null) {
            if (preferredLanguage.contains('zh')) {
                preferredlocale = 'zh';
            } else if (preferredLanguage.contains('pt')) {
                preferredlocale = 'pt';
            } else if (preferredLanguage == 'id') {
                preferredlocale = 'in';
            } else {
                system.debug('232 == ');
                preferredlocale = preferredLanguage;
            }
        }
        user.localesidkey = GC_Utility.reMapLocaleNew(preferredlocale + '_' + country, true);
        user.Portal_Language__c = preferredlocale + '_' + country;
        user.Portal_Locale__c = preferredlocale + '_' + country;
        user.Portal_Country__c = (country != null) ? country.toUpperCase() :  country ;
        user.Country__c = (country != null) ? country.toUpperCase() :  country;
        user.DefaultCurrencyIsoCode = (country != null) ? GC_Utility.getCurrencyCode(country) : null;
        
        PhoneParts parts = parsePhone(request.billingAddress.address.phone);
        
        if(string.isNotBlank(parts.countryCode)){
            //must be in the format: "US (+1)"
            if(user.Country__c != null){
                user.mobile_country_code__c = user.Country__c.toUpperCase() + ' (+' + parts.countryCode + ')';
            }
        }

        if(string.isNotBlank(parts.numberWithoutCountryCode)){
            user.MobilePhone = parts.numberWithoutCountryCode;
        }
        
        user.FPD_Division__c = 'FPD';
        user.FPD_Office__c = 'Support';
        user.Business_Division__c = 'Support';
        user.emailEncodingKey = 'UTF-8';
        user.timeZoneSidKey = 'GMT';
        user.CommunityNickname = (username != null && username.length() > 40) ? username.substring(0, 40) : username;  
        user.AlertsEmail1__c = TRUE;
        user.AlertsEmail2__c = TRUE;
        user.AlertsEmail4__c = TRUE;
        user.AlertsEmail5__c = TRUE;
        user.AlertsEmail7__c = TRUE;
    }
    
	private static void setMCFHome(User u, string ocacompany, String countryq) {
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
    }

    private class PhoneParts {
        public String countryCode = '';
        public String areaCode = '';
    	public String subscriberNumber = '';
        public String numberWithoutCountryCode = '';
    }

    private static PhoneParts parsePhone(string phoneNumber) {
        PhoneParts result = new PhoneParts();
        
        if(string.isNotBlank(phoneNumber)){ 
            //removes all but the +, (), and numeric characters
            String clean = phoneNumber.replaceAll('[^0-9()+]', '');
            
            //validate that the cleaned phone is in the format: +###(###)####### 
            //any number of numeric characters in any position is okay
            Pattern valid = Pattern.compile('^\\+\\d+\\(\\d+\\)\\d+');
            Matcher validPhoneNumber = valid.matcher(clean);
            
            if(validPhoneNumber.matches()){
                Pattern p = Pattern.compile('^\\+(\\d{1,3})\\s*\\(?(\\d{1,4})\\)?\\s*(\\d+)$');
                Matcher m = p.matcher(clean);
                
                if (m.matches()) {
                    if(m.group(1) != null){
                        result.countryCode = m.group(1);
                    }
                    
                    if(m.group(2) != null){
                        result.areaCode = m.group(2);
                        result.numberWithoutCountryCode = result.areaCode;
                    }

                    if(m.group(3) != null){
                        result.subscriberNumber = m.group(3);
                        result.numberWithoutCountryCode += result.subscriberNumber;
                    }

                } else {
                    //put the cleaned number with parentheses and + removed in the numberWithoutCountryCode portion
                    result.numberWithoutCountryCode = clean.replaceAll('[+()]','');
                }
            }
            else{
                //The phone number isn't in a valid format for parsing, 
                //so put the cleaned number with parentheses and + removed in the numberWithoutCountryCode portion
                //note: it may still contain a country code
                result.numberWithoutCountryCode = clean.replaceAll('[+()]','');
            }            
        }

        return result;
    }
    
    
}