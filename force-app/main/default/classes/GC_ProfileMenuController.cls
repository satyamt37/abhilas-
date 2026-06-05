/**
 * @author  dbacher, salesforce.com
 * @date    8/21/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   GC_ProfileMenuControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/21/18      dbacher             US499
 */

public with sharing class GC_ProfileMenuController {

	/**
	* @author  dbacher, salesforce.com
	* @date    8/21/18
	*
	* @description Get the user and urls needed for the profile menu
	* @param language Language url param to pass to the link
	*
	* @return MenuDataWrapper, user and url data needed for the profile menu
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 8/21/18      dbacher             US499
	*/
	@AuraEnabled
	public static MenuDataWrapper init(String language){

		// if we didn't get a language from the Lightning component, grab it from the current user
		if(String.isBlank(language)){
			language = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
		}

		return new MenuDataWrapper(language);
	}

	@AuraEnabled
	public static String customerEndChat(String chatSid) {
		return GC_Twilio_Callout.makeTwilioCall('End Chat', chatSid);
	}

	public class MenuDataWrapper implements GC_Aattributeable {
		@AuraEnabled public User currentUser { get; set; }
		@AuraEnabled public TA_Country__c currentSettings { get; set; }
		@AuraEnabled public Boolean isGuestUser { get; set; }
		@AuraEnabled public Boolean isDealerUser { get; set; }
		@AuraEnabled public Boolean isInternalUser { get; set; }
		@AuraEnabled public Boolean isCustomerUser { get; set; }
		@AuraEnabled public Boolean isProspectiveUser { get; set; }
        @AuraEnabled public String catURL { get; set; }
		@AuraEnabled public String dealerSecurityURL { get; set; }


		@AuraEnabled public String loginURL { get; set; }
		@AuraEnabled public String logoutURL { get; set; }
        @AuraEnabled public String internallogoutURL { get; set; }

		public MenuDataWrapper(String language){
			String languageCode = GC_Utility.getLanguageCode(language);
			String countryCode = GC_Utility.getCountryCode(language);

			currentUser = GC_Utility.currentUser;
			currentSettings = GC_Utility.getCountrySettings(countryCode);
			isGuestUser = GC_Utility.isGuestUser();
			isDealerUser = GC_Utility.isDealerPortalUser();
			isInternalUser = GC_Utility.isInternalPortalUser();
			isCustomerUser = GC_Utility.isCustomerPortalUser();
			isProspectiveUser = GC_Utility.isProspectivePortalUser();
            
		    catURL = GP_Properties__c.getInstance('GC_Cat.comURL').Long_Value__c;
			//loginURL = GC_SelfRegisterController.getLoginURL(language);

			// get the base site url minus the last /s so we can create the logout link
			logoutURL =  GP_Properties__c.getInstance('GC_logouturl').Long_Value__c;
            
            internallogoutURL =  GP_Properties__c.getInstance('GC_internallogouturl').Long_Value__c;
			dealerSecurityURL =  B2C_Login__mdt.getInstance('Profile_Edit_URL').value__c;
		}

	}
}