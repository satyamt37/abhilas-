/**
 * @author  dbacher, salesforce.com
 * @date    10/2/18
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
 * 10/2/18      dbacher     
 */

@isTest
private class GC_ExceptionControllerTest {

	static testMethod void testBehavior() {
		insert new GP_Properties__c(name = 'Send Exception Emails', checkbox_value__c = true);
		insert new GP_Properties__c(name = 'Global_Registeration_URL', Long_Value__c = 'test');
		insert new Admin_Setting__c(name = 'Global_Registeration_URL', text_value__c='test');
		GP_TestData.addLVLSettingsForTests();
		GC_TestUtil.createGPProperties();
		//GC_TestUtil.createTestDataCountry();
		GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
				Name = 'United States',
				GP_Country_Code__c = 'US',
				GP_Contact_Info__c = '1-800-555-5555'
		);
		insert countrySetting;
        
        TA_Country__c countryUS = new TA_Country__c(
            name = 'US',
            Country_Code__c = 'US',
            GP_SupportPhone__c = '1-800-222-5555'
        );
        insert countryUS;

		Account testAccount = new Account(Name = 'test account');
		insert testAccount;

		Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Portal Manager Overage' LIMIT 1];

		Contact testContact1 = new Contact(LastName = 'Test1', AccountId = testAccount.Id);
		insert new List<Contact>{testContact1};

		//Create user
		User testUser1 = new User(
				Username = System.now().millisecond() + 'test12345@test.com',
				ContactId = testContact1.Id,
				ProfileId = p.Id,
				Alias = 'test123',
				Email = 'test12345@test.com',
				EmailEncodingKey = 'UTF-8',
				LastName = 'McTesty1',
				CommunityNickname = 'test12345',
				TimeZoneSidKey = 'America/Los_Angeles',
				LocaleSidKey = 'en_US',
				LanguageLocaleKey = 'en_US',
				Portal_Country__c = 'US',
				Portal_Locale__c = 'en_US',
				Country__c = 'US'
		);
		insert new List<User>{testUser1};

		Test.startTest();
		System.runAs(testUser1){
			System.assertEquals(false, GC_ExceptionController.isInternalUser());
			//System.assertEquals('1-800-222-5555', GC_ExceptionController.getTelephoneNumber());
			GC_ExceptionController.sendEmail('pageName');
            /*PageReference pageRef = Page.GP_Exception;
            Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
            pageRef.setCookies(new Cookie[]{localeCookie});
            Test.setCurrentPage(pageRef);
            System.assertNotequals(null,GC_Utility.getLocale());
            System.assertnotequals(null,GC_Utility.getBrowserLanguageLocale());*/
		}
		Test.stopTest();
	}
    
    static testMethod void testBehavior2() {
        PageReference pageRef = Page.GP_Exception;
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
        pageRef.setCookies(new Cookie[]{localeCookie});
        Test.setCurrentPage(pageRef);
        System.assertNotequals(null,GC_Utility.getLocale());
        GC_Utility.getBrowserLanguageLocale();
    }
    
    static testMethod void getSupportPhoneNumberTest(){
		string phoneNumber;
        phoneNumber = GC_ExceptionController.getSupportPhoneNumber('en_US');
        
        Test.startTest();
        try{            
            System.assertEquals(null, phoneNumber);
        }catch (Exception e) {
            System.debug(e.getMessage());
        }
		Test.stopTest();
    }
}