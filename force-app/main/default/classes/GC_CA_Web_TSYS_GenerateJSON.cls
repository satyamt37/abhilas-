public class GC_CA_Web_TSYS_GenerateJSON {
    /**
     * This Method is used to replace the reserved words specified in this JSON class Before API request sent.
     * 
     **/
    public static string replaceReservedWordsInJSONRequest(string jsonReqStr){
        jsonReqStr = jsonReqStr.replace('typev', 'type'); 
        jsonReqStr = jsonReqStr.replace('datev', 'date');
        jsonReqStr = jsonReqStr.replace('currencyv', 'currency');
        jsonReqStr = jsonReqStr.replace('dateTimev', 'dateTime');
         jsonReqStr = jsonReqStr.replace('fromv', 'from');
        return jsonReqStr;
    }

    /**
     * This Method is used to replace the reserved words specified in this JSON class After API response received.
     * 
     **/
    public static string replaceReservedWordsInJSONResponse(string jsonResStr){
        jsonResStr = jsonResStr.replace('type', 'typev'); 
        jsonResStr = jsonResStr.replace('date', 'datev');
        jsonResStr = jsonResStr.replace('currency', 'currencyv');
        jsonResStr = jsonResStr.replace('dateTime', 'dateTimev');
        return jsonResStr;
    }
    
     public static WebResponse processResponse(String responseBody, WebResponse webResponse) {
        
        String respBodyStr = replaceReservedWordsInJSONResponse(responseBody);
        
        webResponse = (WebResponse)JSON.deserialize(respBodyStr, WebResponse.class);
        System.debug('::::Resp: ' + webResponse);
        return webResponse;
    }
    
    public class WebRequest{
        public string cardNumber;
        public amount amount;
        public string authorizationCurrency;
        public string merchantCategoryCode;
        public string typev;
        public CardExpiration cardExpiration;
		public string transactionId;
        //Remove Authorization API
        public String authorizationId;
        public Boolean virtualCardReversal;
        
        public string to;
        public string fromv;
       
    }
    public class CardExpiration{
        public string datev;
        public string nonExpiring;
        public string unavailable;
    }
    /**
     * This class represents the response from the web service.
     * It includes a boolean isSuccess to indicate if the operation was successful.
     * It also includes an integer statusCode to indicate the status code of the response.
     * If the operation was successful, it includes a resp with the identifiers of the customerId, accountId, and cardNumber.
     * If the operation was not successful, it includes an error object with details about the error.
     */
    public class WebResponse{
        public Identifiers identifiers;
        public string transactionId;
        public list<Authorizations> authorizations;

        //Remove Authorization API
        public String detail;
        public String title;
        public List<ErrItem> errors;
        public Integer status;
        
        //Request Authorization API
        public string reason;
        public string response;
        public string approvalCode;
        
         //getAuthId
        public string typev;
        public string dateTimev;
        public string authorizationId;
        public string authorizationCode;
        public string accountCurrencyCode;
        public string authorizationMessageType;
        public string diversionIndicator;
        public string processingInformation;
        public Merchant Merchant;
         public Amount amount;
        public Meta Meta;
    }
    
    public class ErrItem {
        public String message;
    }
    public class Identifiers{
        public string cardLast4;
    }
    public class Authorizations{
        public string typev;
        public Amount amount;
        public string dateTimev;
        public string authorizationId;
        public string response;
        public string status;
        public string authorizationCode;
        public string accountCurrencyCode;
        public string authorizationMessageType;
        public boolean diversionIndicator;
        public string processingInformation;
        public Merchant merchant;
        public Meta meta;
        
    }
    public class Amount{
        public string value;
        public string currencyv;
    }
    public class Merchant{
        public string categoryCode;
    }
    public class Meta{
        public string originalCardNumber;
        public string responseReason;
    }
    // end wrapper classes
}