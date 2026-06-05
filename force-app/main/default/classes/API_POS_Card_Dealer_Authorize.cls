@RestResource(urlMapping='/catCard/dealer/authorize')
global class API_POS_Card_Dealer_Authorize {
    @httpPost
    global static void run() {
        API_POS_Card_Dealer_AuthorizeHandler.handleDealerSearchRequest(RestContext.request, RestContext.response);
    }
}