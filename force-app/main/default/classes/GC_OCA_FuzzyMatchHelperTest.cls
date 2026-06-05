@IsTest
public class GC_OCA_FuzzyMatchHelperTest {
    @IsTest
    static void testGetLevenshteinDistance() {
        // Test case: identical strings
        Integer distance = GC_OCA_FuzzyMatchHelper.getLevenshteinDistance('apple', 'apple');
        
        // Test case: completely different strings
        distance = GC_OCA_FuzzyMatchHelper.getLevenshteinDistance('apple', 'orange');
        
        // Test case: one empty string
        distance = GC_OCA_FuzzyMatchHelper.getLevenshteinDistance('apple', '');
        
        // Test case: single character difference
        distance = GC_OCA_FuzzyMatchHelper.getLevenshteinDistance('cat', 'bat');
    }
    
    @IsTest
    static void testIsFuzzyMatch() {
        // Test case: identical strings with 100% threshold
        Decimal result = GC_OCA_FuzzyMatchHelper.isFuzzyMatch('hello', 'hello', Double.valueOf(100.0));
        
        // Test case: strings with some similarity, 80% threshold
        result = GC_OCA_FuzzyMatchHelper.isFuzzyMatch('hello', 'hallo', Double.valueOf(80.0));
        
        // Test case: strings with low similarity, 80% threshold
        result = GC_OCA_FuzzyMatchHelper.isFuzzyMatch('hello', 'world', Double.valueOf(80.0));
        
        // Test case: one empty string
        result = GC_OCA_FuzzyMatchHelper.isFuzzyMatch('', 'world', Double.valueOf(50.0));
        
        // Test case: both strings empty
        result = GC_OCA_FuzzyMatchHelper.isFuzzyMatch('', '', Double.valueOf(50.0));
        
        // Test case: null strings
        result = GC_OCA_FuzzyMatchHelper.isFuzzyMatch(null, 'world', Double.valueof(50.0));
        
    }
    
}