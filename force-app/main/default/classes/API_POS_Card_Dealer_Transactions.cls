@RestResource(urlMapping='/catCard/dealer/transactions')
global class API_POS_Card_Dealer_Transactions {
    @httpGet
    global static void run() {
        API_POS_Card_Dealer_TransactionsHandler.handle(RestContext.request, RestContext.response);
    }
    @httpPatch
    global static void runPatch() {
        API_POS_Card_TransactionsPatchHandler.handle(RestContext.request, RestContext.response);
    }
}