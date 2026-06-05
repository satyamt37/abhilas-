@RestResource(urlMapping='/catCredits/transactions/return')
global class API_POS_Credit_Commerce_TrxReturn {
	@HttpPost
    global static void run() {
        API_POS_TrxReturnHandler.handle(RestContext.request, RestContext.response);
    }
}