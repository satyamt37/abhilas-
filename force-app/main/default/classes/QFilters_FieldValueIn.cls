public class QFilters_FieldValueIn implements Q.Filter {
    private final Schema.SObjectField field;
    private final Set<Object> expectedValues;

    public QFilters_FieldValueIn(
        Schema.SObjectField field,
        List<Object> expectedValues
    ) {
        this(field, new Set<Object>(expectedValues));
    }

    public QFilters_FieldValueIn(
        Schema.SObjectField field,
        Set<Object> expectedValues
    ) {
        this.field = field;
        this.expectedValues = expectedValues;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        return test(newObj);
    }

    public Boolean test(SObject obj) {
        return (
            obj != null &&
            this.expectedValues.contains(obj.get(this.field))
        );
    }
}