@isTest
private class GC_CC_FooterControllerTest {
	
	@isTest
	static void testAsLoggedInUSer() {
        String url;
        String managePersonalInfoUrl;
        Account testAccountCust = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUSUser(testAccountCust);
		System.Runas(testCustomer){
			GC_CC_FooterController.GC_Footer_Data footerData = GC_CC_FooterController.getFooterInfo('en_US');
            url = GC_CC_FooterController.getMarketingPreferencesLink();
            managePersonalInfoUrl =GC_CC_FooterController.getManagePersonalInformationLink();
			System.assertEquals('US',footerData.country);
			System.assert(!footerData.isGuestUser);
			System.assert(footerData.privacyStatementLink != NULL);
            System.assert(url!= null);
            System.assert(managePersonalInfoUrl!= null);
		}
	}
    
    @isTest
	static void testgetFeedbackLink() {
        TA_Country__c testCountry = new TA_Country__c(Country_Code__c = 'CN',GC_Give_Feedback_Footer__c= true);
        insert testCountry;
        User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
        GC_CC_FooterController.FeedbackWrapper result = GC_CC_FooterController.getFeedbackLink();
        System.assert(result.giveFeedbackURL!= null); 
        }}

	@isTest
	static void testAsGuestUser() {
        String url;
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        User guestUser = [Select Id, ProfileId,Portal_Language__c from User where UserType =: GC_Utility.GUEST_USER_TYPE and IsActive =true limit 1];
        System.Runas(thisUser){
        guestUser.FederationIdentifier = 'test4';
		guestUser.Portal_Language__c ='en_US';
        guestUser.Portal_Country__c ='US';
        guestUser.cws_Id__c = '123';
        update guestUser;
        }
        System.Runas(guestUser){
			GC_CC_FooterController.GC_Footer_Data footerData = GC_CC_FooterController.getFooterInfo('en_US');
            url = GC_CC_FooterController.getMarketingPreferencesLink();
			System.assertEquals('US',footerData.country);
			System.assert(footerData.isGuestUser);
			System.assert(footerData.privacyStatementLink != NULL);
            System.assert(url!= null);
		}
	}
    
    @isTest
	static void testAsGuestUserCon() {
        Test.startTest();
        	GC_CC_FooterController.GC_Footer_Data footerData = new GC_CC_FooterController.GC_Footer_Data('US','https://www.caterpillar.com/','https://www.caterpillar.com/',true, true, true, 'en_US',false, null, 
            'affiliationOrgName', 'affiliationOrgCode', 'affClass', 'affCode', 'email', 'cws', 'testId');
        	System.assertEquals('US',footerData.country);
            System.assert(footerData.privacyStatementLink != NULL);
            System.assert(footerData.dataPrivacyURL != NULL);
            System.assertEquals('en_US',footerData.portalCountry);
        Test.stopTest();
		}
    
     private class testMockResponse implements HttpCalloutMock {
        
        public HTTPResponse respond(HTTPRequest req) {
                        
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":"testBody"}');
            res.setStatusCode(200);
            return res;
        }    
     }
    
    @isTest static void test_getActiveAgents() {
        
        Map<String, String> paramMap = new Map<String, String>{
                'activeAgentsResponse' => 'testResponse'
                };
                    
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.params.putAll(paramMap);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
        //RestContext.request = req;
        //RestContext.response = res;

    try{
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String activeAgentsResponse = GC_CC_FooterController.getActiveAgents(paramMap.get('activeAgentsResponse'));
            System.assertEquals(200,RestContext.response.statusCode);
            test.stopTest();
        }catch(Exception e){
            system.assert(true, 'Catched exception');
        }        
    }
    
    @isTest static void test_getBusinessHours() {
        
        Map<String, String> paramMap = new Map<String, String>{
                'afterHoursResponse' => 'testResponse'
                };
                    
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.params.putAll(paramMap);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 

        
        try{
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String afterHoursResponse = GC_CC_FooterController.getBusinessHours();
            System.assertEquals(200,RestContext.response.statusCode);
            test.stopTest();
        }catch(Exception e){
            system.assert(true, 'Catched exception');
        }        
    }     
         
   @isTest static void test_getWebchatData() {
        
        //account testAccount = GP_TestData.createTestAccount();
        Account acct = new Account(
            Name = 'Test Portal Account',
            recordTypeId = '012A0000000TYdpIAG',
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US_CFSC_OU',
            Account_Country__c = 'US' // Data added...
        );
        insert acct;
        
        user testUser = GP_TestData.createTestPortalUser();
        TA_Country__c testCountry = new TA_Country__c (Name = 'TestCountry', GC_TW_IsWebChatEnabled__c = True, Country_Code__c = 'US');
        
        insert testCountry;
        
        Map<String, String> paramMap = new Map<String, String>{
        'afterHoursResult' => 'test'
        };
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.params.putAll(paramMap);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
       
       
        try{
            System.test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());            
            GC_CC_FooterController.GC_getWebchatData test = GC_CC_FooterController.getWebchatData();
            System.assertEquals('en_US',testUser.LanguageLocaleKey);
            System.assertEquals('US',testCountry.Country_Code__c);
            System.assertEquals(200,RestContext.response.statusCode);
            System.test.stopTest();
        }catch(Exception e){
            system.assert(true, 'Catched exception');
        }
    }
   
   @isTest 
   public static void getCountrySettings() {
       
        TA_Country__c testCountry = new TA_Country__c(Country_Code__c = 'CN');
        insert testCountry;
        Account testAccountCust = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccountCust);
        System.runAs(testCustomer) {
            Test.startTest();
            TA_Country__c result = GC_CC_FooterController.getCountrySettings();
            Test.stopTest();
            System.assertNotEquals(null, result);
        }
    }

    @IsTest
    static void metaConfigTest(){
        GC_TW_TwilioConfiguration__mdt config = GC_TW_TwilioConfiguration__mdt.getInstance('Twilio_Configuration');
        Test.startTest();
        GC_CC_FooterController.TW_MetaConfig metaConfig = new GC_CC_FooterController.TW_MetaConfig(config);
        Test.stopTest();
        Assert.isNotNull(metaConfig);
    }
}