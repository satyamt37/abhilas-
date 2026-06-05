/**
 * @description Unified Data Mapper for all OCA-related objects.
 *              Consolidates mapping logic for Account, Contact, Online_Credit_Application__c,
 *              and Online_Credit_Application_Owner__c based on Field_Mapping_MERGED_full.csv.
 *              Provides public methods for each object's mapping and private helper methods for field groups.
 * @author Auto-generated
 * @date 2026-02-15
 * @modified 2026-02-16 - Combined all mapper classes into single unified mapper
 */
public with sharing class OCA_Credit_AI_DataMapper {

    // ─── Constants ───────────────────────────────────────────────────
    private static final String OCA_STATUS_SUBMITTED = 'Submitted';
    private static final String OCA_GLOBAL_RECORD_TYPE_NAME = 'OCA_Global_Record_Type';
    private static final String ACCOUNT_PROSPECT_RECORD_TYPE_NAME = 'Prospect_Account_Type';
    private static final String CO_APPLICANT_TYPE_INDIVIDUAL = 'Individual';

    /**
     * @description Retrieves the OCA Global Record Type Id using Schema describe
     * @return Id of the OCA_Global_Record_Type
     */
    private static Id getOcaGlobalRecordTypeId() {
        return Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByDeveloperName()
            .get(OCA_GLOBAL_RECORD_TYPE_NAME).getRecordTypeId();
    }

    /**
     * @description Retrieves the Account Prospect Record Type Id using Schema describe
     * @return Id of the Prospect_Account_Type
     */
    private static Id getAccountProspectRecordTypeId() {
        return Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(ACCOUNT_PROSPECT_RECORD_TYPE_NAME).getRecordTypeId();
    }

    // ═══════════════════════════════════════════════════════════════
    // ACCOUNT MAPPING
    // ═══════════════════════════════════════════════════════════════

    /**
     * @description Maps request data to an Account SObject
     * @param request The deserialized request wrapper
     * @return Populated Account record ready for DML
     */
    public static Account mapAccount(OCA_Credit_AI_SubmitRequestWrapper request) {
        Account acct = new Account();

        // Set RecordType to Prospect_Account_Type
        acct.RecordTypeId = getAccountProspectRecordTypeId();

        mapBusinessDetailsToAccount(request.businessDetails, acct);
        mapBusinessAddressToAccount(request.businessAddress, acct);
        mapBusinessInformationToAccount(request.businessInformation, acct);
        mapPreliminaryQuestionsToAccount(request.preliminaryQuestions, acct);

        return acct;
    }

    /**
     * @description Maps businessDetails fields to Account
     *   businessDetails.legalBusinessName  -> Account.Name
     *   businessDetails.businessType       -> Account.Business_Type__c
     *   businessDetails.country            -> Account.Billing_Country_OCA__c
     * @param details The business details from the request
     * @param acct The Account object to populate
     */
    private static void mapBusinessDetailsToAccount(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessDetails details,
        Account acct
    ) {
        if (details == null) {
            return;
        }

        acct.Name = details.legalBusinessName;
        acct.Business_Type__c = details.businessType;
        acct.Billing_Country_OCA__c = details.country;
    }

    /**
     * @description Maps businessAddress fields to Account shipping + billing addresses
     *   businessAddress.street               -> Account.ShippingStreet
     *   businessAddress.city                 -> Account.ShippingCity
     *   businessAddress.state                -> Account.ShippingState
     *   businessAddress.country              -> Account.ShippingCountry
     *   businessAddress.zipPostalCode        -> Account.ShippingPostalCode
     *   businessAddress.billingAddress.street -> Account.BillingStreet
     *   businessAddress.billingAddress.city   -> Account.BillingCity
     *   businessAddress.billingAddress.state  -> Account.BillingState
     *   businessAddress.billingAddress.country-> Account.BillingCountry
     *   businessAddress.billingAddress.zipPostalCode -> Account.BillingPostalCode
     * @param address The business address from the request
     * @param acct The Account object to populate
     */
    private static void mapBusinessAddressToAccount(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessAddress address,
        Account acct
    ) {
        if (address == null) {
            return;
        }

        // Physical address -> Shipping address fields
        acct.ShippingStreet = address.street;
        acct.ShippingCity = address.city;
        acct.ShippingState = address.state;
        acct.ShippingCountry = address.country;
        acct.ShippingPostalCode = address.zipPostalCode;

        // Billing address
        if (address.billingAddressSameAsPhysical == true) {
            // Copy physical address to billing
            acct.BillingStreet = address.street;
            acct.BillingCity = address.city;
            acct.BillingState = address.state;
            acct.BillingCountry = address.country;
            acct.BillingPostalCode = address.zipPostalCode;
        } else if (address.billingAddress != null) {
            acct.BillingStreet = address.billingAddress.street;
            acct.BillingCity = address.billingAddress.city;
            acct.BillingState = address.billingAddress.state;
            acct.BillingCountry = address.billingAddress.country;
            acct.BillingPostalCode = address.billingAddress.zipPostalCode;
        }
    }

    /**
     * @description Maps businessInformation fields to Account
     *   businessInformation.legalBusinessName  -> Account.Name (override if present)
     *   businessInformation.tradeName          -> Account.Cust_DBA__c
     *   businessInformation.businessDescription-> Account.Description
     *   businessInformation.industry           -> Account.OCA_Industry__c
     *   businessInformation.businessStartDate  -> Account.Cust_Business_Start_Date__c
     *   businessInformation.registryId         -> Account.Registry_ID__c
     * @param info The business information from the request
     * @param acct The Account object to populate
     */
    private static void mapBusinessInformationToAccount(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessInformation info,
        Account acct
    ) {
        if (info == null) {
            return;
        }

        // businessInformation.legalBusinessName takes precedence if Account.Name not yet set
        if (String.isBlank(acct.Name) && String.isNotBlank(info.legalBusinessName)) {
            acct.Name = info.legalBusinessName;
        }
        acct.Cust_DBA__c = info.tradeName;
        acct.Description = info.businessDescription;
        acct.OCA_Industry__c = info.industry;
        acct.Registry_ID__c = info.registryId;

        // Cust_Business_Start_Date__c is a String field, assign directly
        acct.Cust_Business_Start_Date__c = info.businessStartDate;
    }

    /**
     * @description Maps preliminaryQuestions fields to Account
     *   preliminaryQuestions.dealerCode           -> Account.Dealer_Code__c
     *   preliminaryQuestions.dealerCustomerNumber  -> Account.DCN__c
     * @param questions The preliminary questions from the request
     * @param acct The Account object to populate
     */
    private static void mapPreliminaryQuestionsToAccount(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPreliminaryQuestions questions,
        Account acct
    ) {
        if (questions == null) {
            return;
        }

        acct.Dealer_Code__c = questions.dealerCode;
        acct.DCN__c = questions.dealerCustomerNumber;
    }

    // ═══════════════════════════════════════════════════════════════
    // CONTACT MAPPING
    // ═══════════════════════════════════════════════════════════════

    /**
     * @description Maps request data to a Contact SObject
     * @param request The deserialized request wrapper
     * @param accountId The Id of the parent Account to link this Contact to
     * @return Populated Contact record ready for DML
     */
    public static Contact mapContact(OCA_Credit_AI_SubmitRequestWrapper request, Id accountId) {
        Contact con = new Contact();
        con.AccountId = accountId;

        mapPrimaryContactToContact(request.primaryContact, con);
        mapHomeAddressToContact(request.homeAddress, con);

        return con;
    }

    /**
     * @description Maps primaryContact fields to Contact
     *   primaryContact.legalFirstName  -> Contact.FirstName
     *   primaryContact.legalMiddleName -> Contact.Middle_Name__c
     *   primaryContact.legalLastName   -> Contact.LastName
     *   primaryContact.title           -> Contact.Title
     *   primaryContact.email           -> Contact.Email
     *   primaryContact.phoneNumber     -> Contact.MobilePhone (if isMobilePhone=true) or Contact.Phone (if isMobilePhone=false)
     *   primaryContact.dateOfBirth     -> Contact.Birthdate
     *   primaryContact.currencyCode    -> Contact.CurrencyIsoCode
     * @param primary The primary contact from the request
     * @param con The Contact object to populate
     */
    private static void mapPrimaryContactToContact(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact primary,
        Contact con
    ) {
        if (primary == null) {
            return;
        }

        con.FirstName = primary.legalFirstName;
        con.Middle_Name__c = primary.legalMiddleName;
        con.LastName = primary.legalLastName;
        con.Title = primary.title;
        con.Email = primary.email;
        
        // Map phone number based on isMobilePhone flag
        if (primary.isMobilePhone) {
            con.MobilePhone = primary.phoneNumber;
        } else {
            con.Phone = primary.phoneNumber;
        }
        
        con.CurrencyIsoCode = primary.currencyCode;

        // Date conversion for dateOfBirth
        if (String.isNotBlank(primary.dateOfBirth)) {
            try {
                con.Birthdate = Date.valueOf(primary.dateOfBirth);
            } catch (Exception e) {
                // Invalid dateOfBirth format, field will remain null
                con.Birthdate = null;
            }
        }
    }

    /**
     * @description Maps homeAddress fields to Contact mailing address
     *   homeAddress.street         -> Contact.MailingStreet
     *   homeAddress.city           -> Contact.MailingCity
     *   homeAddress.state          -> Contact.MailingState
     *   homeAddress.country        -> Contact.MailingCountry
     *   homeAddress.zipPostalCode  -> Contact.MailingPostalCode
     * @param address The home address from the request
     * @param con The Contact object to populate
     */
    private static void mapHomeAddressToContact(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitHomeAddress address,
        Contact con
    ) {
        if (address == null) {
            return;
        }

        con.MailingStreet = address.street;
        con.MailingCity = address.city;
        con.MailingState = address.state;
        con.MailingCountry = address.country;
        con.MailingPostalCode = address.zipPostalCode;
    }

    // ═══════════════════════════════════════════════════════════════
    // ONLINE CREDIT APPLICATION MAPPING
    // ═══════════════════════════════════════════════════════════════

    /**
     * @description Maps request data to an Online_Credit_Application__c SObject
     * @param request The deserialized request wrapper
     * @param accountId The Id of the parent Account
     * @param contactId The Id of the primary Contact
     * @return Populated Online_Credit_Application__c record ready for DML
     */
    public static Online_Credit_Application__c mapOCA(
        OCA_Credit_AI_SubmitRequestWrapper request,
        Id accountId,
        Id contactId
    ) {
        Online_Credit_Application__c oca = new Online_Credit_Application__c();

        // Set relationships
        oca.Account__c = accountId;
        oca.Business_Contact__c = contactId;

        // Set Status and RecordType
        oca.Status__c = OCA_STATUS_SUBMITTED;
        oca.OCA_Submitted_Date__c = Date.today();
        oca.RecordTypeId = getOcaGlobalRecordTypeId();

        mapBusinessDetailsToOCA(request.businessDetails, oca);
        mapFinancingToOCA(request.financing, oca);
        mapBusinessInformationToOCA(request.businessInformation, oca);
        mapBusinessAddressToOCA(request.businessAddress, oca);
        mapPreliminaryQuestionsToOCA(request.preliminaryQuestions, oca);
        mapPrimaryContactFieldsToOCA(request.primaryContact, oca);

        return oca;
    }

    /**
     * @description Maps businessDetails fields to OCA
     *   businessDetails.businessType        -> Business_Type__c
     *   businessDetails.ocaApplicationType  -> Application_Type__c
     *   businessDetails.ocaLocale           -> OCA_Locale__c
     * @param details The business details from the request
     * @param oca The Online_Credit_Application__c object to populate
     */
    private static void mapBusinessDetailsToOCA(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessDetails details,
        Online_Credit_Application__c oca
    ) {
        if (details == null) {
            return;
        }

        oca.Business_Type__c = details.businessType;
        oca.Application_Type__c = details.ocaApplicationType;
        oca.Application_Method__c = details.ocaApplicationType;
        oca.OCA_Locale__c = details.ocaLocale;
    }

    /**
     * @description Maps financing fields to OCA
     *   financing.creditLimit        -> Credit_Amount__c
     *   financing.currencyCode       -> CurrencyIsoCode
     *   financing.billingPreference  -> Billing_Preference__c
     *   financing.reasonForCatCard   -> Reason_for_Cat_Card__c
     *   financing.skipIdv            -> Skip_IDV__c
     *   financing.skipPersonalBureau -> Do_not_pull_CBR__c
     *   financing.productOfInterest -> Work_Tools__c, Rental__c, Parts_Sevices__c, Equipment__c
     * @param fin The financing information from the request
     * @param oca The Online_Credit_Application__c object to populate
     */
    private static void mapFinancingToOCA(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitFinancing fin,
        Online_Credit_Application__c oca
    ) {
        if (fin == null) {
            return;
        }

        oca.Credit_Amount__c = fin.creditLimit;
        oca.CurrencyIsoCode = fin.currencyCode;
        oca.Billing_Preference__c = fin.billingPreference;
        oca.Reason_for_Cat_Card__c = fin.reasonForCatCard;
        // Note: Skip_IDV__c and Do_not_pull_CBR__c are on Owner object, not OCA
        // oca.Skip_IDV__c = fin.skipIdv;
        // oca.Do_not_pull_CBR__c = fin.skipPersonalBureau;

        // Map productOfInterest list to individual boolean fields
        // Each field is true only if that specific product is in the list, otherwise false
        oca.Work_Tools__c = (fin.productOfInterest != null && fin.productOfInterest.contains('Work Tools'));
        oca.Rental__c = (fin.productOfInterest != null && fin.productOfInterest.contains('Rental'));
        oca.Parts_Sevices__c = (fin.productOfInterest != null && fin.productOfInterest.contains('Parts and Service'));
        oca.Equipment__c = (fin.productOfInterest != null && fin.productOfInterest.contains('Equipment'));
    }

    /**
     * @description Maps businessInformation fields to OCA
     *   businessInformation.businessFaxNumber         -> Business_Fax_Number__c
     *   businessInformation.businessPhoneNumber        -> Business_Phone__c
     *   businessInformation.federalTaxId               -> Federal_Tax_ID_Number__c
     *   businessInformation.priorBankruptcy            -> Prior_Bankruptcy__c
     *   businessInformation.yearOfBankruptcyFiling     -> Bankruptcy_Description__c
     *   businessInformation.stateIncorporated          -> State_Incorporated__c
     *   businessInformation.salesTaxExempt             -> Sales_Tax_Exempt__c
     *   businessInformation.doNotPullBusinessBureaus   -> Do_not_pull_business_bureaus__c
     * @param info The business information from the request
     * @param oca The Online_Credit_Application__c object to populate
     */
    private static void mapBusinessInformationToOCA(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessInformation info,
        Online_Credit_Application__c oca
    ) {
        if (info == null) {
            return;
        }

        oca.Business_Fax_Number__c = info.businessFaxNumber;
        oca.Business_Phone__c = info.businessPhoneNumber;
        oca.Federal_Tax_ID_Number__c = info.federalTaxId;
        oca.Prior_Bankruptcy__c = info.priorBankruptcy;
        oca.State_Incorporated__c = info.stateIncorporated;
        oca.Sales_Tax_Exempt__c = info.salesTaxExempt;
        oca.Do_not_pull_business_bureaus__c = info.doNotPullBusinessBureaus;

        // Year of bankruptcy filing -> Bankruptcy_Description__c
        if (info.yearOfBankruptcyFiling != null && info.yearOfBankruptcyFiling > 0) {
            oca.Bankruptcy_Description__c = String.valueOf(info.yearOfBankruptcyFiling);
        }
    }

    /**
     * @description Maps businessAddress fields to OCA
     *   businessAddress.billingAddressSameAsPhysical -> Billing_Address_same_as_Physical_Address__c
     * @param address The business address from the request
     * @param oca The Online_Credit_Application__c object to populate
     */
    private static void mapBusinessAddressToOCA(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessAddress address,
        Online_Credit_Application__c oca
    ) {
        if (address == null) {
            return;
        }

        oca.Billing_Address_same_as_Physical_Address__c = address.billingAddressSameAsPhysical;
    }

    /**
     * @description Maps preliminaryQuestions fields to OCA
     *   preliminaryQuestions.dealerSalesperson       -> Dealer_Salesperson__c
     *   preliminaryQuestions.wasReceivedFromCatDealer-> isJointApp__c
     * 
     * Note: Dealer_Name__c is a lookup field to Account and must be set in the Service layer
     *       after querying for the dealer Account using dealerCode.
     * @param questions The preliminary questions from the request
     * @param oca The Online_Credit_Application__c object to populate
     */
    private static void mapPreliminaryQuestionsToOCA(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPreliminaryQuestions questions,
        Online_Credit_Application__c oca
    ) {
        if (questions == null) {
            return;
        }

        // Dealer_Name__c is a lookup - handle in Service layer with dealer Account query
        oca.Dealer_Salesperson__c = questions.dealerSalesperson;
        oca.isJointApp__c = questions.wasReceivedFromCatDealer;
    }

    /**
     * @description Maps primaryContact fields that go to the OCA object
     *   primaryContact.yearsAsOwnerOfBusiness -> Years_as_owner_of_the_business__c
     * @param primary The primary contact from the request
     * @param oca The Online_Credit_Application__c object to populate
     */
    private static void mapPrimaryContactFieldsToOCA(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact primary,
        Online_Credit_Application__c oca
    ) {
        if (primary == null) {
            return;
        }

        oca.Years_as_owner_of_the_business__c = primary.yearsAsOwnerOfBusiness;
    }

    // ═══════════════════════════════════════════════════════════════
    // CO-APPLICANT CONTACT MAPPING
    // ═══════════════════════════════════════════════════════════════

    /**
     * @description Maps co-applicant data to Contact SObjects
     * @param coApplicants List of co-applicant data from the request
     * @param accountId The Id of the parent Account to link each Contact to
     * @return List of populated Contact records ready for DML
     */
    public static List<Contact> mapCoApplicantContacts(
        List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant> coApplicants,
        Id accountId
    ) {
        List<Contact> contacts = new List<Contact>();

        if (coApplicants == null || coApplicants.isEmpty()) {
            return contacts;
        }

        for (OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp : coApplicants) {
            Contact con = new Contact();
            con.AccountId = accountId;
            mapCoApplicantToContact(coApp, con);
            contacts.add(con);
        }

        return contacts;
    }

    /**
     * @description Maps co-applicant fields to Contact
     *   coApplicant.legalFirstName  -> Contact.FirstName
     *   coApplicant.legalMiddleName -> Contact.Middle_Name__c
     *   coApplicant.legalLastName   -> Contact.LastName
     *   coApplicant.title           -> Contact.Title
     *   coApplicant.email           -> Contact.Email
     * @param coApp The co-applicant from the request
     * @param con The Contact object to populate
     */
    private static void mapCoApplicantToContact(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp,
        Contact con
    ) {
        con.FirstName = coApp.legalFirstName;
        con.Middle_Name__c = coApp.legalMiddleName;
        con.LastName = coApp.legalLastName;
        con.Title = coApp.title;
        con.Email = coApp.email;
    }

    // ═══════════════════════════════════════════════════════════════
    // OWNER MAPPING
    // ═══════════════════════════════════════════════════════════════

    /**
     * @description Maps primary contact data to an OCA Owner record (Is_Primary__c = true)
     * @param request The deserialized request wrapper
     * @param contactId The Id of the related Contact record
     * @param ocaId The Id of the Online_Credit_Application__c record
     * @return Populated Online_Credit_Application_Owner__c record for the primary contact
     */
    public static Online_Credit_Application_Owner__c mapPrimaryOwner(
        OCA_Credit_AI_SubmitRequestWrapper request,
        Id contactId,
        Id ocaId
    ) {
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();

        // Set relationships
        owner.Contact__c = contactId;
        owner.Online_Credit_Application__c = ocaId;
        owner.Is_Primary__c = true;

        mapPrimaryContactFieldsToOwner(request.primaryContact, owner);
        mapSignatureFieldsToOwner(request.signature, owner);

        return owner;
    }

    /**
     * @description Maps co-applicant data to OCA Owner records (Is_Primary__c = false)
     * @param coApplicants List of co-applicant data from the request
     * @param ocaId The Id of the Online_Credit_Application__c record
     * @param contactIds List of Contact Ids corresponding to each co-applicant (by index)
     * @return List of Online_Credit_Application_Owner__c records for co-applicants
     */
    public static List<Online_Credit_Application_Owner__c> mapCoApplicantOwners(
        List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant> coApplicants,
        Id ocaId,
        List<Id> contactIds
    ) {
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();

        if (coApplicants == null || coApplicants.isEmpty()) {
            return owners;
        }

        for (Integer i = 0; i < coApplicants.size(); i++) {
            OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp = coApplicants[i];
            Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
            owner.Online_Credit_Application__c = ocaId;
            owner.Is_Primary__c = false;

            // Link to corresponding Contact record
            if (contactIds != null && i < contactIds.size()) {
                owner.Contact__c = contactIds[i];
            }

            mapCoApplicantFieldsToOwner(coApp, owner);
            owners.add(owner);
        }

        return owners;
    }

    /**
     * @description Maps primaryContact fields to OCA Owner
     *   primaryContact.legalFirstName                -> First_Name__c
     *   primaryContact.legalLastName                 -> Last_Name__c
     *   primaryContact.dateOfBirth                   -> Date_of_Birth__c
     *   primaryContact.socialSecurityNumber           -> Social_Security_Number__c
     *   primaryContact.businessOwnershipPercentage    -> of_Ownership__c
     *   primaryContact.annualIncome                   -> Annual_Income__c
     *   primaryContact.netWorth                       -> Net_Worth__c
     *   primaryContact.doNotPullConsumerBureauReport  -> Do_not_pull_CBR__c
     *   primaryContact.idCheckComplete                -> ID_Check_Complete__c (Yes/No/Failed)
     *                                                    also derives Risk_Inform_Search__c:
     *                                                    Yes -> Passed, No/Failed -> Callout Failed
     *   primaryContact.isMobilePhone                  -> Is_this_a_mobile_phone__c
     * @param primary The primary contact from the request
     * @param owner The Online_Credit_Application_Owner__c object to populate
     */
    private static void mapPrimaryContactFieldsToOwner(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact primary,
        Online_Credit_Application_Owner__c owner
    ) {
        if (primary == null) {
            return;
        }

        owner.First_Name__c = primary.legalFirstName;
        owner.Last_Name__c = primary.legalLastName;
        owner.Social_Security_Number__c = primary.socialSecurityNumber;
        owner.of_Ownership__c = primary.businessOwnershipPercentage;
        owner.Annual_Income__c = primary.annualIncome;
        owner.Net_Worth__c = primary.netWorth;
        owner.Do_not_pull_CBR__c = primary.doNotPullConsumerBureauReport;
        // ID_Check_Complete__c picklist values (Yes/No/Failed) align directly with the OAS enum.
        // Leave null when idCheckComplete is blank/null (field not provided in request, e.g. AU locale).
        if (String.isNotBlank(primary.idCheckComplete)) {
            owner.ID_Check_Complete__c = primary.idCheckComplete;
            // Mirror the Risk_Inform_Search__c logic from GC_OCA_CreateOCA_Application flow:
            //   Yes     -> Passed
            //   No      -> Callout Failed
            //   Failed  -> Callout Failed
            owner.Risk_Inform_Search__c = (primary.idCheckComplete == 'Yes') ? 'Passed' : 'Callout Failed';
        }
        owner.Is_this_a_mobile_phone__c = primary.isMobilePhone ? 'Yes' : 'No';

        // Date_of_Birth__c is EncryptedText - assign string directly
        owner.Date_of_Birth__c = primary.dateOfBirth;
    }

    /**
     * @description Maps signature fields to OCA Owner
     *   signature.isConsentedToSign -> Signed__c
     * @param sig The signature information from the request
     * @param owner The Online_Credit_Application_Owner__c object to populate
     */
    private static void mapSignatureFieldsToOwner(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitSignature sig,
        Online_Credit_Application_Owner__c owner
    ) {
        if (sig == null) {
            return;
        }

        owner.Signed__c = sig.isConsentedToSign;
    }

    /**
     * @description Maps co-applicant fields to OCA Owner
     *   coApplicant.legalFirstName               -> First_Name__c
     *   coApplicant.legalLastName                -> Last_Name__c
     *   coApplicant.email                        -> Business_Email__c
     *   coApplicant.businessOwnershipPercentage  -> of_Ownership__c
     *   coApplicant.isConsentedToSign            -> Signed__c
     *   (Constant) 'Individual'                  -> Co_Applicant_Type__c
     * @param coApp The co-applicant from the request
     * @param owner The Online_Credit_Application_Owner__c object to populate
     */
    private static void mapCoApplicantFieldsToOwner(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp,
        Online_Credit_Application_Owner__c owner
    ) {
        owner.First_Name__c = coApp.legalFirstName;
        owner.Last_Name__c = coApp.legalLastName;
        owner.Business_Email__c = coApp.email;
        owner.of_Ownership__c = coApp.businessOwnershipPercentage;
        owner.Signed__c = coApp.isConsentedToSign;
        owner.Co_Applicant_Type__c = CO_APPLICANT_TYPE_INDIVIDUAL;
    }
}