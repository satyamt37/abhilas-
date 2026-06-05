@isTest
global class GP_MockHttpResponseGeneratorCreateCWS implements HttpCalloutMock {

	global static final String SUCCESS_RESPONSE = '{ "CatRecId": "QPT-30006B64", "CatAffiliation1": "0001", "CatAffiliatedOrganizationalCode": "0002", "RESPONSE_CODE": "GPD-300000","RESPONSE_MESSAGE":"SUCCESS", "RESPONSE_SEVERITY": "INFO" }';
	global static final String FAILURE_RESPONSE = '{ "CatRecId": "QPT-30006B64", "RESPONSE_CODE": "GPD-300000","RESPONSE_MESSAGE":"ERROR", "RESPONSE_SEVERITY": "INFO" }';
    global static final String DEALER_SUCCESS_RESPONSE = '{ "CatRecId": "QPT-30006B64", "CatAffiliation": "0001", "CatAffiliatedOrganizationalCode": "0002", "federationId": "0003","RESPONSE_CODE": "GPD-300000","RESPONSE_MESSAGE":"SUCCESS", "RESPONSE_SEVERITY": "INFO" }';
	global static final String CATCARD_SUCCESS_RESPONSE = '{ "CatRecId": "QPT-30006B64", "CatAffiliation": "0001","RESPONSE_CODE": "GPD-300000","RESPONSE_MESSAGE":"SUCCESS", "RESPONSE_SEVERITY": "INFO" }';

    public String response;

	global GP_MockHttpResponseGeneratorCreateCWS(){
		response = SUCCESS_RESPONSE;
	}

	global GP_MockHttpResponseGeneratorCreateCWS(String responseVal){
		this.response = responseVal;
	}

	global HTTPResponse respond(HTTPRequest req) {
		// Optionally, only send a mock response for a specific endpoint
		// and method.

		// Create a fake response
		HttpResponse res = new HttpResponse();
		res.setHeader('Content-Type', 'application/json');
		res.setBody(response);

		//res.setBody('{ "CatRecId": "QPT-30006B64","CatAffiliation": "E-Customer", "Country": "IN", "FirstName": "Saravanan", "LastName": "E", "Email": "ezhumalai_saravanan@cat.com", "RESPONSE_CODE": "GPD-300000","RESPONSE_MESSAGE": "SUCCESS", "RESPONSE_SEVERITY": "INFO" }');
		res.setStatusCode(200);
		return res;

	}
}