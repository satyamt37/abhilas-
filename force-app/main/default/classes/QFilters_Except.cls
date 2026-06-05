public class QFilters_Except implements Q.Filter {
    private final Q.Filter baseFilter;

    public QFilters_Except(Q.Filter baseFilter) {
        this.baseFilter = baseFilter;
    }

    public Boolean test(SObject obj) {
        return !this.baseFilter.test(obj);
    }
    
    public Boolean test(SObject newObj, SObject oldObj) {
        return !this.baseFilter.test(newObj, oldObj);
    }
}