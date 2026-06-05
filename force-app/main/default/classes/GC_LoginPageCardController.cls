public with sharing class GC_LoginPageCardController {
     /**
     * Returns popular actions according to country and locale.
     * driven by the custom metadata type GC_LoginPageCards__mdt.
     */
    
	@AuraEnabled(cacheable=true)
    public static List<CardWrapper> getCards() {
        try{
        List<GC_LoginPageCards__mdt> records= [
            SELECT Id, DeveloperName, LinkLabel__c, LinkURL__c, Country__c, Language__c, Sort_Order__c, Title__c, Description__c
            FROM GC_LoginPageCards__mdt
          	WHERE Language__c = :'en_US' AND Country__c =:'US'
            ORDER BY Sort_Order__c ASC
        ];
            String language = 'en';
        List<CardWrapper> result = new List<CardWrapper>();
        for (GC_LoginPageCards__mdt rec : records) {
            CardWrapper cw = new CardWrapper();
            cw.id = rec.DeveloperName;
            cw.title = getLabelValue(rec.Title__c, language);
            cw.linklabel = getLabelValue(rec.LinkLabel__c, language); 
            cw.sortorder = Integer.valueOf(rec.Sort_Order__c);
            cw.cardDescription = rec.Description__c;
            cw.linkUrl = rec.LinkURL__c;
            result.add(cw);
        }
        return result;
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
        @AuraEnabled public String linklabel { get; set; }
        @AuraEnabled public Integer sortorder { get; set; }
        @AuraEnabled public String language { get; set; }
        @AuraEnabled public String cardDescription { get; set; }
        @AuraEnabled public String linkUrl { get; set; }
    }
}