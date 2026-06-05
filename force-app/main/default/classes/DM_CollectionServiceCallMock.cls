@isTest
global with sharing class DM_CollectionServiceCallMock implements WebServiceMock{
	global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
		String requestName, String responseNS, String responseName, String responseType)
	{
		salesforcewebserviceSalesforcerequest.getCollectionLetterResponse_element responseElement = 
			new salesforcewebserviceSalesforcerequest.getCollectionLetterResponse_element();
		responseElement.DocumentResponse = 'test response';
		response.put('response_x', responseElement); 
	}
}