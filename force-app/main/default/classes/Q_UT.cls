@IsTest
public class Q_UT {
    @IsTest
    public static void selectFrom_TriggerContext_setsRecordsCorrectly() {
        TriggerContext triggerCtx = new TriggerContext(
            false,
            false,
            false,
            false,
            false,
            false,
            false,
            null,
            new Map<ID, Case> {ID.valueOf('001xa000003DIlo') => new Case()},
            new List<Case>{new Case()},
            null,
            TriggerOperation.BEFORE_INSERT,
            0
        );

        Q.FilterContext filterContext = Q.selectFrom(triggerCtx);
        System.assertEquals(triggerCtx.newList, filterContext.newRecords);
        System.assertEquals(triggerCtx.oldMap, filterContext.oldRecordsById);
    }
}