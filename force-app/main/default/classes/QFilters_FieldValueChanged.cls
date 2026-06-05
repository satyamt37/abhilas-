public class QFilters_FieldValueChanged implements Q.Filter {
    private final Schema.SObjectField field;

    public QFilters_FieldValueChanged(Schema.SObjectField field) {
        this.field = field;
    }

    public Boolean test(SObject obj) {
        return false;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        return newObj.get(this.field) != oldObj.get(this.field);
    }
}