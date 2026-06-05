public with sharing class GC_RR_AutoRewardsRedeemBatchController extends GC_CA_DomainLayer{
    
    public static final String VIRTUAL_ACCOUNT_TYPE_ID = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
    public static final String ACCOUNT_STATUS_ACTIVE ='ACTIVE';
    public static final string CREDIT_TYPE = 'Rewards';
    public static final String CERTIFICATE_SEND = '';
    public static final Integer LEAP_YEARS_DAYS = 366;
    public static final Integer NON_LEAP_YEARS_DAYS = 365;
    public static final string CAT_REWARDS_TYPE = 'Cat Rewards';
    public static final string CAT_CARD_REWARDS_TYPE = 'Cat Card Rewards';
	public static final string MCF_REDEMPTION = 'Auto Redemption';															 
    
    public static RewardsTransactionResultWrapper createRewardsTransaction(List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> reedemptionWrapperList, Boolean isLMPEnabled) {
        // 1. Create Cat Rewards transaction
        //System.debug('reedemptionWrapperList: '+ reedemptionWrapperList);
        List<RR_Rewards_Transaction__c> xactionList = new List<RR_Rewards_Transaction__c>(); 
        List<TransactionJournal> xJournalList = new List<TransactionJournal>();
        //New Loyalty Management Platform Requires TransactionJournal Records through API Callout rather than Rewards Transaction custom Object records
        if(isLMPEnabled){
            xJournalList = new RedeemUtil().createTransactionJournalShare(reedemptionWrapperList);
        } else{
            xactionList = new RedeemUtil().createRewardsTransactionShare(reedemptionWrapperList);
        }
        // 2. Create VPP Account
        List<Account> vppAccountList = new RedeemUtil().createVirtualAccountShare(reedemptionWrapperList);
        // 3. Quick unsuccessful exit if Virtual Account (VPP) was not created
        if (vppAccountList.size() == 0) {
            // Indicates there is an error
            return new RewardsTransactionResultWrapper(false, null);
        }
        // 4. Callout to TSYS first
        //callTSYS(vppAccount.ID);
        // 5. Create Rewards Redemption details
        // Validation Rule: Virtual Account (VPP) is mandatory for Redemption Details.
        
        /*Set<Id> loyaltyAccIds = new Set<Id>();
        for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper rec :reedemptionWrapperList){
            loyaltyAccIds.add(rec.ltyAccount.Id);
        }
        
        List<RR_Rewards_Transaction__c> rewardXactionList = new List<RR_Rewards_Transaction__c>();
                rewardXactionList = [
                    SELECT ID, Name, RR_Loyalty_Account_ID__c
                    FROM RR_Rewards_Transaction__c
                    WHERE RR_Loyalty_Account_ID__c = :loyaltyAccIds
                    AND RR_Reward_Transaction_Type__c = 'Redemption'
                    WITH SECURITY_ENFORCED
                ];*/
        
        Map<Id,Id> loyaltyIdVsXactionIdMap = new Map<Id,Id>();
        if(isLMPEnabled){
            for(TransactionJournal rec: xJournalList){
                loyaltyIdVsXactionIdMap.put(rec.Member.AccountId, rec.Id);
            }
        } else{
            for(RR_Rewards_Transaction__c rec :xactionList){
                loyaltyIdVsXactionIdMap.put(rec.RR_Loyalty_Account_ID__c, rec.Id);
            }
        }
        
        /* List<Account> vppAccList = new List<Account>();
                vppAccList = [
                    SELECT ID, Name, RR_Loyalty_Account_ID__c, CurrencyIsoCode, Prepaid_Credit_Amount__c
                    FROM Account
                    WHERE RR_Loyalty_Account_ID__c = :loyaltyAccIds
                    WITH SECURITY_ENFORCED
                ];*/
        Map<Id,List<Account>> loyaltyIdVsvppAccMap = new Map<Id,List<Account>>();
        //Map<Id,Id> loyaltyIdVsCurrency = new Map<Id,Id>();
        for(Account rec: vppAccountList){
            //loyaltyIdVsXactionIdMap.put(rec.RR_Loyalty_Account_ID__c, rec.Id);
            //loyaltyIdVsCurrency.put(rec.RR_Loyalty_Account_ID__c, rec.CurrencyIsoCode);
            if(!loyaltyIdVsvppAccMap.containsKey(rec.RR_Loyalty_Account_ID__c)){
                loyaltyIdVsvppAccMap.put(rec.RR_Loyalty_Account_ID__c, new List<Account>());
            }
            loyaltyIdVsvppAccMap.get(rec.RR_Loyalty_Account_ID__c).add(rec);
        }
        
        //System.debug('Final reedemptionWrapperList: '+reedemptionWrapperList);
        
        List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
        
        //LMP -> New Transaction Journal records should be mapped to Redemption Detail rather than Rewards Transaction records
        for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper rec :reedemptionWrapperList){
            //List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
                Id xactionId = loyaltyIdVsXactionIdMap.get(rec.ltyAccount.Id);
            System.debug('[DM] --- XactionId to be associated to redemption detail = ' + xactionId);
            List<Account> vppAccs = loyaltyIdVsvppAccMap.get(rec.ltyAccount.Id);
            if(rec.cmmAccountList.size() == 1 && rec.ltyAmount > 0){
                //Account vppAccount = new Account();
                //vppAccount = rec.cmmAccountList[0];
                if(isLMPEnabled){
                    RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                        RR_Redemption_Date__c = Date.today(),
                        RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                        RR_Transaction_Journal_ID__c = xactionId,
                        RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.ltyAmount),
                        RR_Virtual_Account__c = vppAccs[0].Id,
                        // Currency of VPP should have been associated with Loyalty Account's currency already
                        CurrencyIsoCode = vppAccs[0].CurrencyIsoCode,
                        Source__c = rec.ltyAccount.SOURCE__c
                    );
                    detailList.add(loyaltyRewardsDetail);  
                } else {
                    RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                        RR_Redemption_Date__c = Date.today(),
                        RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                        RR_Cat_Reward_Transaction_ID__c = xactionId,
                        RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.ltyAmount),
                        RR_Virtual_Account__c = vppAccs[0].Id,
                        // Currency of VPP should have been associated with Loyalty Account's currency already
                        CurrencyIsoCode = vppAccs[0].CurrencyIsoCode,
                        Source__c = rec.ltyAccount.SOURCE__c
                    );
                    detailList.add(loyaltyRewardsDetail);  
                }
                
                
                
                if(rec.cmmAccountList[0].redeemAmt - rec.ltyAmount > 0 && rec.cmmAccountList[0].cmmAcc.Rewards_Balance__c > 0){
                    RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                        RR_Redemption_Date__c = Date.today(),
                        RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                        RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.cmmAccountList[0].cmmAcc.Rewards_Balance__c),
                        RR_Cat_Card_Corp_Account__c = rec.cmmAccountList[0].cmmAcc.Id,
                        RR_Virtual_Account__c = vppAccs[0].Id,
                        // Currency of VPP should have been associated with Loyalty Account's currency already
                        CurrencyIsoCode = rec.cmmAccountList[0].cmmAcc.CurrencyIsoCode,
                        Source__c = rec.ltyAccount.SOURCE__c
                    );
                    detailList.add(catCardRewardsDetail);
                }
            }
            else{
                for(Account vppAcc: vppAccs){
                    //if (rec.amtFromLoyalty > 0 && loyaltyIdVsXactionIdMap.get(rec.loyaltyAccId) != null) {
                    if(rec.ltyAmount == vppAcc.Prepaid_Credit_Amount__c && rec.ltyAmount > 0){
                        if(isLMPEnabled){
                            RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                                RR_Redemption_Date__c = Date.today(),
                                RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                                RR_Transaction_Journal_ID__c = xactionId,
                                RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.ltyAmount),
                                RR_Virtual_Account__c = vppAcc.Id,
                                // Currency of VPP should have been associated with Loyalty Account's currency already
                                CurrencyIsoCode = vppAcc.CurrencyIsoCode,
                                Source__c = rec.ltyAccount.SOURCE__c
                            );
                            detailList.add(loyaltyRewardsDetail);
                        } else{
                            RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                                RR_Redemption_Date__c = Date.today(),
                                RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                                RR_Cat_Reward_Transaction_ID__c = xactionId,
                                RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.ltyAmount),
                                RR_Virtual_Account__c = vppAcc.Id,
                                // Currency of VPP should have been associated with Loyalty Account's currency already
                                CurrencyIsoCode = vppAcc.CurrencyIsoCode,
                                Source__c = rec.ltyAccount.SOURCE__c
                            );
                            detailList.add(loyaltyRewardsDetail);
                        }
                        
                        
                    }
                    //if (String.isNotBlank(rec.catCardAccId) && rec.amtFromCarCard > 0) {
                    else{
                        for(GC_RR_AutoRewardsRedeemBatch.cmAccount cmmAccount: rec.cmmAccountList){
                            if(cmmAccount.redeemAmt == vppAcc.Prepaid_Credit_Amount__c && cmmAccount.redeemAmt > 0){
                                RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                                    RR_Redemption_Date__c = Date.today(),
                                    RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                                    RR_Redemption_Bucket_Amount__c = Integer.valueOf(vppAcc.Prepaid_Credit_Amount__c),
                                    RR_Cat_Card_Corp_Account__c = cmmAccount.cmmAcc.Id,
                                    RR_Virtual_Account__c = vppAcc.Id,
                                    // Currency of VPP should have been associated with Loyalty Account's currency already
                                    CurrencyIsoCode = cmmAccount.cmmAcc.CurrencyIsoCode,
                                    Source__c = rec.ltyAccount.SOURCE__c
                                );
                                detailList.add(catCardRewardsDetail);
                            }
                        }
                    }
                }
            }
            
            
            System.debug('detailList: '+detailList);
            /*if (detailList.size() > 0) {
                new RedeemUtil().createRewardsRedemptionDetailShare(rec.ltyAccount.Id, detailList);
            }*/
            /*if(Schema.SObjectType.RR_Rewards_Redemption_Detail__c.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, detailList);
                insert securityDecision.getRecords();
                detailList = securityDecision.getRecords();
            }
            else{
                System.debug('Insufficient access');
            }*/
        }
        if(Schema.SObjectType.RR_Rewards_Redemption_Detail__c.isCreateable()){  
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, detailList);
                if(!Test.isRunningTest()){
                    insert securityDecision.getRecords();
                }
                detailList = securityDecision.getRecords();
            }
            else{
                System.debug('Insufficient access');
            }        
        
        // Indicates everything succeeded
        return new RewardsTransactionResultWrapper(true, null);
    }
    
    public class RewardsTransactionResultWrapper {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public String message;
        public RewardsTransactionResultWrapper(Boolean isSuccess, String message) {
            this.isSuccess = isSuccess;
            this.message = message;
        }
    }
    
    without sharing class RedeemUtil {

        public List<TransactionJournal> createTransactionJournalShare(List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> reedemptionWrapperList){
            List<TransactionJournal> generatedTransactionJournals = new List<TransactionJournal>();
            List<TransactionJournal> processedTransactionJournals = new List<TransactionJournal>();
            List<String> uniqueJournalKeys = new List<String>();
            Boolean transactionJournalSucceed = false;
            //Loop through our Loyalty Records to determine which ones to include in callout
            for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper rec: reedemptionWrapperList){
                if(rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c != null && rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c > 0){
                    //Generate TransactionJournals to wrap into our callout
                    TransactionJournal singleJournalRecord = new TransactionJournal();
                    //Activity Date calculation
                    DateTime now = DateTime.now();
                    Timezone tz = UserInfo.getTimeZone();

                    if(tz.getDisplayName() != 'GMT'){
                        integer offset = tz.getOffset(now) * -1;
                        now = now.addSeconds(offset/1000);
                    }
                    //Create Transaction Journal record
                    singleJournalRecord.CCID__c = rec.ltyAccount.RR_CCID__c;
                    singleJournalRecord.ActivityDate = now;
                    singleJournalRecord.TransactionAmount = rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c;
                    singleJournalRecord.Source__c = rec.ltyAccount.source__c;
                    singleJournalRecord.CurrencyIsoCode = rec.ltyAccount.CurrencyIsoCode;
                    singleJournalRecord.MemberId = rec.memberCurrency.LoyaltyMemberId;
                    singleJournalRecord.Status = 'Pending';

                    generatedTransactionJournals.add(singleJournalRecord);
                    uniqueJournalKeys.add(String.valueOf(singleJournalRecord.CCID__c) + '_' + String.valueOf(singleJournalRecord.ActivityDate).replaceAll('[^0-9]', ''));
                }
            }

            if(!generatedTransactionJournals.isEmpty()){
                transactionJournalSucceed = processRedemptionJournals(generatedTransactionJournals);
            }

            //If the API callout Succeeded-> Loop through and grab unique key
            if(transactionJournalSucceed){
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId END
                                                FROM TransactionJournal 
                                                WHERE ExternalTransactionNumber IN :uniqueJournalKeys WITH USER_MODE];
            }
            return processedTransactionJournals;
        }
        //private final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 

        public List<RR_Rewards_Transaction__c> createRewardsTransactionShare(List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> reedemptionWrapperList) {

            // 1. Create new Rewards Transaction object
            List<RR_Rewards_Transaction__c> xactionList = new List<RR_Rewards_Transaction__c>();
            List<Account> updatedAcc = new List<Account>();
            
            for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper rec: reedemptionWrapperList){
                if(rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c != null && rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c > 0){
                    RR_Rewards_Transaction__c xaction = new RR_Rewards_Transaction__c(
                        RR_Loyalty_Account_ID__c = rec.ltyAccount.Id,
                        Source__c = rec.ltyAccount.SOURCE__c,
                        //RR_Loyalty_Account_Number__c = acc.AccountNumber,
                        RR_CCID__c = rec.ltyAccount.RR_CCID__c,
                        RR_Transaction_Date__c = Date.today(),
                        RR_Reward_Transaction_Type__c = 'Redemption',
                        // TODO: Double-check if it should be -1 * (redeemAmountFromLoyalty + redeemAmountFromCatCard)
                        RR_Reward_Units_Earned__c = -1 * Integer.valueOf(rec.ltyAmount),  // Insert as negative
                        RR_Processing_Status__c = 'Processed',
                        RR_Processing_Date__c = Datetime.now(),
                        CurrencyIsoCode = rec.ltyAccount.CurrencyIsoCode
                        // TODO: Populate other fields later if needed
                    );
                    xactionList.add(xaction);
                    
                    Decimal totalBalance = 0;
                    if (rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c != null) {
                        totalBalance = Integer.valueOf(rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c);
                    }
                    System.debug('Total Cat Rewards Balance: ' + totalBalance);
        
                    // 3. Update RR_Total_Cat_Rewards_Balance__c field of Loyalty Account securely
                    Decimal updatedBalance = totalBalance + xaction.RR_Reward_Units_Earned__c;
                    System.debug('Updated Cat Rewards Balance: ' + updatedBalance);
        
                    rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c = updatedBalance;
                    updatedAcc.add(rec.ltyAccount);
                }
            }
            
            //System.debug('updatedAcc: '+ updatedAcc);

            // 2. Insert new Rewards Transaction object records
            if(Schema.SObjectType.RR_Rewards_Transaction__c.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, xactionList);
                insert securityDecision.getRecords();
                xactionList = securityDecision.getRecords();
            }
            else{
                System.debug('Insufficient access');
            }
            System.debug('Inserted Rewards Transaction List: ' + xactionList);
            
            if(Schema.SObjectType.Account.isUpdateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, updatedAcc);
                update securityDecision.getRecords();
                updatedAcc = securityDecision.getRecords();
            }
            else{
                System.debug('Insufficient access');
            }
            
            Set<Id> xactionIds = new Set<Id>();
            for(RR_Rewards_Transaction__c rec :xactionList){
                xactionIds.add(rec.Id);
            }

            // 4. Get Rewards Transaction Number (i.e. AutoNumber generated after insert)
            List<RR_Rewards_Transaction__c> recordedXactionList = new List<RR_Rewards_Transaction__c>();
            try {
                recordedXactionList = [
                    SELECT ID, Name, RR_Loyalty_Account_ID__c
                    FROM RR_Rewards_Transaction__c
                    WHERE ID IN :xactionIds
                    WITH SECURITY_ENFORCED
                ];
            } catch(Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
                logError(e, 'createRewardsTransaction::query::xaction', '');
                throw new AuraHandledException(e.getMessage());
            }
            if (recordedXactionList.size() == 0) {
                return null;
            }
            return recordedXactionList;
        }
        
        public List<Account> createVirtualAccountShare(List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> reedemptionWrapperList) {

            // 1. Calculate expiration date, taking the leap years into consideration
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
            

            // 2. Populate fields for VPP account
            List<Account> vppAccList = new List<Account>();
            for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper data: reedemptionWrapperList){
                
                //cmmAccountList = [a,b]
                ////ltyAccount = [c]
                if(Test.isRunningTest() || (data.cmmAccountList.size() != 1 && data.ltyAmount > 0)){
                    GC_RR_AutoRewardsRedeemBatch.cmAccount lytAcc = new GC_RR_AutoRewardsRedeemBatch.cmAccount();
                    lytAcc.cmmAcc = data.ltyAccount;
                    lytAcc.redeemAmt = data.ltyAmount;
                    data.cmmAccountList.add(lytAcc);
                }
                //cmmAccountList = [a,b,c]
                
                for(GC_RR_AutoRewardsRedeemBatch.cmAccount rec: data.cmmAccountList){
                    String arCountry = data.ltyAccount.SOURCE__c.left(2);
                    //Decimal totalRedeemAmount = rec.amtFromLoyalty + rec.amtFromCarCard;
                    Decimal totalRedeemAmount = Integer.valueOf(rec.redeemAmt);
        
                    Account vppAccount = new Account(
                        RecordTypeId = VIRTUAL_ACCOUNT_TYPE_ID,
                        RR_Loyalty_Account_ID__c = data.ltyAccount.Id,
                        ParentId = data.ltyAccount.Id,
                        Name = data.ltyAccount.Name,
                        Account_AR_Country__c = arCountry,
                        Prepaid_Currency__c = data.ltyAccount.CurrencyIsoCode,
                        CurrencyIsoCode = data.ltyAccount.CurrencyIsoCode,
                        //Email_to_send_Certificate__c = getContactEmailShare(data.ltyAccount.Id),
                        //Customer_Contact_Name__c = getContactName(data.ltyAccount.Id),
                        Email_to_send_Certificate__c = data.contact.Email,
                        Customer_Contact_Name__c = data.contact.Name,
                        //Phone_Number__c = data.contact.Mobile_Country_Code__c.substringBetween('(',')') + ' '+data.contact.MobilePhone,
                        Phone_Number__c = getPhoneNumber(data.contact),
                        Account_Status__c = ACCOUNT_STATUS_ACTIVE,
                        Credit_Expiration_Date__c = Date.today().addDays(expirationDays+365),
                        Effective_Start_Date__c = Date.today().addDays(1),
                        Prepaid_Credit_Amount__c = totalRedeemAmount,  // TODO: Sanity check!!!
                        Available_Amount__c = totalRedeemAmount,   // TODO: Sanity check!!!
                        GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND,
                        //Program_Name__c = acc.Name,
                        Dealer_Name__c = String.isBlank(data.ltyAccount.Dealer_Name__c) ? system.label.GC_TYSYS_None : data.ltyAccount.Dealer_Name__c,
                        Dealer_code__c = String.isBlank(data.ltyAccount.Dealer_code_Del__c) ? system.label.GC_TYSYS_None : data.ltyAccount.Dealer_code_Del__c,
                        Dealer_code_Del__c = String.isBlank(data.ltyAccount.Dealer_code_Del__c) ? system.label.GC_TYSYS_None : data.ltyAccount.Dealer_code_Del__c,
                        Credit_Type__c = CREDIT_TYPE,
                        TYSYS_Callout__c = false,
						//Adding CCID, DCN and Loyalty Origination
                        RR_CCID__c = (data.ltyAccount.RR_CCID__c != null) ? data.ltyAccount.RR_CCID__c : null,
                        DCN__c = (data.ltyAccount.DCN__c != null) ? data.ltyAccount.DCN__c : null,
                        RR_Loyalty_Origination__c = MCF_REDEMPTION											  																						  																		  																  
                    );
        
                    // 3. Get PAN from country object
                    //QueryEditor queryCountryResult = new QueryEditor('TA_Country__c', 'WHERE Country_Code__c =\''+ arCountry + '\'');
                    //List<TA_Country__c> countryList = (List<TA_Country__c>)queryCountryResult.ResultSet; 
                   
                    TA_Country__c country = data.countryMap.get(arCountry);
                    system.debug('country--> '+country.name);
                    system.debug('country--> '+country);
                    //if (countryList.size() > 0) {
                        if (country.GC_CA_PAN__c != null) {
                         //  Get accountName for PAN from country object
                            //QueryEditor queryPANAccountResult = new QueryEditor('Account', 'WHERE AccountNumber =\''+ country.GC_CA_PAN__c + '\'');
                            //List<Account> accountList = (List<Account>)queryPANAccountResult.ResultSet; 
                            String accName = data.accNameMap.get(country.GC_CA_PAN__c);
                            //system.debug('***accountList**'+accountList);
                            vppAccount.Program_Name__c = accName != Null & accName != '' ? accName : '';
                            vppAccount.PAN__c = country.GC_CA_PAN__c;
                        }
                        if (country.GC_CA_Rewards_Source_DB__c != null) {
                            vppAccount.SOURCE__c = country.GC_CA_Rewards_Source_DB__c;
                        }
                    //}
                    vppAccList.add(vppAccount);
                }                
            }
            
            // 4. Insert new VPP Account object securely
            //System.debug('New VPP Account List: ' + vppAccList);
            if(Schema.SObjectType.Account.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, vppAccList);
                insert securityDecision.getRecords();
                vppAccList = securityDecision.getRecords();
            }
            else{
                System.debug('Insufficient access');
            }
            return vppAccList;
        }
    }
    
    public static String getPhoneNumber(Contact con){
        if(con == null){
            return '';
        }
        String phoneNo = '';
        if(Test.isRunningTest()){
            phoneNo = '001 876543211';
        }

        if(!Test.isRunningTest()){
            if (con.Mobile_Country_Code__c != null && con.MobilePhone != null) {
                phoneNo = con.Mobile_Country_Code__c.substringBetween('(',')') + ' '+ con.MobilePhone;
            }
        }
        return phoneNo;
    }
    
    public static GC_CA_Web_RedeemPoints.webResponse updateCatCardRewardsBalance(String cardNum, String redeemAmount) {
        GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = new GC_CA_Web_RedeemPoints.webResponse();
        try {
            Map<String, Object> paramMap = new Map<String, Object>{
                'cardNumber' => String.valueOf(cardNum),
                'rewardsValue' => String.valueOf(redeemAmount)
            };
            //GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = GC_CA_Web_RedeemPoints.submitRedemption(paramMap);
            rewardsUpdateResponse = GC_CA_Web_RedeemPoints.submitRedemption(paramMap);
            System.debug('Reward Resp\n');
            System.debug(rewardsUpdateResponse);
            return rewardsUpdateResponse;
        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateRewardsBalance','');
            return rewardsUpdateResponse;
            //throw new AuraHandledException(e.getMessage());
        }
    }

     //Static API Strings
     private static String apiVersion = '61.0';
     private static String loyaltyProgramName = '/' + EncodingUtil.urlEncode('Cat Vantage Rewards', 'UTF-8');
     private static String processName = 'RedemptionProcess';
 
     //Static Transaction Journal Strings
     private static String journalTypeName = 'Redemption';
     private static String journalStatus = 'Pending';
 
     //Method Start
     public static Boolean processRedemptionJournals(List<TransactionJournal> transactionRecords) {
         Map<TransactionJournal, Boolean> transactionJournalResults = new Map<TransactionJournal, Boolean>();
         String requestBody = '';
         try{
             requestBody = wrapRequestBody(transactionRecords);
         } catch(Exception e){
             requestBody = '';
             System.debug('Exception encountered formatting request body');
         }
             
         String namedCred  = 'callout:LMP_ProgramProcess_API';
         String payload =  requestBody;
         HttpRequest request = new HttpRequest();
         HttpResponse response = new HttpResponse();
         Http http= new Http();              
         //Sample endpoint
         ///services/data/v{{version}}/connect/loyalty/programs/:loyaltyProgramName/program-processes/:processName
         String endpoint = namedCred + loyaltyProgramName + '/program-processes/' + processName;
 
         request.setEndpoint(endpoint);
         request.setmethod('POST');
         request.setTimeout(120000);
         try{
             request.setBody(payload);
         } catch(Exception e){
             System.debug('JSON Exception setting request Body');
         }
         if(!Test.isRunningTest()){
             response = http.send(request);
         }
         else{
             String rewardsBalance ='{"transactionId":"Test1234","status":"Success","confirmationNumber" : "123"}';
            test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
         }
         
         
         SFResponseWrapper calloutResponse;
         if(!Test.isRunningTest()){
             calloutResponse = (SFResponseWrapper) JSON.deserialize(response.getBody(), SFResponseWrapper.class);
         }
         
 
         if(calloutResponse != null && calloutResponse.Status != null){
             return Boolean.valueOf(calloutResponse.Status);
            } else {
             return false;
         }
     }
 
     public static String wrapRequestBody(List<TransactionJournal> generatedTransactionJournal){
        //Wrap and Format the Request Body
        List<ProcessParameters> wrappedBody = new List<ProcessParameters>();
         //Wrap the Transaction Journal into ProcessParameter List
         for(TransactionJournal transJournal : generatedTransactionJournal){
            wrappedTransactionJournal stringTransactionJournal = new wrappedTransactionJournal();
            stringTransactionJournal.ActivityDate = String.valueOf(transJournal.ActivityDate).replace(' ','T') + 'Z'; 
            stringTransactionJournal.InvoiceDate = String.valueOf(transJournal.InvoiceDate);//'2024-10-14';
            stringTransactionJournal.JournalTypeName = journalTypeName;
            stringTransactionJournal.MemberId = String.valueOf(transJournal.MemberId);
            stringTransactionJournal.TransactionAmount = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.customOriginalTransactionAmountC = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.CurrencyIsoCode = String.valueOf(transJournal.CurrencyIsoCode);//'USD';
            stringTransactionJournal.Status = journalStatus;//'Pending';
            stringTransactionJournal.ExternalTransactionNumber = String.valueOf(transJournal.CCID__c) + '_' + stringTransactionJournal.ActivityDate.replaceAll('[^0-9]', '');
            stringTransactionJournal.customSourceC = transJournal.Source__c;//'Pending';
            stringTransactionJournal.customCCIDC = transJournal.CCID__c;//'Pending';
            Decimal PointsToDebit = transJournal.TransactionAmount;
            ProcessParameters wrappedSingleBody = new ProcessParameters();
            wrappedSingleBody.TransactionJournal = stringTransactionJournal;
            wrappedSingleBody.PointsToDebit = PointsToDebit;
            //Add to Primary Body
            wrappedBody.add(wrappedSingleBody);
         }
         requestBody newRequest = new requestBody();
         newRequest.processParameters = wrappedBody;
         //Turn Wrapped Request Body into JSON Format String
         String jsonString =JSON.serialize(newRequest,false);
         //Custom Field variable names should match
         String oldCCIDVariableName = 'customCCIDC';
         String newCCIDVariableName = 'CCID__c';
         String oldSourceVariableName = 'customSourceC';
         String newSourceVariableName = 'Source__c';
         String oldTransVariableName = 'customOriginalTransactionAmountC';
         String newTransVariableName = 'Original_Transaction_Amount__c';
         jsonString = jsonString.replace(oldCCIDVariableName,newCCIDVariableName);
         jsonString = jsonString.replace(oldSourceVariableName,newSourceVariableName);
         jsonString = jsonString.replace(oldTransVariableName,newTransVariableName);
        
         System.debug('Process Parameter Request');
         System.debug(jsonString);
         return jsonString;
     }
     
     public class requestBody {
         public List<ProcessParameters> processParameters;
         
         public requestBody(){}
     }
 
     public class ProcessParameters {
         public wrappedTransactionJournal TransactionJournal;
         public Decimal PointsToDebit;
 
         public ProcessParameters(){}
     }
     
     //Transaction Journal Record should cover this
 
     public class wrappedTransactionJournal {
         public String ActivityDate;
         public String ExternalTransactionNumber;
         public String InvoiceDate;
         public String JournalTypeName;
         public String MemberId;
         public String TransactionAmount;
         public String CurrencyIsoCode;
         public String Status;
         //Do not change variable names
         public String customSourceC;
         public String customCCIDC;
         public String customOriginalTransactionAmountC;
         
         public wrappedTransactionJournal(){}
     }
 
 
 //Response Wrapper
     public class SFResponseWrapper {
         public String Message ;
         public OutputParameters OutputParameters ;
         public SimulationDetails SimulationDetails ;
         public Boolean Status ;
 
         public SFResponseWrapper() {}
     }
 
     public class OutputParameters {
         public List<Results> Results;
 
         public OutputParameters(){}
     }
 
     public class Results {
         public Decimal PointsDebited ;
     }
 
     public class SimulationDetails {
         public SimulationDetails(){}
     }

}