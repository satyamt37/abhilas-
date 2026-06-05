/**
 * @description Wrapper class that constructs and executes the Blaze (EIS) HTTP callout
 *              for Online Credit Applications. Builds the JSON request body based on
 *              OCA data, owners, country, and business type (Paper App, Mexico, AU, US/CA).
 */
public with sharing class GC_OCA_BlazeCalloutWrapper {
    public static final String CANADA_COUNTRY = 'CANADA';
    public static final String US_COUNTRY = 'US';
    public static final String MEXICO_COUNTRY = 'MEXICO';
    public static final List<String> COUNTRIES = new List<String>{CANADA_COUNTRY, US_COUNTRY, MEXICO_COUNTRY};
    public static final String LOCALE_US = 'en_US';
    public static final String LOCALE_AU = 'en_AU';
    public static final String LOCALE_CA = 'en_CA';
    public static final String LOCALE_FR_CA = 'fr_CA';
    public static final String INDIVIDUAL_WITH_BUSINESS_ACTIVITY = 'Individual with business activity';
    public static final String INDIVIDUAL_WITH_BUSINESS_ACTIVITIES = 'Individual with Business Activities';
    public static final String SOLE_PROPRIETOR = 'Sole Proprietor';
    public static final String INDIVIDUAL_TYPE = 'Individual';
    public static final String NA = '#NA';

    /**
     * @description Executes the Blaze HTTP POST callout and returns the deserialized response.
     * @param ocaData The OCA record with related data
     * @param owners List of OCA owners
     * @return GC_OCA_BlazeResponseWrapper the deserialized response, or null on failure
     */
    public static GC_OCA_BlazeResponseWrapper makeBlazeCall(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> owners) {
        GC_OCA_BlazeResponseWrapper respWrap = null;
        String namedCred = 'callout:GISDataPower_FPDMiddleware_BLAZE';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_BLAZE_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_BLAZE_URL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);
        req.setBody(getBlazeCallBody(ocaData, owners));

        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        logDebug('Blaze request body: ' + req.getBody());

        try {
            res = http1.send(req);
            logDebug('Blaze response status: ' + res.getStatusCode() + ' body: ' + res.getBody());

            if (res.getStatusCode() == 200) {
                String jsonStr = res.getBody();
                jsonStr = jsonStr.replaceAll('NEED_MAPPING', '0');
                respWrap = (GC_OCA_BlazeResponseWrapper) JSON.deserialize(jsonStr, GC_OCA_BlazeResponseWrapper.class);
                logDebug('Blaze respWrap: ' + respWrap);
            }
        } catch (System.CalloutException e) {
            logError('Blaze Error: ' + e.getMessage() + ' line: ' + e.getStackTraceString());
            GC_CA_DomainLayer.logError(e, 'Error in Blaze Callout', null);
        }

        return respWrap;
    }

    /**
     * @description Maps state abbreviation to state name from State_or_Territory__c records.
     * @param stateList List of State_or_Territory__c records
     * @return Map of abbreviation to state name
     */
    public static Map<String,String> getStateDescription(List<State_or_Territory__c> stateList) {
        Map<String,String> mapStateANDStateDescription = new Map<String,String>();
        for (State_or_Territory__c st : stateList) {
            mapStateANDStateDescription.put(st.Abbreviation__c, st.name);
        }
        return mapStateANDStateDescription;
    }

    /**
     * @description Maps state abbreviation to bureau abbreviation from State_or_Territory__c records.
     * @param stateList List of State_or_Territory__c records
     * @return Map of state abbreviation to bureau abbreviation
     */
    public static Map<String,String> getStateBureauAbbreviation(List<State_or_Territory__c> stateList) {
        Map<String,String> mapStateANDBureauAbbreviation = new Map<String,String>();
        for (State_or_Territory__c st : stateList) {
            if (st.Bureau_Abbreviation__c != null) {
                mapStateANDBureauAbbreviation.put(st.Abbreviation__c, st.Bureau_Abbreviation__c);
            }
        }
        return mapStateANDBureauAbbreviation;
    }

    /**
     * @description Builds the complete JSON request body for the Blaze callout.
     * @param ocaData The OCA record with related data
     * @param owners List of OCA owners
     * @return Serialized JSON string for the Blaze request
     */
    public static String getBlazeCallBody(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> owners) {
        GC_OCA_BlazeCalloutRequestWrapper wrapper = new GC_OCA_BlazeCalloutRequestWrapper();
        wrapper.requestedCreditLine = Integer.valueOf(ocaData.Credit_Amount__c);
        logDebug('OCA_Locale__c: ' + ocaData.OCA_Locale__c);
        wrapper.country = resolveCountryCode(ocaData.OCA_Locale__c);
        wrapper.transactionId = ocaData.Name;

        wrapper.routingControl = buildRoutingControl(ocaData, owners);
        wrapper.isPaperApp = GC_OCA_Utils.isPaperAppForCallouts(ocaData);

        List<State_or_Territory__c> stateList = [
            SELECT Id, Name, Abbreviation__c, Bureau_Abbreviation__c, Country__r.Name
            FROM State_or_Territory__c
            WHERE Country__r.Name IN :COUNTRIES
        ];
        Map<String,String> stateDescMap = getStateDescription(stateList);
        Map<String,String> stateBureauMap = getStateBureauAbbreviation(stateList);

        cls_business business = buildBusiness(ocaData, stateDescMap, stateBureauMap);
        wrapper.business = business;
        wrapper.scoringRequest = new cls_scoringRequest();
        wrapper.customer = buildCustomer(ocaData, owners, business, stateDescMap, stateBureauMap);

        return JSON.serialize(wrapper);
    }

    // ────────────────────────────────────────────────────────────
    //  Extracted helpers (from getBlazeCallBody)
    // ────────────────────────────────────────────────────────────

    /**
     * @description Resolves the two-letter country code from the OCA locale string.
     * @param locale The OCA_Locale__c value (e.g. en_US, en_CA)
     * @return Two-letter country code (US, CA, MX, AU) or null
     */
    private static String resolveCountryCode(String locale) {
        if (locale.contains('_US')) {
            return 'US';
        } else if (locale.contains('_CA')) {
            return 'CA';
        } else if (locale.contains('_MX')) {
            return 'MX';
        } else if (locale.contains('_AU')) {
            return 'AU';
        }
        return null;
    }

    /**
     * @description Builds the routing control object based on OCA type (Paper App, Mexico, AU).
     * @param ocaData The OCA record
     * @param owners List of OCA owners
     * @return cls_routingControl or null if no special routing needed
     */
    private static cls_routingControl buildRoutingControl(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> owners) {
        if (GC_OCA_Utils.isPaperAppForCallouts(ocaData)) {
            return buildPaperAppRoutingControl(ocaData, owners);
        } else if (ocaData.Mexico_Business_type__c == true) {
            cls_routingControl rc = new cls_routingControl();
            rc.skipBuroDeCreditoBusiness = true;
            rc.skipBuroDeCreditoConsumer = true;
            return rc;
        } else if (ocaData.OCA_Locale__c == LOCALE_AU) {
            cls_routingControl rc = new cls_routingControl();
            rc.skipIllionConsumer = false;
            rc.skipIllionBusiness = false;
            return rc;
        }
        return null;
    }

    /**
     * @description Builds routing control for Paper App scenarios with consumer/business bureau skip flags.
     * @param ocaData The OCA record
     * @param owners List of OCA owners
     * @return cls_routingControl configured for Paper App
     */
    private static cls_routingControl buildPaperAppRoutingControl(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> owners) {
        cls_routingControl rc = new cls_routingControl();

        for (Online_Credit_Application_Owner__c ocaowner : owners) {
            if (ocaowner.Is_Primary__c == true) {
                if (ocaData.OCA_Locale__c == LOCALE_US) {
                    rc.skipExperianConsumer = ocaowner.Do_not_pull_CBR__c;
                } else {
                    rc.skipEquifaxConsumer = ocaowner.Do_not_pull_CBR__c;
                }
            }
        }

        // US 49535 - Paper app do not pull business bureaus tag changes
        logDebug('Do_not_pull_business_bureaus: ' + ocaData.Do_not_pull_business_bureaus__c);

        if (ocaData.Do_not_pull_business_bureaus__c == true) {
            if (ocaData.OCA_Locale__c == LOCALE_US) {
                rc.skipPaynet = true;
                rc.skipExperianBusiness = true;
            }
            if (ocaData.OCA_Locale__c == LOCALE_CA || ocaData.OCA_Locale__c == LOCALE_FR_CA) {
                rc.skipPaynet = true;
                rc.skipEquifaxBusiness = true;
            }
        } else {
            if (ocaData.OCA_Locale__c == LOCALE_US) {
                rc.skipPaynet = false;
                rc.skipExperianBusiness = false;
            }
            if (ocaData.OCA_Locale__c == LOCALE_CA || ocaData.OCA_Locale__c == LOCALE_FR_CA) {
                rc.skipPaynet = false;
                rc.skipEquifaxBusiness = false;
            }
        }
        return rc;
    }

    /**
     * @description Builds the business object for the Blaze request based on OCA data.
     * @param ocaData The OCA record with related Account data
     * @param stateDescMap Map of state abbreviation to description
     * @param stateBureauMap Map of state abbreviation to bureau abbreviation
     * @return cls_business populated with OCA business data
     */
    private static cls_business buildBusiness(Online_Credit_Application__c ocaData, Map<String,String> stateDescMap, Map<String,String> stateBureauMap) {
        cls_business business = new cls_business();

        if (ocaData.Mexico_Business_type__c == true && ocaData.Business_Type__c == SOLE_PROPRIETOR) {
            business.id = ocaData.Id;
            business.businessType = INDIVIDUAL_TYPE;
            business.ocaIndustry = ocaData.Account__r.OCA_Industry__c;
            business.beginYear = ocaData.Account__r.Cust_Business_Start_Date__c == '--' ? null : ocaData.Account__r.Cust_Business_Start_Date__c;
            return business;
        }

        business.id = ocaData.Id;
        business.companyName = ocaData.Account__r.Name;
        if (ocaData.Mexico_Business_type__c == true && ocaData.Business_Type__c == INDIVIDUAL_WITH_BUSINESS_ACTIVITY) {
            business.address = getAddress(ocaData.Account__r.ShippingStreet);
        } else {
            business.address = ocaData.Account__r.ShippingStreet;
        }
        business.city = ocaData.Account__r.ShippingCity;
        // Adding Bureau abbreviation format for MX applications US:46002
        business.state = ocaData.Mexico_Business_type__c == true && stateBureauMap.containsKey(ocaData.Account__r.ShippingState) ? stateBureauMap.get(ocaData.Account__r.ShippingState) : ocaData.Account__r.ShippingState;
        business.billingState = ocaData.Mexico_Business_type__c == true && stateBureauMap.containsKey(ocaData.Account__r.BillingState) ? stateBureauMap.get(ocaData.Account__r.BillingState) : ocaData.Account__r.BillingState;
        if (stateDescMap.containsKey(ocaData.Account__r.ShippingState)) {
            business.state_description = stateDescMap.get(ocaData.Account__r.ShippingState);
        }
        business.zip = ocaData.Account__r.ShippingPostalCode;
        business.country = ocaData.Account__r.ShippingCountry;
        business.phone = ocaData.Business_Phone__c;
        business.identityVerified = ocaData.ID_Check_Complete__c == 'Yes';
        business.clearOfac = ocaData.Screening__c == 'Passed';
        if (ocaData.Mexico_Business_type__c == false) {
            business.businessType = ocaData.Business_Type__c;
        }
        business.priorBankruptcy = ocaData.Prior_Bankruptcy__c;
        business.taxId = ocaData.Federal_Tax_ID_Number__c;
        business.corporateFilingStatus = ocaData.SoS_Status__c;

        if (ocaData.OCA_Locale__c == LOCALE_AU) {
            business.ocaIndustry = ocaData.Account__r.OCA_Industry__c;
            String query = 'SELECT Id, SKYC_Risk_Flag__c FROM OCA_Decision__c WHERE OCA__c =: recordId LIMIT 1';
            NoSharingQuery noShare = new NoSharingQuery();
            List<OCA_Decision__c> ocaDecision = noShare.query(query, ocaData.Id);
            business.abn = ocaData.Federal_Tax_ID_Number__c;
            if (!ocaDecision.isEmpty()) {
                business.skycRiskFlag = ocaDecision[0].SKYC_Risk_Flag__c;
            }
        }

        if (ocaData.Mexico_Business_type__c == true && ocaData.Business_Type__c == INDIVIDUAL_WITH_BUSINESS_ACTIVITY) {
            business.neighbourhood = getNeighbourhood(ocaData.Account__r.ShippingStreet);
            business.businessType = INDIVIDUAL_WITH_BUSINESS_ACTIVITIES;
            business.ocaIndustry = ocaData.Account__r.OCA_Industry__c;
            business.beginYear = ocaData.Account__r.Cust_Business_Start_Date__c == '--' ? null : ocaData.Account__r.Cust_Business_Start_Date__c;
        }

        // Pass Screening_Primary_Contact__c value to Blaze for Paper App
        if (GC_OCA_Utils.isPaperAppForCallouts(ocaData)) {
            business.primaryContactClearOfac = ocaData.Screening_Primary_Contact__c == 'Passed';
        }

        return business;
    }

    /**
     * @description Builds the customer object including principals, related parties, and pay history.
     * @param ocaData The OCA record with related data
     * @param owners List of OCA owners
     * @param business The business object (may be mutated for MX IndividualWithBusinessActivity)
     * @param stateDescMap Map of state abbreviation to description
     * @param stateBureauMap Map of state abbreviation to bureau abbreviation
     * @return cls_customer populated with customer, principal, and pay history data
     */
    private static cls_customer buildCustomer(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> owners, cls_business business, Map<String,String> stateDescMap, Map<String,String> stateBureauMap) {
        cls_customer customer = new cls_customer();
        customer.dateBusinessEstablished = ocaData.Account__r.Cust_Business_Start_Date__c == '--' ? null : ocaData.Account__r.Cust_Business_Start_Date__c;

        if (ocaData.Mexico_Business_type__c == true && ocaData.Business_Type__c == SOLE_PROPRIETOR) {
            customer.typeOfBusiness = INDIVIDUAL_TYPE;
        } else if (ocaData.Mexico_Business_type__c == true && ocaData.Business_Type__c == INDIVIDUAL_WITH_BUSINESS_ACTIVITY) {
            business.businessType = INDIVIDUAL_WITH_BUSINESS_ACTIVITIES;
        } else {
            customer.typeOfBusiness = ocaData.Business_Type__c;
        }

        customer.existingCFSCustomer = ocaData.Retail_Account_Number__c;
        customer.OEBSNumber = String.valueOf(ocaData.Retail_Registry_ID__c);
        customer.coapplicantsExist = 'No';
        customer.accountNumber = ocaData.Retail_Account_Number__c;

        List<cls_principals> principals = new List<cls_principals>();
        List<cls_relatedParties> relatedParties = new List<cls_relatedParties>();

        for (Online_Credit_Application_Owner__c o : owners) {
            if (o.Is_Primary__c || (!o.Is_Primary__c && ocaData.OCA_Locale__c == LOCALE_AU)) {
                principals.add(buildPrincipal(ocaData, o, stateDescMap, stateBureauMap));
            } else {
                cls_relatedParties r = new cls_relatedParties();
                r.clearOfac = o.Screening__c == 'Passed';
                customer.coapplicantsExist = 'Yes';
                relatedParties.add(r);
            }
        }

        customer.principals = principals;
        customer.relatedParties = relatedParties;
        customer.payHistory = buildPayHistory(ocaData);

        return customer;
    }

    /**
     * @description Builds a principal object for a single OCA owner.
     * @param ocaData The OCA record
     * @param owner The OCA owner record
     * @param stateDescMap Map of state abbreviation to description
     * @param stateBureauMap Map of state abbreviation to bureau abbreviation
     * @return cls_principals populated with owner data
     */
    private static cls_principals buildPrincipal(Online_Credit_Application__c ocaData, Online_Credit_Application_Owner__c owner, Map<String,String> stateDescMap, Map<String,String> stateBureauMap) {
        cls_principals p = new cls_principals();

        if (ocaData.Mexico_Business_type__c == true && ocaData.Business_Type__c == INDIVIDUAL_WITH_BUSINESS_ACTIVITY) {
            p.id = owner.Id;
            p.RFC = ocaData.Federal_Tax_ID_Number__c;
            p.address = new cls_address();
            return p;
        }

        p.id = owner.Id;
        if (ocaData.OCA_Locale__c == LOCALE_AU) {
            p.gender = 'U';
            p.accountType = System.Label.GC_OCA_Blaze_AU_AccountType;
            p.creditObligation = owner.Is_Primary__c ? System.Label.GC_OCA_Blaze_AU_Owner : System.Label.GC_OCA_Blaze_AU_CoApplicant;
            p.legalStatus = '';
            p.documentVerificationTrustStatus = owner.Document_Verification_Trust_Status__c == 'Y' ? 'Verified' : 'NotVerified';
            p.beneficialOwnershipMatchFlag = owner.SKYC_UBO__c != null && owner.of_Ownership__c != null && Decimal.valueOf(owner.of_Ownership__c) == owner.SKYC_UBO__c ? 'true' : 'false';
        }
        p.percentOwnership = owner.of_Ownership__c == null ? '0' : owner.of_Ownership__c;
        p.clearOfac = owner.Screening__c == 'Passed';
        p.identityVerified = owner.ID_Check_Complete__c == 'Yes';
        p.firstName = owner.Contact__r.FirstName;
        p.lastName = owner.Contact__r.LastName;
        if (ocaData.Mexico_Business_type__c == true) {
            p.middleName = owner.Contact__r.Middle_Name__c;
            p.secondLastName = owner.Contact__r.Second_Last_Name__c;
            p.RFC = ocaData.Federal_Tax_ID_Number__c;
            p.curp = owner.Social_Security_Number__c;
            p.nationality = owner.Nationality__c;
        }
        p.dob = owner.Date_of_Birth__c == '--' ? null : owner.Date_of_Birth__c;
        if (ocaData.Mexico_Business_type__c == false) {
            p.ssn = owner.Social_Security_Number__c;
        }
        p.signedApplicationObtainedOn = ocaData.OCA_Submitted_Date__c != null ? ocaData.OCA_Submitted_Date__c.format() : null;
        p.personRiskScore = owner.Risk_Inform_Search__c;
        p.address = buildPrincipalAddress(ocaData, owner, stateDescMap, stateBureauMap);

        return p;
    }

    /**
     * @description Builds the address object for a principal, handling both standard and Mexico formats.
     * @param ocaData The OCA record
     * @param owner The OCA owner record
     * @param stateDescMap Map of state abbreviation to description
     * @param stateBureauMap Map of state abbreviation to bureau abbreviation
     * @return cls_address populated with the principal's address data
     */
    private static cls_address buildPrincipalAddress(Online_Credit_Application__c ocaData, Online_Credit_Application_Owner__c owner, Map<String,String> stateDescMap, Map<String,String> stateBureauMap) {
        cls_address pAdd = new cls_address();

        if (ocaData.Mexico_Business_type__c == false) {
            pAdd.streetLine1 = owner.Contact__r.MailingStreet;
            pAdd.city = owner.Contact__r.MailingCity;
            pAdd.state = owner.Contact__r.MailingState == null ? 'NA' : owner.Contact__r.MailingState;
            if (stateDescMap.containsKey(pAdd.state)) {
                pAdd.state_description = stateDescMap.get(pAdd.state);
            }
            pAdd.postalCode = owner.Contact__r.MailingPostalCode;
            pAdd.country = owner.Contact__r.MailingCountry;
        }

        if (ocaData.Mexico_Business_type__c == true) {
            String streetAddress = getAddress(ocaData.Account__r.ShippingStreet);
            String neighbourhoodVal = getNeighbourhood(ocaData.Account__r.ShippingStreet);
            pAdd.streetLine1 = streetAddress;
            pAdd.streetLine3 = streetAddress;
            pAdd.neighbourhood = neighbourhoodVal;
            pAdd.externalNumber = getExternalNumber(ocaData.Account__r.ShippingStreet);
            pAdd.city = ocaData.Account__r.ShippingCity;
            // Adding Bureau abbreviation format for MX applications US:46002
            pAdd.state = ocaData.Account__r.ShippingState != null && stateBureauMap.containsKey(ocaData.Account__r.ShippingState) ? stateBureauMap.get(ocaData.Account__r.ShippingState) : 'NA';
            if (stateDescMap.containsKey(pAdd.state)) {
                pAdd.state_description = stateDescMap.get(pAdd.state);
            }
            pAdd.postalCode = ocaData.Account__r.ShippingPostalCode;
            pAdd.country = ocaData.Account__r.ShippingCountry;
        }

        return pAdd;
    }

    /**
     * @description Builds the pay history object for the customer, handling MX and standard formats.
     * @param ocaData The OCA record with pay history fields
     * @return cls_payHistory populated with pay history data
     */
    private static cls_payHistory buildPayHistory(Online_Credit_Application__c ocaData) {
        cls_payHistory ph = new cls_payHistory();

        if (ocaData.Mexico_Business_type__c == true) {
            ph.pastDueInvoiceP61Past12Months = ocaData.PastDueInvcP61Past12Months__c;
            ph.pastDueInvoiceP61Past36Months = ocaData.PastDueInvcP61Past36Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP61Past36Months__c) : null;
            ph.customerSinceDate = ocaData.LastPastDueDate90__c != null ? String.valueOf(ocaData.LastPastDueDate90__c) : null;
            ph.totalContractInvoicePast36Months = ocaData.TotalCtrctInvcPast36Months__c != null ? Integer.valueOf(ocaData.TotalCtrctInvcPast36Months__c) : null;
            ph.activePayMonthsPast12Months = ocaData.LastPastDueDate60__c != null ? Integer.valueOf(ocaData.LastPastDueDate60__c) : null;
            ph.lastPastDueDate30 = ocaData.LastPastDueDate30__c != null ? String.valueOf(ocaData.LastPastDueDate30__c) : null;
            ph.pastDueInvoiceP61Past24Months = ocaData.PastDueInvcP61Past24Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP61Past24Months__c) : null;
            ph.pastDueInvoiceP91Past24Months = ocaData.PastDueInvcP91Past24Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP91Past24Months__c) : null;
            ph.pastDueInvoiceP91Past12Months = ocaData.PastDueInvcP91Past12Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP91Past12Months__c) : null;
            ph.pastDueInvoiceP91Past36Months = ocaData.PastDueInvcP91Past36Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP91Past36Months__c) : null;
        } else {
            ph.currentIndicator = ocaData.Active_Retail_Contract_Status__c;
            ph.pastDueInvoiceP31Past24Months = ocaData.PastDueInvcP31Past24Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP31Past24Months__c) : null;
            ph.pastDueInvoiceP61Past24Months = ocaData.PastDueInvcP61Past24Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP61Past24Months__c) : null;
            ph.pastDueInvoiceP91Past24Months = ocaData.PastDueInvcP91Past24Months__c != null ? Integer.valueOf(ocaData.PastDueInvcP91Past24Months__c) : null;
            ph.totalContractInvoicePast24Months = ocaData.TotalCtrctInvcPast24Months__c != null ? Integer.valueOf(ocaData.TotalCtrctInvcPast24Months__c) : null;
            ph.lastPastDueDate30 = ocaData.LastPastDueDate30__c != null ? String.valueOf(ocaData.LastPastDueDate30__c) : null;
            ph.lastPastDueDate60 = ocaData.LastPastDueDate60__c != null ? String.valueOf(ocaData.LastPastDueDate60__c) : null;
            ph.lastPastDueDate90 = ocaData.LastPastDueDate90__c != null ? String.valueOf(ocaData.LastPastDueDate90__c) : null;
        }

        return ph;
    }

    // ────────────────────────────────────────────────────────────
    //  Address parsing helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Extracts the street address from a semicolon-delimited shipping street,
     *              removing the neighbourhood (last segment) and any #NA values.
     * @param shippingStreet The semicolon-delimited shipping street string
     * @return The modified address string without neighbourhood
     */
    public static String getAddress(String shippingStreet) {
        List<String> addressValue = shippingStreet.split(';');
        List<String> addressVal = new List<String>();
        for (String val : addressValue) {
            if (val != '#NA') {
                addressVal.add(val);
            }
        }
        if (addressVal.size() > 0) {
            addressVal.remove(addressVal.size() - 1);
        }
        String modifiedAddress = String.join(addressVal, ';');
        logDebug('modifiedAddress: ' + modifiedAddress);
        return modifiedAddress;
    }

    /**
     * @description Extracts the neighbourhood (last segment) from a semicolon-delimited shipping street.
     * @param shippingStreet The semicolon-delimited shipping street string
     * @return The neighbourhood value (last semicolon-delimited segment)
     */
    public static String getNeighbourhood(String shippingStreet) {
        List<String> shippingStreetVal = shippingStreet.split(';');
        String neighbourhoodVal = shippingStreetVal[shippingStreetVal.size() - 1].trim();
        logDebug('neighbourhoodVal: ' + neighbourhoodVal);
        return neighbourhoodVal;
    }

    /**
     * @description Extracts the external number (second segment) from a semicolon-delimited shipping street.
     * @param shippingStreet The semicolon-delimited shipping street string
     * @return The external number value, or null if not present
     */
    public static String getExternalNumber(String shippingStreet) {
        List<String> shippingAdds = shippingStreet.split(';');
        String externalNumber;
        if (shippingAdds.size() > 1) {
            externalNumber = shippingAdds[1].trim();
        }
        return externalNumber;
    }

    // ────────────────────────────────────────────────────────────
    //  Inner classes
    // ────────────────────────────────────────────────────────────

    /**
     * @description Inner class that executes SOQL queries without sharing enforcement,
     *              used for accessing OCA Decision records in system mode.
     */
    private without sharing class NoSharingQuery {
        /**
         * @description Executes a dynamic SOQL query in system mode.
         * @param query The SOQL query string
         * @param recordId The record Id to bind in the query
         * @return List of matching SObject records
         */
        private List<SObject> query(String query, Id recordId) {
            return Database.query(query, AccessLevel.SYSTEM_MODE);
        }
    }

    // Inner class and field names below are preserved as-is for JSON serialization compatibility.
    // Renaming them would change the Blaze API request/response payload and break the integration.

    public class GC_OCA_BlazeCalloutRequestWrapper {
        public String transactionId;
        public String country;
        public String requestedBureau;
        public Integer requestedCreditLine;
        public boolean isPaperApp;
        public cls_routingControl routingControl;
        public cls_business business;
        public cls_scoringRequest scoringRequest;
        public cls_customer customer;
    }

    class cls_business {
        public String businessType;
        public String id;
        public String companyName;
        public String alias;
        public String address;
        public String city;
        public String state;
        public String state_description;
        public String phone;
        public String taxId;
        public String userField;
        public Boolean identityVerified;
        public Boolean clearOfac;
        public String zip;
        public String country;
        public String priorBankruptcy;
        public String corporateFilingStatus;
        public String billingState;
        public boolean primaryContactClearOfac;
        public String ocaIndustry;
        public String beginYear;
        public String neighbourhood;
        public String abn;
        public String skycRiskFlag;
    }

    class cls_scoringRequest {
        public String loanAmount;
        public String loanTerm;
        public String loanPmt;
        public String loanDownPmt;
        public String loanPurpose;
    }

    class cls_customer {
        public boolean clearOfac;
        public String dateBusinessEstablished;
        public String existingCFSCustomer;
        public String name;
        public String accountNumber;
        public String OEBSNumber;
        public String typeOfBusiness;
        public cls_payHistory payHistory;
        public String coapplicantsExist;
        public cls_principals[] principals;
        public cls_relatedParties[] relatedParties;
    }

    class cls_payHistory {
        public Integer activeContractsPast36Months;
        public Integer activePayHistoryInYears;
        public Integer activePayMonthsPast36Months;
        public String currentIndicator;
        public Integer pastDueInvoiceP31Past24Months;
        public Integer pastDueInvoiceP61Past24Months;
        public Integer pastDueInvoiceP91Past24Months;
        public Integer pastDueInvoiceP91Past12Months;
        public Integer pastDueInvoiceP91Past36Months;
        public Double pastDueRatePast24Months;
        public Integer totalContractInvoicePast24Months;
        public String lastPastDueDate30;
        public String lastPastDueDate60;
        public String lastPastDueDate90;
        public String pastDueInvoiceP61Past12Months;
        public Integer pastDueInvoiceP61Past36Months;
        public String customerSinceDate;
        public Integer totalContractInvoicePast36Months;
        public Integer activePayMonthsPast12Months;
    }

    class cls_principals {
        public String id;
        public cls_address address;
        public boolean clearOfac;
        public String firstName;
        public boolean identityVerified;
        public String lastName;
        public String secondLastName;
        public String middleName;
        public String curp;
        public String RFC;
        public String nationality;
        public String dob;
        public String percentOwnership;
        public String signedApplicationObtainedOn;
        public String ssn;
        public String phone;
        public String monthlyIncome;
        public String individualNetWorth;
        public String personRiskScore;
        public String gender;
        public String accountType;
        public String creditObligation;
        public String legalStatus;
        public String documentVerificationTrustStatus;
        public String beneficialOwnershipMatchFlag;
    }

    class cls_relatedParties {
        public Boolean clearOfac;
    }

    class cls_address {
        public String streetLine1;
        public String streetLine2;
        public String streetLine3;
        public String externalNumber;
        public String neighbourhood;
        public String city;
        public String state;
        public String state_description;
        public String postalCode;
        public String country;
    }

    class cls_routingControl {
        public Boolean skipExperianConsumer;
        public Boolean skipEquifaxConsumer;
        public Boolean skipBuroDeCreditoBusiness;
        public Boolean skipBuroDeCreditoConsumer;
        public Boolean skipExperianBusiness;
        public Boolean skipEquifaxBusiness;
        public Boolean skipPaynet;
        public Boolean skipIllionConsumer;
        public Boolean skipIllionBusiness;
    }

    /**
     * @description Deserializes a JSON string into a BlazeCalloutRequestWrapper.
     * @param json The JSON string to deserialize
     * @return GC_OCA_BlazeCalloutRequestWrapper the deserialized wrapper
     */
    public static GC_OCA_BlazeCalloutRequestWrapper parse(String json) {
        return (GC_OCA_BlazeCalloutRequestWrapper) System.JSON.deserialize(json, GC_OCA_BlazeCalloutRequestWrapper.class);
    }

    // ────────────────────────────────────────────────────────────
    //  Logging helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Logs a DEBUG-level message.
     * @param message The message to log
     */
    private static void logDebug(String message) {
        System.debug(LoggingLevel.DEBUG, message);
    }

    /**
     * @description Logs an ERROR-level message.
     * @param message The message to log
     */
    private static void logError(String message) {
        System.debug(LoggingLevel.ERROR, message);
    }
}