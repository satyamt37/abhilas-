/**
 * For POS Reports API generic class for all request and response param
 * 
 * 
 **/

public with sharing class GC_POS_Reports_GenerateJSON {

    public class WebRequest{
        public string transactionId;
        public string startDate;
        public string endDate;
        public string feeItemName;
        public string bankId;
        public string dwhInstance;
        public list<string> associationIds;
        //61674 - Properties for Fiserv Data from DWH API service
        public List<String> merchantNumbers;
        public String achEffectiveDate;
        public String settlementAccountType;
    }
    public class WebResponse{
        public string transactionId;
        public list<monthlyFeeSummary> monthlyFeeSummary;
        public list<dailyFundingSummary> dailyFundingSummary;
        public status status;
        //61674 - Properties for Fiserv Data from DWH API service
        public String transactionType;
        public List<AccountSummary> accountSummary;
    }

    public class monthlyFeeSummary{
        public string assocID;
        public string processingDate;
        public string feeItemName;
        public string incomeAmount;
    }

    public class status{
        public string statusCode;
        public string message;
        public string severity;
    }
    
    public class dailyFundingSummary{
        public string achPostingDate;
        public string assocID;
        public string NetDesposit;
    }
    
    //61674 - Properties for Fiserv Data from DWH API service
    public class AccountSummary{
        public String merchantNumber;
        public String achEffectiveDate;
        public String settlementAmount;
    }

    public static WebResponse processResponse(String responseBody, WebResponse webResponse) {

        webResponse = (WebResponse)JSON.deserialize(responseBody, WebResponse.class);
        System.debug('::::Resp: ' + webResponse);
        return webResponse;
    }
}