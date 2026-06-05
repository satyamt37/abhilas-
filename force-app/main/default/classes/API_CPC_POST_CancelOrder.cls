/*<!--
- @author  CAT FI Perficient
- @date    28 JUNE 2023
- @group 
-
- @description
- This class is used as a publisher (server) for Cancel Cat Credit Order web service used by PCC
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 28 JUNE 2023    CAT FI Perficient (Sean Begna)          Initial Creation
- 07 JULY 2023    CAT FI Perficient (Sean Begna)          Use 'populateMissingFieldNames' utility method
- 12 JULY 2023    CAT FI Perficient (Sean Begna)          Updated field names per final API documentation
- 23 AUG 2023     CAT FI Perficient (Sean Begna)          Moved core logic to API_CPC_POST_CancelOrder_Handler
-->*/

global with sharing class API_CPC_POST_CancelOrder {
  /*  @HttpPost
    global static void run() {
        API_CPC_POST_CancelOrder_Handler.handle(RestContext.request, RestContext.response, false);
    }*/
}