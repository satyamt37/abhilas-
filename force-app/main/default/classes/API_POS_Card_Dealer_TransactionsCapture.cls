@RestResource(urlMapping='/catCard/dealer/transactions/capture')
global class API_POS_Card_Dealer_TransactionsCapture {
    @httpPost
    global static void run() {
        API_POS_Card_TransactionsCaptureHandler.handleDealerRequest(RestContext.request, RestContext.response);
        //system.debug('**URI**'+RestContext.request.requestURI);
        //API_POS_Utility.dummyResponse(RestContext.request, RestContext.response);
    }

}