/*
  Created By      :   Shankar Vuppula
*  Created Date    :   2025-03-01
*  Description     :   Generic class to transformer request and response to different services to common format, so can used across different services and can be expanded in future
*
*/ 
public with sharing class GC_CA_POS_APIGenericJSON {

    public class APIResponse {
        public String approvalCode  { get; set; }
        public String authId { get; set; }
        public String TransactionDate { get; set; }
        public String TransactionTime { get; set; }
        public Boolean isSuccess { get; set; }
        public Integer statusCode { get; set; }
        public String  errorMessage { get; set; }
        public String  customErrorMessage { get; set; }
        public String  apiErrorMessage { get; set; }
        public String statusMsg { get; set; }
        public boolean isVoided { get; set; }
        
    }

    public class APIRequest{
        public string accountNumber;
        public string accountCountry;
        public string approvalCode;
        public string merchantCategoryCode;
        public string effectiveDate;
        public string timeval;
        public string serviceFlag;
        public string authorizationCurrency;
        public string amount;
        public string patchAmount;
        public boolean isSameDaySale;
        public String authId;
        public string transactionTrackingId;
        public String storeNbr;
        public string transactionDate;
    }

}