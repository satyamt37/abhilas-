public without sharing class GP_RemoveSharing {
    public void removeAccount(Id removeAcctId, Id searchUserId){
        //GP_UserAccountLookupController mainController = new GP_UserAccountLookupController();
        system.debug('in remove acct: ' + removeAcctId + ' user: ' + searchUserId);
        AccountShare acctShare = [select id from AccountShare where accountId = :removeAcctId and userOrGroupId = :searchUserId];
        delete acctShare;
        
        list<Contract_c__c> acctConts = [select id from Contract_c__c where account__c = :removeAcctId];
        list<Contract_c__share> contShares = [select id from Contract_c__share 
                                            where userOrGroupId = :searchUserId and parentId in :acctConts];
        delete contShares;
        
        //mainController.doSearch();
    }
}