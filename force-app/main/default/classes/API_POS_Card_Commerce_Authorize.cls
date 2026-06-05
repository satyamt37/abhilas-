@RestResource(urlMapping='/catCard/authorize')
global class API_POS_Card_Commerce_Authorize {
    @httpPost
    global static void run() {
        //API_POS_AccountSearchHandler.handle(RestContext.request, RestContext.response, false);
        //system.debug('**URI**'+RestContext.request.requestURI);
        //API_POS_Utility.dummyResponse(RestContext.request, RestContext.response);
        //36868
        API_POS_Card_Dealer_AuthorizeHandler.handleDealerSearchRequest(RestContext.request, RestContext.response);
    }
}