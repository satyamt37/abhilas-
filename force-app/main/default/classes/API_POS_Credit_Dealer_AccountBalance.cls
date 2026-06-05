@RestResource(urlMapping='/catCredits/dealer/accounts/*')
global class API_POS_Credit_Dealer_AccountBalance {
     @httpGet
    global static void run() {
        API_POS_AccountBalanceHandler.handle(RestContext.request, RestContext.response);
    }

}