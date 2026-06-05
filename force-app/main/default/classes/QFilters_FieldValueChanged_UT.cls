@IsTest
public class QFilters_FieldValueChanged_UT {
    private static QFilters_FieldValueChanged filter =
        new QFilters_FieldValueChanged(
            Schema.Case.Approved_By__c
        );

    @IsTest
    public static void test_noSecondArgument_returnsFalse() {
        System.assert(!filter.test(new Case()));
    }

    @IsTest
    public static void test_fieldValuesAreEqual_returnsFalse() {
        Case c1 = new Case(Approved_By__c = 'value1');
        Case c2 = new Case(Approved_By__c = 'value1');

        System.assert(!filter.test(c1, c2));
    }

    @IsTest
    public static void test_fieldValuesNotEqual_returnsTrue() {
        Case c1 = new Case(Approved_By__c = 'value1');
        Case c2 = new Case(Approved_By__c = 'value2');

        System.assert(filter.test(c1, c2));
    }
}