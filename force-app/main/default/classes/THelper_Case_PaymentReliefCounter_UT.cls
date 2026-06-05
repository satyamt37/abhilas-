@IsTest
public class THelper_Case_PaymentReliefCounter_UT {
    @TestSetup
    static void disableTrigger() {
        /*insert new Enable_Triggers__c(
            Name = 'CaseTrigger',
            Disable__c = true
        );*/
        Profile adminProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Integration User' LIMIT 1];
        
        User usr = new User(LastName = 'Test',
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
        insert usr;
    }

    @IsTest
    public static void subStatusChanging_isChanging_returnsTrue() {
        Case c1 = new Case(Sub_Status__c = 'foo');
        Case c2 = new Case(Sub_Status__c = 'bar');
        
        Boolean result = THelper_Case_PaymentReliefCounter.subStatusChanging.test(c1, c2);
        System.assertEquals(true, result);
    }

    @IsTest
    public static void subStatusChanging_notChanging_returnsFalse() {
        Case c = new Case(Sub_Status__c = 'foo');
        
        Boolean result = THelper_Case_PaymentReliefCounter.subStatusChanging.test(c, c);
        System.assertEquals(false, result);
    }

    @IsTest
    public static void count_twoBookedPRCasesOnAccount_setsCountToTwo() {
        User usr = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(usr){   

            THelper_Case_PaymentReliefCounter.subStatusChanging = QFilters.allowAll();

            Account account = new Account(
                Name = 'florp',
                Count_of_Payment_Relief_Mods__c = 0
            );
            insert account;

            List<Case> cases = new List<Case> {
                buildCase(account.ID),
                buildCase(account.ID)
            };
            insert cases;

            THelper_Case_PaymentReliefCounter.count(cases, null);

            Account updatedAcct = [
                SELECT Count_of_Payment_Relief_Mods__c
                FROM Account
                WHERE ID = :account.ID
                LIMIT 1
            ];
            System.assertEquals(2, updatedAcct.Count_of_Payment_Relief_Mods__c);
        }
    }

    private static Case buildCase(ID accountId) {
        return new Case(
            AccountId = accountId,
            Status = 'Closed',
            Sub_Type__c = 'Payment Relief',
            Sub_Status__c = 'Booked',
            Prolonged_Financial_Difficulty__c = 'No – NOT prolonged financial difficulty'
        );
    }
}