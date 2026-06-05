public with sharing class GC_RR_PCC_Controller {
    public static TA_Country__c checkCountryConfig(String countryCode) {
        try{
            TA_Country__c country = [SELECT id, Name, Country_Code__c, GP_Currency_Code__c, GC_RR_Enable_PCC_Enrollment_API__c, GC_RR_Enable_PCC_Redeem_API__c , 
                                            GC_RR_Enable_PCC_Validate_API__c FROM TA_Country__c WHERE Country_Code__c =: countryCode 
                                            WITH USER_MODE LIMIT 1];
            if(country != null){
                return country;
            } else{
                return null;
            }
        } catch(exception e){
            return null;
        }
    }

    public static CVR_API_Settings__mdt grabCountryCode(String countryParameter){
     	string countryParameterKey = '%'+countryParameter+'%';
        try{
            //CVR_API_Settings__mdt countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt WHERE Country_Name__c LIKE: + '%\''+countryParameter+'\'%' LIMIT 1];
            CVR_API_Settings__mdt countrydata = [SELECT Label, Country_Name__c, Default_language__c 
                                                    FROM CVR_API_Settings__mdt WHERE Country_Name__c LIKE: countryParameterKey 
                                                    WITH USER_MODE LIMIT 1];
            if(countrydata != null){
                return countrydata;
            } else{
                return null;
            }
        } catch(exception e){
            return null;
        }
    }
}