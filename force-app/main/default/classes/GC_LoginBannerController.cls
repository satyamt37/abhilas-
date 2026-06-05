public with sharing class GC_LoginBannerController {

    /**
     * @description       : Returns up to 5 active login banners for the
     *                      given country and language, ordered by Order__c.
     *                      The DeveloperName pattern is expected to follow
     *                      "LogginBanner_{country}_{locale}" with an optional
     *                      numeric suffix (e.g. LogginBanner_US_en_US2).
     */
    @AuraEnabled(cacheable=true)
    public static List<GC_LoginBanner__mdt> getBanners(String country, String lang) {
        if (String.isBlank(country) || String.isBlank(lang)) {
            return new List<GC_LoginBanner__mdt>();
        }

        String baseDeveloperName = 'LogginBanner_' + country + '_' + lang;

        List<GC_LoginBanner__mdt> banners = [
            SELECT Id,
                   DeveloperName,
                   MasterLabel,
                   Language,
                   Active__c,
                   Order__c,
                   Title__c,
                   Description__c,
                   Button_URL__c,
                   Image__c,
                   Title_CSS__c,
                   Description_CSS__c,
                   Button_CSS__c,
                   Image_Position__c,
                   Show_Title__c,
                   Show_Description__c,
                   Show_Button__c,
                   Underline_Description__c,
                   Button_Postion__c,
                   Show_Image__c,
                   Underline_Title__c,
                   Underline_Color__c,
                   Background_Color__c,
                   Button_Label__c,
                   Button_Color__c,
                   Banner_Width__c,
                   Banner_Height__c,
                   Container_CSS__c,
                   Image_CSS__c
            FROM GC_LoginBanner__mdt
            WHERE Active__c = true
              AND DeveloperName LIKE : (baseDeveloperName + '%')
            WITH USER_MODE
            ORDER BY Order__c ASC
            LIMIT 5
        ];

        return banners;
    }
}