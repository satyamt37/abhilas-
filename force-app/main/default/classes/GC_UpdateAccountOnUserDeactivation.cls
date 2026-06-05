/*<!--
- @author  CAT FI PERFICIENT
- @date    20 MAY 2025
- @group 
-
- @description
- This class is used in the GC_UpdateOnlineAccountManagement flow to get Accounts. 
  when the account doesn't have any active user.
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 20 MAY 2025     CAT FI PERFICIENT         Initial Creation
*/
public with sharing class GC_UpdateAccountOnUserDeactivation {

    @InvocableMethod(label='Get Accounts To Mark OAM')
    public static List<Response> getAccountsToUpdate(List<RequestWrapper> requests) {
        List<Response> results = new List<Response>();
        Response res = new Response();
        
        try {
            Set<Id> accountIds = new Set<Id>();
            Id triggeringUserId;

            for (RequestWrapper req : requests) {
                if (req.accountIds != null) {
                    accountIds.addAll(req.accountIds);
                }
                triggeringUserId = req.inactiveUserId;
            }

            if (accountIds.isEmpty()) {
                res.accountsToUpdate = new List<Id>();
                results.add(res);
                return results;
            }

            Set<Id> accountsToMarkOAM = new Set<Id>();

            // Get all AccountShares for these accounts
            List<AccountShare> allShares = [SELECT AccountId, UserOrGroupId FROM AccountShare WHERE AccountId IN :accountIds WITH USER_MODE];

            Set<Id> userIds = new Set<Id>();
            for (AccountShare share : allShares) {
                if (share.UserOrGroupId != triggeringUserId) {
                    userIds.add(share.UserOrGroupId);
                }
            }
            String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            Map<Id, User> usersMap = new Map<Id, User>(
                [SELECT Id, IsActive FROM User WHERE Id IN :userIds and ProfileId =:profileId]
            );

            // Track which accounts have at least one OTHER active user
            Set<Id> accountsWithActiveUsers = new Set<Id>();
            for (AccountShare share : allShares) {
                if (share.UserOrGroupId == triggeringUserId) continue;

                User u = usersMap.get(share.UserOrGroupId);
                if (u != null && u.IsActive) {
                    accountsWithActiveUsers.add(share.AccountId);
                }
            }
            for (Id accId : accountIds) {
                if (!accountsWithActiveUsers.contains(accId)) {
                    accountsToMarkOAM.add(accId);
                }
            }

            res.accountsToUpdate = new List<Id>(accountsToMarkOAM);

        } catch (Exception e) {
            System.debug('Error in getAccountsToUpdate: ' + e.getMessage());
            res.accountsToUpdate = new List<Id>(); // fail safe
        }

        results.add(res);
        return results;
    }

    public class RequestWrapper {
        @InvocableVariable
        public List<Id> accountIds;

        @InvocableVariable
        public Id inactiveUserId;
    }

    public class Response {
        @InvocableVariable 
        public List<Id> accountsToUpdate;
    }
}