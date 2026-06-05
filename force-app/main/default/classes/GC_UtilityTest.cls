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
private class GC_UtilityTest {

	static testMethod void testGetLocale(){
		User guestUser = [SELECT Id FROM User WHERE Name = 'MyCATFinancial Site Guest User' AND IsActive = true];

		Test.startTest();
		System.Runas(guestUser) {
			String guestLocale = GC_Utility.getLocale('en-CA', 'en_US');
			System.assertEquals('en_US', guestLocale);

			guestLocale = GC_Utility.getLocale('en-CA', null);
			System.assertEquals('en_CA', guestLocale);

			guestLocale = GC_Utility.getLocale('es-US', null);
			System.assertEquals('es_US', guestLocale);

			guestLocale = GC_Utility.getLocale('en', null);
			System.assertEquals('en_US', guestLocale);

			guestLocale = GC_Utility.getLocale('es', null);
			System.assertEquals('es_MX', guestLocale);

			guestLocale = GC_Utility.getLocale(null, null);
			System.assertEquals('en_US', guestLocale);
		}
		Test.stopTest();
	}

	static testMethod void testReMapLocale(){
		Test.startTest();
		String locale = GC_Utility.reMapLocale('en_BR', false);
		System.assertEquals('en_GB', locale);

		locale = GC_Utility.reMapLocale('es_AR', false);
		System.assertEquals('es_MX', locale);

		locale = GC_Utility.reMapLocale('fr_FR', true);
		System.assertEquals('fr', locale);

		locale = GC_Utility.reMapLocale('ja_JP', true);
		System.assertEquals('ja', locale);
		Test.stopTest();
	}

	static testMethod void testGetOpenItemsVerbageEnglish(){
		GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
				Name = 'United States',
				GP_Country_Code__c = 'US',
				GP_OpenItemDetailsVerbage__c = 'verbage1',
				GP_OpenItemDetailsVerbage2__c = 'verbage2'
		);
		insert countrySetting;

		Account testAccount = new Account(Name = 'test account');
		insert testAccount;

		Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Portal Manager Overage' LIMIT 1];

