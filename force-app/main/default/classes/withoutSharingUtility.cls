public without Sharing class withoutSharingUtility {
    
    //SP
    public static void shareAccountRecord(Id UserId ,List<Id>AccountIdList){
        List<AccountShare> accShrList  = new List<AccountShare>();
        for(Id AccID : AccountIdList){
            AccountShare accShr  = new AccountShare();
            accShr.AccountId = AccID;
            accShr.UserOrGroupId = UserId;
            accShr.AccountAccessLevel = 'Read';
            accShr.OpportunityAccessLevel = 'Read';
            accShrList.add(accShr);
        }
        Database.insert(accShrList);
    }
    
    
}