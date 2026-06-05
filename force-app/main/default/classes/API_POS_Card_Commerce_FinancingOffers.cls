@RestResource(urlMapping='/catCard/financingOffers')
global class API_POS_Card_Commerce_FinancingOffers {
    @httpGet
    global static void run() {
        API_POS_Card_FinancingOffersHandler.handle(RestContext.request, RestContext.response);
        //system.debug('**URI**'+RestContext.request.requestURI);
        //API_POS_Utility.dummyResponse(RestContext.request, RestContext.response);
    }
}