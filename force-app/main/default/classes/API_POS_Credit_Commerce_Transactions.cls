@RestResource(urlMapping='/catCredits/transactions')
global class API_POS_Credit_Commerce_Transactions {
	@HttpPatch
    global static void run() {
        API_POS_TransactionsHandler.handle(RestContext.request, RestContext.response);
    }
}