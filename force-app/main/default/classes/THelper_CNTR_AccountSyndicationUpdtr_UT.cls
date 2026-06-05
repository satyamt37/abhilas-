@IsTest
public class THelper_CNTR_AccountSyndicationUpdtr_UT {
    @TestSetup
    public static void setup() {
        Profile adminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User user1 = new User(LastName = 'Test',
                            FirstName='User',
                            Alias = 'TEST',
                            Email = 'test.user@asdf.com',
                            Username = 'test.user@asdf.com',
                            ProfileId = adminProfileId.id,
                            TimeZoneSidKey = 'GMT',
                            LanguageLocaleKey = 'en_US',
                            EmailEncodingKey = 'UTF-8',
                            LocaleSidKey = 'en_US',
                            Country__c='US',
                            FPD_Office__c='NABC',
                            Business_Division__c='Legal'
                            );
        insert user1;
    }
    
    @IsTest
    public static void accountSyndicationFlagUpdated() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount123');
            insert a;
            Contract_c__c c = buildContract(a.ID);
            insert c;
            c.Syndicated_Buy__c = true;
            update c;
        }
    }

    private static Contract_c__c buildContract(ID accountId) {
        return new Contract_c__c(
            Account__c = accountId,
            Syndicated_Buy__c = false
        );
   }
}