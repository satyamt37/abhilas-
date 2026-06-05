public with sharing class custom_MCFController {
	public static final Id parentSMCRecordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('Secure Message').getRecordTypeId();
	// MCF UI: princmr - Determine if user is guest for custom base template
	@AuraEnabled
	public static customMCF_Data getUserInfo() {
		Boolean isGuestUser = GC_Utility.isGuestUser();
		Boolean isDealerUser = GC_Utility.isDealerPortalUser();
		Boolean isInternalUser = GC_Utility.isInternalPortalUser();
		Boolean isVendorUser = GC_Utility.isVendorPortalUser();
				
		customMCF_Data userData = new customMCF_Data(isGuestUser, isDealerUser, isInternalUser, isVendorUser);
		return userData;
	}
	//<!--START of US-177847 Bell Icon Count By Pratyu-->
	//fetch ID of current user and storing the contact ID in another var, and doing aggregate  query for SMC obj where read_c is false and that will be count of unread emails.
	@AuraEnabled
	public static Integer getUnReadMailCount(){
		Integer totalUnreadMail;
		User us=[select id,ContactId from user where id=:userinfo.getUserId()];
		Id conId=us.ContactId;
		
		TA_Country__c countrySetting = [select GC_Customer_User_Message_Retention_Days__c
		from TA_Country__c
		where Country_Code__c = : GC_Utility.currentUserCountry limit 1];
			
		Integer retentionDays = 30;
		if (countrySetting != null && countrySetting.GC_Customer_User_Message_Retention_Days__c != null) {
			retentionDays = countrySetting.GC_Customer_User_Message_Retention_Days__c.intValue();
		}

		Date cutoffDate = Date.today().addDays(-retentionDays);

		Integer unreadMessageCount = [SELECT COUNT()
									FROM MCF_Secure_Message_Center__c
									WHERE Contact__c = :conId
									AND Read__c = false
									AND Date_and_Time_Sent_to_Inbox__c >= :cutoffDate
									AND RecordTypeId =: parentSMCRecordTypeId];

		return unreadMessageCount;
	}
	//<!--END of US-177847 By Pratyu-->
		
	@AuraEnabled
	public static Boolean isMessageCenterEnabled(){
		TA_Country__c countryData = GC_Utility.getCountrySettings();
		if(countryData != null && countryData.GC_Enable_Secure_Message_Center__c != null){
			return countryData.GC_Enable_Secure_Message_Center__c;
		}
		return false; 
	}   
		
	public class customMCF_Data {
		
		@AuraEnabled
		public Boolean isGuestUser {get;set;}
		@AuraEnabled
		public Boolean isDealerUser {get;set;}
		@AuraEnabled
		public Boolean isInternalUser {get;set;}
		@AuraEnabled
		public Boolean isVendorUser {get;set;}

		public customMCF_Data(Boolean isGuestUser, Boolean isDealerUser, Boolean isInternalUser, Boolean isVendorUser){
			this.isGuestUser = isGuestUser;
			this.isDealerUser = isDealerUser;
			this.isInternalUser = isInternalUser;
			this.isVendorUser = isVendorUser;
		}
	}
}