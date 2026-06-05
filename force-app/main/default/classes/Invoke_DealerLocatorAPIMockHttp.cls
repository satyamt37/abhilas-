@isTest
global class Invoke_DealerLocatorAPIMockHttp implements HttpCalloutMock {
	global static final String SUCCESS_RESPONSE1 = '[{"countryCode":"US","dealerCode":"B291","dealerId":162,"dealerLocationId":11817,"dealerLocationName":"GRAND RAPIDS","dealerName":"Michigan CAT (USA)","distance":0.018210449899556853,"inCountry":true,"inTerritory":true,"isSubDealer":false,"latitude":42.820237,"locationEmail":"info@michigancat.com","locationPhone":"1  (616)  827-8000","locationWebSite":"www.michigancat.com","longitude":-85.667798,"parentDealerCode":"B290","siteAddress":"7700 CATERPILLAR CT SW","siteAddress1":null,"siteCity":"GRAND RAPIDS","siteCountry":"United States of America","sitePostal":"49548-7203","siteState":"MICHIGAN","stores":[{"dealerCode":"B291","legalName":"Michigan Tractor","marketingName":"Michigan CAT","phoneNumbers":[{"phoneNumber":"1 616 827-7700","phoneNumberType":"FAX","phoneNumberTypeId":1},{"phoneNumber":"1 616 827-8000","phoneNumberType":"GENERAL INFO","phoneNumberTypeId":2}],"productDivisionId":1,"productDivisionType":"Machines","services":[{"serviceId":1,"serviceDesc":"Sales of New"}],"storeHoursFri":"0700 - 1730","storeHoursMon":"0700 - 1730","storeHoursSat":"0700 - 1200","storeHoursSun":"","storeHoursThu":"0700 - 1730","storeHoursTue":"0700 - 1730","storeHoursWed":"0700 - 1730"}],"territoryId":162,"topDealerCode":"B270","type":"Branch","ziftId":"B290"}]';
	global static final String SUCCESS_RESPONSE2 = '{ "encryptedString": "/DY0smaf+eqmiSBHuHVJHw==","dealerCode":"/DY0smaf+eqmiSBHuHVJHw==","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==", "decryptedString": "M610", "status": "Success" }';
    global static final String SUCCESS_RESPONSE4 ='[{"countryCode":"US","dealerCode":"H377","dealerId":185,"dealerLocationId":10849,"dealerLocationName":"SANTA ROSA","dealerName":"PETERSON CAT (USA, CA)","distance":9.690817570807733,"inCountry":true,"inTerritory":true,"isSubDealer":false,"latitude":38.50842,"locationEmail":"MARKETING@PETERSONCAT.COM","locationPhone":"1  (707)  576-1616","locationWebSite":"WWW.PETERSONCAT.COM","longitude":-122.786326,"parentDealerCode":"H370","siteAddress":"3710 REGIONAL PKWY","siteAddress1":null,"siteCity":"SANTA ROSA","siteCountry":"United States of America","sitePostal":"95403-8241","siteState":"CALIFORNIA","stores":[{"dealerCode":"H377","legalName":"Peterson Tractor Company","marketingName":"PETERSON CAT","phoneNumbers":[{"phoneNumber":"1 707 576-0741","phoneNumberType":"FAX","phoneNumberTypeId":1},{"phoneNumber":"1 707 576-1616","phoneNumberType":"GENERAL INFO","phoneNumberTypeId":2}],"productDivisionId":1,"productDivisionType":"Machines","services":[{"serviceId":1,"serviceDesc":"Sales of New"}],"storeHoursFri":"0800 - 1700","storeHoursMon":"0800 - 1700","storeHoursSat":"","storeHoursSun":"","storeHoursThu":"0800 - 1700","storeHoursTue":"0800 - 1700","storeHoursWed":"0800 - 1700"}],"territoryId":185,"topDealerCode":"H300","type":"Branch","ziftId":"H300"}]';
    public String response;

	global Invoke_DealerLocatorAPIMockHttp(){
		response = SUCCESS_RESPONSE1;
	}

	global Invoke_DealerLocatorAPIMockHttp(String responseVal){
		this.response = responseVal;
	}

	global HTTPResponse respond(HTTPRequest req) {
		// Optionally, only send a mock response for a specific endpoint
		// and method.

		// Create a fake response
		HttpResponse res = new HttpResponse();
		res.setHeader('Content-Type', 'application/json');

			res.setBody(response);
        
		res.setStatusCode(200);
		return res;
	}
    global HTTPResponse respondFTP(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(response);
        res.setStatusCode(200);
        return res;
    }
}