/*<!--
- @author  CAT FI Perficient
- @date    30 MAY 2023
- @group 
-
- @description
- This class is used as a publisher (server) for Spend Cat Credits web service used by PCC
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 30 MAY 2023     CAT FI Perficient (Sean Begna)          Initial Creation
- 07 JULY 2023    CAT FI Perficient (Sean Begna)          Use 'populateMissingFieldNames' utility method
- 12 JULY 2023    CAT FI Perficient (Sean Begna)          Updated field names per final API documentation
- 04 AUG 2023     CAT FI Perficient (Sean Begna)          Query Dealer_Location__c instead of Account
- 10 AUG 2023     CAT FI Perficient (Sean Begna)          Added validation for Dealer Code and Account Country
- 16 AUG 2023     CAT FI Perficient (Sean Begna)          Moved core logic to API_CPC_POST_SpendCredit_Handler
-->*/

global with sharing class API_CPC_POST_SpendCredit {
   /* @HttpPost
    global static void run() {
        API_CPC_POST_SpendCredit_Handler.handle(RestContext.request, RestContext.response, false);
    }*/
}