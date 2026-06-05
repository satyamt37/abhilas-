public class QFilters_FieldValueEquals implements Q.Filter {
    private final Schema.SObjectField field;
    private final Object expectedValue;

    public QFilters_FieldValueEquals(
        Schema.SObjectField field,
        Object expectedValue
    ) {
        this.field = field;
        this.expectedValue = expectedValue;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        return test(newObj);
    }

    public Boolean test(SObject obj) {
        return (
            obj != null &&
            this.expectedValue == obj.get(this.field)
        );
    }
}