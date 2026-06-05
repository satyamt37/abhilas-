/**
 * @description       : API Models for Cat Central Retail APIs.
 *                     
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatCentral_RetailApiModels {
    
    /**
     * @description       : Standard API response wrapper that handles both success and error responses
     *                      with appropriate HTTP status codes and JSON serialization.
     */
    public class ApiResponse {
        public Integer statusCode = 200;
        public String body;
        
        /**
         * @description       : Constructor for success responses with data payload.
         * @param data        : Object to be serialized as JSON response body
         */
        public ApiResponse(Object data) {
            this.body = JSON.serialize(data);
        }
        
        /**
         * @description       : Constructor for error responses with status code and error details.
         * @param code        : HTTP status code
         * @param errorCode   : Application-specific error code
         * @param message     : Error description message
         */
        public ApiResponse(Integer code, String errorCode, String message) {
            this.statusCode = code;
            ErrorResponse error = new ErrorResponse();
            error.code = errorCode;
            error.description = message;
            this.body = JSON.serialize(error);
        }
        
        /**
         * @description       : Constructor for detailed error responses with additional information.
         * @param code        : HTTP status code
         * @param errorCode   : Application-specific error code
         * @param message     : Error description message
         * @param details     : List of additional error details
         */
        public ApiResponse(Integer code, String errorCode, String message, List<AdditionalInfo> details) {
            this.statusCode = code;
            ErrorResponse error = new ErrorResponse();
            error.code = errorCode;
            error.description = message;
            error.details = details;
            this.body = JSON.serialize(error);
        }
    }
    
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
    
    // ========== Contract Summary Models ==========
    
    /**
     * @description       : Response model for GET /contracts/summary endpoint.
     *                      Matches Swagger GetContractResponse schema.
     */
    public class GetContractSummaryResponse {
        public List<ContractSummary> contracts;
    }
    
    /**
     * @description       : Contract summary model
     *                      Contains essential contract information for summary display.
     */
    public class ContractSummary {
        public String contractId;
        public String contractNumber;
        public String nickname;
        public Decimal nextPaymentAmount;
        public String dueDate;
        public String currencyCode;
        public Boolean isAutoPay;
        public Boolean isPastDue;
    }

    // ========== Contract Details Models (GET /contracts/{contractId}) ==========

    /**
     * @description       : Response model for GET /contracts/{contractId} - ContractDetailsResponse.
     *                      
     */
    public class ContractDetailsResponse {
        public String accountName;
        public String contractNumber;
        public String nickname;
        public String operatingUnit;
        public Decimal contractBalance;
        public Decimal grossEquipmentCost;
        public String interestRate;
        public String lastPaymentDate;
        public Decimal lastPaymentAmount;
        public String nextScheduledPaymentDate;
        public Decimal nextScheduledPaymentAmount;
        public String autoPayDay;
        public List<ContractEquipmentItem> equipment;
        public ContractBillingInfo billingInformation;
        public String paymentOptionsHtml;
        public String currencyCode;
    }

    /**
     * @description       : Equipment item on a contract - model, name, serialNumber.
     */
    public class ContractEquipmentItem {
        public String model;
        public String name;
        public String serialNumber;
    }

    /**
     * @description       : Request body for PATCH /contracts/{contractId} - update contract nickname.
     *                      Maps to Contract_c__c.MCF_Custom_Contract_Title__c (max 100 chars).
     */
    public class PatchContractRequest {
        public String nickname;
    }

    /**
     * @description       : Billing info - address lines, city, state, zipCode.
     */
    public class ContractBillingInfo {
        public String addressLine1;
        public String addressLine2;
        public String city;
        public String state;
        public String zipCode;
    }
     // ========== Payment History Models ==========

    /**
     * @description       : Response model for GET /contracts/{contractId}/payment/history.
     */
    public class GetPaymentHistoryResponse {
        public List<PaymentHistoryItem> payments;
    }

    /**
     * @description       : Single payment item in payment history.
     */
    public class PaymentHistoryItem {
        public String paymentId;
        public String contractNumber;
        public PaymentDetails paymentDetails;
        public ProcessedPaymentInfo processedPaymentInfo;
        public List<PaymentAllocation> paymentAllocations;
        // New: open items detail returned per payment in payment history response.
        public List<PaymentOpenItem> openItems;
    }

    /**
     * @description       : Payment details (scheduled date and amount).
     */
    public class PaymentDetails {
        public String scheduledPaymentDate;
        public Decimal paymentAmount;
    }

    /**
     * @description       : Processed payment dates (entered and actuated).
     */
    public class ProcessedPaymentInfo {
        public String paymentEnteredDate;
        public String paymentActuatedDate;
    }

    /**
     * @description       : Allocation of payment (amount and applyTo).
     */
    public class PaymentAllocation {
        public Decimal allocatedAmount;
        public String applyTo;
    }

    /**
     * @description       : Open item information returned as part of payment history for a given payment.
     *                      
     */
    public class PaymentOpenItem {
        public String paymentType;
        public String paymentTypeTranslated;
        public String openItemDueDate;
        public List<PaymentOpenItemInvoice> invoices;
        public Decimal openItemAmount;
        public Decimal openItemTaxAmount;
        public Decimal totalDueAmount;
        public Decimal amountApplied;
        public Decimal amountRemaining;
        public String currencyCode;
    }

    public class PaymentOpenItemInvoice {
        public String invoiceNumber;
        public Decimal invoiceAmount;
    }

    // ========== Invoice List Models (GET /contracts/{contractId}/invoices) ==========
    /**
     * @description       : Response model for GET /contracts/{contractId}/invoices - InvoiceList schema.
     *                      List of invoices for a given contract (Cat Central / retailAccounts API).
     */
    public class InvoiceListResponse {
        public List<InvoiceListItem> invoices;
    }
    /**
     * @description       : Single invoice item: invoiceNumber, accountName, dueDate, invoiceAmount.
     */
    public class InvoiceListItem {
        public String invoiceNumber;
        public String accountName;
        public String dueDate;
        public Decimal invoiceAmount;
    }
    public class OpenItemHistoryResponse {
        public List<OpenItem> openItems;
    }
    public class OpenItem {
        public String contractNumber;
        public String streamGroupName;
        public String streamGroupNameLocal;
        public String dueDate;
        public Decimal openItemAmount;
        public Decimal openItemTaxAmount;
        public Decimal totalDueAmount;
        public Decimal amountApplied;
        public Decimal amountRemaining;
        public String currencyCode;
        public List<Invoice> invoices;
    }
    public class Invoice {
        public String invoiceNumber;
        public Decimal invoiceAmount;
    }
    // ========== Payment Accounts Models (GET /contracts/{contractId}/paymentAccounts) ==========
    /**
     * @description       : Response model for GET /contracts/{contractId}/paymentAccounts.
     */
    public class GetPaymentAccountsResponse {
        public List<PaymentAccount> paymentAccounts;
    }
    /**
     * @description       : Single payment account (wallet) record mapped from Western Union wallet info.
     */
    public class PaymentAccount {
        public String paymentAccountId;
        public String accountNumber;
        public String routingNumber;
        public String paymentAccountType;
        public String nickname;
    }

    // ========== Amortization Document (GET /contracts/{contractId}/amortization) ==========

    /**
     * @description       : Response model for GET /contracts/{contractId}/amortization.
     *                      Returns amortization letter PDF and document name for Cat Central.
     */
    public class AmortizationDocumentResponse {
        public String documentName;
        public String documentContent;
    }

    // ========== Payments (POST /contracts/{contractId}/payments) ==========

    /**
     * @description       : Request body for POST /contracts/{contractId}/payments.
     *                      Matches PaymentRequestBody schema in OpenAPI.
     */
    public class PaymentRequestBody {
        public String paymentAccountId;
        public Decimal paymentAmount;
        public String scheduledPaymentDate;
        public Decimal futurePaymentAmount;
        public Decimal principleReductionAmount;
        public String principleReductionType;
        public List<PaymentOpenItemInvoice> openItems;
    }

    /**
     * @description       : Response model for POST /contracts/{contractId}/payments.
     *                      Matches PaymentResponse schema in OpenAPI.
     */
    public class PaymentResponse {
        public String status;
        public String paymentId;
        public String bankName;
    }
}