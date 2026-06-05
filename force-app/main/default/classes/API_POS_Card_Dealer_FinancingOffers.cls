@RestResource(urlMapping='/catCard/dealer/financingOffers')
global class API_POS_Card_Dealer_FinancingOffers {
    @httpGet
    global static void run() {
        API_POS_Card_FinancingOffersHandler.handle(RestContext.request, RestContext.response);
    }
}