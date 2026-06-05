public class GC_LoginController {
	public class GatewayRecord {
        @AuraEnabled public String region;
        @AuraEnabled public String country;
        @AuraEnabled public String language1;
        @AuraEnabled public String language2;
        @AuraEnabled public String language3;
        @AuraEnabled public String language4;

        public GatewayRecord(String region, String country, String language1, String language2, String language3, String language4) {
            this.region = region;
            this.country = country;
            this.language1 = language1;
            this.language2 = language2;
            this.language3 = language3;
            this.language4 = language4;
        }
    }
    @AuraEnabled(cacheable=true)
    public static List<GatewayRecord> getGatewayData() {
        List<GC_GlobalGatewaySetting__mdt> settings = [
            SELECT Region__c, Label, Lang1__c, Lang2__c, Lang3__c, Lang4__c FROM GC_GlobalGatewaySetting__mdt WITH USER_MODE
        ];

        List<GatewayRecord> records = new List<GatewayRecord>();
        for (GC_GlobalGatewaySetting__mdt setting : settings) {
            records.add(new GatewayRecord(setting.Region__c, setting.Label, setting.Lang1__c, setting.Lang2__c, setting.Lang3__c, setting.Lang4__c));
        }
        return records;
    }
    @AuraEnabled
    public static CountryRecord getSelectedCountryData(String selectedCountry, String selectedRegion, String selectedLanguage){
        try {
            if(String.isBlank(selectedCountry) || String.isBlank(selectedLanguage)){
                return null;
            }
            selectedCountry = selectedCountry.replace(' ', '_');
            List<GC_GlobalGatewaySetting__mdt> gatewaysettings = [
            SELECT Region__c, Label,countryCode__c, Lang1__c, Lang2__c, Lang3__c, Lang4__c, Loc1__c, Loc2__c, Loc3__c, Loc4__c, SFSupportedLanguage1__c, SFSupportedLanguage2__c, SFSupportedLanguage3__c, SFSupportedLanguage4__c
            FROM GC_GlobalGatewaySetting__mdt
            WHERE DeveloperName =: selectedCountry WITH USER_MODE Limit 1
        ];
        if (gatewaysettings.isEmpty()) {
            return null;
        }
        string selectedCountryCode = gatewaysettings[0].countryCode__c;
        String languageCode;
        String locale;  
        system.debug('selectedCountryCode#####'+selectedCountryCode);
        if (selectedLanguage != null && selectedLanguage.equalsIgnoreCase(gatewaysettings[0].Lang1__c)) {
        languageCode = gatewaysettings[0].SFSupportedLanguage1__c;
        locale = gatewaysettings[0].Loc1__c;
    } else if (selectedLanguage != null && selectedLanguage.equalsIgnoreCase(gatewaysettings[0].Lang2__c)) {
        languageCode = gatewaysettings[0].SFSupportedLanguage2__c;
        locale = gatewaysettings[0].Loc2__c;
    } else if (selectedLanguage != null && selectedLanguage.equalsIgnoreCase(gatewaysettings[0].Lang3__c)) {
        languageCode = gatewaysettings[0].SFSupportedLanguage3__c;
        locale = gatewaysettings[0].Loc3__c;
    } else if (selectedLanguage != null && selectedLanguage.equalsIgnoreCase(gatewaysettings[0].Lang4__c)) {
        languageCode = gatewaysettings[0].SFSupportedLanguage4__c;
        locale = gatewaysettings[0].Loc4__c;
    }

    CountryRecord record = new CountryRecord();
        record.countryCode = selectedCountryCode;
        record.language = selectedLanguage;
        record.languageCode = languageCode;
        record.locale = locale;
    system.debug('gatewaysettings CountryRecord####'+record);
        return record;
          
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    } 
    public class CountryRecord {
    @AuraEnabled public String countryCode;
    @AuraEnabled public String language;
    @AuraEnabled public String languageCode;
    @AuraEnabled public String locale;
}
@AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        System.debug('sitePrefix: '+sitePrefix);
        return sitePrefix;
    }
}