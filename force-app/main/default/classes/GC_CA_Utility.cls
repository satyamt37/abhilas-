/*
<!--
- @author  CAT FI Perficient
- @date    30 NOV 2020 
- @group  
-
- @description
- This Component is used as Link Contract  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 30 NOV 2020     CAT FI Perficient(Amit Behere/Amol)          Initial Creation 
- 7 DEC 2020        FUSTEEB                                 Code Review
- December 16 :- SM modfied iseligible method
-->
*/
public without sharing class GC_CA_Utility extends GC_CA_DomainLayer {
    private static Map < Id, GC_CA_TreeStructureWrapper > result;
    private static Map < Id, Id > childIdMap;
    private static List <Id> allChildId;
    public static final String INDIVIDUALACCOUNT = 'Individual';
    public static final String FOACCOUNT = 'FO';
    public static final String SUBACCOUNT = 'Sub Account';
    public static final String CORPORATE = 'Corporate';
    public static final String REWARDS = 'Rewards';
    public static final String VIRTUAL_ACCOUNT_TYPE_Id = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');   
    
    public static final String PENDING = 'Pending';
    public static final String QUEUE  ='Queue';
    public static final String INDIA_CUSTOMER_SERVICE ='India_Customer_Service';    
    public static final String CASE_RECORDTYPE ='Standard Case Record Type';  
    public static final String CASE_MANAGE_MANDATES_RECORDTYPE ='Manage_Mandates';
    public static final String CASE_API ='Case';  
    public static final String MANAGE_MANDATE = 'Manage Mandate';
    public static final String PORTAL ='Portal';
    public static final String MANDATE_CANCELLATION_REQUEST ='Mandate Cancellation Request';
    
    public static final String MODIFICATION_REQUEST_SUBJECT ='Contract Modification';
    public static final String MODIFICATION_REQUEST_TYPE ='Contract Modification';
    public static final String MODIFICATION_REQUEST_SUB_TYPE ='Payment Relief';
    public static final String CASE_MODIFICATION_REQUEST_RECORDTYPE = 'Customer_Services';
    public static final String MODIFICATION_REQUEST_PROLONGED_FINANCIAL_DIFFICULTY ='No – NOT prolonged financial difficulty';
    
    //for Checking Bad Status Code on Individual Accounts prior to displaying accounts list to customers
    public static boolean checkCommAcctStatusCode(Account acct, TA_Country__c settings) {
        //6/10/24 called from withsharing and no Quries in it : SV
        
        System.debug('settings: ' + settings);
        system.debug(LoggingLevel.INFO, 'Checking account: ' + acct.id + 'with codes: ' + acct.status__c);
        if (acct.status__c != null) {
            list < string > blockedCodes = new list < string > ();
            list < string > statusCodes = new list < string > ();
            
            string codeString;
            codeString = settings.GC_CA_Blocked_Comm_Acct_Statuses__c;
            System.debug('codeString: ' + codeString);
            //string codeString = CP_Properties__c.getInstance('Blocked Comm Acct Statuses').value__c;
            if (String.isNotBlank(codeString)) {
                blockedCodes = codeString.split(';');
            }
            
            string statusString = acct.status__c;
            if (String.isNotBlank(statusString)) {
                statusCodes = statusString.split('\\|');
            }
            
            Integer i = 0;
            for (string statusCode: statusCodes) {
                system.debug(LoggingLevel.INFO, 'Status Code at Integer' + i + ': ' + statusCodes.get(i));
                system.debug(LoggingLevel.INFO, '#@Status Code: ' + statusCode);
                for (string badCode: blockedCodes) {
                    system.debug('Checking acct: ' + 'against code: ' + badCode);
                    if (statusCode.startsWith(badCode)) {
                        system.debug('Bad code matched. Block this account!');
                        return false;
                    }
                }
                i = i + 1;
            }
        }
        
        return true;
    }
    
    
    //Is Account Valid check using blocked status and return account
    public static Boolean isAccountValid(List < Account > accountList, TA_Country__c settings) {
         //6/10/24 called from withsharing and no Quries in it : SV
        try {
            if (accountList.size() != 0) {
                return checkCommAcctStatusCode(accountList[0], settings);
            }
            
        } catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isAccountBlocked', '');
            throw new AuraHandledException(e.getMessage());
        }
        return false;
    }
    
    //Is Account Valid check using blocked status and return account
    // /6/10/24 Dont see any reference of this method.can be commented out : SV
  /*  public static List < Account > isAccountValid(String cardNumber, String cardName, TA_Country__c settings) {
        try {
            
            Boolean isBlocked;
            if (cardNumber != null && cardName != null) {
                List < Account > accountList = new List < Account > ();
                QueryEditor accountQueryResult = new QueryEditor('Account', ' where CCAN__c =  \'' + cardNumber + '\' AND Name Like \'%' + cardName + '%\'');
                accountList = (List < Account > ) accountQueryResult.ResultSet;
                if (accountList.size() != 0) {
                    isBlocked = checkCommAcctStatusCode(accountList[0], settings);
                    if (isBlocked) {
                        return accountList;
                    }
                }
            }
            return new List < Account > ();
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isAccountBlocked', '');
            throw new AuraHandledException(e.getMessage());
        }
    }*/
    
    //Create Account Sharing
    public static void createAccountShare(User user, Account acc) {
     //6/10/24 : No quries and changed the dependent method createAccountShareForAssociatedAccount to private : SV
    
        try {
            AccountShare accountShare = new AccountShare();
            accountShare.AccountId = acc.Id;
            accountShare.AccountAccessLevel = 'Read';
            accountShare.OpportunityAccessLevel = 'Read';
            accountShare.UserOrGroupId = user.id;
            
            if(Schema.SObjectType.AccountShare.isCreateable()){ //replacing Object/Variable name
                List<AccountShare> securityMasterOrderList = new List<AccountShare>(); //replacing Object/Variable name
                securityMasterOrderList.add(accountShare); //replacing insert accountShare
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, securityMasterOrderList);
                insert securityDecision.getRecords();
                System.debug('Before Security Strip');
                System.debug(accountShare); //replacing insert accountShare
                System.debug('After Security Strip');
                System.debug(securityDecision.getRecords());
                securityMasterOrderList = securityDecision.getRecords(); //Reapply the ID to the List
                accountShare = securityMasterOrderList[0]; //replacing insert accountShare
            }
            
            //insert accountShare;



            if(acc.Account_Classification_TSYS__c==CORPORATE){
                // when Parent account is Corporate link associated account
                createAccountShareForAssociatedAccount(user,acc.Id);
            }

        
            
        } catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'createAccountShare', '');
            throw new AuraHandledException(e.getMessage());
        }
    }


    //Create Account Sharing
    public static void createloyaltyAccountShare(User user, Account acc) {
        try {
            AccountShare accountShare = new AccountShare();
            accountShare.AccountId = acc.Id;
            accountShare.AccountAccessLevel = 'Read';
            accountShare.OpportunityAccessLevel = 'Read';
            accountShare.UserOrGroupId = user.id;
            insert accountShare;
                      
        } catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'createAccountShare', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Create Account Sharing
    // I need this one for the MCF register - since in that context I dont have the accountId to pass
    public static void createAccountShare(User user, String cardNumber, String cardName) {
        try {
            List <Account> accountList = new List <Account> ();
            QueryEditor accountQueryResult = new QueryEditor('Account', ' WHERE CCAN__c = \'' + cardNumber + '\'');// Removed CardName for ALM 3196            accountList = (List <Account> ) accountQueryResult.ResultSet;
            
            if(accountList != null && accountList.size() > 0){
                createAccountShare(user, accountList[0]);
            }
        } catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'createAccountShare', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Create Account Sharing for Associated account to Link Cat Card Account  
    // 6/10/24 : made this from public to private : SV
    @TestVisible
    private static void createAccountShareForAssociatedAccount(User user, Id accountId) {
        result = new Map < Id, GC_CA_TreeStructureWrapper > ();
        childIdMap = new Map < Id, Id > ();
        allChildId = new List <Id> ();//contains all child Id of given account
        try {
            
            Map < Id, Account > accMap = new Map < Id, Account > ([SELECT Id, Name, CCAN__c, Outstanding_Balance__c, CurrencyIsoCode, Account_Classification_TSYS__c, Closed_TSYS__c FROM Account WHERE Id =: accountId]);
            
            if (!accMap.isEmpty()) {
                /*START  Cat Card functionality 23 MARCH 2021 */    
                String locale='';
                String userlocal=String.isNotBlank(user.Portal_Locale__c) ? user.Portal_Locale__c : user.LocaleSidKey;
                String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
                
                if(String.isNotBlank(userlocal)){
                    locale=userlocal;
                }
                else{
                    locale=currentLocale;
                }
                
                System.debug('locale>>> ' +locale);
                String countryCode = GC_Utility.getCountryCode(locale);
                TA_Country__c settings = getCountrySettings(countryCode);
                /*START  Cat Card functionality 23 MARCH 2021 */
                
                startFetchingAccountDetails(accMap, accountId, settings);
            }
            List<AccountShare> accAssociatedAccList=new List<AccountShare>();
            
            for(Id childAccid:allChildId){
                AccountShare accountShare = new AccountShare();
                accountShare.AccountId = childAccid;
                accountShare.AccountAccessLevel = 'Read';
                accountShare.OpportunityAccessLevel = 'Read';
                accountShare.UserOrGroupId = user.id;
                accAssociatedAccList.add(accountShare);
            }
            
            insert accAssociatedAccList;
        }catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'createAccountShareForAssociatedAccount', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // to get current user contry record
    public static TA_Country__c getCountrySettings(String countryName) {
        System.debug('countryName:' + countryName);
        TA_Country__c countrySettings = new TA_Country__c();
        
        try {
            List < TA_Country__c > countrySettingsList = new List < TA_Country__c > ();
            QueryEditor countryActivityQuery = new QueryEditor('TA_Country__c', ' where country_Code__c =  \'' + String.escapeSingleQuotes(countryName) + '\' OR Name = \'' + String.escapeSingleQuotes(countryName) + '\'');
            countrySettingsList = (List < TA_Country__c > ) countryActivityQuery.ResultSet;
            
            System.debug('countrySettingsList size ' + countrySettingsList);

            if (countrySettingsList.size() > 0) {
                countrySettings = countrySettingsList[0];
            }
            //System.debug('countrySettings##' + countrySettings); // this is annoying to see printed
            System.debug('countrySettings size ' + countrySettingsList.size());
            
            return countrySettings;
            
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getCountrySettings', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //validate Account for DB Source with country
    // 6/10/24 : This looks good , no Quries : SV
    public static Boolean isEligibleToLinkCatCard(TA_Country__c userSettings, Account acc) {
        try {
            if ((acc.Source__c != null && userSettings.Cat_Card_Source_DB__c != null &&
                 isListContains(userSettings.Cat_Card_Source_DB__c, acc.Source__c, ';'))) {
                     System.debug('Account is Eligible To LinkCatCard');
                     return true;
                 } else {
                     return false;
                 }
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isEligibleToLinkCatCard', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static GC_Utility.DetailedResponse isEligibleCatCreditAccount(
     List<Account> cpcAccList, String cpcAccNumber, String cpcAccName
    ){
      String userId = UserInfo.getUserId();
      User currentUser = [Select ID, Cat_Affiliation_Org_Code__c FROM USER WHERE Id =: userId LIMIT 1];
      string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
      TA_Country__c settings = GC_CA_Utility.getCountrySettings(currentusercountry);
      String SupportphoneNumber = settings.GC_RR_Cat_Vantage_Support_Phone_Number__c;

      try{
        // Check if the Cat Credit Number & Cat Credit Name are not empty
        if(!String.isBlank(cpcAccName) && !String.isBlank(cpcAccNumber)){
          // Trim all special caracters on the Cat Credit Number and Name and convert them to lowercase
          String cpcAccNumberNoCharacters = cpcAccNumber.replace('-', '').toLowerCase();
          String cpcAccNameNoCharacters = cpcAccName.replace('-', '').toLowerCase();
          Boolean isNACheck = GC_CP_Countries_Config__mdt.getInstance(currentusercountry).Is_North_America_Enabled__c;

          // Check if there's already an Account with the Number that we have
          List<Account> queryResult = new List<Account>();
          if(!isNACheck){
            queryResult = [
                SELECT Id, Name, RR_Loyalty_Account_ID__c, Account_Classification_TSYS__c, SOURCE__c
                FROM Account 
                WHERE AccountNumber =: cpcAccNumberNoCharacters 
                WITH SECURITY_ENFORCED 
                LIMIT 1
            ];
            } else {
            queryResult = [
                SELECT Id, Name, RR_Loyalty_Account_ID__c, Account_Classification_TSYS__c, SOURCE__c, Cat_Credit_Account_ID__c, RR_CCID__c
                FROM Account 
                WHERE VAN__c =: cpcAccNumberNoCharacters 
                AND recordType.DeveloperName = 'Virtual_Account_Type'
                AND Credit_Type__c = 'Misc. Prepaids'
                WITH SECURITY_ENFORCED 
                LIMIT 1
            ];
                try{
                    if((currentUser.Cat_Affiliation_Org_Code__c != null && currentUser.Cat_Affiliation_Org_Code__c != queryResult[0].RR_CCID__c)  || queryResult[0].Cat_Credit_Account_ID__c == null){
                        return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                    }
                } catch(Exception e){
                    return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                }
            }

          // Fill Account list parameter
          cpcAccList.addAll(queryResult);
          // Check if the CPC Account that the User is trying to link exist
          if(queryResult.size() > 0){
            String cpcAccountSource = '';
            String cpcAccountCountry = '';
            if(isNACheck){
                cpcAccountSource = queryResult[0].SOURCE__c;//TSYS_VPP_US
                cpcAccountCountry = cpcAccountSource.right(2);
            } else {
                cpcAccountSource = queryResult[0].SOURCE__c;
                cpcAccountCountry = cpcAccountSource.substringBefore('_');
            }
            // Check if the CPC Account is linked to a CVR Account
            if(queryResult[0].RR_Loyalty_Account_ID__c != null){
              
              // If it's linked, we need to check if the CVR Account is shared
              String contactId = [SELECT Id, ContactId FROM User WHERE id =: userId WITH USER_MODE LIMIT 1].ContactId;
              //Id CatCreditAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();
              Id cvrAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
              List<AccountContactRelation> cvrAccountToQuery = new List<AccountContactRelation>();
              cvrAccountToQuery = [
                SELECT Id,AccountId, Account.recordtypeid, ContactId
                FROM AccountContactRelation
                WHERE ContactId =: contactId AND (Account.recordtypeid =: cvrAccountRecordTypeId)
                WITH USER_MODE
                ORDER By Account.recordtype.developername DESC
              ];

              Boolean cvrLinkedButNotShared = !(cvrAccountToQuery.size() > 0);

              // If it's not shared we return our error label
              if(cvrLinkedButNotShared){
                return initialiseResponse(false, Label.GC_CA_CatCreditsAccAssociatedToCVRLabel);
              }
              // If it's shared we return success and we can proceed with the linking process
              else{
                if(currentusercountry == cpcAccountCountry){
                    String sfName = queryResult[0].Name;
                    String vName = cpcAccName;
                    sfName = sfName.replaceAll('[^a-zA-Z0-9]+', '');
                    vName = vName.replaceAll('[^a-zA-Z0-9]+', '');
                    
                    List<MCF_Setting__mdt> mcfSettinglst = [SELECT Id,MasterLabel,value__c from MCF_Setting__mdt where MasterLabel='Matching Percent'];
                    Decimal matchVal = 0.0;
                    if(!mcfSettinglst.isEmpty()) {
                        matchVal = (mcfSettinglst[0].value__c);
                    }
                    
                    Integer lenToComp = ((sfName.length())*matchVal).round().intValue();
                    
                    sfName = sfName.substring(0, lenToComp);

                    if(vName.length() >= lenToComp){  
                        vName = vName.substring(0, lenToComp);
                    }else{ 
                        return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                    }
                    
                    if( !sfName.containsIgnoreCase(vName) ){
                    //The user didnt provide an accurate account name
                        return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                    }
                    //code added for Alm 3196 Ends
                    //returns true as eligible to add sharing
                    return initialiseResponse(true, '');
                }
                else{
                    return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                }

              }
            }else{
                if(currentusercountry == cpcAccountCountry){
                    String sfName = queryResult[0].Name;
                    String vName = cpcAccName;
                    sfName = sfName.replaceAll('[^a-zA-Z0-9]+', '');
                    vName = vName.replaceAll('[^a-zA-Z0-9]+', '');
                    
                    List<MCF_Setting__mdt> mcfSettinglst = [SELECT Id,MasterLabel,value__c from MCF_Setting__mdt where MasterLabel='Matching Percent'];
                    Decimal matchVal = 0.0;
                    if(!mcfSettinglst.isEmpty()) {
                    matchVal = (mcfSettinglst[0].value__c);
                    }
                    
                    Integer lenToComp = ((sfName.length())*matchVal).round().intValue();
                    
                    sfName = sfName.substring(0, lenToComp);

                    if(vName.length() >= lenToComp){  
                        vName = vName.substring(0, lenToComp);
                    }else{ 
                        return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                    }
                    
                    if( !sfName.containsIgnoreCase(vName) ){
                    //The user didnt provide an accurate account name
                        return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                    }
                    //code added for Alm 3196 Ends
                    //returns true as eligible to add sharing
                    return initialiseResponse(true, '');
                }
                else{
                    return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
                }
            }
          }
        }
        // If the CPC Account doesn't exist we return an error label
        return initialiseResponse(false, String.format(Label.GC_CP_CatCredits_ErrorLink, new List<String>{SupportphoneNumber}));
      }
      catch (Exception e) {
        System.debug(Logginglevel.ERROR, e.getMessage());
        throw new AuraHandledException(e.getMessage());
      }
    }
    
    // 6/10/24 : this is called from 2 places (GC_SelfRegisterController,GC_CA_LinkCatCardController) and return type is a wrapper and no senstivie data : SV
    public static GC_Utility.DetailedResponse isEligibleCommercialAccount(
        List < Account > accList, String cardNumber, String cardName, Boolean authorized, String locale) {
            try {
                List < Account > accListData = new List < Account > ();
                String countryCode = GC_Utility.getCountryCode(locale);
                TA_Country__c settings = getCountrySettings(countryCode);
                
                if (!String.isblank(cardNumber) && !String.isblank(cardName)) {
                    /* remove with ALM3196
                    //Convert Card Name to Uppercase
                    String cardNameinUpperCase = cardName.toUpperCase().trim();
                    
                    //remove dash(-) and space(' ') from card number
                    String cardNumberWithoutChar = cardNumber.replace('-', '');
                    */
                    String cardNumberWithoutChar = cardNumber.replace('-', '');
                    // This method checks if the logged in user already has access to Account.
                    // QueryEditor accountQueryResult = new QueryEditor('Account', ' where CCAN__c =  \'' + cardNumberWithoutChar + '\' AND Name Like \'%' + cardNameinUpperCase + '%\'');
                    QueryEditor accountQueryResult = new QueryEditor('Account', ' where CCAN__c = \'' + cardNumberWithoutChar + '\'');
                    accListData = (List < Account > ) accountQueryResult.ResultSet;
                    accList.addAll(accListData);
                    if (accList.isEmpty()) {
                        return initialiseResponse(false, Label.GC_CA_AccountNotFound + ' ' + settings.GC_CA_Commercial_Account_Phone__c);
                    } else if (!accList.isEmpty()) { // This condition checks if Account is present or not.
                        if (accList[0].Legal__c) {
                            return initialiseResponse(false, Label.GC_CA_AccountNotLegal);
                        }
                        if (accList[0].Credit_Revoked_TSYS__c) {
                            return initialiseResponse(false, Label.GC_CA_AccountCreditRevoked);
                        }
                        /* GCCA ALM 32. 
                         * if(accList[0].Closed_TSYS__c) {
                         *  return initialiseResponse(false, Label.GC_CA_AccountClosedStatus);
                        }*/
                        // check country db source 
                        if (!isEligibleToLinkCatCard(settings, accList[0])) {
                            //return initialiseResponse(false, 'Not eligible account modify this one -- SM');
                            return initialiseResponse(false, Label.GC_CA_NotRegisterToCountry);
                        }
                        // check account Cust_Type_of_Business__c
                        if (accList[0].Cust_Type_of_Business__c != 'C' && accList[0].Cust_Type_of_Business__c != 'F') {
                            return initialiseResponse(false, Label.GC_CA_NotEligible);
                        }
                        if (!isAccountValid(accList, settings)) {
                            //Bad Account, Invalid 
                            return initialiseResponse(false, Label.GC_CA_BadAccount + ' ' + settings.GC_CA_Commercial_Account_Phone__c);
                        }
                                                // check the user-provided name matches // code added for Alm 3196 start Aug 2021
                        String sfName = accList[0].name;
                        String vName = cardName;
                        sfName = sfName.replaceAll('[^a-zA-Z0-9]+', '');
                        vName = vName.replaceAll('[^a-zA-Z0-9]+', '');
                        
                        List<MCF_Setting__mdt> mcfSettinglst = [SELECT Id,MasterLabel,value__c from MCF_Setting__mdt where MasterLabel='Matching Percent'];
                        Decimal matchVal = 0.0;
                        if(!mcfSettinglst.isEmpty()) {
                            matchVal = (mcfSettinglst[0].value__c);
                        }
                        
                        Integer lenToComp = ((sfName.length())*matchVal).round().intValue();
                        
                        //Decimal lenOfSFName = ((sfName.length())*matchVal).round();
                        sfName = sfName.substring(0, lenToComp);
                        //vName = vName.substring(0, lenToComp);

                        if(vName.length() >= lenToComp){
                            
                            vName = vName.substring(0, lenToComp);
                        }else{ 
                            return initialiseResponse(false, Label.GC_CA_Not_Matching_Account);
                        }
                        
                        if( !sfName.containsIgnoreCase(vName) ){
                            
                            //The user didnt provide an accurate account name
                            return initialiseResponse(false, Label.GC_CA_Not_Matching_Account);
                        }
                        //code added for Alm 3196 Ends
                        //returns true as eligible to add sharing
                        return initialiseResponse(true, Label.GC_CA_CardLinkSuccess);
                    }
                }
                
                return initialiseResponse(false, Label.GC_CA_InvalidAccount);
            } catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                logError(e, 'isEligibleCommercialAccount', '');
                throw new AuraHandledException(e.getMessage());
            }
            
        }
    
    // 6/10/24 :  return type is a wrapper and no senstivie data : SV

        public static GC_Utility.DetailedResponse isEligibleCatVantageAccount(
            List < Account > accList, String cardNumber, Boolean authorized, String locale) {
                try {
                    List < Account > accListData = new List < Account > ();
                    String countryCode = GC_Utility.getCountryCode(locale);
                    TA_Country__c settings = getCountrySettings(countryCode);

                    String CatAffliationOrgCode = GC_RR_LinkVantageController.getCCID();
                    System.debug('You 123 CatAffliationOrgCode' + CatAffliationOrgCode);
                    
                    if (!String.isblank(cardNumber)) {
                       
                        String cardNumberWithoutChar = cardNumber.replace('-', '');
                        String provideAccessCustomLabel = getCantProvideAccessCustomLabel();
                        // This method checks if the logged in user already has access to Account.
                        QueryEditor accountQueryResult = new QueryEditor('Account', ' where AccountNumber = \'' + cardNumberWithoutChar + '\'');
                        accListData = (List < Account > ) accountQueryResult.ResultSet;
                        accList.addAll(accListData);

                        if (accList.isEmpty()) {
                            return initialiseResponse(false, provideAccessCustomLabel); //update to loayalty phone
                         } else if (!accList.isEmpty()) { // This condition checks if Account is present or not.
                            // check country db source 
                            if (!isEligibleTomanageVatvantage(settings, accList[0])) {
                                return initialiseResponse(false, provideAccessCustomLabel);
                                }
                            if(accList[0].RR_Loyalty_Account_Status__c == 'Inactive'){
                                return initialiseResponse(false, Label.GC_RR_AccountNotEligible);
                           }
                           if (accList[0].RR_CCID__c  != CatAffliationOrgCode){
                            return initialiseResponse(false, provideAccessCustomLabel);
                           }
                           return initialiseResponse(true, Label.GC_RR_AccountLinkedSuccessfully);
                       }
                     }
                    return initialiseResponse(false, Label.GC_CA_InvalidAccount);
                } catch (Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    logError(e, 'isEligibleCatVantageAccount', '');
                    throw new AuraHandledException(e.getMessage());
                }
                
            }
      //validate Account for DB Source with country
      // 6/10/24 :   no Queries or logic that causes issue : SV
      public static Boolean isEligibleTomanageVatvantage(TA_Country__c userSettings, Account acc) {
        try {
            if ((acc.Source__c != null && userSettings.GC_RR_Source_DB__c != null &&
                 isListContains(userSettings.GC_RR_Source_DB__c, acc.Source__c, ';'))) {
                     System.debug('Account is Eligible To LinkCatVantage');
                     return true;
                 } else {
                     return false;
                 }
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isEligibleTomanageVatvantage', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    // 6/10/24 : There are quires in this . If possible can be moved to different class  : SV
    @Future(callout=true)
        public static void  autoshareloyaltyaccount(){

        List<User> usrlst = New List<User>();


        List<AccountContactRelation> LoyaltyAccountContactList = New List<AccountContactRelation>();
        List<Account> AccountList = New List<Account>();


        List<AccountContactRelation> CommericalAccountContactList = New List<AccountContactRelation>();
        List<Account> CommericalAccountList = New List<Account>();

        List<Account> tobesharedloyaltyaccList = new List<Account>();

        String portalcountry='';
        String CCID;

       String owningPartyNumber; //dealercode
       String adminCatrecid;  //MCF login intergation user catrec id
       String loggedinUserCatrecid; //logged in User Catrecid
       String customerPartyNumber; //CCID of the loyalty account or Cat Card account
       String FederationIdentifier;

        Id contactId;
        String StatusResult;

        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        if(isSandBox){
            adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').Non_Prod_Value__c;   //MCF login intergation user catrec id
        }
        else{
            adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;
        }

        User currentUser = new User();
        currentUser.Id = UserInfo.getUserId();

        //system.debug(currentUser + 'currentUser');

      Id usrid=UserInfo.getUserId() ;
        usrlst=[SELECT Id, Name,CCID__c,Cat_Affiliation_Org_Code__c,FederationIdentifier,Portal_Country__c,ContactId FROM User WHERE id =:usrid];
        if(usrlst!=null)
        {
              portalcountry=usrlst[0].Portal_Country__c;
              CCID=usrlst[0].Cat_Affiliation_Org_Code__c;
              contactId=usrlst[0].ContactId;
              FederationIdentifier = usrlst[0].FederationIdentifier;
              
        }

        TA_Country__c settings = GC_CA_Utility.getCountrySettings(portalcountry);
        system.debug(settings + 'settings');
        system.debug(settings.GC_RR_Source_DB__c + 'settings.GC_RR_Source_DB__c');

        
        Id LoyaltyAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();

        system.debug(LoyaltyAccountRecordTypeId + 'LoyaltyAccountRecordTypeId');



        Id commercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();

        system.debug(commercialAccountRecordTypeId + 'commercialAccountRecordTypeId');

        LoyaltyAccountContactList=[select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId =:contactId and Account.recordtypeid =:LoyaltyAccountRecordTypeId];
        //select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId = '0030400000VU1g2' and Account.recordtypeid = '01204000000Hi8KAAS'

        //system.debug(LoyaltyAccountContactList + 'LoyaltyAccountContactList');

        if(LoyaltyAccountContactList.size() > 0 ) {
             AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c,recordtype.name from Account where Id=:LoyaltyAccountContactList[0].AccountId AND recordtype.name ='Loyalty Account Type' AND SOURCE__c=: settings.GC_RR_Source_DB__c ];
             if(AccountList!=null)
               {
                if(AccountList[0].RR_Loyalty_Account_Status__c=='Active'){
                    StatusResult= 'Active';
                }
                else if(AccountList[0].RR_Loyalty_Account_Status__c=='Inactive'){
                    StatusResult= 'Inactive';
                }
              }
          
        } else{

            CommericalAccountContactList=[select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId =:contactId and Account.recordtypeid =:commercialAccountRecordTypeId];
            //select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId = '0030400000VU1g2' and Account.recordtypeid = '012F0000000qIXhIAM'
            //system.debug(CommericalAccountContactList + 'CommericalAccountContactList');

            if(CommericalAccountContactList!=null) {

                CommericalAccountList=[Select Id,Name,SOURCE__c,Account_Classification_TSYS__c,Dealer_Code_del__c, RR_Loyalty_Account_ID__c,RR_CCID__c,recordtype.name from Account where Id=:CommericalAccountContactList[0].AccountId AND SOURCE__c=: settings.Cat_Card_Source_DB__c]; //AND recordtype.name ='Commerical Account Type' AND SOURCE__c=: settings.Cat_Card_Source_DB__c  refine the query later
                //system.debug(CommericalAccountList + 'CommericalAccountList');

                if(CommericalAccountList!=null)
                {
                    //refine the logic later to remove the CCID
                    if(CommericalAccountList[0].RR_Loyalty_Account_ID__c != null){ 

                        if(CCID != null){                   

                        if(CommericalAccountList[0].RR_CCID__c == CCID ){

                            tobesharedloyaltyaccList = [Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c,recordtype.name from Account where Id=:CommericalAccountList[0].RR_Loyalty_Account_ID__c AND recordtype.name ='Loyalty Account Type' AND SOURCE__c=: settings.GC_RR_Source_DB__c ];

                            //system.debug(tobesharedloyaltyaccList + 'tobesharedloyaltyaccList');
    
                            owningPartyNumber = CommericalAccountList[0].Dealer_Code_del__c;
                            customerPartyNumber = CommericalAccountList[0].RR_CCID__c;
                            //adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;   //MCF login intergation user catrec id
                            loggedinUserCatrecid = FederationIdentifier;
    
    
                         //start webservice to assoicate the USer catreci id to the CCID
                         system.debug( 'Enterning the Webservice 1 ');

    
                          UserIdentityManagement(owningPartyNumber, adminCatrecid, loggedinUserCatrecid, customerPartyNumber);

                          system.debug( 'Enterning the Webservice 2');
    
    
                          /// Add Sharing
    
                            GC_CA_Utility.createloyaltyAccountShare(currentUser, tobesharedloyaltyaccList[0]);   
    
    
    
                              //this is used to add account to AccountContactRelationship on contact
                              if(!tobesharedloyaltyaccList.isEmpty() && tobesharedloyaltyaccList!=null){
    
                                GC_CA_Utility.addloyaltyAccountToAccountContactRelationship(tobesharedloyaltyaccList[0].Id);  
    
                                //start webservice to assoicate the USer catreci id to the CCID
                            }

                        } 
                    } else {

                        tobesharedloyaltyaccList = [Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c,recordtype.name from Account where Id=:CommericalAccountList[0].RR_Loyalty_Account_ID__c AND recordtype.name ='Loyalty Account Type' AND SOURCE__c=: settings.GC_RR_Source_DB__c ];

                        //system.debug(tobesharedloyaltyaccList + 'tobesharedloyaltyaccList');

                        owningPartyNumber = CommericalAccountList[0].Dealer_Code_del__c;
                        customerPartyNumber = CommericalAccountList[0].RR_CCID__c;
                        //adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;   //MCF login intergation user catrec id
                        loggedinUserCatrecid = FederationIdentifier;


                     //start webservice to assoicate the USer catreci id to the CCID

                     system.debug( 'Enterning the Webservice 1 ');
    
                     UserIdentityManagement(owningPartyNumber, adminCatrecid, loggedinUserCatrecid, customerPartyNumber);

                     system.debug( 'Enterning the Webservice 2');

                      /// Add Sharing

                        GC_CA_Utility.createloyaltyAccountShare(currentUser, tobesharedloyaltyaccList[0]);   



                          //this is used to add account to AccountContactRelationship on contact
                          if(!tobesharedloyaltyaccList.isEmpty() && tobesharedloyaltyaccList!=null){

                            GC_CA_Utility.addloyaltyAccountToAccountContactRelationship(tobesharedloyaltyaccList[0].Id);  

                            //start webservice to assoicate the USer catreci id to the CCID
                        }

                    }

                    }

                }

            }

        }
    }
 // 6/10/24 : Need to verify is AuraEnabled is needed here as it is being called from another method directly : SV
  
    public static GC_RR_Web_UserIdentityManagement_API.WebResponse UserIdentityManagement (String customerPartyNumber, String owningPartyNumber, String adminCatrecid, String loggedinUserCatrecid){
     
        system.debug( 'Enterning the procesisng 2');

        System.debug('owningPartyNumber: '+owningPartyNumber); 


        try{ 

            GC_RR_Web_UserIdentityManagement_API.WebResponse response;
            response = GC_RR_Web_UserIdentityManagement_API.UserIdentityManagementAPI(owningPartyNumber, adminCatrecid, loggedinUserCatrecid, customerPartyNumber);

            //system.debug(' UserIdentityManagementAPI response'+response);

            return response;
        }
        catch(Exception e)
        {
            System.debug(Logginglevel.ERROR, e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }



    // 6/10/24 : This method looks good : SV
    public static GC_Utility.DetailedResponse initialiseResponse(Boolean isSuccess, String msg) {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response.isSuccess = isSuccess;
        response.message = msg;
        return response;
    }
    
    //used to compare fields
    // 6/10/24 : This method looks good : SV
    public static Boolean isListContains(String listOfItemsString, String compareItem, String splitItem) {
        System.debug('listOfItemsString:' + listOfItemsString);
        System.debug('compareItem:' + compareItem);
        
        listOfItemsString = '' + listOfItemsString; // prevent null issues
        
        if (String.isEmpty(compareItem)) {
            return false;
        }
        
        list < String > listOfItems = listOfItemsString.split(splitItem);
        
        for (String str: listOfItems) {
            if (str.trim().contains(compareItem)) {
                return true;
            }
        }
        return false;
    }
    
    //to update nickname without sharing
    // 6/10/24 : Check if this method can be moved to with sharing as Account is already shared with logged in user : SV
    /*51624 - Noticed that this method is being referenced in Gc_CA_AccountSummaryCatCardDashboard.js, GC_CA_AccountSummaryCatCardTest.cls.
    //But in LWC Gc_CA_AccountSummaryCatCardDashboard.html this method (saveNickName) calling component is commented. So we no longer needed this method. We can comment out in test class as well.
    public static void updateNickName(String accId, String nickName) {
        List<Account> accList=new List<Account>();
        try {
            if(accId!=null){
                String queryFields = ' Id, GC_CA_MCF_Custom_Title__c ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+ accId +'\'','Select ', queryFields);
                accList=(List<Account> ) queryAccResult.ResultSet;
                for (Account acc: accList) {
                    acc.Id = accId;
                    acc.GC_CA_MCF_Custom_Title__c = nickName;
                }
                update accList;
            }
            
        } catch (Exception e) {
            System.debug('In  catch');
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'updateNickName', '');
            throw new AuraHandledException(e.getMessage());
        }
    }*/
    
    // Start code for account Hierarchy
    // 6/10/24 : Does this needs to be moved to withsharing as accounts needs to be shared : SV
    public static List < GC_CA_TreeStructureWrapper > getAccountsHierarchy(String accId) {
        result = new Map < Id, GC_CA_TreeStructureWrapper > ();
        childIdMap = new Map < Id, Id > ();
        allChildId = new List <Id> ();
        try{
            /*START  Cat Card 23 MARCH 2021 */
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            String countryCode = GC_Utility.getCountryCode(currentLocale);
            TA_Country__c settings = getCountrySettings(countryCode);
            /*END  Cat Card 23 MARCH 2021 */
            Map < Id, Account > accMap = new Map < Id, Account > ([SELECT Id, Name, CCAN__c, Outstanding_Balance__c, CurrencyIsoCode, Account_Classification_TSYS__c, Closed_TSYS__c, Cust_Type_of_Business__c, Credit_Revoked_TSYS__c, Legal__c, status__c, Source__c   FROM Account WHERE Id =: accId WITH USER_MODE]);//51624 WITH User Mode
            
            if (!accMap.isEmpty()) {
                startFetchingAccountDetails(accMap, accId, settings);
            }
            System.debug('JSON.serialize(result)');
            System.debug(JSON.serialize(result));
            
            return result.values();
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getAccountsHierarchy', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // Recursion method to get all levels of accounts 
    // 6/10/24 : this is using wihout sharing as user might not have access to all the accounts needed to show in hirarchey : SV
    private static List < GC_CA_TreeStructureWrapper > startFetchingAccountDetails(Map < Id, Account > accMap, String ParentAccId, TA_Country__c settings) {
        try{
            Map <Id, Account> allChildAccountData=new Map <Id, Account>();
            Map < Id, GC_CA_TreeStructureWrapper > parentStructure = gatherAllAccountInformation(accMap, ParentAccId); 
            /*
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            String countryCode = GC_Utility.getCountryCode(locale);
            TA_Country__c settings = getCountrySettings(countryCode);
            */
            if (result == null || result.isEmpty()) {
                result.putAll(parentStructure);
            }
            Map < Id, Account > childMap = new Map < Id, Account > ([SELECT Id, Name, CCAN__c, Outstanding_Balance__c, CurrencyIsoCode, Account_Classification_TSYS__c, Closed_TSYS__c, ParentId, Cust_Type_of_Business__c, Credit_Revoked_TSYS__c, Legal__c, status__c, Source__c   FROM Account WHERE ParentId =: accMap.keySet()
                                                                     ORDER BY Account_Classification_TSYS__c desc, Name ]);
            if (childMap != null && !childMap.isEmpty() && childMap.size() > 0) {
                Map < Id, Id > accChildIdMap = new Map < Id, Id > ();
                for (Id childAccountId: childMap.keySet()) {
                    Account child = childMap.get(childAccountId);
                    childIdMap.put(child.Id, child.ParentId);
                    allChildAccountData.put(child.Id,child);
                }
                System.debug('checking child map---'+childIdMap);
                //run this method recursively to get all child levels.
                List < GC_CA_TreeStructureWrapper > childStructure = startFetchingAccountDetails(childMap, ParentAccId, settings);
                if (childStructure != null && !childStructure.isEmpty() && childStructure.size() > 0) {
                    for (GC_CA_TreeStructureWrapper child: childStructure) {
                        System.debug('checking parent map---'+childIdMap.get(child.name)+'--child name--'+child.name);
                        if (childIdMap != null && childIdMap.containsKey(child.name) && parentStructure !=null && parentStructure.containsKey(childIdMap.get(child.name))) {
                            GC_CA_TreeStructureWrapper parent = parentStructure.get(childIdMap.get(child.name));
                            parent.items.add(child);
                            System.debug('childIdMap');
                            System.debug(childIdMap);
                            Account acc=allChildAccountData.get(child.Name); 
                            List<Account> accList=new List<Account>();
                            accList.add(acc);
                            if(acc.Account_Classification_TSYS__c==SUBACCOUNT ||acc.Account_Classification_TSYS__c==FOACCOUNT){
                                if(accList[0].Cust_Type_of_Business__c == 'C' || accList[0].Cust_Type_of_Business__c == 'F'){
                                    /* GCCA ALM 32. 
                                    remvoved && !accList[0].Closed_TSYS__c from if condition on 509, Amit Behere
                                    */
                                    
                                    if (isAccountValid(accList, settings) && isEligibleToLinkCatCard(settings, accList[0]) && !accList[0].Legal__c && !accList[0].Credit_Revoked_TSYS__c){ 
                                        allChildId.add(child.Name);//adding all child account id 
                                        System.debug('Acc '+child.Name);
                                    }
                                    
                                }
                                
                            }
                            accList.clear();
                        }
                    }
                }
            }
            return parentStructure.values();
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'startFetchingAccountDetails', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // Method to gather all information for all accounts recieved
    // 6/10/24 : dont have any queries and forming Map structure, should be good : SV
    private static Map < Id, GC_CA_TreeStructureWrapper > gatherAllAccountInformation(Map < Id, Account > accMap, String ParentAccId) {
        String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
        String countryCode = GC_Utility.getCountryCode(currentLocale);
        TA_Country__c settings = getCountrySettings(countryCode);
        Map < Id, GC_CA_TreeStructureWrapper > result = new Map < Id, GC_CA_TreeStructureWrapper > ();
        try{
            for (Id accountId: accMap.keySet()) {
                Account acc = accMap.get(accountId);
                String currentBalance = Label.GC_CA_CurrentBalance;
                Decimal outstandingBalance = 0.00;
                String corporateAcc = Label.GC_POS_CorpAccount; //added for 48220
                String individualAcc = Label.GC_Individual_Account;//added for 48220
                String subAccountLabel = Label.GC_POS_SubAccount;
                string accountType = '';
                if (acc.Outstanding_Balance__c == null) {
                        outstandingBalance = 0.00;
                    } else {
                    outstandingBalance = acc.Outstanding_Balance__c;
                }
                if(acc.Account_Classification_TSYS__c == CORPORATE){
                    accountType = corporateAcc;
                }else if(acc.Account_Classification_TSYS__c == FOACCOUNT || acc.Account_Classification_TSYS__c == SUBACCOUNT){
                    accountType = subAccountLabel;
                }else if(acc.Account_Classification_TSYS__c == INDIVIDUALACCOUNT){
                    accountType = individualAcc;
                }
                //String ParentAccId='0012i00000VkEdjAAF';
                GC_CA_TreeStructureWrapper accStructure;
                if(settings.New_Cat_Card_Summary_View__c == false){ //check if NewView not enabled then show Current Balance )
                    if (acc.Id == ParentAccId) { // for expanding parent account
                        accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4), ' ', accountId, currentBalance + ' - ' + acc.CurrencyIsoCode + ' ' + outstandingBalance, true, false, false, null);
                    } else {
                        if (acc.Account_Classification_TSYS__c == INDIVIDUALACCOUNT && acc.Closed_TSYS__c == false) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4),' ', accountId, '', false, true, false, null);
                        } else if ((acc.Account_Classification_TSYS__c == FOACCOUNT || acc.Account_Classification_TSYS__c == SUBACCOUNT) && acc.Closed_TSYS__c == false) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4), ' ', accountId, currentBalance + ' - ' + acc.CurrencyIsoCode + ' ' + outstandingBalance, false, false, false, null);
                        }
                        
                        if (acc.Account_Classification_TSYS__c == INDIVIDUALACCOUNT && acc.Closed_TSYS__c == true) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4),' ', accountId, '', false, false, true, null);
                        } else if ((acc.Account_Classification_TSYS__c == FOACCOUNT || acc.Account_Classification_TSYS__c == SUBACCOUNT) && acc.Closed_TSYS__c == true) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4),' ', accountId, currentBalance + ' - ' + acc.CurrencyIsoCode + ' ' + outstandingBalance, false, false, true, null);
                        }
                    }
                    if(accStructure != null)
                        result.put(accountId, accStructure);
                }
                //If the NewView Enable for the country then show account classification 48220-Added complete else portion
                //Checking only for the Individual accounts because Mexico Country does not have Sub-Accounts.
                else{ 
                    if (acc.Id == ParentAccId) { 
                        accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4),acc.CCAN__C, accountId, accountType, true, false, false, null);
                    } else {
                        if (acc.Account_Classification_TSYS__c == INDIVIDUALACCOUNT && acc.Closed_TSYS__c == false) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4), acc.CCAN__C, accountId, accountType, false, true, false, null);
                        } else if ((acc.Account_Classification_TSYS__c == FOACCOUNT || acc.Account_Classification_TSYS__c == SUBACCOUNT) && acc.Closed_TSYS__c == false) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4), acc.CCAN__C, accountId, accountType, false, false, false, null);
                        }
                        if (acc.Account_Classification_TSYS__c == INDIVIDUALACCOUNT && acc.Closed_TSYS__c == true) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4), acc.CCAN__C, accountId, accountType, false, false, true, null);
                        } else if ((acc.Account_Classification_TSYS__c == FOACCOUNT || acc.Account_Classification_TSYS__c == SUBACCOUNT) && acc.Closed_TSYS__c == true) {
                            accStructure = new GC_CA_TreeStructureWrapper(acc.name + ' - ' + acc.CCAN__c.right(4), acc.CCAN__C, accountId, accountType, false, false, true, null);
                        }
                        // check condition for virtual accounts
                        if(accStructure != null){
                            accStructure.disabled = true;
                            accStructure.expanded = true;
                        }
                        
                    }
                    if(accStructure != null)
                        result.put(accountId, accStructure);
                }// End else portion for NewView 48220
            }
            return result;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'gatherAllAccountInformation', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    // End code for account Hierarchy
    
    //to get last 4 digit of card number
    // 6/10/24: this is using wihout sharing as user might not have access to all the accounts needed to show in hirarchey : SV
    public static String accountCardNumberFourDigit(String accId) {
        List<Account> lstAccount=new List<Account>();
        String lastFourDigit='';
        try {
            if(accId!=null){
                //51624 - Commented out following as we are querying specific fields and no need of dynamic query. Also added new logic to query accounts with user mode security enforced.
                /*String queryFields = ' Id, CCAN__c ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+ accId +'\'','Select ', queryFields);
                lstAccount=(List<Account> ) queryAccResult.ResultSet;*/
                lstAccount = [SELECT Id, CCAN__c FROM Account WHERE Id =: accId WITH USER_MODE];
                if(lstAccount.size()>0){
                    lastFourDigit = lstAccount.get(0).CCAN__c.right(4);
                }
            }
            return lastFourDigit;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'accountCardNumberFourDigit', '');
            throw new AuraHandledException(Label.GP_Unable_to_process);//51624
        }
    }

    //to get Account Source
    // 6/10/24 : This is referenced in GC_CA_BankInfoController and that needs to be with sharing(Team WW) : SV
    public static String accountSource(String accId) {
        List<Account> lstAccount=new List<Account>();
        String accSourceDb='';
        try {
            if(accId!=null){
                String queryFields = ' Id, CCAN__c, SOURCE__c ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+ accId +'\'','Select ', queryFields);
                lstAccount=(List<Account> ) queryAccResult.ResultSet;
                accSourceDb =lstAccount[0].SOURCE__c;
            }
            system.debug(accSourceDb + 'accSourceDb 566');

            return accSourceDb;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'accountSource', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //to update Certificate Email Status field value on Resend button.
    // 6/10/24 : referenced in GC_CA_RewardRedeemController and that class needs to be updated to with sharing : SV
    public static void updateCertificateEmailStatus(String accId, String status) {
        List<Account> accList=new List<Account>();
        try {
            if(accId!=null){
                String queryFields = ' Id, GC_CA_Email_Certificate_Status__c ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+ accId +'\'','Select ', queryFields);
                accList=(List<Account> ) queryAccResult.ResultSet;
                for (Account acc: accList) {
                    acc.Id = accId;
                    acc.GC_CA_Email_Certificate_Status__c = status;
                }
                update accList;  
            }
            
        } catch (Exception e) {
            System.debug('In  catch');
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'updateCertificateEmailStatus', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //to get the Corporate account assocoated Contact
    // 6/10/24 : referenced in GC_CA_RewardRedeemController and that class needs to be updated to with sharing : SV
    public static List<Contact> getAssociateContact(String accId) {
        List<Contact> contList=new List<Contact>();
        try {
            if(accId!=null){
                //QueryEditor queryConResult = new QueryEditor('Contact', 'where AccountId=\''+accId+'\' and Role__c =\''+REWARDS+'\' LIMIT 1');
               // List<Contact> lstContacts=(List<Contact> ) queryConResult.ResultSet;
               contList=[SELECT AccountId, Name, Email, Role__c FROM Contact where AccountId=: accId and Role__c=: REWARDS];   
            }
            return contList;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getAssociateContact', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    


  //get Al Virtual Account Associated With Parent Account
  // 6/10/24 : referenced in GC_CA_RewardRedeemController and that class needs to be updated to with sharing : SV
     // Need to remove AuraEnabled as this is being called from auraEnabled method (revist): SV
    public static List<Account> getAllVirtualAccount(String accId){
        try{
            List<Account> lstAccount=new List<Account>();
            QueryEditor accountQueryResult = new QueryEditor('Account', ' where ParentId=\''+accId+ '\' AND recordTypeId= \'' + VIRTUAL_ACCOUNT_TYPE_Id + '\'');
            lstAccount=(List<Account>) accountQueryResult.ResultSet;  
            return lstAccount;
            
         }catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAllVirtualAccount','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023

    //Update Contact's Account with given Account //Added new method updateContactsAccount() on 02 June 2021 by Amit Behere
    // 6/10/24 : this method is not used anywhere, can be removed (revisit) : SV
    public static void updateContactsAccount(Account acc){
      Id currentcontactid = GC_Utility.currentUser.ContactId;
      updateContact(currentcontactid);
        try{
    //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023

            Contact currentContact = new Contact(
                Id = GC_Utility.currentUser.ContactId,
                AccountId = acc.Id
            );
            //update currentContact; //18644
        }catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateContactsAccount','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
   
    //this is used to add account to AccountContactRelationship on contact
    // 6/10/24 : This method is used in several classes and some of the classes that are calling this are without Sharing classes, those needs to be revisted. : SV
    public static void addAccountToAccountContactRelationship(String accId){
        Id currentcontactid = GC_Utility.currentUser.ContactId;
        updateContact(currentcontactid);

        system.debug(currentcontactid + '******currentcontactid');

        try{
            List<AccountContactRelation> accountContactRelationList=new List<AccountContactRelation>();
            QueryEditor accountQueryResult = new QueryEditor('AccountContactRelation', ' WHERE AccountId=\''+accId+ '\' AND ContactId= \'' + GC_Utility.currentUser.ContactId + '\'');
            accountContactRelationList=(List<AccountContactRelation>) accountQueryResult.ResultSet;  
            if(accountContactRelationList.isEmpty()){
                AccountContactRelation accountContRelationObj = new AccountContactRelation(AccountId = accId, ContactId = GC_Utility.currentUser.ContactId);
                insert accountContRelationObj;
            }
        }catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'addAccountToAccountContactRelationship','');
            throw new AuraHandledException(e.getMessage());
        }
    }


    //this is used to add account to AccountContactRelationship on contact
    public static void addloyaltyAccountToAccountContactRelationship(String accId){
        Id currentcontactid = GC_Utility.currentUser.ContactId;

        system.debug(currentcontactid + '******currentcontactid');

        try{
            List<AccountContactRelation> accountContactRelationList=new List<AccountContactRelation>();
            QueryEditor accountQueryResult = new QueryEditor('AccountContactRelation', ' WHERE AccountId=\''+accId+ '\' AND ContactId= \'' + GC_Utility.currentUser.ContactId + '\'');
            accountContactRelationList=(List<AccountContactRelation>) accountQueryResult.ResultSet;  
            if(accountContactRelationList.isEmpty()){
                AccountContactRelation accountContRelationObj = new AccountContactRelation(AccountId = accId, ContactId = GC_Utility.currentUser.ContactId);
                insert accountContRelationObj;
            }
        }catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'addloyaltyAccountToAccountContactRelationship','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    // 6/10/24 : This methos is updating a sepecific contact , looks good : SV
    @future (callout=true)	
	public static void updateContact(Id contId) {	
        system.debug(contId + '*** whoosh whoosh contId');	
            contact contRecord = [select id,CommunityUserValidation__c from contact where id = : contId];	
        	            contRecord.CommunityUserValidation__c = false;	
	                    update contRecord;	
    }
     //this method is used to update status of contract to Pending // Added By Amit Behere 15 July 2021
     // 6/10/24 : Remove AuraEnabled for this method , Team WW needs to verify
     //51647 - RM - From 10/14 Call with Santhosh, Brad and the team, Action item for 4B's is to move this method to parent class GC_CA_ManagePaymentMandatesController which has with sharing. 
     /*
    @AuraEnabled
    public static Boolean updateMandatesStatusToPending(List<Contract_c__c> contractPaymentMandatesList) {
        try {
            List<Contract_c__c> contPayMandatesList =new List<Contract_c__c>();
            for(Contract_c__c contractObj:contractPaymentMandatesList){
                contractObj.Mandate_Status__c = PENDING;
                contPayMandatesList.add(contractObj);
            }
            update contPayMandatesList;
            
            return true;
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateCancelPaymentMandatesStatus','');
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    */
    //to create cancel mandate case
    // 6/10/24 : Please verify if this can be moved to respective controller or needs without sharing, other wise looks good : SV
    public static string createMandateNumberCase(List<Contract_c__c> contracts) {
       try {
            User loginUserObj=GC_Utility.currentUser;
            String locale='';
            String userlocal = String.isNotBlank(loginUserObj.Portal_Locale__c) ? loginUserObj.Portal_Locale__c : loginUserObj.LocaleSidKey;
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            if(String.isNotBlank(userlocal)){
                locale=userlocal;
            }
            else{
                locale=currentLocale;
            }
            
            System.debug('locale>>> ' +locale);
            String countryCode = GC_Utility.getCountryCode(locale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            
            List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: settings.GP_Customer_Relations_Queue__c];
        //System.debug('queues>> '+ queues);

            Case caseObj = new Case(
                AccountId = loginUserObj.AccountId,
                ContactId = loginUserObj.ContactId, 
                Customer_Request_Open_Date__c = System.now(),  
                OwnerId = queues[0]?.Id,
                Type = MANAGE_MANDATE, 
                Origin = PORTAL,
                Subject=MANDATE_CANCELLATION_REQUEST,
                recordTypeId = AdminUtility.getAccountRecordTypeId(CASE_MANAGE_MANDATES_RECORDTYPE)
            );
            insert caseObj;
            List<CaseContract__c> caseContToInsert = new List<CaseContract__c>(); 
            for(Contract_c__c contrct : contracts){
                CaseContract__c caseContObj = new CaseContract__c(
                    Case__c = caseObj.Id,
                    Contract__c = contrct.Id,
                    GC_CA_Mandate_Number__c = contrct.Mandate_Number__c
                );
                caseContToInsert.add(caseContObj);
            }

            if(!caseContToInsert.isEmpty()){
                insert caseContToInsert;
            }
            return 'Case Creation Successfull';
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            logError(e,'createMandateCase','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // 6/10/24 : Please verify if this can be moved to respective controller or needs without sharing. We belive this can be moved to main class : SV

    public static Boolean updateContactMobileNumberAndCode(String contactId, String mobileNum, String mobileCode) {
        List<Contact> contactList=new List<Contact>();
        try {
            if(contactId!= null){
                String queryFields = ' Id, Mobile_Country_Code__c, MobilePhone ';
                QueryEditor queryContResult = new QueryEditor('Contact', ' where Id=\''+ contactId +'\'','Select ', queryFields);
                contactList=(List<Contact> ) queryContResult.ResultSet;
                for (Contact cont: contactList) {
                    
                    cont.Mobile_Country_Code__c = mobileCode;
                    cont.MobilePhone = mobileNum;
                }
                
                update contactList;
                
            }
            return true;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            logError(e, 'updateContactMobileNumber', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //it is used to create Modification Request Record // added by Amit Behere 18 OCT 2021
    // 6/10/24 : Please verify if this can be moved to respective controller or needs without sharing, other wise looks good : SV

     public static String createModificationCaseRequest(List<String> contractsIds, String modificationRequestData) {
       try {
           User loginUserObj=GC_Utility.currentUser;
           String locale='';
           String userlocal = String.isNotBlank(loginUserObj.Portal_Locale__c) ? loginUserObj.Portal_Locale__c : loginUserObj.LocaleSidKey;
           String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
           
           if(String.isNotBlank(userlocal)){
               locale=userlocal;
           }
           else{
               locale=currentLocale;
           }
            
           String countryCode = GC_Utility.getCountryCode(locale);
           TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
           
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(modificationRequestData);
           
           List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: settings.GC_Modification_Request_Queue__c];
           String RecordTypeId = AdminUtility.getAccountRecordTypeId(CASE_MODIFICATION_REQUEST_RECORDTYPE);
           Case caseObj = new Case(
               AccountId =  (String)paramMap.get('accountId'), 
               //ContactId = loginUserObj.ContactId, 
               Customer_Request_Open_Date__c = System.now(),  
               OwnerId = queues[0]?.Id,
               Type = MODIFICATION_REQUEST_TYPE, 
               Origin = PORTAL,
               Subject= MODIFICATION_REQUEST_SUBJECT,
               Sub_Type__c = MODIFICATION_REQUEST_SUB_TYPE,
               Sub_Type_1__c = (String)paramMap.get('subType'),
               GC_Relief_Request_Reason__c = (String)paramMap.get('reliefRequestReason'),
               GC_Relief_Request_Time_Period__c = (String)paramMap.get('reliefRequestTimePeriod'),
               GC_Years_In_Business__c = (String)paramMap.get('yearsInBusiness'),
               GC_Accounts_Receivable__c = (String)paramMap.get('accountsReceivable'),
               GC_Work_On_Hand__c = (String)paramMap.get('workOnHand'),
               GC_Percentage_Of_Equipment__c = (String)paramMap.get('percentageOfEquipment'),
               GC_Creditors_For_Any_Restructuring__c = (String)paramMap.get('creditorsForAnyRestructuring'),
               GC_Monthly_Fixed_Expenses__c = (String)paramMap.get('monthlyFixedExpenses'),
               GC_Modification_Request_Mobile__c = (String)paramMap.get('contactMobile'),
               GC_Modification_Request_Email__c = (String)paramMap.get('contactEmail'),
               Prolonged_Financial_Difficulty__c = MODIFICATION_REQUEST_PROLONGED_FINANCIAL_DIFFICULTY,
               recordTypeId = RecordTypeId
           );
           insert caseObj;
           
           List<CaseContract__c> caseContToInsert = new List<CaseContract__c>(); 
           for(String contrctId : contractsIds){
               CaseContract__c caseContObj = new CaseContract__c(
                   Case__c = caseObj.Id,
                   Contract__c = contrctId
               );
               caseContToInsert.add(caseContObj);
           }
           
           if(!caseContToInsert.isEmpty()){
               insert caseContToInsert;
           }
           return 'Case Created Succssfully';
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            logError(e,'createModificationCaseRequest','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Start added to save role Dependent Picklist selected Value  By Amol Oct 20 US 9590
    // 6/10/24 : Please verify if this can be moved to respective controller or needs without sharing, other wise looks good : SV

     public static Boolean updateContactRole(String contactId, String role) {
        try {
            if(contactId!= null){
                Contact contactObj = new Contact();
                contactObj.Id = contactId;
                contactObj.Role__c = role;
                update contactObj;    
            }
            return true;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            logError(e, 'updateContactRole', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //End added to save role Dependent Picklist selected Value  By Amol Oct 20 US 9590 and 9148
    // 6/10/24 : Can create a UTIL class with sharing and can be used from there. Don't see the use case for using in without sharing : SV
    public static Map<String, List<String>> getDependentPicklistValues(Schema.sObjectField dependToken) {
        Schema.DescribeFieldResult depend = dependToken.getDescribe();
        Schema.sObjectField controlToken = depend.getController();
        if (controlToken == null) {
            return new Map<String, List<String>>();
        }
        
        Schema.DescribeFieldResult control = controlToken.getDescribe();
        List<Schema.PicklistEntry> controlEntries;
        if(control.getType() != Schema.DisplayType.Boolean) {
            controlEntries = control.getPicklistValues();
        }
        
        String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        Map<String,List<String>> dependentPicklistValues = new Map<String,List<String>>();
        for (Schema.PicklistEntry entry : depend.getPicklistValues()) {
            if (entry.isActive() && String.isNotEmpty(String.valueOf(((Map<String,Object>) JSON.deserializeUntyped(JSON.serialize(entry))).get('validFor')))) {
                List<String> base64chars =
                    String.valueOf(((Map<String,Object>) JSON.deserializeUntyped(JSON.serialize(entry))).get('validFor')).split('');
                for (Integer index = 0; index < (controlEntries != null ? controlEntries.size() : 2); index++) {
                    Object controlValue =
                        (controlEntries == null
                         ?   (Object) (index == 1)
                         :   (Object) (controlEntries[index].isActive() ? controlEntries[index].getLabel() : null)
                        );
                    Integer bitIndex = index / 6;
                    if (bitIndex > base64chars.size() - 1) {
                        break;
                    }
                    Integer bitShift = 5 - Math.mod(index, 6);
                    if  (controlValue == null || (base64map.indexOf( base64chars[ bitIndex ] ) & (1 << bitShift)) == 0)
                        continue;
                    if (!dependentPicklistValues.containsKey((String) controlValue)) {
                        dependentPicklistValues.put((String) controlValue, new List<String>());
                    }
                    dependentPicklistValues.get((String) controlValue).add(entry.getLabel());
                }
            }
        }
 
        return dependentPicklistValues;
    }
    
    // 6/10/24 : This loosk good as no quries and fetching values: SV
     public static Map<String, List<RolePick>> getDependentPicklistLabelandValues(Schema.sObjectField dependToken) {
        Schema.DescribeFieldResult depend = dependToken.getDescribe();
        Schema.sObjectField controlToken = depend.getController();
        if (controlToken == null) {
            return new Map<String, List<RolePick>>();
        }
        
        Schema.DescribeFieldResult control = controlToken.getDescribe();
        List<Schema.PicklistEntry> controlEntries;
        if(control.getType() != Schema.DisplayType.Boolean) {
            controlEntries = control.getPicklistValues();
        }
        
        String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        Map<String,List<RolePick>> dependentPicklistValues = new Map<String,List<RolePick>>();
        for (Schema.PicklistEntry entry : depend.getPicklistValues()) {
            if (entry.isActive() && String.isNotEmpty(String.valueOf(((Map<String,Object>) JSON.deserializeUntyped(JSON.serialize(entry))).get('validFor')))) {
                List<String> base64chars =
                    String.valueOf(((Map<String,Object>) JSON.deserializeUntyped(JSON.serialize(entry))).get('validFor')).split('');
                for (Integer index = 0; index < (controlEntries != null ? controlEntries.size() : 2); index++) {
                    Object controlValue =
                        (controlEntries == null
                         ?   (Object) (index == 1)
                         :   (Object) (controlEntries[index].isActive() ? controlEntries[index].getLabel() : null)
                        );
                    Integer bitIndex = index / 6;
                    if (bitIndex > base64chars.size() - 1) {
                        break;
                    }
                    Integer bitShift = 5 - Math.mod(index, 6);
                    if  (controlValue == null || (base64map.indexOf( base64chars[ bitIndex ] ) & (1 << bitShift)) == 0)
                        continue;
                    if (!dependentPicklistValues.containsKey((String) controlValue)) {
                        dependentPicklistValues.put((String) controlValue, new List<RolePick>());
                    }
                    system.debug('entry:'+entry);
                    dependentPicklistValues.get((String) controlValue).add(new RolePick(entry.getValue(), entry.getLabel()));
                }
            }
        }
         system.debug('dependentPicklistValues:'+dependentPicklistValues);
        return dependentPicklistValues;
    }
  // End to get dependent piclist value US- 9590 
  
  // End to get dependent piclist value US- 9590 

  //Start added to save role Picklist selected Value  By Amol Nov 1 US 9148
  // 6/10/24: can this be moved to main controller :SV
     public static Boolean updateContactRoleUserSetting(String role) {
        try {
            if(!String.isBlank(role)){
                User loginUserObj=GC_Utility.currentUser;
                Contact contactObj = new Contact();
                contactObj.Id = loginUserObj.ContactId;
                contactObj.Role__c = role;
                update contactObj;    
            }
            return true;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            logError(e, 'updateContactRole', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    // 6/10/24: Can be moved to util with sharing class : SV
    public static String getCantProvideAccessCustomLabel(){
        Id userId = UserInfo.getUserId();
        List<User> userData = new List<User>();
        userData = [SELECT Portal_Country__c FROM User WHERE Id =: userId];
        String userPortalCountry = userData[0].Portal_Country__c;
        // Get the Cat Vantage Support number and email
        TA_Country__c userSupportData = new TA_Country__c();
        userSupportData = [SELECT Id, GC_RR_Cat_Vantage_Rewards_Email__c, GC_RR_Cat_Vantage_Support_Phone_Number__c FROM TA_Country__c WHERE Country_Code__c =: userPortalCountry LIMIT 1];
        String supportPhone = userSupportData.GC_RR_Cat_Vantage_Support_Phone_Number__c;
        String supportEmail = userSupportData.GC_RR_Cat_Vantage_Rewards_Email__c;
        String accessLabel = String.valueOf(System.Label.GC_RR_Cant_Provide_Access);
        List<String> labelParameters = new List<String>{supportPhone, supportEmail};
        String customLabel = String.format(accessLabel, labelParameters);

        return customLabel;
    }

    //Start added to save role Picklist selected Value  By Amol Nov 1 US 9148
    
    public class RolePick {
        @AuraEnabled
        public String value;
        @AuraEnabled
        public String label;
        public RolePick(String v, String l){
            this.value = v;
            this.label = l;
        }
    }
    //Below methods are copied from GP_SiebelServiceRequest class for User story - 25692 By Sanfiya.
    // 6/10/24: This method can be moved to withsharing class if dealers/partners have access to case obj : SV
     public void contactSR_GCCA(Case sr, String selectedInqType, String country, String acct, String cont) {
        String srOwner = '';
        String subType;
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
        
        if(selectedInqType == GC_Utility.RETAIL_INQTYPE){  // based on the picklist
            if(sr.Subject.equalsIgnoreCase(System.Label.GP_PayofforDisposedContract)){
                srOwner = settings.GP_Payoff_or_Disposed_Contract_Queue__c;
            } else if(sr.Subject.equalsIgnoreCase(System.Label.GP_Insurance)){
                srOwner = settings.GP_Insurance_Queue__c;
            } else{
                srOwner = settings.GP_Customer_Relations_Queue__c;
            }
            
        } else if(selectedInqType == GC_Utility.CATCARD_INQTYPE){
            srOwner = settings.GC_CA_CustRelationsQueue__c;

        } else if(selectedInqType == GC_Utility.CVA_INQTYPE){
            if(sr.Subject.equalsIgnoreCase(System.Label.GC_CVA_Quotes_Inquiry_Subject)){
                srOwner = settings.GC_CVA_Quotes_Queue__c;
                subType = System.Label.GC_CVA_Quotes_SubType;
            } else if(sr.Subject.equalsIgnoreCase(System.Label.GC_CVA_Fulfillment_Inquiry_Subject)){
                srOwner = settings.GC_CVA_Fulfillment_Queue__c;
                subType = System.Label.GC_CVA_Fulfillment_SubType;
            }            
        } else if(selectedInqType == GC_Utility.CATVANTAGE_INQTYPE){
            srOwner = settings.Cat_Vantage_Rewards_Case_Owner__c;
        }
        else {
            // hopefully we never come here
            srOwner = settings.GP_Customer_Relations_Queue__c;
        }
        
        String srDesc = sr.SuppliedName + '\n' + sr.SuppliedPhone + '\n' + sr.SuppliedEmail + '\n' + sr.Description;
        String srAbstr = 'Customer Portal Inquiry: ' + sr.SuppliedName + ' ' + sr.SuppliedPhone;
        if(selectedInqType == GC_Utility.CVA_INQTYPE){
            // srDesc = sr.Description;
            srAbstr = System.Label.GC_CVA_Inquiry_Subject;
        }
        String contractNumber = cont;
        
       buildSR1(srAbstr, GP_Utility.getCaseType(sr.Subject), subType, null, srDesc, srOwner, contractNumber, acct, country);
    }
    public static void buildSR1(String srAbstract, String Area, String subArea, String subArea1, String Description, String Owner, String contractNumber, String Account, String country) {
        String retStatus = GP_CaseFromPortal.createNewCase(srAbstract, Area, subArea, subArea1, Description, Owner, contractNumber, Account, country);
    }

}