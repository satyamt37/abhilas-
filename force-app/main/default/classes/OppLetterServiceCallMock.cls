@isTest
global with sharing class OppLetterServiceCallMock implements WebServiceMock{
	global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
		String requestName, String responseNS, String responseName, String responseType)
	{
         SFWSSFrequestOppletter.OpportunityLetterResponse respElement =

           new SFWSSFrequestOppletter.OpportunityLetterResponse();

       respElement.DocumentResponse = 'Mockresponse';
		
    response.put('response_x', respElement);}}