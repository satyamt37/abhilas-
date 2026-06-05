@isTest
global with sharing class SB_CreditServiceCallMock implements WebServiceMock{
	global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
		String requestName, String responseNS, String responseName, String responseType)
	{
		salesforcewebserviceSalesforcerequest.getCreditLetterResponse_element responseElement = 
			new salesforcewebserviceSalesforcerequest.getCreditLetterResponse_element();
		responseElement.DocumentResponse = 'test response';
		response.put('response_x', responseElement); 
	}
	
}