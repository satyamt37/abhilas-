@RestResource(urlMapping='/catCard/dealer/dealers')
global class API_POS_Card_Dealer_DealerSearch {
    @httpGet
    global static void run() {
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(RestContext.request, RestContext.response);
    }
}