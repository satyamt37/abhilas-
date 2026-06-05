public with sharing class GC_RR_AutoRedeemBatchINTController {
    
    public static final String ACCOUNT_STATUS_ACTIVE ='ACTIVE';
    public static final string CREDIT_TYPE = 'Rewards';
    public static final String CERTIFICATE_SEND = 'Certificate Send';
    public static final Integer LEAP_YEARS_DAYS = 366;
    public static final Integer NON_LEAP_YEARS_DAYS = 365;
    public static final string CAT_REWARDS_TYPE = 'Cat Rewards';
    public static final string CAT_CARD_REWARDS_TYPE = 'Cat Card Rewards';

    public static void createRewardsTransaction(List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> redemptionWrapperList) {
        //Create Instance for Secure DML Operations
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        //Variable Declaration
        Map<Id,Id> loyaltyIdVsTransactionIdMap = new Map<Id,Id>();
        List<Account> catCreditAccounts = new List<Account>();//CPC Accounts
        List<Account> ltyAccs = new List<Account>();
        List<String> ltyAccCCIDs = new List<String>();
        List<Id> ltyAccIds = new List<Id>();
        List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
        

        if(!redemptionWrapperList.isEmpty()){
            //Generate Transaction Records on Loyalty Accounts
            List<RR_Rewards_Transaction__c> transactionList = createRewardsTransactions(redemptionWrapperList);

            if(transactionList != null && !transactionList.isEmpty()){
                for(RR_Rewards_Transaction__c rec :transactionList){
                	loyaltyIdVsTransactionIdMap.put(rec.RR_Loyalty_Account_ID__c, rec.Id);
            	}
            }
            

            //Check for Cat Credit Accounts
            for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper wrappedRecord : redemptionWrapperList){
                if(wrappedRecord.ltyAccount != null){
                    ltyAccIds.add(wrappedRecord.ltyAccount.Id);
                    ltyAccs.add(wrappedRecord.ltyAccount);
                    if(wrappedRecord.ltyAccount.RR_CCID__c != null){
                        ltyAccCCIDs.add(wrappedRecord.ltyAccount.RR_CCID__c);
                    }
                }
            }


            //Grab a list of existing Cat Credit Accounts
            catCreditAccounts = [Select ID, RR_Loyalty_Account_ID__c, RR_CCID__c, CurrencyIsoCode, Source__c  From Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'  AND (RR_Loyalty_Account_ID__c IN : ltyAccs OR RR_CCID__c IN :ltyAccCCIDs)WITH USER_MODE];
            /*
                1) IF Cat Credit.RR_Loyalty_Account__c is populated -> Just Redeem
                2) If Cat Credit.RR_Loyalty_Account__c is not populated AND RR_CCID__c match lty -> Update Relationship then redeem
                3) If no Cat Credit -> Create Cat Credit then redeem
            */
            Map <Id, Account> ltyAccountMap = new Map <Id, Account>();
            Map <String, Account> ccidLtyAccMap = new Map <String, Account>();
            Map <Id, Account> catCreditAccsUpd = new Map <Id, Account>();

            for(Account catCredit: catCreditAccounts){
                if(catCredit.RR_Loyalty_Account_ID__c != null){
                    ltyAccountMap.put(catCredit.RR_Loyalty_Account_ID__c, catCredit);
                }
                if(catCredit.RR_CCID__c != null){
                    ccidLtyAccMap.put(catCredit.RR_CCID__c, catCredit);
                }
            }
            //Begin Cat Credit Creation/Update
            List<Account> catCreditAccsIns = new List<Account>();
            List<String> nonUniqueLtyCountry = new List<String>();
            Set<String> uniqueLtyCountry = new Set<String>();
            for(Account ltyAcc : ltyAccs){
                Account catCreditAccount = new Account();
                catCreditAccount = ltyAccountMap.get(ltyAcc.Id); //Grab Cat Credit Account based on previous query associated lty to cpc
                nonUniqueLtyCountry.add(ltyAcc.Source__c.substring(0, 2));

                if(catCreditAccount == null){
                    //If the direct lookup relationship does not exist, check CCID
                    catCreditAccount = ccidLtyAccMap.get(ltyAcc.RR_CCID__c);

                    if(catCreditAccount != null && catCreditAccount.RR_Loyalty_Account_ID__c == null){//If we find a match based on CCID and empty lty acc relationship -> update relationship
                        catCreditAccount.RR_Loyalty_Account_ID__c = ltyAcc.Id;
                        catCreditAccsUpd.put(catCreditAccount.Id, catCreditAccount);
                    } else{
                        Account newCatCreditAcc = new Account();
                        //Create new Cat Credit Account
                        newCatCreditAcc.Name = ltyAcc.Name;
                        newCatCreditAcc.CurrencyIsoCode = ltyAcc.CurrencyIsoCode;
                        newCatCreditAcc.Account_Country__c = ltyAcc.Source__c.substring(0, 2);
                        newCatCreditAcc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
                        newCatCreditAcc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
                        newCatCreditAcc.SOURCE__c = ltyAcc.Source__c.substring(0, 2) + '_CPC';
                        newCatCreditAcc.RR_Loyalty_Account_ID__c = ltyAcc.Id;
                        catCreditAccsIns.add(newCatCreditAcc);
                    }
                }
            }
            uniqueLtyCountry.addAll(nonUniqueLtyCountry);
            //Secure Save Method needed
            if(!catCreditAccsUpd.isEmpty()){
                ssv.doUpdate(catCreditAccsUpd.values());
                //Remap the Cat Credit Accounts to the Loyalty [Reference when generating actual Cat Credit Records]
                for(Account catCreditAcc : catCreditAccsUpd.values()){
                    ltyAccountMap.put(catCreditAcc.RR_Loyalty_Account_ID__c, catCreditAcc);
                }
            }
            
            if(!catCreditAccsIns.isEmpty()){
                ssv.doInsert(catCreditAccsIns);
                //Remap the Cat Credit Accounts to the Loyalty [Reference when generating actual Cat Credit Records]
                for(Account catCreditAcc : catCreditAccsIns){
                    ltyAccountMap.put(catCreditAcc.RR_Loyalty_Account_ID__c, catCreditAcc);
                }
            }
            
            //Begin Redemption
            List<CPC_Prepaid_Credit__c> catCreditRecordsToInsert = new List<CPC_Prepaid_Credit__c>();
            Map<Id,CPC_Prepaid_Credit__c> ltyIdtoCatCredit = new Map<Id,CPC_Prepaid_Credit__c>();
                //Grab Country Data
                Map<String, Id> countryProgramId = getProgramIDByCountrySource(uniqueLtyCountry);
                //Cat Credit Record Process
                for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper data: redemptionWrapperList){
                    //If we have either 0 or multiple Commericial Accounts, store the loyalty account within our Com Acc list as we will iterate through this to generate Cat Credits
                    if(data.cmmAccountList.size() != 1){
                        GC_RR_AutoRewardsRedeemBatch.cmAccount lytAcc = new GC_RR_AutoRewardsRedeemBatch.cmAccount();
                        lytAcc.cmmAcc = data.ltyAccount;
                        lytAcc.redeemAmt = data.ltyAmount;
                        data.cmmAccountList.add(lytAcc);
                    }

                    //Iterate through the "Commercial" Accounts
                    for(GC_RR_AutoRewardsRedeemBatch.cmAccount rec: data.cmmAccountList){
                        //Start by grabbing our Cat Credit Account. IF the lookup is populated -> The record is a com account | ELSE  -> It is a Loyalty Account
                        Account catCreditAccount = ltyAccountMap.get(data.ltyAccount.Id);
                        Decimal totalRedeemAmount = Integer.valueOf(rec.redeemAmt);
                        //Generate Cat Credit Record
                        CPC_Prepaid_Credit__c catCreditRecord = new CPC_Prepaid_Credit__c();

                        catCreditRecord.Account__c = catCreditAccount.Id;
                        catCreditRecord.CurrencyIsoCode = catCreditAccount.CurrencyIsoCode;
                        catCreditRecord.Source__c = catCreditAccount.SOURCE__c;
                        catCreditRecord.CPC_Effective_Start_Date__c = System.today();
                        catCreditRecord.CPC_Expiration_Date__c = System.today().addYears(1);
                        catCreditRecord.CPC_Email_Certificate_Status__c = 'Certificate Send';
                        catCreditRecord.CPC_Status__c = 'Active';
                        catCreditRecord.CPC_Amount_Issued__c = totalRedeemAmount;
                        catCreditRecord.CPC_Prepaid_Program__c = countryProgramId.get(catCreditAccount.SOURCE__c.substring(0, 2));
                        catCreditRecord.CPC_Credit_Type__c = 'Rewards';
                        catCreditRecordsToInsert.add(catCreditRecord);
                        ltyIdtoCatCredit.put(catCreditAccount.RR_Loyalty_Account_ID__c, catCreditRecord);
                    }
                }
                
                if(!catCreditRecordsToInsert.isEmpty()){
                    ssv.doInsert(catCreditRecordsToInsert);
                }
                
                //Redemption Detail Process
                for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper rec :redemptionWrapperList){
                    CPC_Prepaid_Credit__c catCreditRecord = new CPC_Prepaid_Credit__c();
                    Account catCreditsAccountRecord = ltyAccountMap.get(rec.ltyAccount.Id);
                    Id xactionId;
                    if(!loyaltyIdVsTransactionIdMap.isEmpty()){
                        xactionId =loyaltyIdVsTransactionIdMap.get(rec.ltyAccount.Id );
                    }
                    //
                    //Check  Cat Credit Record
                    // Redeeming the Loyalty Account for 0 Commercial Accounts Or 1
                    if(rec.cmmAccountList.size() == 1 && rec.ltyAmount > 0 && !loyaltyIdVsTransactionIdMap.isEmpty()){
                        RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = Date.today(),
                            RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                            RR_Cat_Reward_Transaction_ID__c = xactionId,
                            RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.ltyAmount),
                            RR_Cat_Credit_ID__c = ltyIdtoCatCredit.get(rec.ltyAccount.Id).Id,//Create Map cat Credit -> Loyalty - Grab correct Cat Credit based on Loyalty
                            CurrencyIsoCode = ltyIdtoCatCredit.get(rec.ltyAccount.Id).CurrencyIsoCode,//catCreditRecordsToInsert[0].CurrencyIsoCode,//CONFIRM DM
                            Source__c = rec.ltyAccount.SOURCE__c
                        );
                        detailList.add(loyaltyRewardsDetail);  
                        //Check to make sure we are correctly referencing Cat Card
                        if(rec.cmmAccountList[0].redeemAmt - rec.ltyAmount > 0 && rec.cmmAccountList[0].cmmAcc.Rewards_Balance__c > 0){
                            RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                                RR_Redemption_Date__c = Date.today(),
                                RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                                RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.cmmAccountList[0].cmmAcc.Rewards_Balance__c),
                                RR_Cat_Card_Corp_Account__c = rec.cmmAccountList[0].cmmAcc.Id,
                                RR_Cat_Credit_ID__c = ltyIdtoCatCredit.get(rec.ltyAccount.Id).Id,
                                // Currency of VPP should have been associated with Loyalty Account's currency already
                                CurrencyIsoCode = rec.cmmAccountList[0].cmmAcc.CurrencyIsoCode,
                                Source__c = rec.ltyAccount.SOURCE__c
                            );
                            detailList.add(catCardRewardsDetail);
                        }
                    }
                    else{//cmmAccountList will never be empty. 0 Cat Cards -> cmmAccountList.size() == 1, 1 Cat Card -> cmmAccountList.size() == 1, 2 Cat Cards -> cmmAccountList.size() == 3
                        //Else Statement indicates multiple cat cards -> Need to loop through the generated Cat Credit Records for reference
                        for(CPC_Prepaid_Credit__c loopCatCreditRecord: catCreditRecordsToInsert){
                            //Generate Redemption Detail for LTY Account as the amount matches.
                            if(rec.ltyAmount == catCreditRecord.CPC_Amount_Issued__c && rec.ltyAmount > 0){
                                RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                                    RR_Redemption_Date__c = Date.today(),
                                    RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                                    RR_Cat_Reward_Transaction_ID__c = xactionId,
                                    RR_Redemption_Bucket_Amount__c = Integer.valueOf(rec.ltyAmount),
                                    RR_Cat_Credit_ID__c = loopCatCreditRecord.Id,
                                    CurrencyIsoCode = loopCatCreditRecord.CurrencyIsoCode,
                                    Source__c = rec.ltyAccount.SOURCE__c
                                );
                                detailList.add(loyaltyRewardsDetail);
                            }
                            //Now that LTY Redemption Detail has been generated -> Loop through cmmAccountList to generate 2 more Redemption Details
                            else{
                                for(GC_RR_AutoRewardsRedeemBatch.cmAccount cmmAccount: rec.cmmAccountList){
                                    if(cmmAccount.redeemAmt == loopCatCreditRecord.CPC_Amount_Issued__c && cmmAccount.redeemAmt > 0  && rec.ltyAccount.Id != cmmAccount.cmmAcc.Id){
                                        RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                                            RR_Redemption_Date__c = Date.today(),
                                            RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                                            RR_Redemption_Bucket_Amount__c = Integer.valueOf(loopCatCreditRecord.CPC_Amount_Issued__c),
                                            RR_Cat_Card_Corp_Account__c = cmmAccount.cmmAcc.Id,
                                            RR_Cat_Credit_ID__c = loopCatCreditRecord.Id,
                                            CurrencyIsoCode = cmmAccount.cmmAcc.CurrencyIsoCode,
                                            Source__c = rec.ltyAccount.SOURCE__c
                                        );
                                        detailList.add(catCardRewardsDetail);
                                    }
                                }
                            }
                        }
                    }
                }
            if(!detailList.isEmpty()){
                try{
                	ssv.doInsert(detailList);
                } catch(Exception e){
                    System.debug('[DM] Exception on Redemption Detail Insert');
                }
            }
        }
    }


    //Method generates and inserts a list of  transaction records tied to Loyalty Accounts then updates Loyalty Account Balance
    public static List<RR_Rewards_Transaction__c> createRewardsTransactions(List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> redemptionWrapperList){
        // Variable Declaration
        List<RR_Rewards_Transaction__c> transactionList = new List<RR_Rewards_Transaction__c>();
        List<Account> updatedAcc = new List<Account>();
        Set<Id> transactionIds = new Set<Id>();
        List<RR_Rewards_Transaction__c> recordedtransactionList = new List<RR_Rewards_Transaction__c>();
        
        //Loop through wrapper records
        for(GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper rec: redemptionWrapperList){
            // Transaction Record for Each Loyalty Account
            if(rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c != null && rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c > 0){
                RR_Rewards_Transaction__c xaction = new RR_Rewards_Transaction__c(
                    RR_Loyalty_Account_ID__c = rec.ltyAccount.Id,
                    Source__c = rec.ltyAccount.SOURCE__c,
                    RR_CCID__c = rec.ltyAccount.RR_CCID__c,
                    RR_Transaction_Date__c = Date.today(),
                    RR_Reward_Transaction_Type__c = 'Redemption',
                    RR_Reward_Units_Earned__c = -1 * Integer.valueOf(rec.ltyAmount),  // Insert as negative
                    RR_Processing_Status__c = 'Processed',
                    RR_Processing_Date__c = Datetime.now(),
                    CurrencyIsoCode = rec.ltyAccount.CurrencyIsoCode
                    // TODO: Populate other fields later if needed
                );
                transactionList.add(xaction);
                
                //Reset Loyalty Account Balance after redemption
                Decimal totalBalance = 0;
                if (rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c != null) {
                    totalBalance = Integer.valueOf(rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c);
                }
                Decimal updatedBalance = totalBalance + xaction.RR_Reward_Units_Earned__c;//Should always equate to 0 because we are redeeming full amount.
                rec.ltyAccount.RR_Total_Cat_Rewards_Balance__c = updatedBalance;
                updatedAcc.add(rec.ltyAccount);
            }
        }

        // Perform DML With Security Measures
        try{
            //Check Object Level CRUD - Insert + FLS then attempt DML
            if(Schema.SObjectType.RR_Rewards_Transaction__c.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, transactionList);
                insert securityDecision.getRecords();
                //Reassign to retain record ID after insertion
                transactionList = securityDecision.getRecords();
            }
        } catch(Exception e){
            System.debug('Exception while Inserting Transaction Records');
        }
        try{
            //Check Object Level CRUD - Update + FLS then attempt DML
            if(Schema.SObjectType.Account.isUpdateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, updatedAcc);
                update securityDecision.getRecords();
                updatedAcc = securityDecision.getRecords();
            }
        } catch(Exception e){
            System.debug('Exception while Updating Loyalty Account Records');
        }
        //Assign Transaction Ids to set for SOQL query
        for(RR_Rewards_Transaction__c rec :transactionList){
            transactionIds.add(rec.Id);
        }

        // Query Transaction Number - Auto Generated after insert
        try {
            recordedtransactionList = [
                SELECT ID, Name, RR_Loyalty_Account_ID__c
                FROM RR_Rewards_Transaction__c
                WHERE ID IN :transactionIds
                WITH USER_MODE
            ];
        } catch(Exception e) {
            System.debug('Exception Querying transaction records after insert');
        }
        if (recordedtransactionList.size() == 0) {
            return null;
        }
        return recordedtransactionList;
    }

    //Method to grab Custom Metadata information for Cat Credit Records
    public static Map<String, Id> getProgramIDByCountrySource(Set<String> uniqueLtyCountry){
        Map<String, Id> countryProgramId = new Map<String, Id>();
        try{
            List<GC_RR_Program_By_Country__mdt> program = [SELECT Id, MasterLabel, Country__c, Program_Id__c FROM GC_RR_Program_By_Country__mdt WHERE Country__c IN :uniqueLtyCountry WITH USER_MODE];
            If(!program.isEmpty()){
                for(GC_RR_Program_By_Country__mdt programByCountry : program){
                    countryProgramId.put(programByCountry.Country__c, programByCountry.Program_Id__c);
                }
            }
            return countryProgramId;
        }
        catch(QueryException e){
            System.debug('[DM] Query Exception [getProgramIDByCountrySource]');
        }
        return null;
    }

    //Primary Response Wrapper
    public class RewardsTransactionResultWrapper {
        public Boolean isSuccess;
        public String message;
        public RewardsTransactionResultWrapper(Boolean isSuccess, String message) {
            this.isSuccess = isSuccess;
            this.message = message;
        }
    }
}