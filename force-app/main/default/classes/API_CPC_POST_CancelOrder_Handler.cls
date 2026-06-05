/*<!--
- @author  CAT FI Perficient
- @date    23 AUGUST 2023
- @group 
-
- @description
- This is a handler class for Return Cat Credits / Cancel Cat Credit Order web services
- used by both ERP and PCC respectively
- @log
- =======================================================================================
- Date          Developer                               Description       
- =======================================================================================
- 23 AUG 2023   CAT FI Perficient (Sean Begna)          Initial Creation
-->*/
public with sharing class API_CPC_POST_CancelOrder_Handler {
 /* public static void handle(
    RestRequest req,
    RestResponse rsp,
    Boolean dealerRequest
  ) {
    /*rsp.headers.put('Content-Type', 'application/json');

    Map<String, Object> requestUntyped = (Map<String, Object>) JSON.deserializeUntyped(
      req.requestBody.toString()
    );
    Map<String, String> request = new Map<String, String>();
    for (String fieldName : requestUntyped.keySet()) {
      request.put(fieldName, String.valueOf(requestUntyped.get(fieldName)));
    }*/

    /*
            required:
            - posTrasactionId
            - accountCountry
            - originApplicationName
            - amount (for ERP dealer)
            - userEmail (for PCC internal)
            optional:
            - accountId
            - originApplicationUsername
        */

    /*
        Salesforce should first complete the following validations:
        1. All reqired field data is present in the request body
        2. Cat Credit POS Order recored (posTrasactionId) exists/is found in SF
        3. PCC Customer user's Email Address (userEmail) IS MATCHED to a Contact Email Address
           on the Cat Credit Account (accRowId) for the POS Order record (posTrasactionId).
           This validation confirms all three levels are matched: Contact/Email, Account, & Order.
        4. Above matched Contact IS ACTIVE
        */

    // 1. Populate detailed error message if the request doesn't have the required fields
  /*  Map<String, String> requiredFieldNameMap = new Map<String, String>{
      'posTransactionId' => request.get('posTransactionId'),
      'accountCountry' => request.get('accountCountry'),
      'originApplicationName' => request.get('originApplicationName')
    };

    if (dealerRequest) {
      requiredFieldNameMap.put('amount', request.get('amount'));
    } else {
      requiredFieldNameMap.put('userEmail', request.get('userEmail'));
    }

    List<String> missingFieldNameList = API_CPC_Utility.populateMissingFieldNames(
      requiredFieldNameMap
    );
    if (missingFieldNameList.size() > 0) {
      rsp.statusCode = 400;
      rsp.responseBody = API_CPC_Utility.generateErrorDetails(
        missingFieldNameList
      );
      return;
    }

    String userEmail = '';
    if (!dealerRequest) {
      // Email address is not formatted correctly
      userEmail = request.get('userEmail');
      if (!userEmail.contains('@')) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: Email address \'' +
            userEmail +
            '\' is not formatted correctly'
        );
        return;
      }
    }
    

    // 2. Cat Credit POS Order recored (posTrasactionId) exists/is found in SF
    String posOrderID = request.get('posTransactionId');
    List<CPC_Prepaid_Credit_POS_Order__c> posOrderList = [
      SELECT ID, Account__c, Name, CPC_POS_Order_Spent_Amount__c, POS_Order_Spent_Amount_Converted__c
      FROM CPC_Prepaid_Credit_POS_Order__c
      WHERE ID = :posOrderID
      WITH USER_MODE
    ];
    if (posOrderList.isEmpty()) {
      rsp.statusCode = 400;
      rsp.responseBody = API_CPC_Utility.generateErrorDescription(
        '400',
        'Bad Request: Cat Credit POS Order \'' + posOrderID + '\' does not exist'
      );
      return;
    }
    CPC_Prepaid_Credit_POS_Order__c posOrder = posOrderList[0];

    // For ERP dealer, the amount of the return requested does not exceed CPC_POS_Order_Spent_Amount__c
    Decimal requestedAmount = 0;
    if (dealerRequest) {
      try {
        // NOTE: Invalid casting from String to Decimal should throw
        requestedAmount = Decimal.valueOf(request.get('amount'));
      } catch (Exception e) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: Amount requested \'' +
            request.get('amount') +
            '\' is not formatted correctly'
        );
        return;
      }

      Decimal spentAmount = -1 * posOrder.CPC_POS_Order_Spent_Amount__c;
      if (requestedAmount > spentAmount) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: Amount requested \'' +
            requestedAmount +
            '\' is greater than order amount'
        );
        return;
      }
    }

    //PCC ONLY - Order returned/cancelled already and Spent Amount already updated 0
    if(!dealerRequest && posOrder.CPC_POS_Order_Spent_Amount__c == 0) {
      rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: \'' + posOrderID +  '\' spent amount is 0'
        );
        return;
    }

    // a) Cat Credit Account number IS VALID
    ID accID = null;
    String accountId = request.get('accountId');
    if (String.isBlank(accountId)) {
      accID = posOrder.Account__c;
    } else {
      try {
        // NOTE: Invalid casting from String to ID should throw
        accID = accountId;
      } catch (Exception e) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: Cat Credit Account \'' +
            accountId +
            '\' is not valid'
        );
        return;
      }

      // Verify received accountId matches with Cat Credit Account under which Cat Credit POS Order was created.
      if(accId != posOrder.Account__c) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: Cat Credit Account \'' + accountId + '\' is invalid'
        );
        return;
      }
    }

    // b) Cat Credit Account number exists
    List<Account> catCreditAccountList = [
      SELECT ID, Account_Country__c
      FROM Account
      WHERE ID = :accID
      WITH USER_MODE
      LIMIT 1
    ];
    if (catCreditAccountList.isEmpty()) {
      rsp.statusCode = 400;
      rsp.responseBody = API_CPC_Utility.generateErrorDescription(
        '400',
        'Bad Request: Cat Credit Account \'' + accID + '\' does not exist'
      );
      return;
    }

    // Verify received accountCountry matches with Account Country of Cat Credit Account under which Cat Credit POS Order was created.
    if(request.get('accountCountry') != catCreditAccountList[0].Account_Country__c) {
      rsp.statusCode = 400;
      rsp.responseBody = API_CPC_Utility.generateErrorDescription(
        '400',
        'Bad Request: Account Country \'' + request.get('accountCountry') + '\' is invalid'
      );
      return;
    }

    if (!dealerRequest && String.isNotBlank(userEmail)) {
      // 3. PCC Customer user's Email Address (userEmail) IS MATCHED to a Contact Email Address
      //    on the Cat Credit Account (accRowId) for the POS Order record (posTrasactionId).
      //    This validation confirms all three levels are matched: Contact/Email, Account, & Order.
      List<Contact> contactList = API_CPC_Utility.populateContactList(
        accID,
        userEmail
      );
      if (contactList.isEmpty()) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: User email \'' +
            userEmail +
            '\' does not match to any contact on Cat Credit Account'
        );
        return;
      }

      // 3. Above matched Contact IS ACTIVE
      List<Contact> activeContactList = new List<Contact>();
      for (Contact con : contactList) {
        if (con.Inactive__c == false) {
          activeContactList.add(con);
        }
      }

      if (activeContactList.isEmpty()) {
        rsp.statusCode = 400;
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '400',
          'Bad Request: Contact with requested user email \'' +
            userEmail +
            '\' is inactive'
        );
        return;
      }
    }

    // Validation is done
    // Now, let's get down to business

    // Create a new Cat Credit Transaction on the same POS Order
    // for the inverse amount of each item within the POS Order
    for (CPC_Prepaid_Credit_Transaction__c purchasedXaction : [
      SELECT
        Name,
        Source__c,
        CurrencyIsoCode,
        CPC_Prepaid_Credit__c,
        CPC_Prepaid_Credit_POS_Order__c,
        CPC_Transacting_Account_Name__c,
        CPC_Transacting_Account_Number__c,
        CPC_Transaction_Amount__c,
        CPC_Prepaid_Credit_Balance_Remaining__c
      FROM CPC_Prepaid_Credit_Transaction__c
      WHERE
        CPC_Prepaid_Credit_POS_Order__c = :posOrder.ID
        AND CPC_Transaction_Type__c = 'PURCHASE'
      WITH USER_MODE
      ORDER BY Name DESC
    ]) {
      Decimal transactionAmount = purchasedXaction.CPC_Transaction_Amount__c;
      Decimal returnAmount = dealerRequest
        ? Math.max(-1 * requestedAmount, transactionAmount)
        : transactionAmount;
      Decimal remainingCreditBalance =
        purchasedXaction.CPC_Prepaid_Credit_Balance_Remaining__c - returnAmount;
      list<CPC_Prepaid_Credit_Transaction__c> lstxaction = new List<CPC_Prepaid_Credit_Transaction__c>();
      CPC_Prepaid_Credit_Transaction__c xaction = new CPC_Prepaid_Credit_Transaction__c(
        CurrencyIsoCode = purchasedXaction.CurrencyIsoCode,
        Source__c = purchasedXaction.Source__c,
        CPC_Prepaid_Credit__c = purchasedXaction.CPC_Prepaid_Credit__c,
        CPC_Prepaid_Credit_POS_Order__c = purchasedXaction.CPC_Prepaid_Credit_POS_Order__c,
        CPC_Transacting_Account_Name__c = purchasedXaction.CPC_Transacting_Account_Name__c,
        CPC_Transacting_Account_Number__c = purchasedXaction.CPC_Transacting_Account_Number__c,
        CPC_Transaction_Amount__c = -1 * returnAmount, // Insert as inverse
        CPC_Prepaid_Credit_Balance_Remaining__c = remainingCreditBalance,
        CPC_Transaction_Date__c = Date.today(),
        CPC_Transaction_Type__c = 'RETURN'
        // TODO: Populate other fields later if needed
      );
      lstxaction.add(xaction);
      // Insert Cat Credit Transaction
      try {
        SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
          AccessType.CREATABLE,
          lstxaction
        );
        insert newCreatexaction.getRecords();
        //insert xaction;
      } catch (Exception e) {
        System.debug(Logginglevel.ERROR, e.getMessage());
        System.debug(Logginglevel.INFO, e.getStackTraceString());
        rsp.statusCode = 500; // Should this be another code???
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
          '500',
          'Could not create Cat Credit Transaction'
        );
        return;
      }

      if (dealerRequest) {
        // For next transaction, subtract returned amount from requested amount
        // NOTE: `returnAmount` is a negative value already
        requestedAmount += returnAmount;
        if (requestedAmount > 0) {
          System.debug('[SB] Remaining amount to return = ' + requestedAmount);
        } else {
          break; // returned everything, break
        }
      }
    }

    List<CPC_Prepaid_Credit_POS_Order__c> posOrdersUpdateList = new  List<CPC_Prepaid_Credit_POS_Order__c> ();
    posOrder.POS_Order_Spent_Amount_Converted__c = null;
    posOrdersUpdateList.add(posOrder);
    // Update Cat Credit POS Order
    try {
      SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posOrdersUpdateList);
      update updateOrder.getRecords();
    } catch(Exception e) {
        System.debug(Logginglevel.ERROR, e.getMessage());
        System.debug(Logginglevel.INFO, e.getStackTraceString());
        rsp.statusCode = 500;  // Should this be another code???
        rsp.responseBody = API_CPC_Utility.generateErrorDescription(
            '500', 'Could not update Cat Credit Order'
        );
        return;
    }

    // Success
    API_CPC_Utility.Response response = new API_CPC_Utility.Response(
      posOrder.ID,
      posOrder.Name,
      'TransactionReturned'
    );
    rsp.statusCode = 200;
    rsp.responseBody = Blob.valueOf(JSON.serializePretty(response));
  }

  public class Request {
    // required
    public String posTransactionId;
    public String originApplicationName;
    public String userEmail;
    // optional
    public String accountId;
    public String accountCountry;
    public String originApplicationUsername;

    public Request() {
    }

    public Request(
      String posTransactionId,
      String originApplicationName,
      String userEmail,
      String accountId,
      String accountCountry,
      String originApplicationUsername
    ) {
      this.posTransactionId = posTransactionId;
      this.originApplicationName = originApplicationName;
      this.userEmail = userEmail;
      this.accountId = accountId;
      this.accountCountry = accountCountry;
      this.originApplicationUsername = originApplicationUsername;
    } */
  //} 
}