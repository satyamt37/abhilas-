@RestResource(urlMapping='/catCredits/dealer/spend')
global class API_POS_Credit_Dealer_Spend {
	@HttpPost
    global static void run() {
        // API_POS_Dealer_SpendHandler.handle(RestContext.request, RestContext.response);
        API_POS_SpendHandler.handle(RestContext.request, RestContext.response);
    }
}