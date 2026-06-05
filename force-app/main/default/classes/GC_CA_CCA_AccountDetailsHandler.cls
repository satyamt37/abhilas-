public with sharing class GC_CA_CCA_AccountDetailsHandler {
    public static Boolean isAPIRequest = false;
    public static User currentUser;
  /**
   * @description: Retrieves detailed account information for the specified account.
   * @param req: RestRequest from API endpoint
   * @param context: UserContext with authenticated user and account information
   * @return: ApiResponse with account details or error
   * @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_AccountDetailsHandler.handle(req, context);
   * @author: Sanfiya Begum (Perficient)
   * @date: Feb 2026
   * ============== Logs ==========
   * Last Modified By   :   Rajesh Meda
   * Change Details     :   Updated response field mappings and corrected data types.
   */
  public static GC_MCF_API_Utility.ApiResponse handle(
    RestRequest req,
    GC_MCF_API_Utility.UserContext context
  ) {
    List<Account> accountList = new List<Account>();
    String accountId = context.accountId;
    currentUser = context.currentUser;
    GC_CA_CCA_AccountManagementApiModels.AccountDetails accDetails = new GC_CA_CCA_AccountManagementApiModels.AccountDetails();
    try {
      if (!GC_MCF_API_Utility.hasRecordAccess(currentUser.Id, accountId)) {
        return new GC_MCF_API_Utility.ApiResponse(
          GC_MCF_API_Constants.HTTP_403,
          GC_MCF_API_Constants.ERROR_SUB_CODE_403_001,
          GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS
        );
      } else {
        isAPIRequest = true;
        accountList = [
          SELECT
            Id,
            Name,
            AccountSource,
            CurrencyIsoCode,
            Comm_Acct_Num__c,
            Outstanding_Balance__c,
            Outstanding_Balance_CAFI_TSYS__c,
            Past_Due_Total__c,
            Minimum_Payment_Due__c,
            Minimum_Payment_Date__c,
            Previous_Balance__c,
            SIC_Code__c,
            Direct_Debit__c,
            Aggregate_Available_Credit_TSYS__c,
            Credit_Limit__c,
            CCAN__c,
            SOURCE__c,
            Next_Due_Date__c,
            Next_Payment_Due_Amount__c,
            Account_Classification_TSYS__c,
            Type,
            Past_Due_TSYS__c,
            Product_Type_TSYS__c
          FROM Account
          WHERE Id = :accountId
          WITH USER_MODE
        ];

        accDetails.accountId = accountList[0].Id;
        accDetails.accountName = accountList[0].Name;
        accDetails.catCardLastFourDigits = accountList[0].CCAN__c?.right(4);
        accDetails.billingType = accountList[0].Product_Type_TSYS__c;
        accDetails.accountClassification = accountList[0]
          .Account_Classification_TSYS__c;
        accDetails.currencyCode = accountList[0].CurrencyIsoCode;
        Decimal currentBalance = accountList[0]
            .SOURCE__c.containsIgnoreCase('FISV')
          ? accountList[0].Outstanding_Balance_CAFI_TSYS__c
          : accountList[0].Outstanding_Balance__c;
        accDetails.currentBalance = GC_MCF_API_Utility.toDecimal(currentBalance);
        accDetails.lastStatementBalance = GC_MCF_API_Utility.toDecimal(accountList[0].Previous_Balance__c);
        accDetails.availableCredit = GC_MCF_API_Utility.toDecimal(accountList[0]
          .Aggregate_Available_Credit_TSYS__c);
        accDetails.creditLimit = GC_MCF_API_Utility.toDecimal(accountList[0].Credit_Limit__c);
        accDetails.nextPaymentDueDate = GC_MCF_API_Utility.toUtcIsoString(
          accountList[0].Next_Due_Date__c,
          false
        );
        accDetails.nextPaymentDueAmount = GC_MCF_API_Utility.toDecimal(accountList[0]
          .Next_Payment_Due_Amount__c);
        accDetails.pastPaymentDueDate = null; //need to change
        accDetails.pastPaymentDueAmount = GC_MCF_API_Utility.toDecimal(accountList[0].Past_Due_Total__c);
        accDetails.minimumPaymentDueDate = GC_MCF_API_Utility.toUtcIsoString(
          accountList[0].Minimum_Payment_Date__c,
          false
        );
        accDetails.minimumPaymentDueAmount = GC_MCF_API_Utility.toDecimal(accountList[0]
          .Minimum_Payment_Due__c);
        accDetails.isAutoPayEnrolled = accountList[0].Direct_Debit__c;
        accDetails.isPastDue = accountList[0].Past_Due_TSYS__c;
        accDetails.additionalPaymentOptions = GC_CA_MakePayment.getCatCardWireInstructions(accountList[0].SOURCE__c, accountList[0].Id);
      }

      Boolean supressNulls = true;
      GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
        accDetails,
        supressNulls
      );
      System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'GetAccountDetails','GC_CA_CCA_AccountDetailsHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(apiResponse),null,true,null
                    ));
      return apiResponse;
    } catch (Exception e) {
        System.enqueueJob(new GC_CA_CatCentralIntegrationLogsQueueable(
        'GetAccountDetails','GC_CA_CCA_AccountDetailsHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),null,null,false,e,e.getMessage()
        ));
      return new GC_MCF_API_Utility.ApiResponse(
        GC_MCF_API_Constants.HTTP_500,
        GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
        GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
      );
    }
  }
}