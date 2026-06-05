@isTest
private class GC_Home_WelcomeMessage_Controller_Test {
	
    static testMethod void testUserValue(){
		GC_Home_WelcomeMessage_Controller.uservalue();
	}
    static testMethod void testGetReactivateusrDate(){
        
         User internalUser = new User();
        internalUser.Username = ' internalUser@cat.com';
        internalUser.Email = 'internalUser@cat.com';
                internalUser.FederationIdentifier = 'internalUser@cat.com';
                internalUser.FirstName = 'Standard';
                internalUser.LastName = 'User';
                internalUser.Alias = 'stdtestt';
                internalUser.CommunityNickname = 'internalUser@cat.com';
                internalUser.ProfileID = [Select id from Profile WHERE Name = 'OEBS Standard Users' limit 1].id;
                internalUser.FPD_Division__c = 'FPD';
                internalUser.LocaleSidKey = 'zh_CN';
                internalUser.LanguageLocaleKey = 'zh_CN';
                internalUser.TimeZoneSidKey = 'America/Los_Angeles';
                internalUser.EmailEncodingKey='UTF-8';
                internalUser.Country__c = 'United States';
                internalUser.Portal_Country__c ='US';
                internalUser.Portal_Locale__c ='en_US';
        internalUser.GC_Requested_Delete_MyAccount_Date__c = Date.today();
        insert internalUser;

        System.runAs(internalUser) {
			GC_Home_WelcomeMessage_Controller.getReactivateusrDate();
        }
	}
}