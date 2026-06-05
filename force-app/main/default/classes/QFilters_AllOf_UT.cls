@IsTest
public class QFilters_AllOf_UT {
    @IsTest
    public static void test_oneFilterIsFalse_returnsFalse() {
        QFilters_AllOf filter = new QFilters_AllOf(new List<Q.Filter> {
            new AlwaysTrueFilter(),
            new AlwaysTrueFilter(),
            new AlwaysFalseFilter()
        });

        System.assert(!filter.test(new Case()));
    }

    @IsTest
    public static void test_allFiltersTrue_returnsTrue() {
        QFilters_AllOf filter = new QFilters_AllOf(new List<Q.Filter> {
            new AlwaysTrueFilter(),
            new AlwaysTrueFilter(),
            new AlwaysTrueFilter()
        });

        System.assert(filter.test(new Case()));
    }

    class AlwaysTrueFilter implements Q.Filter {
        public Boolean test(SObject obj) {
            return true;
        }

        public Boolean test(SObject newObj, SObject oldObj) {
            return true;
        }
    }

    class AlwaysFalseFilter implements Q.Filter {
        public Boolean test(SObject obj) {
            return false;
        }

        public Boolean test(SObject newObj, SObject oldObj) {
            return false;
        }
    }
}