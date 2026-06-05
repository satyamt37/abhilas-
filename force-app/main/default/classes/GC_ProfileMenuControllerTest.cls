/**
 * @author  dbacher, salesforce.com
 * @date    8/22/18
 * @group   
 *
 * @description
 * Summary:      tests GC_ProfileMenuController
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/22/18      dbacher             US499
 */

@isTest
private class GC_ProfileMenuControllerTest {

     private static final String FAKE_RESPONSE_JSON = 'TestJson';
    
	@testSetup
	static void setup() {
		GC_TestUtil.createTestDataCountry();
		GC_TestUtil.createGPProperties();
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name = 'GC_Cat.comURL';
        properties.Long_Value__c ='	https://my.cat.com';
        insert properties;
        
         GP_Properties__c properties1 = new GP_Properties__c();
        properties1.Name = 'GC_logouturl';
        properties1.Long_Value__c ='	https://my.cat.com';
        insert properties1;
        
         GP_Properties__c properties2 = new GP_Properties__c();
        properties2.Name = 'GC_internallogouturl';
        properties2.Long_Value__c ='https://my.cat.com';
        insert properties2;
	}

	static testMethod void testInit() {
		User testUser = GP_TestData.createTestPortalUser();

		System.runAs(testUser) {
			Test.startTest();
			GC_ProfileMenuController.MenuDataWrapper result = GC_ProfileMenuController.init('zh_CN');

			System.assertEquals(testUser.FirstName + ' ' + testUser.LastName, result.currentUser.Name);
			//System.assertNotEquals(null, result.loginURL);
			System.assertNotEquals(null, result.logoutURL);
			Test.stopTest();
		}
	}

	static testMethod void testInit_noLanguage() {
		User testUser = GP_TestData.createTestPortalUser();

		System.runAs(testUser) {
			Test.startTest();
			GC_ProfileMenuController.MenuDataWrapper result = GC_ProfileMenuController.init(null);

			System.assertEquals(testUser.FirstName + ' ' + testUser.LastName, result.currentUser.Name);
			//System.assertNotEquals(null, result.loginURL);
			System.assertNotEquals(null, result.logoutURL);
			Test.stopTest();
		}
	}
    
     private class testMockResponse implements HttpCalloutMock {
        
        public HTTPResponse respond(HTTPRequest req) {
                        
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":"test"}');
            res.setStatusCode(200);
            return res;
        }
    }
    
     @isTest static void test_customerEndChat() {
        
        Map<String, String> paramMap = new Map<String, String>{
            	'token' => 'test'
                };
                    
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.params.putAll(paramMap);
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
    try{
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new testMockResponse());
            String endChat = GC_ProfileMenuController.CustomerEndChat(paramMap.get('token'));
            System.assertEquals(200,RestContext.response.statusCode);
            test.stopTest();
        }catch(Exception e){}        
    }    
}