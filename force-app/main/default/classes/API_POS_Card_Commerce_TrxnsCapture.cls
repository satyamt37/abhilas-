@RestResource(urlMapping='/catCard/transactions/capture')
global class API_POS_Card_Commerce_TrxnsCapture {
     @httpPost
    global static void run() {
        API_POS_Card_TransactionsCaptureHandler.handleDealerRequest(RestContext.request, RestContext.response);
    }


}