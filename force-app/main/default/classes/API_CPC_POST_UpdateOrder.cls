/*<!--
- @author  CAT FI Perficient
- @date    15 JUNE 2023
- @group 
-
- @description
- This class is used as a publisher (server) for Update Cat Credit Order web service
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 15 JUNE 2023    CAT FI Perficient (Sean Begna)          Initial Creation
- 07 JULY 2023    CAT FI Perficient (Sean Begna)          Use 'populateMissingFieldNames' utility method
- 12 JULY 2023    CAT FI Perficient (Sean Begna)          Updated field names per final API documentation 
-->*/

//@RestResource(urlMapping='/updateCatCreditOrder')
global with sharing class API_CPC_POST_UpdateOrder {

    // @HttpPut
    // global static void run() {
    //     RestContext.response.headers.put('Content-Type', 'application/json');

    //     API_CPC_POST_UpdateOrder.Request request = (API_CPC_POST_UpdateOrder.Request)JSON.deserialize(
    //         RestContext.request.requestBody.toString(),
    //         API_CPC_POST_UpdateOrder.Request.class
    //     );

    //     /*
    //         required:
    //         - orderId 
    //         - accountRowId
    //         - dealerInvoiceNumber
    //         - originApplicationName
    //         - userEmail
    //         optional:
    //         - originApplicationUsername
    //     */

    //     /*
    //     Salesforce should first complete the following validations:
    //     1. All reqired field data is present in the request body
    //     2. Cat Credit POS Order recored (orderId) exists/is found in SF
    //     3. PCC Customer user's Email Address (userEmail) IS MATCHED to a Contact Email Address
    //        on the Cat Credit Account (accRowId) for the POS Order record (orderId).
    //        This validation confirms all three levels are matched: Contact/Email, Account, & Order.
    //     4. Above matched Contact IS ACTIVE
    //     */

    //     // 1. Populate detailed error message if the request doesn't have the required fields
    //     Map<String, String> requiredFieldNameMap = new Map<String, String>{
    //         'orderId' => request.orderId,
    //         'accountRowId' => request.accountRowId,
    //         'dealerInvoiceNumber' => request.dealerInvoiceNumber,
    //         'originApplicationName' => request.originApplicationName,
    //         'userEmail' => request.userEmail
    //     };

    //     List<String> missingFieldNameList = API_CPC_Utility.populateMissingFieldNames(requiredFieldNameMap);
    //     if (missingFieldNameList.size() > 0) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDetails(missingFieldNameList);
    //         return;
    //     }

    //     // Email address is not formatted correctly
    //     String userEmail = request.userEmail;
    //     if (!userEmail.contains('@')) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '400',
    //             'Bad Request: Email address \'' + userEmail + '\' is not formatted correctly'
    //         );
    //         return;
    //     }

    //     // a) Cat Credit Account number IS VALID
    //     ID accID = null;
    //     try {
    //         // NOTE: Invalid casting from String to ID should throw
    //         accID = request.accountRowId;
    //     } catch(Exception e) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '400',
    //             'Bad Request: Cat Credit Account \'' + request.accountRowId + '\' is not valid'
    //         );
    //         return;
    //     }

    //     // b) Cat Credit Account number exists
    //     List<Account> catCreditAccountList = [SELECT ID FROM Account WHERE ID = :accID LIMIT 1];
    //     if (catCreditAccountList.isEmpty()) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '400',
    //             'Bad Request: Cat Credit Account \'' + accID + '\' does not exist'
    //         );
    //         return;
    //     }

    //     // 2. Cat Credit POS Order recored (orderId) exists/is found in SF
    //     String posOrderID = request.orderId;
    //     List<CPC_Prepaid_Credit_POS_Order__c> posOrderList = [
    //         SELECT ID, Account__c, Name
    //         FROM CPC_Prepaid_Credit_POS_Order__c
    //         WHERE ID = :posOrderID
    //         AND Account__c = :accID
    //     ];
    //     if (posOrderList.isEmpty()) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '400',
    //             'Bad Request: Cat Credit POS Order \'' + posOrderID + '\' does not exist'
    //         );
    //         return;
    //     }

    //     // 3. PCC Customer user's Email Address (userEmail) IS MATCHED to a Contact Email Address
    //     //    on the Cat Credit Account (accRowId) for the POS Order record (orderId).
    //     //    This validation confirms all three levels are matched: Contact/Email, Account, & Order.
    //     List<Contact> contactList = API_CPC_Utility.populateContactList(accID, userEmail);
    //     if (contactList.isEmpty()) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '400',
    //             'Bad Request: User email \'' + userEmail + '\' does not match to any contact on Cat Credit Account'
    //         );
    //         return;
    //     }

    //     // 3. Above matched Contact IS ACTIVE
    //     List<Contact> activeContactList = new List<Contact>();
    //     for (Contact con : contactList) {
    //         if (con.Inactive__c == false) {
    //             activeContactList.add(con);
    //         }
    //     }

    //     if (activeContactList.isEmpty()) {
    //         RestContext.response.statusCode = 400;
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '400',
    //             'Bad Request: Contact with requested user email \'' + userEmail + '\' is inactive'
    //         );
    //         return;
    //     }

    //     // Validation is done
    //     // Now, let's get down to business

    //     // Populate Dealer Invoice Number field (CPC_Dealer_Invoice_Number__c)
    //     CPC_Prepaid_Credit_POS_Order__c posOrder = posOrderList[0];
    //     posOrder.CPC_Dealer_Invoice_Number__c = request.dealerInvoiceNumber;

    //     // Update Cat Credit POS Order
    //     API_CPC_Utility.Response response = updateOrder(posOrder);
    //     if (response == null) {
    //         RestContext.response.statusCode = 500;  // Should this be another code???
    //         RestContext.response.responseBody = API_CPC_Utility.generateErrorDescription(
    //             '500', 'Could not update POS order'
    //         );
    //         return;
    //     }

    //     RestContext.response.statusCode = 200;
    //     RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(response));
    // }

    // private static API_CPC_Utility.Response updateOrder(CPC_Prepaid_Credit_POS_Order__c posOrder) {
    //     try {
    //         update posOrder;
    //     } catch(Exception e) {
    //         System.debug(Logginglevel.ERROR, e.getMessage());
    //         System.debug(Logginglevel.INFO, e.getStackTraceString());
    //         return null;
    //     }
    //     return new API_CPC_Utility.Response(posOrder.ID, posOrder.Name, 'updated');
    // }

    // global class Request {
    //     // required
    //     public String orderId;
    //     public String accountRowId;
    //     public String dealerInvoiceNumber;
    //     public String originApplicationName;
    //     public String userEmail;
    //     // optional
    //     public String originApplicationUsername;

    //     public Request() {}

    //     public Request(
    //         String orderId,
    //         String accountRowId,
    //         String dealerInvoiceNumber,
    //         String originApplicationName,
    //         String userEmail,
    //         String originApplicationUsername
    //     ) {
    //         this.orderId = orderId;
    //         this.accountRowId = accountRowId;
    //         this.dealerInvoiceNumber = dealerInvoiceNumber;
    //         this.originApplicationName = originApplicationName;
    //         this.userEmail = userEmail;
    //         this.originApplicationUsername = originApplicationUsername;
    //     }
    // }
}