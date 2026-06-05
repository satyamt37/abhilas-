@IsTest
public class QFilters_FieldValueEquals_UT {
    private static String expectedIdValue = '001xa000003DIlo';
    private static ID expectedId = ID.valueOf(expectedIdValue);

    private static QFilters_FieldValueEquals filter =
        new QFilters_FieldValueEquals(
            Schema.Case.AccountId,
            expectedId
        );

    @IsTest
    public static void test_valueEqualsExpected_returnsTrue() {
        Case obj = new Case(AccountId = expectedId);
        System.assert(filter.test(obj));
    }

    @IsTest
    public static void test_valueNotEqualToExpected_returnsFalse() {
        // Last character of ID changed
        Case obj = new Case(AccountId = ID.valueOf('001xa000003DIlp'));
        System.assert(!filter.test(obj));
    }
}