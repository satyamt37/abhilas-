public with sharing class GC_PopularActionsController {
    /**
     * Returns popular actions according to country and locale.
     * driven by the custom metadata type GC_PopularAction__mdt.
     *
     * Expected custom metadata fields (adjust API names if needed):
     *  - Country_Code__c	     : Text to specify the country
     *  - localeAssignment__c    : Text with language locale (e.g. 'en_US')
     *  - Title__c       		 : Popular Action title
     *  - Description__c 		 : Optional description/body text
     *  - sortOrder__c  		 : Number to control ordering
     */
	@AuraEnabled(cacheable=true)
    public static List<CardWrapper> getPopularActions(String country, String language) {
        // Default to 'US' for country and 'en' for language if not provided
        String effectiveCountry = String.isBlank(country) ? 'US' : country;
        String effectiveLanguage = String.isBlank(language) ? 'en' : language;
        return getActionCardFor(effectiveCountry, effectiveLanguage);
    }
     private static List<CardWrapper> getActionCardFor(String country, String language) {
        List<CardWrapper> cards = new List<CardWrapper>();
        if (String.isBlank(country)) {
            return cards;
        }
        //String effectiveLanguage = String.isBlank(language) ? 'en' : language;
        try{
        List<GC_PopularAction__mdt> records= [
            SELECT Id, DeveloperName, icon__c,Country_Code__c, localeAssignment__c, Local__c, sortOrder__c, title__c, Is_Active__c
            FROM GC_PopularAction__mdt
          	WHERE localeAssignment__c = :language 
                AND Country_Code__c =:country
                AND Is_Active__c = true
            ORDER BY SortOrder__c ASC
        ];
        for (GC_PopularAction__mdt rec : records) {
            CardWrapper cw = new CardWrapper();
            cw.id = rec.DeveloperName;
            cw.title = getLabelValue(rec.title__c, language);
            cw.iconUrl = '/resource/' + rec.icon__c; 
            cw.sortorder = Integer.valueOf(rec.sortOrder__c);
            cards.add(cw);
        }
        return cards;
      } catch (Exception ex) {
            // Log the exception for debugging
            System.debug('Error in getPopularActions: ' + ex.getMessage());
            throw new AuraHandledException('Unable to fetch Popular Actions.');
        }
    }
    private static String getLabelValue(String labelName, String language) {
        if (String.isBlank(labelName)) {
            return '';
        }
        
        String trimmedLabelName = labelName.trim();
        
        try {
            // language can be null to use default language
            String labelValue = System.Label.get(null, trimmedLabelName, language);
            
            // If label value is not blank, return it; otherwise fall back to literal value
            if (String.isNotBlank(labelValue)) {
                return labelValue;
            } else {
                // Label exists but is empty, fall back to literal value
                return trimmedLabelName;
            }
        } catch (Exception e) {
            // If label doesn't exist or can't be retrieved, fall back to literal value
            System.debug(LoggingLevel.WARN, 'Could not retrieve label: ' + trimmedLabelName + ' - ' + e.getMessage() + '. Using literal value as fallback.');
            return trimmedLabelName;
        }
    }
	public class CardWrapper {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String title { get; set; }
        @AuraEnabled public String iconUrl { get; set; }
        @AuraEnabled public Integer sortorder { get; set; }
        @AuraEnabled public String language { get; set; }
    }
}