public with sharing class GC_RR_PointsAdjustmentController {
    @AuraEnabled
    public static integer getMaxAmount(String accSource){
        String accCountry = accSource.left(2);
        String countryCode = accCountry;
        GC_RR_ProcessAccruals_Setting__mdt getProcessAccrualSetting = GC_RR_ProcessAccruals_Setting__mdt.getInstance(countryCode);
        Integer maxYearlyRewardsUnits = Integer.valueOf(getProcessAccrualSetting.Max_Yearly_Rewards_Units__c);

        return maxYearlyRewardsUnits;
    }
    
    @AuraEnabled
    public static void insertTransactionRecord(RR_Rewards_Transaction__c recordTransaction, Account recordAccount) {
        List<RR_Rewards_Transaction__c> recordsTransaction = new List<RR_Rewards_Transaction__c>();
        List<Account> recordsAccount = new List<Account>();
        recordsTransaction.add(recordTransaction);
        recordsAccount.add(recordAccount);
        System.debug(recordTransaction);
        if(FeatureManagement.checkPermission('Add_Manual_Adjustment')){
            if(Schema.SObjectType.RR_Rewards_Transaction__c.isAccessible()){//User will not be given Create Permissions
                try{
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, recordsTransaction);
                    insert securityDecision.getRecords();
                }catch(Exception e){
                    //System.debug(Logginglevel.ERROR, e.getMessage());
                    throw new AuraHandledException(e.getMessage());
                }
            }
            if(Schema.SObjectType.Account.isUpdateable()){
                try{
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, recordsAccount);
                    update securityDecision.getRecords();
                }catch(Exception e){
                    //System.debug(Logginglevel.ERROR, e.getMessage());
                    throw new AuraHandledException(e.getMessage());
                }
            }
        }
    }
}