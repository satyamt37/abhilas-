public class QFilters {
    public static Q.Filter allOf(List<Q.Filter> filters) {
        return new QFilters_AllOf(filters);
    }

    public static Q.Filter anyOf(List<Q.Filter> filters) {
        return new QFilters_AnyOf(filters);
    }

    public static Q.Filter except(Q.Filter filter) {
        return new QFilters_Except(filter);
    }

    public static Q.Filter allowAll() {
        return new QFilters_AllowAll();
    }

    public static Q.Filter denyAll() {
        return new QFilters_DenyAll();
    }
}