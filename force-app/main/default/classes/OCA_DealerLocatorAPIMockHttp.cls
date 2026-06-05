@isTest
global class OCA_DealerLocatorAPIMockHttp implements HttpCalloutMock {
    // v4 format: {"locations": [{address: {...}, dealerLocationId, territoryName, ...}]}
    global static final String SUCCESS_RESPONSE1 = '{"locations":[{"dealerLocationId":13238,"territoryName":"FINNING CAT","dealerCode":"M610","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==","locationDealerCode":"M610","distance":1.11,"phone":"44 1543 461461","address":{"countryCode":"GB","streetAddress1":"WATLING STREET","streetAddress2":null,"city":"Cannock","country":"United Kingdom","postalCode":"WS11 1TE","state":"England"},"geometry":{"type":"Point","coordinates":[-2.039198,52.677026]}},{"dealerLocationId":15206,"territoryName":"FINNING CAT","dealerCode":"mmDiVbil4a7CsJTd6VyALg==","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==","locationDealerCode":"mmDiVbil4a7CsJTd6VyALg==","distance":1.18,"phone":"44 1543 465199","address":{"countryCode":"GB","streetAddress1":"Watling Street","streetAddress2":null,"city":"Cannock","country":"United Kingdom","postalCode":"WS11 1SL","state":"England"},"geometry":{"type":"Point","coordinates":[-2.015629,52.676586]}},{"dealerLocationId":13281,"territoryName":"FINNING CAT","dealerCode":"C0bitpFQB/S+OFqSZ/pIBw==","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==","locationDealerCode":"C0bitpFQB/S+OFqSZ/pIBw==","distance":40.38,"phone":"44 1606 594311","address":{"countryCode":"GB","streetAddress1":"WINSFORD INDUSTRIAL ESTATE","streetAddress2":null,"city":"Winsford","country":"United Kingdom","postalCode":"CW7 3QE","state":"England"},"geometry":{"type":"Point","coordinates":[-2.5304,53.191844]}},{"dealerLocationId":13285,"territoryName":"FINNING CAT","dealerCode":"DLgst1F/hAXpdao7VOXhbg==","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==","locationDealerCode":"DLgst1F/hAXpdao7VOXhbg==","distance":44.33,"phone":"44 1246 541541","address":{"countryCode":"GB","streetAddress1":"BRITANNIA ROAD","streetAddress2":null,"city":"Chesterfield","country":"United Kingdom","postalCode":"S40 2TZ","state":"England"},"geometry":{"type":"Point","coordinates":[-1.422058,53.21913]}},{"dealerLocationId":13229,"territoryName":"FINNING CAT","dealerCode":"2lpdTNxakT598B9o/gx1Fw==","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==","locationDealerCode":"2lpdTNxakT598B9o/gx1Fw==","distance":73.92,"phone":"44 01733 334664","address":{"countryCode":"GB","streetAddress1":"2 STURROCK WAY OFF BRETTON WAY","streetAddress2":null,"city":"Peterborough","country":"United Kingdom","postalCode":"PE3 8","state":"England"},"geometry":{"type":"Point","coordinates":[-0.2719,52.59885]}}]}';
	global static final String SUCCESS_RESPONSE2 = '{ "encryptedString": "/DY0smaf+eqmiSBHuHVJHw==","dealerCode":"/DY0smaf+eqmiSBHuHVJHw==","parentDealerCode":"/DY0smaf+eqmiSBHuHVJHw==", "decryptedString": "M610", "status": "Success" }';
	public String response;

	global OCA_DealerLocatorAPIMockHttp(){
		response = SUCCESS_RESPONSE1;
	}

	global OCA_DealerLocatorAPIMockHttp(String responseVal){
		this.response = responseVal;
	}

	global HTTPResponse respond(HTTPRequest req) {
		HttpResponse res = new HttpResponse();
		res.setHeader('Content-Type', 'application/json');
        if(req.getEndpoint().startsWith('callout:DealerLocator')){
            res.setBody(response);
        }else{
            res.setBody(SUCCESS_RESPONSE1);
        }
		res.setStatusCode(200);
		return res;
	}
}