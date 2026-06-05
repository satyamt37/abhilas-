@RestResource(urlMapping='/catCard/accounts/search')
global class API_POS_Card_Commerce_AccountSearch {
    @httpPost
    global static void run() {
        API_POS_AccountSearchCardHandler.handle(RestContext.request, RestContext.response);
        //system.debug('**URI**'+RestContext.request.requestURI);
        // API_POS_Utility.dummyResponse(RestContext.request, RestContext.response);
    }
}