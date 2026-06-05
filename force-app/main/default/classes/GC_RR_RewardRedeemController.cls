/*
<!--
- @author  CAT FI Perficient
- @date    24 JAN 2023
- @group
-
- @description
- This controller is used in Rewards Redemption page
- @log
- =======================================================================================
- Date            Developer                         Description
- =======================================================================================
- 24 JAN 2023     CAT FI Perficient (Sean Begna)    Initial Creation
- 08 Feb 2023     CAT FI Perficient (Sean Begna)    Updated WebResponse default exception message
- 28 Feb 2023     CAT FI Perficient (Sean Begna)    Added `createRewardsTransaction` method
- 02 March 2023   CAT FI Perficient (Sean Begna)    Added VPP Account related methods
- 06 April 2023   CAT FI Perficient (Sean Begna)    Updated `updateEmailCertificateStatus` method
- 01 May 2023     CAT FI Perficient (Sean Begna)    Updated Database operations with USER_MODE access level
- 31 May 2024     CAT FI Perficient (Sakshi Sayre)  Added `getCatCreditTransactionsData` method
- 31 July 2024    CAT FI Perficient (Sakshi Sayre)  Added `updateCreditsEmailCertificateStatus` method
-->
*/
public with sharing class GC_RR_RewardRedeemController extends GC_CA_DomainLayer {
    public static final String VIRTUAL_ACCOUNT_TYPE_ID = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
    public static final String COMMERCIAL_ACCOUNT_TYPE_ID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
    public static final String ACCOUNT_STATUS_ACTIVE ='ACTIVE';
    public static final String ACCOUNT_STATUS_EXPIRED ='EXPIRED';
    public static final String ACCOUNT_STATUS_CANCELLED ='CANCELLED';
    public static final String CAT_PREPAID_CAMPAIGN_NAME = 'Cat Prepaid Campaign';
    public static final string FOACCOUNT = 'FO';
    public static final string SUBACCOUNT = 'Sub Account';
    public static final string CREDIT_TYPE = 'Rewards';
    public static final Integer LEAP_YEARS_DAYS = 366;
    public static final Integer NON_LEAP_YEARS_DAYS = 365;
    public static final String CERTIFICATE_SEND = 'Certificate Send';
    public static final String EMAIL_CERTIFICATE_STATUS = 'Certificate Resend';
    public static final string CAT_REWARDS_TYPE = 'Cat Rewards';
    public static final string CAT_CARD_REWARDS_TYPE = 'Cat Card Rewards';

    public static final String INDIVIDUALACCOUNT = 'Individual';

    private static String parentId;
    @AuraEnabled
    public static List<Account> getAccountData(Id accId){
        try{
            accId = String.escapeSingleQuotes(accId);
            List<Account> accountData=new List<Account>();
            //String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;

            List<Account> lstAccount=new List<Account>();
            if(String.isNotblank(accId)){
                    list<sObject> accCheck = AccessControllUtil.AccessCheck(accID);
                    if(accCheck.size() > 0){
                        lstAccount = [Select Id from Account WHERE Id = :accId WITH USER_MODE];
                    }
            }
           // Commented for US-51655 security vulnerabilities--> start  
           /*  if(accId!=null){
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+accId+'\'');
                lstAccount=(List<Account> ) queryAccResult.ResultSet;
            }   */
                //// Commented for US-51655 security vulnerabilities--> End  
               
            if(Test.isRunningTest() && accId==null){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            return lstAccount;
        }
        catch(Exception e){
            logError(e,'getAccountData','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    //used to get rewards more info url from custom metdata GC_CA_GlobalSettings__mdt
    @AuraEnabled
    public static String getMoreInfoUrl(){
        try{
            String rewardMoreInfoUrl;
            List<GC_CA_GlobalSettings__mdt> gp_ca_globalSettinglst=new List<GC_CA_GlobalSettings__mdt>();
             String currentLanguage=GC_Utility.currentUserLanguage;
            if(!String.isBlank(currentLanguage)){
                // Commented for US-51655 security vulnerabilities--> start  
                gp_ca_globalSettinglst = [SELECT RewardsMoreInfoUrl__c from GC_CA_GlobalSettings__mdt WHERE Label = :currentLanguage WITH USER_MODE];
                 
               /* QueryEditor userActivityQuery = new QueryEditor('GC_CA_GlobalSettings__mdt', 'where Label=\''+currentLanguage+'\'');
                gp_ca_globalSettinglst = (List<GC_CA_GlobalSettings__mdt> ) userActivityQuery.ResultSet; */
                // Commented for US-51655 security vulnerabilities--> end 
                rewardMoreInfoUrl=gp_ca_globalSettinglst[0].RewardsMoreInfoUrl__c;
            }
             if(gp_ca_globalSettinglst.isEmpty()){
            }
            return rewardMoreInfoUrl;
        }catch(Exception e){
            logError(e,'getMoreInfoUrl','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static TA_Country__c isINTCountry(String userPortalCountry, Id accID){
        try {
            //Check if Internal user or not
            
            accId = accId!=null ? String.escapeSingleQuotes(accId):null;
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();
            // Commented for US-51655 security vulnerabilities--> start 
            if(isInternalUser && accID!=null){
            // Commented for US-51655 security vulnerabilities--> end 
               // list<sObject> accCheck = AccessControllUtil.AccessCheck(accID);
                    //if(accCheck.size() > 0){
                      List<Account> accList = [Select Id, SOURCE__c From Account Where Id =: accID WITH USER_MODE];
                        if(!accList.isEmpty()){
                            userPortalCountry = accList[0].SOURCE__c.left(2);
                        }
               // }
            }
            TA_Country__c userCountryRecord = [Select ID, GC_RR_Enable_VIP_Redeem__c, GC_RR_CVR_International__c from TA_Country__c WHERE Name =: userPortalCountry OR Country_Code__c =: userPortalCountry WITH SECURITY_ENFORCED LIMIT 1];
            return userCountryRecord;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
     @AuraEnabled
    public static PrepaidCreditsWrapper getPrepaidCreditsData(Id accId) {
        try {
            parentId = '';
            List < Account > activeCreditsLst = new List < Account > ();
            List < Account > inActiveCreditsLst = new List < Account > ();
            List < Account > lstAccount = new List < Account > ();
            Datetime todayDate = System.now();
            Date currentDate = Date.newinstance(todayDate.Year(), todayDate.Month(), todayDate.Day());
            accId = String.escapeSingleQuotes(accId);
            if (String.isNotblank(accId)) {
                    list < sObject > accCheck = AccessControllUtil.AccessCheck(accID);
                    if (accCheck.size() > 0) {

                        getParentId(accId);
                        accId = parentId;
                        if (accId != null) {
                            lstAccount = GC_CA_Utility.getAllVirtualAccount(accId);
                            Datetime dateBefore12MonthsFromTodayDate = todayDate.addYears(-1);

                            /* 8374
Credits should no longer show on ACTIVE TABLE on EXPIRATION DATE + 366 DAYS (leap years + 367 days). Certificates are valid for 365 days.
On the day following the expiration date, the certificate is no longer valid for use and should show on the INACTIVE table.
Example:
1. certificate expires on 4/15/2022. On 4/15/2022 it is still SHOWING on the ACTIVE TABLE.
2. On 4/16/2022 the certificate now shows on the INACTIVE table as it is no longer valid for use.
*/
                            for (Account acc: lstAccount) {

                                // [09/28/2022] - Sean Begna - Filter based on Account_Status__c. Either ACTIVE or EXPIRED. Skip anything else.
                                Boolean isStatusActive = acc.Account_Status__c.equals(ACCOUNT_STATUS_ACTIVE) ? true : false;
                                Boolean isStatusExpired = acc.Account_Status__c.equals(ACCOUNT_STATUS_EXPIRED) ? true : false;
                                if (!isStatusActive && !isStatusExpired) {
                                    continue;
                                }

                                Boolean isBalanceRemaning = acc.Available_Amount__c > 0 ? true : false;
                                Boolean isExpired = (acc.Credit_Expiration_Date__c >= currentDate) ? false : true;
                                Integer tempDays = 0;
                                //Calculation for Leap Year and Days START
                                Boolean isCurrentYearLeapYearOrNot = Date.isLeapYear(todayDate.Year()) ? true : false;
                                Boolean isNextYearLeapYearOrNot = Date.isLeapYear(todayDate.Year()) ? true : false;

                                if (isCurrentYearLeapYearOrNot && todayDate.Month() <= 2) {
                                    tempDays = LEAP_YEARS_DAYS;
                                } else if (isNextYearLeapYearOrNot && acc.Credit_Expiration_Date__c.Month() >= 2) {
                                    tempDays = LEAP_YEARS_DAYS;
                                } else {
                                    tempDays = NON_LEAP_YEARS_DAYS;
                                }
                                //Calculation for Leap Year and Days END

                                Datetime dateAfterExpiration = acc.Credit_Expiration_Date__c.addDays(tempDays);

                                //to check is Expiration Date is after Credit_Expiration_Date__c and below 366 from Credit_Expiration_Date__c
                                Boolean isCurrentDateValidForInactive = dateAfterExpiration >= currentDate ? true : false;

                                // isAfterOrPriorIssueDate is used to check to show is pending or not, for VAN nightly job update
                                Boolean isAfterOrPriorIssueDate = acc.Effective_Start_Date__c > todayDate ? true : false;
                                //Check Active PrepaidCredits
                                if (isBalanceRemaning && isStatusActive && !isExpired) { //&& !isAfterOrPriorIssueDate
                                    activeCreditsLst.add(acc);
                                } else {
                                    // [09/28/2022] - Sean Begna - For Inactive PrepaidCredits, first check if Account_Status__c = "EXPIRED"
                                    // And then preserve the legacy behavior for other inactive scenarios.
                                    if (isStatusExpired) {
                                        inActiveCreditsLst.add(acc);
                                    } else {
                                        //Check InActive PrepaidCredits
                                        if (isExpired && isCurrentDateValidForInactive) {
                                            inActiveCreditsLst.add(acc);
                                        }
                                        //When Account is expiration range and Balance is zero show in Inactive Table
                                        else if (!isBalanceRemaning && isCurrentDateValidForInactive) {
                                            inActiveCreditsLst.add(acc);
                                        }
                                    }
                                }
                            }
                        }
                }
            }


           // if (Test.isRunningTest() && accId == null) {
                /*
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
                */
            //}

            return new PrepaidCreditsWrapper(activeCreditsLst, inActiveCreditsLst, currentDate, getMoreInfoUrl());
        } catch (Exception e) {
            logError(e, 'getPrepaidCreditsData', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    //US 41137 -> New Custom Permission check for Internal Users [Dan Mallerdino HIVE]
    //checkUserPermission() blocks Redemption for Internal Users unless custom permission is assigned.
    @AuraEnabled
    public static Boolean checkUserPermission() {
        try{
            Boolean disableRedemption = false;
            Boolean isDealerUser = GC_Utility.isDealerPortalUser();
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();

            //If Dealer or Internal User is not assigned the custom permission -> Return false to block redemption on UI
            if(isDealerUser || isInternalUser){
                if(!FeatureManagement.checkPermission('Allow_Redemption_from_MCF')){
                    disableRedemption = true;
                }
            }
            return disableRedemption;
        }catch(Exception e){
            logError(e,'checkUserPermission','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String getParentId(Id accId) {
        try{
            accId = String.escapeSingleQuotes(accId);
            list<sObject> accCheck = AccessControllUtil.AccessCheck(accId);
            if(accCheck.size() > 0){
                List<Account> lstAccountCheck=getAccountData(accId);
                Boolean isFOorSubAccount= false;//lstAccountCheck[0].Account_Classification_TSYS__c.equals(FOACCOUNT)||lstAccountCheck[0].Account_Classification_TSYS__c.equals(SUBACCOUNT)?true:false;
                if(isFOorSubAccount){
                    if(lstAccountCheck[0].ParentId!=null){
                        parentId= lstAccountCheck[0].ParentId;
                        getParentId(lstAccountCheck[0].ParentId);
                    }
                }else{
                    parentId= lstAccountCheck[0].Id;

                }
            }

            return parentId;
        }catch(Exception e){
            logError(e,'getParentId','');
            throw new AuraHandledException(e.getMessage());
        }
    }

  // Used to get Rewards Balance on Rewards Component.
  //implemented tokenization
  // Commented for US-51655 security vulnerabilities--> start
    @AuraEnabled
    public static GC_CA_Web_GetRewardBalance.WebResponse getRewardsBalance(String token) {

        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug('Generic catch exception occurred.');
        }
        
        String cardNum = (String) payloadMap.get('cardNum');

        cardNum = String.escapeSingleQuotes(cardNum);
        // Commented for US-51655 security vulnerabilities--> end
        // Query to get the Account associated with the card number
        List<Account> accList = [
            SELECT Id 
            FROM Account 
            WHERE ccan__c = :cardNum 
            AND RecordType.DeveloperName = 'Commercial_Account_Type'
            WITH USER_MODE 
            LIMIT 1
        ];

        if (accList.isEmpty()) {
            return null; // Return null if no account is found
        }
        try {
            // Commented for US-51655 security vulnerabilities--> start
            if (!accList.isEmpty()) {
                // Commented for US-51655 security vulnerabilities--> end
                Boolean isPortalUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
                Boolean isInternalUser = GC_Utility.isInternalPortalUser();
                Boolean isUserVerified = false;
                Id userId = UserInfo.getUserId();

                // Check for portal user and validate user contact association
                if (isPortalUser && userId != null) {
                    List<User> currentUser = [
                        SELECT Id, ContactId 
                        FROM User 
                        WHERE Id = :userId 
                        WITH USER_MODE 
                        LIMIT 1
                    ];

                    if (currentUser.size() == 1 && cardNum != null ) {
                        List<AccountContactRelation> commAccount = [
                            SELECT Id, AccountId 
                            FROM AccountContactRelation 
                            WHERE Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                            AND ContactId = :currentUser[0].ContactId 
                            AND Account.CCAN__c = :cardNum 
                            WITH USER_MODE
                        ];

                        if (!commAccount.isEmpty()) {
                            isUserVerified = true;
                        }
                    }
                }

                // Process reward balance if user is verified or internal
                if (isInternalUser || isUserVerified) {
                    String locale = UserInfo.getLocale();
                    try {
                        Map<String, Object> paraMap = new Map<String, Object>{
                            'cardNumber' => String.valueOf(cardNum)
                        };
                        GC_CA_Web_GetRewardBalance.WebResponse rewardsResponse = GC_CA_Web_GetRewardBalance.getRewardAcctByCard(paraMap);

                        // Intercept web response to overwrite default exception message
                        if (rewardsResponse.message == GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale)) {
                            rewardsResponse.message = GC_Utility.getLabelTranslated('GC_RR_Web_DefaultExceptionMsg', locale);
                        }

                        return rewardsResponse;
                    } catch (Exception e) {
                        logError(e, 'getRewardsBalance', '');
                        throw new AuraHandledException(e.getMessage());
                    }
                } else {
                    return null; // Return null if user verification fails
                }
            }
        } catch (Exception e) {
            logError(e, 'getParentId', '');
            throw new AuraHandledException(e.getMessage());
        }

        return null; // Return null as a default case
    }

    // Used to update Cat Card Rewards Balance.
  // Used to update Cat Card Rewards Balance.
// Used to update Cat Card Rewards Balance.
// Used to update Cat Card Rewards Balance.
//implemented tokenization 


    @AuraEnabled
    public static RewardsTransactionResultWrapper updateCatCardRewardsBalance(String token){
       try {
       String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug('Generic catch exception occurred.');
        }
         String cardNum = (String) String.valueOf(payloadMap.get('cardNum'));
         String redeemAmount = (String) String.valueOf(payloadMap.get('redeemAmount'));
         Id loyaltyAccountId = payloadMap.get('loyaltyAccountId')!=null ? (Id) payloadMap.get('loyaltyAccountId') :null;
         Id catCardAccountId = payloadMap.get('catCardAccountId')!=null ? (Id) payloadMap.get('catCardAccountId') :null;
         Decimal redeemAmountFromLoyalty = (Decimal) payloadMap.get('redeemAmountFromLoyalty');
         Decimal redeemAmountFromCatCard = (Decimal) payloadMap.get('redeemAmountFromCatCard');
         Boolean isINT = (Boolean) payloadMap.get('isINT');
           if(!String.isBlank(cardNum)){
            cardNum = String.escapeSingleQuotes(cardNum);
           }
           
            // Commented for US-51655 security vulnerabilities--> end
            Boolean isPortalUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();
            Boolean isUserVerified = false;
            Id userId = UserInfo.getUserId();
            List<AccountContactRelation> ltyAccount = new List<AccountContactRelation>();

            if (isPortalUser) {
                List<User> currentUser = [SELECT Id, ContactId FROM User WHERE Id = :userId WITH USER_MODE LIMIT 1];

                if (currentUser.size() == 1 && loyaltyAccountId != null) {
                    ltyAccount = [SELECT Id, AccountId, Account.RR_Total_Cat_Rewards_Balance__c FROM AccountContactRelation WHERE Account.RecordType.DeveloperName = 'Loyalty_Account_Type' AND ContactId = :currentUser[0].ContactId AND Account.RR_Loyalty_Account_Status__c = 'Active' AND AccountId = :loyaltyAccountId WITH USER_MODE];

                    if (!ltyAccount.isEmpty()) {
                        if (cardNum != null ) {
                            List<AccountContactRelation> commAccount = [SELECT Id, AccountId FROM AccountContactRelation WHERE Account.RecordType.DeveloperName = 'Commercial_Account_Type' AND ContactId = :currentUser[0].ContactId AND Account.CCAN__c = :cardNum WITH USER_MODE];

                            if (!commAccount.isEmpty()) {
                                isUserVerified = true;
                            }
                        } else {
                            isUserVerified = true;
                        }
                    }
                }
            }

            if (isInternalUser || isUserVerified) {
                Boolean isCatCardRedeemed = true;

                if (loyaltyAccountId != null) {
                    List<Account> loyaltyAccount = [SELECT Id, RR_Total_Cat_Rewards_Balance__c, Source__c FROM Account WHERE Id = :loyaltyAccountId WITH USER_MODE FOR UPDATE];
                    GC_RR_Countries_Config__mdt countryConfig = [SELECT Id, LMP_Rewards_Redemption_Detail_Enabled__c, FiServ_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: loyaltyAccount[0].Source__c.left(2) WITH USER_MODE LIMIT 1];
                    //Grab without sharing - user does not have access - Member Currency Value to Validate Against
                    if(countryConfig.LMP_Rewards_Redemption_Detail_Enabled__c){
                        loyaltyAccount[0].RR_Total_Cat_Rewards_Balance__c = new RedeemUtil().getLoyaltyMemberAmount(loyaltyAccount[0].Id);
                    }
                    if (loyaltyAccount[0].RR_Total_Cat_Rewards_Balance__c >= redeemAmountFromLoyalty) {
                        GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = new GC_CA_Web_RedeemPoints.webResponse();

                        if (cardNum != null  && redeemAmount != null && redeemAmount != '0' && !countryConfig.FiServ_Enabled__c) {
                            Map<String, Object> paramMap = new Map<String, Object>{'cardNumber' => String.valueOf(cardNum), 'rewardsValue' => String.valueOf(redeemAmount)};

                            rewardsUpdateResponse = GC_CA_Web_RedeemPoints.submitRedemption(paramMap);
                        } else {
                            isCatCardRedeemed = false;
                        }

                        Boolean catCardBooleanResponse = false;
                        if (rewardsUpdateResponse != null && rewardsUpdateResponse?.isSuccess!=null &&rewardsUpdateResponse?.isSuccess ) {
                            catCardBooleanResponse = true;
                        }
                        if (catCardBooleanResponse || !isCatCardRedeemed) {
                            if (loyaltyAccount[0].RR_Total_Cat_Rewards_Balance__c >= redeemAmountFromLoyalty) {
                                if (redeemAmountFromCatCard == null) {
                                    redeemAmountFromCatCard = 0;
                                }

                                RewardsTransactionResultWrapper result;
                                if (!isINT) {
                                    result = createRewardsTransaction(loyaltyAccountId, catCardAccountId, redeemAmountFromLoyalty, redeemAmountFromCatCard, countryConfig.LMP_Rewards_Redemption_Detail_Enabled__c);
                                } else {
                                    result = createRewardsTransactionMX(loyaltyAccountId, catCardAccountId, redeemAmountFromLoyalty, redeemAmountFromCatCard, countryConfig.LMP_Rewards_Redemption_Detail_Enabled__c);
                                }

                                if (result.isSuccess && result.catCreditId != null) {
                                    sendSMCEmailCertificate(loyaltyAccountId, result.catCreditId, isINT); 
                                }
                                return result;
                            } else {
                                return new RewardsTransactionResultWrapper(false, 'Insufficient Rewards Points', null);
                            }
                        } else {
                            return new RewardsTransactionResultWrapper(false, 'Cat Card Redemption Failed', null);
                        }
                    }
                }
           // }
        } else {
            throw new AuraHandledException('Access denied: User does not have permission to access this account.');
        }
    } catch (Exception e) {
        logError(e, 'updateCatCardRewardsBalance', '');
        throw new AuraHandledException(e.getMessage());
    }

    return new RewardsTransactionResultWrapper(false, 'Unexpected error occurred', null);
}

    // The method to get the contact email id that is associate with the loyalty account. 0017800000H8WvNAAV
    @AuraEnabled
    public static String getContactEmail(Id loyaltyAccountId) {
        loyaltyAccountId = String.escapeSingleQuotes(loyaltyAccountId);
        if (String.isNotBlank(loyaltyAccountId)) {
            // Find AccountId using loyaltyAccountId
            List<Account> accountList = [SELECT Id,RR_Loyalty_Account_ID__c FROM Account WHERE id = :loyaltyAccountId WITH USER_MODE LIMIT 1];
        
            if (!accountList.isEmpty()) {
                // Commented for US-51655 security vulnerabilities--> start
                return new RedeemUtil().getContactEmailShare(loyaltyAccountId);
                // Commented for US-51655 security vulnerabilities--> end
            } else {
                throw new AuraHandledException('No account found for the provided loyaltyAccountId.');
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    @AuraEnabled
    public static String getContactName(Id loyaltyAccountId) {
        loyaltyAccountId = String.escapeSingleQuotes(loyaltyAccountId);
        if (String.isNotBlank(loyaltyAccountId)) {
            // Find AccountId using loyaltyAccountId
            List<Account> accountList = [SELECT Id,RR_Loyalty_Account_ID__c FROM Account WHERE id = :loyaltyAccountId WITH USER_MODE LIMIT 1];

            if (!accountList.isEmpty()) {
                // Commented for US-51655 security vulnerabilities--> start
                return new RedeemUtil().getContactNameShare(loyaltyAccountId);
                // Commented for US-51655 security vulnerabilities--> end

            } else {
                throw new AuraHandledException('No account found for the provided loyaltyAccountId.');
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    public static void sendSMCEmailCertificate(Id loyaltyAccountId, Id catCreditId, Boolean isINT) {
        try {
            // Find AccountId using loyaltyAccountId
            loyaltyAccountId = String.escapeSingleQuotes(loyaltyAccountId);
            List<Account> accountList = [SELECT Id,RR_Loyalty_Account_ID__c FROM Account WHERE Id = :loyaltyAccountId WITH USER_MODE LIMIT 1];
            
            if (!accountList.isEmpty()) {
                Id accId = accountList[0].Id;
                List<sObject> accCheck = AccessControllUtil.AccessCheck(accId);
                
                // Proceed only if accCheck has records
                if (accCheck.size() > 0) {
                    Map<User, List<String>> catCreditIdUserMap = new Map<User, List<String>>();
                    VirtualAccCatCreditsWrapper result = validateUserDetails(catCreditId, isINT);
                    result.alertSubtype = GC_Constants.CAT_CREDIT_SENT;
                    result.emailCertificateStatus = GC_Constants.CERTIFICATE_SENT;
                    result.triggeredStatus = 'Send';
    
                    // SMC details to Update
                    updateSmcDetails(result, catCreditId, null, isINT);
                } else {
                    throw new AuraHandledException('Access denied: User does not have permission to access this account.');
                }
            } else {
                throw new AuraHandledException('No account found for the provided loyaltyAccountId.');
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // TBD - We need to pass LoyaltyAccountId 
    @AuraEnabled
    public static void resendSMCEmailCertificate(Id loyaltyAccountId, Id catCreditId, String emailToSend, Boolean isINT) {
        try {
             loyaltyAccountId = String.escapeSingleQuotes(loyaltyAccountId);
            // Check if loyaltyAccountId is provided
            if (String.isNotBlank(loyaltyAccountId)) {
                // Query to retrieve the account associated with the loyaltyAccountId
                List<Account> accountList = [SELECT Id FROM Account WHERE Id = :loyaltyAccountId WITH USER_MODE LIMIT 1];
    
                // Ensure that accountList is not empty and retrieve accId
                if (!accountList.isEmpty()) {
                 
                        Map<User, List<String>> catCreditIdUserMap = new Map<User, List<String>>();
    
                        // Check if user is an internal user or not
                        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
                        VirtualAccCatCreditsWrapper result = validateUserDetails(catCreditId, isINT);
    
                        // Set alert subtype for MCF and Internal User
                        if (!isInternalUser) {
                            result.alertSubtype = GC_Constants.CAT_CREDIT_CUST_RESENT;
                        } else {
                            result.alertSubtype = GC_Constants.CAT_CREDIT_CUST_SVC_RESENT;
                        }
    
                        result.emailCertificateStatus = GC_Constants.CERTIFICATE_RESENT;
                        result.triggeredStatus = 'Resend';
    
                        // Update SMC details
                        updateSmcDetails(result, catCreditId, emailToSend, isINT);
                  
                } else {
                    throw new AuraHandledException('No account found for the provided loyaltyAccountId.');
                }
            } else {
                throw new AuraHandledException('loyaltyAccountId is required but not provided.');
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

 
    public static VirtualAccCatCreditsWrapper validateUserDetails(Id catCreditId, Boolean isINT){
        try{
            ID profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            ID loyaltyId;
            String countryAcronym;
            Boolean isSmcCertificateEnabled;
        
            //Initialize collections
            List<String> catCreditIdList = new List<String>();
            List<Account> vppAccountDetails = new List<Account>();
            List<CPC_Prepaid_Credit__c> catCreditDetails = new List<CPC_Prepaid_Credit__c>();           
            Map<User,List<String>> catCreditIdUserMap = new  Map<User,List<String>>();

            //get vpp or cat credit details
            if(!isINT){
                catCreditIdList.add(catCreditId);    
                //Fetch Virtual Account details
                vppAccountDetails = [
                    SELECT Id, Name,
                    VAN__c, SOURCE__c,
                    RR_Loyalty_Account_ID__c, 
                    GC_CA_Email_Certificate_Status__c, Effective_Start_Date__c, 
                    Credit_Expiration_Date__c, Email_to_send_Certificate__c 
                    FROM Account 
                    WHERE RecordTypeId =: VIRTUAL_ACCOUNT_TYPE_ID 
                    AND Id =: catCreditId 
                    WITH USER_MODE
                ];
                loyaltyId = vppAccountDetails[0].RR_Loyalty_Account_ID__c;
                countryAcronym = vppAccountDetails[0].SOURCE__c.right(2);
            }
            else{
                catCreditIdList.add(catCreditId);    
                //Fetch Cat Credits details
                catCreditDetails = [SELECT Id, Name, Source__c,
                    Account__c, Account__r.RR_Loyalty_Account_ID__c,
                    CPC_Email_Certificate_Status__c, CPC_Credit_Type__c 
                    FROM CPC_Prepaid_Credit__c 
                    WHERE Id =: catCreditId 
                    WITH USER_MODE
                ];
                loyaltyId = catCreditDetails[0].Account__r.RR_Loyalty_Account_ID__c;
                countryAcronym = catCreditDetails[0].Source__c.substring(0, 2);
            }

            //Get associated Rewards contact for Loyalty Account
            // Contact rewardsContact = GC_RR_RewardsSummaryController.getContactInformation(loyaltyId);
            Contact rewardsContact = new getNotifiedUtil().getContactInformationShare(loyaltyId);
        
            //Get mcf user details for the rewards contact 
			List<User> mcfUser = new RedeemUtil().getUserDetailShare(rewardsContact);
            
            GC_RR_Countries_Config__mdt countryConfig = [SELECT Id, Cat_Credits_Certificate_SMC__c, Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: countryAcronym WITH USER_MODE LIMIT 1];
            isSmcCertificateEnabled = countryConfig.Cat_Credits_Certificate_SMC__c;

            //Map the parameter value to send for SMC C reation
            if(!mcfUser.isEmpty()){
                catCreditIdUserMap.put(mcfUser[0], catCreditIdList);
            }
            
            return new VirtualAccCatCreditsWrapper(catCreditIdList,mcfUser,isSmcCertificateEnabled, catCreditIdUserMap, vppAccountDetails, catCreditDetails, rewardsContact, null, null, null);
        }
        catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private without sharing class getNotifiedUtil{
        private Contact getContactInformationShare(Id loyaltyAccountId){
            Contact queryResult = new Contact();
            //queryResult = [SELECT Id, Email, Name FROM Contact WHERE AccountId =: loyaltyAccountId WITH SECURITY_ENFORCED LIMIT 1 ];
            queryResult = [SELECT Id, Email, Name, Eligible_for_SMC__c FROM Contact WHERE (
                            (AccountId = :loyaltyAccountId)
                            OR
                            (
                                Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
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
                /*
            if(contactList.size() != 0){
                queryResult = contactList[0];
            }*/
            return queryResult;
        }
    }


    public static void updateSmcDetails(VirtualAccCatCreditsWrapper result, Id catCreditId, String emailToSend, Boolean isINT){
        try {
            //Check if user is internal user or not 
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();

            List<Contact> allContactList = new List<Contact>();//To collect all the contacts
            List<Contact> contactToUpdate = new List<Contact>();
            List<Contact> rewardsContactToUpdate = new List<Contact>();

            //query all the contacts where email matches with rewards contact email and update
            allContactList = new RedeemUtil().getContactShare(result.rewardsContact.Email);
            if(!allContactList.isEmpty()){
                for(Contact con : allContactList){
                    con.Eligible_for_SMC__c = true;
                    contactToUpdate.add(con);
                }
            }
                
            if(!result.mcfUser.isEmpty() && result.isSmcCertificateEnabled){
                //Create Secure Message
                GC_RR_smcController.sendSMC(result.catCreditIdUserMap, result.alertSubtype, 'CVR');
                //Update Email Certificate Status virtual account/Cat Credit
                if(!isINT){
                    result.vppAccountDetails[0].GC_CA_Email_Certificate_Status__c = result.emailCertificateStatus;
                    new RedeemUtil().setEmailCertificate(result.vppAccountDetails);
                }
                else{
                    result.catCreditDetails[0].CPC_Email_Certificate_Status__c = result.emailCertificateStatus;
                    new RedeemUtil().setCatCreditEmailCertificate(result.catCreditDetails);
                }
                //Update contacts
                new RedeemUtil().updateContactInfo(contactToUpdate);
            }
            else{
                //Marketing email certificate trigger call by flow
                if(result.triggeredStatus == 'Send' ){
                    if(!isINT){
                        result.vppAccountDetails[0].GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND;
                        new RedeemUtil().setEmailCertificate(result.vppAccountDetails);
                    }
                    else{
                        result.catCreditDetails[0].CPC_Email_Certificate_Status__c = CERTIFICATE_SEND;
                        new RedeemUtil().setCatCreditEmailCertificate(result.catCreditDetails);
                    }
                }
                else if(result.triggeredStatus == 'Resend'){
                    if(!isINT){
                        new RedeemUtil().updateEmailCertificateStatusShare(catCreditId, emailToSend);
                    }
                    else{
                        new RedeemUtil().updateCreditsEmailCertificateStatusShare(catCreditId);
                    }
                }
                result.rewardsContact.Eligible_for_SMC__c = false;
                rewardsContactToUpdate.add(result.rewardsContact);
                //Update contacts
                new RedeemUtil().updateContactInfo(rewardsContactToUpdate);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Decimal getRedemptionMultiplyingFactor(String countryCode) {
        return new RedeemUtil().getRedemptionMultiplyingFactorShare(countryCode);
    }

    public static RewardsTransactionResultWrapper createRewardsTransaction(
        String loyaltyAccountId,
        String catCardAccountId,
        Decimal redeemAmountFromLoyalty,
        Decimal redeemAmountFromCatCard,
        Boolean isLMPEnabled
    ) {
            String lmpResult = 'Failure';
            if(isLMPEnabled){
                lmpResult = GC_LMP_RedemptionController.lmpRedemptionProcess(loyaltyAccountId, catCardAccountId, redeemAmountFromLoyalty, redeemAmountFromCatCard, false);
                if(lmpResult != 'Failure'){
                    return new RewardsTransactionResultWrapper(true, null, lmpResult);
                } else{
                    return new RewardsTransactionResultWrapper(false, null, null);
                }
            } else{
                if(redeemAmountFromLoyalty >= 0 && redeemAmountFromCatCard >= 0){
                    // 1. Create Cat Rewards transaction
                    RR_Rewards_Transaction__c xaction = null;
        
                    if (redeemAmountFromLoyalty > 0) {
                        xaction = new RedeemUtil().createRewardsTransactionShare(
                            loyaltyAccountId,
                            redeemAmountFromLoyalty
                        );
                    }
                    // 2. Create VPP Account
                    Account vppAccount = new RedeemUtil().createVirtualAccountShare(
                        loyaltyAccountId,
                        redeemAmountFromLoyalty,
                        redeemAmountFromCatCard
                    );
                    // 3. Quick unsuccessful exit if Virtual Account (VPP) was not created
                    if (vppAccount == null) {
                        // Indicates there is an error
                        return new RewardsTransactionResultWrapper(false, null, null);
                    }
                    // 4. Callout to TSYS first
                    callTSYS(vppAccount.ID);
                    // 5. Create Rewards Redemption details
                    // Validation Rule: Virtual Account (VPP) is mandatory for Redemption Details.
                    List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
                    if (redeemAmountFromLoyalty > 0 && xaction != null) {
                        RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = Date.today(),
                            RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                            RR_Cat_Reward_Transaction_ID__c = xaction.ID,
                            RR_Redemption_Bucket_Amount__c = redeemAmountFromLoyalty,
                            RR_Virtual_Account__c = vppAccount.ID,
                            // Currency of VPP should have been associated with Loyalty Account's currency already
                            CurrencyIsoCode = vppAccount.CurrencyIsoCode
                        );
                        detailList.add(loyaltyRewardsDetail);
                    }
                    if (String.isNotBlank(catCardAccountId) && redeemAmountFromCatCard > 0) {
                        RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = Date.today(),
                            RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                            RR_Redemption_Bucket_Amount__c = redeemAmountFromCatCard,
                            RR_Cat_Card_Corp_Account__c = catCardAccountId,
                            RR_Virtual_Account__c = vppAccount.ID,
                            // Currency of VPP should have been associated with Loyalty Account's currency already
                            CurrencyIsoCode = vppAccount.CurrencyIsoCode
                        );
                        detailList.add(catCardRewardsDetail);
                    }
                    if (detailList.size() > 0) {
                        new RedeemUtil().createRewardsRedemptionDetailShare(loyaltyAccountId, detailList);
                    }
                    // Indicates everything succeeded
                    return new RewardsTransactionResultWrapper(true, null, vppAccount.ID);
                }
                return new RewardsTransactionResultWrapper(false, 'Can\'t redeem negative amounts', null);
            }
    }

    public static RewardsTransactionResultWrapper createRewardsTransactionMX(
        String loyaltyAccountId,
        String catCardAccountId,
        Decimal redeemAmountFromLoyalty,
        Decimal redeemAmountFromCatCard,
        Boolean isLMPEnabled
    ) {
        String lmpResult = 'Failure';
        if(isLMPEnabled){
            lmpResult = GC_LMP_RedemptionController.lmpRedemptionProcess(loyaltyAccountId, catCardAccountId, redeemAmountFromLoyalty, redeemAmountFromCatCard, true);
            if(lmpResult != 'Failure'){
                return new RewardsTransactionResultWrapper(true, null, lmpResult);
            } else{
                return new RewardsTransactionResultWrapper(false, null, null);
            }
        } else{
            if(redeemAmountFromLoyalty >= 0 && redeemAmountFromCatCard >= 0){
                // 1. Create Cat Rewards transaction
                RR_Rewards_Transaction__c xaction = null;

                if (redeemAmountFromLoyalty > 0) {
                    xaction = new RedeemUtil().createRewardsTransactionShare(
                        loyaltyAccountId,
                        redeemAmountFromLoyalty
                    );
                }

                Account loyaltyAccountData = new RedeemUtil().getLoyaltyAccountData(loyaltyAccountId);
                String countryAcronym = loyaltyAccountData.Source__c.substring(0, 2);
                GC_RR_Countries_Config__mdt InternationalProgramData = new RedeemUtil().getProgramIDByCountrySource(countryAcronym);
                //CPC_Prepaid_Program__c InternationalProgramData = new RedeemUtil().getProgramIDByCountrySource(countryAcronym);
                Account catCreditAccount = new RedeemUtil().getcatCreditAccountByLoyaltyAccountId(loyaltyAccountId);

                //2. Create Cat Prepaid Credit
                CPC_Prepaid_Credit__c catCreditRecord = new CPC_Prepaid_Credit__c();
                List<CPC_Prepaid_Credit__c> catCreditRecordsToInsert = new List<CPC_Prepaid_Credit__c>();
                List<Account> catCreditAccountsToInsert = new List<Account>();
                List<Database.SaveResult> catCreditInsertResult;
                List<Database.SaveResult> catCreditAccountInsertResult;
                Boolean catCreditAccountCreated = false;
                String catCreditId;
                /*
                There are 3 scenarios that we need to check:

                1. If there's a Cat Credit Account (Parameter) linked to the Loyalty Account we just need to create a Cat Credit record
                    linked to that Account. 
                2. If there's not a Cat Credit Account (Parameter) linked to the Loyalty we need to look for a Cat Credit that has the same CCID 
                    that the Loyalty Account,if there's any we create the Cat Credit record linked to that Account.
                3. Last thing, if we can't find a Cat Card by the Loyalty Account CCID we need to create one and then create the Cat Credit
                    linked to the Account created before.
                */
                
                if(catCreditAccount != null){
                    catCreditRecord.Account__c = catCreditAccount.Id;
                    catCreditRecord.CurrencyIsoCode = catCreditAccount.CurrencyIsoCode;
                    catCreditRecord.Source__c = catCreditAccount.SOURCE__c;
                    catCreditRecord.CPC_Effective_Start_Date__c = System.today();
                    catCreditRecord.CPC_Expiration_Date__c = System.today().addYears(2);
                    catCreditRecord.CPC_Email_Certificate_Status__c = '';
                    catCreditRecord.CPC_Status__c = 'Active';
                    catCreditRecord.CPC_Amount_Issued__c = (redeemAmountFromLoyalty + redeemAmountFromCatCard);
                    catCreditRecord.CPC_Prepaid_Program__c = InternationalProgramData.Program_Id__c;
                    catCreditRecord.CPC_Credit_Type__c = 'Rewards';
                    catCreditRecordsToInsert.add(catCreditRecord);
                    catCreditInsertResult = new RedeemUtil().createcatCreditShare(catCreditRecordsToInsert);
                    if(catCreditInsertResult[0].isSuccess()){
                        catCreditId = catCreditInsertResult[0].getId();
                    }
                }

                else{
                    catCreditAccount = new RedeemUtil().getcatCreditAccountByCCID(loyaltyAccountId);
                    
                    if(catCreditAccount != null){
                        //DM 08/2024 - Update CPC Account Relationship
                        List<Account> catCreditListToUpdate = new List<Account>();
                        catCreditAccount.RR_Loyalty_Account_ID__c = loyaltyAccountId;
                        catCreditListToUpdate.add(catCreditAccount);
                        new RedeemUtil().updateCatCreditAccount(catCreditListToUpdate);
                        catCreditRecord.Account__c = catCreditAccount.Id;
                        catCreditRecord.CurrencyIsoCode = catCreditAccount.CurrencyIsoCode;
                        catCreditRecord.Source__c = catCreditAccount.SOURCE__c;
                        catCreditRecord.CPC_Effective_Start_Date__c = System.today();
                        catCreditRecord.CPC_Expiration_Date__c = System.today().addYears(2);
                        catCreditRecord.CPC_Email_Certificate_Status__c = '';
                        catCreditRecord.CPC_Status__c = 'Active';
                        catCreditRecord.CPC_Amount_Issued__c = (redeemAmountFromLoyalty + redeemAmountFromCatCard);
                        catCreditRecord.CPC_Prepaid_Program__c = InternationalProgramData.Program_Id__c;
                        catCreditRecord.CPC_Credit_Type__c = 'Rewards';
                        catCreditRecordsToInsert.add(catCreditRecord);
                        catCreditInsertResult = new RedeemUtil().createcatCreditShare(catCreditRecordsToInsert);
                        if(catCreditInsertResult[0].isSuccess()){
                            catCreditId = catCreditInsertResult[0].getId();
                        }
                    }

                    
                    else {
                        Account catCreditAccountToCreate = new Account(
                            Name = loyaltyAccountData.Name,
                            CurrencyIsoCode = loyaltyAccountData.CurrencyIsoCode,
                            Country__c = loyaltyAccountData.Source__c.substring(0, 2),
                            Account_Country__c= loyaltyAccountData.Source__c.substring(0, 2),
                            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                            GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
                            SOURCE__c = loyaltyAccountData.Source__c.substring(0, 2) + '_CPC',
                            RR_Loyalty_Account_ID__c = loyaltyAccountData.Id // Check if it's needed to link the lty account
                        );
                        List<Account> catCardAccountInsertList = new List<Account>();
                        catCardAccountInsertList.add(catCreditAccountToCreate);
                        catCreditAccountInsertResult = new RedeemUtil().createcatCreditAccountsShare(catCardAccountInsertList);
                        
                        if(catCreditAccountInsertResult[0].isSuccess()){
                            catCreditAccountCreated = true;
                            //Attempt to grab newly Inserted Cat Credit Account
                            Account insertedCatCreditAccount = new Account(Id = catCreditAccountInsertResult[0].getId());
                            catCreditAccount = insertedCatCreditAccount;
                            catCreditRecord.Account__c = catCreditAccountInsertResult[0].getId();
                            catCreditRecord.CurrencyIsoCode = catCreditAccountToCreate.CurrencyIsoCode;
                            catCreditRecord.Source__c = catCreditAccountToCreate.SOURCE__c;
                            catCreditRecord.CPC_Effective_Start_Date__c = System.today();
                            catCreditRecord.CPC_Expiration_Date__c = System.today().addYears(2);
                            catCreditRecord.CPC_Email_Certificate_Status__c = '';
                            catCreditRecord.CPC_Status__c = 'Active';
                            catCreditRecord.CPC_Amount_Issued__c = (redeemAmountFromLoyalty + redeemAmountFromCatCard);
                            catCreditRecord.CPC_Prepaid_Program__c = InternationalProgramData.Program_Id__c;
                            catCreditRecord.CPC_Credit_Type__c = 'Rewards';
                            catCreditRecordsToInsert.add(catCreditRecord);
                            catCreditInsertResult = new RedeemUtil().createcatCreditShare(catCreditRecordsToInsert);
                            if(catCreditInsertResult[0].isSuccess()){
                                catCreditId = catCreditInsertResult[0].getId();
                            }
                        }
                    }
                }

                GC_RR_Countries_Config__mdt countryConfig = [SELECT Id, LMP_Rewards_Redemption_Detail_Enabled__c, FiServ_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: loyaltyAccountData.Source__c.left(2) WITH USER_MODE LIMIT 1];
                if(!countryConfig.FiServ_Enabled__c){
                    // 3. Create Rewards Redemption details
                    List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
                    
                    if (redeemAmountFromLoyalty > 0 && xaction != null) {
                        RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = Date.today(),
                            RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                            RR_Cat_Reward_Transaction_ID__c = xaction.ID,
                            RR_Redemption_Bucket_Amount__c = redeemAmountFromLoyalty,
                            //RR_Virtual_Account__c = vppAccount.ID,
                            RR_Cat_Credit_ID__c = catCreditRecord.Id,
                            CurrencyIsoCode = loyaltyAccountData.CurrencyIsoCode
                        );
                        detailList.add(loyaltyRewardsDetail);
                    }
                    
                    if (String.isNotBlank(catCreditAccount.Id) && redeemAmountFromCatCard > 0 && (xaction == null)) {
                        RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = Date.today(),
                            RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                            //RR_Cat_Reward_Transaction_ID__c = xaction.ID,
                            RR_Redemption_Bucket_Amount__c = redeemAmountFromCatCard,
                            RR_Cat_Card_Corp_Account__c = catCardAccountId,
                            //RR_Virtual_Account__c = vppAccount.ID, 
                            RR_Cat_Credit_ID__c = catCreditRecord.Id,
                            CurrencyIsoCode = loyaltyAccountData.CurrencyIsoCode
                        );
                        detailList.add(catCardRewardsDetail);
                    } else if (String.isNotBlank(catCreditAccount.Id) && redeemAmountFromCatCard > 0) {
                        RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = Date.today(),
                            RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                            //RR_Cat_Reward_Transaction_ID__c = xaction.ID,
                            RR_Redemption_Bucket_Amount__c = redeemAmountFromCatCard,
                            RR_Cat_Card_Corp_Account__c = catCardAccountId,
                            //RR_Virtual_Account__c = vppAccount.ID,
                            RR_Cat_Credit_ID__c = catCreditRecord.Id,
                            CurrencyIsoCode = loyaltyAccountData.CurrencyIsoCode
                        );
                        detailList.add(catCardRewardsDetail);
                    }
                    if (detailList.size() > 0) {
                        new RedeemUtil().createRewardsRedemptionDetailShare(loyaltyAccountId, detailList);
                    }
                }
                // Indicates everything succeeded
                return new RewardsTransactionResultWrapper(true, null , catCreditId);
            }
            return new RewardsTransactionResultWrapper(false, 'Can\'t redeem negative amounts', null);
        }
    }

    public static String getCustomerServicePhone(){
        String supportNumber = new RedeemUtil().getCustomerServicePhoneShare();
        return supportNumber;
    }

    @AuraEnabled
    public static String getFormattedCustomLabelByName(String customLabelName){
        String customLabel;
        String customerPhone = getCustomerServicePhone();
        customLabel = new RedeemUtil().getFormattedCustomLabelByNameShare(customLabelName, customerPhone);
        return customLabel;
    }

    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class RedeemUtil {

        // Note that access level is SYSTEM_MODE here since this is inside Inner class
        private final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
        //MCF Contact does not have FLS or Sharing to Member Currency
        private Decimal getLoyaltyMemberAmount(String currentLoyaltyAccountId){
            Decimal memberPointsBalance = 0;
            //LoyaltyMemberCurrency currentMemberBalance;
            List<LoyaltyMemberCurrency> currentMemberBalance = [SELECT Id, PointsBalance FROM LoyaltyMemberCurrency WHERE LoyaltyMember.AccountId =: currentLoyaltyAccountId AND Name = 'Points' LIMIT 1];
            if(!currentMemberBalance.isEmpty()){
                memberPointsBalance = currentMemberBalance[0].PointsBalance;
            }
            return memberPointsBalance;
        }

        private String getContactEmailShare(Id loyaltyAccountId) {
            try {
                // Commented for US-51655 security vulnerabilities--> start 
                if(String.isNotblank(loyaltyAccountId)){
                // Commented for US-51655 security vulnerabilities--> end 
                        List<Contact> contactEmails = [
                            SELECT Email
                            FROM Contact
                            WHERE (
                                (AccountId = :loyaltyAccountId)
                                OR
                                (
                                    Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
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
                            LIMIT 1
                        ];
                    if (!contactEmails.isEmpty()) {
                        return contactEmails[0].Email;
                    }

                }
                return null;
            } catch(Exception e) {
                logError(e, 'getContactEmail', '');
                throw new AuraHandledException(e.getMessage());
            }
        }

        private String getContactNameShare(Id loyaltyAccountId) {
            try {
                // Commented for US-51655 security vulnerabilities--> start 
                if(String.isNotblank(loyaltyAccountId)){
                // Commented for US-51655 security vulnerabilities--> end 
                    List<Contact> contactName = [
                        SELECT Name
                        FROM Contact
                        WHERE (
                            (AccountId = :loyaltyAccountId)
                            OR
                            (
                                Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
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
                        LIMIT 1
                    ];
                if (!contactName.isEmpty()) {
                    return contactName[0].Name;
                }

                }
                return null;
            } catch(Exception e) {
                logError(e, 'getContactName', '');
                throw new AuraHandledException(e.getMessage());
            }
        }

        private String getContactMobileShare(Id loyaltyAccountId) {
            try {
                // Commented for US-51655 security vulnerabilities--> start 
                if(String.isNotBlank(loyaltyAccountId)) {
                // Commented for US-51655 security vulnerabilities--> end 
                    List <Contact> contactData = [
                        SELECT Name, Mobile_Country_Code__c, MobilePhone
                        FROM Contact
                        WHERE (
                            (AccountId = :loyaltyAccountId)
                            OR
                            (
                                Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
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
                        LIMIT 1
                    ];
                    if(!contactData.isEmpty()){
                        if (contactData[0].Mobile_Country_Code__c != null && contactData[0].MobilePhone != null) {
                            String mobileCountryCode = contactData[0].Mobile_Country_Code__c;
                            String mobileToReturn = mobileCountryCode.substringBetween('(',')') + ' ' + contactData[0].MobilePhone;
                            return mobileToReturn;
                        }
                    }
                }
                return null;
            } catch(Exception e) {
                logError(e, 'getContactMobile', '');
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        private Decimal getRedemptionMultiplyingFactorShare(String countryCode) {
            GC_RR_Countries_Config__mdt setting = GC_RR_Countries_Config__mdt.getInstance(countryCode);
            if (setting == null) {
                return 1;  // default value
            }
            return setting.Redemption_Multiplying_Factor__c;
        }

        private RR_Rewards_Transaction__c createRewardsTransactionShare(Id loyaltyAccountId,Decimal redeemAmountFromLoyalty) {
            // 1. Get Loyalty Account from DB
            Account acc = null;
            try {
                acc = [
                    SELECT ID, AccountNumber, CurrencyIsoCode, SOURCE__c, RR_CCID__c, RR_Total_Cat_Rewards_Balance__c
                    FROM Account
                    WHERE ID = :loyaltyAccountId
                    WITH SECURITY_ENFORCED
                ];
            } catch(Exception e) {
                logError(e, 'createRewardsTransaction::query::account', '');
                throw new AuraHandledException(e.getMessage());
            }
            if (acc == null) {
                return null;
            }

            // 2. Create new Rewards Transaction object
            RR_Rewards_Transaction__c xaction = new RR_Rewards_Transaction__c(
                RR_Loyalty_Account_ID__c = acc.ID,
                Source__c = acc.SOURCE__c,
                //RR_Loyalty_Account_Number__c = acc.AccountNumber,
                RR_CCID__c = acc.RR_CCID__c,
                RR_Transaction_Date__c = Date.today(),
                RR_Reward_Transaction_Type__c = 'Redemption',
                // TODO: Double-check if it should be -1 * (redeemAmountFromLoyalty + redeemAmountFromCatCard)
                RR_Reward_Units_Earned__c = -1 * redeemAmountFromLoyalty,  // Insert as negative
                RR_Processing_Status__c = 'Processed',
                RR_Processing_Date__c = Datetime.now(),
                CurrencyIsoCode = acc.CurrencyIsoCode
                // TODO: Populate other fields later if needed
            );

            // 3. Insert new Rewards Transaction object securely
            secureSave.doInsert(xaction);
            
            Decimal totalBalance = 0;
            if (acc.RR_Total_Cat_Rewards_Balance__c != null) {
                totalBalance = acc.RR_Total_Cat_Rewards_Balance__c;
            }

            // 4. Update RR_Total_Cat_Rewards_Balance__c field of Loyalty Account securely
            Decimal updatedBalance = totalBalance + xaction.RR_Reward_Units_Earned__c;

            acc.RR_Total_Cat_Rewards_Balance__c = updatedBalance;
            secureSave.doUpdate(acc);

            // 5. Get Rewards Transaction Number (i.e. AutoNumber generated after insert)
            //System.debug('Inserted Rewards Transaction ID: ' + xaction.ID);
            //System.debug('Inserted Rewards Transaction Name: ' + xaction.Name);
            RR_Rewards_Transaction__c recordedXaction = null;
            try {
                recordedXaction = [
                    SELECT ID, Name
                    FROM RR_Rewards_Transaction__c
                    WHERE ID = :xaction.ID
                    WITH SECURITY_ENFORCED
                ];
            } catch(Exception e) {
                logError(e, 'createRewardsTransaction::query::xaction', '');
                throw new AuraHandledException(e.getMessage());
            }
            if (recordedXaction == null) {
                return null;
            }
            return recordedXaction;
        }

        private Account createVirtualAccountShare(ID loyaltyAccountId, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard) {
            // 1. Get Loyalty Account from DB
            Account acc = null;
            try {
                acc = [
                    SELECT ID, Name, CurrencyIsoCode, Dealer_Name__c,Dealer_Code_del__c , SOURCE__c
                    FROM Account
                    WHERE ID = :loyaltyAccountId
                    WITH SECURITY_ENFORCED
                ];
            } catch(Exception e) {
                logError(e, 'createVirtualAccount::query::account', '');
                throw new AuraHandledException(e.getMessage());
            }
            if (acc == null) {
                return null;
            }

            // 2. Calculate expiration date, taking the leap years into consideration
            Integer expirationDays = 0;
            Datetime todayDate = System.now();
            Datetime nextYearToday = todayDate.addYears(1);
            Boolean isThisYearLeap = Date.isLeapYear(todayDate.Year());
            Boolean isNextYearLeap = Date.isLeapYear(nextYearToday.Year());
            
            // TODO: This doesn't look exactly right. Double-check!!!
            if (isThisYearLeap && todayDate.Month() <= 2) {
                expirationDays = LEAP_YEARS_DAYS + 1;
            } else if (isNextYearLeap && todayDate.Month() >= 2) {
                expirationDays = LEAP_YEARS_DAYS + 1;
            } else {
                expirationDays = NON_LEAP_YEARS_DAYS + 1;
            }   

            // 3. Populate fields for VPP account
            String arCountry = acc.SOURCE__c.left(2);
            Decimal totalRedeemAmount = redeemAmountFromLoyalty + redeemAmountFromCatCard;
            Account vppAccount = new Account(
                RecordTypeId = VIRTUAL_ACCOUNT_TYPE_ID,
                RR_Loyalty_Account_ID__c = acc.ID,
                ParentId = acc.ID,
                Name = acc.Name,
                Account_AR_Country__c = arCountry,
                Prepaid_Currency__c = acc.CurrencyIsoCode,
                CurrencyIsoCode = acc.CurrencyIsoCode,
                Email_to_send_Certificate__c = getContactEmailShare(acc.ID),
                Customer_Contact_Name__c = getContactName(acc.ID),
                Phone_Number__c = (getContactMobileShare(acc.ID) != null) ? getContactMobileShare(acc.ID) : '',
                Account_Status__c = ACCOUNT_STATUS_ACTIVE,
                Credit_Expiration_Date__c = Date.today().addDays(expirationDays - 1).addYears(1),
                Effective_Start_Date__c = Date.today().addDays(0),
                Prepaid_Credit_Amount__c = totalRedeemAmount,  // TODO: Sanity check!!!
                Available_Amount__c = totalRedeemAmount,   // TODO: Sanity check!!!
                GC_CA_Email_Certificate_Status__c = '',
                //Program_Name__c = acc.Name,
                Dealer_Name__c = String.isBlank(acc.Dealer_Name__c) ? system.label.GC_TYSYS_None : acc.Dealer_Name__c,
                Credit_Type__c = CREDIT_TYPE,
                TYSYS_Callout__c = true
            );

            if(!String.isBlank(acc.Dealer_Code_del__c)){
                vppAccount.Dealer_Code_del__c = acc.Dealer_Code_del__c;
                vppAccount.Dealer_Code__c = acc.Dealer_Code_del__c;
            }
            

            // 4. Get PAN from country object
            QueryEditor queryCountryResult = new QueryEditor('TA_Country__c', 'WHERE Country_Code__c =\''+ arCountry + '\'');
            List<TA_Country__c> countryList = (List<TA_Country__c>)queryCountryResult.ResultSet; 
           
            if (countryList.size() > 0) {
                if (countryList[0].GC_CA_PAN__c != null) {
                 //  Get accountName for PAN from country object
                    QueryEditor queryPANAccountResult = new QueryEditor('Account', 'WHERE AccountNumber =\''+ countryList[0].GC_CA_PAN__c + '\'');
                    List<Account> accountList = (List<Account>)queryPANAccountResult.ResultSet; 
                    vppAccount.Program_Name__c = accountList.size() > 0 ? accountList[0].Name : '';
                    vppAccount.PAN__c = countryList[0].GC_CA_PAN__c;
                }
                if (countryList[0].GC_CA_Rewards_Source_DB__c != null) {
                    vppAccount.SOURCE__c = countryList[0].GC_CA_Rewards_Source_DB__c;
                }
            }

            // 5. Insert new VPP Account object securely
            secureSave.doInsert(vppAccount);
            return vppAccount;
        }

        private void createRewardsRedemptionDetailShare(Id loyaltyAccountId, List<RR_Rewards_Redemption_Detail__c> detailList) {
            // 1. Get Loyalty Account from DB
            Account acc = null;
            try {
                acc = [
                    SELECT ID, SOURCE__c
                    FROM Account
                    WHERE ID = :loyaltyAccountId
                    WITH SECURITY_ENFORCED
                ];
            } catch(Exception e) {
                logError(e, 'createRewardsRedemptionDetail::query::account', '');
                throw new AuraHandledException(e.getMessage());
            }
            // 2. Sanitize RR_Rewards_Redemption_Detail__c objects to pass through validation rules
            List<RR_Rewards_Redemption_Detail__c> sanitizedDetails = new List<RR_Rewards_Redemption_Detail__c>();
            for (RR_Rewards_Redemption_Detail__c detail : detailList) {
                if (detail.RR_Redemption_Bucket__c == CAT_CARD_REWARDS_TYPE) {
                    Id catCardAccountId = detail.RR_Cat_Card_Corp_Account__c;
                    Account catCardAccount = [
                        SELECT ID, CurrencyIsoCode
                        FROM Account
                        WHERE ID = :catCardAccountId
                        WITH SECURITY_ENFORCED
                    ];
                    detail.CurrencyIsoCode = catCardAccount.CurrencyIsoCode;
                } else if (detail.RR_Redemption_Bucket__c == CAT_REWARDS_TYPE) {
                } else {
                    throw new AuraHandledException('Invalid Redemption Bucket: ' + detail.RR_Redemption_Bucket__c);
                }
                // Also, update Source__c from Loyalty Account
                if (acc != null) {
                    detail.Source__c = acc.SOURCE__c;
                }
                sanitizedDetails.add(detail);
            }
            //System.debug('sanitizedDetails: ' + sanitizedDetails);
            // 3. Insert sanitized RR_Rewards_Redemption_Detail__c objects securely
            //System.debug('Testing: sanitizedDetails --> ' + sanitizedDetails);
            secureSave.doInsert(sanitizedDetails);
        }

        private void updateEmailCertificateStatusShare(Id vppAcountId, String emailToSend) {
            //System.debug('Contact Name returned: ' + getContactName(vppAcountId));
            // 1. Get VPP Account from DB
            Account vppAccount = null;
            try {
                vppAccount = [
                    SELECT ID, Email_to_send_Certificate__c, GC_CA_Email_Certificate_Status__c,RR_Loyalty_Account_ID__c
                    FROM Account
                    WHERE ID = :vppAcountId
                    WITH SECURITY_ENFORCED
                ];
            } catch(Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
                logError(e, 'updateEmailCertificateStatus::query', '');
                throw new AuraHandledException(e.getMessage());
            }
            // 2. Update the fields securely
            if (vppAccount != null) {
                vppAccount.Email_to_send_Certificate__c = emailToSend;
                vppAccount.GC_CA_Email_Certificate_Status__c = EMAIL_CERTIFICATE_STATUS;
                vppAccount.Customer_Contact_Name__c = getContactName(vppAccount.RR_Loyalty_Account_ID__c);
                secureSave.doUpdate(vppAccount);
            }
        }

        // Update Email Certificate Status to Certificate Resend on Cat Credit
        private void updateCreditsEmailCertificateStatusShare(Id catCreditId) {
            // 1. Get Cat Credit Record from DB
            CPC_Prepaid_Credit__c catCredit = null;
            try {
                catCredit = [
                    SELECT ID, Name, CPC_Effective_Start_Date__c, CPC_Email_Certificate_Status__c,Account__c
                    FROM CPC_Prepaid_Credit__c
                    WHERE ID = :catCreditId
                    WITH USER_MODE
                ];
            } catch(Exception e) {
                logError(e, 'updateCreditsEmailCertificateStatus::query', '');
                throw new AuraHandledException(e.getMessage());
            }
            // 2. Update the fields securely
            if (catCredit != null) {
                catCredit.CPC_Email_Certificate_Status__c = EMAIL_CERTIFICATE_STATUS;
                secureSave.doUpdate(catCredit);
            }
        }

        private String getCustomerServicePhoneShare(){
            Id userId = UserInfo.getUserId();
            List<User> userData = new List<User>();
            userData = [SELECT Portal_Country__c FROM User WHERE Id =: userId WITH SECURITY_ENFORCED];
            String userPortalCountry = userData[0].Portal_Country__c;
            TA_Country__c userSupportData = new TA_Country__c(); 
            userSupportData = [SELECT Id, GC_RR_Cat_Vantage_Support_Phone_Number__c FROM TA_Country__c WHERE Country_Code__c =: userPortalCountry WITH SECURITY_ENFORCED LIMIT 1];
            String supportPhone = userSupportData.GC_RR_Cat_Vantage_Support_Phone_Number__c;
            return supportPhone;
        }

        private String getFormattedCustomLabelByNameShare(String customLabelName, String customerSupportPhone){
            String customLabel;
            String unformattedLabel;
            if(customLabelName == 'GC_RR_Multiple_Cat_Cards_Error_Message'){
                unformattedLabel = System.Label.GC_RR_Multiple_Cat_Cards_Error_Message;
            }else if(customLabelName == 'GC_RR_VIP_Cat_Card_Account_Linked') {
                unformattedLabel = System.Label.GC_RR_VIP_Cat_Card_Account_Linked;
            }else if(customLabelName == 'GC_RR_CatCardPastDue75Days') {
                unformattedLabel = System.Label.GC_RR_CatCardPastDue75Days;
            }
            else {
                unformattedLabel = System.Label.GC_RR_No_Rewards_Contact_Found_Error;
            }
            List<Object> parameters = new List<Object> {customerSupportPhone};
            customLabel = String.format(unformattedLabel, parameters);
            return customLabel;
        }

        private Account getcatCreditAccountByCCID(Id loyaltyAccountId){
            
            // Get the CCID from the loyalty Account
            Account loyaltyAccountData = new Account();
            loyaltyAccountData = [SELECT Id,  RR_CCID__c,Source__c FROM Account WHERE Id =: loyaltyAccountId WITH SECURITY_ENFORCED LIMIT 1];
            String catCreditSource = loyaltyAccountData.Source__c.left(3) + 'CPC';
            // Search for a Cat Card with the same CCID that the loyalty account
            //DM 08/2024 - Add Null CCID Check and Source Database match to CCID check
            if(loyaltyAccountData.RR_CCID__c != null && loyaltyAccountData.RR_CCID__c != ''){
                try{
                    Account catCreditAccountData = new Account();
                    catCreditAccountData = [SELECT Id, SOURCE__c, CurrencyIsoCode FROM Account WHERE RR_CCID__c =: loyaltyAccountData.RR_CCID__c AND GC_Record_Type__c = 'Prepaid_Credit_Account_Type'  AND Source__c =: catCreditSource WITH SECURITY_ENFORCED LIMIT 1];
    
                    return catCreditAccountData;
                }
                catch(QueryException e){
                    System.debug('Generic catch exception occurred.');
                }
            }

            return null;
            
        }

        private Account  getcatCreditAccountByLoyaltyAccountId(Id loyaltyAccountId){
            
            // Get the CCID from the loyalty Account
            Account loyaltyAccountData = new Account();
            loyaltyAccountData = [SELECT Id,  RR_CCID__c FROM Account WHERE Id =: loyaltyAccountId WITH SECURITY_ENFORCED LIMIT 1];
            
            // Search for a Cat Card with the same CCID that the loyalty account
            try{
                Account catCreditAccountData = new Account();
                catCreditAccountData = [SELECT Id, SOURCE__c, CurrencyIsoCode FROM Account WHERE RR_Loyalty_Account_ID__c =: loyaltyAccountData.Id AND GC_Record_Type__c = 'Prepaid_Credit_Account_Type' WITH SECURITY_ENFORCED LIMIT 1];

                return catCreditAccountData;
            }
            catch(QueryException e){
                System.debug('Generic catch exception occurred.');
            }

            return null;
            
        }

        private Account getLoyaltyAccountData(Id loyaltyAccountId){
            Account loyaltyAccountData = new Account();
            loyaltyAccountData = [SELECT Id, Name, CurrencyIsoCode, Country__c, SOURCE__c FROM Account WHERE Id =: loyaltyAccountId WITH SECURITY_ENFORCED LIMIT 1];

            return loyaltyAccountData;
        }

        private GC_RR_Countries_Config__mdt getProgramIDByCountrySource(String countryAcronym){
            String filter = '%\'' + String.escapeSingleQuotes(countryAcronym) + '\'%';
            try{
                GC_RR_Countries_Config__mdt program = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: countryAcronym WITH USER_MODE LIMIT 1];
                //CPC_Prepaid_Program__c program = [SELECT Id, Name FROM CPC_Prepaid_Program__c WHERE Name LIKE:  filter  WITH SECURITY_ENFORCED LIMIT 1];
                return program;
            }
            catch(QueryException e){
                System.debug('Generic catch exception occurred.');
            }
            return null;
        }

        private List<Contact> getContactShare(String email){
            List<Contact> allContactList = new List<Contact>();
            try{
                allContactList = [SELECT Id, Name, Email, Eligible_for_SMC__c From Contact Where Email =: email AND Email <> null  WITH SECURITY_ENFORCED];
                return allContactList;
            }
            catch(Exception e){
               // System.debug('Generic Catch Error');
                return new List<Contact>(); 
            }
        }
       
        private List<User> getUserDetailShare(Contact rewardsContact){
            String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            List<User> mcfUser = new List<User>();
            try{
                //Check if Rewards Contact is MCF User Contact or not and Get the Active MCF User whose email matches with rewards contact
                mcfUser = [SELECT Id, Email, ContactId, Portal_Country__c, LanguageLocaleKey FROM User Where IsActive = true And ProfileId = :profileId AND ContactId =: rewardsContact.Id AND Email =: rewardsContact.Email WITH SECURITY_ENFORCED LIMIT 1];
                if(mcfUser.isEmpty()){
                    mcfUser = [SELECT Id, Email, ContactId, Portal_Country__c, LanguageLocaleKey FROM User Where IsActive = true And ProfileId = :profileId AND Email =: rewardsContact.Email WITH SECURITY_ENFORCED LIMIT 1];
                }
                return mcfUser;
            }
            catch(Exception e){
               // System.debug('Generic Catch Error');
                return new List<User>(); 
            }
        }
       
        private List<Transaction_History__c> getRewardTransactionsHistoryData (Map<String, Object> paramMap){
            try{
                List<Transaction_History__c> transactionHistoryData=new List<Transaction_History__c>();
                String panNum=String.valueOf(paramMap.get('panNumber'));
                String vanNum=String.valueOf(paramMap.get('vanNumber'));
                Id accId = paramMap.get('id')!=null && String.isNotBlank(String.valueOf(paramMap.get('id'))) ?String.valueOf(paramMap.get('id')) :null;
                if(!String.isBlank(vanNum) || !String.isBlank(panNum)){
                    //QueryEditor userActivityQuery = new QueryEditor('Transaction_History__c', 'where VAN__c=\''+vanNum+'\' AND Account__r.Account_Classification_TSYS__c=\'' + INDIVIDUALACCOUNT + '\'');
                    //transactionHistoryData = (List<Transaction_History__c> ) userActivityQuery.ResultSet;
                    // Querying data for Transaction History associated with Virtual Account
                    transactionHistoryData = [SELECT Transaction_Date__c, Transacting_Dealer_Number_TSYS__c, Transacting_Dealer_Name_TSYS__c, Dealer_Inv_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Type_TSYS__c, Transaction_Description_TSYS__c, Virtual_Account__c From Transaction_History__c WHERE Virtual_Account__c =: accId AND Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT WITH SECURITY_ENFORCED];   
                 }
                 if(transactionHistoryData.isEmpty()){
                    System.debug('Get Rewards Transactions Model Data Error: List is Empty');
                }
                return transactionHistoryData;
            }catch(Exception e){
                logError(e,'getRewardTransactionsHistoryData','');
                throw new AuraHandledException(e.getMessage());
            }
        }
       
        private List<CPC_Prepaid_Credit_Transaction__c> getCatCreditsTransactionsHistoryData (Map<String, Object> paramMap){
            try{
                List<CPC_Prepaid_Credit_Transaction__c> prepaidCreditTransactions = new List<CPC_Prepaid_Credit_Transaction__c>();
                String vanNum = String.valueOf(paramMap.get('vanNumber'));
                string catCreditId = string.valueOf(paramMap.get('id'));
                if(!String.isBlank(vanNum) && catCreditId != null){
                    // Querying data for Cat Credit Transactions associated with Cat Credits
                    prepaidCreditTransactions = [SELECT CPC_Transaction_Date__c,  CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Code__c, CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c, CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c, CPC_Transaction_Amount__c, CPC_Transaction_Type__c, CPC_Transaction_Description__c FROM  CPC_Prepaid_Credit_Transaction__c WHERE CPC_Prepaid_Credit__c =: catCreditId WITH SECURITY_ENFORCED];
                }
                if(prepaidCreditTransactions.isEmpty()){
                    System.debug('Get Cat Credits Transactions History Data Error: List is Empty');
                }
                return prepaidCreditTransactions;
            }catch(Exception e){
                logError(e,'getCatCreditsTransactionsHistoryData','');
                throw new AuraHandledException(e.getMessage());
            }
        }

        private List<Database.SaveResult> createcatCreditShare(List<CPC_Prepaid_Credit__c> catCreditListToInsert){
            return SecureSave.doInsert(catCreditListToInsert);
        }

        private List<Database.SaveResult> updateCatCreditAccount(List<Account> catCreditListToUpdate){
            return SecureSave.doUpdate(catCreditListToUpdate);
        }

        private List<Database.SaveResult> createcatCreditAccountsShare(List<Account> catCardAccountListToInsert){
            return SecureSave.doInsert(catCardAccountListToInsert);
        }
        
        private void setEmailCertificate(List<Account> vppAccountDetails){
            try{
                secureSave.doUpdate(vppAccountDetails);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        private void setCatCreditEmailCertificate(List<CPC_Prepaid_Credit__c> catCreditDetails){
            try{
                secureSave.doUpdate(catCreditDetails);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        private void updateContactInfo(List<Contact> conList){
            try{
                secureSave.doUpdate(conList);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }

    @future(callout=true)
    private static void callTSYS(Id vppAccountId) {
        if (Test.isRunningTest()) {
            //System.debug('No web callout for TSYS when test is running');
        } else {
            //System.debug('Testing: Calling callPrepaidAccount function');
            callPrepaidAccount(vppAccountId);
        }
    }

    public static string callPrepaidAccount(Id accountId){
        final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        //System.debug('Account ID (Parameter): ' + accountId);
        string responseString = '';
        List<Account> lstAccounts = [
            SELECT Id,Name,Effective_Start_Date__c,CurrencyIsoCode,Prepaid_Credit_Amount__c,Prepaid_Currency__c,Program_Name__c,Cat_Prepaid_Credit_Number__c,Email_to_send_Certificate__c,Dealer_Name__c,VAN__c,PAN__c,Account_AR_Country__c,TYSYS_Callout__c,Account_Status__c,Credit_Expiration_Date__c, Phone_Number__c 
            FROM Account 
            WHERE id =:accountId with USER_MODE
        ];
        
        //System.debug('lstAccounts: ' + lstAccounts);
        if(!lstAccounts.isEmpty()){
            if(lstAccounts[0].VAN__c != null){
                //System.debug('VAN__c != Null');
                responseString = Label.GC_CA_VAN_Exist;    
            } 
            else{
                //System.debug('VAN__c == Null');
                    String payload =  GC_CA_Web_PrepaidAccountcontroller.getAccounts(lstAccounts);
                    HttpRequest request = new HttpRequest();
                    HttpResponse response = new HttpResponse();
                    Http http= new Http();              
                    String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
                    String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
                    String addUri = GP_Properties__c.getInstance('GC_CA_Web_Requestvirtualacctnbrbycard').long_value__c;
                    String endpoint = namedCred + addEnv + addUri;
                    request.setEndpoint(endpoint);
                    request.setmethod('POST');
                    request.setTimeout(120000);
                    
                    request.setBody(payload);
                    //System.debug('Request@@@@@:'+request.getBody());
                    try {
                        if(!Test.isRunningTest()){
                            response = http.send(request);
                            //System.debug('Response@@@@ '+ response.toString());
                        }
                        if(response.getStatusCode() == 200 ){
                            Account accUpdate = new Account();
                            accUpdate.TYSYS_Callout__c = true;
                            accUpdate.id = lstAccounts[0].id;
                            //update accUpdate;  
                            secureSave.doUpdate(accUpdate);  
                        } 
                        responseString = Label.GC_CA_PrepaidButton; 
                        
                    } catch(System.CalloutException e) {
                        //System.debug('Generic Catch Error');
                        //System.debug('Generic Catch Error');
                        
                        responseString = response.toString();
                    }
            }
        }
        return responseString;
    }

    //used to get rewards Transactions for model in Rewards tab from Transaction History object
    @AuraEnabled
    public static List<Transaction_History__c> getRewardTransactionsModelData(String token) {
        try {
            // Deserialize the virtual account data
            // Commented for US-51655 security vulnerabilities--> start
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            String vanNum = String.valueOf(paramMap.get('vanNumber'));
            // Id accId = paramMap.get('id')==null ? null :String.valueOf(paramMap.get('id'));
            Id accId = paramMap.get('id')!=null && String.isNotBlank(String.valueOf(paramMap.get('id'))) ?String.valueOf(paramMap.get('id')) :null;

                // Commented for US-51655 security vulnerabilities--> start
                List<Account> accountList = [SELECT Id FROM Account WHERE Id = :accId WITH USER_MODE LIMIT 1];
                // Commented for US-51655 security vulnerabilities--> end
    
                if (!accountList.isEmpty()) {
                        // User Verification for Security Fix
                        Boolean isPortalUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
                        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
                        Boolean isUserVerified = false;
                        Id userId = UserInfo.getUserId();
    
                        if (isPortalUser) {
                            List<User> currentUser = [SELECT Id, ContactId FROM User WHERE Id = :userId WITH USER_MODE LIMIT 1];
                            if (currentUser.size() == 1) {
                                if (vanNum != null  && accId != null && vanNum !='') {
                                    // Ensure the user has an account contact relation to the virtual account
                                    List<AccountContactRelation> acc = new List<AccountContactRelation>();
                                    List<Account> virtualAccount = [SELECT Id, RR_Loyalty_Account_ID__c, Cat_Credit_Account_ID__c FROM Account WHERE Account.recordtype.DeveloperName = 'Virtual_Account_Type' AND Id = :accId WITH USER_MODE LIMIT 1];
                                    if(virtualAccount[0].RR_Loyalty_Account_ID__c <> null){
                                        acc = [SELECT Id, AccountId FROM AccountContactRelation WHERE Account.recordType.DeveloperName = 'Loyalty_Account_Type' AND ContactId = :currentUser[0].ContactId AND AccountId =: virtualAccount[0].RR_Loyalty_Account_ID__c WITH USER_MODE];
                                    }
                                    else if(virtualAccount[0].Cat_Credit_Account_ID__c <> null && virtualAccount[0].RR_Loyalty_Account_ID__c == null){
                                        acc = [SELECT Id, AccountId FROM AccountContactRelation WHERE Account.recordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND ContactId = :currentUser[0].ContactId AND AccountId =: virtualAccount[0].Cat_Credit_Account_ID__c WITH USER_MODE];
                                    }
                                    
                                    if (!acc.isEmpty()) {
                                        isUserVerified = true;
                                    }
                                } else {
                                    // If no virtual account information is provided, skip the API call
                                    isUserVerified = false;
                                }
                            }
                        }
    
                        // If the user is an internal user or has been verified, proceed with transaction history retrieval
                        if (isInternalUser || isUserVerified) {
                            if (Test.isRunningTest() && token == null) {
                                CalloutException e = new CalloutException();
                                e.setMessage('This is a constructed exception for test class!');
                                throw e;
                            }
                            List<Transaction_History__c> transactionHistoryData = new RedeemUtil().getRewardTransactionsHistoryData(paramMap);
                            return transactionHistoryData;
                        } else {
                            throw new AuraHandledException('Access denied: User does not have permission to access this virtual account.');
                        }
                } else {
                    throw new AuraHandledException('No account found for the provided loyaltyAccountId.');
                }
           
        } catch (Exception e) {
            logError(e, 'getRewardTransactionsModelData', '');
            throw new AuraHandledException(e.getMessage()+e.getLineNumber());
        }
    }

    //used to get rewards Transactions for model in Rewards tab from Cat Credit Transsactions object
    @AuraEnabled
    public static List<CPC_Prepaid_Credit_Transaction__c> getCatCreditTransactionsData(String token) {
        try {
            // Query to retrieve credit data and associated Account ID
            // Commented for US-51655 security vulnerabilities
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            Id catCreditId = paramMap.get('id') !=null ? string.valueOf(paramMap.get('id')):null;
            catCreditId = String.escapeSingleQuotes(catCreditId);
            List<CPC_Prepaid_Credit__c> lstCreditData = [
                SELECT Id, Name, CPC_Amount_Remaining__c, CPC_Expiration_Date__c, Account__c, 
                       CPC_Email_Certificate_Status__c, CPC_Effective_Start_Date__c, Account__r.RR_Loyalty_Account_ID__r.ID
                FROM CPC_Prepaid_Credit__c
                WHERE Id = :catCreditId  
                WITH USER_MODE
                LIMIT 1
            ];
    
            // Check if lstCreditData is not empty and retrieve accId
            if (!lstCreditData.isEmpty()) {
                // Commented for US-51655 security vulnerabilities--> start
                Id accId = lstCreditData[0].Account__r.ID;
                // Commented for US-51655 security vulnerabilities--> end
    
                // Perform access control check
                List<sObject> accCheck = AccessControllUtil.AccessCheck(accId);
    
                // Proceed only if accCheck has records
                if (accCheck.size() > 0) {
                    if (Test.isRunningTest() && token == null) {
                        CalloutException e = new CalloutException();
                        e.setMessage('This is a constructed exception for test class!');
                        throw e;
                    }
    
                    // Fetch Cat Credit Transactions Data
                    List<CPC_Prepaid_Credit_Transaction__c> catCreditTransactionData = new RedeemUtil().getCatCreditsTransactionsHistoryData(paramMap);
                    return catCreditTransactionData;
                } else {
                    throw new AuraHandledException('Access denied: User does not have permission to access this account.');
                }
            } else {
                throw new AuraHandledException('No credit data found for the provided catCreditData.');
            }
        } catch (Exception e) {
            // Log the error and throw an AuraHandledException
            logError(e, 'getCatCreditTransactionsData', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class RewardsTransactionResultWrapper {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public String message;
        @AuraEnabled public Id catCreditId;
        public RewardsTransactionResultWrapper(Boolean isSuccess, String message, Id catCreditId) {
            this.isSuccess = isSuccess;
            this.message = message;
            this.catCreditId = catCreditId;
        }
    }

    //wrapper class
    public class PrepaidCreditsWrapper{
        @AuraEnabled public List<Account> activeCredits;
        @AuraEnabled public List<Account> inActiveCredits;
        @AuraEnabled public Date systemCurrentDate;
        @AuraEnabled public String moreInfoUrl;
        public PrepaidCreditsWrapper(List<Account> activeCredits,List<Account> inActiveCredits,Date systemCurrentDate,String moreInfoUrl){
            this.activeCredits = activeCredits;
            this.inActiveCredits = inActiveCredits;
            this.systemCurrentDate=systemCurrentDate;
            this.moreInfoUrl=moreInfoUrl;
        }

    }
    public class RewardsBalAndAccountDetailWrapper{
        @AuraEnabled public GC_CA_Web_GetRewardBalance.WebResponse rewardsBalance;
        @AuraEnabled public List<Account> accountDetailList;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public boolean isAutoRedeem;
        public RewardsBalAndAccountDetailWrapper(GC_CA_Web_GetRewardBalance.WebResponse rewardsBalance,List<Account> accountDetailList,String contactEmail,boolean isAutoRedeem){
            this.rewardsBalance= rewardsBalance;
            this.accountDetailList= accountDetailList;
            this.contactEmail= contactEmail;
            this.isAutoRedeem = isAutoRedeem;
        }
    }

    public class VirtualAccCatCreditsWrapper{
        @AuraEnabled public List<String> catCreditIdList;
        @AuraEnabled public List<User> mcfUser;
        @AuraEnabled public Boolean isSmcCertificateEnabled;
        @AuraEnabled public Map<User,List<String>> catCreditIdUserMap;
        @AuraEnabled public List<Account> vppAccountDetails;
        @AuraEnabled public List<CPC_Prepaid_Credit__c> catCreditDetails;
        @AuraEnabled public Contact rewardsContact;
        @AuraEnabled public String alertSubtype;
        @AuraEnabled public String emailCertificateStatus;
        @AuraEnabled public String triggeredStatus;
        public VirtualAccCatCreditsWrapper(List<String> catCreditIdList,List<User> mcfUser,Boolean isSmcCertificateEnabled,Map<User,List<String>> catCreditIdUserMap, List<Account> vppAccountDetails, List<CPC_Prepaid_Credit__c> catCreditDetails, Contact rewardsContact, String alertSubtype, String emailCertificateStatus, String triggeredStatus){
            this.catCreditIdList = catCreditIdList;
            this.mcfUser = mcfUser;
            this.isSmcCertificateEnabled = isSmcCertificateEnabled;
            this.catCreditIdUserMap = catCreditIdUserMap;
            this.vppAccountDetails = vppAccountDetails;
            this.catCreditDetails = catCreditDetails;
            this.rewardsContact = rewardsContact;
            this.alertSubtype = alertSubtype;
            this.emailCertificateStatus = emailCertificateStatus;
            this.triggeredStatus = triggeredStatus;
        }
    }
}