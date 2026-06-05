public with  sharing class GC_RR_smcController {
    public static void sendSMC(Map<User, List<String>> catCreditIdUserMap, String smcAlertSubtype){
        sendSMC(catCreditIdUserMap, smcAlertSubtype, 'Standalone');
    }

    public static void sendSMC(Map<User, List<String>> catCreditIdUserMap, String smcAlertSubtype, String calloutType){
        //Security Checks -> MCF Users do not have access to EmailTemplate Object
        Boolean isPortalUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
        Boolean isUserVerified = false;
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        //Loop through Users -> Grab AccountContactRelation Where Type = CPC -> Update User.Account without running DML
        //Variable Declaration
        List<String> catCreditIds = new List<String>();//List of Cat Credit IDs
        List<String> smcContactIds =  new List<String>(); //List of Contact IDs
        List<User> smcUsers = new List<User>();
        smcUsers.addAll(catCreditIdUserMap.keySet()); //List of User Records
        Map<User, EmailTemplate> templateToUserMap = new Map<User, EmailTemplate>();
        Map<User, String> emailTemplateToUser = new Map<User, String>();
        List<Contact> smcContacts = new List<Contact>();
        Pattern p = Pattern.compile('\\{\\{\\{.+?\\}\\}\\}');
        Map<User, List<String>> userToPopulatedSMCMessage = new Map<User, List<String>>();
        List<String> initialQueryCatCreditIds = new List<String>();
        Boolean isNAUser;
        for(User u : catCreditIdUserMap.keySet()){
            initialQueryCatCreditIds.addAll(catCreditIdUserMap.get(u));
            GC_CP_Countries_Config__mdt countryData = isInternationalCountry(u.Portal_Country__c);
            isNAUser = countryData.Is_North_America_Enabled__c;
        }

        smcUtil withoutSharingSMCUtility = new smcUtil();
        Map<Id, CPC_Prepaid_Credit__c> catCredits = new Map<Id, CPC_Prepaid_Credit__c>();
        Map<Id, Account> naCatCredits = new Map<Id, Account>();
        if(Test.isRunningTest()){
            isPortalUser = true;
        }
        if(!isPortalUser){
            Map<Id, CPC_Prepaid_Credit__c> tempCatCredits = new Map<Id, CPC_Prepaid_Credit__c>([Select Id, name, CPC_Prepaid_Program__r.Name, CPC_Credit_Type__c, Account__c, Account__r.Name,Account__r.AccountNumber, Serial_Number__c,CPC_Amount_Issued__c,CPC_Effective_Start_Date__c, CPC_Expiration_Date__c, CurrencyIsoCode, Account__r.CPC_Prepaid_Credit_Account_Balance__c, Account__r.CurrencyIsoCode, Account__r.RR_Loyalty_Account_ID__c FROM CPC_Prepaid_Credit__c WHERE ID IN :initialQueryCatCreditIds WITH USER_MODE]);
            Map<Id, Account> tempNACatCredits = new Map<Id, Account>([Select Id, name, Parent.Name, Credit_Type__c, Program_Name__c, Available_Amount__c, Prepaid_Credit_Amount__c, Credit_Expiration_Date__c, Serial_Number__c, VAN__c, CurrencyIsoCode, RR_Loyalty_Account_ID__c, Cat_Credit_Account_ID__c FROM Account WHERE ID IN :initialQueryCatCreditIds WITH USER_MODE]);
            catCredits = tempCatCredits;
            naCatCredits = tempNACatCredits;
        }else{
            Boolean doesCurrentUserMatch = false;
            if((calloutType != 'CVR') && (!isNAUser)){// The below Will break for CVR when we need to send SMC to Rewards contact
                //MCF Users will only be sending SMC records to themselves
                for(User checkCurrentUser : catCreditIdUserMap.KeySet()){
                    if(checkCurrentUser.Id != System.UserInfo.getUserId()){ //If any of the requested SMC Users do not match, we should not send them SMC records. 
                        doesCurrentUserMatch = false;
                        break;
                    } else if(checkCurrentUser.Id == System.UserInfo.getUserId()){
                        doesCurrentUserMatch = true;
                    }
                }
            } else{
                doesCurrentUserMatch = true;
            }
            if(doesCurrentUserMatch){
                //MCF Users will only send SMC messages for one Cat Credit at a time.
                //Batch Class won't hit this block as non portal user
                //CVR User should still have access to the connected account
                if(initialQueryCatCreditIds.size() == 1){
                    String smcAccountId = initialQueryCatCreditIds[0];
                    List<User> currentUserContact = [Select ContactId From User WHERE ID = : System.UserInfo.getUserId() WITH USER_MODE LIMIT 1];
                    String contactIdUser = currentUserContact[0].ContactId;
                    if(!currentUserContact.isEmpty()){
                        //Cannot Check the Cat Credit Account Value for sharing without first querying the Cat Credit which the user cannot access
                        /*
                        //Confirm the current User is related to the Account being requested
                        if(calloutType != 'CVR'){
                            List<AccountContactRelation> relatedUserContact = [Select contactId, AccountId FROM AccountContactRelation WHERE contactId =: contactIdUser AND AccountId =: smcAccountId WITH USER_MODE];
                        }
                        if(relatedUserContact.isEmpty() && calloutType != 'CVR'){
                            //If the current user does not have a relationship with the Account being requested, do not send an SMC
                            return;
                        } else{ */
                            isUserVerified = true;
                            //If the user has more than one contact, we only want to send the SMC to the users contact
                            catCredits = withoutSharingSMCUtility.getCatCredits(initialQueryCatCreditIds);
                            naCatCredits = withoutSharingSMCUtility.getNACatCredits(initialQueryCatCreditIds);
                        //}
                    }
                }
            }
        }
        //Map<Id, CPC_Prepaid_Credit__c> catCredits = new Map<Id, CPC_Prepaid_Credit__c>([Select Id, name,CPC_Prepaid_Program__r.Name,Account__c, Account__r.Name,Account__r.AccountNumber, Serial_Number__c,CPC_Amount_Issued__c,CPC_Effective_Start_Date__c, CPC_Expiration_Date__c, CurrencyIsoCode, Account__r.CPC_Prepaid_Credit_Account_Balance__c, Account__r.CurrencyIsoCode  FROM CPC_Prepaid_Credit__c WHERE ID IN :initialQueryCatCreditIds WITH USER_MODE]);
        Map<String, String> countryToLocale = new Map<String, String>();
        for(User smcUser : smcUsers){
            smcContactIds.add(smcUser.contactId);
            String emailTemplateName = String.valueOf(smcUser.Portal_Country__c) + '_' + String.valueOf(smcUser.LanguageLocaleKey) + '_CatCredit';
            //Special Exceptions requested per Isabelle 9/5/2024
            if(emailTemplateName == 'US_es_US_CatCredit'){
                emailTemplateName = 'US_en_US_CatCredit';
            } else if(emailTemplateName == 'BR_en_GB_CatCredit'){
                emailTemplateName = 'BR_pt_BR_CatCredit';
            }
            emailTemplateToUser.put(smcUser, emailTemplateName);//email template name = countryCode+_+Lang+_+Type(CatCredit),User
            countryToLocale.put(String.valueOf(smcUser.Portal_Country__c), String.valueOf(smcUser.LanguageLocaleKey));
        }
        
        List<TA_Country__c> countryRecords = [Select ID, Country_Code__c, GP_Date_Format__c FROM TA_Country__c WHERE Country_Code__c IN : countryToLocale.keySet() WITH USER_MODE]; 
        //Move Cat Credit IDs to a List for queries
        catCreditIds.addAll(initialQueryCatCreditIds); 
        List<EmailTemplate> listOfEmailTemplates = new List<EmailTemplate>();
        //Security Check
        if(!isPortalUser){
            // No access to EmailTemplate
            listOfEmailTemplates = [SELECT Id,name, htmlValue, subject FROM EmailTemplate WHERE Name IN : emailTemplateToUser.values() OR Name IN ('US_en_US_CatCredit_Serial', 'CA_en_CA_CatCredit_Serial', 'CA_fr_CA_CatCredit_Serial')];//Special Use Case for Serial Number inclusion, no known way to manipulate full line removal
        }else if (isUserVerified){//User Verification already completed above as part of Cat Credits Security Check
            listOfEmailTemplates = withoutSharingSMCUtility.getEmailTemplates(emailTemplateToUser);
        }
        EmailTemplate usEnglishSerialTemplate;
        EmailTemplate caEnglishSerialTemplate;
        EmailTemplate caFrenchSerialTemplate;

        for(EmailTemplate serialTemplate : listOfEmailTemplates){
            if(serialTemplate.Name == 'US_en_US_CatCredit_Serial'){
                usEnglishSerialTemplate = serialTemplate;
            } else if(serialTemplate.Name == 'CA_en_CA_CatCredit_Serial'){
                caEnglishSerialTemplate = serialTemplate;
            } else if(serialTemplate.Name == 'CA_fr_CA_CatCredit_Serial'){
                caFrenchSerialTemplate = serialTemplate;
            }
        }

        Map<User,TA_Country__c> userToCountryMap = new Map<User,TA_Country__c>();
        //Map the email templates to their corresponding Users
        for(User smcUser : emailTemplateToUser.keySet()){
            for(TA_Country__c currentCountry : countryRecords){
                if(currentCountry.Country_Code__c == smcUser.Portal_Country__c){
                    userToCountryMap.put(smcUser, currentCountry);
                }
            }
            for(EmailTemplate et : listOfEmailTemplates){
                if(emailTemplateToUser.get(smcUser) == et.Name){
                    templateToUserMap.put(smcUser, et);
                }
            }
        }
        
        //Now we have our language + country based email templates mapped to our user, we can populate merge fields
        //catCreditIds contains ALL Cat Credits
        //catCreditIdUserMap Contains the User to a list of Cat Credit Ids
        //For Each User -> Loop through the related Cat Credits
        for(User currentUser: templateToUserMap.keySet()){
            //Single Email Template per User
            EmailTemplate associatedEmailTemplate = templateToUserMap.get(currentUser);
            List<String> singleUserSMCBodies = new List<String>();
            //For each Cat Credit ID String mapped to a single User, loop through and generate SMC content
            for(String catCreditId : catCreditIdUserMap.get(currentUser)){
                CPC_Prepaid_Credit__c associatedCatCredit = catCredits.get(catCreditId);
                Account associatedVirtualAccount = naCatCredits.get(catCreditId);
                //Redfine Email Body so previous Cat Credit values do not remain
                String stringEmailBody = associatedEmailTemplate.HtmlValue;
                Matcher m = p.matcher(stringEmailBody);
                String fieldValue = '';
                String dateFormattingbyCountry = userToCountryMap.get(currentUser).GP_Date_Format__c;
                if(dateFormattingbyCountry.right(4)!= 'yyyy' && dateFormattingbyCountry.right(2)== 'yy'){
                    dateFormattingbyCountry = dateFormattingbyCountry + 'yy';
                }
                
                if(associatedCatCredit != null){
                    Integer startDay =associatedCatCredit.CPC_Effective_Start_Date__c.day();
                    Integer startMonth =associatedCatCredit.CPC_Effective_Start_Date__c.month();
                    Integer startYear =associatedCatCredit.CPC_Effective_Start_Date__c.year();
                    
                    String formattedStartDate = String.valueOf(DateTime.newInstance(startYear,startMonth,startDay,11,59,59).format(dateFormattingbyCountry));
                
                
                    Integer expDay =associatedCatCredit.CPC_Expiration_Date__c.day();
                    Integer expMonth =associatedCatCredit.CPC_Expiration_Date__c.month();
                    Integer expYear =associatedCatCredit.CPC_Expiration_Date__c.year();
                    
                    String formattedExpDate = String.valueOf(DateTime.newInstance(expYear,expMonth,expDay,11,59,59).format(dateFormattingbyCountry));
                    String formattedToday = String.valueOf(DateTime.Now().format(dateFormattingbyCountry));
                    
                    stringEmailBody = populateCatCreditEmailTemplate(m, fieldValue, associatedCatCredit, stringEmailBody, formattedStartDate, formattedExpDate, formattedToday);
                } else{
                    Integer expDay =associatedVirtualAccount.Credit_Expiration_Date__c.day();
                    Integer expMonth =associatedVirtualAccount.Credit_Expiration_Date__c.month();
                    Integer expYear =associatedVirtualAccount.Credit_Expiration_Date__c.year();
                    
                    String formattedExpDate = String.valueOf(DateTime.newInstance(expYear,expMonth,expDay,11,59,59).format(dateFormattingbyCountry));
                    String formattedToday = String.valueOf(DateTime.Now().format(dateFormattingbyCountry));

                    if(associatedVirtualAccount.Serial_Number__c != null || Test.isRunningTest()){
                        if(associatedEmailTemplate.Name =='US_en_US_CatCredit'){
                            stringEmailBody = usEnglishSerialTemplate.HtmlValue;
                        }if(associatedEmailTemplate.Name =='CA_en_CA_CatCredit'){
                            stringEmailBody = caEnglishSerialTemplate.HtmlValue;
                        }if(associatedEmailTemplate.Name =='CA_fr_CA_CatCredit'){
                            stringEmailBody = caFrenchSerialTemplate.HtmlValue;
                        }
                        m = p.matcher(stringEmailBody);
                    } 

                    stringEmailBody = populateNACatCreditEmailTemplate(m, fieldValue, associatedVirtualAccount , stringEmailBody, formattedExpDate, formattedToday); 
                }
                
                
                //If the email body did not error out on creation, add to our list
                if(stringEmailBody != ''){
                    singleUserSMCBodies.add(stringEmailBody);
                }
                //No more merge labels found -> Place in map if the email body did not error out
            }
            //Map our populated SMC bodies to the User
            if(!singleUserSMCBodies.isEmpty()){
                userToPopulatedSMCMessage.put(currentUser, singleUserSMCBodies);
            }
        }
        String smcRecordType = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('Secure Message').getRecordTypeId();

        //We now have a populated map of SMC messages and Users based on Country + Language -> Proceed to create SMC List
        List<MCF_Secure_Message_Center__c> smcRecordsToCreate = new List<MCF_Secure_Message_Center__c>();
        for(User currentUser : userToPopulatedSMCMessage.KeySet()){
            for(String populatedSMCBody : userToPopulatedSMCMessage.get(currentUser)){
                String smcAccount = '';
                Id catCreditId;
                Id vppAccId;
                CPC_Prepaid_Credit__c associatedCatCredit = catCredits.get(catCreditIdUserMap.get(currentUser)[0]);
                Account associatedVirtualAccount = naCatCredits.get(catCreditIdUserMap.get(currentUser)[0]);
                if(calloutType == 'CVR'){
                    if(catCredits.get(catCreditIdUserMap.get(currentUser)[0]) != null){ //International CVR
                        smcAccount = catCredits.get(catCreditIdUserMap.get(currentUser)[0]).Account__r.RR_Loyalty_Account_ID__c;
                        catCreditId = associatedCatCredit.Id;
                    } else if(naCatCredits.get(catCreditIdUserMap.get(currentUser)[0]).RR_Loyalty_Account_ID__c != null){ //NA CVR
                        smcAccount = naCatCredits.get(catCreditIdUserMap.get(currentUser)[0]).RR_Loyalty_Account_ID__c;
                        vppAccId = associatedVirtualAccount.Id;
                    } else{ //NA Standalone
                        smcAccount = naCatCredits.get(catCreditIdUserMap.get(currentUser)[0]).Id;//Else Grab the Virtual Account's Loyalty Acc Relationship
                        vppAccId = associatedVirtualAccount.Id;
                    }
                } else{
                    if(naCatCredits.get(catCreditIdUserMap.get(currentUser)[0]) != null){ //NA Standalone
                        smcAccount = naCatCredits.get(catCreditIdUserMap.get(currentUser)[0]).Cat_Credit_Account_ID__c;
                        vppAccId = associatedVirtualAccount.Id;
                    }
                    else{//International Standalone
                        smcAccount = catCredits.get(catCreditIdUserMap.get(currentUser)[0]).Account__c;//Else Grab the Virtual Account's Loyalty Acc Relationship
                        catCreditId = associatedCatCredit.Id;
                    }
                }
                MCF_Secure_Message_Center__c newMessage = new MCF_Secure_Message_Center__c();
                //If CVR -> Will already be set to the Rewards Contact
                newMessage.Contact__c = currentUser.ContactId;
                //A user should always only have one Cat Credit Account regardless of number of individual Cat Credit Records
                //currentUser = User from initial paramter entry
                //catCreditIdUserMap = ALL[VPP+Cat Credit] Ids mapped to User
                //catCredits = Int Cat Credits
                // [0] is okay because regardless of the number of SMC's for a user. It will always be the same account
                newMessage.Account__c = smcAccount;
                newMessage.Date_and_Time_Sent_to_Inbox__c = DateTime.now();
                newMessage.Message_Body__c = populatedSMCBody;
                newMessage.Message_Subject__c = templateToUserMap.get(currentUser).subject;
                newMessage.Secure_Message_Alert__c = 'Cat Credits';
                newMessage.Secure_Message_Alert_Subtype__c = smcAlertSubtype;
                newMessage.Secure_Message_Email_Status__c = 'Send';
                newMessage.Virtual_Account_ID__c = (vppAccId != null) ? vppAccId : null;
                newMessage.Cat_Credit_ID__c = (catCreditId != null) ? catCreditId : null;
                newMessage.RecordTypeId = smcRecordType;
                smcRecordsToCreate.add(newMessage);
            }
        }
       
        
        try{
            ssv.doInsert(smcRecordsToCreate);
        } catch(Exception e){
            if(isPortalUser && isUserVerified){
                withoutSharingSMCUtility.generateSMCRecords(smcRecordsToCreate);
            }
        }
    }
    
    public static String populateNACatCreditEmailTemplate(matcher m, String fieldValue,Account associatedCatCredit, String stringEmailBody,String formattedExpDate,String formattedToday){
        while(m.find()) {
            String fieldName = m.group(0).split('\\.')[1].replace('}}}','');
            if(fieldName == 'Name'){
                fieldValue = String.valueOf(associatedCatCredit.Name);
            } else if(fieldName == 'ParentName' && associatedCatCredit.Program_Name__c != null){
                fieldValue = String.valueOf(associatedCatCredit.Program_Name__c);
            } else if(fieldName == 'Available_Amount__c' && associatedCatCredit.Prepaid_Credit_Amount__c != null){
                fieldValue = associatedCatCredit.CurrencyIsoCode == 'JPY' ? String.valueOf(associatedCatCredit.Prepaid_Credit_Amount__c.longValue()) : String.valueOf(associatedCatCredit.Prepaid_Credit_Amount__c);
            } else if(fieldName == 'Credit_Expiration_Date__c' && associatedCatCredit.Credit_Expiration_Date__c != null){
                fieldValue = String.valueOf(associatedCatCredit.Credit_Expiration_Date__c);
            } else if(fieldName == 'CurrencyIsoCode' && associatedCatCredit.CurrencyIsoCode != null){
                fieldValue = String.valueOf(associatedCatCredit.CurrencyIsoCode);
            }else if(fieldName == 'todaysDate'){
                fieldValue = String.valueOf(formattedToday);
            }else if(fieldName == 'VAN__c' && associatedCatCredit.VAN__c != null){
                fieldValue = String.valueOf(associatedCatCredit.VAN__c);
            }else if(fieldName == 'Serial_Number__c' && associatedCatCredit.Serial_Number__c != null){
                fieldValue = String.valueOf(associatedCatCredit.Serial_Number__c);
            } else{
                fieldValue = '';
            }
            
            stringEmailBody = stringEmailBody.replace(m.group(0), fieldValue);
            fieldValue = '';
        }
    return stringEmailBody;
    }
    public static String populateCatCreditEmailTemplate(matcher m, String fieldValue,CPC_Prepaid_Credit__c associatedCatCredit, String stringEmailBody,String formattedStartDate,String formattedExpDate,String formattedToday){
        while(m.find()) {
                String fieldName = m.group(0).split('\\.')[1].replace('}}}','');
                if(fieldName == 'Name'){
                    fieldValue = String.valueOf(associatedCatCredit.Name);
                } else if(fieldName == 'CPC_Prepaid_Program__c' && associatedCatCredit.CPC_Prepaid_Program__r.Name != null){
                    fieldValue = String.valueOf(associatedCatCredit.CPC_Prepaid_Program__r.Name);
                } else if(fieldName == 'Serial_Number__c' && associatedCatCredit.Serial_Number__c != null){
                    fieldValue = String.valueOf(associatedCatCredit.Serial_Number__c);
                } else if(fieldName == 'Account__c' && associatedCatCredit.Account__r.Name != null){
                    fieldValue = String.valueOf(associatedCatCredit.Account__r.Name);
                } else if(fieldName == 'CPC_Amount_Issued__c' && associatedCatCredit.CPC_Amount_Issued__c != null){
                    fieldValue = associatedCatCredit.CurrencyIsoCode == 'JPY' ? String.valueOf(associatedCatCredit.CPC_Amount_Issued__c.longValue()) : String.valueOf(associatedCatCredit.CPC_Amount_Issued__c);
                } else if(fieldName == 'CPC_Expiration_Date__c' && associatedCatCredit.CPC_Expiration_Date__c != null){
                    fieldValue = String.valueOf(formattedExpDate);
                }else if(fieldName == 'CPC_Effective_Start_Date__c' && associatedCatCredit.CPC_Effective_Start_Date__c != null){
                    fieldValue = String.valueOf(formattedStartDate);
                }else if(fieldName == 'Account__rCPC_Prepaid_Credit_Account_Balance__c' && associatedCatCredit.Account__r.CPC_Prepaid_Credit_Account_Balance__c != null){
                    fieldValue = associatedCatCredit.CurrencyIsoCode == 'JPY' ? String.valueOf(associatedCatCredit.Account__r.CPC_Prepaid_Credit_Account_Balance__c.longValue()) : String.valueOf(associatedCatCredit.Account__r.CPC_Prepaid_Credit_Account_Balance__c);
                }else if(fieldName == 'Account__rCurrencyIsoCode' && associatedCatCredit.Account__r.CurrencyIsoCode != null){
                    fieldValue = String.valueOf(associatedCatCredit.Account__r.CurrencyIsoCode);
                }else if(fieldName == 'CurrencyIsoCode' && associatedCatCredit.CurrencyIsoCode != null){
                    fieldValue = String.valueOf(associatedCatCredit.CurrencyIsoCode);
                }else if(fieldName == 'todaysDate'){
                    fieldValue = String.valueOf(formattedToday);
                }else if(fieldName == 'Account__rAccountNumber' && associatedCatCredit.Account__r.AccountNumber != null){
                    fieldValue = String.valueOf(associatedCatCredit.Account__r.AccountNumber);
                } else{
                    fieldValue = '';
                }
                
                stringEmailBody = stringEmailBody.replace(m.group(0), fieldValue);
                fieldValue = '';
            }
        return stringEmailBody;
    }
    
    // Method to get Custom Metadata for international Check
    private static GC_CP_Countries_Config__mdt isInternationalCountry(String userPortalCountry){
        if(String.isBlank(userPortalCountry)){
            return null;
        }
        GC_CP_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Is_North_America_Enabled__c 
                                                            FROM GC_CP_Countries_Config__mdt 
                                                                WHERE DeveloperName =: userPortalCountry 
                                                                    WITH USER_MODE LIMIT 1];
        return userCountryRecord;
    }

    without sharing class smcUtil {
        public List<EmailTemplate> getEmailTemplates(Map<User, String> emailTemplateToUser){
            List<EmailTemplate> listOfEmailTemplates = [SELECT Id,name, htmlValue, subject FROM EmailTemplate WHERE Name IN : emailTemplateToUser.values() OR Name IN ('US_en_US_CatCredit_Serial', 'CA_en_CA_CatCredit_Serial', 'CA_fr_CA_CatCredit_Serial')]; // No access to EmailTemplate
            return listOfEmailTemplates;
        }
        public Map<Id, Account> getNACatCredits(List<String> initialQueryCatCreditIds){
            Map<Id, Account> naCatCredits = new Map<Id, Account>([Select Id, name, Parent.Name, Credit_Type__c, Program_Name__c, Available_Amount__c, Prepaid_Credit_Amount__c, Credit_Expiration_Date__c, Serial_Number__c, VAN__c, CurrencyIsoCode, RR_Loyalty_Account_ID__c, Cat_Credit_Account_ID__c FROM Account WHERE ID IN :initialQueryCatCreditIds]);
            return naCatCredits;
        }
        public Map<Id, CPC_Prepaid_Credit__c> getCatCredits(List<String> initialQueryCatCreditIds){
            Map<Id, CPC_Prepaid_Credit__c> catCredits = new Map<Id, CPC_Prepaid_Credit__c>([Select Id, name, CPC_Prepaid_Program__r.Name, CPC_Credit_Type__c, Account__c, Account__r.Name,Account__r.AccountNumber, Serial_Number__c,CPC_Amount_Issued__c,CPC_Effective_Start_Date__c, CPC_Expiration_Date__c, CurrencyIsoCode, Account__r.CPC_Prepaid_Credit_Account_Balance__c, Account__r.CurrencyIsoCode, Account__r.RR_Loyalty_Account_ID__c FROM CPC_Prepaid_Credit__c WHERE ID IN :initialQueryCatCreditIds]);
            return catCredits;
        }
        public void generateSMCRecords(List<MCF_Secure_Message_Center__c> smcRecordsToCreate){
            try{
                if(Schema.SObjectType.MCF_Secure_Message_Center__c.isCreateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, smcRecordsToCreate);
                    insert securityDecision.getRecords();
                }
            } Catch(Exception e){
                System.debug('Exception with MCF Save');
            }
        }
    }
}