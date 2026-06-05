public with sharing class GC_CPC_FuzzyMatchHelper {
    public static Integer getLevenshteinDistance(String s1, String s2) {
        Integer lenS1 = s1.length();
        Integer lenS2 = s2.length();
        
        List<List<Integer>> dp = new List<List<Integer>>();        
        // Initialize the list with appropriate size
        for (Integer i = 0; i <= lenS1; i++) {
            dp.add(new List<Integer>());
            for (Integer j = 0; j <= lenS2; j++) {
                dp[i].add(0);
            }
        }
        // Initialize dp array
        for (Integer i = 0; i <= lenS1; i++) {
            for (Integer j = 0; j <= lenS2; j++) {
                if (i == 0) {
                    dp[i][j] = j;  // Cost of inserting j characters
                } else if (j == 0) {
                    dp[i][j] = i;  // Cost of deleting i characters
                } else {
                    Integer cost = (s1.substring(i - 1, i) == s2.substring(j - 1, j)) ? 0 : 1;
                    dp[i][j] = Math.min(Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1), dp[i - 1][j - 1] + cost);
                }
            }
        }
        
        return dp[lenS1][lenS2];
    }

    // Function to check if two strings are fuzzy matches based on a threshold percentage
    public static Boolean isFuzzyMatch(String s1, String s2, Double threshold) {
        if (s1 == null || s2 == null) {
            return false;
        }
        
        // Calculate the LD ce between the two strings
        Integer levDistance = getLevenshteinDistance(s1, s2);
        Integer maxLength = Math.max(s1.length(), s2.length());
        
        // Avoid division by zero in case of empty strings
        if (maxLength == 0) {
            return true;  // Both strings are empty, so they are a match
        }
        
        // Calculate similarity percentage
        Double similarityPercentage = ((1 - (levDistance / Double.valueOf(maxLength))) * 100);
        
        // Return true if the similarity percentage meets or exceeds the threshold
        return similarityPercentage >= threshold;
    }
}