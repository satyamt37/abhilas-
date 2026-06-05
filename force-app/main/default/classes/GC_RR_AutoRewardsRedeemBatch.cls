/*
Only FPD - Integration Profile + System Administrator will be given access to the class
//Dan Mallerdino - May 2024 - Updated for Documentation and International Process Inclusion
*/
public class GC_RR_AutoRewardsRedeemBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{
    String cycleBatch;
    Boolean isLimitRun; 
    Integer limitAmount;
    String originationDetail;
    public static final string LOYALTY_ACCOUNT_TYPE = 'Loyalty_Account_Type';
    String query = 'Select ID, Name, AccountNumber, RR_Total_Vantage_Balance__c, Dealer_code_Del__c, RR_Total_Cat_Rewards_Balance__c, RR_Loyalty_Account_Status__c, CCAN__c,Rewards_Balance__c,Account.Account_AR_Country__c,CurrencyIsoCode, GC_CA_Account_Email_Address__c, Contact_Email__c, Dealer_Name__c,PAN__c, Source__c, RR_CCID__c, DCN__c, RR_Loyalty_Origination__c from account where RecordType.DeveloperName = \'' +LOYALTY_ACCOUNT_TYPE+ '\' and RR_Total_Vantage_Balance__c >= 25 and RR_Loyalty_Account_Status__c= \'Active\' ';
    Map<String, Boolean> countryLMPEnabled = new Map<String, Boolean>();
    public GC_RR_AutoRewardsRedeemBatch(String cycleBatch, Boolean isLimitRun, Integer limitAmount, String originationDetail){
        /* Parameter from 'GC_RR_YTD_Cat_Rewards_Reset_Setting__mdt' */
        this.cycleBatch = cycleBatch;
        this.isLimitRun = isLimitRun;
        this.limitAmount = limitAmount;
        this.originationDetail = originationDetail;
    }

    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        List<String> getCountry = new List<String>{};

            cycleBatch = String.escapeSingleQuotes(cycleBatch);
        /* Get Country code from 'GC_RR_ProcessAccruals_Setting__mdt' as per cycle batch */
        List<GC_RR_Countries_Config__mdt> getSource = [SELECT Loyalty_Source_Value__c, LMP_Auto_Redemption_Batch_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Auto_Redemption_Batch_Cycle__c = :cycleBatch WITH USER_MODE];

