@isTest
global with sharing class CS_SF2CS_WebserviceMock implements WebServiceMock{
	global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
		String requestName, String responseNS, String responseName, String responseType)
	{
		system.debug('stub: ' + stub);
		system.debug('request: ' + request);
		system.debug('request name: ' + requestName);
		CS_SF2CS_WSDL.buildTransactionResponse_element responseElement = 
			new CS_SF2CS_WSDL.buildTransactionResponse_element();
		responseElement.sfdcOpportunityId = 'test Id';
		response.put('response_x', responseElement); 
	}
}