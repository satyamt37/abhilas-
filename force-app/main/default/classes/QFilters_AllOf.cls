public class QFilters_AllOf implements Q.Filter {
    private final List<Q.Filter> filters;

    public QFilters_AllOf(List<Q.Filter> filters) {
        this.filters = filters;
    }

    public Boolean test(SObject obj) {
        Integer size = filters.size();
        for (Integer i = 0; i < size; i++) {
            Q.Filter f = filters[i];
            if (!f.test(obj)) {
                return false;
            }
        }

        return true;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        Integer size = filters.size();
        for (Integer i = 0; i < size; i++) {
            Q.Filter f = filters[i];
            if (!f.test(newObj, oldObj)) {
                return false;
            }
        }

        return true;
    }
}