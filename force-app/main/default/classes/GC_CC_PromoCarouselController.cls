/* This is a controller class for the Lightning component GC_CC_PromoCarousel. The component is displayed above the footer section 
of the MyCATFinancial community.*/
public with sharing class GC_CC_PromoCarouselController {

	/* Method a List of Banners that will be displayed above the community footer. The banners returned  are based on the users 
	lcale. Cookie settings for the user locale and the user browser's language setting are passed from the lighting 
	component to the method.*/
	@AuraEnabled
	public static List<GC_Banner> getBanners(string browserLanguage, string localeCookie) {

		List<GC_Banner> banners = new List<GC_Banner> ();
		string locale = GC_Utility.getLocale(browserLanguage, localeCookie);
	  	String countryCode;
	  	String langCode;
	  	string bannerURLlink;

	  	//get locale for user based on user setting, Cookie setting or Browser setting
	  	langCode = GC_Utility.getLanguageCode(locale);

		if (UserInfo.getUserType().equalsIgnoreCase(GC_Utility.GUEST_USER_TYPE)) {
			countryCode = GC_Utility.getCountryCode(locale);
		} else {
			countryCode = GC_Utility.currentUser.Portal_Country__c;
		}

	  
	  	String bannerImageLinks = '';
		List<GP_CountrySettings__c> vals = GP_CountrySettings__c.getall().values();

	  	for (GP_CountrySettings__c con: vals) {
	   		if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
	    		if (langCode.equalsIgnorecase('en')) {
	     			bannerImageLinks = con.GP_Banners1__c;
	     			bannerURLlink = con.GP_BannersLink1__c;
	     			break;
	    		} else {
	     			bannerImageLinks = con.GP_Banners2__c;
	     			bannerURLlink = con.GP_BannersLink2__c;
	     			break;
				}
	   		}
	  	}

	  	if (bannerImageLinks != null) {
	   		list <String> imageLinks = bannerImageLinks.split(';');	   
	   		if (imageLinks.size() > 0) {	  
		    	for (String image: imageLinks) {
		     		GC_Banner banner = new GC_Banner();
		     		banner.imageURL = image;	
		     		banner.bannerLink = bannerURLlink;	    
		     		banners.add(banner);
		    	}	    
	   		}
	   	}
		return banners;
	}

	/* This is a data wrapper class to pass banner Information to the lightning component. It implements the GC_Aattributeable
 	class as inner classes can't be used in Aura responses without a stand alone super type.*/
	public class GC_Banner implements GC_Aattributeable{
		@AuraEnabled
  		public String imageURL { get;  set; }
  		@AuraEnabled
  		public String bannerLink { get;  set; }
  	}
  
}