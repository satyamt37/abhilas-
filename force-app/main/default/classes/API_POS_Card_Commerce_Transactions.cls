@RestResource(urlMapping='/catCard/transactions')
global class API_POS_Card_Commerce_Transactions {
    @httpPatch
    global static void run() {
        //API_POS_AccountSearchHandler.handle(RestContext.request, RestContext.response, false);
        //system.debug('**URI**'+RestContext.request.requestURI);
        API_POS_Card_TransactionsPatchHandler.handle(RestContext.request, RestContext.response);
    }
}