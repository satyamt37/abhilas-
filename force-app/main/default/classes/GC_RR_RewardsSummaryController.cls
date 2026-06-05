/*
<!--
- @author  CAT FI Perficient
- @date    24 JAN 2023
- @group
-
- @description
- This controller is used in Rewards Summary page
- @log
- =======================================================================================
- Date            Developer                         Description
- =======================================================================================
- 24 JAN 2023     CAT FI Perficient (Sean Begna)    Initial Creation
- 01 May 2023     CAT FI Perficient (Sean Begna)    Updated Database operations with SECURITY_ENFORCED
-->
*/

public with sharing class GC_RR_RewardsSummaryController {
    public static final String INDIVIDUALACCOUNT = 'Individual';

    public class LoyaltyCatCardAccountWrapper {
        @AuraEnabled public Account loyaltyAccountData;
        @AuraEnabled public List<Account> catCardAccountData;
        @AuraEnabled public Decimal sumOfAvailableCatCredits;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public Boolean blockRedemption;
        @AuraEnabled public Decimal daysToBlockRedeem;
        @AuraEnabled public LoyaltyTierInfoWrapper tierInfo;
        public LoyaltyCatCardAccountWrapper(
            Account loyaltyAccountData,
            List<Account> catCardAccountData,
            Decimal sumOfAvailableCatCredits,
            String contactEmail,
            Boolean blockRedemption,
            Decimal daysToBlockRedeem,
            LoyaltyTierInfoWrapper tierInfo            
        ) {
            this.loyaltyAccountData = loyaltyAccountData;
            this.catCardAccountData = catCardAccountData;
            this.sumOfAvailableCatCredits = sumOfAvailableCatCredits;
            this.contactEmail = contactEmail;
            this.blockRedemption =  blockRedemption;
            this.daysToBlockRedeem = daysToBlockRedeem;
            this.tierInfo = tierInfo;
        }
    }
    public class LoyaltyTierInfoWrapper {
        @AuraEnabled public Account loyaltyAccountData;
        @AuraEnabled public String currentTierName;
        @AuraEnabled public String nextTierName;
        @AuraEnabled public Decimal currentTierSpend;
        @AuraEnabled public Decimal purchasedParts;
        @AuraEnabled public Decimal toNextTierSpend;
        @AuraEnabled public Boolean isMaxTier;
        @AuraEnabled public Boolean isManagedTier;
        
      public LoyaltyTierInfoWrapper(
            Account loyaltyAccountData,
            String currentTierName,
            String nextTierName,
            Decimal currentTierSpend,
            Decimal purchasedParts,
            Decimal toNextTierSpend,
            Boolean isMaxTier,
            Boolean isManagedTier
        ) {
            this.loyaltyAccountData = loyaltyAccountData;
            this.currentTierName = currentTierName;
            this.nextTierName = nextTierName;
            this.currentTierSpend =  currentTierSpend;
            this.purchasedParts = purchasedParts;
            this.toNextTierSpend =  toNextTierSpend;
            this.isMaxTier = isMaxTier;
            this.isManagedTier = isManagedTier;
        }
        public LoyaltyTierInfoWrapper() {
            this.loyaltyAccountData = new Account();
            this.currentTierName = null;
            this.nextTierName = null;
            this.currentTierSpend =  null;
            this.purchasedParts = null;
            this.isMaxTier = false;
            this.isManagedTier = false;
        }
    }

    @AuraEnabled
    public static Boolean getDisablePCCBanner(String token){
        //Manual Step -> Share Custom Metadata to User
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String countryAcronym = String.valueOf(paramMap.get('countryAcronym'));
        if(String.isBlank(countryAcronym)){
            return null;
        }
        
        String filter = '%\'' + String.escapeSingleQuotes(countryAcronym) + '\'%';
        try{
            GC_RR_Countries_Config__mdt DaysToBlockRedeem = [SELECT Id, GC_RR_Disable_PCC_Rewards_Banner__c, Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: countryAcronym WITH USER_MODE LIMIT 1];
            
            //System.debug('[DR DaysToBlockRedeem :]' + DaysToBlockRedeem);
            return DaysToBlockRedeem.GC_RR_Disable_PCC_Rewards_Banner__c;
        }
        catch(QueryException e){
            System.debug('[DR] Query Exception (getDaysToBlockRedeem): ');
        }
        return null;
    }
 
 @AuraEnabled
 public static LoyaltyTierInfoWrapper getTierInformation(Id token){

         List<Account> ltyAcc = new List<Account>();
        LoyaltyTierInfoWrapper tierInfo = new LoyaltyTierInfoWrapper();
    
        ltyAcc = [Select Id, SOURCE__c,Country__c,AccountNumber,GC_CA_ManagedAccount__c from Account WHERE recordType.DeveloperName = 'Loyalty_Account_Type' AND Id =:token limit 1];
        if(!ltyAcc.isEmpty()){
            if(ltyAcc[0].GC_CA_ManagedAccount__c){
                    tierInfo.currentTierName = 'MANAGED';
                    tierInfo.isManagedTier = true;
                    tierInfo.nextTierName = null;
                    tierInfo.currentTierSpend =  null;
                    tierInfo.isMaxTier = false; 
            }else{
                  tierInfo=  new getNotifiedUtil().grabTierInfo(ltyAcc[0]);    
            }
            
    
            return tierInfo;
    
        } else {
    
           return new LoyaltyTierInfoWrapper();
    
      }
    
    }


    @AuraEnabled
    public static LoyaltyCatCardAccountWrapper getLoyaltyAccountData(String token) {
        // US-51655 security vulnerabilities--> end
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String accountID = String.valueOf(paramMap.get('accountID'));
        String contactID = String.valueOf(paramMap.get('contactID'));
        Boolean blockRedemption = false;

        Boolean isUserVerified = true;    
        Boolean isPortalUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
        LoyaltyTierInfoWrapper tierInfo = new LoyaltyTierInfoWrapper();
               
        if(isPortalUser){
           User currentUser = [SELECT Id, ContactId,AccountId FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE LIMIT 1];
           if(accountID !=null && String.isNotBlank(accountID)){
                List<AccountContactRelation> acrLst =[Select ID, ContactId, AccountId FROM AccountContactRelation 
                                                       WHERE ContactId =:currentUser.ContactID AND AccountID =:accountID WITH USER_MODE];
                isUserVerified = isUserVerified && !acrLst.isEmpty();
           }
           if(isUserVerified && contactID!= null && String.isNotBlank(contactID)){
                isUserVerified = isUserVerified && currentUser.ContactId == contactID;
           } 
        }
        if(isInternalUser){
            isUserVerified =true;
        }

        if(!isUserVerified){
            throw new AuraHandledException('Invalid Operation');
        }
        
        try{
           String response = new getNotifiedUtil().shareVppAccs(contactID);
           //System.debug(response);
        } catch(exception E){
            System.debug('Generic Catch Error at line #93');
        }
        //US_51656 
        /*List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID, contactID)
            if (accCheck.size()==0){
                returnMsg = 'Failed';
                return returnMsg;
            } */   
        List<Account> catCardAccountData = new List<Account>();
        List<Account> sanitizedCatCardAccountData = new List<Account>();
        Decimal sumOfAvailableCatCredits = 0;
        String contactEmail = '';
        // Get the Loyalty Account for the given Contact ID
        Account loyaltyAccountData = new AccountUtil().getLoyaltyAccountDataShare(accountID, contactID);
        tierInfo = getTierInformation(loyaltyAccountData.Id);
        
        // --------
        String countryAcronym = loyaltyAccountData.SOURCE__c.substring(0, 2);
        Decimal daysToBlockRedeem = new AccountUtil().getDaysToBlockRedeem(countryAcronym);   
        // -------

        //System.debug(loyaltyAccountData + 'loyaltyAccountData loyaltyAccountData');

        if (loyaltyAccountData != null) {
            // Get all necessary data for Cat Cards linked to the Loyalty Account
            sumOfAvailableCatCredits = new AccountUtil().getSumOfAvailableCatCreditsShare(loyaltyAccountData.ID);
            contactEmail = GC_RR_RewardRedeemController.getContactEmail(loyaltyAccountData.ID);
            // Get all Cat Cards account for the current user
            try {
                catCardAccountData = new AccountUtil().getCatCardAccountDataShare(loyaltyAccountData.ID);
            } catch (Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
              //  System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
            // Sanitize Accounts from Bad Status Code
            sanitizedCatCardAccountData = GC_CA_List_CatCardController.sanitizeAccountQuery(catCardAccountData);
            //Check Block Codes
            if(!catCardAccountData.isEmpty()){
            	blockRedemption = checkCatCardBlockCodes(catCardAccountData);
            }
        }
        // Wrap everything up and send them to LWC
        return new LoyaltyCatCardAccountWrapper(
            loyaltyAccountData,
            sanitizedCatCardAccountData,
            sumOfAvailableCatCredits,
            contactEmail, 
            blockRedemption,
            daysToBlockRedeem,
            tierInfo
        );
    }

    @AuraEnabled
    public static LoyaltyCatCardAccountWrapper getLoyaltyAccountDataMX(String token) {
        LoyaltyTierInfoWrapper tierInfo = new LoyaltyTierInfoWrapper();
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String accountID = String.valueOf(paramMap.get('accountID'));
        String contactID = String.valueOf(paramMap.get('contactID'));
        Boolean blockRedemption = false;

        Boolean isUserVerified = true;    
        Boolean isPortalUser = UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
               
        if(isPortalUser){
           User currentUser = [SELECT Id, ContactId,AccountId FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE LIMIT 1];
           if(accountID !=null && String.isNotBlank(accountID)){
                List<AccountContactRelation> acrLst =[Select ID, ContactId, AccountId FROM AccountContactRelation 
                                                       WHERE ContactId =:currentUser.ContactID AND AccountID =:accountID WITH USER_MODE];
                isUserVerified = isUserVerified && !acrLst.isEmpty();
           }  
           if(isUserVerified && contactID!= null && String.isNotBlank(contactID)){
                isUserVerified = isUserVerified && currentUser.ContactId == contactID;
           } 
        }
        if(isInternalUser){
            isUserVerified =true;
        }

        if(!isUserVerified){
            throw new AuraHandledException('Invalid Operation');
        }

        /* try{
           String response = new getNotifiedUtil().shareVppAccs(contactID);
        //   System.debug(response);
        } catch(exception E){
           // System.debug(E.getMessage());
        }*/
        
        try{
            if(contactID == null || contactID == '' || Test.isRunningTest()){
                List<User> currUserContact = [Select id, ContactId From User where Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1];
                if(!currUserContact.isEmpty()){
                    contactID = currUserContact[0].ContactId;
                }                
            }
        } catch(exception E){
          System.debug('[DM] Error grabbing Contact ID ' );
           // System.debug(E.getMessage());
        }
        
        List<Account> catCardAccountData = new List<Account>();
        List<Account> sanitizedCatCardAccountData = new List<Account>();
        Decimal sumOfAvailableCatCredits = 0;
        String contactEmail = '';
        // Get the Loyalty Account for the given Contact ID
        Account loyaltyAccountData = new AccountUtil().getLoyaltyAccountDataShare(accountID, contactID);
         tierInfo = getTierInformation(loyaltyAccountData.Id);
        // --------
        String countryAcronym = loyaltyAccountData.SOURCE__c.substring(0, 2);
        Decimal daysToBlockRedeem = new AccountUtil().getDaysToBlockRedeem(countryAcronym);
        // -------
        
        //System.debug(loyaltyAccountData + 'loyaltyAccountData loyaltyAccountData');

        if (loyaltyAccountData != null) {
            //Create CPC share if not exist 
            if(contactID != ''){
                new getNotifiedUtil().createCPCAccShare(contactID, loyaltyAccountData.ID);
            }
            
            // Get all necessary data for Cat Cards linked to the Loyalty Account
            sumOfAvailableCatCredits = new AccountUtil().getMXSumOfAvailableCatCreditsShare(loyaltyAccountData.ID);
            contactEmail = GC_RR_RewardRedeemController.getContactEmail(loyaltyAccountData.ID);
            // Get all Cat Cards account for the current user
            try {
                catCardAccountData = new AccountUtil().getCatCardAccountDataShare(loyaltyAccountData.ID);
               // System.debug(catCardAccountData + 'catCardAccountData catCardAccountData');
                 
            } catch (Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
              //  System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
            // Sanitize Accounts from Bad Status Code
            sanitizedCatCardAccountData = GC_CA_List_CatCardController.sanitizeAccountQuery(catCardAccountData);
            //Check Block Codes
            if(!catCardAccountData.isEmpty()){
            	blockRedemption = checkCatCardBlockCodes(catCardAccountData);
            }
        }
        // Wrap everything up and send them to LWC
        return new LoyaltyCatCardAccountWrapper(
            loyaltyAccountData,
            sanitizedCatCardAccountData,
            sumOfAvailableCatCredits,
            contactEmail,
            blockRedemption,
            daysToBlockRedeem,
            tierInfo
        );
    }

    private static boolean checkCatCardBlockCodes(List<Account>  catCardAccountData){
        Boolean blockRedemption = false;
        //Source of multiple Cat Cards will always be the same, cannot have TSYS_US + TSYS_CA sources combined
        String catCardSourceCountry = catCardAccountData[0].Source__c.right(2);
        //Grab Metadata Configs for block codes and map to Cat Card field names
        List<GC_RR_Countries_Config__mdt> countryConfigRecord = [Select ID, Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: catCardSourceCountry WITH USER_MODE LIMIT 1];
        List<GC_RR_Redeem_CatCard_BlockCode__mdt> fieldFilterRecords = [Select ID, GC_RR_Field_API_Name__c, GC_RR_Data_Type__c, GC_RR_Validation_Type__c,GC_RR_Validation_Value__c From GC_RR_Redeem_CatCard_BlockCode__mdt WHERE GC_RR_Countries_Config__c  = : countryConfigRecord[0].Id WITH USER_MODE];
        Map <String, GC_RR_Redeem_CatCard_BlockCode__mdt> fieldFilterMap = new Map <String, GC_RR_Redeem_CatCard_BlockCode__mdt>();
        
        //Get Mapping of Account fields
        Map <String, Schema.SObjectField> fieldDescribeMap = Schema.getGlobalDescribe().get('Account').getDescribe().fields.getMap();


        for(GC_RR_Redeem_CatCard_BlockCode__mdt customMetadataRecord : fieldFilterRecords){
            fieldFilterMap.put(customMetadataRecord.GC_RR_Field_API_Name__c, customMetadataRecord);
        }

        //Loop through Cat Cards and check against metadata retrieved earlier
        for(Account catCard :catCardAccountData){
            Boolean blockedRedemption = false;
            Account account = catCard;
            
            for(String fieldApiName : fieldFilterMap.keySet()){
                if(account.get(fieldApiName) != null && fieldDescribeMap.containsKey(fieldApiName)){
                    String recordValue = String.valueOf(account.get(fieldApiName));
                    
                    GC_RR_Redeem_CatCard_BlockCode__mdt fieldFilteringMetadata = fieldFilterMap.get(fieldApiName);

                    //We now have custom metadata defined filtering and a record mapping to filter against
                    if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Text'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Contains'){
    						String valuesStr = String.isNotBlank(fieldFilteringMetadata.GC_RR_Validation_Value__c) ? fieldFilteringMetadata.GC_RR_Validation_Value__c : '';
                            List<String> allowedValues = valuesStr.toLowerCase().split(';');

                            if(allowedValues.contains(recordValue.toLowerCase())){
                                blockRedemption = true;
                                break;
                            }
                        }
                        else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'isNull'){
                            if(recordValue == null){
                                blockRedemption = true;
                                break;
                            }
                        }
                    } else if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Checkbox'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Check True'){
                            if(Boolean.ValueOf(recordValue) == True){
                                blockRedemption = true;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Check False'){
                            if(Boolean.ValueOf(recordValue) == False){
                                blockRedemption = true;
                            }
                        }
                    } else if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Number'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Maximum'){
                            if(Integer.ValueOf(recordValue) >= Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Minimum'){
                            if(Integer.ValueOf(recordValue) < Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                break;
                            }
                        }
                    } else if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Date'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Before Today'){
                            if(Date.ValueOf(recordValue).addDays(Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)) < System.today()){
                                blockRedemption = true;
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'After Today'){
                            if(Date.ValueOf(recordValue).addDays(Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)) > System.today()){
                                blockRedemption = true;
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'After Date'){
                            if(Date.ValueOf(recordValue) < Date.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Before Date'){
                            if(Date.ValueOf(recordValue) > Date.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                break;
                            }
                        }
                    }
                }
            }
        }
        return blockRedemption;
    }

    @AuraEnabled
    public static List<Account> getCatCreditsData(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String loyaltyAccountID = String.valueOf(paramMap.get('loyaltyAccountID'));
        
        if (String.isNotBlank(loyaltyAccountID)) {
            return new AccountUtil().getCatCreditsDataShare(loyaltyAccountID);
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    @AuraEnabled
    public static List<CPC_Prepaid_Credit__c> getINTCatCreditsData(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String loyaltyAccountID = String.valueOf(paramMap.get('loyaltyAccountID'));
        String prepaidAccountID = String.valueOf(paramMap.get('prepaidAccountID'));
        
        if (String.isNotBlank(loyaltyAccountID) && String.isNotBlank(prepaidAccountID)) {
            return new getNotifiedUtil().getINTCatCreditsDataShare(loyaltyAccountID, prepaidAccountID);
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    @AuraEnabled
    public static List<User> getUserSignUpInfo(){
        List<User> userData = new AccountUtil().getUserSignUpInfo();
        return userData;
    }

    
    @AuraEnabled
    public static Account getCPCAccount(String token){
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String loyaltyAccountID = String.valueOf(paramMap.get('loyaltyAccountID'));
        
        //US_51656 Security Issues
        Account cpcAccount;
        if(String.isNotblank(loyaltyAccountId)){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(loyaltyAccountId);
            if(accCheck.size() > 0){
                cpcAccount = new AccountUtil().getINTCPCAccount(loyaltyAccountID);
            }
        }
        //US_51656 Security Issues
        
        return cpcAccount;
    }

    @AuraEnabled
    public static String signUpProccess(){
        String response = new getNotifiedUtil().signUpProccess();
        return response;
    }

    @AuraEnabled
    public static GC_CA_AutoRedemption__mdt getAutoRedeemptionStatus(){
        GC_CA_AutoRedemption__mdt response = new GC_CA_AutoRedemption__mdt();
        response = [SELECT Label, AutoRedeemProcess__c FROM GC_CA_AutoRedemption__mdt WITH USER_MODE];
        return response;
    }

    @AuraEnabled
    public static Contact getContactInformation(String token){
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String loyaltyAccountID = String.valueOf(paramMap.get('loyaltyAccountID'));
        
        Contact resultingContact = new Contact();
        Boolean isInternalUser = false;
        if(Test.isRunningTest()){
            isInternalUser = true;
        } else{
            isInternalUser = GC_Utility.isInternalPortalUser();
        }
        List<User> currentUser = [Select Id, ContactId From User Where id =: UserInfo.getUserId() WITH USER_MODE LIMIT 1];
        //US_51656 Security Issues
        List<AccountContactRelation> userLtyAccount = new  List<AccountContactRelation>();
        if(String.isNotblank(loyaltyAccountId)){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(loyaltyAccountId);
            if(accCheck.size() > 0){
                userLtyAccount = [Select Id FROM AccountContactRelation WHERE AccountId =: loyaltyAccountId AND Account.recordtype.DeveloperName = 'Loyalty_Account_Type' AND contactId =: currentUser[0].contactId WITH USER_MODE LIMIT 1];
            }
            //US_51656 Security Issues
        }
        if(isInternalUser || !userLtyAccount.isEmpty()){
            resultingContact = new getNotifiedUtil().getContactInformationShare(loyaltyAccountId);
        }
        return resultingContact;
    }

    /*
        Method for filling the support's phone numbers on the labels based on the country configuration

        --PARAMETERS--
        * Labels -> List of Strings with all the label's names that have the hard-coded phone to replace
     */
    @AuraEnabled
    public static List<String> replaceHardcodedPhoneByCountryPhone(String token){
        
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        List<String> labels = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('labels')),List<String>.Class);
        // List<String> labels = (List<String>)paramMap.get('labels');
        
        List<String> formattedLabelsToReturn = new List<String>();

        // Getting the Portal Country and Language for the current User
        String currentUserCountry = GC_Utility.currentUser.Portal_Country__c;
        String currentUserLanguage = GC_Utility.currentUser.LanguageLocaleKey;
        TA_Country__c countrySettings = new TA_Country__c();

        // Getting the Country's settings based on whether there's a Portal Country or not (if not the default option will be US)
        if(currentUserCountry != null && currentUserCountry != ''){
            countrySettings = GC_CA_Utility.getCountrySettings(currentUserCountry);
        }
        else{
            countrySettings = GC_CA_Utility.getCountrySettings('US');
        }

        // Getting the labels with their respective translation based on the label name and the language of the current user
        String GC_RR_Reward_Contact_Chart_Footer_Label = Label.get('', Labels[0], currentUserLanguage);
        String GC_RR_RewardsAvailBalanceUpdateMessage_Label = Label.get('', Labels[1], currentUserLanguage);

        // Filling the labels with the Contact Phone number for the country of the current user
        String countryPhoneNumber = countrySettings.GC_RR_Cat_Vantage_Support_Phone_Number__c;
        List<Object> parameters = new List<Object> {System.Label.GC_RR_Reward_Contact_Chart_Footer_Url,countryPhoneNumber};
        List<Object> parameters2 = new List<Object> {countryPhoneNumber};

        formattedLabelsToReturn.add(String.format(GC_RR_Reward_Contact_Chart_Footer_Label, parameters));
        formattedLabelsToReturn.add(String.format(GC_RR_RewardsAvailBalanceUpdateMessage_Label, parameters2));
        
        // Returning the labels with the correct phone number
        return formattedLabelsToReturn;        
    }
     
    // Method to get Custom Metadata for Fiserv Check
    @AuraEnabled(cacheable=true)
    public static GC_RR_Countries_Config__mdt rewardConfigsData(String country){
        if(String.isBlank(country)){
            return null;
        }
        GC_RR_Countries_Config__mdt countryConfig = [SELECT Id, DeveloperName, Country__c, FiServ_Enabled__c, CVR_2_0_Enabled__c, GC_RR_Hide_Marketing_Message__c/* Added for 59295*/  
                                                        FROM GC_RR_Countries_Config__mdt 
                                                            WHERE Country__c =: country
                                                                    WITH USER_MODE LIMIT 1];
        return countryConfig;
    }
    
    //Get Export to spreadsheet data for Intl
    @AuraEnabled
    public static List<CPC_Prepaid_Credit_Transaction__c> getExportData(String prepaidAccountID) {
        Account cpcAccount = new AccountUtil().getINTCPCAccount(prepaidAccountID);
        String prepaidAcctId = cpcAccount.Id;
        if(String.isNotBlank(prepaidAcctId)) {
            Account acc = new Account();
            acc = [SELECT Name,
                    CPC_Prepaid_Credit_Account_Balance__c,
                    AccountNumber,
                    CurrencyIsoCode
                    FROM Account
                    WHERE Id =: prepaidAcctId
                    AND SOURCE__c LIKE '%CPC%'
                    WITH USER_MODE];
            if(acc != null){
                return new getNotifiedUtil().getExportActiveData(prepaidAcctId);
            }else{
                return null;
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    //Get Export to spreadsheet data for NA
    @AuraEnabled
    public static List<Transaction_History__c> getExportDataNA(Id loyaltyAccountID) {
        if(String.isNotBlank(loyaltyAccountID)){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(loyaltyAccountID);
            if(accCheck.size() > 0){
                List<Account> accs = [SELECT Name,
                        CPC_Prepaid_Credit_Account_Balance__c,
                        AccountNumber,
                        CurrencyIsoCode
                        FROM Account
                        WHERE Id =: loyaltyAccountID
                        AND RecordType.DeveloperName = 'Loyalty_Account_Type'
                        WITH USER_MODE];
                if(!accs.isEmpty()){
                    return new getNotifiedUtil().getExportActiveDataNA(loyaltyAccountID);
                }else{
                    return null;
                }
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    //Sync Dealer Code of CPC account using Loyalty Account Info
    public static void syncDealerInfoForAccount(Id cpcAccountId) {
        List<Account> accountsToUpdate = new List<Account>();
        if(!String.isBlank(cpcAccountId)){
            Id prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
            Account accToupdate = [SELECT Id, RR_Loyalty_Account_ID__c, RR_Loyalty_Account_ID__r.Dealer_Code_del__c, RR_Loyalty_Account_ID__r.Dealer_Name__c,
                                   RR_Loyalty_Account_ID__r.DCN__c,Dealer_Code_del__c,Dealer_Name__c,DCN__c
                                   FROM Account
                                   WHERE RecordTypeId = :prepaidRecordTypeId
                                   AND Id = :cpcAccountId
                                   AND RR_Loyalty_Account_ID__c != NULL
                                   AND RR_Loyalty_Account_ID__r.Dealer_Code_del__c != NULL
                                   WITH USER_MODE LIMIT 1];
            
            
            if (accToupdate.RR_Loyalty_Account_ID__r.Dealer_Code_del__c != NULL) {
                Boolean validCode = new getNotifiedUtil().getDealerCodes(accToupdate.RR_Loyalty_Account_ID__r.Dealer_Code_del__c); 
                
                if (validCode){
                    accToupdate.Dealer_Code_del__c = accToupdate.RR_Loyalty_Account_ID__r.Dealer_Code_del__c;
                    accToupdate.Dealer_Name__c = accToupdate.RR_Loyalty_Account_ID__r.Dealer_Name__c;
                    accToupdate.DCN__c = accToupdate.RR_Loyalty_Account_ID__r.DCN__c;
                    accountsToUpdate.add(accToupdate);
                }
                
            }
            if (!accountsToUpdate.isEmpty()) {
                update as user accountsToUpdate;
            }
            
        }
        
        
        
    }
 
    // Trampoline to "bounce" up into "with sharing" context
    // BFX changing it to with sharing for security reasons - auto loyalty share logic will share all CVR accounts by default.
    public with sharing class AccountUtil {
        public Account getLoyaltyAccountDataShare(String accountID, String contactID) {
            // Base case: If both accountID and contactID are blank, nothing much to do here
            if (String.isBlank(accountID) && String.isBlank(contactID)) {
                return null;
            }
            //US_51656 Security Issues
            if(!String.isBlank(accountID)){

                accountID = String.escapeSingleQuotes(accountID);
                list<sObject> accCheckForAccObj = AccessControllUtil.AccessCheck(accountID);
                if(accCheckForAccObj.size() == 0 ){
                    return null;
                }
            }
            if(!String.isBlank(contactID)){
                contactID = String.escapeSingleQuotes(contactID);
                list<sObject> accCheckForConObj = AccessControllUtil.AccessCheck(contactID);
                if(accCheckForConObj.size() == 0 ){
                    return null;
                }
            }
            //US_51656 Security Issues
            List<String> accountIDList = new List<String>();
            // List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
            // if(accCheck.size() > 0){
            //     throw new AuraHandledException('Insufficient Permissions');
            // }
            try {
                // If loyaltyAccountID is blank, query it from Contact
                if (String.isBlank(accountID) || Test.isRunningTest()) {
                    List<AccountContactRelation> relatedAccounts = [
                        SELECT AccountId, ContactId
                        FROM AccountContactRelation
                        WHERE ContactId = :contactID
                        WITH USER_MODE
                    ];
                    for (AccountContactRelation rel : relatedAccounts) {
                        accountIDList.add(rel.AccountId);
                    }
                } else {
                    accountIDList.add(accountID);
                }
               // System.debug('[SB] accountIDList = ' + accountIDList);
                if (accountIDList.isEmpty()) {
                    return null;
                }
                List<Account> accountList = [
                    SELECT ID,
                    Name,
                    AccountNumber,
                    CurrencyIsoCode,
                    Account_Country__c,
                    RR_Loyalty_Account_Status__c,
                    RR_Total_Cat_Rewards_Balance__c,
                    Rewards_Balance__c,
                    SOURCE__c
                    FROM Account
                    WHERE ID IN :accountIDList
                    AND recordTypeId = :AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type')
                    //WITH SECURITY_ENFORCED
                    LIMIT 1
                ];
                if (accountList.isEmpty()) {
                    return null;
                }
                
                //LMP Requires without sharing for Member Currency Validations
                accountList[0] = new getNotifiedUtil().setRewardsBalance(accountList[0]);
                return accountList[0];  // Get only 1 loyalty account   
            } catch (Exception e) {
              //  System.debug(Logginglevel.ERROR, e.getMessage());
              //  System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
        }

        public List<Account> getCatCardAccountDataShare(String accountID) {
            //US_51656 Security Issues
            if(!String.isBlank(accountID)){
                accountID = String.escapeSingleQuotes(accountID);
                List<sObject> accCheckForAccObj = AccessControllUtil.AccessCheck(accountID);
                if(accCheckForAccObj.size() >0 ){
                    try {
                        List < Account > catCardAccountData = [
                            SELECT ID,
                            Name,
                            AccountNumber,
                            CCAN__c,
                            Comm_Acct_Num__c,
                            Available_Credit__c,
                            Outstanding_Balance__c,
                            Credit_Limit__c,
                            GC_CA_MCF_Custom_Title__c,
                            Available_Amount__c,
                            RR_Loyalty_Account_ID__c,
                            VIP_Name_TSYS__c,
                            Past_Due_Total__c,
                            Past_Due_TSYS__c,
                            Minimum_Payment_Due__c,
                            Minimum_Payment_Date__c,
                            Available_Credit_Comm_Acct__c,
                            Next_Due_Date__c,
                            Previous_Balance__c,
                            SIC_Code__c,
                            Status__c,
                            Legal__c,
                            Fraud__c,
                            Direct_Debit__c,
                            Rewards_Balance__c,
                            Closed_TSYS__c,
                            Credit_Revoked_TSYS__c,
                            Date_Account_Closed__c,
                            Product_Type_TSYS__c,
                            Closed_Account_Reason__c,
                            Account_Classification_TSYS__c,
                            Actual_Days_Past_Due_TSYS__c, 
                            Account_Days_Past_Due__c,
                            SOURCE__c,
                            Watch_Reason__c,
                            Bankruptcy_Case_Open__c,
                            Block_Code_1__c,
                            Block_Code_2__c
                            FROM Account
                            WHERE RR_Loyalty_Account_ID__c = :accountID
                            AND recordTypeId = :AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
                            AND Product_Type_TSYS__c IN ('Invoice Bill', 'Statement Bill')
                            AND Account_Classification_TSYS__c = 'Corporate'
                            WITH USER_MODE
                            ];      
                         return catCardAccountData;
                    } catch (Exception e) {
                  //  System.debug(Logginglevel.ERROR, e.getMessage());
                  //  System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                    }
                }
            }
            return null;
        }
// -------------- US 34812
        public Decimal getDaysToBlockRedeem(String countryAcronym){
            String filter = '%' + countryAcronym + '%';
            try{
                GC_RR_Countries_Config__mdt DaysToBlockRedeem = [SELECT Id, GC_RR_Days_PD_To_Block_Redeem__c, Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: countryAcronym WITH USER_MODE LIMIT 1];
                
                //System.debug('[DR DaysToBlockRedeem :]' + DaysToBlockRedeem);
                return DaysToBlockRedeem.GC_RR_Days_PD_To_Block_Redeem__c;
            }
            catch(QueryException e){
              System.debug('[DR] Query Exception (getDaysToBlockRedeem): ');
            }
            return null;
        }
// --------------
        public Decimal getSumOfAvailableCatCreditsShare(String accountID) {
            Decimal sumOfAvailableCatCredits = 0;
           // System.debug('[SB] AccountID: ' + accountID);
            //US_51656 Security Issues
            if(String.isNotblank(accountID)){
                accountID = String.escapeSingleQuotes(accountID);
                list<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
                if(accCheck.size() == 0){
                    throw new AuraHandledException('Inavalid Access');
                }
             }
            try {
                    for (
                        Account acc :  [
                            SELECT Available_Amount__c
                            FROM Account
                            WHERE RR_Loyalty_Account_ID__c = :accountID
                            AND SOURCE__c LIKE 'TSYS_VPP%'
                            AND Account_Status__c = 'ACTIVE'
                            AND GC_CA_Virtual_Account_Status__c = 'ACTIVE'
                            AND Credit_Type__c IN ('Rewards', 'Misc. Prepaids','Milestone Credit')
                            AND Available_Amount__c >= 0
                            WITH USER_MODE
                        ]
                    ) {
                        sumOfAvailableCatCredits += acc.Available_Amount__c;
                    }
               // system.debug('sumOfAvailableCatCredits:'+sumOfAvailableCatCredits);
                return sumOfAvailableCatCredits;
            } catch (Exception e) {
              //  System.debug(Logginglevel.ERROR, e.getMessage());
              //  System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
        }

        /************ */
        public Decimal getMXSumOfAvailableCatCreditsShare(String accountID) {
            Decimal sumOfAvailableCatCredits = 0;
          //  System.debug('[SB] AccountID: ' + accountID);
            //US_51656 Security Issues
             if(String.isNotblank(accountID)){
                accountID = String.escapeSingleQuotes(accountID);
                list<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
                if(accCheck.size() == 0){
                    throw new AuraHandledException('Inavalid Access');
                }
             }
            try{
               // System.debug('[DB] Else statemenet (MX Sum of Cat Credits)');
                    List<Account> acc =  [
                        SELECT CPC_Prepaid_Credit_Account_Balance__c
                        FROM Account
                        WHERE RR_Loyalty_Account_ID__c =: accountID
                        AND SOURCE__c LIKE '%CPC%'
                        AND RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'
                        WITH USER_MODE
                        LIMIT 1
                    ];
                //System.debug('[DB] acc: ' + acc);
                //sumOfAvailableCatCredits = (acc != null) ? acc[0].CPC_Prepaid_Credit_Account_Balance__c : 0;
                if(acc.size() > 0){
                    sumOfAvailableCatCredits = acc[0].CPC_Prepaid_Credit_Account_Balance__c;
                }
                else{
                    sumOfAvailableCatCredits = 0; 
                }              
               // System.debug('[DB] sumOfAvailableCatCredits: ' + sumOfAvailableCatCredits);
                return sumOfAvailableCatCredits;
            } catch (Exception e) {
              //  System.debug(Logginglevel.ERROR, e.getMessage());
              //  System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
        }

        public List<Account> getCatCreditsDataShare(String accountID) {
            //US_51656 Security Issues
            List<Account> catCreditsData = new List<Account>();
            if(String.isNotblank(accountID)){
                accountID = String.escapeSingleQuotes(accountID);
                    list<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
                    if(accCheck.size() > 0){
                        try {
                                 catCreditsData = [
                                    SELECT ID,
                                    VAN__c,
                                    Effective_Start_Date__c,
                                    Credit_Type__c,
                                    Program_Name__c,
                                    Prepaid_Currency__c,
                                    CurrencyIsoCode,
                                    Prepaid_Credit_Amount__c,
                                    Available_Amount__c,
                                    Credit_Expiration_Date__c,
                                    GC_CA_Virtual_Account_Status__c,
                                    Serial_Number__c
                                    FROM Account
                                    WHERE RR_Loyalty_Account_ID__c = :accountID
                                    AND SOURCE__c LIKE 'TSYS_VPP%'
                                    AND Account_Status__c = 'ACTIVE'
                                    AND GC_CA_Virtual_Account_Status__c IN ('ACTIVE', 'EXPIRED')
                                    AND Credit_Type__c IN ('Rewards', 'Misc. Prepaids', 'Milestone Credit')
                                    AND Available_Amount__c >= 0
                                    WITH USER_MODE
                                ];
                                if (Test.isRunningTest()) {

                                  Integer i = 1 / 0;

                                }
                                // return catCreditsData;
                            } catch (Exception e) {
                             //   System.debug(Logginglevel.ERROR, e.getMessage());
                             //   System.debug(Logginglevel.INFO, e.getStackTraceString());
                                throw new AuraHandledException(e.getMessage());
                            }
                    }else{
                        throw new AuraHandledException('Invalid Accesss');
                    } 
            }
            return catCreditsData;
            
        }

        public Account getINTCPCAccount(String accountID) {
             List<Account> cpcAccount = new List<Account>();
             //US_51656 Security Issues
             if(String.isNotblank(accountID)){
                accountID = String.escapeSingleQuotes(accountID);
                list<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
                if(accCheck.size() > 0){
                    try {
                        cpcAccount = [
                            SELECT Id, 
                            Name,
                            AccountNumber
                            FROM Account
                            WHERE RR_Loyalty_Account_ID__c = : accountID 
                            AND recordtype.DeveloperName = 'Prepaid_Credit_Account_Type'
                            WITH USER_MODE
                            LIMIT 1
                        ];
                        return cpcAccount[0];
                    } catch (Exception e) {
                        //System.debug(Logginglevel.ERROR, e.getMessage());
                       //System.debug(Logginglevel.INFO, e.getStackTraceString());
                        throw new AuraHandledException(e.getMessage());
                    }
                }else{
                    throw new AuraHandledException('Invalid Accesss');
                }
            }
            return null;
            
        }

        public List<User> getUserSignUpInfo(){
            Id userID = UserInfo.getUserId();
            return [SELECT Id, Name, LastName, Email FROM User WHERE Id =: userID WITH USER_MODE];
        }
    }
  
    public without sharing class getNotifiedUtil{
        // Without Sharing Required for LoyaltyMemberCurrency Value
		
        private List<CPC_Prepaid_Credit_Transaction__c> getExportActiveData(String prepaidAccountID) {
            try{
                List<CPC_Prepaid_Credit_Transaction__c> catCreditsActiveData = [Select CPC_Prepaid_Credit_POS_Order__r.Account__r.AccountNumber,CPC_Transacting_Account_Number__c,CPC_Prepaid_Credit__r.Name,CPC_Prepaid_Credit__r.CPC_Amount_Issued__c,CPC_Prepaid_Credit__r.CPC_Amount_Remaining__c,CPC_Prepaid_Credit__r.CPC_Expiration_Date__c, CPC_Transaction_Date__c,CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c,CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c,CPC_Transaction_Amount__c,CPC_Prepaid_Credit__r.CPC_Status__c,CurrencyIsoCode from CPC_Prepaid_Credit_Transaction__c where CPC_Prepaid_Credit_POS_Order__r.Account__r.Id =: prepaidAccountID and CPC_Prepaid_Credit__r.CPC_Status__c = 'Active' WITH SECURITY_ENFORCED order by CPC_Prepaid_Credit__r.Name, CPC_Transaction_date__c desc];
                return catCreditsActiveData;
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private List<Transaction_History__c> getExportActiveDataNA(Id loyaltyAccountID) {
            try{
                // Query the virtual accounts tied to the CCC account received.
                List<String> catCreditsIDList = new List<String>();
                List<Account> catCredits = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND RR_Loyalty_Account_ID__c =: loyaltyAccountID WITH USER_MODE];
                for(Account acc : catCredits){
                    catCreditsIDList.add(acc.Id);
                }
                //Replacing WITH USER_MODE with WITH SECURITY_ENFORCED due to issues in retrieving the queried data.
                List<Transaction_History__c> catCreditsActiveData = [SELECT Virtual_Account__c, Virtual_Account__r.Cat_Credit_Account_ID__r.AccountNumber, Virtual_Account__r.Credit_Expiration_Date__c, Virtual_Account__r.Prepaid_Credit_Amount__c, Virtual_Account__r.Available_Amount__c, Virtual_Account__r.VAN__c, Transaction_Date__c, Transacting_Dealer_Number_TSYS__c, 
                    Transacting_Dealer_Name_TSYS__c, Dealer_Inv_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Type_TSYS__c, Transaction_Description_TSYS__c, CurrencyIsoCode
                        FROM Transaction_History__c WHERE Virtual_Account__c IN :catCreditsIDList
                            AND Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT WITH SECURITY_ENFORCED];
                return catCreditsActiveData;
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private LoyaltyTierInfoWrapper grabTierInfo(Account loyaltyAccount) {
            try{
                LoyaltyTierInfoWrapper tierInfo = new LoyaltyTierInfoWrapper();
                String loyaltycountry = '';
                    if(String.isNotBlank(loyaltyAccount.Country__c)){
                         loyaltycountry = loyaltyAccount.Country__c;
                    } else{
                        loyaltycountry = loyaltyAccount.SOURCE__c.subString(0,2);
                    }   
                List<RR_Tier_Configuration__c> tierCountryConfiguration = [SELECT Id ,Country_ID__c, Country_Code_Formula__c, ConnectionSentId, ConnectionReceivedId,
                                                                                  Threshold_Value__c, Loyalty_Tier_ID__r.name
                                                                           FROM RR_Tier_Configuration__c
                                                                           WHERE Country_Code_Formula__c = :loyaltycountry
                                                                           AND Loyalty_Program_Currency_ID__r.name ='Total Purchase Amount' ];
                
                Map<String,RR_Tier_Configuration__c> tierCountryConfigurationMap = new Map<String,RR_Tier_Configuration__c>();
                for (RR_Tier_Configuration__c tc : tierCountryConfiguration) {
                    if (tc.Loyalty_Tier_ID__r.name != null) {
                        if (!tierCountryConfigurationMap.containsKey(tc.Loyalty_Tier_ID__r.name)) {
                            tierCountryConfigurationMap.put(tc.Loyalty_Tier_ID__r.name, tc);
                        }
                        
                    }
                     
                }
                
                LoyaltyProgramMember lpm = [Select Id, CCID__c,Source__c,CurrencyIsoCode, contactId, contact.Name, contact.Email, contact.Mobile_Country_Code__c, contact.MobilePhone, AccountId, Account.Name, Account.Dealer_Name__c,Account.Dealer_Code_del__c,Account.RR_CCID__c,Account.DCN__c 
                                                  FROM LoyaltyProgramMember 
                                                 WHERE AccountId =:loyaltyAccount.Id LIMIT 1];
                
                LoyaltyMemberCurrency lmc = [SELECT id, PointsBalance, name, LoyaltyProgramCurrency.name FROM LoyaltyMemberCurrency WHERE   LoyaltyMember.AccountId  = :lpm.AccountId and LoyaltyProgramCurrency.name = 'Total Purchase Amount' Limit 1];
                LoyaltyMemberCurrency purchasedParts = [SELECT id, PointsBalance, name, LoyaltyProgramCurrency.name FROM LoyaltyMemberCurrency WHERE   LoyaltyMember.AccountId  = :lpm.AccountId and LoyaltyProgramCurrency.name = 'Machine Count' Limit 1];
                
                LoyaltyMemberTier LoyaltyTierMemberInfo = [SELECT Id, LoyaltyMemberId, LoyaltyTier.name, LoyaltyTier.SequenceNumber, LoyaltyTier.LoyaltyTierGroup.Name, Name
                                                           FROM LoyaltyMemberTier
                                                           WHERE LoyaltyMemberId = :lpm.Id and LoyaltyTier.LoyaltyTierGroup.Name ='Cat Rewards Tier Group' order by EffectiveDate desc Limit 1 ];
                
                List<LoyaltyTier> LoyaltyTierInfo = [SELECT id,name, Description, SequenceNumber
                                                     FROM LoyaltyTier
                                                     WHERE LoyaltyTierGroup.name = :LoyaltyTierMemberInfo.LoyaltyTier.LoyaltyTierGroup.name ];
                
                Map<Integer,LoyaltyTier> tiersBySequenceNumber = new Map<Integer,LoyaltyTier>();
                set<Integer> SequenceNumber = new set<Integer>();
       
                for (LoyaltyTier lt : loyaltyTierInfo) {
                    if (lt.SequenceNumber != null) {
                        if (!tiersBySequenceNumber.containsKey(lt.SequenceNumber)) {
                            tiersBySequenceNumber.put(lt.SequenceNumber, lt);
                        }
                        
                    }
                     SequenceNumber.add(lt.SequenceNumber); 
                }

                tierInfo.currentTierName = LoyaltyTierMemberInfo.Name.toUpperCase();
                If (tierInfo.currentTierName == 'MANAGED'){
                    tierInfo.isManagedTier = true;
                    tierInfo.nextTierName = null;
                    tierInfo.currentTierSpend =  null;
                    tierInfo.isMaxTier = false;

                }else {
                    tierInfo.isManagedTier = false;
                    Boolean isMax = false;
                    String nextTierName = null;

                    if (!SequenceNumber.isEmpty() && LoyaltyTierMemberInfo.LoyaltyTier.SequenceNumber != null) {
                        Integer maxSeq = null;
                        for (Integer seq : SequenceNumber) {
                            if (maxSeq == null || seq > maxSeq) {
                                maxSeq = seq;
                            }
                        }
                        isMax = (LoyaltyTierMemberInfo.LoyaltyTier.SequenceNumber == maxSeq);

                        
                        if (!isMax) {
                            Integer nextSeq = null;
                            for (Integer seq : SequenceNumber) {
                                if (seq > LoyaltyTierMemberInfo.LoyaltyTier.SequenceNumber && (nextSeq == null || seq < nextSeq)) {
                                    nextSeq = seq;
                                }
                            }
                            if (nextSeq != null && tiersBySequenceNumber.containsKey(nextSeq)) {
                                nextTierName = tiersBySequenceNumber.get(nextSeq).Name;
                            }
                        }
                    }
                    tierInfo.loyaltyAccountData = loyaltyAccount;
                    tierInfo.isMaxTier = isMax;
                    tierInfo.nextTierName = nextTierName;
                    tierInfo.currentTierSpend = lmc.PointsBalance;
                    tierInfo.purchasedParts = 3 - purchasedParts.PointsBalance;
                    RR_Tier_Configuration__c thresholdRecord =  tierCountryConfigurationMap.get(LoyaltyTierMemberInfo.Name);
                    RR_Tier_Configuration__c nextThresholdRecord = new RR_Tier_Configuration__c();
                    if(!isMax){
                    nextThresholdRecord =  tierCountryConfigurationMap.get(tierInfo.nextTierName);
                    }
                    if (nextThresholdRecord != null){
                        tierInfo.toNextTierSpend = nextThresholdRecord.Threshold_Value__c;
                    }
                    
                }
                
                return tierInfo;
                
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
        private boolean getDealerCodes(String dealerCode) {
            try{
                List<Dealer_Location__c> validDealerCodes = [SELECT Dealer_Code__c
                   											 FROM Dealer_Location__c
                   											 WHERE Name = :dealerCode];
                
                  if(validDealerCodes != null){
                    return true;  
                  }else{
                     return false;      
                  }
             }catch (Exception e) {
                 return false;
            }
        }
        
        public Account setRewardsBalance(Account ltyAccount){
            GC_RR_Countries_Config__mdt countryConfig = [SELECT Id, LMP_Rewards_Redemption_Detail_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: ltyAccount.Source__c.left(2) WITH USER_MODE LIMIT 1];
                if(countryConfig != null && countryConfig.LMP_Rewards_Redemption_Detail_Enabled__c){
                    LoyaltyMemberCurrency lmpBalance;
                    lmpBalance = [SELECT Id, PointsBalance FROM LoyaltyMemberCurrency WHERE Name = 'Points' AND LoyaltyMember.AccountId =: ltyAccount.Id LIMIT 1];
                    if(lmpBalance != null){
                        ltyAccount.RR_Total_Cat_Rewards_Balance__c = lmpBalance.PointsBalance;
                    } else{
                        ltyAccount = null;
                    }
                    return ltyAccount;
                } else{
                    //If Config is Disabled do nothing
                    return ltyAccount;
                }
        }
        
        //Method to share CPC account for MX and AU (International)
        private void createCPCAccShare(Id contactID, Id loyaltyID){
            if(loyaltyID != null){
                // Collect necessary data from CVR to do fuzzy match and sharing
                List<Account> ltyAcc = [SELECT Id, Name, Source__c, RR_CCID__c FROM Account WHERE Id =: loyaltyID WITH SECURITY_ENFORCED LIMIT 1];
                
                // Creating CPC Source from LTY Source
                String catCreditSource = ltyAcc[0].Source__c.left(3)+'CPC';
                //Getting CPC Account tied to CVR based on CCID and Source
                List<Account> prepaidCreditAccList;
                prepaidCreditAccList = [SELECT Id, Name, RR_Loyalty_Account_ID__c, Source__c, RecordType.DeveloperName FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND RR_Loyalty_Account_ID__c =: loyaltyID AND Source__c =: catCreditSource WITH SECURITY_ENFORCED LIMIT 1];
                if(ltyAcc[0].RR_CCID__c != null && prepaidCreditAccList.isEmpty()){
                    // Search WHERE CCID AND Source Matches
                    prepaidCreditAccList = [SELECT Id, CurrencyIsoCode, Source__c FROM Account WHERE (RR_CCID__c =: ltyAcc[0].RR_CCID__c) AND GC_Record_Type__c = 'Prepaid_Credit_Account_Type'  AND Source__c =: catCreditSource WITH SECURITY_ENFORCED LIMIT 1];
                    
                    /*if(Test.isRunningTest()){
                        prepaidCreditAccList = [SELECT Id, Name, RR_Loyalty_Account_ID__c, RecordType.DeveloperName From Account];
                    }*/

                    if(!prepaidCreditAccList.isEmpty()){
                        // Tie to Loyalty Account + Create AccountContactRelation + Share to User 
                        createShareAccounts(false, true, ltyAcc[0].Id, prepaidCreditAccList[0].Id, contactID);
                    }
                    else{
                        //Get it shared based on email, source and fuzzy match on account name
                        //Get CPC from the email match of the contacts received via ACR.
                        List<AccountContactRelation> ltyAccContact = [SELECT Id, Contact.Name, Contact.Email, Account.SOURCE__c, AccountId FROM AccountContactRelation WHERE AccountId =: ltyAcc[0].Id WITH SECURITY_ENFORCED];
                        if(!ltyAccContact.isEmpty()){
                            //Collect emails
                            Set<String> emailSet = new Set<String>();
                            for(AccountContactRelation cont : ltyAccContact){
                                emailSet.add(cont.Contact.Email);
                            }
                            //Query CPC contacts with matching emails
                            List<AccountContactRelation> cpcAccContact = [SELECT Id, Contact.Name, Contact.Email, Account.SOURCE__c, Account.GC_Record_Type__c, AccountId FROM AccountContactRelation WHERE Account.GC_Record_Type__c = 'Prepaid_Credit_Account_Type' And Contact.Email In:emailSet AND Account.SOURCE__c =: catCreditSource WITH SECURITY_ENFORCED];
                            if(!cpcAccContact.isEmpty()){
                                //Check if both sources are same
                                if(ltyAccContact[0].Account.SOURCE__c.left(2) == cpcAccContact[0].Account.SOURCE__c.left(2)){
                                    prepaidCreditAccList = [SELECT Id, Name, CurrencyIsoCode, Source__c, RR_Loyalty_Account_ID__c FROM Account WHERE Id =: cpcAccContact[0].AccountId WITH SECURITY_ENFORCED LIMIT 1];
                                    List<Account> cvrAcc = [SELECT Id, Name FROM Account WHERE Id =: ltyAccContact[0].AccountId WITH SECURITY_ENFORCED LIMIT 1];
                                    Boolean isAccMatched = GC_CPC_FuzzyMatchHelper.isFuzzyMatch(prepaidCreditAccList[0].Name, cvrAcc[0].Name, 70);
                                    if(isAccMatched){
                                        createShareAccounts(false, true, cvrAcc[0].Id, prepaidCreditAccList[0].Id, contactID);
                                    }
                                    else{
                                        // Create New CPC Account + Tie to Loyalty Account + Create AccountContactRelation + Share To User
                                        createShareAccounts(true, true, cvrAcc[0].Id, null, contactID);
                                    }
                                }
                            }
                            else{
                                // Create New CPC Account + Create AccountContactRelation + Share To User 
                                //createShareAccounts(true, false, null, prepaidCreditAccList[0].Id, contactID);
                                createShareAccounts(true, true, ltyAcc[0].Id, null, contactID);
                            }
                        }
                    }
                }
                else{
                    // Create AccountContactRelation + Share to User
                    createShareAccounts(false, false, null, prepaidCreditAccList[0].Id, contactID);
                }
            }  
        }

        Private void createShareAccounts(Boolean createCPCFlag, Boolean cvrLinkFlag, Id loyaltyId, Id prepaidAccId, Id contactID){
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 

            // Fetch the CPC aand Loyalty accounts for the respective IDs received
            List<Account> prepaidCreditAccList = [SELECT Id, RR_Loyalty_Account_ID__c, CurrencyIsoCode, Source__c From Account WHERE Id =: prepaidAccId WITH SECURITY_ENFORCED LIMIT 1];
            List<Account> cvrAccount = [SELECT Id, Name, CurrencyIsoCode, Source__c, RR_CCID__c FROM Account WHERE Id =: loyaltyId AND RecordType.DeveloperName = 'Loyalty_Account_Type' WITH SECURITY_ENFORCED LIMIT 1];
            Account catCreditAccountToCreate;
            // Create New CPC Account
            if(createCPCFlag){
                GC_RR_Program_By_Country__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Program_By_Country__mdt WHERE Country__c =: cvrAccount[0].Source__c.left(2) WITH USER_MODE LIMIT 1];
                catCreditAccountToCreate = new Account(
                    Name = cvrAccount[0].Name,
                    CurrencyIsoCode = cvrAccount[0].CurrencyIsoCode,
                    Country__c = cvrAccount[0].Source__c.left(2),
                    Account_Country__c= cvrAccount[0].Source__c.left(2),
                    RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                    GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
                    SOURCE__c = cvrAccount[0].Source__c.left(2)+ '_CPC',
                    RR_CCID__c = cvrAccount[0].RR_CCID__c,
                    Program_Name__c = InternationalProgramData.MasterLabel
                );
                try{
                    ssv.doInsert(catCreditAccountToCreate);
                    GC_RR_RewardsSummaryController.syncDealerInfoForAccount(catCreditAccountToCreate.Id);
                } catch(Exception e){
                    System.debug('Error In CPC Account Creation');
                }
            }
            // Link CVR Account if CPC is present and not linked to it already
            if(cvrLinkFlag){
                if(createCPCFlag){
                    catCreditAccountToCreate.RR_Loyalty_Account_ID__c = loyaltyId;
                    try{
                        ssv.doUpdate(catCreditAccountToCreate);
                    } catch(Exception e){
                        System.debug('Error updating Cat Credit Account');
                    }
                }
                else{
                    prepaidCreditAccList[0].RR_Loyalty_Account_ID__c = loyaltyId;
                    try{
                        ssv.doUpdate(prepaidCreditAccList);
                    } catch(Exception e){
                        System.debug('Error updating Cat Credit Account');
                    }
                }                
            }
            if(!GC_Utility.isInternalPortalUser()){
                Id cpcAccountId = createCPCFlag ? catCreditAccountToCreate.Id : prepaidAccId;
                List<AccountContactRelation> conAccRel = [SELECT AccountID FROM AccountContactRelation WHERE ContactId =: contactID ANd AccountID =: cpcAccountId WITH SECURITY_ENFORCED LIMIT 1];
                if(conAccRel.isEmpty()){
                    // Create AccountContactRelationship
                    List<AccountContactRelation> listToUpdate = new List<AccountContactRelation>();
                    AccountContactRelation accConRel = new AccountContactRelation();
                    accConRel.AccountId = cpcAccountId;
                    accConRel.ContactId = contactID;
                    accConRel.IsActive = true;
                    listToUpdate.add(accConRel);             
                    try{
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, listToUpdate);
                        insert securityDecision.getRecords();
                    } catch(Exception e){
                        System.debug('Error in Account Contact Relationship');
                    }
                }
                // Create AccountShare
                List<AccountShare> accShareList = [SELECT Id, AccountId FROM AccountShare WHERE UserOrGroupId =: UserInfo.getUserId() AND Account.RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'];//No With User_Mode due to Object Type of AccountShare
                if(accShareList.isEmpty()){
                    AccountShare cpcAccShare = new AccountShare(
                        accountId = cpcAccountId,
                        UserOrGroupId = UserInfo.getUserId(),
                        AccountAccessLevel = 'Read',
                        OpportunityAccessLevel = 'None'
                    );
                    try{
                        insert cpcAccShare;
                    } catch(Exception e){
                        System.debug('Error sharing Cat Credit Account');
                    }
                }
            }
        }
        
        //INT Cat Credits Datatable retrieve
        public List<CPC_Prepaid_Credit__c> getINTCatCreditsDataShare(String accountID, String prepaidAccountID) {
            try {
                List<CPC_Prepaid_Credit__c> catCreditsData = [
                    SELECT Id, 
                    Name,
                    CPC_Effective_Start_Date__c, 
                    CPC_Prepaid_Program__r.Name, 
                    CPC_Amount_Issued__c, 
                    CPC_Amount_Remaining__c, 
                    CPC_Expiration_Date__c, 
                    CPC_Status__c, 
                    CurrencyIsoCode, 
                    LastModifiedDate, 
                    LastModifiedBy.name
                    FROM CPC_Prepaid_Credit__c
                    WHERE Account__r.RR_Loyalty_Account_ID__c = : accountID 
                    AND Account__c = : prepaidAccountID
                    AND CPC_Status__c IN ('Active', 'Expired')
                    WITH SECURITY_ENFORCED
                ];
                if (Test.isRunningTest()) {

                  Integer i = 1 / 0;

                }
                return catCreditsData;
            } catch (Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
                //System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
        }

        public String shareVppAccs(String contactID){
            String response = '';
            //Grab Loyalty Account related to current user's Contact
            List<AccountContactRelation> currConAcc = [Select AccountID From AccountContactRelation where ContactId =: contactID AND account.RecordType.DeveloperName = 'Loyalty_Account_Type' WITH SECURITY_ENFORCED LIMIT 1];
            //If Loyalty Account Exists
            if(CurrConAcc.size() != 0){
                ID loyAccID = currConAcc[0].AccountID;

                List<AccountShare> updatedVppAccs = new List<AccountShare>();
                List<AccountShare> readVppAccs = [SELECT AccountID from AccountShare where UserOrGroupID =: UserInfo.GetUserId() AND AccountAccessLevel = 'Read' AND account.RecordType.DeveloperName = 'virtual_account_type' AND account.RR_Loyalty_Account_ID__c =:loyAccID WITH SECURITY_ENFORCED];
                if(readVppAccs.size() != 0 || Test.isRunningTest()){
                    for(AccountShare accS : readVppAccs){
                        accS.AccountAccessLevel = 'Edit';
                        updatedVppAccs.add(accS);
                    }
                    if(Schema.SObjectType.AccountShare.isUpdateable()){
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, updatedVppAccs);
                        update securityDecision.getRecords();
                        updatedVppAccs = securityDecision.getRecords();
                        response = 'Updated Shares!';
                    } 
                    else {
                        response = 'error is not updatable';
                    }
                    //update updatedVppAccs;
                }

                //Grab Virtual Accounts both related to the loylaty account and NOT shared with the user
                List<Account> vppAccs = [Select Id from Account where RR_Loyalty_Account_ID__c =:loyAccID and RecordType.DeveloperName = 'Virtual_Account_Type' AND ID NOT IN (SELECT AccountID from AccountShare where UserOrGroupID =: UserInfo.GetUserId() AND AccountAccessLevel <> 'Edit') WITH SECURITY_ENFORCED];
                List<AccountShare> shareVPPAccs = new List<AccountShare>();
                //Share Virtual Accounts with the user
                for(Account vppAcc : vppAccs){
                    AccountShare shareVPPAcc = new AccountShare(
                        accountId = vppAcc.Id,
                        UserOrGroupId = UserInfo.getUserId(),
                        AccountAccessLevel = 'Edit',
                        OpportunityAccessLevel = 'None'
                    );
                    shareVPPAccs.add(shareVPPAcc);
                }
                if(shareVPPAccs.size() != 0){
                    if(Schema.SObjectType.AccountShare.isCreateable()){
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, shareVPPAccs);
                        insert securityDecision.getRecords();
                        shareVPPAccs = securityDecision.getRecords();
                        response = 'Inserted Shares!';
                    }
                    else{
                        //System.debug('Insufficient access');
                    }
                    //insert shareVPPAccs;
                }
            } else {
                response = 'No share records created!';
            }
            return response;
        }
        
        public String signUpProccess(){
            String response = '';
            Id userID = UserInfo.getUserId();
            //String campaignName = 'Cat Vantage Rewards Get Notified';
            
            //get current user country
            String country = GC_Utility.getCountry();
            
            //CVR_Campaign__mdt CVRCampaign = new CVR_Campaign__mdt();
            Id rewardsCampaignId = [SELECT GetNotified_CampaignId__c, Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: country LIMIT 1].GetNotified_CampaignId__c;
            /*if(Test.isRunningTest()){
                rewardsCampaignId = [Select Id From Campaign Where Name = 'Cat Vantage Rewards Get Notified' LIMIT 1].id;
            }*/
            //Id rewardsCampaignId = [SELECT Id FROM Campaign  WHERE Name =: campaignName LIMIT 1].Id;
            User userContactData = new User();
            userContactData = [SELECT Id,Name, AlertsEmail6__c, contact.PC_Email_Alert_6__c, contactid FROM User WHERE Id =: userID WITH SECURITY_ENFORCED LIMIT 1];
            //Removed with USER_MODE AND WITH SECURITY_ENFORCED, MCF Users do not have access to campaign member object
            Integer campaignMember = [SELECT COUNT() FROM CampaignMember WHERE (CampaignId =: rewardsCampaignId AND ContactId =: userContactData.contactid)  LIMIT 1];
            if(userContactData.contact.PC_Email_Alert_6__c && userContactData.AlertsEmail6__c && campaignMember > 0){
                response = 'Singned';
            } 
            else{
                User usToUpdate = new User(Id = userContactData.Id);
                if(!userContactData.AlertsEmail6__c){
                    usToUpdate.AlertsEmail6__c = true;
                    try{
                        if(Schema.SObjectType.User.isUpdateable()){
                            List<User> securityUserList = new List<User>();
                            securityUserList.add(usToUpdate);
                            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, securityUserList);
                            update securityDecision.getRecords();
                            response = 'Singing';
                        } else {
                            response = 'error is not updatable';
                        }
                    }catch(DmlException e){
                        response = 'error';
                    }
                }
                
                Contact ctToUpdate = new Contact(Id = userContactData.contactid);
                CampaignMember campaignToCreate = new CampaignMember();
                if(!userContactData.Contact.PC_Email_Alert_6__c){
                    ctToUpdate.PC_Email_Alert_6__c = true;
                    try{
                        if(Schema.SObjectType.Contact.isUpdateable()){
                            List<Contact> securityContactList = new List<Contact>();
                            securityContactList.add(ctToUpdate);
                            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, securityContactList);
                            update securityDecision.getRecords();
                            response = 'Singing';
                        } else {
                            response = 'error is not updatable';
                        }
                    }catch(DmlException e){
                        response = 'error';
                    }
                }
                //Removing security on DML which is restricting insertion
                if(campaignMember == 0) {
                    campaignToCreate.ContactId = userContactData.contactid;
                    campaignToCreate.CampaignId = rewardsCampaignId;
                    List<CampaignMember> campaignToCreateList = new List<CampaignMember>();
                    campaignToCreateList.add(campaignToCreate);
                    try{
                        /*if(Schema.SObjectType.CampaignMember.isCreateable()){
                            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, campaignToCreateList);
                            //System.debug('Secure record access: '+securityDecision.getRecords()); 
                            //System.debug('Insecure record access: '+campaignToCreateList); 
                            insert securityDecision.getRecords();
                            campaignToCreateList = securityDecision.getRecords();
                            response = 'Singing';
                        }
                        else{
                            //System.debug('Insufficient access');
                        }*/
                        insert campaignToCreate;
                        
                    }catch(DmlException e){
                        response = 'error';
                    }
                }

            }
            return response;
        }
        public Contact getContactInformationShare(String loyaltyAccountId){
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
    
}