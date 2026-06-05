@RestResource(urlMapping='/catCredits/dealer/transactions/return')
global class API_POS_Credit_Dealer_ReturnTransaction {
@HttpPost
global static void run() {
    API_POS_TrxReturnHandler.handle(RestContext.request, RestContext.response);
    }

}