/*<!--
- @author  CAT FI
- @date    6 JUNE 2023
- @group 
-
- @description
- This class is a publisher (server) for 
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 1 NOV 2023     CAT FI  (Santhosh Saravanan)         Initial Creation
-->*/
    

@RestResource(urlMapping='/accounts/enrollment')
global with sharing class API_CVR_AccountsEnrollment {
    @HttpPost
    global static void doPost() {
        RestRequest req = RestContext.request;
        // This is where you might parse the request body, if necessary
        // String requestBody = req.requestBody.toString();
        // Example logic for determining the status code to return
        // This is just dummy logic; you'll replace this with your own
        
        
        Id loyaltyRecType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        Profile p = [SELECT Id FROM profile WHERE name = 'FPD-Global Portal Manager Overage' WITH USER_MODE];
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
        
        RequestWrapper reqw = (RequestWrapper)JSON.deserialize(RestContext.request.requestBody.toString(), RequestWrapper.class);
        String countryCode = reqw.customerAddresses[0].countryCode;
        String customerOrganizationIdentifier = String.escapeSingleQuotes(reqw.customerOrganizationDetails.customerOrganizationIdentifier);
        String customerOrganizationBusinessName = reqw.customerOrganizationDetails.customerOrganizationBusinessName;
        String accountCurrency = reqw.customerOrganizationDetails.accountCurrency;
        String accountType = reqw.customerOrganizationDetails.accountType;
        String originationName = reqw.originationDetails != null && reqw.originationDetails.originationApplicationName != null ? reqw.originationDetails.originationApplicationName : '';
        String dealerCode = reqw.customerOrganizationDetails.dealerCode;
        
        Boolean isRewardsContact = reqw.userDetails.isRewardsContact;
        String catRecId = reqw.userDetails.catrecid;
        String language = reqw.userDetails.language;
        String userFirstName = reqw.userDetails.userFirstName;
        String userLastName = reqw.userDetails.userLastName;
        String userEmail = reqw.userDetails.userEmail;
        String phoneNumber = reqw.userDetails.phoneNumber;
        String userName = reqw.userDetails.userName;
        
        
        String address1 = reqw.customerAddresses[0].address1;
        String address2 = reqw.customerAddresses[0].address2;
        String cityName = reqw.customerAddresses[0].cityName;
        String stateOrProvinceCode = reqw.customerAddresses[0].stateOrProvinceCode;
        String postalCode = reqw.customerAddresses[0].postalCode;
        
        String userCreation;
        Boolean CVR_Exists;
        
        API_Error_Handling.ErrorWrapper errw = new API_Error_Handling.ErrorWrapper();
        List<API_Error_Handling.ErrDetail> errdl = new List<API_Error_Handling.ErrDetail>();
        API_Error_Handling.ErrDetail errd = new API_Error_Handling.ErrDetail();
        errd.subCode = null;
        errd.field = null;
        errd.message = null;
        errdl.add(errd);
        errw.details= errdl;
        
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        
        String dealerName ='';
        dealerCode = dealerCode != null ? dealerCode.trim() : null;
        
        Boolean isValid = true;
        if(String.isBlank(customerOrganizationBusinessName) || String.isBlank(customerOrganizationIdentifier) || String.isBlank(accountType) || String.isBlank(userEmail) || String.isBlank(userName) || String.isBlank(userFirstName) || String.isBlank(userLastName) || String.isBlank(catrecid) || String.isBlank(String.valueOf(isRewardsContact)) || String.isBlank(countryCode)){
            errw.code = 400.009;
            errw.description = 'Missing Mandatory fields.';
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
            isValid = false;
        }
        if(isValid && dealerCode != null && !String.isBlank(dealerCode) && !String.isEmpty(dealerCode)){
            List<Account> acclst = [SELECT id, Name, Dealer_Code_del__c, Dealer_Name__c FROM Account 
                                    WHERE Dealer_Code_del__c =:dealerCode AND BillingStreet <> null 
                                    AND RecordType.DeveloperName = 'Unison_Dealer_Account_Type' WITH USER_MODE
                                    Order by CreatedDate Desc LIMIT 1 ];
            if(!acclst.isEmpty()){
                dealerName = acclst[0].Name;
            }else{
               List<Dealer_Location__c> dllst= [SELECT id, Dealer_Name__c from Dealer_Location__c WHERE Store_Type__c IN ('PRIMARY', 'SUB DEALER', 'SUBDEALER') AND Name =:dealerCode WITH USER_MODE LIMIT 1 ];
                if(!dllst.isEmpty()){
                    dealerName = dllst[0].Dealer_Name__c;
                } 
            }
            if(dealerName == null || String.isBlank(dealerName) || String.isEmpty(dealerName)){
                isValid = false; 
                handleError(errw, res, 400.005, 'Invalid Dealer Code.',  400);
                
            }
        } 
        if(isValid){
            String countryCodeKey = '%'+countryCode+'%';
            List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
            countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt WHERE Country_Name__c LIKE: countryCodeKey WITH USER_MODE];
            if(!countrydata.isEmpty()){
                TA_Country__c country = new TA_Country__c();
                country = [SELECT id, Name, Country_Code__c, GP_Currency_Code__c, GC_RR_Enable_PCC_Enrollment_API__c, GP_Available_Language_Codes__c FROM TA_Country__c WHERE Country_Code__c =: countrydata[0].Label WITH USER_MODE];
                //country = [SELECT id, Name, Country_Code__c, GP_Currency_Code__c, GC_RR_Enable_PCC_Enrollment_API__c FROM TA_Country__c WHERE Country_Code__c =: countryCode];
                
                Account loyaltyAccount = new Account();
                if(dealerCode != null && !String.isBlank(dealerCode) && !String.isEmpty(dealerCode) &&  dealerName != null && !String.isBlank(dealerName) && !String.isEmpty(dealerName)){
                    loyaltyAccount.Dealer_Code_del__c = dealerCode;
                    loyaltyAccount.Dealer_Name__c = dealerName;
                }
                Contact contact = new Contact();
                User u = new User();
                
            
                if(country.GC_RR_Enable_PCC_Enrollment_API__c != true){
                    errw.code = 400.001;
                    errw.description = 'Invalid Country Code. The country code is not supported for PCC enrolment.';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                }
                else if(!isRewardsContact){
                    errw.code = 400.103;
                    errw.description = 'For Enrolling in CVR the value of isRewardsContact should be set to true.';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                }
                else{
                    if(language == null || language == ''){
                        language = countrydata[0].Default_language__c;//EN,ES,FR
                    }
                    
                    String preferredlocale;
                    String countryq;
                    String preferredLanguage;
                    
                    String localeRegex = '[a-z]{2}_[A-Z]{2}$';
                    Pattern localePattern = Pattern.compile(localeRegex);
                    Matcher localeMatcher = localePattern.matcher(language);
                    
                    preferredlocale = language.left(2);
                    countryq = countrydata[0].Label;//Update to use address country
                    string combineportallang = preferredlocale + '_' + countryq;  //ES_CA
                    
                    //If combineportallang(ES_CA) IN country.GP_Available_Language_Codes__c
                        //	Bad Value -> Take default from custom metadata
                        //	combineportallang = en_ca (Default from metadata)
                    if(!country.GP_Available_Language_Codes__c.contains(combineportallang)){
                        combineportallang = countrydata[0].Default_language__c;
                    }
                    string langSelect = GC_Utility.reMapLocale(combineportallang, true);
                    Matcher localeMatcherStr = localePattern.matcher(langSelect);
                    if(!Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', userEmail)){
                        errw.code = 400.004;
                        errw.description = 'Invalid User Email';
                        res.statusCode = 400;
                        res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                    }

                    else{
                        String mobileNumber = '';
                        String mobileCountryCode = '';
                        Integer charLength = 0;
                        
                        if(phoneNumber != null){ 

                            // First thing, check if the phone number has a prefix -> (+###)
                            Boolean plusNotationOnPhoneNumber = phoneNumber.contains('+');
                            String countryCodePrefixPARAM;
                            String countryCodePARAM = country.Country_Code__c;
                            String mobileCountryCodeReturned;
                            
                            // If the phone number has a prefix we are going to take it and send it to our method
                            if(plusNotationOnPhoneNumber){
                                countryCodePrefixPARAM = phoneNumber.substringBefore(' ');
                                mobileCountryCodeReturned = getSFMobileCountryCodePickListValue(countryCodePrefixPARAM, countryCodePARAM);

                            // If the phone number doesn't have a prefix we are going to send an empty string
                            }else{
                                countryCodePrefixPARAM = '';
                                mobileCountryCodeReturned = getSFMobileCountryCodePickListValue(countryCodePrefixPARAM, countryCodePARAM);
                            }
                            // After calling our method we need to get rid of all the  special characters on the phone number
                            if(plusNotationOnPhoneNumber){
                                phoneNumber = phoneNumber.substringAfter(' ').replaceAll('\\D+', '');
                            }
                            else{
                                phoneNumber = phoneNumber.replaceAll('\\D+', '');
                            }

                            // Finally, after getting our response we need to check if we got an actual mobile country code or an empty string
                            if(!String.isBlank(mobileCountryCodeReturned)){
                                // If we got an actual country code there are no errors
                                mobileCountryCode = mobileCountryCodeReturned;
                            }
                            else{
                                // If we get an empty string it means that it's an invalid case and both, the Mobile country code and the phone, will be empty
                                mobileCountryCode = '';
                                phoneNumber = '';
                            }
                        }
                        
                        if(preferredlocale == 'es'){
                            preferredLanguage = 'Spanish';
                        }
                        else if(preferredlocale == 'fr'){
                            if(country.Country_Code__c == 'CA'){
                                preferredLanguage = 'Français (Canadien)';
                            }else{
                                preferredLanguage = 'French';
                            }
                        }
                        else{
                            preferredLanguage = 'English';
                        }
                        
                        List<Account> loyaltyAcc = new List<Account>();
                        loyaltyAcc = [SELECT Id, AccountNumber, RR_CCID__C, CurrencyIsoCode, RR_Loyalty_Account_Status__c FROM Account WHERE RR_CCID__C =: customerOrganizationIdentifier AND RecordType.DeveloperName= 'Loyalty_Account_Type' WITH USER_MODE LIMIT 1];
                        if(loyaltyAcc.isEmpty()){
                            CVR_Exists = false;
                            
                            if((accountCurrency != null && accountCurrency != '') && accountCurrency != country.GP_Currency_Code__c) {
                                errw.code = 400.003;
                                errw.description = 'Invalid account currency for the user\'s country.';
                                
                                res.statusCode = 400;
                                res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                            } 
                            else{
                                if( accountCurrency == null || accountCurrency ==''){// DM US 50516
                                    accountCurrency = country.GP_Currency_Code__c;
                                }
                                List<String> extList = new List<String>();
                                List<String> accNumber = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(1,1,extList);
                                //insert contact;
                                
                                List<User> userList = [SELECT Id, Username, Email, firstname, lastname, ContactId, Contact.role__c, isActive, portal_country__c, createddate, LastModifiedDate, FederationIdentifier, Cat_Affiliation_Org_Code__c, lastlogindate, profile.Name FROM User WHERE profile.Name = 'FPD-Global Portal Manager Overage' AND FederationIdentifier =: catRecId WITH USER_MODE];
                                if(userList.isEmpty()){
                                    //Create CVR account
                                    //Account loyaltyAccount = new Account();
                                    loyaltyAccount.RecordTypeId = loyaltyRecType;
                                    loyaltyAccount.Name = customerOrganizationBusinessName;
                                    loyaltyAccount.SOURCE__c = country.Country_Code__c + '_LTY';
                                    loyaltyAccount.Account_Country__c = country.Country_Code__c;
                                    loyaltyAccount.RR_Loyalty_Account_Status__c = 'Active';
                                    loyaltyAccount.AccountNumber = accNumber[0];
                                    loyaltyAccount.RR_Loyalty_Account_Number__c = accNumber[0];
                                    loyaltyAccount.ACCOUNT_EXT_ID__c = accNumber[0] + '_' + country.Country_Code__c + '_LTY';
                                    loyaltyAccount.RR_CCID__c = customerOrganizationIdentifier;
                                    loyaltyAccount.RR_Loyalty_External_ID__c = country.Country_Code__c + '_LTY_' + customerOrganizationIdentifier;
                                    loyaltyAccount.Account_Ship_To_Address1__c = address1;
                                    loyaltyAccount.Account_Ship_To_Address2__c = address2;
                                    loyaltyAccount.Account_Ship_To_City__c = cityName;
                                    loyaltyAccount.Account_Ship_To_State_Province__c = stateOrProvinceCode;
                                    loyaltyAccount.Account_Ship_To_Zip_Postal_Code__c = postalCode;
                                    loyaltyAccount.Account_Ship_To_Country__c = country.Country_Code__c;
                                    loyaltyAccount.CurrencyIsoCode = accountCurrency;
                                    loyaltyAccount.Effective_Start_Date__c = Date.valueOf(System.now().format('yyyy-MM-dd','America/Chicago')); // US-84989
                                    loyaltyAccount.My_Account__c = true;
                                    
                                    try{
                                        ssv.doInsert(loyaltyAccount);
                                    }catch(Exception e){
                                        handleError(errw,res,400.401, e.getMessage(),400);
                                    }
                                    
                                    //Create contact
                                    contact.FirstName = userFirstName;
                                    contact.LastName = userLastName;
                                    contact.Email = userEmail;
                                    contact.Contact_Type__c = isRewardsContact ? 'Other' : 'Customer';
                                    contact.Role__c = isRewardsContact ? 'Rewards' : 'Other';
                                    contact.Mobile_Country_Code__c = mobileCountryCode;
                                    contact.MobilePhone = phoneNumber;
                                    contact.PC_Email_Alert_6__c = true;
                                    contact.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
                                    contact.GC_MCF_Created_Contact__c = true;
                                    contact.AccountId = loyaltyAccount.Id;
                                    contact.Preferred_Language__c = preferredLanguage;
                                    try{
                                        ssv.doInsert(contact);
                                    }catch(Exception e){
                                        handleError(errw,res,400.401, e.getMessage(),400);
                                    }

                                    // Update Loyalty Account
                                    Account ltyAccToUpdate = new Account(
                                        Id = loyaltyAccount.Id,
                                        RR_Loyalty_Origination__c = originationName
                                    );

                                    try{
                                        ssv.doUpdate(ltyAccToUpdate);
                                    }catch(Exception e){
                                        handleError(errw,res,400.401, e.getMessage(),400);
                                    }
                            
                                    //Create user
                                /* if (Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', username)) {
                                        username = username;
                                    } else {
                                        username = userEmail;
                                    }*/
                                    
                                    String CWS = username;
                                    if (Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', username)) {
                                        username = username;
                                        userEmail = userEmail;
                                    } else {
                                        username += '@portal.catfinancial.com';
                                        userEmail = userEmail;
                                    }
                                    
                                    String alias = userFirstName + userLastName;
                                    //Alias must be 8 characters or 2 less
                                    if (alias.length() > 8) {
                                        alias = alias.substring(0, 8);
                                    } 
                                    
                                    String nickname;
                                    if (username.length() > 40) {
                                        nickname = username.substring(0, 40);
                                    }
                                    
                                    u.CCID__C = loyaltyAccount.RR_CCID__C;
                                    u.Cat_Top_Level_Organization_Code__c = loyaltyAccount.RR_CCID__C;
                                    u.Company_Associated_in_B2C__c = customerOrganizationBusinessName;
                                    u.Cat_Affiliation_Org_Code__c = loyaltyAccount.RR_CCID__C;
                                    
                                    u.username = username;
                                    u.CommunityNickname = nickname;
                                    u.alias = alias;
                                    u.firstName = userFirstName;
                                    u.lastName = userLastName;
                                    u.localesidkey = langSelect;
                                    u.languagelocalekey = langSelect;
                                    u.DefaultCurrencyIsoCode = accountCurrency;
                                    u.CurrencyIsoCode = 'USD';
                                    u.timeZoneSidKey = 'GMT';
                                    u.FederationIdentifier = catRecId;
                                    u.ContactId = contact.Id;
                                    u.Email = userEmail;
                                    u.emailEncodingKey = 'UTF-8'; //ISO-8859-1
                                    u.IsActive = true;
                                    u.Portal_Country__c = country.Country_Code__c;
                                    u.Portal_Language__c = combineportallang;
                                    u.Portal_Locale__c = combineportallang;
                                    u.profileId = p.Id;
                                    u.AlertsEmail6__c = true;
                                    u.FPD_Division__c = 'FPD';
                                    u.FPD_Office__c = 'Support';
                                    u.Business_Division__c = 'Support';
                                    u.MCF_Home__c = 'Home';
                                    u.CWS_ID__c = CWS;
                                    u.AlertsEmail1__c = true;
                                    u.AlertsEmail2__c = true;
                                    u.AlertsEmail4__c = true;
                                    u.AlertsEmail5__c = true; 
                                    u.AlertsEmail7__c = true;
                                    
                                    u.MobilePhone = phoneNumber;
                                    u.Mobile_Country_Code__c = mobileCountryCode;
                                    try{
                                        ssv.doInsert(u);
                                    }catch(Exception e){
                                        handleError(errw,res,400.401, e.getMessage(),400);
                                    }
                                }
                                else{
                                    List<AccountShare> accShareList = [SELECT Id, AccountId FROM AccountShare WHERE UserOrGroupId =: userList[0].Id AND Account.RecordType.DeveloperName = 'Loyalty_Account_Type'  WITH USER_MODE];//Potential enhancement add  AND Account.RR_CCID__C !=: customerOrganizationIdentifier
                                    if(!accShareList.isEmpty()){ 
                                        handleError(errw,res,400.203, 'There is already an existing CVR account linked to this user.',400);
                                    }
                                    else{ 
                                        if(userList[0].isActive && userList[0].portal_country__c != country.Country_Code__c){
                                            handleError(errw,res,400.201, 'User with CatRecID already exists in our system for a different country.',400);
                                        } 
                                        else if(userList[0].isActive && userList[0].Cat_Affiliation_Org_Code__c != null && userList[0].Cat_Affiliation_Org_Code__c != customerOrganizationIdentifier){
                                                
                                                    errw.code = 400.202;
                                                    errw.description = 'User with the CatRecID already exists with a different CCID.';
                                                    res.statusCode = 400;
                                                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                                                
                                            }
                                        else{
                                            //Create CVR account
                                            //Account loyaltyAccount = new Account();
                                            loyaltyAccount.RecordTypeId = loyaltyRecType;
                                            loyaltyAccount.Name = customerOrganizationBusinessName;
                                            loyaltyAccount.SOURCE__c = country.Country_Code__c + '_LTY';
                                            loyaltyAccount.Account_Country__c = country.Country_Code__c;
                                            loyaltyAccount.RR_Loyalty_Account_Status__c = 'Active';
                                            loyaltyAccount.AccountNumber = accNumber[0];
                                            loyaltyAccount.RR_Loyalty_Account_Number__c = accNumber[0];
                                            loyaltyAccount.ACCOUNT_EXT_ID__c = accNumber[0] + '_' + country.Country_Code__c + '_LTY';
                                            loyaltyAccount.RR_CCID__c = customerOrganizationIdentifier;
                                            loyaltyAccount.RR_Loyalty_External_ID__c = country.Country_Code__c + '_LTY_' + customerOrganizationIdentifier;
                                            loyaltyAccount.Account_Ship_To_Address1__c = address1;
                                            loyaltyAccount.Account_Ship_To_Address2__c = address2;
                                            loyaltyAccount.Account_Ship_To_City__c = cityName;
                                            loyaltyAccount.Account_Ship_To_State_Province__c = stateOrProvinceCode;
                                            loyaltyAccount.Account_Ship_To_Zip_Postal_Code__c = postalCode;
                                            loyaltyAccount.Account_Ship_To_Country__c = country.Country_Code__c;
                                            loyaltyAccount.CurrencyIsoCode = accountCurrency;
                                            loyaltyAccount.Effective_Start_Date__c = Date.valueOf(System.now().format('yyyy-MM-dd','America/Chicago')); // US-84989
                                            loyaltyAccount.My_Account__c = true;
                                            
                                            try{
                                                ssv.doInsert(loyaltyAccount);
                                            }catch(Exception e){
                                                handleError(errw,res,400.401, e.getMessage(), 400);
                                            }
                                            //insert loyaltyAccount;
                                            
                                            //Create contact
                                            contact.FirstName = userFirstName;
                                            contact.LastName = userLastName;
                                            contact.Email = userEmail;
                                            contact.Contact_Type__c = isRewardsContact ? 'Other' : 'Customer';
                                            contact.Role__c = isRewardsContact ? 'Rewards' : 'Other';
                                            contact.Mobile_Country_Code__c = mobileCountryCode;
                                            contact.MobilePhone = phoneNumber;
                                            contact.PC_Email_Alert_6__c = true;
                                            contact.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
                                            contact.GC_MCF_Created_Contact__c = false;
                                            contact.AccountId = loyaltyAccount.Id;
                                            contact.Preferred_Language__c = preferredLanguage;
                                            
                                            try{
                                                ssv.doInsert(contact);
                                            }catch(Exception e){
                                                handleError(errw,res,400.401, e.getMessage(), 400);
                                            }

                                            // Update Loyalty Account
                                            Account ltyAccToUpdate = new Account(
                                                Id = loyaltyAccount.Id,
                                                RR_Loyalty_Origination__c = originationName
                                            );

                                            try{
                                                ssv.doUpdate(ltyAccToUpdate);
                                            }catch(Exception e){
                                                handleError(errw,res,400.401, e.getMessage(), 400);
                                            }
                                    
                                            //Share loyalty account with original contact
                                            List<Contact> existingContactList = [SELECT Id, Email, Account.RecordType.DeveloperName, AccountId, Account.Name FROM Contact WHERE Id =: userList[0].ContactId
                                                                                AND Inactive__c = false
                                                                                WITH SECURITY_ENFORCED
                                                                                ORDER BY Account.RecordType.DeveloperName DESC
                                                                                LIMIT 1];
                                            if(!existingContactList.isEmpty()){
                                                AccountContactRelation accContactRel = new AccountContactRelation();
                                                accContactRel.AccountId = loyaltyAccount.Id;
                                                accContactRel.ContactId = existingContactList[0].Id;
                                                //accContactRel.Roles = 'Rewards';
                                                accContactRel.IsActive = true;
                                                
                                                try{
                                                    ssv.doInsert(accContactRel);
                                                }catch(Exception e){
                                                    handleError(errw,res,400.401, e.getMessage(), 400);
                                                }
                                            }
                                        }
                                    }                           
                                }
                            }
                        }
                        else{
                            if(loyaltyAcc[0].RR_Loyalty_Account_Status__c == 'Inactive'){
                                handleError(errw,res,400.102, 'This account is not eligible for Cat Vantage Rewards.', 400); 
                            }
                            else{
                                if(isRewardsContact){
                                List<Contact> contactList = [SELECT Id, Email, Account.RecordType.DeveloperName, AccountId, Account.Name FROM Contact WHERE (
                                    (AccountId = :loyaltyAcc[0].Id)
                                    OR
                                    (
                                        Account.RR_Loyalty_Account_ID__c = :loyaltyAcc[0].Id
                                        AND
                                        Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                                    )
                                )
                                                AND Contact_Type__c = 'Other'
                                                AND Role__c = 'Rewards'
                                                AND Email <> null
                                                AND Inactive__c = false
                                                WITH SECURITY_ENFORCED
                                                ORDER BY Account.RecordType.DeveloperName DESC
                                                LIMIT 1];
                            
                                if(contactList.isEmpty()){
                                    CVR_Exists = true;
                                    if((accountCurrency != null && accountCurrency != '') && accountCurrency != country.GP_Currency_Code__c) {
                                        //if(accountCurrency != country.GP_Currency_Code__c){
                                            handleError(errw,res,400.003, 'Invalid account currency for the user\'s country.', 400);                                                                                                    
                                        //} 
                                    }
                                    else{
                                        accountCurrency = country.GP_Currency_Code__c;
                                
                                    List<User> userList = [SELECT Id, Username, Email, firstname, lastname, contactid, Contact.role__c, isActive, portal_country__c, createddate, LastModifiedDate, FederationIdentifier, Cat_Affiliation_Org_Code__c, lastlogindate, profile.Name FROM User WHERE profile.Name = 'FPD-Global Portal Manager Overage' AND FederationIdentifier =: catRecId WITH USER_MODE];
                                        if(userList.isEmpty()){
                                            //create user
                                            userCreation = 'Create';
                                        }
                                        else{
                                            if(userList[0].isActive && userList[0].portal_country__c != country.Country_Code__c){
                                                handleError(errw,res,400.201, 'User with CatRecID already exists in our system for a different country.', 400);                                                                                                    
                                            }
                                            else if(userList[0].isActive && userList[0].Cat_Affiliation_Org_Code__c != null && userList[0].Cat_Affiliation_Org_Code__c != customerOrganizationIdentifier){
                                                handleError(errw,res,400.202, 'User with the CatRecID already exists with a different CCID.', 400); 
                                            }
                                            else if(userList[0].isActive && userList[0].portal_country__c == country.Country_Code__c){
                                                userCreation = 'Existing';
                                            }
                                            else if(!userList[0].isActive){
                                                userCreation = 'Activate';
                                            }
                                        }
                                        
                                        if(userCreation == 'Activate' || userCreation == 'Create'){
                                            //Create contact
                                            contact.FirstName = userFirstName;
                                            contact.LastName = userLastName;
                                            contact.Email = userEmail;
                                            contact.Contact_Type__c = isRewardsContact ? 'Other' : 'Customer';
                                            contact.Role__c = isRewardsContact ? 'Rewards' : 'Other';
                                            contact.Mobile_Country_Code__c = mobileCountryCode;
                                            contact.MobilePhone = phoneNumber;
                                            contact.PC_Email_Alert_6__c = true;
                                            contact.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
                                            if(userCreation == 'Create'){
                                                contact.GC_MCF_Created_Contact__c = true;
                                            }
                                            contact.AccountId = loyaltyAcc[0].Id;
                                            contact.Preferred_Language__c = preferredLanguage;
                                        
                                            try{
                                                ssv.doInsert(contact);
                                            }catch(Exception e){
                                                handleError(errw,res,400.401, e.getMessage(), 400); 
                                            }
                                            //insert contact;

                                            if(userCreation == 'Create'){
                                                //Create user
                                                String CWS = username;
                                                if (Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', username)) {
                                                    username = username;
                                                    userEmail = userEmail;
                                                } else {
                                                    username += '@portal.catfinancial.com';
                                                    userEmail = userEmail;
                                                }
                                                
                                                String alias = userFirstName + userLastName;
                                                //Alias must be 8 characters or 2 less
                                                if (alias.length() > 8) {
                                                    alias = alias.substring(0, 8);
                                                }   
                                                
                                                String nickname;
                                                if (username.length() > 40) {
                                                    nickname = username.substring(0, 40);
                                                }
                                                
                                                u.CCID__C = loyaltyAcc[0].RR_CCID__C;
                                                u.Cat_Top_Level_Organization_Code__c = loyaltyAcc[0].RR_CCID__C;
                                                u.Company_Associated_in_B2C__c = customerOrganizationBusinessName;
                                                u.Cat_Affiliation_Org_Code__c = loyaltyAcc[0].RR_CCID__C;
                                                
                                                u.username = username;
                                                u.CommunityNickname = nickname;
                                                u.alias = alias;
                                                u.firstName = userFirstName;
                                                u.lastName = userLastName;
                                                u.localesidkey = langSelect;
                                                u.languagelocalekey = langSelect;
                                                u.DefaultCurrencyIsoCode = accountCurrency;
                                                u.CurrencyIsoCode = 'USD';
                                                u.timeZoneSidKey = 'GMT';
                                                u.FederationIdentifier = catRecId;
                                                u.ContactId = contact.Id;
                                                u.Email = userEmail;
                                                u.emailEncodingKey = 'UTF-8'; //ISO-8859-1
                                                u.IsActive = true;
                                                u.Portal_Country__c = country.Country_Code__c;
                                                u.Portal_Language__c = combineportallang;
                                                u.Portal_Locale__c = combineportallang;
                                                u.profileId = p.Id;
                                                u.AlertsEmail6__c = true;
                                                u.FPD_Division__c = 'FPD';
                                                u.FPD_Office__c = 'Support';
                                                u.Business_Division__c = 'Support';
                                                u.MCF_Home__c = 'Home';
                                                u.CWS_ID__c = CWS;
                                                u.AlertsEmail1__c = true;
                                                u.AlertsEmail2__c = true;
                                                u.AlertsEmail4__c = true;
                                                u.AlertsEmail5__c = true; 
                                                u.AlertsEmail7__c = true;
                                                
                                                u.MobilePhone = phoneNumber;
                                                u.Mobile_Country_Code__c = mobileCountryCode;
                                            }
                                                                            
                                        }
                                        
                                        if(userCreation == 'Existing'){
                                            String fullName = userFirstName + ' ' + userLastName;
                                            List<Contact> existingContactList = [SELECT Id, Email, Account.RecordType.DeveloperName, AccountId, Account.Name FROM Contact WHERE 
                                                                        Inactive__c = false
                                                                        AND ID = :userList[0].contactId
                                                                        WITH SECURITY_ENFORCED
                                                                        ORDER BY Account.RecordType.DeveloperName DESC
                                                                        LIMIT 1];
                                            
                                            List<AccountShare> accShareList = [SELECT Id, AccountId FROM AccountShare WHERE UserOrGroupId =: userList[0].Id AND Account.RecordType.DeveloperName = 'Loyalty_Account_Type' WITH USER_MODE];
                                            if(!accShareList.isEmpty()){
                                                handleError(errw,res,400.203, 'There is already an existing CVR account linked to this user.', 400); 
                                            }
                                            else{
                                                if(CVR_Exists){
                                                    if(!existingContactList.isEmpty()){
                                                        Contact newRewardsContact = new Contact();
                                                            newRewardsContact.FirstName = userFirstName;
                                                            newRewardsContact.LastName = userLastName;
                                                            newRewardsContact.Email = userEmail;
                                                            newRewardsContact.Contact_Type__c = isRewardsContact ? 'Other' : 'Customer';
                                                            newRewardsContact.Role__c = isRewardsContact ? 'Rewards' : 'Other';
                                                            newRewardsContact.Mobile_Country_Code__c = mobileCountryCode;
                                                            newRewardsContact.MobilePhone = phoneNumber;
                                                            newRewardsContact.PC_Email_Alert_6__c = true;
                                                            newRewardsContact.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
                                                            newRewardsContact.GC_MCF_Created_Contact__c = false;
                                                            newRewardsContact.AccountId = loyaltyAcc[0].Id;
                                                            newRewardsContact.Preferred_Language__c = preferredLanguage;
                                                        
                                                            AccountContactRelation accContactRel = new AccountContactRelation();
                                                            accContactRel.AccountId = loyaltyAcc[0].Id;
                                                            accContactRel.ContactId = existingContactList[0].Id;
                                                            accContactRel.IsActive = true;
                                                        try{
                                                            ssv.doInsert(newRewardsContact);
                                                            ssv.doInsert(accContactRel);
                                                        }catch(Exception e){
                                                            handleError(errw,res,400.401, e.getMessage(), 400); 
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        
                                        //Do account contact relationship instead of an share
                                        //If user exists pull the contact(if not rewards contact update it to rewards contact) of the user and inser account-contact relationship to contact
                                        /*
                                        if(userCreation == 'Existing' && res.statusCode != 400){
                                            if (Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', username)) {
                                            username = username;
                                            } else {
                                            username = userEmail;
                                            }
                                            
                                            String alias = userFirstName + userLastName;
                                            //Alias must be 8 characters or 2 less
                                            if (alias.length() > 8) {
                                                alias = alias.substring(0, 8);
                                            }   
                                            
                                            String nickname;
                                            if (username.length() > 40) {
                                            nickname = username.substring(0, 40);
                                            }
                                            
                                            u.Id = userList[0].Id;
                                            u.CCID__C = loyaltyAcc[0].RR_CCID__C;
                                            u.Cat_Top_Level_Organization_Code__c = loyaltyAcc[0].RR_CCID__C;
                                            u.Company_Associated_in_B2C__c = customerOrganizationBusinessName;
                                            u.Cat_Affiliation_Org_Code__c = loyaltyAcc[0].RR_CCID__C;
                                            
                                            u.username = username;
                                            //u.CommunityNickname = nickname;
                                            u.alias = alias;
                                            u.firstName = userFirstName;
                                            u.lastName = userLastName;
                                            u.localesidkey = langSelect;
                                            u.languagelocalekey = langSelect;
                                            u.DefaultCurrencyIsoCode = accountCurrency;
                                            u.CurrencyIsoCode = 'USD';
                                            u.timeZoneSidKey = 'GMT';
                                            u.FederationIdentifier = catRecId;
                                            //u.ContactId = contact.Id;
                                            u.Email = userEmail;
                                            u.emailEncodingKey = 'UTF-8'; //ISO-8859-1
                                            u.IsActive = true;
                                            u.Portal_Country__c = country.Country_Code__c;
                                            u.Portal_Language__c = combineportallang;
                                            u.Portal_Locale__c = combineportallang;
                                            u.profileId = p.Id;
                                            u.AlertsEmail6__c = true;
                                            u.FPD_Division__c = 'FPD';
                                            u.FPD_Office__c = 'Support';
                                            u.Business_Division__c = 'Support';
                                            u.MCF_Home__c = 'Home';
                                            u.CWS_ID__c = username;
                                            u.AlertsEmail1__c = true;
                                            u.AlertsEmail2__c = true;
                                            u.AlertsEmail4__c = true;
                                            u.AlertsEmail5__c = true; 
                                            u.AlertsEmail7__c = true;

                                            u.MobilePhone = phoneNumber;
                                            u.Mobile_Country_Code__c = mobileCountryCode;
                                            
                                            try{
                                                ssv.doUpdate(u);
                                            }catch(Exception e){
                                                res.statusCode = 400;
                                                res.responseBody = Blob.valueOf(e.getMessage());
                                            }
                                        } 
                                        else */if(userCreation == 'Create'){
                                            try{
                                                ssv.doInsert(u);
                                            }catch(Exception e){
                                                handleError(errw,res,400.401, e.getMessage(), 400); 
                                            }
                                            //insert u;
                                        }
                                    }       
                                }
                                else{
                                    errw.code = 400.101;
                                    errw.description = 'CVR Account exists with the Rewards Contact.';
                                    res.statusCode = 400;
                                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                                }
                            }
                                else{
                                    res.statusCode = 400;
                                    res.responseBody = Blob.valueOf('Bad Request.');
                                }
                            }
                            
                        }
                    if(CVR_Exists != null && res.statusCode != 400){
                            String response_msg = CVR_Exists ? 'User created Successfully for CVR Account and access has been granted to the CVR Account.' : 'CVR Account and User created successfully and access has been granted to the CVR Account.';
                            ResponseWrapper response = new ResponseWrapper();
                            response.accountNumber = CVR_Exists ? loyaltyAcc[0].AccountNumber.replaceAll('[^0-9]', '') : loyaltyAccount.AccountNumber.replaceAll('[^0-9]', '');
                            response.customerOrganizationIdentifier = customerOrganizationIdentifier.replaceAll('[^0-9]', '');
                            response.message = response_msg;
                            
                            res.statusCode = 200;
                            res.responseBody = Blob.valueOf(JSON.serialize(response,false));
                        	
                            //Dan Mallerdino Request from Marketing Cloud team to disable real time sends of Enrollment Email for PCC Enrollment Channel, Feb 2026
                            Boolean disablePCCEmails = false;
                        	
                        	List<GC_RR_Countries_Config__mdt> countrySettings = new List<GC_RR_Countries_Config__mdt>();
                        	countrySettings = [Select ID, GC_RR_PCC_Enroll_Email_Disabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: country.Country_Code__c WITH USER_MODE LIMIT 1];
                        	//If something breaks, just disable the email
                        	if(!countrySettings.isEmpty()){
                                disablePCCEmails = countrySettings[0].GC_RR_PCC_Enroll_Email_Disabled__c;
                            } else{
                                disablePCCEmails = true;
                            }

                            // Calling the future method to send the Onboarding email based on whether the LTY Account exists or not
                            if(!disablePCCEmails){//If flag is set to false? Do not disable.
                                if(CVR_Exists){
                                    GC_RR_SendOnboardingEmailInvocation.sendEmail(loyaltyAcc[0].Id);
                                }
                                else{
                                    GC_RR_SendOnboardingEmailInvocation.sendEmail(loyaltyAccount.Id);
                                }
                            }
                        }
                    }
                    
                }
            }
            else{
                errw.code = 400.001;
                errw.description = 'Invalid Country Code. The country code is not supported for PCC enrolment.';
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
            }
        }

        
        
    }

    @Testvisible static void handleError(API_Error_Handling.ErrorWrapper errw, RestResponse res, Decimal code,String description, Integer statusCode){
        errw.code = code;
        errw.description = description;
        res.statusCode = statusCode;
        res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
    }
    /*
        Method for getting the mobile country code for a user based on the phone number prefix and the user country
        
        Parameters: 
        * countryCodePrefixPARAM -> Phone number prefix
        * countryCodePARAM -> User's Country Code
     */
    public static String getSFMobileCountryCodePickListValue(String countryCodePrefixPARAM, String countryCodePARAM){

        // First thing, we get all the values for the Mobile Country Code picklist
        Map<String, String> prefixesByCountryCode = new Map<String, String>(); // {US, ["+1","+2"]}
        List<Schema.PicklistEntry> picklistValues =  Contact.Mobile_Country_Code__c.getDescribe().getPickListValues();
        Map<String, String> pleMap = new Map<String, String>();

        // Mobile Country Code to return
        String mobileCountryCode;

        // Then we populate a map with the country code as the key and the phone number prefix as the value
        for (Schema.PicklistEntry ple : picklistValues ){
            String pleValue = ple.getValue();
            // Get the Country: The format in the picklist is country code + space + (country prefix ) so the country is going to be all the characters before the space
            String countryCode = pleValue.substringBefore(' ');
            // Get the mobile phone's prefix: All the characters between the parenthesis
            String mobilePhonePrefix = pleValue.substring((pleValue.indexOf('(') + 1), pleValue.indexOf(')'));
            prefixesByCountryCode.put(countryCode, mobilePhonePrefix);
        }

        // Condition for checking if the prefix is one of the special cases (being used by multiple countries)
        Boolean isAnEspecialCase = (countryCodePrefixPARAM == '+1' || countryCodePrefixPARAM == '+44');
        
        // Checking if the User country that we got as a parameter is on the map of countries for the mobile country field
        if(prefixesByCountryCode.containsKey(countryCodePARAM)){
            // Getting the prefix for the country code that we got as a parameter (If the prefix is not blank)
            // IMPORTANT: the countryPrefix variable is the actual prefix related to the user country code in the Mobile Country Code pick list and could be different than the prefix that we got as a parameter (countryCodePrefixPARAM)
            String countryPrefix = (!String.isBlank(countryCodePrefixPARAM)) ? prefixesByCountryCode.get(countryCodePARAM) : '';

            // If the prefix that we got is blank then the mobile country code is going to be the user country code + whichever prefix is associated with that country code
            if(String.isBlank(countryCodePrefixPARAM)){
                mobileCountryCode = countryCodePARAM + ' (' + prefixesByCountryCode.get(countryCodePARAM) + ')';
            }
            // If the prefix is not blank then there are two cases...
            else{
                // 1) If the prefix is one of the special cases we need to check if it's a valid combination (the prefix that we got as a parameter is equal to the one related to the user country code), if not we use the default case
                if(isAnEspecialCase){
                    if(countryCodePrefixPARAM == '+1'){
                        if(countryPrefix == countryCodePrefixPARAM){
                            mobileCountryCode = countryCodePARAM + ' (' + countryCodePrefixPARAM + ')';
                        }
                        else{
                            mobileCountryCode = 'US (+1)';
                        }
                    }
                    else if(countryCodePrefixPARAM == '+44') {
                        if(countryPrefix == countryCodePrefixPARAM){
                            mobileCountryCode = countryCodePARAM + ' (' + countryCodePrefixPARAM + ')';
                        }
                        else{
                            mobileCountryCode = 'GB (+44)';
                        }
                    }
                }
                // 2) If the prefix is not a special case we need to check a few cases
                else{
                    // 2.1) If the prefix is the same as the one associated with the user country then it's a valid combination and the mobile country code is going to be the Country code of the user + the prefix associated with that country code
                    if(countryPrefix == countryCodePrefixPARAM){
                        mobileCountryCode = countryCodePARAM + ' (' + countryCodePrefixPARAM + ')';
                    }
                    // 2.2) If the prefix that we got it's not the one associated with the user country we need to check if actually exists
                    else{
                        List<String> countryNotations = prefixesByCountryCode.values();
                        // If the prefix exists, the mobile country code is going to be the Country code of the user + the prefix associated with that country code
                        if(countryNotations.contains(countryCodePrefixPARAM)){
                            for(String key : prefixesByCountryCode.keySet()){
                                if(prefixesByCountryCode.get(key) == countryCodePrefixPARAM){
                                    mobileCountryCode = key + ' (' + countryCodePrefixPARAM + ')';
                                }
                            }
                        }
                        // If doesn't exist then is an invalid case and we return an empty mobile country code
                        else{
                            mobileCountryCode = '';
                        }
                        
                    }
                }
            }
        }

        return mobileCountryCode; 
    }
    
    public class RequestWrapper{
        public customerOrganizationDetails customerOrganizationDetails;
        public originationDetails originationDetails;
        public userDetails userDetails;
        public customerAddresses[] customerAddresses;
        public RequestWrapper(){}
    }
    
    public class customerOrganizationDetails {
        public String customerOrganizationBusinessName;	//SAN DIGGING HOLDINGS
        public String customerOrganizationIdentifier;	//297200000
        public String catVantageAccountNumber;	//566363258
        public String dealerCode;	//TD00
        public String accountType;	//Cat Vantage
        public String accountCurrency;	//USD
        public List<String> dealerCustomerNumbers;
        public customerOrganizationDetails(){}
    }
    
    public class originationDetails {
        public String originationApplicationName;	//PCC
        public String originationApplicationUserName;	//admin@pcc@cat.com
        public originationDetails(){}
    }
    
    public class userDetails {
        public String userEmail;	//cat.customer@example.com
        public String userName;	//cat.customer@example.com
        public String userFirstName;	//John
        public String userLastName;	//Doe
        public String catrecid;	//PSP-7896521
        public String language;	//en_US
        public String phoneNumber;	//+1 770-825-4940
        public boolean isRewardsContact;
        public userDetails(){}
    }
    
    public class customerAddresses {
        public String address1;	//101 Nashville BLVD
        public String address2;
        public String address3;
        public String cityName;	//Nashville
        public String stateOrProvinceCode;	//TN
        public String postalCode;	//37203
        public String countryCode;	//US
        public String addressType;	//PRIMARY
        public customerAddresses(){}
    }
    
    public class ResponseWrapper{
        public String accountNumber;
        public String customerOrganizationIdentifier;
        public String message;
        public ResponseWrapper(){}
    }
}