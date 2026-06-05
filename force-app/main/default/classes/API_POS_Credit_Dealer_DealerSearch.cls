/**
 * Created By      :   Rajesh Meda
 * Created Date    :   2024-03-28
 * Description     :   This Apex class, API_POS_Credit_Dealer_DealerSearch, is a REST resource that exposes an HTTP GET endpoint for
 *                     searching dealers as part of the Cat Credit Dealer functionality. The class handles incoming requests to the
 *                     URL mapping /catCredits/dealer/dealers and acts as a pass-through to the
 *                     API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest() method.
 *
 * Changed By      :   Rajesh Meda
 * Created Date    :   2024-03-28
 * Description     :   Initial Implementation.
 */
@RestResource(urlMapping='/catCredits/dealer/dealers')
global class API_POS_Credit_Dealer_DealerSearch {
    @httpGet
    global static void run() {
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(RestContext.request, RestContext.response);
    }
}