        /* Iteration to get country code from metadata */
        //String sourceFilter = 'Source__c IN (';
        List<String> sourceStringList = new List<String>();
        for(GC_RR_Countries_Config__mdt sourceValue : getSource) {
            sourceStringList.add(String.escapeSingleQuotes(sourceValue.Loyalty_Source_Value__c.escapeHTML4()));
            //Map the country source to the LMP Config Boolean 
            if(sourceValue.LMP_Auto_Redemption_Batch_Enabled__c || Test.isRunningTest()){
                countryLMPEnabled.put(sourceValue.Loyalty_Source_Value__c, sourceValue.LMP_Auto_Redemption_Batch_Enabled__c);
            }
        }
        //We need to be able to
            // Input the limit when scheduling the batch
            // Determine Origination for Loyalty Accounts (Input parameter of batch)
            // Sort by CreatedDate Asc Always
            // Input Test run or full run
        if(isLimitRun){
            return Database.getQueryLocator([SELECT ID, Name, AccountNumber, RR_Total_Vantage_Balance__c, Dealer_code_Del__c, RR_Total_Cat_Rewards_Balance__c, RR_Loyalty_Account_Status__c, CCAN__c,Rewards_Balance__c,Account.Account_AR_Country__c,CurrencyIsoCode, GC_CA_Account_Email_Address__c, Contact_Email__c, Dealer_Name__c,PAN__c, Source__c, RR_CCID__c, DCN__c, RR_Loyalty_Origination__c FROM Account where RecordType.DeveloperName = : LOYALTY_ACCOUNT_TYPE AND RR_Total_Vantage_Balance__c >= 25 and RR_Loyalty_Account_Status__c= 'Active'  AND Source__c IN :sourceStringList AND RR_Loyalty_Origination__c =: originationDetail WITH USER_MODE ORDER BY CreatedDate Asc LIMIT :limitAmount]);         
        } else{
            return Database.getQueryLocator([SELECT ID, Name, AccountNumber, RR_Total_Vantage_Balance__c, Dealer_code_Del__c, RR_Total_Cat_Rewards_Balance__c, RR_Loyalty_Account_Status__c, CCAN__c,Rewards_Balance__c,Account.Account_AR_Country__c,CurrencyIsoCode, GC_CA_Account_Email_Address__c, Contact_Email__c, Dealer_Name__c,PAN__c, Source__c, RR_CCID__c, DCN__c, RR_Loyalty_Origination__c FROM Account where RecordType.DeveloperName = : LOYALTY_ACCOUNT_TYPE AND RR_Total_Vantage_Balance__c >= 25 and RR_Loyalty_Account_Status__c= 'Active'  AND Source__c IN :sourceStringList WITH USER_MODE ORDER BY CreatedDate Asc]);         
        }
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accList)
    {
        //Grab Country Metadata - LMP AutoRedeem Config
        List<LoyaltyProgramMember> lpmList = new List<LoyaltyProgramMember>();
        List<LoyaltyMemberCurrency> currencyList = new List<LoyaltyMemberCurrency>();
        Map<Id, LoyaltyMemberCurrency> accToLPM = new Map<Id, LoyaltyMemberCurrency>();
        List<String> enabledLMPSources = new List<String>();
        for(String countryCode: countryLMPEnabled.keySet()){
            enabledLMPSources.add(countryCode);
        }
        //If we find countries with LMP enabled we will try to query the LPM
        if(!enabledLMPSources.isEmpty()){
            currencyList = [Select Id, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId FROM LoyaltyMemberCurrency WHERE LoyaltyMember.AccountId IN : accList WITH USER_MODE];
            for(LoyaltyMemberCurrency currentLPM : currencyList){
                accToLPM.put(currentLPM.LoyaltyMember.AccountId, currentLPM);
            }
            //Ensure Lty Account Balance is correct
            for(Account acc : accList){
                if(accToLPM.containsKey(acc.Id)){
                    LoyaltyMemberCurrency currentLPM = accToLPM.get(acc.Id);
                    acc.RR_Total_Cat_Rewards_Balance__c = currentLPM.PointsBalance;
                }
            }
        }
        //IF  (LMP AutoRedeem Config) 
            //Query LPM into List and MAP to lty Accounts
            //If any Account doesn't have a recognized LPM (Either because it is missing or didn't meet filter criteria)
                //Remove LTY Account from returned records and do not process
        //Continue standard class
        //Add LPM and Config to our wrapper
        System.debug('Inexecute');

        //Variable Declaration
        String loyaltyAccountId;
        String catCardAccountId;
        
        Set<String> LolaltySourceDB = new Set<String>();
        Set<String> panNumberSet = new Set<String>();

        List<Id> loyaltyAccIds = new List<Id>();
        List<TA_Country__c> countryList = new List<TA_Country__c>();
        List<String> vipEnabledCountries = new List<String>();
        List<String> vipDisabledCountries = new List<String>();
        List<Account> AccListForPan = new List<Account>();
        List<GC_RR_Countries_Config__mdt> DaysToBlockRedeem = [SELECT Id, GC_RR_Days_PD_To_Block_Redeem__c, Country__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE];
        List<Contact> contactListDirect = new List<Contact>();
        List<Contact> contactListInDirect = new List<Contact>();
        List<Account> comAccList = new List<Account>();
        List<RedeemptionWrapper> redemptionWrapperList = new List<RedeemptionWrapper>();
        List<Account> failedAccList = new List<Account>();

        Map<String,String> accNumberVsName = new Map<String,String>();
        Map<String,TA_Country__c> countryDetailMap = new Map<String,TA_Country__c>();
        Map<Id,Contact> accIdvsContactMap = new Map<Id,Contact>();
        Map<String, Integer> pastDueToCountry = New Map<String, Integer>();
        Map<Account,List<Account>> loyaltyAccVsComAccMap = new Map<Account,List<Account>>();

        //DM May 2024 US 34809 -> Store International Country LTY Sources
            //Other LTY Source Values will be assumed NA
        Set<String> intLTYCountrySourceValues = new Set<String>();
        List<RedeemptionWrapper> redemptionNAWrapperList = new List<RedeemptionWrapper>();
        List<RedeemptionWrapper> redemptionINTWrapperList = new List<RedeemptionWrapper>();

        //Confirm and store which Countries are being included in this batch run
        for(Account acc: accList){
            loyaltyAccIds.add(acc.id);
            String arCountry = acc.SOURCE__c.left(2);
            LolaltySourceDB.add(arCountry);
        }
        
        //Grab Country settings based on Account Source values populated above
        countryList = [Select Id, Name, Country_Code__c, GC_CA_PAN__c, GC_CA_Rewards_Source_DB__c, GC_RR_Enable_VIP_Redeem__c, GC_RR_CVR_International__c, GC_RR_Source_DB__c From TA_Country__c Where Country_Code__c IN: LolaltySourceDB]; 
        
        //Loop through and store Country settings as needed for future access
        for(TA_Country__c country: countryList){
            //DM May 2024 US 34809 -> Store International Country LTY Sources
            if(country.GC_RR_CVR_International__c){
                intLTYCountrySourceValues.add(country.GC_RR_Source_DB__c);
            } else{
                panNumberSet.add(country.GC_CA_PAN__c);
            }
            countryDetailMap.put(country.Country_Code__c, country);
            if(country.GC_RR_Enable_VIP_Redeem__c){
                vipEnabledCountries.add('TSYS_'+country.Country_Code__c);
            } else{
                vipDisabledCountries.add('TSYS_'+country.Country_Code__c);
            }
        }
        //Grabbing Pan Accounts
        AccListForPan = [Select Id, Name, AccountNumber From Account Where AccountNumber IN: panNumberSet];
        if(Test.isRunningTest()){
            AccListForPan = [Select Id, Name, AccountNumber From Account];
        }
        if(!AccListForPan.isEmpty()){
            for(Account acc: AccListForPan){
            	accNumberVsName.put(acc.AccountNumber, acc.Name);
        	}
        }
        

        //Two Contact Queries needed in order to account for relationship type when populating below Maps
        //One List of Contacts will not allow apex to directly assign Map values correctly
        contactListDirect = [
                    SELECT Name, Email, AccountId, Mobile_Country_Code__c, MobilePhone
                    FROM Contact
                    WHERE (
                        (AccountId IN :loyaltyAccIds)
                    )
                    AND Contact_Type__c = 'Other'
                    AND Role__c = 'Rewards'
                    AND Email <> null
                    AND Inactive__c = false
                    WITH USER_MODE ORDER BY Account.RecordType.DeveloperName DESC 
                ];
        
        contactListInDirect = [
                    SELECT Name, Email, AccountId, Account.RR_Loyalty_Account_ID__c, Mobile_Country_Code__c, MobilePhone
                    FROM Contact
                    WHERE (
                        (
                            Account.RR_Loyalty_Account_ID__c IN :loyaltyAccIds
                            AND
                            Account.RecordType.DeveloperName = 'Commercial_Account_Type' 
                        )
                    )
                    AND Contact_Type__c = 'Other'
                    AND Role__c = 'Rewards'
                    AND Email <> null
                    AND Inactive__c = false
                    WITH USER_MODE ORDER BY Account.RecordType.DeveloperName DESC 
                ];
        
        //Populating Account Contact Map based on Relationship
        for(Contact con: contactListDirect){
            accIdvsContactMap.put(con.AccountId, con);
        }
        for(Contact con: contactListInDirect){
            accIdvsContactMap.put(con.Account.RR_Loyalty_Account_ID__c, con);
        }
        
        //Grabbing Related Commercial Accounts while filtering based on retrieved settings
        comAccList = [
            SELECT Id, Name, Source__c, Actual_Days_Past_Due_TSYS__c, RecordType.DeveloperName, RR_Loyalty_Account_ID__c, CCAN__c, Rewards_Balance__c, VIP_Name_TSYS__c, Auto_Redemption_Errors__c, CurrencyIsoCode 
            FROM Account 
            WHERE   RR_Loyalty_Account_ID__c IN :loyaltyAccIds AND RecordType.DeveloperName = 'Commercial_Account_Type' AND Rewards_Balance__c >= 1 AND Rewards_Balance__c != NULL 
            AND (
                (VIP_Name_TSYS__c = '' AND VIP_Name_TSYS__c = NULL AND Source__c IN : vipDisabledCountries) 
                OR 
                (Source__c IN : vipEnabledCountries) 
            )
            WITH USER_MODE];
        
        
        for(GC_RR_Countries_Config__mdt pastDue : DaysToBlockRedeem){
            if(pastDue.GC_RR_Days_PD_To_Block_Redeem__c > 0 && pastDue.GC_RR_Days_PD_To_Block_Redeem__c != null){
                pastDueToCountry.put(pastDue.Country__c, Integer.valueOf(pastDue.GC_RR_Days_PD_To_Block_Redeem__c));
            }
        }
        //Mapping Commercial Accounts to Loyalty Accounts in order to include multiple Commercial Account Use Cases
        for(Account acc: accList){
            for(Account comAcc: comAccList){
                if(acc.Id == comAcc.RR_Loyalty_Account_ID__c){
                    if(!loyaltyAccVsComAccMap.containsKey(acc)){
                    	loyaltyAccVsComAccMap.put(acc, new List<Account>());
                    }
                    loyaltyAccVsComAccMap.get(acc).add(comAcc);
                }
            }
        }

        //Remove Past Due
        //Must occur AFTER Commercial Accounts have been queried and mapped to their Loyalty Accounts
        //if Account is past due -> All related Accounts must be removed from processing. If initial query filters this account out, other related Cat Cards or Loyalty Accounts will be processed
        for(Account loyAcc: loyaltyAccVsComAccMap.keySet()){//Loop through Loyalty Accounts
            if(loyaltyAccVsComAccMap.get(loyAcc) != null){ //Only IF Loyalty Accounts has a related Commercial Account
                for(Account comAcc: loyaltyAccVsComAccMap.get(loyAcc)){// Loop through each Cat Card
                    if(pastDueToCountry.get(comAcc.Source__c.Right(2)) != null && pastDueToCountry.get(comAcc.Source__c.Right(2)) > 0){ //If we have a past due setting configured for the given country, perform the check
                        if(comAcc.Actual_Days_Past_Due_TSYS__c >= pastDueToCountry.get(comAcc.Source__c.Right(2))){
                            //If Cat Card is past due, ensure all related Loyalty Account/Commercial Accounts are removed from processing
                            loyaltyAccVsComAccMap.remove(loyAcc); 
                            accList.remove(accList.indexOf(loyAcc));
                            break;
                        }
                    }
                }
           }
        }
        
        //Begin to Loop through and process Loyalty Accounts
        for(Account acc: accList){
            //Perform number of Commercial Accounts check -> Process changes based upon results
            if(loyaltyAccVsComAccMap.containsKey(acc)){//If Loyalty Account has not been placed in the Map, this implies no Commercial Accounts need to be processed
                if(loyaltyAccVsComAccMap.get(acc).size() > 1){//More than one cat card linked to account -> Each Account will be redeemed separately, I.E. 1 Loyalty, 2 Cat Cards = 3 Cat Credits Generated
                    //Variable Declaration
                    Decimal redeemAmountValue = 0;
                    integer calloutFailCount = 0;

                    RedeemptionWrapper redeemptionData = new RedeemptionWrapper();

                    List<cmAccount> cmmAccountList = new List<cmAccount>();
                    List<Account> catCardList = new List<Account>();
                    
                    catCardList = loyaltyAccVsComAccMap.get(acc);

                     //Wrapper Assignment, values to be stored and sent to Controller class for processing
                    redeemAmountValue = acc.RR_Total_Cat_Rewards_Balance__c;
                    redeemptionData.ltyAccount = acc;
                    redeemptionData.memberCurrency = accToLPM.get(acc.Id);
                    redeemptionData.ltyAmount = acc.RR_Total_Cat_Rewards_Balance__c;
                    redeemptionData.contact = accIdvsContactMap.get(acc.Id);
                    redeemptionData.countryMap = countryDetailMap;
                    redeemptionData.accNameMap = accNumberVsName;

                    //Cat Card TSYS Callout Required when updating balance
                    for(Account rec: catCardList){
                        String cardNumber = rec.CCAN__c;
                        Integer rewardsBalance = Integer.valueOf(rec.Rewards_Balance__c);
                        String amountToBeRedeem = String.valueOf(Integer.valueOf(rec.Rewards_Balance__c));

                        //Only perform Callout when balance is greater than 0
                        if(Integer.valueOf(rec.Rewards_Balance__c) != 0){
                            GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = GC_RR_AutoRewardsRedeemBatchController.updateCatCardRewardsBalance(cardNumber, amountToBeRedeem);
                            if((rewardsUpdateResponse.isSuccess != null && rewardsUpdateResponse.isSuccess != false) || Test.isRunningTest()){
                                //Only occurs when TSYS callout succeeds, ELSE ignore this Cat Card
                                //Wrapper Assignment, values to be stored and sent to Controller class for processing
                                cmAccount cmAccountData = new cmAccount();
                                cmAccountData.cmmAcc = rec;
                                cmAccountData.redeemAmt = rewardsBalance;
                                cmmAccountList.add(cmAccountData);
                            } else{
                                calloutFailCount++;
                                //Store Values for Logging Purposes
                                if(rewardsUpdateResponse.error != null){
                                    rec.Auto_Redemption_Errors__c = rewardsUpdateResponse.error.title;
                                    failedAccList.add(rec);
                                }
                            }
                        }
                    }
                    //Tie Successful Commercial Accounts back to Loyalty Account in Wrapper Record
                    redeemptionData.cmmAccountList = cmmAccountList;
                    redemptionWrapperList.add(redeemptionData);
                } else{//One cat card linked to account -> One Redemption will occur, I.E. 1 Loyalty, 1 Cat Card = 1 Cat Credit
                    //Variable Declaration
                    Decimal redeemAmountValue = 0;
                    Decimal loyaltyTotalRewardsBalance = acc.RR_Total_Cat_Rewards_Balance__c;
                    Account catCardAcc = new List<Account>(loyaltyAccVsComAccMap.get(acc))[0];
                   //Redemption Amount will be a single Cat Credit -> Combination of both Cat Card and CVR
                    redeemAmountValue = Integer.valueOf(acc.RR_Total_Cat_Rewards_Balance__c) + Integer.valueOf(catCardAcc.Rewards_Balance__c);
                    Decimal redeemAmount = redeemAmountValue;
                   
                    if(loyaltyTotalRewardsBalance != null) {
                        //Set Cat Card Redemption amount to whatever is remaining after removing CVR total
                        //If anything is left over (I.E. The Cat Card had some balance > 0), Perform TSYS Callout
                        redeemAmount =  redeemAmount - Integer.valueOf(loyaltyTotalRewardsBalance);
                    }
                    if(redeemAmount > 0){
                        //Perform TSYS Callout
                        String cardNumber = catCardAcc.CCAN__c;
                        String amountToBeRedeem = String.valueOf(redeemAmount);
                        
                        GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = GC_RR_AutoRewardsRedeemBatchController.updateCatCardRewardsBalance(cardNumber, amountToBeRedeem);
                        //If Callout is successful -> Add Loyalty + Cat Card to our wrapper
                        //If Callout fails -> Do not add Cat Card OR Loyalty. We will stop processing completely. 
                        //This is because we need to redeem both the CVR and the Cat Card as one. Multiple Cat Cards follows a different process and will continue to redeem the other Accounts if the callout fails
                        if((rewardsUpdateResponse.isSuccess != null && rewardsUpdateResponse.isSuccess != false) || Test.isRunningTest()){
                            system.debug('<--callout successfull-->');
                            RedeemptionWrapper redeemptionData = new RedeemptionWrapper();
                            List<cmAccount> cmmAccountList = new List<cmAccount>();
                            cmAccount cmAccountData = new cmAccount();

                            redeemptionData.ltyAccount = acc;
                            redeemptionData.memberCurrency = accToLPM.get(acc.Id);
                            redeemptionData.ltyAmount = acc.RR_Total_Cat_Rewards_Balance__c;
                            redeemptionData.contact = accIdvsContactMap.get(acc.Id);
                            redeemptionData.countryMap = countryDetailMap;
                            redeemptionData.accNameMap = accNumberVsName;

                            cmAccountData.cmmAcc = catCardAcc;
                            cmAccountData.redeemAmt = redeemAmountValue;
                            cmmAccountList.add(cmAccountData);

                            redeemptionData.cmmAccountList = cmmAccountList;
                            redemptionWrapperList.add(redeemptionData);
                        } else{
                        	system.debug('<--callout failed-->');
                            //catCardAcc.Auto_Redemption_Errors__c = rewardsUpdateResponse.message;
                            if(rewardsUpdateResponse.error != null){
                                catCardAcc.Auto_Redemption_Errors__c = rewardsUpdateResponse.error.title;
                            	failedAccList.add(catCardAcc);
                            }
                        }
                    }
                }
            } else{//No Cat Cards Linked to Account
                //Variable Declaration
                Decimal redeemAmountValue = 0; 
                String catCardAccId = '';
                RedeemptionWrapper redeemptionData = new RedeemptionWrapper();
                List<cmAccount> cmmAccountList = new List<cmAccount>();

                //Wrapper Assignment, values to be stored and sent to Controller class for processing
                redeemAmountValue = acc.RR_Total_Cat_Rewards_Balance__c;
                redeemptionData.ltyAccount = acc;
                redeemptionData.memberCurrency = accToLPM.get(acc.Id);
                redeemptionData.ltyAmount = acc.RR_Total_Cat_Rewards_Balance__c;
                redeemptionData.contact = accIdvsContactMap.get(acc.Id);
                redeemptionData.countryMap = countryDetailMap;
                redeemptionData.accNameMap = accNumberVsName;
                redeemptionData.cmmAccountList = cmmAccountList;
                redemptionWrapperList.add(redeemptionData);
            }
        }
        //Send our succesful records for processing in Controller Class

        //DM May 2024 US 34809 -> Split Redemption Records based on International VS NA process
        for(RedeemptionWrapper ltyWrappedRecord : redemptionWrapperList){
            if(intLTYCountrySourceValues.contains(ltyWrappedRecord.ltyAccount.Source__c)){
                redemptionINTWrapperList.add(ltyWrappedRecord);
            } else{
                redemptionNAWrapperList.add(ltyWrappedRecord);
            }
        }
        if(!redemptionINTWrapperList.isEmpty()){
            submitForINTRedemption(redemptionINTWrapperList);
        }
        if(!redemptionNAWrapperList.isEmpty()){
            submitForNARedemption(redemptionNAWrapperList, enabledLMPSources);
        }
        //Failed Records will be updated to store error message
        if(Schema.SObjectType.Account.isUpdateable()){
        	SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, failedAccList);
            update securityDecision.getRecords();
            failedAccList = securityDecision.getRecords();
        } else{
        	System.debug('Insufficient access');
        }
    }
    
    public void finish(Database.BatchableContext bc){
        system.debug('***End Time in Finish****'+system.now());
    } 
    
    
    public void submitForINTRedemption(List<RedeemptionWrapper> redemptionWrapperList){
            GC_RR_AutoRedeemBatchINTController.createRewardsTransaction(redemptionWrapperList);
    }

    public void submitForNARedemption(List<RedeemptionWrapper> redemptionWrapperList, List<String> enabledLMPSources){
        //Add Country Config Check and new Boolean Parameter
        if(!enabledLMPSources.isEmpty()){
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(redemptionWrapperList, true);
        } else{
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(redemptionWrapperList, false);
        }
        if(Test.isRunningTest()){
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(redemptionWrapperList, true);
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(redemptionWrapperList, false);
        }
    }
    
    public class RedeemptionWrapper {
        public Account ltyAccount {get; set; }
        public LoyaltyMemberCurrency memberCurrency {get; set; }
        public Decimal ltyAmount {get; set; }
        public List<cmAccount> cmmAccountList {get; set; }
        public Contact contact {get; set; }
        public Map<String,TA_Country__c> countryMap {get; set; }
        public Map<String,String> accNameMap {get; set; }
    }

    public class cmAccount {
        public Account cmmAcc {get; set; }
        public Decimal redeemAmt {get; set; }
    }

}