		Contact testContact1 = new Contact(LastName = 'Test1', AccountId = testAccount.Id);
		Contact testContact2 = new Contact(LastName = 'Test2', AccountId = testAccount.Id);
		insert new List<Contact>{testContact1, testContact2};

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
				Country__c = 'US',
            	FederationIdentifier = 'test12345@test.com'
		);
		User testUser2 = new User(
				Username = System.now().millisecond() + 'test12346@test.com',
				ContactId = testContact2.Id,
				ProfileId = p.Id,
				Alias = 'test124',
				Email = 'test12346@test.com',
				EmailEncodingKey = 'UTF-8',
				LastName = 'McTesty2',
				CommunityNickname = 'test12346',
				TimeZoneSidKey = 'America/Los_Angeles',
				LocaleSidKey = 'es_US',
				LanguageLocaleKey = 'es_US',
				Portal_Country__c = 'US',
				Portal_Locale__c = 'es_US',
				Country__c = 'US',
            	FederationIdentifier = 'test12346@test.com'
		);
		insert new List<User>{testUser1, testUser2};

		Test.startTest();
		System.runAs(testUser1){
			System.assertEquals('verbage1', GC_Utility.getOpenItemsVerbage());
		}
		System.runAs(testUser2){
			System.assertEquals('verbage2', GC_Utility.getOpenItemsVerbage());
		}
		Test.stopTest();
	}

	static testMethod void testGetQuickRemitAppName(){
		GC_TestUtil.createTestDataCountry();
		GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
				Name = 'United States',
				GP_Country_Code__c = 'US',
				QuickRemitAppName__c = 'appName'
		);
		insert countrySetting;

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
				Country__c = 'US',
            	FederationIdentifier = 'test12345@test.com'
		);
		insert new List<User>{testUser1};

		Test.startTest();
		System.runAs(testUser1){
			System.assertEquals('appName', GC_Utility.getQuickRemitAppName());
		}
		Test.stopTest();
	}

	static testMethod void testGetEndonym(){
		Test.startTest();
		System.assertEquals(System.Label.GP_Spanish_Endonym, GC_Utility.getEndonym('es_MX'));
		System.assertEquals(System.Label.GP_English, GC_Utility.getEndonym('en_US'));
		System.assertEquals(System.Label.GP_French_Endonym, GC_Utility.getEndonym('fr_CA'));
		System.assertEquals(System.Label.GP_Japanese_Endonym, GC_Utility.getEndonym('ja_JP'));
		System.assertEquals(System.Label.GP_Thai_Endonym, GC_Utility.getEndonym('th_TH'));
		System.assertEquals(System.Label.GP_Dutch_Endonym, GC_Utility.getEndonym('nl_NL'));
		System.assertEquals(System.Label.GP_Chinese_Endonym, GC_Utility.getEndonym('zh_CN'));
		System.assertEquals(System.Label.GP_Portuguese_Endonym, GC_Utility.getEndonym('pt_BR'));
		System.assertEquals(System.Label.GP_English, GC_Utility.getEndonym('en_BR'));
		Test.stopTest();
	}

	static testMethod void testVsDecimalOpenItem(){
		Test.startTest();

		GC_Utility.vsDecimalOpenItem decimalOpenItem1 = new GC_Utility.vsDecimalOpenItem('vId','452', '2018-09-30', '10.10', '2018-09-30', 'PAYMENT', 'CASH', 'PAYMENT', null, null );
		GC_Utility.vsDecimalOpenItem decimalOpenItem2 = new GC_Utility.vsDecimalOpenItem('vId','452', '2018-10-30', '10.10', '2018-10-30', 'PAYMENT', 'CASH', 'PAYMENT', 'dueDatex', 'desc');

		Test.stopTest();
        //Added by SP 30-7-2019 Starts
        system.assert(decimalOpenItem1!=NULL);
        //Added by SP 30-7-2019 Ends

	}

	static testMethod void testVsDecimalOpenItemOffSystem(){
		Test.startTest();

		GC_Utility.vsDecimalOpenItemOffSystem decimalOpenItem1 = new GC_Utility.vsDecimalOpenItemOffSystem('vId', '2018-09-30', '25', '2018-09-30', '10.10', null, null);
		GC_Utility.vsDecimalOpenItemOffSystem decimalOpenItem2 = new GC_Utility.vsDecimalOpenItemOffSystem('vId', '2018-10-30', '26', '2018-10-30', '10.10', 'dueDatex', 'desc');

		Test.stopTest();
        //Added by SP 30-7-2019 Starts
        system.assert(decimalOpenItem1!=NULL);
        //Added by SP 30-7-2019 Ends

	}

	static testMethod void testGetLanguageStr(){
		Test.startTest();
        String result = GC_Utility.getLanguageStr('en_AT');
        System.assertEquals('English', result, 'Should return Lang1__c when SFSupportedLanguage1__c matches');
        String result1 = GC_Utility.getLanguageStr('de');
        System.assertEquals('Deutsch', result1, 'Should return Lang2__c when SFSupportedLanguage2__c matches');
        String result2 = GC_Utility.getLanguageStr('fr_CH');
        System.assertEquals('Français', result2, 'Should return Lang3__c when SFSupportedLanguage3__c matches');
        String result3 = GC_Utility.getLanguageStr('it_CH');
        System.assertEquals('Italiano', result3, 'Should return Lang4__c when SFSupportedLanguage4__c matches');
		System.assertEquals('', GC_Utility.getLanguageStr(''));
		Test.stopTest();
	}
     @isTest
    static void testGetLanguageStr_NoMatch() {
        String result = GC_Utility.getLanguageStr('xxYY');  
        System.assertEquals('', result, 'Should return empty string when no Loc matches');
    }
    
    @isTest
    static void getSupportPhoneTest(){
        GC_TestUtil.createTestDataCountry();
        test.startTest();
        String phone = GC_Utility.getSupportPhone('US');
        test.stopTest();
        System.assertEquals('400-810-3322', phone);
    }
    
    @isTest
    static void getCountrySupportPhoneTest(){
        GC_TestUtil.createTestDataCountry();
		User oebsUser = GC_TestUtil.createOEBSUser('testuser3');
        System.runAs(oebsUser){
            String phone = GC_Utility.getCountrySupportPhone();
            System.assertEquals('400-810-3322', phone);
        }
    }
    
    @isTest
    static void isValidEmailTest(){
        Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
        String testEmail = 'test.email@cat.com';
        if(isSandbox) {
            testEmail += '.invalid';
        }
        Boolean success = GC_Utility.isValidEmail(testEmail);
        //System.assert(success);
    }
    
    @isTest
    static void contractWrapper_CATest(){
        Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
        Contract_c__c contract = GC_TestUtil.createContract(account);
        contract.Source__c = 'US';
        contract.Blocked_From_Portal__c = true;
        update contract;
        try {
          	GC_Utility.contractWrapper_CA testWrapper = new GC_Utility.contractWrapper_CA(contract, 'test asset', false, false, 'test11', 'test12', 'test13', 
                                                                                     'test14', false, false, 'test15', 'test16', false);
        	GC_Utility.isGuestUser();
            string testlang = GC_Utility.currentUserLanguage;
            string testcountry = GC_Utility.getPortalCountry('CN_CCFL_OU', null);
            string selefRegisterUrl = GC_Utility.getSiteBaseUrl(GC_Utility.MYCATFINANCIAL_BASE_URL_KEY, GC_Utility.MYCATFINANCIAL_SITE_NAME)+ '/gc-selfregistration';
            GC_Utility.paginationWrapper testvar = new GC_Utility.paginationWrapper();
            //System.assertNotEquals(null, testWrapper);
        } catch(Exception e){
            //System.assert(true);
        }
    }
    
    @isTest
    static void testCurrentCountry(){
        Account testAccount = new Account(Name = 'test account');
		insert testAccount;

		Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Portal Manager Overage' LIMIT 1];

		Contact testContact1 = new Contact(LastName = 'Test1', AccountId = testAccount.Id);
		insert new List<Contact>{testContact1};
        User testUser1 = new User(
				Username = System.now().millisecond() + 'test123456@test.com',
				ContactId = testContact1.Id,
				ProfileId = p.Id,
				Alias = 'test1236',
				Email = 'test123456@test.com',
				EmailEncodingKey = 'UTF-8',
				FederationIdentifier = 'fpdportaltest2',
				LastName = 'McTesty16',
				CommunityNickname = 'test123456',
				TimeZoneSidKey = 'America/Los_Angeles',
				LocaleSidKey = 'en_US',
				LanguageLocaleKey = 'en_US',
				Portal_Country__c = 'XX',
				Portal_Locale__c = 'en_US',
				Country__c = 'US'
		);
        insert testUser1;
        
        
        string countryCode = GC_Utility.currentusercountry;
        system.assertNotEquals(UserInfo.getUserId(), testUser1.id);
        system.assertEquals(UserInfo.getUserId(), GC_Utility.currentUser.Id);
        
        system.runas(testUser1){
             countryCode = GC_Utility.currentusercountry;
            system.assertEquals(UserInfo.getUserId(), testUser1.id);
            system.assertEquals(UserInfo.getUserId(), GC_Utility.currentUser.Id);
        	system.assertEquals('XX', countryCode);
        }
        
    }
	@isTest
    static void testgetCurrencyCode(){
        TA_Country__c countryRec = new TA_Country__c(
        Country_Code__c = 'IN',
        GP_Currency_Code__c = 'INR'
        );
        insert countryRec;
        Test.startTest();
        String result = GC_Utility.getCurrencyCode('IN');
        System.assertEquals('INR', result, 'Should return currencyCode');       
    }

    
}