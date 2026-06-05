// Shanka.V Commenting out all the methods as we no longer are using this service . US : 51650
// Leaving out 3 menthods in this class as they are referenced elsewhere , but need to remove from this (techDebt)
//@RestResource(urlMapping='/selfregisterMCF/*')
public  with sharing class GC_SelfRegisterController { 
    public static final String CUSTOMER = 'Customer';
    
   /* @HttpPost
    global static String selfRegisterMCF(
        String email,
        String firstName,
        String lastName,
        String password,
        String confirmPassword,
        String contractNum,
        String serialNum,
        String effectiveYear,
        String effectiveMonth,
        String businessName,
        String catCardNumber,
        String catCardAccName,
        String languageLocale,
        Boolean isExistingLDAPUser,
        String ocaName,
        String regPurpose,
        String cwsId,
        Boolean isDealer,
        String mobileCountryCode,
        String mobilePhoneNumber
    ){
        system.debug('mobileNumber:: '+mobilePhoneNumber);
        system.debug('mobileCountryCode:: '+mobileCountryCode);
        GC_Utility.DetailedResponse resp = selfRegister(email, firstName, lastName, password, confirmPassword, contractNum, 
                                                        serialNum, effectiveYear, effectiveMonth, businessName, catCardNumber, 
                                                        catCardAccName, languageLocale, isExistingLDAPUser, ocaName, regPurpose, 
                                                        cwsId, isDealer, 'MCF', mobileCountryCode, mobilePhoneNumber
                                                       );
        system.debug('isSuccess= '+resp.isSuccess+' resp.message---> '+resp.message);
        if(resp.isSuccess){
            return 'Success';
        }else{
            return resp.message;
        }
    }*/
    
   /* @AuraEnabled
    public static GC_Utility.DetailedResponse selfRegister(String email, String firstName, String lastName, String password, String confirmPassword, 
                                                           String contractNum, String serialNum, String effectiveYear, String effectiveMonth, 
                                                           String businessName, String languageLocale, Boolean isExistingLDAPUser, String ocaName
                                                          )
    {
        //return selfRegister(email, firstName, lastName, password, confirmPassword, contractNum, serialNum, effectiveYear, effectiveMonth, businessName, null, null, languageLocale, isExistingLDAPUser, ocaName, null, false,null,null,null,null);
        return selfRegister(email, firstName, lastName, password, confirmPassword, contractNum, serialNum, effectiveYear, effectiveMonth, businessName, null, null, languageLocale, isExistingLDAPUser, ocaName, null, null, false, null, null, null);
    }*/
    
  /*  @AuraEnabled
    public static GC_Utility.DetailedResponse selfRegister(String email, String firstName, String lastName, String password, String confirmPassword, 
                                                           String contractNum, String serialNum, String effectiveYear, String effectiveMonth, 
                                                           String businessName, String languageLocale, String ocaName
                                                          )
    {
        //return selfRegister(email, firstName, lastName, password, confirmPassword, contractNum, serialNum, effectiveYear, effectiveMonth, businessName, null, null, languageLocale, false, ocaName, null, false,null,null,false,null,null,null);
        return selfRegister(email, firstName, lastName, password, confirmPassword, contractNum, serialNum, effectiveYear, effectiveMonth, businessName, null, null, languageLocale, false, ocaName, null, null, false, null, null, null);
    }*/
    
    // here is the angular web service version logic
   /* @AuraEnabled
    public static GC_Utility.DetailedResponse selfRegister(String email, String firstName, String lastName, String password, String confirmPassword, 
                                                           String contractNum, String serialNum, String effectiveYear, String effectiveMonth, 
                                                           String businessName, String catCardNumber, String catCardAccName, String languageLocale, 
                                                           Boolean isExistingLDAPUser, String ocaName, String regPurpose, String cwsId, Boolean isDealer, 
                                                           String origin, String mobileCountryCode, String mobileNumber
                                                          ) 
    {
        System.debug('Enter Self Register' +languageLocale);
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        
        String languageCode = GC_Utility.getLanguageCode(languageLocale);
        String countryCode = GC_Utility.getCountryCode(languageLocale);
        
        // get the current country settings
        TA_Country__c currentSettings = GC_Utility.getCountrySettings(countryCode);
        
        // define variables
        Account acct;
        Contract_c__c requestedContract;
        System.debug('Enter duplicate user check ' );
        // query users where login may match, return if a salesforce user already exists
        List < User > users = [SELECT Id, Username FROM User WHERE Username =: email AND IsActive = TRUE];
        if (users != null && users.size() > 0) {
            response.isSuccess = false;
            response.message = getLabelTranslated('GC_Register_ExistingLogin',languageLocale);
            return response;
        }
        
        //callout to LDAP to check for existing user, return if a LDAP user already exists
        GP_CreateCWSAPI.Response existingUserResponse;
        System.debug('isDealer = ' + isDealer);
        if (isDealer != null && isDealer == true) {
            
            existingUserResponse = GP_CreateCWSAPI.getCWSUserData(cwsId);
            System.debug('existing user response = ' + existingUserResponse);
            System.debug('============ cat affiliation = ' + existingUserResponse.catAffiliation + ' ---- fed id = ' + existingUserResponse.federationId + ' org code = ' + existingUserResponse.CatAffiliatedOrganizationalCode);
            
            if (existingUserResponse.catAffiliation != null && existingUserResponse.CatAffiliatedOrganizationalCode != null && existingUserResponse.federationId != null) {
                
                GP_DealerUserCreation.DealerUserCreationInfo dealerUserCreationInfo = GP_DealerUserCreation.createDealerPortalUser(existingUserResponse.catAffiliation, cwsId, lastName, firstName, email, languageLocale, countryCode, existingUserResponse.federationId, existingUserResponse.CatAffiliatedOrganizationalCode);
                System.debug('DealerUserCreationInfo = ' + dealerUserCreationInfo);
                
                response.isSuccess = dealerUserCreationInfo.dealerUserCreated;
                if (!dealerUserCreationInfo.dealerUserCreated) {
                    response.message = getLabelTranslated('GC_Account_Create_Error',languageLocale) + ': ' + dealerUserCreationInfo.Messages;
                }
            } else {
                response.isSuccess = false;
                response.message = getLabelTranslated('GC_Account_Create_Error',languageLocale);
            }
            
            return response;
            
        } else if (isExistingLDAPUser != null && isExistingLDAPUser && !String.isEmpty(cwsId)) {
            System.debug('GP_CreateCWSAPI.getCWSUserData(cwsId)');
            existingUserResponse = GP_CreateCWSAPI.getCWSUserData(cwsId);
        } else {
            System.debug('GP_CreateCWSAPI.getCWSUserData(email)');
            existingUserResponse = GP_CreateCWSAPI.getCWSUserData(email);
        }
        System.debug('existingUserResponse ' + existingUserResponse);
        if (existingUserResponse.success && (isExistingLDAPUser == null || !isExistingLDAPUser)) {
            response.isSuccess = false;
            response.message = getLabelTranslated('GC_Register_ExistingLogin',languageLocale);
            return response;
        }
        if (existingUserResponse  != null && existingUserResponse.federationId != null) {
            List<User> u = [select id from user where FederationIdentifier =: existingUserResponse.federationId limit 1];
            if(u != null && u.size() == 1){
                response.isSuccess = false;
                response.message = getLabelTranslated('GC_Register_ExistingLogin',languageLocale);
                return response;
            }
            
        }
        //placeholders for year and month type-casting // Chetts1 2571
        //Integer nEffectiveYear = Integer.valueOf(effectiveYear);
        //Integer nEffectiveMonth = Integer.valueOf(effectiveMonth);
        // Start Contract Check
        // for registration with a contract, validate the contract is valid before doing any user creation
        if (String.isNotBlank(contractNum)) {
            Integer nEffectiveYear = Integer.valueOf(effectiveYear);
            system.debug(effectiveYear+'##'+nEffectiveYear);
            Integer nEffectiveMonth = Integer.valueOf(effectiveMonth);
            // remove the spaces, _ and - from the entered contract number
            contractNum = contractNum.replace(' ', '').replace('-', '').replace('_', '');
            requestedContract = GC_Utility.locateContract(contractNum, nEffectiveYear, nEffectiveMonth); //Chetts1 2571
            Integer year =0;
            // if a contract was found, verify we can link to it
            if (requestedContract != null) {
                system.debug(requestedContract.Commencement_Date__c+'##'+requestedContract.Commencement_Date__c.year());
                //Integer cyear= requestedContract.Commencement_Date__c.year();
                //if(languageLocale.contains('th'))
                {
                    DateTime dt =(DateTime ) requestedContract.Commencement_Date__c;
                    year = Integer.valueOf (dt.format('yyyy'));
                    system.debug('SOQL Year $$$$$$$'+year);
                }
                
                GC_Utility.DetailedResponse isValidResponse =GC_Utility.isValidContractForAllCountry(currentSettings, requestedContract, serialNum, nEffectiveYear, nEffectiveMonth,year,languageLocale);
                GC_Utility.DetailedResponse isEligibleResponse = GC_Utility.isEligibleContractToAddForAllCountry(currentSettings, requestedContract,languageLocale);
                if (!isValidResponse.isSuccess || !isEligibleResponse.isSuccess) {
                    response.isSuccess = false;
                    response.message = !isValidResponse.isSuccess ? isValidResponse.message : isEligibleResponse.message;
                    return response;
                } else {
                    acct = new Account(Id = requestedContract.Account__c);
                }
            } 
            else 
            {
                response.isSuccess = false;
                response.message = getLabelTranslated('Registration_Validation',languageLocale) + ' ' + getLabelTranslated('GP_Unable_to_Add_Contract',languageLocale) + ' ' + currentSettings.GP_SupportPhone__c;
                return response;
            }
        } // end contract check
        
        // Start Cat Card Check
        // for registration with a cat card, validate the card details as much as possible before doing any user creation
        if(String.isNotBlank(catCardNumber)){
            // Do some validation here, we have to wait until we have the userid to give the accountshare
        	//GC_Utility.DetailedResponse resp = GC_CA_Utility.isCardEligible(catCardNumber, catCardAccName, languageLocale);
        	List<Account> acctList = new List<Account>(); // have to match method signature
            GC_Utility.DetailedResponse resp = GC_CA_Utility.isEligibleCommercialAccount(acctList, catCardNumber, catCardAccName, true, languageLocale);

            if(resp.isSuccess){
                //  we dont need to block registration
               /* String escName = String.escapeSingleQuotes(catCardAccName); // remove with ALM3196
                List<Account> accountList = Database.query('SELECT Id FROM Account WHERE CCAN__c =\''+catCardNumber+'\'AND Name like \'%'+escName+'%\' LIMIT 1');*/
                // remove with ALM3196
                // ALM 3265 - Adding escape single quotes to ensure safer query - SM
               /* String escNumber = String.escapeSingleQuotes(catCardNumber);
             	  string Accountqry = 'SELECT Id FROM Account WHERE CCAN__c =\''+escNumber+'\' LIMIT 1';	
                List<Account> accountList = Database.query(Accountqry); 
                acct = accountList[0];
            } else {
                // else isSuccess and message should be set here if not eligible
                response.isSuccess = resp.isSuccess;
                response.message = 'MCF-000005: ' + resp.message;
                return response;
            }
        } // End Cat Card Check
        
        // Start OCA Check
        // DE173 - look for the oca, and derive the contact and account from the OCA if the email address matches
        Online_Credit_Application__c oca;
        Online_Credit_Application_Owner__c ocaOwner;
        if (String.isNotBlank(ocaName)) {
            List < Online_Credit_Application__c > ocas = [
                SELECT Id, Name, Account__c, Account__r.Name,
                (SELECT Id, OwnerId, Contact__c, Contact__r.Email FROM Online_Credit_Application_Owners__r)
                FROM Online_Credit_Application__c
                WHERE Name =: ocaName
            ];
            
            if (ocas.size() > 0) {
                for (Online_Credit_Application_Owner__c ocaO: ocas[0].Online_Credit_Application_Owners__r) {
                    if (ocaO.Contact__r.Email == email) {
                        oca = ocas[0];
                        ocaOwner = ocaO;
                        break;
                    }
                }
                
                if (ocaOwner != null && oca != null) {
                    acct = new Account(Id = oca.Account__c);
                } else {
                    response.isSuccess = false;
                    response.message = getLabelTranslated('GC_Unable_to_Add_Credit_Application' ,languageLocale)+ ' ' + currentSettings.GP_SupportPhone__c;
                    return response;
                }
            } else {
                response.isSuccess = false;
                response.message = getLabelTranslated('GC_Unable_to_Add_Credit_Application',languageLocale) + ' ' + currentSettings.GP_SupportPhone__c;
                return response;
            }
        } // End OCA Check
        
        system.debug('isExistingLDAPUser=>'+isExistingLDAPUser);
        //callout to LDAP to create user, return if the user could not be created
        if (isExistingLDAPUser != null && isExistingLDAPUser) {
            return createSalesforceUser(email, firstName, lastName, existingUserResponse.federationId, languageLocale, 
                                        countryCode, businessName, catCardNumber, catCardAccName, acct, requestedContract, oca, 
                                        ocaOwner, regPurpose, origin, mobileCountryCode, mobileNumber
                                       );
        } else {
            GP_CreateCWSAPI.Response newUserResponse = createLDAPUser(email, firstName, lastName, password);
            System.debug('newUserResponse ' + newUserResponse);
            if (!newUserResponse.success) {
                response.isSuccess = false;
                response.message = getLabelTranslated('GC_Account_Create_Error',languageLocale) + ': ' + newUserResponse.message;
                return response;
            }
            return createSalesforceUser(email, firstName, lastName, newUserResponse.federationId, languageLocale, 
                                        countryCode, businessName, catCardNumber, catCardAccName, acct, requestedContract, oca, 
                                        ocaOwner, regPurpose, origin, mobileCountryCode, mobileNumber
                                       );
        }
    }*/
    
   /* @TestVisible
    private static GP_CreateCWSAPI.Response createLDAPUser(String email, String firstName, String lastName, String password) {
        return GP_CreateCWSAPI.getCWSCreate(email, firstName, lastName, password, email);
    } */
    
    /**
    * @author  dbacher, salesforce.com
    * @date    6/22/18
    *
    * @description Broken out from selfRegister function for code coverage and testing purposes
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date         Developer           Description
    * -----------------------------------------------------------------------------
    * 7/27/18      dbacher             Initial Creation
    * 8/08/18      dbacher             When no contract provided, always create a prospect account (US494)
    * 8/31/18      dbacher             DE173 - if there's an oca from an email, share the oca w/ the new user
    */
  /*  @TestVisible
    private static GC_Utility.DetailedResponse createSalesforceUser(String email, String firstName, String lastName, String federationId, 
                                                                    String languageLocale, String countryCode, String businessName, 
                                                                    String catCardNum, String catCardAccName, Account acct, Contract_c__c requestedContract, 
                                                                    Online_Credit_Application__c oca, Online_Credit_Application_Owner__c ocaOwner, 
                                                                    String regPurpose, String origin, String mobileCountryCode, String mobileNumber
                                                                   )
    {
        system.debug('regPurpose'+regPurpose+'####Mobile '+mobileNumber);
        system.debug('regPurpose'+regPurpose+'####Card '+catCardNum);
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        
        // create the user in Salesforce
        Savepoint sp = null;
        try {
            sp = Database.setSavepoint();
            
            if (federationId == null) {
                throw new GC_Exception(getLabelTranslated('GC_Email_Registration_Match',languageLocale));
            }
            
            // define the user record
            User u = new User();
            u.Username = email;
            u.Email = email;
            u.FederationIdentifier = federationId;
            u.FirstName = firstName;
            u.LastName = lastName;
            u.FPD_Division__c = 'FPD';
            u.FPD_Office__c = 'Support';
            u.Business_Division__c = 'Support';
            u.Country__c = countryCode;
            u.Portal_Country__c = countryCode;
            u.Portal_Language__c = GC_Utility.reMapLocale(languageLocale, false);
            u.Portal_Locale__c = languageLocale;
            u.DefaultCurrencyIsoCode = GC_Utility.getCurrencyCode(countryCode);
            u.LanguageLocaleKey = GC_Utility.reMapLocale(languageLocale, true); // language
            u.LocaleSidKey = GC_Utility.reMapLocale(languageLocale, false); // formatting
            
            // derive the nickname from the first and last names
            String nickname = ((firstName != null && firstName.length() > 0) ? firstName.substring(0, 1) : '') + lastName.substring(0, 1);
            nickname += String.valueOf(Crypto.getRandomInteger()).substring(1, 7);
            u.CommunityNickname = nickname;
            
            // DE173 - if there's an oca, set the user contact
            if (ocaOwner != null && oca != null) {
                u.ContactId = ocaOwner.Contact__c;
            }
            
            System.debug('regPurpose@@@ ' + regPurpose );

            switch on regPurpose{
                when 'NEWOCA'{ u.MCF_Home__c ='NEWOCA'; }
                when 'CATCARD'{ u.MCF_Home__c ='CATCARD'; }
				when 'CARDOCA'{ u.MCF_Home__c ='CARDOCA'; }
                when else{ u.MCF_Home__c ='Home'; }
            }
            
            System.debug(' Existing account ' + acct);
            // if we don't already have an account from a contract, create a new prospect account
            if (acct == null && String.isNotBlank(businessName))  {
                User admin = [SELECT Id FROM User WHERE Name = 'Caterpillar Financial' or Name = 'Financial Caterpillar' limit 1 ];
                acct = new Account(
                    Name = businessName,
                    OwnerId = admin.Id,
                    RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type'),
                    Account_Country__c = countryCode,
                    CurrencyIsoCode = GC_Utility.getCurrencyCode(countryCode),
                    My_Account__c = true //fusteeb optimize OAM Changes 
                );
                
                insert acct;
                System.debug('created account ' + acct);
            }
            
            System.debug('User ' + u);
            System.debug('Account ' + acct);
            
            // create the portal user
            ID userId = null;
            if(origin== null || origin != 'MCF'){
                //userId = Site.createExternalUser(u, a.Id, null, true);
                userId = Site.createPortalUser(u, acct.Id, null, true);
            }else{
                
                // UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
                Profile pf = [Select id,name from Profile where name ='FPD-Global Portal Manager Overage' limit 1];
                //u.portalrole =portalRole.id;
                //u.UserRoleId = '2F00E1g000000gyFw';
                u.ProfileId = pf.id;
                u.emailencodingkey='UTF-8';
                u.TimeZoneSidKey = 'GMT';
                if(lastName.length()!= null && lastName.length()>5){
                    u.Alias =firstName.substring(0, 1)+ lastName.substring(0, 5);
                }
                else if(lastName.length()!= null && lastName.length()<=5)
                {
                    u.Alias =firstName.substring(0, 1)+ lastName.substring(0, 1);        
                }
                //account acc = [select name from account where id=: acct.id]; //this isnt used anywhere?
                /*  List<Contact> con = [select id,name,email,lastname,firstname,accountid from contact where accountid=:a.id limit 1];
                    system.debug('contact--->'+con);
                    if(con== null || con.size() ==0)
                    {
                    //create contact
                    Contact c= new Contact();
                    c.Email = email;
                    c.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
                    c.FirstName = firstName;
                    c.LastName = lastName;
                    c.AccountId = a.id;
                    c.Portal_Locale__c = languageLocale;
                    c.Portal_TempPassword__c = federationId;
                    insert c;
                    u.contactId = c.id;
                    }
                    else
                    {
                    u.contactId =con[0].id;
                    }*/
              /*  Contact c= new Contact(); // Added Phone number on contact - US4402
                c.Mobile_Country_Code__c = mobileCountryCode;
                
                c.MobilePhone =(mobileNumber.trim());
                c.Role__c ='Other'; 
                c.Contact_Type__c =CUSTOMER; //Added By Amol Gawali on 06 SEP 2021 for user story 9147 //c.Contact_Type__c ='Role'; here role is changed
                c.Email = email;
                c.RecordTypeId = AdminUtility.getAccountRecordTypeId('Standard_Contact_Record_Type');
                c.FirstName = firstName;
                c.LastName = lastName;
                c.AccountId = acct.id;
                c.Portal_Locale__c = languageLocale;
                c.GC_MCF_Created_Contact__c = true;  //Added By Amit Behere on 06 SEP 2021 for user story 9150 //here new field is created MCF Created Contact and set to true
                
                if(federationId.length()>20){
                    c.Portal_TempPassword__c =federationId.substring(0,20);
                } else {
                    c.Portal_TempPassword__c = federationId;
                }
                system.debug('Contact :::::'+c);
                try{
                    insert c;
                }catch(Exception e){system.debug('contact error::::'+e);}
                //            Database.saveresult sr1 = Database.insert(c,false);
                //           system.debug('Contat Save result'+sr1);
                //          system.debug('Contat Save result'+sr1.isSuccess());
                
                u.contactId = c.id;
                u.MobilePhone = mobileNumber;
                u.Mobile_Country_Code__c = mobileCountryCode;
                u.AlertsEmail1__c = true;
                u.AlertsEmail2__c = true;
                u.AlertsEmail4__c = true;
                u.AlertsEmail5__c = true;  //CA_7117.
                u.AlertsEmail7__c = true;  //CA_7117. Marketing Cloud should have logic to avoid email if they dont actually have a card
                
                system.debug('User Record:'+u);
                Database.saveresult sr = Database.insert(u,false); // here is the actual insert user
                system.debug('User Save result'+sr);
                if (!sr.isSuccess()) {
                    userId = null;
                    response.isSuccess = false;
                    Database.Error err = sr.getErrors().get(0);
                    response.message = err.getMessage();
                    return response;
                    
                } else{
                    userId = sr.getId();
                }
            }
            
            System.debug('***!!!' + userId);
            if (!Test.isRunningTest()) {
                u.Id = userId;
            }
            
            // share the contract to the user
            if (u.Id != null && requestedContract != null) {
                new GP_ContractSharing().createAccountAndContractShare(u, requestedContract);
            }
            
            // share the card to the user
            if (u.Id != null && !String.isBlank(catCardNum)) {
                GC_CA_Utility.createAccountShare(u, catCardNum, catCardAccName); // would have already checked for null values above
            }
            
            //Shashi P OAM Changes begins. //couldnt we just set this true before we insert the same account above?
         /*   List < Account > UserAccount = [Select Id, My_Account__c FROM Account Where id =: acct.id LIMIT 1];
            if (u.Id != null && UserAccount.size() > 0 && !UserAccount[0].My_Account__c) {
                UserAccount[0].My_Account__c = true;
                update UserAccount[0];
            }
            //Shashi P OAM Changes ends.*/
            
            
            // DE173 - share the oca to the user
         /*   if (u.Id != null && oca != null) {
                insert new Online_Credit_Application__Share(
                    ParentId = oca.ID,
                    UserOrGroupId = u.Id);
                    /** Commented by ashwini, as per Santhosh it's not used anywhere **/
                    //AccessLevel = OnlineCreditApplicationTriggerHandler.OCA_SHARE_ACCESS_LEVEL); 
           // }
            
            // change the owner of the OCA Owner record to the new user
          /*  if (u.Id != null && ocaOwner != null) {
                ocaOwner.OwnerId = u.Id;
                update ocaOwner;
            }
            insertPermissionSet(u.email,u.firstName, u.username, u.country__c, userId, u.Portal_Country__c);  // - Calling the permission set assignment method to assign the users their respective permission set depending on their country - SM 12/17   
            
            //Notify end user of successful registration ***Shashi chettepu
            Welcome_Email_TemplateId__mdt EmailTemplateID = [Select Id, Developer_Name__c FROM Welcome_Email_TemplateId__mdt];
            String TemplateDevName = EmailTemplateID.Developer_Name__c;
            sendEmail(u.email, TemplateDevName, u.firstName, u.username, u.country__c, u.Id);
            
            
            response.isSuccess = true;
            
        } catch (Exception ex) {
            Database.rollback(sp);
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
            
            response.isSuccess = false;
            response.message = ex.getMessage();
            return response;
        }
        
        return response;
    }*/
    
    // Adding Permission Set for Knowledge Center for users created through MCF - SM
    @future
    public static void insertPermissionSet(string emailAddress,string customerName, string username, string usercountry, Id userId,string Portal_Country)
    {
        System.debug('user @@@@@'+userId);
        Knowledge_Center_Countries__mdt[] cData = [select Label from Knowledge_Center_Countries__mdt];
        for(Knowledge_Center_Countries__mdt data : cData)
        {
            if(Portal_Country.startsWith(data.Label))
            {
                string persmissionSetname = [select Permission_Set_Name__c from Knowledge_Center_Countries__mdt where DeveloperName=:Portal_Country].Permission_Set_Name__c;
                list<String> permissionsetlist = persmissionSetname.split(';');
                system.debug('permission set name '+persmissionSetname);   
                
                string permSetId = [SELECT Id FROM PermissionSet WHERE Name =:persmissionSetname LIMIT 1].Id; 
                If (permSetId !=null){
                    List <PermissionSetAssignment> permSetCheck = [SELECT Id from PermissionSetAssignment WHERE PermissionSetId = : permSetId
                                                                   AND AssigneeId = : userId];
                    If (permSetCheck.size()==0){
                        PermissionSetAssignment psa = new PermissionSetAssignment
                            (PermissionSetId = permSetId, AssigneeId = userId);
                        insert psa;
                    }
                }   
            }
        }
        
    }    
    
    /**
    * @author  dbacher, salesforce.com
    * @date    6/22/18
    *
    * @description Get the Login URL from GP_Properties__c "Global_CWS_LoginMCF_URL"
    * @param language Language url param to pass to the link
    *
    * @return String, login url defined in custom setting GP_Properties__c
    *
    * @changes
    * -----------------------------------------------------------------------------
    * Date         Developer           Description
    * -----------------------------------------------------------------------------
    * 6/25/18      dbacher             Initial Creation (US337)
    * 6/26/18      dbacher             Adding language support (US337)
    */
    
    public static String getLoginURL(string language) {
        // get the LOGIN URL from the GP_Properties__c
        GP_Properties__c propInstance = GP_Properties__c.getInstance('Global_CWS_LoginMCF_URL');
        String loginURL = null;
        if (propInstance != null) {
            loginURL = propInstance.Long_Value__c;
        }
        return loginURL;
    }
    
    /*
    * @get Label Translated
    */
    /*public static String getLabelTranslated(string sfdclabel,string locale)
    {
        return (LabelTranslator.translate(sfdclabel, locale)).trim();
    }*/
    
    
    /*
    * @author  shashi chettepu
    * @date    09/06/19
    * @Email to send after successful registration
    
    public static void sendEmail(string emailAddress, string DeveloperName, string customerName, string username, string usercountry, string userId) {
        GP_utility.CountryCodeVal = usercountry;
        TA_Country__c countrySettingRecord = GP_utility.getCountrySettings();
        
        // grab the email template
        EmailTemplate eTemplate = [select Id, Subject, HtmlValue, Body, markup from EmailTemplate where DeveloperName =: DeveloperName];
        // process the merge fields
        String subject = eTemplate.Subject;
        String htmlBody = eTemplate.markup;
        htmlBody = htmlBody.replace('{!recipient.FirstName}', customerName);
        htmlBody = htmlBody.replace('{!recipient.Username}', Username);
        htmlBody = htmlBody.replace('{!recipient.User_office_phone__c}', countrySettingRecord.GP_SupportPhone__c);
        //form address string
        String CountryAddress = '';
        if (countrySettingRecord.GP_CorpAddress1__c != null) {
            CountryAddress += countrySettingRecord.GP_CorpAddress1__c + ' ';
            if (countrySettingRecord.GP_CorpAddress2__c != null) {
                CountryAddress += countrySettingRecord.GP_CorpAddress2__c + ' ';
            }
            if (countrySettingRecord.GP_CorpAddress3__c != null) {
                CountryAddress += countrySettingRecord.GP_CorpAddress3__c;
            }
        }
        system.debug('***CountryAddress: ' + CountryAddress);
        htmlBody = htmlBody.replace('{!recipient.User_country_address__c}', CountryAddress);
        //build the email message
        Messaging.Singleemailmessage email = new Messaging.Singleemailmessage();
        //email.setTargetObjectId(userId);
        email.setSaveAsActivity(false);
        email.setUseSignature(false);
        email.setSubject(subject);
        email.setSenderDisplayName('MyCatFinancial');
        email.setHtmlBody(htmlBody);
        String[] toaddress = new String[] {};
        toaddress.add(emailaddress);
        email.setToAddresses(toaddress);
        if (!Test.isRunningTest()) {
        	Messaging.sendEmail(new Messaging.SingleEmailmessage[] {email});
        }
    }*/
    //SP 2977 
    public static void sendEmail(string emailAddress, string DeveloperName, string customerName, string username, string usercountry, string userId) {
        GP_utility.CountryCodeVal = usercountry;
        TA_Country__c countrySettingRecord = GP_utility.getCountrySettings();
        system.debug('userId' + userId);
        system.debug('userId' + emailAddress);
        system.debug('userId' + DeveloperName);
        system.debug('userId' + customerName);
        system.debug('userId' + username);
        system.debug('userId' + usercountry);
        system.debug('userId' + userId);


        
        
        
        // grab the email template
        EmailTemplate eTemplate = [select Id, Subject, HtmlValue, Body, markup from EmailTemplate where DeveloperName =: DeveloperName];
        if(countrySettingRecord.Welcome_Email_Alerts__c){
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setTargetObjectId(userId);
            mail.saveAsActivity= false;
            mail.setTemplateId(eTemplate.Id);
            mail.setWhatId(countrySettingRecord.Id);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    } //SP
}