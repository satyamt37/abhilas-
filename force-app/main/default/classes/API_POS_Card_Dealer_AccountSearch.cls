/*<!--
- @author  CAT FI Perficient
- @date    18 MARCH 2024
- @group 
-
- @description
- This class is used as a publisher (server) for searching Cat Card Accounts by Dealer ERP system
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 18 MARCH 2024   CAT FI Perficient (Sean Begna)          Initial Creation
-->*/
@RestResource(urlMapping='/catCard/dealer/accounts/search')
global class API_POS_Card_Dealer_AccountSearch {
    @HttpPost
    global static void run() {
        API_POS_AccountSearchHandler.handleDealerRequest(RestContext.request, RestContext.response);
    }
}