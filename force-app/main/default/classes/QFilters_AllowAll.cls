public class QFilters_AllowAll implements Q.Filter {
    public Boolean test(SObject obj) {
        return true;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        return true;
    }
}