@IsTest
public class QFilters_AnyOf_UT {
    @IsTest
    public static void test_oneFilterIsTrue_returnsTrue() {
        QFilters_AnyOf filter = new QFilters_AnyOf(new List<Q.Filter> {
            new AlwaysFalseFilter(),
            new AlwaysTrueFilter(),
            new AlwaysFalseFilter()
        });

        System.assert(filter.test(new Case()));
    }

    @IsTest
    public static void test_allFiltersFalse_returnsFalse() {
        QFilters_AnyOf filter = new QFilters_AnyOf(new List<Q.Filter> {
            new AlwaysFalseFilter(),
            new AlwaysFalseFilter(),
            new AlwaysFalseFilter()
        });

        System.assert(!filter.test(new Case()));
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