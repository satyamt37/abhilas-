@IsTest
public class THelper_Case_RootCauseDeptSetter_UT {
    @TestSetup
    static void disableTrigger() {
        insert new Enable_Triggers__c(
            Name = 'CaseTrigger',
            Disable__c = true
        );
    }

    @IsTest
    public static void set_ownerUserExists_setFromDeptOfOwner() {
        Case c = new Case(
            Root_Cause_Owner__c = UserInfo.getUserId()
        );
        insert c;

        THelper_Case_RootCauseDeptSetter.set(new List<Case> { c });

        User u = [
            SELECT Business_Division__c
            FROM User
            WHERE ID = :UserInfo.getUserId()
            LIMIT 1
        ];
        System.assertEquals(u.Business_Division__c, c.Root_Cause_Owner_Department__c);
    }
}