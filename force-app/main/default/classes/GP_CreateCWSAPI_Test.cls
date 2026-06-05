@isTest
public class GP_CreateCWSAPI_Test {
	@testSetup
	static void setup() {
		GP_Properties__c newProperties = new GP_Properties__c();
		newProperties.name = 'GP_GetCWSUserDataAPI';
		newProperties.long_value__c = 'https://google.com';
		insert newProperties;

		GP_Properties__c newProperties1 = new GP_Properties__c();
		newProperties1.name = 'GP_CreateCWSAPI';
		newProperties1.long_value__c = 'https://google.com';
		insert newProperties1;

		PL_Properties__c prop6 = new PL_Properties__c();
		prop6.name = 'PL_ContentType';
		prop6.longvalue__c = 'application/x-www-form-urlencoded';
		insert prop6;
	}

	static testmethod void myFirstTestMethod() {
		Test.startTest();
		Test.setMock(HttpCalloutMock.class, new GP_MockHttpResponseGeneratorCreateCWS());

		GP_CreateCWSAPI pc = new GP_CreateCWSAPI();
		pc.CatAffiliatedOrganizationalCode = '';
		pc.CatAffiliation1 = '';
		pc.catRecId = '';
		pc.catRecId1 = '';
		pc.Country = '';
		pc.Email = '';
		pc.emailAddress = '';
		pc.FirstName = '';
		GP_CreateCWSAPI.getCWSId = '';
		GP_CreateCWSAPI.getEmail = '';
		GP_CreateCWSAPI.getFirstName = '';
		GP_CreateCWSAPI.getLastName = '';
		GP_CreateCWSAPI.getPassword = '';
		GP_CreateCWSAPI.getUserId = '';
		pc.isSuccess = 'yes';
		pc.isValidEmail();
		pc.LastName = '';
		pc.RESPONSE_MESSAGE = '';

		GP_CreateCWSAPI.jsonWrapper wrap = new GP_CreateCWSAPI.jsonWrapper();

		wrap.CWSId = '';
		wrap.LastName = '';
		wrap.FirstName = '';
		wrap.Password = '';
		wrap.Email = '';

		GP_CreateCWSAPI.jsonWrapper1 wrap1 = new GP_CreateCWSAPI.jsonWrapper1();
		wrap1.CWSId = '';

		GP_CreateCWSAPI.Response obj11 = new GP_CreateCWSAPI.Response();
		obj11.success = false;
		obj11.message = 'test data';
		obj11.salesforceUserId = 'test data';
		obj11.federationId = 'test data';

		obj11 = GP_CreateCWSAPI.getCWSCreate('cwsID', 'firstname', 'lastname', 'password', 'email');

		obj11 = GP_CreateCWSAPI.getCWSUserData('cwsID');
		Test.stopTest();
	}
}