/*
Only FPD - Integration Profile will be given access to the class
*/
public with sharing class GC_RR_YTD_Cat_Rewards_Reset_Batch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    String cycleBatch;

    public GC_RR_YTD_Cat_Rewards_Reset_Batch(String cycleBatch){
        /* Parameter from 'GC_RR_Countries_Config__mdt' */
        this.cycleBatch = cycleBatch;
    }


    public Database.QueryLocator start(Database.BatchableContext bc){
        /* Manage 'Rewards Transaction' object fields for query */
        List<String> fieldsToQuery = new List<String>{
            'Id',
            'Name',
            'RecordType.DeveloperName',
            'SOURCE__c',
            'RR_Year_to_Date_Cat_Rewards_Earned__c',
            'RR_Prev_Year_Cat_Rewards_Earned__c',
            'RR_YTD_Reset_Last_Run__c'
        };


        String currentYear = DateTime.Now().format('yyyy', 'America/Chicago');//Getting CST Timezone based year as standard
        System.debug('Running the batch in year: ' + currentYear);
        /* Store Country code from 'GC_RR_ProcessAccruals_Setting__mdt' */
        List<String> getCountry = new List<String>{};

        /* Get Country code from 'GC_RR_ProcessAccruals_Setting__mdt' as per cycle batch */
        List<GC_RR_Countries_Config__mdt> getSource = [SELECT Source_Value__c FROM GC_RR_Countries_Config__mdt WHERE Batch_Run_Cycle__c = :cycleBatch];

        /* Iteration to get country code from metadata */
        String sourceFilter = 'Source__c IN (';
        for(GC_RR_Countries_Config__mdt sourceValue : getSource) {
            getCountry.add('\'' + sourceValue.Source_Value__c + '\'');//'\'US_LTY\''
        }
        String allSources = String.join(getCountry, ',');
        sourceFilter += allSources +')';
        System.debug('Sources filter = ' + sourceFilter);
        String accountquery;
        if (Test.isRunningTest()){
            accountquery = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Account WHERE (RecordType.DeveloperName = \'Loyalty_Account_Type\') AND ' + sourceFilter +  ' AND RR_Loyalty_Account_Status__c <> null AND RR_YTD_Reset_Last_Run__c <> \'' + currentYear + '\' AND RR_YTD_Reset_Last_Run__c <> null ' + ' WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC LIMIT 50';
        }  
        else{   
            accountquery = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Account WHERE (RecordType.DeveloperName = \'Loyalty_Account_Type\') AND ' + sourceFilter +  ' AND RR_Loyalty_Account_Status__c <> null AND RR_YTD_Reset_Last_Run__c <> \'' + currentYear + '\' AND RR_YTD_Reset_Last_Run__c <> null ' + ' WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC LIMIT 10';
        }
        System.debug('QUERY = ' + accountquery);
        return Database.getQueryLocator(accountquery);
    }

    public void execute(Database.BatchableContext bc, List<Account> ltyAccountList){
        System.debug('Loyalty Accounts: ' + ltyAccountList);
        System.debug('Loyalty Account sizes: ' + ltyAccountList.size());
        String currentYear = DateTime.Now().format('yyyy', 'America/Chicago');
        System.debug(currentYear);
        for(Account ltyAccount : ltyAccountList){
            Decimal ytdAmount = ltyAccount.RR_Year_to_Date_Cat_Rewards_Earned__c;
            ltyAccount.RR_Year_to_Date_Cat_Rewards_Earned__c = 0.00;
            ltyAccount.RR_Prev_Year_Cat_Rewards_Earned__c = ytdAmount;
            ltyAccount.RR_YTD_Reset_Last_Run__c = currentYear;
        }

        if(!ltyAccountList.isEmpty() && Schema.SObjectType.Account.isUpdateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, ltyAccountList);
            update securityDecision.getRecords();
            System.debug('Before Security Strip');
            System.debug(ltyAccountList);
            System.debug('After Security Strip');
            System.debug(securityDecision.getRecords());
        }
    }

    public void finish(Database.BatchableContext bc){
        
    }
}