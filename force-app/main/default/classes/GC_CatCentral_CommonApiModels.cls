/**
 * @description       : API Models for Cat Central Common APIs functionality.
 *                      Contains data models, request/response classes, and core API structures for JWT token-based authentication
 *                      from X-CAT-Authorization header and customer account management operations. User lookup is performed
 *                      using unique federationIdentifier (catRecId) from JWT token claims.
 * @author            : Joe Lee
 * @date              : Feb 2026
 */
public with sharing class GC_CatCentral_CommonApiModels {            
    /**
     * @description       : Account details model containing comprehensive account information
     *                      including balances, payment details, and account status.
     */
    public class accountDetails {
        public String accountId;
        public String accountName;
        //public String accountNumber;
        public String customerNumber;
        public String accountType;
        public String billingType;
        public string catCardLastFourDigits;
    }

    public class accounts {
        public list <accountDetails> accounts;
    }

    public class paymentFeatures {
        public Boolean isRetailPayment;
        public Boolean isRetailPaymentOptions;
        public Boolean isCatCommercialPayment;
        public Boolean isCatCommercialPaymentOptions;
        public Boolean isRetailOpenItems;
        public Boolean isRetailPayoff;
        public Boolean isRetailAmortization;
        public Boolean isRetailContractDocuments;
        public Boolean isTaxInfo;
    }

    public class officeAddress {
        public String streetAddress;
        public String stateCode;
        public String zipCode;
        public String supportPhone;
    }
    
   /* public class countryDetails {
        public Boolean isCatCommercialAvailable;
        public String currencyCode;
        public paymentFeatures featureFlags;
        public String privacyNoticeUrl;
        public officeAddress officeAddress;
       
    }*/
    
    
    /**
     * @description       : Response model for accounts API endpoint.
     */
   public class GetAccountsResponse {
        public List<accountDetails> accounts;
    }
    /**
     * @description       : Response model for countries API endpoint.
     */
    public class GetCountriesResponse {
        public Boolean isCatCommercialAvailable;
        public String currencyCode;
        public paymentFeatures featureFlags;
        public String privacyNoticeUrl;
        public String termsHtml;
        public officeAddress officeAddress;
    }
    
    /**
     * @description       : Response model for GET /users/termsAcceptance.
     *                      Indicates whether the current user has accepted MCF Terms & Conditions.
     */
    public class UserAcceptanceResponse {
        public Boolean isTermsAccepted;
    }

    /**
     * @description       : Request model for PATCH /users/termsAcceptance (Common API).
     *                      Used to update the Terms & Conditions acceptance flag for the current user.
     */
    public class UserAcceptanceRequest {
        public Boolean isTermsAccepted;
    }
    
}