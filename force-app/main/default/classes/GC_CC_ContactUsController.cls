/**
 * @author  dbacher, salesforce.com
 * @date    8/6/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/6/18      dbacher     
 */

public with sharing class GC_CC_ContactUsController {

	private static final String LIVE_CHAT_DEPLOYMENT_NAME = 'MyCatFinancial_Community';

	@AuraEnabled
	public static ContactUsData initializeData(String locale) {
		ContactUsData returnData = new ContactUsData();

		// try to get the current TA_Country to pull settings from
		try{
			// if we didn't get a locale from the Lightning component, grab it from the current user
			if(String.isBlank(locale)){
				locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
			}

			// get the settings for the current country
			TA_Country__c currentSettings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));

			// get support phone number
			returnData.supportPhone = currentSettings.GP_SupportPhone__c;
            
            returnData.retailSupportPhone = currentSettings.GP_SupportPhone__c;
            returnData.cardSupportPhone = currentSettings.GC_CA_Commercial_Account_Phone__c;       
            Integer commAcctCount = GC_Utility.getCommercialAccountCount();
            returnData.hasCatCard = commAcctCount > 0 ? true : false;
            returnData.isInternalUser = GC_Utility.isInternalPortalUser();


            
            returnData.Officename = currentSettings.GP_financialCorporationName__c;
			returnData.FPDOfficeAddress1 = currentSettings.GP_CorpAddress1__c;
			returnData.FPDOfficeAddress2 = currentSettings.GP_CorpAddress2__c;
			returnData.FPDOfficeAddress3 = currentSettings.GP_CorpAddress3__c;
			returnData.CompanyRegNumber =  currentSettings.GC_Company_Registration_Number__c;
			//{SAN 20094}
			returnData.CatVantageSupportPhone =  currentSettings.GC_RR_Cat_Vantage_Support_Phone_Number__c;
			returnData.hascatvantageenabled = currentSettings.GC_RR_Enable_Rewards_Menu__c;
			//returnData.hasCatInsuranceEnabled = currentSettings.Enable_Cat_Insurance_Number__c;



			// get ChatButton id
			returnData.chatButtonId = GP_Utility.getChatButtonID(currentSettings.GP_Chat_Buttons__c, UserInfo.getLocale(), ';');

			// get deployment and endpoint urls
			returnData.deploymentUrl = GP_Properties__c.getInstance('GC_LiveAgentDeploymentURL').Long_Value__c;
			returnData.endpointUrl = GP_Properties__c.getInstance('GC_LiveAgentEndpointURL').Long_Value__c;
		}
		catch(Exception e){
			System.debug(e.getMessage());
			System.debug(e.getStackTraceString());
		}

		// get LiveChatDeployment id
		List<LiveChatDeployment> chatDeployments = [
				SELECT Id
				FROM LiveChatDeployment
				WHERE DeveloperName = :LIVE_CHAT_DEPLOYMENT_NAME
				LIMIT 1
		];
		if (chatDeployments != null && chatDeployments.size() > 0) {
			returnData.liveChatDeploymentId = String.valueOf(chatDeployments[0].Id).left(15);
		}

		// get Organization id
		returnData.organizationId = String.valueOf(UserInfo.getOrganizationId()).left(15);

		return returnData;
	}

	@AuraEnabled
	public static Contact getContact() {
		Contact c = null;
		User usr = [Select ContactId from User where Id=: UserInfo.getUserId()];
		if(usr.ContactId != null){
			c = [
					SELECT Id, Name, Email, Phone
					FROM Contact
					WHERE Id =:usr.ContactId
					WITH USER_MODE
			];
		}
		else{
			c = new Contact(FirstName='she');
		}
		return c;
	}

	public class ContactUsData implements GC_Aattributeable {
		@AuraEnabled public Boolean isGuestUser { get; set; }
		@AuraEnabled public String supportPhone {get; set;}
       
        @AuraEnabled public string retailSupportPhone {get;set;}
        @AuraEnabled public string cardSupportPhone {get;set;}
        @AuraEnabled public boolean hasCatCard {get;set;}
        @AuraEnabled public boolean isInternalUser {get;set;}
        
        @AuraEnabled public String Officename {get; set;}
        @AuraEnabled public String FPDOfficeAddress1 {get; set;}
        @AuraEnabled public String FPDOfficeAddress2 {get; set;}
        @AuraEnabled public String FPDOfficeAddress3 {get; set;}
        @AuraEnabled public String CompanyRegNumber {get; set;}
		@AuraEnabled public String CatVantageSupportPhone {get; set;}
		@AuraEnabled public boolean hascatvantageenabled {get; set;}
		//@AuraEnabled public boolean hasCatInsuranceEnabled {get; set;}


        

		// Chat variables
		@AuraEnabled public String organizationId {get; set;} //15 char id
		@AuraEnabled public String liveChatDeploymentId  {get; set;} //15 char id
		@AuraEnabled public String chatButtonId {get; set;}
		@AuraEnabled public String deploymentUrl {get; set;}
		@AuraEnabled public String endpointUrl {get; set;}

		public ContactUsData(){
			isGuestUser = GC_Utility.isGuestUser();
		}
	}
}