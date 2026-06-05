@isTest
global with sharing class SB_ContractServiceCallMock implements WebServiceMock{
	global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
		String requestName, String responseNS, String responseName, String responseType)
	{
		salesforcewebserviceSalesforcerequest.getContractLetterResponse_element responseElement = 
			new salesforcewebserviceSalesforcerequest.getContractLetterResponse_element();
		responseElement.DocumentResponse = 'test response';
		response.put('response_x', responseElement); 
	}
	
}