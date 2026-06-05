@RestResource(urlMapping='/catCredits/spend')
global class API_POS_Credit_Commerce_Spend {
	@HttpPost
    global static void run() {
        API_POS_SpendHandler.handle(RestContext.request, RestContext.response);
    }
}