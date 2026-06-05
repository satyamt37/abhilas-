public class QFilters_AnyOf implements Q.Filter {
    private final List<Q.Filter> filters;

    public QFilters_AnyOf(List<Q.Filter> filters) {
        this.filters = filters;
    }

    public Boolean test(SObject obj) {
        Integer size = filters.size();
        for (Integer i = 0; i < size; i++) {
            Q.Filter f = filters[i];
            if (f.test(obj)) {
                return true;
            }
        }

        return false;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        Integer size = filters.size();
        for (Integer i = 0; i < size; i++) {
            Q.Filter f = filters[i];
            if (f.test(newObj, oldObj)) {
                return true;
            }
        }

        return false;
    }
}