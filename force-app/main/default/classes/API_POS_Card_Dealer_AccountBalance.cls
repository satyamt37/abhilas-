@RestResource(urlMapping='/catCard/dealer/accounts/*')
global class API_POS_Card_Dealer_AccountBalance {
    @httpGet
    global static void run() {
        API_POS_Card_AccountBalanceHandler.handle(RestContext.request, RestContext.response);
        //system.debug('**URI**'+RestContext.request.requestURI);
    }
}