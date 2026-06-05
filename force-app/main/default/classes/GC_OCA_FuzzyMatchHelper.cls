public with sharing class GC_OCA_FuzzyMatchHelper {
    public static Integer getLevenshteinDistance(String s1, String s2) {
        Integer len1 = s1.length();
        Integer len2 = s2.length();
        
        // Create a 2D array to store distances
        List<List<Integer>> dp = new List<List<Integer>>();
        for (Integer i = 0; i <= len1; i++) {
            dp.add(new List<Integer>());
            for (Integer j = 0; j <= len2; j++) {
                dp[i].add(0);
            }
        }
        
        // Initialize the first row and column
        for (Integer i = 0; i <= len1; i++) {
            dp[i][0] = i;
        }
        for (Integer j = 0; j <= len2; j++) {
            dp[0][j] = j;
        }
        
        // Fill the DP table
        for (Integer i = 1; i <= len1; i++) {
            for (Integer j = 1; j <= len2; j++) {
                Integer cost = (s1.charAt(i - 1) == s2.charAt(j - 1)) ? 0 : 1;
                dp[i][j] = Math.min(Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1), dp[i - 1][j - 1] + cost);
            }
        }
        
        return dp[len1][len2];
    }
    
    // Function to check if two strings are fuzzy matches based on a threshold percentage
    
    //public static Decimal isFuzzyMatch(String s1, String s2, Double threshold) {
    public static Decimal isFuzzyMatch(String s1, String s2, Decimal thresholdParam) {
        Double threshold = thresholdParam.doubleValue();
        if (s1 == null || s2 == null) {
            //return false;
            return 0;
        }
        
        // Calculate the LD ce between the two strings
        Integer levDistance = getLevenshteinDistance(s1, s2);
        Integer maxLength = Math.max(s1.length(), s2.length());
        
        // Avoid division by zero in case of empty strings
        if (maxLength == 0) {
            //return true;  // Both strings are empty, so they are a match
            return 0;
        }
        
        // Calculate similarity percentage
        Double similarityPercentage = ((1 - (levDistance / Double.valueOf(maxLength))) * 100);
        Decimal similarityPercent = Decimal.valueOf(similarityPercentage).setScale(0, RoundingMode.HALF_UP);
        // Return true if the similarity percentage meets or exceeds the threshold
        //return similarityPercentage >= threshold;
        return similarityPercent;
    }
}