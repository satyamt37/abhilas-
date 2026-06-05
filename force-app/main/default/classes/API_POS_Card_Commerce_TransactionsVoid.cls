@RestResource(urlMapping='/catCard/transactions/void')
global class API_POS_Card_Commerce_TransactionsVoid {
    @httpPost
    global static void run() {
        //API_POS_AccountSearchHandler.handle(RestContext.request, RestContext.response, false);
        //system.debug('**URI**'+RestContext.request.requestURI);
        API_POS_Card_TransactionsVoidHandler.handle(RestContext.request, RestContext.response);
    }
}