@RestResource(urlMapping='/catCard/dealer/transactions/void')
global class API_POS_Card_Dealer_TransactionsVoid {
    @httpPost
    global static void run() {
        API_POS_Card_TransactionsVoidHandler.handle(RestContext.request, RestContext.response);
        //system.debug('**URI**'+RestContext.request.requestURI);
        //API_POS_Utility.dummyResponse(RestContext.request, RestContext.response);
    }
}