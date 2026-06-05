/*
  Created By      :   Shankar Vuppula
*  Created Date    :   2025-03-01
*  Description     :   Generic class to maintain FISERV Auth and Reversal Request and response params here to maintain consistency across all classess
*/ 

public with Sharing class GC_CA_Web_Fiserv_GenerateJSON {
    
    public class WebResponse{
        public string cardNbr;
        public string action;
        public string reasonDesc;
        public string authCode;
        public string authRefNbr;
        public string udvNbr;
        public string effDate;
        public string timeVal;
        public string currBal;
        public string totalAvlCredit;
        public string cashAvailCredit;
        public Integer responseCode;
		public string errorCode;
		public string resultCode;
		public string message;
		public string cause;
        
		public odsMessag odsMessag;
        
    }
    public class odsMessag{
        
    }
    public class AuthRevRequestBody{
        public RequestBodyCommon common {get;set;}
        public string transactionId {get;set;}
        public String cardNbr {get;set;}
        public String storeOrg {get;set;}
        public String storeNbr {get;set;}
        public String amt {get;set;}
        public String plan {get;set;}
        public String dateExpireMm {get;set;}
        public String dateExpireYy {get;set;}
        public String secCode {get;set;}
        public String secPresInd {get;set;}
        public String billPmtInd {get;set;}
        public String recrPmtInd {get;set;}
        public String effDate {get;set;}
        public String timeVal {get;set;}
        public String accountRba {get;set;}
        public String accountLogExt {get;set;}
        public String foreignUse {get;set;}
        public String memoNotes {get;set;}
        public String serviceFlag {get;set;}
        public String actionCode {get;set;}
        public String merchCatCode {get;set;}
        public String txnDesc {get;set;}
        public String udv {get;set;}
        public String txnType {get;set;}
        public String authCode {get;set;}
        public String msgType {get;set;}
        public String secCodeAe {get;set;}
        public String authRefNbr {get;set;}
        public String replacementAmt {get;set;}
        public String dupAuth {get;set;}
        public String payeeActNbr {get;set;}
        public String maskCardNbr {get;set;}
        public String tranDateTime {get;set;}
        public String mobNbr {get;set;}
        public String merchantName {get;set;}
        public String merchantId {get;set;}
        public String upiRefId {get;set;}
        public String deviceId {get;set;}
        public String recType {get;set;}
        public String acqId {get;set;}
        
    }

    public class RequestBodyCommon{
        public String clientNumber {get;set;}
        public String org {get;set;}
    }
    
    public static WebResponse processResponse(String responseBody, WebResponse webResponse) {
        
        String respBodyStr = replaceReservedWordsInJSONResponse(responseBody);
        
        webResponse = (WebResponse)JSON.deserialize(respBodyStr, WebResponse.class);
        System.debug('::::Resp: ' + webResponse);
        return webResponse;
    }
      public static string replaceReservedWordsInJSONResponse(string jsonResStr){
        jsonResStr = jsonResStr.replace('time', 'timeval'); 
        return jsonResStr;
    }
   public static string replaceReservedWordsInJSONRequest(string jsonResStr){
        jsonResStr = jsonResStr.replace('"timeVal"', '"time"');
        return jsonResStr;
    }

}