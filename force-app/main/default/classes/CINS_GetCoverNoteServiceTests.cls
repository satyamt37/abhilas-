@IsTest
public with sharing class CINS_GetCoverNoteServiceTests {
    @isTest
    static void testPositiveResponse(){
		String requestBody = [SELECT Id, Body FROM StaticResource WHERE Name = 'CINS_CoverNote_MockRequest' LIMIT 1].Body.toString();

		StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
		mock.setStaticResource('CINS_CoverNote_MockResponse');
		mock.setStatusCode(200);
		mock.setHeader('Content-Type', 'application/soap+xml');

		Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
		CINS_GetCoverNoteService service = new CINS_GetCoverNoteService();
		String apiResponse = service.doPost(requestBody);
		Assert.areNotEqual(null, apiResponse);
    }

	@IsTest
	static void test500Response(){
		String requestBody = [SELECT Id, Body FROM StaticResource WHERE Name = 'CINS_CoverNote_MockRequest' LIMIT 1].Body.toString();

		StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
		mock.setStaticResource('CINS_CoverNote_MockResponse');
		mock.setStatusCode(500);
		mock.setHeader('Content-Type', 'application/soap+xml');

		Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
		CINS_GetCoverNoteService service = new CINS_GetCoverNoteService();
		try {
			String apiResponse = service.doPost(requestBody);
			Assert.fail('This callout should throw an exception');
		} catch(Exception e){
			Assert.isInstanceOfType(e, CINS_GetCoverNoteService.CalloutException.class);
			Assert.areEqual('No record found for specified search criteria.', e.getMessage());
		}
	}

	@IsTest
	static void testAnyOtherResponse(){
		String requestBody = [SELECT Id, Body FROM StaticResource WHERE Name = 'CINS_CoverNote_MockRequest' LIMIT 1].Body.toString();

		StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
		mock.setStaticResource('CINS_CoverNote_MockResponse');
		mock.setStatusCode(400);
		mock.setHeader('Content-Type', 'application/soap+xml');

		Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
		CINS_GetCoverNoteService service = new CINS_GetCoverNoteService();
		try {
			String apiResponse = service.doPost(requestBody);
			Assert.fail('This callout should throw an exception');
		} catch(Exception e){
			Assert.isInstanceOfType(e, CINS_GetCoverNoteService.CalloutException.class);
			Assert.areEqual('Callout error with status code: 400', e.getMessage());
		}
	}
}