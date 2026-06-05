@isTest
global with sharing class SB_CaseServiceCallMock implements WebServiceMock{
	global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
		String requestName, String responseNS, String responseName, String responseType)
	{
		salesforcewebserviceSalesforcerequest.getCaseLetterResponse_element responseElement = 
			new salesforcewebserviceSalesforcerequest.getCaseLetterResponse_element();
		responseElement.DocumentResponse = 'test response';
		response.put('response_x', responseElement); 
	}
	
}