/**
 * @description Wrapper classes for the OCA Submit API request body.
 *              Maps to the SubmitOcaRequestBody schema from onlineCredit-v2-oas.yaml.
 *              Used for JSON deserialization of the incoming REST request.
 * @author Auto-generated
 * @date 2026-02-15
 */
public with sharing class OCA_Credit_AI_SubmitRequestWrapper {

    // ─── Top-Level Request ───────────────────────────────────────────
    public SubmitBusinessDetails businessDetails;
    public SubmitPreliminaryQuestions preliminaryQuestions;
    public SubmitFinancing financing;
    public SubmitPrimaryContact primaryContact;
    public SubmitHomeAddress homeAddress;
    public SubmitBusinessAddress businessAddress;
    public SubmitBusinessInformation businessInformation;
    public SubmitSignature signature;
    public List<SubmitCoApplicant> coApplicants;

    // ─── Business Details ────────────────────────────────────────────
    /**
     * @description Wrapper for business details section of the OCA submission.
     *              Contains basic business identification and application type information.
     */
    public class SubmitBusinessDetails {
        public String legalBusinessName;
        public String country;
        public String businessType;
        public String ocaApplicationType;
        public String ocaLocale;
    }

    // ─── Preliminary Questions ───────────────────────────────────────
    /**
     * @description Wrapper for preliminary questions section.
     *              Captures dealer information and initial qualification data.
     */
    public class SubmitPreliminaryQuestions {
        public String dealer;
        public String dealerCode;
        public Boolean wasReceivedFromCatDealer;
        public String dealerCustomerNumber;
        public String dealerSalesperson;
    }

    // ─── Financing ───────────────────────────────────────────────────
    /**
     * @description Wrapper for financing details section.
     *              Contains credit limit, billing preferences, and product interests.
     */
    public class SubmitFinancing {
        public String currencyCode;
        public Decimal creditLimit;
        public String billingPreference;
        public String reasonForCatCard;
        public List<String> productOfInterest;
        public Boolean skipIdv;
        public Boolean skipPersonalBureau;
    }

    // ─── Primary Contact ─────────────────────────────────────────────
    /**
     * @description Wrapper for primary contact/applicant information.
     *              Contains personal identification, contact details, and financial information.
     */
    public class SubmitPrimaryContact {
        public String legalFirstName;
        public String legalMiddleName;
        public String legalLastName;
        public String title;
        public String email;
        public Boolean isMobilePhone;
        public String phoneNumber;
        public Integer yearsAsOwnerOfBusiness;
        public String idCheckComplete;
        public Boolean doNotPullConsumerBureauReport;
        public String dateOfBirth;
        public String socialSecurityNumber;
        public String businessOwnershipPercentage;
        public String currencyCode;
        public String netWorth;
        public String annualIncome;
    }

    // ─── Home Address ────────────────────────────────────────────────
    /**
     * @description Wrapper for primary contact's home address.
     *              Contains residential address information.
     */
    public class SubmitHomeAddress {
        public String country;
        public String state;
        public String street;
        public String city;
        public String zipPostalCode;
    }

    // ─── Business Address ────────────────────────────────────────────
    /**
     * @description Wrapper for business physical address.
     *              Contains business location and optional billing address.
     */
    public class SubmitBusinessAddress {
        public String country;
        public String state;
        public String street;
        public String city;
        public String zipPostalCode;
        public Boolean billingAddressSameAsPhysical;
        public SubmitBillingAddress billingAddress;
    }

    // ─── Billing Address (nested in Business Address) ────────────────
    /**
     * @description Wrapper for billing address when different from physical address.
     *              Nested within SubmitBusinessAddress.
     */
    public class SubmitBillingAddress {
        public String country;
        public String state;
        public String street;
        public String city;
        public String zipPostalCode;
    }

    // ─── Business Information ────────────────────────────────────────
    /**
     * @description Wrapper for detailed business information.
     *              Contains business registration, industry, and operational details.
     */
    public class SubmitBusinessInformation {
        public String legalBusinessName;
        public String tradeName;
        public String businessDescription;
        public String industry;
        public String businessStartDate;
        public Decimal businessFaxNumber;
        public String businessPhoneNumber;
        public String priorBankruptcy;
        public Integer yearOfBankruptcyFiling;
        public String federalTaxId;
        public String registryId;
        public String stateIncorporated;
        public Boolean salesTaxExempt;
        public Boolean doNotPullBusinessBureaus;
    }

    // ─── Signature ───────────────────────────────────────────────────
    /**
     * @description Wrapper for applicant signature information.
     *              Contains signer identification and consent confirmation.
     */
    public class SubmitSignature {
        public String legalFirstName;
        public String legalMiddleName;
        public String legalLastName;
        public Boolean isConsentedToSign;
    }

    // ─── Co-Applicant ────────────────────────────────────────────────
    /**
     * @description Wrapper for co-applicant information.
     *              Contains additional business owner/authorized user details.
     */
    public class SubmitCoApplicant {
        public String legalFirstName;
        public String legalMiddleName;
        public String legalLastName;
        public String title;
        public String email;
        public String businessOwnershipPercentage;
        public Boolean isConsentedToSign;
        public Boolean isAuthorizedUser;
    }
}