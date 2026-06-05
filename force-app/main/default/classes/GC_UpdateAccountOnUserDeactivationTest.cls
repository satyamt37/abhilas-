@isTest
private class GC_UpdateAccountOnUserDeactivationTest {

@isTest
static void testGetAccountsToUpdate() {
    User activeUser;
    User inactiveUser;

    System.runAs(new User(Id = UserInfo.getUserId())) {
        activeUser = createTestUser('activeuser@test.com', true);
        inactiveUser = createTestUser('inactiveuser@test.com', true); // temporarily active
    }

   
    Account accWithActive = new Account(Name = 'Account With Active User');
    Account accWithInactive = new Account(Name = 'Account With Inactive User Only');
    insert new List<Account>{ accWithActive, accWithInactive };

    
    List<AccountShare> shares = new List<AccountShare>{
        new AccountShare(
            AccountId = accWithActive.Id,
            UserOrGroupId = activeUser.Id,
            AccountAccessLevel = 'Read',
            OpportunityAccessLevel = 'Read',
            RowCause = Schema.AccountShare.RowCause.Manual
        ),
        new AccountShare(
            AccountId = accWithActive.Id,
            UserOrGroupId = inactiveUser.Id,
            AccountAccessLevel = 'Read',
            OpportunityAccessLevel = 'Read',
            RowCause = Schema.AccountShare.RowCause.Manual
        ),
        new AccountShare(
            AccountId = accWithInactive.Id,
            UserOrGroupId = inactiveUser.Id,
            AccountAccessLevel = 'Read',
            OpportunityAccessLevel = 'Read',
            RowCause = Schema.AccountShare.RowCause.Manual
        )
    };
    insert shares;

   
    System.runAs(new User(Id = UserInfo.getUserId())) {
        inactiveUser.IsActive = false;
        update inactiveUser;
    }

    GC_UpdateAccountOnUserDeactivation.RequestWrapper req = new GC_UpdateAccountOnUserDeactivation.RequestWrapper();
    req.accountIds = new List<Id>{ accWithActive.Id, accWithInactive.Id };
    req.inactiveUserId = inactiveUser.Id;

    List<GC_UpdateAccountOnUserDeactivation.RequestWrapper> inputs = new List<GC_UpdateAccountOnUserDeactivation.RequestWrapper>{ req };
    
    Test.startTest();
    List<GC_UpdateAccountOnUserDeactivation.Response> responses = GC_UpdateAccountOnUserDeactivation.getAccountsToUpdate(inputs);
    Test.stopTest();
}
    public static User createTestUser(String email, Boolean isActive) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String username = 'a' + Math.random() + '@example.com';
        User u = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = email,
            Username = username,
            Alias ='Bob',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = p.Id,
            LanguageLocaleKey = 'en_US',
            FederationIdentifier = Username,
            IsActive = isActive
        );
        insert u;
        return u;
    }

}