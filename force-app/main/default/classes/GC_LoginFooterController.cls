public with sharing class GC_LoginFooterController {
    private static final String MANAGE_PERSONAL_INFORMATION = 'Manage_Personal_Information';
    private static final String GIVE_FEEDBACK = 'Give_Feedback';
    private static final String MANAGE_MARKETING_LINK = 'Manage_Marketing_Link';

    public class FooterData {
        @AuraEnabled public Boolean showFooter;
        @AuraEnabled public Boolean isManagePersonalInfoEnabled;
        @AuraEnabled public Boolean isGiveFeedbackEnabled;
        @AuraEnabled public Boolean showWeChat;
        @AuraEnabled public String localeSelect;
        @AuraEnabled public String selectedLanguage;
        @AuraEnabled public String legalTermsUrl;
        @AuraEnabled public String localPrivacyUrl;
        @AuraEnabled public String websitePrivacyUrl;
        @AuraEnabled public String cookieNoticeUrl;
        @AuraEnabled public String managePersonalInformationUrl;
        @AuraEnabled public String marketingPreferencesUrl;
        @AuraEnabled public String giveFeedbackUrl;
        @AuraEnabled public Integer currentYear;
    }

    @AuraEnabled(cacheable=true)
    public static FooterData getFooterData(String localeSelect, String selectedLanguage) {
        FooterData data = new FooterData();
        // Temporarily allow footer for both guest and internal users.
        data.showFooter = true;
        data.localeSelect = normalizeLocale(localeSelect);
        data.selectedLanguage = String.isBlank(selectedLanguage) ? data.localeSelect : selectedLanguage;
        data.currentYear = Date.today().year();

        applyCountryFlags(data);
        applyFooterUrls(data);

        data.managePersonalInformationUrl = getOneTrustURL(MANAGE_PERSONAL_INFORMATION);
        data.marketingPreferencesUrl = getOneTrustURL(MANAGE_MARKETING_LINK);
        data.giveFeedbackUrl = getOneTrustURL(GIVE_FEEDBACK);
        data.showWeChat = data.localeSelect == 'zh_CN';

        return data;
    }

    private static String normalizeLocale(String localeValue) {
        if (!String.isBlank(localeValue) && localeValue.length() >= 5) {
            return localeValue.left(5);
        }

        String userLocale = String.valueOf(UserInfo.getLocale());
        if (!String.isBlank(userLocale) && userLocale.length() >= 5) {
            return userLocale.left(5);
        }

        return 'en_US';
    }

    private static void applyCountryFlags(FooterData data) {
        data.isManagePersonalInfoEnabled = false;
        data.isGiveFeedbackEnabled = false;

        if (String.isBlank(data.localeSelect) || data.localeSelect.length() < 2) {
            return;
        }

        String countryCode = data.localeSelect.right(2);
        List<TA_Country__c> countries = [
            SELECT GC_Do_Not_Share_Personal_Info_Footer__c, GC_Give_Feedback_Footer__c
            FROM TA_Country__c
            WHERE Country_Code__c = :countryCode
            LIMIT 1
        ];

        if (!countries.isEmpty()) {
            data.isManagePersonalInfoEnabled = countries[0].GC_Do_Not_Share_Personal_Info_Footer__c;
            data.isGiveFeedbackEnabled = countries[0].GC_Give_Feedback_Footer__c;
        }
    }

    private static void applyFooterUrls(FooterData data) {
        data.legalTermsUrl = null;
        data.localPrivacyUrl = null;
        data.websitePrivacyUrl = null;
        data.cookieNoticeUrl = null;

        String localeFilter = '%' + String.escapeSingleQuotes(data.localeSelect) + '%';
        List<GC_LoginTiles__mdt> footerTiles = [
            SELECT targetURLLong__c, privacypolicyurl__c, Website_Privacy_Policy__c, Cookie_Notice_Url__c
            FROM GC_LoginTiles__mdt
            WHERE localeAssignment__c LIKE :localeFilter
            AND title__c = 'LT_URLONLY'
            LIMIT 1
        ];

        if (!footerTiles.isEmpty()) {
            GC_LoginTiles__mdt tile = footerTiles[0];
            data.legalTermsUrl = tile.targetURLLong__c;
            data.localPrivacyUrl = tile.privacypolicyurl__c;
            data.websitePrivacyUrl = tile.Website_Privacy_Policy__c;
            data.cookieNoticeUrl = tile.Cookie_Notice_Url__c;
        }
    }

    private static String getOneTrustURL(String developerName) {
        try {
            OneTrust_Qualtrics__mdt customMetadataRecord = [
                SELECT Value__c
                FROM OneTrust_Qualtrics__mdt
                WHERE DeveloperName = :developerName
                LIMIT 1
            ];
            return customMetadataRecord.Value__c;
        } catch (Exception ex) {
            System.debug('Unable to retrieve OneTrust URL for ' + developerName + ': ' + ex.getMessage());
            return null;
        }
    }
}