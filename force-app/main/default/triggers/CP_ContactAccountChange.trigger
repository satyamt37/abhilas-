trigger CP_ContactAccountChange on Contact (after update, before update, before insert) {//before insert SP
/*    if (trigger.isBefore && trigger.isUpdate){//SP trigger.isUpdate
        for (Contact cont : Trigger.new){
            Contact oldCont = Trigger.oldMap.get(cont.ID);
            if (cont.AccountId != oldcont.AccountId){
                list<user> portalUser = [select id from user where contactid = :cont.Id];
                if (portalUser.size() > 0){
                    list<AccountShare> accountshares = [select AccountId, AccountAccessLevel, OpportunityAccessLevel, UserOrGroupId 
                        from accountshare where userorgroupid = :portalUser[0].id];
                    String updateAccountShare;
                    //ALM 1939 Oct 2017 - resolving compacity issue seen when adding multiple contacts.
                    //list string values were too many and was beginning to store in updateAccountShare as "..."  
                    //re-coded storing of updateAccoutShare technique to remove issue.
                    for(AccountShare ac:accountshares)
                    {
                        updateAccountShare = updateAccountShare  + ac + ',';
                    } 
                    if (String.isNotBlank(updateAccountShare))
                    {
                        updateAccountShare = updateAccountShare.substring(0, (updateAccountShare.length() -1));   
                        cont.Tech_AccountShare_Backup__c = '(AccountShare:'+updateAccountShare +')';
                    }
                }
            }
        }
    }
    if (trigger.isAfter){
        for (Contact cont : Trigger.new){
            Contact oldCont = Trigger.oldMap.get(cont.ID);
            if (cont.AccountId != oldcont.AccountId && cont.Tech_AccountShare_Backup__c != null){
                CP_ContractSharing cpShare = new CP_ContractSharing();
                String sharingList = cont.Tech_AccountShare_Backup__c;
                system.debug('kjhb sharingList :'+ sharingList);
                List<AccountShare> sharesToCreate = cpShare.createAccountShares(sharingList);
                Account acct = new Account();
                acct.id = cont.accountId;
                cpShare.saveAccountSharesAndReportErrors(sharesToCreate, acct);
            }
        }
    }
    //SP 10_27 changes begin ALM 2946
    if (trigger.isBefore && trigger.isInsert){
            for(Contact con: Trigger.new){
                        con.PC_Alert1_LastModified__c = userInfo.getUserId();
                        con.PC_Alert1_ModifiedTime__c = System.now();
                        con.PC_Alert2_LastModified__c = userInfo.getUserId();
                        con.PC_Alert2_ModifiedTime__c = System.now();
                        con.PC_Alert3_LastModified__c = userInfo.getUserId();
                        con.PC_Alert3_ModifiedTime__c = System.now();
                        con.PC_Alert4_LastModified__c = userInfo.getUserId();
                        con.PC_Alert4_ModifiedTime__c = System.now();
                        con.PC_Alert5_LastModified__c = userInfo.getUserId();
                        con.PC_Alert5_ModifiedTime__c = System.now();
                        con.PC_Alert6_LastModified__c = userInfo.getUserId();
                        con.PC_Alert6_ModifiedTime__c = System.now();
                        con.PC_Alert7_LastModified__c = userInfo.getUserId();
                        con.PC_Alert7_ModifiedTime__c = System.now();
                        con.PC_Alert8_LastModified__c = userInfo.getUserId();
                        con.PC_Alert8_ModifiedTime__c = System.now();
                        con.PC_Alert9_LastModified__c = userInfo.getUserId();
                        con.PC_Alert9_ModifiedTime__c = System.now();
                        con.PC_Alert10_LastModified__c = userInfo.getUserId();
                        con.PC_Alert10_ModifiedTime__c = System.now();
                        con.PC_CustUnsub_LastModified__c = userInfo.getUserId();
                        con.PC_CustUnsub_ModifiedTime__c = System.now();
                        con.PC_DealerUnsub_LastModified__c = userInfo.getUserId();
                        con.PC_DealerUnsub_ModifiedTime__c = System.now();
                        con.SMA_Last_Modified_By__c = userInfo.getUserId();
                        con.SMA_Last_Modified_Time__c = System.now();
                
                        
            }
        }*/
   
 

        //SP Changes end
}