public with sharing class GC_LMP_RedemptionController {
    private  static LoyaltyProgramMember lpm;
    private static final String VIRTUAL_ACCOUNT_TYPE_ID = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
    private static final String ACCOUNT_STATUS_ACTIVE ='ACTIVE';
    private static final String ACCOUNT_STATUS_EXPIRED ='EXPIRED';
    private static final String ACCOUNT_STATUS_CANCELLED ='CANCELLED';
    private static final String CAT_PREPAID_CAMPAIGN_NAME = 'Cat Prepaid Campaign';
    private static final String FOACCOUNT = 'FO';
    private static final String SUBACCOUNT = 'Sub Account';
    private static final String CREDIT_TYPE = 'Rewards';
    private static final Integer LEAP_YEARS_DAYS = 366;
    private static final Integer NON_LEAP_YEARS_DAYS = 365;
    private static final String CERTIFICATE_SEND = 'Certificate Send';
    private static final String EMAIL_CERTIFICATE_STATUS = 'Certificate Resend';
    private static final String CAT_REWARDS_TYPE = 'Cat Rewards';
    private static final String CAT_CARD_REWARDS_TYPE = 'Cat Card Rewards';
    private static final string MCF_REDEMPTION = 'MCF Redemption';	
    
    public static String lmpRedemptionProcess(String ltyAcc, String catCardAcc, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard, Boolean isINT){
        String statusMessage = 'Failure';
        //Confirm Current User Has Sharing to the Loyalty Account Passed through
        List<Account> accountList = [SELECT Id FROM Account WHERE Id = :ltyAcc WITH USER_MODE LIMIT 1];
        if (!accountList.isEmpty()) {
            //This class will only get called after security checks in GC_RR_Rewards_Redeem_Controller + Tokenization have passed
            lpm = new sharingUtil().queryLoyaltyProgramMember(ltyAcc);
            //Only continue if LPM was properly queried
            if(lpm != null){
                if(isINT){
                    statusMessage = redeemProcessINT(ltyAcc, catCardAcc, redeemAmountFromLoyalty, redeemAmountFromCatCard);
                } else{
                    statusMessage = redeemProcessNA(ltyAcc, catCardAcc, redeemAmountFromLoyalty, redeemAmountFromCatCard);
                }
            }
        }
        return statusMessage;
    }

    private static String redeemProcessNA(String ltyAcc, String catCardAcc, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard){
        // Capture Response Time Start
        long startTime = System.currentTimeMillis();
        String operation;
        String status;
        String message;
        String statusCode; 
        Integer responseTime; 
        
        // Class and Method Definitions
        String className = 'GC_LMP_RedemptionController';
        String methodName = 'redeemProcessNA';
        
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
        String loyaltyAccountId = ltyAcc;
        String catCardAccountId = '';
        if(catCardAcc != null){
             catCardAccountId = catCardAcc;
        }
        if(redeemAmountFromLoyalty >= 0 && redeemAmountFromCatCard >= 0){
            //Create Instance of Transaction Journal
            TransactionJournal xjournal = null;
            
             // 2. Populate VPP Account, do not insert yet - API Callouts require us to hold
            Account vppAccount = createVirtualAccountShare(
                loyaltyAccountId,
                redeemAmountFromLoyalty,
                redeemAmountFromCatCard
            );
            
            // 3. exit if Virtual Account (VPP) was not populated
            if (vppAccount == null) {
                return 'Failure';
            }
            // 4. Callout to TSYS first
            String response = 'Error in TSYS Callout';
            try{
                if (Test.isRunningTest()) {
                    System.debug('No web callout for TSYS when test is running');
                } else {
                    //Updated to realtime VAN Generation callout used in PCC Redemption API, expected response = VAN__c value
                    response = API_CVR_AccountProcess_Redeem_Controller.callPrepaidAccount(vppAccount);
                }
            } catch(Exception e){
                return 'Failure';
            }
           	
            //even if response fails create VPP acc
            if(response != 'Error in TSYS Callout'){
                vppAccount.Van__c = response;
            }
            else{
                vppAccount.Van__c = null;
                vppAccount.Error_Messages__c = 'Error in TSYS Callout';
            }
            if (redeemAmountFromLoyalty > 0) {
                try{//Only create Transaction Journal if we have a redemption amount from Loyalty
                    xjournal = createTransactionJournalShare(
                        loyaltyAccountId,
                        redeemAmountFromLoyalty
                    );
                    if(xjournal != null){
                        try{//Implies API Callouts Are completed successfully, we may now insert
                            ssv.doInsert(vppAccount);
                            //if ssv fails create debug log obj record
                        } catch(Exception e){
                            long endTime = System.currentTimeMillis();
                            operation = 'Insertion';
                            status = '';
                            message = e.getMessage();
                            statusCode = '';
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                            return 'Failure';
                        }
                    } else{
                        //create debug log obj record
                        long endTime = System.currentTimeMillis();
                        operation = 'Insertion';
                        status = '';
                        message = 'Error in createTransactionJournalShare';
                        statusCode = '';
                        responseTime = (Integer)(endTime - startTime);
                        API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                        return 'Failure';
                    }
                } catch(Exception e){
                    return 'Failure';
                }
            } else if (redeemAmountFromLoyalty == 0 && redeemAmountFromCatCard > 0){//Amount to redeem from Cat Card -> No Transaction Journal Created
                try{
                    ssv.doInsert(vppAccount);
                } catch(Exception e){
                    long endTime = System.currentTimeMillis();
                    operation = 'Insertion';
                    status = '';
                    message = e.getMessage();
                    statusCode = '';
                    responseTime = (Integer)(endTime - startTime);
                    API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                    return 'Failure';
                }
            }
            return createRedemptionDetailRecords(redeemAmountFromLoyalty, redeemAmountFromCatCard, catCardAccountId, xjournal, vppAccount, null);
            
        }else{
            return 'Can\'t redeem negative amounts';
        }
    }

    //Updated Redemption Process for International Data Model
    private static String redeemProcessINT(String ltyAcc, String catCardAcc, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard){
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
        String loyaltyAccountId = ltyAcc;
        String catCardAccountId = '';
        if(catCardAcc != null){
             catCardAccountId = catCardAcc;
        }
        if(redeemAmountFromLoyalty >= 0 && redeemAmountFromCatCard >= 0){
            //Create Instance of Transaction Journal
            TransactionJournal xjournal = null;
            if (redeemAmountFromLoyalty > 0) {
                xjournal = createTransactionJournalShare(
                    loyaltyAccountId,
                    redeemAmountFromLoyalty
                );
                if(redeemAmountFromLoyalty > 0 && xjournal == null){
                    return 'Failure';
                }
            }
            String countryAcronym = lpm.Source__c.left(2);
            GC_RR_Countries_Config__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: countryAcronym WITH USER_MODE LIMIT 1];
            //Account will either be found and returned or inserted, shared and returned -> Cannot be assumed that user has sharing to Cat Credit Account on first redemption
            Account catCreditAccount = new sharingUtil().queryCatCreditAccount();
            new sharingUtil().shareAccDetails(catCreditAccount);

            //2. Create Cat Prepaid Credit
            CPC_Prepaid_Credit__c catCreditRecord = new CPC_Prepaid_Credit__c();
            
            if(catCreditAccount != null){
                //Lookup to Program Record requires withoutSharing insert here
                catCreditRecord = new sharingUtil().insertCatCreditRecord(catCreditAccount, redeemAmountFromLoyalty, redeemAmountFromCatCard, InternationalProgramData.Program_Id__c);
                if(catCreditRecord == null){
                    return 'Failure';
                }
            }
            string successCatCreditId;
            GC_RR_Countries_Config__mdt countryConfig = [SELECT Id, LMP_Rewards_Redemption_Detail_Enabled__c, FiServ_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: countryAcronym WITH USER_MODE LIMIT 1];
            if(!countryConfig.FiServ_Enabled__c){
            	successCatCreditId =  createRedemptionDetailRecords(redeemAmountFromLoyalty, redeemAmountFromCatCard, catCardAccountId, xjournal, null, catCreditRecord);
            }
            else{
                successCatCreditId = catCreditRecord.Id;
            }
            // Indicates everything succeeded
            return successCatCreditId;
        }
        return 'Can\'t redeem negative amounts';
    }
    @TestVisible
    private static String createRedemptionDetailRecords(Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard, String catCardAccountId, TransactionJournal xjournal, Account vppAccount, CPC_Prepaid_Credit__c catCreditAccount){
        List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
        
        //Tie One Redemption Detail To Transaction Journal
        if (redeemAmountFromLoyalty > 0 && xjournal != null) {
            RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                RR_Redemption_Date__c = Date.today(),
                RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                RR_Transaction_Journal_ID__c = xjournal.Id,
                RR_Redemption_Bucket_Amount__c = redeemAmountFromLoyalty,
                RR_Virtual_Account__c = vppAccount != null ? vppAccount.Id : null,
                RR_Cat_Credit_ID__c = catCreditAccount != null ? catCreditAccount.Id : null,
                CurrencyIsoCode = vppAccount != null ? vppAccount.CurrencyIsoCode : catCreditAccount.CurrencyIsoCode
            );
            detailList.add(loyaltyRewardsDetail);
        }
        //Tie One Redemption Detail To Cat Card Account
        if (String.isNotBlank(catCardAccountId) && redeemAmountFromCatCard > 0) {
            RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                RR_Redemption_Date__c = Date.today(),
                RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                RR_Redemption_Bucket_Amount__c = redeemAmountFromCatCard,
                RR_Cat_Card_Corp_Account__c = catCardAccountId,
                RR_Virtual_Account__c = vppAccount != null ? vppAccount.Id : null,
                RR_Cat_Credit_ID__c = catCreditAccount != null ? catCreditAccount.Id : null,
                CurrencyIsoCode = vppAccount != null ? vppAccount.CurrencyIsoCode : catCreditAccount.CurrencyIsoCode
            );
            detailList.add(catCardRewardsDetail);
        }
        if (detailList.size() > 0) {
            try{
                createRewardsRedemptionDetailShare(lpm.accountId, detailList);
            } catch(Exception e){
                return 'Failure';
            }
        }
        // Indicates everything succeeded
        return vppAccount != null ? vppAccount.Id : catCreditAccount.Id;
    }

    //Create Redemption Detail
    @TestVisible
    private static void createRewardsRedemptionDetailShare(String loyaltyAccountId, List<RR_Rewards_Redemption_Detail__c> detailList) {
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
        // 2. Sanitize RR_Rewards_Redemption_Detail__c objects to pass through validation rules
        List<RR_Rewards_Redemption_Detail__c> sanitizedDetails = new List<RR_Rewards_Redemption_Detail__c>();
        for (RR_Rewards_Redemption_Detail__c detail : detailList) {
            if (detail.RR_Redemption_Bucket__c == CAT_CARD_REWARDS_TYPE) {
                String catCardAccountId = detail.RR_Cat_Card_Corp_Account__c;
                Account catCardAccount = [
                    SELECT ID, CurrencyIsoCode
                    FROM Account
                    WHERE ID = :catCardAccountId
                    WITH USER_MODE
                ];
                detail.CurrencyIsoCode = catCardAccount.CurrencyIsoCode;
            } else if(detail.RR_Redemption_Bucket__c != CAT_REWARDS_TYPE) {
                throw new AuraHandledException('Invalid Redemption Bucket: ' + detail.RR_Redemption_Bucket__c);
            }
            // Also, update Source__c from Loyalty Account
            if (lpm != null) {
                detail.Source__c = lpm.SOURCE__c;
            }
            sanitizedDetails.add(detail);
        }
        try{
            //Insert Without Sharing -> Lookup to Transaction Journal Requires User Access
            sanitizedDetails = new sharingUtil().insertRedemptionDetail(sanitizedDetails);
        } catch(Exception e){
            System.debug('Generic Catch Error - Redemption Detail Insert');
        }
    }
                

    //Create Transaction Journal
    private static TransactionJournal createTransactionJournalShare(String loyaltyAccountId, Decimal redeemAmountFromLoyalty){
        TransactionJournal xjournal = new TransactionJournal();
        TransactionJournal recordedXjournal = null;
        try {
            //Grab Current User's Timezone
            DateTime now = DateTime.now();
            Timezone tz = UserInfo.getTimeZone();

            if(tz.getDisplayName() != 'GMT'){
                integer offset = tz.getOffset(now) * -1;
                now = now.addSeconds(offset/1000);
            }
            //Create Transaction Journal record
            xjournal.CCID__c = lpm.CCID__c;
            xjournal.ActivityDate = now;
            xjournal.TransactionAmount = redeemAmountFromLoyalty;
            xjournal.Source__c = lpm.source__c;
            xjournal.CurrencyIsoCode = lpm.CurrencyIsoCode;
            xjournal.MemberId = lpm.Id;
            xjournal.Status = 'Pending';

            Boolean successRedeemed = false;
			successRedeemed = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(xjournal);
            if(successRedeemed){
               String expectedExtTransNumber =  String.valueOf(xjournal.CCID__c) + '_' + String.valueOf(xjournal.ActivityDate).replaceAll('[^0-9]', '');
               //May need to be without sharing 
               try {
                    recordedXjournal = new sharingUtil().queryTransactionJournalId(expectedExtTransNumber);  
        		} catch(Exception e) {
            		System.debug('Generic Catch Error');
        		}
            }
        } catch(Exception e) {
            System.debug('Generic Catch Error');
        }
        if (recordedXjournal == null) {
            return null;
        }
        return recordedXjournal;
    }

    //Populate Virtual Account Fields
    private static Account createVirtualAccountShare(String loyaltyAccountId, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard) {
        //Format Contact Phone Number
        String mobileCountryCode;
        String virtualAccountPhone;
        
        List<Contact> contactList = new sharingUtil().getRewardsContact(loyaltyAccountId);
        
        //if (lpm.contact.Mobile_Country_Code__c != null && lpm.contact.MobilePhone != null) {
        if (contactList[0].Mobile_Country_Code__c != null && contactList[0].MobilePhone != null) {
            mobileCountryCode = contactList[0].Mobile_Country_Code__c;
            virtualAccountPhone = mobileCountryCode.substringBetween('(',')') + ' ' + contactList[0].MobilePhone;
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
        String arCountry = lpm.SOURCE__c.left(2);
        Decimal totalRedeemAmount = redeemAmountFromLoyalty + redeemAmountFromCatCard;
        Account vppAccount = new Account(
            RecordTypeId = VIRTUAL_ACCOUNT_TYPE_ID,
            RR_Loyalty_Account_ID__c = lpm.accountId,
            ParentId = lpm.accountId,
            Name = lpm.account.Name,
            Account_AR_Country__c = arCountry,
            Prepaid_Currency__c = lpm.CurrencyIsoCode,
            CurrencyIsoCode = lpm.CurrencyIsoCode,
            //Email_to_send_Certificate__c = lpm.contact.Email,
            //Customer_Contact_Name__c = lpm.contact.Name,
            Email_to_send_Certificate__c = contactList[0].Email,
            Customer_Contact_Name__c = contactList[0].Name,
            Phone_Number__c = (virtualAccountPhone != null) ? virtualAccountPhone : '',
            Account_Status__c = ACCOUNT_STATUS_ACTIVE,
            Credit_Expiration_Date__c = Date.today().addDays(expirationDays - 1).addYears(1),
            Effective_Start_Date__c = Date.today().addDays(0),
            Prepaid_Credit_Amount__c = totalRedeemAmount,  
            Available_Amount__c = totalRedeemAmount,  
            GC_CA_Email_Certificate_Status__c = '',
            Dealer_Name__c = String.isBlank(lpm.account.Dealer_Name__c) ? system.label.GC_TYSYS_None : lpm.account.Dealer_Name__c,
            Credit_Type__c = CREDIT_TYPE,
            RR_CCID__c = String.isBlank(lpm.account.RR_CCID__c) ? '' : lpm.account.RR_CCID__c,
            DCN__c = String.isBlank(lpm.account.DCN__c)? '' : lpm.account.DCN__c,
            RR_Loyalty_Origination__c = MCF_REDEMPTION,
            TYSYS_Callout__c = true
        );

        if(!String.isBlank(lpm.account.Dealer_Code_del__c)){
            vppAccount.Dealer_Code_del__c = lpm.account.Dealer_Code_del__c;
            vppAccount.Dealer_Code__c = lpm.account.Dealer_Code_del__c;
        }
        

        // 4. Get PAN value from country object
        List<TA_Country__c> countryList = [Select Id, GC_CA_PAN__c, GC_CA_Rewards_Source_DB__c FROM TA_Country__c WHERE Country_Code__c =: arCountry WITH USER_MODE];
        
        if (countryList.size() > 0) {
            if (countryList[0].GC_CA_PAN__c != null) {
                List<Account> accountList = new sharingUtil().queryPanAccount(countryList[0].GC_CA_PAN__c);
                vppAccount.Program_Name__c = accountList.size() > 0 ? accountList[0].Name : '';
                vppAccount.PAN__c = countryList[0].GC_CA_PAN__c;
            }
            if (countryList[0].GC_CA_Rewards_Source_DB__c != null) {
                vppAccount.SOURCE__c = countryList[0].GC_CA_Rewards_Source_DB__c;
            }
        }

        // 5. Insert new VPP Account object securely
        //secureSave.doInsert(vppAccount);
        return vppAccount;
    }
    @TestVisible
    private without sharing class sharingUtil {
        //TODO new story - Share Loyalty Program Member on MCF Login - Remove without sharing but analyze impacts of reward Contact Access before removing
        //User will lose access to contact. fields as Rewards Contact is not always shared with current user
        private LoyaltyProgramMember queryLoyaltyProgramMember(String ltyAccountId){
            //Grab All needed Rewards Contact + Loyalty Account Information and attach to LPM record
            LoyaltyProgramMember queryLPM;
            queryLPM = [Select Id, CCID__c,Source__c,CurrencyIsoCode, contactId, contact.Name, contact.Email, contact.Mobile_Country_Code__c, contact.MobilePhone, AccountId, Account.Name, Account.Dealer_Name__c,Account.Dealer_Code_del__c,Account.RR_CCID__c,Account.DCN__c FROM LoyaltyProgramMember WHERE AccountId =:ltyAccountId LIMIT 1];
            return queryLPM;
        }
        //MCF User will not have access to PAN Account
        private List<Account> queryPanAccount(String panNumber){
            List<Account> accountList = new List<Account>();
            accountList = [Select Id, Name From Account WHERE AccountNumber =: panNumber WITH SECURITY_ENFORCED];
            return accountList;
        }
        //MCF User will not always have sharing to the Cat Credit Account immedietly
        @TestVisible
        private Account queryCatCreditAccount(){
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
            List<Account> catCreditAccounts;
            String catCreditSource = lpm.Source__c.left(3)+'CPC';
            // IF lpm.CCID__c != null -> Check Both first -> Then Check Just Against CCID ->
            //Else  Just Check Both first
            //Then Create

            //catCreditAccounts = [Select Id, CurrencyIsoCode, Source__c From Account WHERE (RR_CCID__c =: lpm.CCID__c AND RR_Loyalty_Account_ID__c =: lpm.accountId) AND GC_Record_Type__c = 'Prepaid_Credit_Account_Type'  AND Source__c =: catCreditSource WITH SECURITY_ENFORCED LIMIT 1];
            catCreditAccounts = [Select Id, CurrencyIsoCode, Source__c From Account WHERE RR_Loyalty_Account_ID__c =: lpm.accountId AND GC_Record_Type__c = 'Prepaid_Credit_Account_Type' AND Source__c =: catCreditSource WITH SECURITY_ENFORCED LIMIT 1];
            if(lpm.CCID__c != null && catCreditAccounts.isEmpty()){
                catCreditAccounts = [Select Id, CurrencyIsoCode, Source__c From Account WHERE (RR_CCID__c =: lpm.CCID__c) AND GC_Record_Type__c = 'Prepaid_Credit_Account_Type'  AND Source__c =: catCreditSource WITH SECURITY_ENFORCED LIMIT 1];
                if(!catCreditAccounts.isEmpty()){
                    catCreditAccounts[0].RR_Loyalty_Account_ID__c = lpm.accountId;
                    try{
                        ssv.doUpdate(catCreditAccounts);
                    } catch(Exception e){
                        System.debug('Error updating Cat Credit Account');
                    }
                    User currentUserContact;
                    //Check if Internal user or not
                    if(!GC_Utility.isInternalPortalUser()){
                        currentUserContact = [Select Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1 ];
                        //Only Proceed to share if the current User is an MCF User
                        if(currentUserContact != null){
                            AccountContactRelation accContactRel = new AccountContactRelation(
                                AccountId = catCreditAccounts[0].Id,
                                ContactId = currentUserContact.ContactId,
                                isActive = true
                            );
                            try{
                                ssv.doInsert(accContactRel);
                            } catch(Exception e){
                                //Continue in case of failure, Sharing handled on Summary Page
                                //return catCreditAccountToCreate;
                            }
                            
                            AccountShare shareCatCreditAccount = new AccountShare(
                                accountId = catCreditAccounts[0].Id,
                                UserOrGroupId = UserInfo.getUserId(),
                                AccountAccessLevel = 'Read',
                                OpportunityAccessLevel = 'None'
                            );
                            try{
                                ssv.doInsert(shareCatCreditAccount);
                            } catch(Exception e){
                                //Continue in case of failure, Sharing handled on Summary Page
                                //return catCreditAccountToCreate;
                            }
                        }
                    }
                }
                else{

                    catCreditAccounts = checkRelatedCVRContactEmail();

                }
            }
            if(!catCreditAccounts.isEmpty()){
                return catCreditAccounts[0];
            } else{
                GC_RR_Countries_Config__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: lpm.Source__c.left(2) WITH USER_MODE LIMIT 1];
                Account catCreditAccountToCreate = new Account(
                        Name = lpm.account.Name,
                        CurrencyIsoCode = lpm.CurrencyIsoCode,
                        Country__c = lpm.Source__c.left(2),
                        Account_Country__c= lpm.Source__c.left(2),
                        RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                        GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
                        SOURCE__c = lpm.Source__c.left(2)+ '_CPC',
                        RR_Loyalty_Account_ID__c = lpm.accountId,
                    	RR_CCID__c = lpm.CCID__c,
                    	Program_Name__c = InternationalProgramData.MasterLabel
                    );

                    try{
                        ssv.doInsert(catCreditAccountToCreate);
                    } catch(Exception e){
                        return null;
                    }
                    //We can mantian USER MODE for the current User details
                    User currentUserContact;
                    currentUserContact = [Select Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1 ];
                    //Only Proceed to share if the current User is an MCF User
                    if(currentUserContact != null){
                        AccountContactRelation accContactRel = new AccountContactRelation(
                            AccountId = catCreditAccountToCreate.Id,
                            ContactId = currentUserContact.ContactId,
                            isActive = true
                        );
                        try{
                            ssv.doInsert(accContactRel);
                        } catch(Exception e){
                            //Continue in case of failure, Sharing handled on Summary Page
                            return catCreditAccountToCreate;
                        }
    
                        AccountShare shareCatCreditAccount = new AccountShare(
                            accountId = catCreditAccountToCreate.Id,
                            UserOrGroupId = UserInfo.getUserId(),
                            AccountAccessLevel = 'Read',
                            OpportunityAccessLevel = 'None'
                        );
                        try{
                            ssv.doInsert(shareCatCreditAccount);
                        } catch(Exception e){
                            //Continue in case of failure, Sharing handled on Summary Page
                            return catCreditAccountToCreate;
                        }
                    }

                    return catCreditAccountToCreate;
            }
        }
        
         private List<Account> checkRelatedCVRContactEmail(){
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
            List<Account> catCreditAccounts = new List<Account>();
            //Get CVR contacts with email
            List<AccountContactRelation> ltyAssContact = [SELECT Id, Contact.Name, Contact.Email, Account.SOURCE__c, AccountId FROM AccountContactRelation WHERE AccountId =: lpm.accountId WITH SECURITY_ENFORCED];
            if(!ltyAssContact.isEmpty()){
                //Collect emails
                Set<String> emailSet = new Set<String>();
                for(AccountContactRelation cont : ltyAssContact){
                    emailSet.add(cont.Contact.Email);
                }
                //Query CPC contacts with matching emails
                List<AccountContactRelation> cpcAssContact = [SELECT Id, Contact.Name, Contact.Email, Account.SOURCE__c, Account.GC_Record_Type__c, AccountId FROM AccountContactRelation WHERE Account.GC_Record_Type__c = 'Prepaid_Credit_Account_Type' And Contact.Email In:emailSet WITH SECURITY_ENFORCED];
                if(!cpcAssContact.isEmpty()){
                    //Check if both sources are same
                    if(ltyAssContact[0].Account.SOURCE__c.left(2) == cpcAssContact[0].Account.SOURCE__c.left(2)){
                        catCreditAccounts = [SELECT Id, Name, CurrencyIsoCode, Source__c, RR_Loyalty_Account_ID__c FROM Account WHERE Id =: cpcAssContact[0].AccountId WITH SECURITY_ENFORCED LIMIT 1];
                        List<Account> cvrAcc = [SELECT Id, Name FROM Account WHERE Id =: ltyAssContact[0].AccountId WITH SECURITY_ENFORCED LIMIT 1];
                        Boolean isAccMatched = GC_CPC_FuzzyMatchHelper.isFuzzyMatch(catCreditAccounts[0].Name, cvrAcc[0].Name, 70);
                        if(!isAccMatched){
                            //Create new cpc account
                            catCreditAccounts.clear();
                            return catCreditAccounts;
                        }
                        else{
                            catCreditAccounts[0].RR_Loyalty_Account_ID__c = lpm.accountId;
                            try{
                                ssv.doUpdate(catCreditAccounts);
                            } catch(Exception e){
                                System.debug('Error updating Cat Credit Account');
                            }
                            User currentUserContact;
                            currentUserContact = [Select Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1 ];
                            System.debug('currentUserContact');
                            //Only Proceed to share if the current User is an MCF User
                            if(currentUserContact != null){
                                AccountContactRelation accContactRel = new AccountContactRelation(
                                    AccountId = catCreditAccounts[0].Id,
                                    ContactId = currentUserContact.ContactId,
                                    isActive = true
                                );
                                try{
                                    ssv.doInsert(accContactRel);
                                } catch(Exception e){
                                    //Continue in case of failure, Sharing handled on Summary Page
                                    //return catCreditAccountToCreate;
                                }
                                
                                AccountShare shareCatCreditAccount = new AccountShare(
                                    accountId = catCreditAccounts[0].Id,
                                    UserOrGroupId = UserInfo.getUserId(),
                                    AccountAccessLevel = 'Read',
                                    OpportunityAccessLevel = 'None'
                                );
                                try{
                                    ssv.doInsert(shareCatCreditAccount);
                                } catch(Exception e){
                                    //Continue in case of failure, Sharing handled on Summary Page
                                    //return catCreditAccountToCreate;
                                }
                            }
                        }
                    }
                }
            }
            return catCreditAccounts;
        }
        
         private List<Contact> getRewardsContact(String loyaltyAccountId){
            List<Contact> contactList = [SELECT Id, Email, Name, Mobile_Country_Code__c, MobilePhone, Account.RecordType.DeveloperName, AccountId, Account.Name FROM Contact WHERE (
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
            return contactList;
        }
         @TestVisible 
         private void shareAccDetails(Account catCreditAccount){
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
            User currentUserContact;
            currentUserContact = [Select Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1 ];
			List<AccountShare> accShare = [Select Id, accountId, UserOrGroupId From AccountShare Where accountId =: catCreditAccount.Id And UserOrGroupId =: UserInfo.getUserId() WITH USER_MODE ];
            if(accShare.isEmpty()){
                //Only Proceed to share if the current User is an MCF User
                if(currentUserContact != null){
                    AccountContactRelation accContactRel = new AccountContactRelation(
                        AccountId = catCreditAccount.Id,
                        ContactId = currentUserContact.ContactId,
                        isActive = true
                    );
                    try{
                        ssv.doInsert(accContactRel);
                    } catch(Exception e){
                        //Continue in case of failure, Sharing handled on Summary Page
                        //return catCreditAccountToCreate;
                    }
                    
                    AccountShare shareCatCreditAccount = new AccountShare(
                        accountId = catCreditAccount.Id,
                        UserOrGroupId = UserInfo.getUserId(),
                        AccountAccessLevel = 'Read',
                        OpportunityAccessLevel = 'None'
                    );
                    try{
                        ssv.doInsert(shareCatCreditAccount);
                    } catch(Exception e){
                        //Continue in case of failure, Sharing handled on Summary Page
                        //return catCreditAccountToCreate;
                    }
                }
            }
        }
        
        //Lookup to Program Record requires without sharing insert method despite having Object/Field level access
        @TestVisible
        private CPC_Prepaid_Credit__c insertCatCreditRecord(Account catCreditAccount, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard, String programId){
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
            CPC_Prepaid_Credit__c catCreditRecord = new CPC_Prepaid_Credit__c();
            catCreditRecord.Account__c = catCreditAccount.Id;
            catCreditRecord.CurrencyIsoCode = catCreditAccount.CurrencyIsoCode;
            catCreditRecord.Source__c = catCreditAccount.SOURCE__c;
            catCreditRecord.CPC_Effective_Start_Date__c = System.today();
            catCreditRecord.CPC_Expiration_Date__c = System.today().addYears(2);
            catCreditRecord.CPC_Email_Certificate_Status__c = '';
            catCreditRecord.CPC_Status__c = 'Active';
            catCreditRecord.CPC_Amount_Issued__c = (redeemAmountFromLoyalty + redeemAmountFromCatCard);
            catCreditRecord.CPC_Prepaid_Program__c = programId;
            catCreditRecord.CPC_Credit_Type__c = 'Rewards';
            try{
               //insert catCreditRecord;
               ssv.doInsert(catCreditRecord);
            } catch(Exception e){
                return null;
            }
            return catCreditRecord;
        }
        //User does not have access to Transaction Journal Records after API Inserts it as Caterpillar Financial User
        private TransactionJournal queryTransactionJournalId(String externalTransactionNumber){
            TransactionJournal xJournal;
            xJournal = [SELECT Id, Name FROM TransactionJournal WHERE ExternalTransactionNumber =: externalTransactionNumber WITH SECURITY_ENFORCED];
            return xJournal;
        }
        @TestVisible
        private List<RR_Rewards_Redemption_Detail__c> insertRedemptionDetail(List<RR_Rewards_Redemption_Detail__c> detailList){
            long startTime = System.currentTimeMillis();
            // Class and Method Definitions
            String className = 'GC_LMP_RedemptionController';
            String methodName = 'insertRedemptionDetail';
            
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
            try {
                ssv.doInsert(detailList);
            } catch(Exception e){
                //create debug log obj record
                long endTime = System.currentTimeMillis();
                String operation = 'Insertion';
                String status = '';
                String message = e.getMessage();
                String statusCode = '';
                Integer responseTime = (Integer)(endTime - startTime);
                API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                System.debug('Exception inserting Redemption Detail');
                return null;
            }
            return detailList;
        }
    }
}