@RestResource(urlMapping='/catCredits/accounts/search')
global with sharing class API_POS_Credit_Commerce_AccountSearch {
	 @HttpPost
    global static void run() {
        API_POS_AccountSearchHandler.handle(RestContext.request, RestContext.response);
        system.debug('**URI**'+RestContext.request.requestURI);
    }
}