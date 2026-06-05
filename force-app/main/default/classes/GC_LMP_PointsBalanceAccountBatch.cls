//Schedule Batch
//System.schedule('LMP Points Balance Sync', '0 0 0 0 * ? *', new GC_LMP_PointsBalanceAccountBatch(60,0,150));
public with sharing class GC_LMP_PointsBalanceAccountBatch implements Database.Batchable<SObject>, Schedulable {
    Integer lastModifiedValue;
    Integer queryLimit;
    Integer batchSize = 100;
    public GC_LMP_PointsBalanceAccountBatch(Integer lastModifiedValue, Integer QueryLimit, Integer batchSize) {
        this.lastModifiedValue = lastModifiedValue;
        this.queryLimit = queryLimit;
        this.batchSize = batchSize;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String lastModifiedFilter = ' LastModifiedDate >= LAST_N_DAYS: ' + String.valueOf(lastModifiedValue);
        String queryEnd = ' WITH USER_MODE ';
        if(queryLimit!= null && queryLimit!= 0){
            queryEnd += ' LIMIT ' + String.valueOf(queryLimit);
        }
        queryEnd += ' Order By LastModifiedDate Desc';
        return Database.getQueryLocator('SELECT ID,PointsBalance,LoyaltyMember.AccountId FROM LoyaltyMemberCurrency WHERE ' + lastModifiedFilter + queryEnd );
    }
    
    public void execute(Database.BatchableContext BC, List<LoyaltyMemberCurrency> currencyList) {
        //Populate Updated Loyalty Accounts
        List<Account> loyaltyAccounts = new List<Account>();
        for(LoyaltyMemberCurrency currencyRecord : currencyList){
            Account loyaltyAccountToUpdate = new Account();
            loyaltyAccountToUpdate.Id = currencyRecord.LoyaltyMember.AccountId;
            loyaltyAccountToUpdate.RR_Total_Cat_Rewards_Balance__c = currencyRecord.PointsBalance;
            loyaltyAccounts.add(loyaltyAccountToUpdate);
        }
        
        //Update the Loyalty Accounts
        if(!loyaltyAccounts.isEmpty()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, loyaltyAccounts);
            update securityDecision.getRecords();
        }
        
    }
    
    public void finish(Database.BatchableContext BC) {
        // Any post-processing logic
    }
    
    public void execute(SchedulableContext SC) {
		GC_LMP_PointsBalanceAccountBatch btch = new GC_LMP_PointsBalanceAccountBatch(lastModifiedValue, queryLimit, batchSize);
		database.executeBatch(btch,batchSize);
    }
}