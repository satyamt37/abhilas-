public class Q {
    public static FilterContext selectFrom(TriggerContext context) {
        return new FilterContext(context.newList, context.oldMap);
    }

    public static FilterContext selectFrom(List<SObject> records) {
        return new FilterContext(records, new Map<ID, SObject>());
    }

    public static FilterContext selectFrom(
        List<SObject> newRecords,
        Map<ID, SObject> oldRecordsById
    ) {
        return new FilterContext(newRecords, oldRecordsById);
    }

    public static FieldReference schemaField(Schema.SObjectField field) {
        return new FieldReference(field);
    }

    public interface Filter {
        Boolean test(SObject obj);
        Boolean test(SObject newObj, SObject oldObj);
    }

    public class FieldReference {
        private final Schema.SObjectField field;

        public FieldReference(Schema.SObjectField field) {
            this.field = field;
        }

        public Filter isChanging() {
            return new QFilters_FieldValueChanged(this.field);
        }

        public Filter isChangingTo(Object value) {
            return QFilters.allOf(new List<Q.Filter> {
                isChanging(),
                isEqualTo(value)
            });
        }

        public Filter isNull() {
            return isEqualTo(null);
        }

        public Filter isNotNull() {
            return isNotEqualTo(null);
        }        

        public Filter isEqualTo(Object value) {
            return new QFilters_FieldValueEquals(this.field, value);
        }

        public Filter isNotEqualTo(Object value) {
            return QFilters.except(isEqualTo(value));
        }
        
        public Filter isOneOf(List<Object> values) {
            return new QFilters_FieldValueIn(this.field, values);
        }
        
        public Filter isOneOf(Set<Object> values) {
            return new QFilters_FieldValueIn(this.field, values);
        }
    }

    public class FilterContext {
        @TestVisible
        private final List<SObject> newRecords;

        @TestVisible
        private final Map<ID, SObject> oldRecordsById;

        public FilterContext(
            List<SObject> newRecords,
            Map<ID, SObject> oldRecordsById
        ) {
            this.newRecords = newRecords;
            this.oldRecordsById = oldRecordsById;
        }

        public Boolean allMatch(Filter filter) {
            Boolean checkOldRecords = oldRecordsPresent();

            Integer size = newRecords.size();
            for (Integer i = 0; i < size; i ++) {
                SObject newObj = this.newRecords[i];
                if (checkOldRecords) {
                    SObject oldObj = this.oldRecordsById.get(newObj.ID);
                    if (oldObj == null || !filter.test(newObj, oldObj)) {
                        return false;
                    }
                }

                if (!filter.test(newObj)) {
                    return false;
                }
            }

            return true;
        }

        public Boolean anyMatch(Filter filter) {
            Boolean checkOldRecords = oldRecordsPresent();

            Integer size = newRecords.size();
            for (Integer i = 0; i < size; i ++) {
                SObject obj = this.newRecords[i];
                if (checkOldRecords) {
                    SObject oldObj = this.oldRecordsById.get(obj.ID);
                    if (oldObj != null && filter.test(obj, oldObj)) {
                        return true;
                    }
                }

                if (filter.test(obj)) {
                    return true;
                }
            }

            return false;
        }

        public List<SObject> matching(Filter filter) {
            List<SObject> results = new List<SObject>();

            return (
                oldRecordsPresent()
                    ? matchingUpdatedRecords(filter)
                    : matchingNewRecords(filter)
            );
        }

        private Boolean oldRecordsPresent() {
            return (
                this.oldRecordsById != null &&
                !this.oldRecordsById.isEmpty()
            );
        }

        private List<SObject> matchingNewRecords(Filter filter) {
            List<SObject> results = new List<SObject>();

            Integer size = newRecords.size();
            for (Integer i = 0; i < size; i ++) {
                SObject obj = this.newRecords[i];
                if (filter.test(obj)) {
                    results.add(obj);
                }
            }

            return results;
        }

        private List<SObject> matchingUpdatedRecords(Filter filter) {
            List<SObject> results = new List<SObject>();

            Integer size = newRecords.size();
            for (Integer i = 0; i < size; i ++) {
                SObject newObj = this.newRecords[i];
                SObject oldObj = this.oldRecordsById.get(newObj.ID);
                if (oldObj == null) {
                    continue;
                }

                if (filter.test(newObj, oldObj)) {
                    results.add(newObj);
                }
            }

            return results;
        }
    }
}