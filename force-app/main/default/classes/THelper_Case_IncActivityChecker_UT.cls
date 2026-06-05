@IsTest
public class THelper_Case_IncActivityChecker_UT {
    private static Q.Filter filter = THelper_Case_IncompleteActivityChecker.closingNonCreditToCash;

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
    public static void filter_closedNonCreditToCash_returnsTrue() {
        User usr = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(usr){   
            Case c = new Case(
                Type = 'Repossession',
                Status = 'Closed',
            	Prolonged_Financial_Difficulty__c = 'No – NOT prolonged financial difficulty'
                // IsClosed is always true when Status is Closed
            );
            insert c;
            
            Case inserted = [
                SELECT Type, Status, IsClosed
                FROM Case
                WHERE ID = :c.ID
                LIMIT 1
            ];
            
            System.assertEquals(true, inserted.IsClosed);

            Boolean result = filter.test(inserted);
            System.assertEquals(true, result);
        }
    }

    @IsTest
    public static void filter_creditToCash_returnsFalse() {
        Case c = new Case(
            Type = 'Credit to Cash',
            Status = 'Open'
            // IsClosed is always false when Status is Open
        );
        insert c;

        Boolean result = filter.test(c);
        System.assertEquals(false, result);
    }

    @IsTest
    public static void filter_isNotClosed_returnsFalse() {
        Case c = new Case(
            Type = 'Credit to Cash',
            Status = 'Open'
        );
        insert c;
        
        Case saved = [
            SELECT Type, Status, IsClosed
            FROM Case
            LIMIT 1
        ];

        // IsClosed is calculated on save; verify its value is what we expect
        System.assertEquals(false, saved.IsClosed);

        Boolean result = filter.test(saved);
        System.assertEquals(false, result);
    }

    @IsTest
    public static void filter_isCancelled_returnsFalse() {
        Case c = new Case(
            Type = 'Repossession',
            Status = 'Cancelled'
            // IsClosed is always false before a case is saved
        );

        Boolean result = filter.test(c);
        System.assertEquals(false, result);
    }

    // No reliable way to test that errors have been added to
    // an object, so we can't fully test this class yet
}