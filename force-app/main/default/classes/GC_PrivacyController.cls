public with sharing class GC_PrivacyController {
	/* Method returns the country code for the logged in user based on the LocaleCookie passed.*/
	@AuraEnabled
	public static string getCountry(string localeCookie){
		return GC_Utility.getCountryFromCookie(localeCookie);
	}

	/* Method returns the URL for the global registration page where the user will be directed after accepting Privacy Statement.*/
	@AuraEnabled
	public static string getLoginCustomerNewURL(string localeCookie) {

	  	String destinationURL;	  
	  
	  	if (localeCookie != null) {
		   	String langcode = GC_Utility.getlanguageCode(localeCookie);
		   	String countrycode = GC_Utility.getCountryCode(localeCookie); 	   

	   		if (langcode.equalsIgnoreCase('en_US')) {
	    		destinationURL = GP_Properties__c.getInstance('Global_Registeration_URL').Long_Value__c + '&lan=en_US&country=' + countrycode;
	   		} else {	    
	    		destinationURL = GP_Properties__c.getInstance('Global_Registeration_URL').Long_Value__c + '&lan=' + langcode + '&country=' + countrycode;
	   		}
	  	}	  
	  	return destinationURL;
 	}
}