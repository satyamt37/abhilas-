public virtual class API_POS_GenerateJSON {
    
    //public static get
    public class Request{
        public String accountNumber;
        public string accountCountry;
        public string postalZipCode;
        public string originApplicationName;
        public string userEmail;

        //transaction params
        public String posTransactionId;
        public String accountId;
        //public String accountCountry;
        public String dealerCode;
        public String dealerDocumentNumber;
        //public String originApplicationName;
        //public String userEmail; 
        
        //Spend Request Params
        //public string accountId;
        //public string accountCountry;
        public string onlineOrderId;
        public string tenderAmount;
        public string tenderAmountForeignCurrency;
        public string orderTotalAmount;
        public string orderTotalAmountForeignCurrency;
        public string tenderCurrency;
        public string tenderForeignCurrency;
        public string invoiceType;
        public string dealerCustomerNumber;
        public string posTransactionNumber;
        //public string dealerCode;
       public boolean isImmediateCapture;
        // cat Credit - Dealer returns
        public string returnAmount;
        public string dealerCreditInvoiceNumber;
        public string dealerLocationId;
        public string accountLast4;
        public string accountName;
        public string firstName;
        public string lastName;

        // cat Card - Dealer Search
        public string parentDealerCode;
        public string financingOfferId;

        // cat Card - Financing Offers
        public string languageCode;

        //cat card- Dealer Account Search
        public string corporateAccountName;
        public string individualAccountName;
    }
    public class Response{
        public String accountId;
        public string accountBalance;
        public string accountCurrencyCode;
        public string accountName;
        public string accountStatus;
        public string accountLast4;
        public string addressLine1;
        public string addressLine2;
        public string addressLine3;
        public string addressLine4;
        public string city;
        public string state;
        public string country;
        public string postalZipCode;
        
        // Order response
        public string posTransactionId;
        public string posTransactionNumber;
        public string transactionDate;
        public string dealerDocumentNumber;
        public string tenderAmount;
        public string orderTotalAmount;
        public string tenderCurrency;
        public string dealerLocationId;
        public string status;
        public Decimal authAmount;
        
        // card response
        public string creditAvailable;
        public string creditLimit;
        public string accountType;
        public string authExpirationDate;

        public string companyName;
        public string corporateAccountNumberLast4;
        public string financeOfficeAccountName;
        public string financeOfficeAccountLast4;

        // cat Card - Dealer Search
        public string dealerBranchName;
        public string dealerBranchAddress;
        
        // Cat Card - FinancingOffers
        public string financingOfferId;
        public string financingOfferName;
        public string financingOfferDesignation;
        public string description;
        public string countryCode;
        public string minOrderAmount;
        public string maxOrderAmount;
        public string currencyCode;
    }
    
    public class Transactions{
        public 	list<Response> transactions;
    }
    
    public class ErrorResponse{
        public string code;
        public string description;
        public list<details> details;
    }
    public class details{
        public string subcode;
        public string field;
        public string message;
    }
}