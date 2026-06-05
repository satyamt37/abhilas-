global class GC_GlobalGatewayController {
    //oca footer global gateway
    // Retrieve list of countries from GP_CountrySettings__c, translate them into a map of
    // regions and arrays of country items in that region and return it

    @AuraEnabled
    public static Map <String, List<Country>> getCountryList() {
        // Get all values from the settings
        List < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        Map <String, List<Country>>  regionMap = new Map <String, List<Country>>();
        
        // for each country in the settings
        for (GP_CountrySettings__c con : vals) {
            // create a country item
            Country countryItem = new Country(con.Name, con.GC_Community_Languages__c, con.Native_Country_Name__c, con.GP_Country_Code__c);
            // check if the country region exists and add it to the appropriate map or create a new region map
            List<Country> countryList = regionMap.get(con.GP_Region__c);
            if (countryList != null) {
                countryList.add(countryItem);
            } else {
                List <Country> newList = new List <Country>();
                newList.add(countryItem);
                regionMap.put(con.GP_Region__c, newList);
            }
        }
        return regionMap;
    }

    // Inner class to handle passing pairs of languages and codes
    public class Lang {
        @AuraEnabled
        public String language {
            get;
            set;
        }

        @AuraEnabled
        public String languageCode {
            get;
            set;
        }

        private Lang(String langCode, String lang) {
            language = lang;
            languageCode = langCode;
        }
    }

    // Inner class to handle each country
    public class Country {
        @AuraEnabled
        public String nativeCountryName {
            get;
            set;
        }
        @AuraEnabled
        public String countryName {
            get;
            set;
        }
        @AuraEnabled
        public String countryCode {
            get;
            set;
        }
        @AuraEnabled
        public List<Lang> languages {
            get;
            set;
        }

        // helper method to create a country
        @TestVisible
        private Country(String cName, String cLanguage, String cNativeCountryName, String cCountryCode) {
            countryName = cName;
            nativeCountryName = cNativeCountryName;
            languages = new List<Lang>();
            countryCode = cCountryCode;

            for ( String lang : cLanguage.split(';') ) {
                // Use utility function to get the full name of the language
                languages.add(new Lang(lang.deleteWhitespace(), GC_Utility.getEndonym(lang.deleteWhitespace())));
            }
        }
    }
}