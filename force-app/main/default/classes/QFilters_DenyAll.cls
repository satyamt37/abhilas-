public class QFilters_DenyAll implements Q.Filter {
    public Boolean test(SObject obj) {
        return false;
    }

    public Boolean test(SObject newObj, SObject oldObj) {
        return false;
    }
}