public with sharing class GC_TileMenuController {
     /**
     * Returns up to three active tiles for the given country and language,
     * driven by the custom metadata type GC_MCF_TileMenu__mdt.
     *
     * Expected custom metadata fields (adjust API names if needed):
     *  - Country__c     : Text / Picklist with ISO country code or similar
     *  - Language__c    : Text with language code (e.g. 'en', 'es')
     *  - Title__c       : Main card title
     *  - Description__c : Optional description/body text
     *  - Url__c         : Target URL for the card
     *  - Image_URL__c   : URL of the image to display on the card
     *  - Button_Label__c: Label text for the button (e.g. 'View All Offers', 'Learn More')
     *  - Is_Active__c   : Checkbox to control visibility
     *  - Sort_Order__c  : Number to control ordering
     */
   @AuraEnabled(cacheable=true)
    public static List<Tile> getTiles(String country, String language, String cardSection) {
        // Default to 'US' for country and 'en' for language if not provided
        String effectiveCountry = String.isBlank(country) ? 'US' : country;
        String effectiveLanguage = String.isBlank(language) ? 'en' : language;
        String effectiveSection = String.isBlank(cardSection) ? 'Section1' : cardSection;

        return getTilesFor(effectiveCountry, effectiveLanguage, effectiveSection);
    }

    private static List<Tile> getTilesFor(String country, String language, String cardSection) {
        List<Tile> tiles = new List<Tile>();

        if (String.isBlank(country)) {
            return tiles;
        }

        String effectiveLanguage = String.isBlank(language) ? 'en' : language;
        String effectiveSection = String.isBlank(cardSection) ? 'Section1' : cardSection;

        List<GC_MCF_TileMenu__mdt> records = [
            SELECT Id,
                   DeveloperName,
                   Country__c,
                   Language__c,
                   Title__c,
                   Description__c,
                   Url__c,
                   Image_URL__c,
                   Button_Label__c,
                   Is_Active__c,
                   Sort_Order__c
            FROM GC_MCF_TileMenu__mdt
            WHERE Country__c = :country
              AND Is_Active__c = true
              AND (Language__c = :effectiveLanguage OR Language__c = NULL)
              AND Card_Section__c = :effectiveSection
            ORDER BY Sort_Order__c ASC, Title__c ASC
        ];

        // Convert metadata records to Tile objects
        for (GC_MCF_TileMenu__mdt rec : records) {
            Tile tile = new Tile();
            tile.id = String.valueOf(rec.Id);
            
            tile.title = getLabelValue(rec.Title__c, language);
            tile.description = getLabelValue(rec.Description__c, language);
            tile.buttonLabel = getLabelValue(rec.Button_Label__c, language);
            
            tile.url = rec.Url__c;
            tile.imageUrl = rec.Image_URL__c;
            tile.country = rec.Country__c;
            tile.language = rec.Language__c;
            tile.sortOrder = Integer.valueOf(rec.Sort_Order__c);
            
            tiles.add(tile);
        }
        system.debug('tiles---->'+tiles);
        return tiles;
    }

    /**
     * Helper method to get Custom Label value by label name.
     * If label name is blank, returns empty string.
     * Uses System.Label.get() to retrieve the label value for the specified language.
     * If label is not found, falls back to using the literal value from the field.
     * 
     * @param labelName The name of the Custom Label (e.g., 'GC_Tile_Title_Offer1')
     * @param language The language code (e.g., 'en', 'es')
     * @return The label value, or the literal labelName if label not found, or empty string if labelName is blank
     */
    private static String getLabelValue(String labelName, String language) {
        if (String.isBlank(labelName)) {
            return '';
        }
        
        String trimmedLabelName = labelName.trim();
        
        try {
            // System.Label.get(namespace, labelName, language)
            // namespace is null for default namespace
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

   public class Tile {
        @AuraEnabled public String id;
        @AuraEnabled public String title;
        @AuraEnabled public String description;
        @AuraEnabled public String url;
        @AuraEnabled public String imageUrl;
        @AuraEnabled public String buttonLabel;
        @AuraEnabled public String country;
        @AuraEnabled public String language;
        @AuraEnabled public Integer sortOrder;
        @AuraEnabled public String cardSection;
    }

}