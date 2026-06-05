/*<!--
- @author  CAT FI Perficient
- @date    05 MARCH 2024
- @group 
-
- @description
- This class is used as a publisher (server) for searching Cat Credit Accounts by Dealer ERP system
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 05 MARCH 2024   CAT FI Perficient (Sean Begna)          Initial Creation
-->*/
@RestResource(urlMapping='/catCredits/dealer/accounts/search')
global with sharing class API_POS_Credit_Dealer_AccountSearch {
	@HttpPost
    global static void run() {
        API_POS_AccountSearchHandler.handleDealerRequest(RestContext.request, RestContext.response);
    }
}