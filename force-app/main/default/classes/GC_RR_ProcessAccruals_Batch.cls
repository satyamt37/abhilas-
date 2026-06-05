/*
* Author: Niraj Baghele (Perficient)
* 02/02/2023
* Description : Batch job to process Accruals on Rewards Transactions
* Only FPD - Integration Profile will be given access to the class
*/

public class GC_RR_ProcessAccruals_Batch implements Database.Batchable<sObject>, Database.Stateful {
    String cycleBatch;
    
    public GC_RR_ProcessAccruals_Batch(String cycleBatch){
        /* Parameter from 'GC_RR_ProcessAccruals_Scheduler' */
        this.cycleBatch = cycleBatch;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        /* Manage 'Rewards Transaction' object fields for query */
        List<String> fieldsToQuery = new List<String>{
            'Id',
                'RR_Invoice_Cure_Date__c',
                'RR_Transaction_Date__c',
                'RR_Reward_Transaction_Type__c',
                'RR_Processing_Status__c',
                'RR_Loyalty_Account_ID__c',
                'RR_Reward_Eligible_Amount__c',
                'RR_Reward_Units_Earned__c',
                'RR_Processing_Failure_Reason__c',
                'SOURCE__c',
                'CurrencyIsoCode',
                'RR_International_Txn_Flag__c'
                };
                    
                    /* Store Country code from 'GC_RR_ProcessAccruals_Setting__mdt' */
                    List<String> getCountry = new List<String>{};

                    /* Get Country code from 'GC_RR_ProcessAccruals_Setting__mdt' as per cycle batch */
                    List<GC_RR_ProcessAccruals_Setting__mdt> getCountryISO = [SELECT Two_Char_ISO_Code__c FROM GC_RR_ProcessAccruals_Setting__mdt WHERE Batch_Run_Cycle__c = :cycleBatch];
        
        /* Iteration to get country code from metadata */
        for(GC_RR_ProcessAccruals_Setting__mdt countryCode : getCountryISO) {
            String countryISO = countryCode.Two_Char_ISO_Code__c;
            getCountry.add('SOURCE__c LIKE \''+countryISO+'%\' ');
            
        }
        String rewardsTransactionData;
        string sourceUS = 'US%';
        string sourceCA = 'CA%';
        if (Test.isRunningTest()){
             rewardsTransactionData = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM RR_Rewards_Transaction__c WHERE (RR_Reward_Transaction_Type__c = \'Accrual\' AND RR_Processing_Status__c = \'Pending\') AND (SOURCE__c LIKE \''+ sourceUS +'\' OR SOURCE__c LIKE \''+ sourceCA +'\' ) ORDER BY RR_Loyalty_Account_ID__c ASC, RR_Transaction_Date__c ASC, RR_Reward_Eligible_Amount__c ASC LIMIT 10';
        }  
        else{   
            rewardsTransactionData = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM RR_Rewards_Transaction__c WHERE (RR_Reward_Transaction_Type__c = \'Accrual\' AND RR_Processing_Status__c = \'Pending\') AND ('+String.join(getCountry, ' OR ')+') ORDER BY RR_Loyalty_Account_ID__c ASC, RR_Transaction_Date__c ASC, RR_Reward_Eligible_Amount__c ASC';
        }
        
        return Database.getQueryLocator(rewardsTransactionData);
    }
    public void execute(Database.BatchableContext bc, List<RR_Rewards_Transaction__c> rewardsTransactionList)
    {
       	/* Contain List, related to Rewads Transaction */
        List<RR_Rewards_Transaction__c> updateRewadsTransaction = new List<RR_Rewards_Transaction__c>();
		List<Account> updateAccount = new List<Account>();

        /* Contain set of List, related to Loyalty Account */
        Set<ID> LoyaltyAccountIDs = new Set<ID>();
            
        /* Iteration to get Account info from Rewards Transaction object */
        for(RR_Rewards_Transaction__c rewardsTransaction : rewardsTransactionList){
            /* Pushing Id into Set */
            LoyaltyAccountIDs.add(rewardsTransaction.RR_Loyalty_Account_ID__c);
        }
        
        /* Stored Account details related to Loyalty Accounts */
        Map<Id,Account> updateLoyaltyAccountBalancesMap = new Map<Id,Account>([SELECT Id, RR_Lifetime_Cat_Rewards_Earned__c, RR_Year_to_Date_Cat_Rewards_Earned__c, RR_Total_Cat_Rewards_Balance__c,RR_Loyalty_Account_Status__c,RR_Last_Cat_Rewards_Accrual_Process_Date__c, CurrencyIsoCode FROM Account WHERE Id IN :LoyaltyAccountIDs FOR UPDATE]);
        
        Account accData = null;
        for(RR_Rewards_Transaction__c rewardsTransactions : rewardsTransactionList){
            try {
                /* Get Account Ids */    
                accData = updateLoyaltyAccountBalancesMap.get(rewardsTransactions.RR_Loyalty_Account_ID__c);
                //11/1 Update DM -> International Flag check
                if(accData.CurrencyIsoCode != rewardsTransactions.CurrencyIsoCode){
                    rewardsTransactions.RR_International_Txn_Flag__c = true;
                }

                /* Get country from Source */
                String accSource = rewardsTransactions.SOURCE__c;
                String accCountry = accSource.left(2);
                String countryCode = accCountry;
                
                /* Get the setting value form GC_RR_ProcessAccruals_Setting__mdt */
                GC_RR_ProcessAccruals_Setting__mdt getProcessAccrualSetting = GC_RR_ProcessAccruals_Setting__mdt.getInstance(countryCode);
                
                /* Get 'Max Yearly RewardsUnits' and 'Accrual Multiplying Factor'value as per country setting */
                Integer maxYearlyRewardsUnits = Integer.valueOf(getProcessAccrualSetting.Max_Yearly_Rewards_Units__c);//15000
                Integer negativemaxYearlyRewardsUnits = Integer.valueOf(getProcessAccrualSetting.Negative_Max_Yearly_Rewards_Units__c);//15000

                Decimal accrualMultiplyingFactor = Decimal.valueOf(getProcessAccrualSetting.Accrual_Multiplying_Factor__c);//0.05
                
                if(accData.RR_Loyalty_Account_Status__c != null){

                    /* Initialize valueRewardUnitsEarned to 0 */
                    // Integer valueRewardUnitsEarned = 0;

                    rewardsTransactions.RR_Reward_Units_Earned__c = 0;

                    if(accData.RR_Year_to_Date_Cat_Rewards_Earned__c == null){
                        accData.RR_Year_to_Date_Cat_Rewards_Earned__c = 0;
                    }

                    if(accData.RR_Loyalty_Account_Status__c == 'Active'){
                    //We only calculate the Rewards unit earned only when the rewards eligible amount is greater than or equal to zero. When a negative transaction comes through we initialize the unit earned to zero and process the negative eligbile amount's rewards unit earned to Zero.
                        if(rewardsTransactions.RR_Reward_Eligible_Amount__c >= 0 && !rewardsTransactions.RR_International_Txn_Flag__c){
                            rewardsTransactions.RR_Reward_Units_Earned__c = Math.Round(rewardsTransactions.RR_Reward_Eligible_Amount__c * accrualMultiplyingFactor);//accrualMultiplyingFactor;
                        }
                      
                     // Adding condition to split the match based on initial reward units earned value if its posiitve or negative--- Positive works as exisitng logic //san
                    
                        if(rewardsTransactions.RR_Reward_Units_Earned__c >= 0 && (accData.RR_Year_to_Date_Cat_Rewards_Earned__c + rewardsTransactions.RR_Reward_Units_Earned__c) > maxYearlyRewardsUnits){
                            rewardsTransactions.RR_Reward_Units_Earned__c = Math.Round(maxYearlyRewardsUnits - accData.RR_Year_to_Date_Cat_Rewards_Earned__c);
                        } 
                        
                        /*else if(rewardsTransactions.RR_Reward_Units_Earned__c < 0){
                            if((accData.RR_Year_to_Date_Cat_Rewards_Earned__c + rewardsTransactions.RR_Reward_Units_Earned__c) < negativemaxYearlyRewardsUnits){
                                rewardsTransactions.RR_Reward_Units_Earned__c = Math.Round(negativemaxYearlyRewardsUnits - accData.RR_Year_to_Date_Cat_Rewards_Earned__c );
                            }
                                //capping -150 on tarnsaction specifically to satisfy capping return example 1 of ryan davis. This is where we deduct the cap at -180 and not -150
                                if(rewardsTransactions.RR_Reward_Units_Earned__c < negativemaxYearlyRewardsUnits){
                                    rewardsTransactions.RR_Reward_Units_Earned__c = Math.Round(negativemaxYearlyRewardsUnits);
                                } 
                        }*/
                        
                        /* Added Updated values in rewardsTransactionList */
                        rewardsTransactions.RR_Processing_Status__c = 'Processed';
                        rewardsTransactions.RR_Processing_Date__c = System.now();
                        
                        updateRewadsTransaction.add(rewardsTransactions);
                        
                        /* Added Updated values in LoyaltyAccountBalancesMap */
                        accData.RR_Lifetime_Cat_Rewards_Earned__c = accData.RR_Lifetime_Cat_Rewards_Earned__c <> null ? Math.Round(accData.RR_Lifetime_Cat_Rewards_Earned__c += rewardsTransactions.RR_Reward_Units_Earned__c) : Math.Round(rewardsTransactions.RR_Reward_Units_Earned__c);
                        accData.RR_Year_to_Date_Cat_Rewards_Earned__c = accData.RR_Year_to_Date_Cat_Rewards_Earned__c <> null ? Math.Round(accData.RR_Year_to_Date_Cat_Rewards_Earned__c += rewardsTransactions.RR_Reward_Units_Earned__c) : Math.Round(rewardsTransactions.RR_Reward_Units_Earned__c);
                        accData.RR_Total_Cat_Rewards_Balance__c = accData.RR_Total_Cat_Rewards_Balance__c <> null ? Math.Round(accData.RR_Total_Cat_Rewards_Balance__c += rewardsTransactions.RR_Reward_Units_Earned__c) : Math.Round(rewardsTransactions.RR_Reward_Units_Earned__c);
                        accData.RR_Last_Cat_Rewards_Accrual_Process_Date__c = System.now();

                     }    

                    if(accData.RR_Loyalty_Account_Status__c == 'Inactive'){
                        rewardsTransactions.RR_Reward_Units_Earned__c = 0;
                        rewardsTransactions.RR_Processing_Status__c = 'Processed';
                        rewardsTransactions.RR_Processing_Date__c = System.now();

                        updateRewadsTransaction.add(rewardsTransactions);
                    }
                
                }else {
                    rewardsTransactions.RR_Processing_Status__c = 'Failed';
                    rewardsTransactions.RR_Processing_Failure_Reason__c = 'Loyalty Account Status is null or blank';
                    rewardsTransactions.RR_Processing_Date__c = System.now();

                    updateRewadsTransaction.add(rewardsTransactions);
                }

            } catch (Exception e) {
                rewardsTransactions.RR_Processing_Status__c = 'Failed';
                rewardsTransactions.RR_Processing_Failure_Reason__c = e.getMessage();
                updateRewadsTransaction.add(rewardsTransactions);
                System.debug('caught exception');
                //System.debug(e);
            }
        }
        
                try {
                    update updateRewadsTransaction;
                    update updateLoyaltyAccountBalancesMap.values();
                } catch (Exception e) {
                    System.debug('caught exception');
                    //System.debug(e);
                }
                
    }
    public void finish(Database.BatchableContext bc)
    {
        /* To send an email */
        // Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        // String[] toAddress = new String[]{'Email ID will be here!'};
        //     //String[] toAddress = new String[]{''};
            
        // mail.setToAddresses(toAddress);
        // mail.setSubject('Batch Job Completed');
        // mail.setPlainTextBody('Hey, The batch job that you started is sucussesfully completed.');
        
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
    }
}