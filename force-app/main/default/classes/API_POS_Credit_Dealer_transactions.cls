@RestResource(urlMapping='/catCredits/dealer/transactions')
global class API_POS_Credit_Dealer_transactions {
	@Httpget
    global static void run() {
        API_POS_TransactionsHandler.handle(RestContext.request, RestContext.response);
    }
}