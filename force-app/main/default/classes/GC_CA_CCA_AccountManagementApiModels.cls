/**
 * @description       : API Models for Cat Commercial Account Management APIs functionality.
 *                      Contains data models, request/response classes, and core API structures for JWT token-based authentication
 *                      from X-CAT-Authorization header and customer account management operations. User lookup is performed
 *                      using unique federationIdentifier (catRecId) from JWT token claims.
 * @author            : Rajesh Meda
 * @date              : Feb 2026
 */
public with sharing class GC_CA_CCA_AccountManagementApiModels {    
    
    /**
     * @description       : Error response structure for API failures.
     */
    public class ErrorResponse {
        public String code;
        public String description;
        public List<AdditionalInfo> details;
    }
    
    /**
     * @description       : Additional error information for detailed error responses.
     */
    public class AdditionalInfo {
        public String subCode;
        public String field;
        public String message;
    }
        
    /**
     * @description       : Account details model containing comprehensive account information
     *                      including balances, payment details, and account status.
     */
    public class AccountDetails {
        public String accountId;
        public String accountName;
        public String catCardLastFourDigits;
        public String billingType;
        public String accountClassification;
        public String currencyCode;
        public Decimal currentBalance;
        public Decimal lastStatementBalance;
        public Decimal availableCredit;
        public Decimal creditLimit;
        public String nextPaymentDueDate;//changed
        public Decimal nextPaymentDueAmount;
        public String pastPaymentDueDate;//changed
        public Decimal pastPaymentDueAmount;
        public String minimumPaymentDueDate;//changed
        public Decimal minimumPaymentDueAmount;
        public Boolean isAutoPayEnrolled;
        public Boolean isPastDue;
        public String additionalPaymentOptions;
    }
    
    /**
     * @description       : Transaction item model for account transaction history.
     */
    public class TransactionItem {
        public Decimal amount;
        //public String status;
        public String transactionTime;
        public String currencyCode;
        public String serviceName;
        public String referenceNumber;
        public String serviceDescription;
        public String accountName;
		public String catCardLastFourDigits;
    }
    
    /**
     * @description       : Document information model for account-related documents.
     */
    public class DocumentInfo {
        public String documentId;
        public Date documentDate;
    }
    
    /**
     * @description       : Bank account model for payment processing and account management.
     */
    public class PaymentAccount {
        public String accountNumber;
        public String bankName;
        public String routingNumber;
        public String accountType;
        public Boolean isBusinessAccount;
        public String accountTitle;
        public String accountHolderName;
        public Address address;
    }
    
    /**
     * @description       : Address model for customer and payment bank account addresses.
     */
    public class Address {
        public String line1;
        public String line2;
        public String line3;
        public String city;
        public String state;
        public String zipCode;
        public String postalCode;
    }
    
    /**
     * @description       : Scheduled payment model for future payment arrangements.
     */
    public class payments {
        public String scheduledDate;
        public String paymentId;
        //public String paymentType;
        public Decimal amount;
    }
    
    /**
     * @description       : Invoice payment open item data model for invoice open items.
     */
    public class OpenItem {
        public String invoiceNumber;
        public Decimal amount;
        public Date postDate;
    }
        
    /**
     * @description       : Payment creation request model containing payment bank account details,
     *                      payment amount, date, and invoice items to be paid.
     */
    public class CreatePaymentRequest {
        public PaymentAccount paymentAccountInfo;
        public Date paymentDate;
        public Decimal paymentAmount;
        public List<InvoicePaymentItem> openItems; //US 103544
    }
    
    /**
     * @description       : Invoice payment item model for individual invoice payments within a payment request.
     */
    public class InvoicePaymentItem {
        public String sequence;
        public String invoiceNumber;
        public Decimal amount; //US 103544
    }
        
    /**
     * @description       : Response model for account hierarchy API endpoint.
     */
    public class GetAccountHierarchyResponse {
        public AccountDetails account;
        public List<AccountDetails> relatedAccounts;
    }
    
    /**
     * @description       : Response model for pending transactions API endpoint.
     */
    public class PendingTransactionsResponse {
        public List<TransactionItem> transactions;
    }
    
    /**
     * @description       : Response model for posted transactions API endpoint.
     */
    public class PostedTransactionsResponse {
        public List<TransactionItem> transactions;
    }
    
    /**
     * @description       : Response model for account documents API endpoint.
     */
    public class AccountDocumentsResponse {
        public List<DocumentInfo> documents;
    }
    
    /**
     * @description       : Response model for account document content API endpoint containing PDF data.
     */
    public class DocumentContentResponse {
        public String content;
    }
    
    /**
     * @description       : Response model for payment accounts API endpoint.
     */
    public class PaymentAccountsResponse {
        public List<PaymentAccount> paymentAccounts;
    }
    
    /**
     * @description       : Response model for scheduled payments API endpoint.
     */
    public class ScheduledPaymentsResponse {
        public List<payments> payments;
    }
    
    /**
     * @description       : Response model for invoice payment data API endpoint.
     */
    public class OpenItemsResponse {
        public List<OpenItem> openItems;
    }
    
    /**
     * @description       : Response model for payment creation API endpoint containing confirmation details.
     */
    public class CreatePaymentResponse {
        public String paymentId; //US 103544 confirmationNumber
        public String accountId;
        public String cardLastFour;
    }
}