@IsTest
public class QFilters_FieldValueIn_UT {
    private static List<String> expectedList = new List<String>{
        'chicken',
        'purple',
        'running',
        'upon'
    };

    private static QFilters_FieldValueIn filter =
        new QFilters_FieldValueIn(
            Schema.Case.Approved_By__c,
            expectedList
        );

    @IsTest
    public static void test_fieldValueInList_returnsTrue() {
        System.assert(
            filter.test(new Case(Approved_By__c = expectedList[2]))
        );
    }

    @IsTest
    public static void test_fieldValueNotInList_returnsFalse() {
        System.assert(
            !filter.test(new Case(Approved_By__c = 'Harry Potter'))
        );
    }
}