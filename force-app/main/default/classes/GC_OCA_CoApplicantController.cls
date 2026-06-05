/**
 * @description       :
 * @author            : Karl Houseknecht
 * @group             :
 * @last modified on  : 08-14-2025
 * @last modified by  : Karl Houseknecht
 **/
public without sharing class GC_OCA_CoApplicantController {
    public static final String ACCOUNT_NUMBER_MASKING_STRING = '******';
    public static final integer ACCOUNT_NUMBER_UNMASKED_STRING_LENGTH = 4;
    public static final String SECTION_FORM = 'GC_OCA_CoApp_Form';
    public static final String SECTION_SNS = 'GC_OCA_CoApp_SnS';
    public static final String RECORD_TYPE_DEVELOPER_NAME = 'Cat_Card_Record_Type';
    public static final String GC_OCA_Coapp_email_confirm_CatCard_fr_CA = 'GC_OCA_Coapp_email_confirm_CatCard_fr_CA';
    public static final String GC_OCA_Coapp_email_confirm_CatCard_en_CA = 'GC_OCA_Coapp_email_confirm_CatCard_en_CA';
    public static final String GC_OCA_Coapp_email_confirm_CatCard_en_US = 'GC_OCA_Coapp_email_confirm_CatCard_en_US';
    private static CS_SF2CS_WSDL.buildTransactionSoap csService = new CS_SF2CS_WSDL.buildTransactionSoap();
    private static CS_SF2CS_WSDL.buildTransactionResponse_element responseElement = new CS_SF2CS_WSDL.buildTransactionResponse_element();
    private static string reqId;
    public static Integer integrateParty;
    public static Integer createPartyRelations;
    public static Integer createTransaction;
    private static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    private static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';
    private static final String CatCard = 'CatCard';
    private static final String Retail = 'Retail';

    @AuraEnabled
    public static string getsignedEncryption(string token) {
        return MCF_EncryptionUtility.getsignedEncryption(token);
    }
    public static void updateOCAOwner(List<Online_Credit_Application_Owner__c> ownerList) {
        update ownerList;
    }

    public static void updateOCAOwners(Online_Credit_Application_Owner__c ocaOwner) {
        update ocaOwner;
    }

    public static void updateocadata(Online_Credit_Application__c ocaData) {
        update ocaData;
    }

    private static String getSecretKey() {
        MCF_Secret_Key__mdt settings = MCF_Secret_Key__mdt.getInstance('Coapp_Secret_key');
        return settings.SecretKey__c;
    }
    @AuraEnabled
    public static decryptedParams decryptParams(String params) {
        params = params.replace(' ', '+');
        Blob cryptoKey = Blob.valueOf(getSecretKey());
        Blob data = EncodingUtil.base64Decode(params);
        Blob decryptedData = Crypto.decryptWithManagedIV('AES256', cryptoKey, data);

        String decryptedDataString = decryptedData.toString();

        List<String> parts = decryptedDataString.split(';');
        if (parts.size() == 3) {
            decryptedParams dP = new decryptedParams();
            dP.email = parts[0];
            dP.ocaId = parts[1];
            dP.timeStamp = parts[2];

            datetime validtill = datetime.valueof(dP.timeStamp).addHours(48);
            boolean isValid = false;
            online_credit_application_Owner__c owner = getOwnersById(dP.ocaId);
            if (owner != null) {
                if ((params == owner.Encrypted_String__c) && (validtill >= system.now()) && (owner.Activated_Flag__c != true || owner.Activated_Timestamp__c.addHours(24) > system.now())) {
                    isValid = true;
                }
                if (isValid && owner.Signed__c == false) {
                    dP.owner = owner;
                    dp.invalidReason = 'none';
                    if (owner.Activated_Flag__c != true) {
                        owner.Activated_Flag__c = true;
                        owner.Activated_Timestamp__c = system.now();
                    }
                    Database.update(owner, false, System.AccessLevel.SYSTEM_MODE);
                } else if (isValid == false) {
                    dp.invalidReason = Label.GC_OCA_CoApp_Error_Expired;
                } else if (owner.Signed__c == true) {
                    dp.invalidReason = 'Already Signed';
                    dp.owner = owner;
                }
            } else {
                dp.invalidReason = Label.GC_OCA_CoApp_Error_Invalid_ID;
            }

            return dP;
        } else {
            return null;
        }
    }
    @AuraEnabled
    public static Boolean fetchCountryDualDesign(String locale) {
        return GC_Utility.getCountrySettings(locale).Enable_Dual_Design__c;
    }

    public class decryptedParams {
        @AuraEnabled
        public String email { get; set; }

        @AuraEnabled
        public String firstName { get; set; }

        @AuraEnabled
        public String lastName { get; set; }

        @AuraEnabled
        public String timeStamp { get; set; }

        @AuraEnabled
        public String ocaId { get; set; }

        @AuraEnabled
        public Online_Credit_Application_Owner__c owner { get; set; }

        @AuraEnabled
        public string invalidReason { get; set; }

        @AuraEnabled
        public Boolean isDualApp { get; set; }
    }

    @AuraEnabled
    public static GC_Credit_App_Setting__mdt getCreditApplicationSetting(string countryCode) {
        GC_Credit_App_Setting__mdt setting = new GC_Credit_App_Setting__mdt();
        try {
            setting = [
                SELECT Id, Label, Country_Code__c, DeveloperName, Display_Business_Background__c, Display_Business_Contact__c, Display_Ownership__c, Display_Preliminary_Questions__c, Display_References__c, Display_Sign_and_Submit__c, Display_Review__c, Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c, Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c
                FROM GC_Credit_App_Setting__mdt
                WHERE Country_Code__c = :countryCode
                WITH USER_MODE
                LIMIT 1
            ];
        } catch (Exception e) {
            System.debug('GC_Credit_App_Setting__mdt failed ' + e);
        }
        return setting;
    }

    @AuraEnabled
    public static GC_Credit_App_Setting__mdt getCreditApplicationSettingBusinessType(string countryCode, string businessType) {
        GC_Credit_App_Setting__mdt setting = new GC_Credit_App_Setting__mdt();
        String strCountryCode = String.escapeSingleQuotes(countryCode);
        String strBusinessType = String.escapeSingleQuotes(businessType);
        try {
            string strSOQL = 'SELECT ' + queryAllFields('GC_Credit_App_Setting__mdt');
            strSOQL += ' FROM GC_Credit_App_Setting__mdt';
            strSOQL += ' WHERE Country_Code__c =: strCountryCode';
            if (strBusinessType != '' && strBusinessType != null) {
                strSOQL += ' and Business_Type__c =: strBusinessType';
            } else {
                strSOQL += ' and default__c = true WITH USER_MODE';
            }
            setting = database.query(String.escapeSingleQuotes(strSOQL));
        } catch (Exception e) {
            System.debug('GC_Credit_App_Setting__mdt failed ' + e);
        }
        return setting;
    }

    // This method is utilized by the guest user who does not have access to the records
    @AuraEnabled
    public static string submitOwnerForm(String ocaOwnerJSONString, string phone, string mailingCountry, string mailingStreet, string mailingCity, String mailingState, string mailingPostal, string TCSInformation, string tcsId, string signName, String params, Boolean doEQFBusinessVerificationCall, Boolean doDocVerfStatusCall,Boolean PEPValue) {
        params = params.replace(' ', '+');
        Blob cryptoKey = Blob.valueOf(getSecretKey());
        Blob data = EncodingUtil.base64Decode(params);
        Blob decryptedData = Crypto.decryptWithManagedIV('AES256', cryptoKey, data);

        String decryptedDataString = decryptedData.toString();
        boolean isValid = false;
        List<String> parts = decryptedDataString.split(';');
        if (parts.size() == 3) {
            decryptedParams dP = new decryptedParams();
            dP.email = parts[0];
            dP.ocaId = parts[1];
            dP.timeStamp = parts[2];

            datetime validtill = datetime.valueof(dP.timeStamp).addHours(48);

            online_credit_application_Owner__c owner = getOwnersById(dP.ocaId);
            if (validtill >= system.now() && (owner.Activated_Flag__c != true || owner.Activated_Timestamp__c.addHours(24) > system.now())) {
                isValid = true;
            }
        }
        string result = '';
        if (isValid == true) {
            Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
            Contact ownerContact = new Contact();
            try {
                owner = (Online_Credit_Application_Owner__c) JSON.deserialize(ocaOwnerJSONString, Online_Credit_Application_Owner__c.class);
            } catch (DmlException e) {
                System.debug('Exception ' + e);
                throw e;
            }
            Savepoint sp = Database.setSavepoint();
            try {
                //update the contact create new conatct is happening in applicantinformation controller
                Id contactId = owner.Contact__c;
                String userCountryCode = GC_Utility.currentUser.Portal_Country__c;
                Contact c;
                if (contactId != null) {
                    c = [SELECT id, MailingCountry, MailingStreet, MailingCity, MailingState, MailingPostalCode FROM Contact WHERE id = :contactId WITH System_mode LIMIT 1];

                    c.MailingCountry = (String.isNotBlank(mailingCountry)) ? mailingCountry : userCountryCode;
                    c.MailingStreet = mailingStreet;
                    c.MailingCity = mailingCity;
                    c.MailingState = mailingState;
                    c.MailingPostalCode = mailingPostal;
                    if (owner.Is_this_a_mobile_phone__c == 'Yes') {
                        c.MobilePhone = phone;
                        c.Phone = '';
                    } else {
                        c.MobilePhone = '';
                        c.Phone = phone;
                    }
                    database.saveresult sr = database.update(c, false);
                }
                owner.Signed__c = true;
                if (PEPValue != null) {
                    owner.Politically_Exposed__c = PEPValue;
                }
                Database.update(owner, false, System.AccessLevel.SYSTEM_MODE);
                Signed_Agreement__c sag = new Signed_Agreement__c();
                sag.Agreement_Body__c = TCSInformation;
                sag.OCA_Related_Party__c = owner.Id;
                sag.Name = 'Cat TCS';
                sag.Signed_Name__c = signName;
                sag.Dealer_Agreement__c = tcsId;
                Database.insert(sag, false, System.AccessLevel.SYSTEM_MODE);
                Online_Credit_Application__c ocaData = [
                    SELECT Id, OCA_Locale__c, Status__c, Opportunity__c, RecordType.developername, RecordTypeId
                    FROM Online_Credit_Application__c
                    WHERE Id = :owner.Online_Credit_Application__c
                    WITH SYSTEM_MODE
                ];
                ocaData.Status__c = ocaData.Status__c != GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED ? GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS : ocaData.Status__c;
                Database.update(ocaData, false, System.AccessLevel.SYSTEM_MODE);
                result = 'failed';
                String type;
                if (GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.RecordTypeId) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)) {
                    type = CatCard;
                } else {
                    type = Retail;
                }
                String userCountry = GC_Utility.currentUserCountry;
                if (doEQFBusinessVerificationCall != null && doEQFBusinessVerificationCall) {
                    List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName('CatCard', userCountry, 'GC_OCA_EQF_CoappBusiness_Verification');
                    if (!settings.isEmpty()) {
                        GC_OCA_Utils.invokeBusinessVerificationAsync(ocaData.Id, owner.Id, settings[0].Id, 'GC_OCA_EQF_CoappBusiness_Verification');
                    }
                }
                if (GC_OCA_Utils.isThisOCAOfCatCardType(ocaData) && GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c) != 'CA') {
                    if (ocaData.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED) {
                        GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                    }
                } else if (GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)) {
                    Boolean blazeCalloutAU = false;
                    if (ocaData.OCA_Locale__c == 'en_AU') {
                        blazeCalloutAU = true;
                        System.enqueueJob(new GC_OCA_GreenIDCallout(ocaData.id, owner.Id));
                    }
                    if (ocaData.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED) {
                        if (!blazeCalloutAU)
                            GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                        if (ocaData.OCA_Locale__c != 'en_AU') {
                            SF2CSService(ocaData.Opportunity__c, ocaData.id);
                        }

                        if (ocaData.OCA_Locale__c == 'en_AU') {
                            Online_Credit_Application__c oca = [SELECT id, Equipment__c, Work_Tools__c, Parts_Sevices__c, Rental__c FROM Online_Credit_Application__c WHERE id = :ocaData.id WITH SYSTEM_MODE LIMIT 1];

                            // Checking oca values
                            Boolean isEquipment = oca.Equipment__c;
                            Boolean isPartsService = oca.Parts_Sevices__c;
                            Boolean isWorkTools = oca.Work_Tools__c;
                            Boolean isRental = oca.Rental__c;
                            if (isEquipment && (isPartsService || isWorkTools)) {
                                SF2CSService(ocaData.Opportunity__c, ocaData.id); // Make the CS callout
                            } else if (isEquipment && isPartsService && isWorkTools) {
                                SF2CSService(ocaData.Opportunity__c, ocaData.id); // Make the CS callout
                            } else if (isEquipment) {
                                SF2CSService(ocaData.Opportunity__c, ocaData.id); // Make the CS callout
                            }
                        }
                    }
                } else if (GC_OCA_Utils.isThisOCAOfRetailType(ocaData.RecordTypeId)) {
                    SF2CSService(ocaData.Opportunity__c, ocaData.id);
                }
            } catch (DmlException e) {
                Database.rollback(sp);
                throw e;
            }
        }
        return result;
    }

    @AuraEnabled
    public static Credit_App_Co_Applicant_Form_Setting__mdt getCoAppFormSetting(id creditAppSettingId) {
        Credit_App_Co_Applicant_Form_Setting__mdt result = new Credit_App_Co_Applicant_Form_Setting__mdt();
        Id credAppSettingId = String.escapeSingleQuotes(creditAppSettingId);
        try {
            string strSOQL = 'SELECT ' + queryAllFields('Credit_App_Co_Applicant_Form_Setting__mdt');
            strSOQL += ' FROM Credit_App_Co_Applicant_Form_Setting__mdt where Credit_App_Setting__c =: credAppSettingId';
            result = database.query(String.escapeSingleQuotes(strSOQL));
        } catch (Exception e) {
            System.debug('Credit_App_Co_Applicant_Form_Setting__mdt failed ' + e);
        }
        return result;
    }

    @AuraEnabled
    public static GC_Credit_App_Sign_Submit_Setting__mdt getSignSubmitSetting() {
        return GC_OnlineCreditAppController.getSignSubmitSetting();
    }

    @AuraEnabled
    public static List<GC_OnlineCreditAppController.PicklistOption> getCountryList() {
        return GC_OnlineCreditAppController.getCountryList();
    }

    @AuraEnabled
    public static GC_OCA_TermsAndConditionsController.InitializationWrapper getTCS(string token) {
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        String contNum = (String) payloadMap.get('urlParams');
        String locale = (String) payloadMap.get('locale');
        Boolean isCatCard = (Boolean) payloadMap.get('isCatCard');

        decryptedParams paramResults = decryptParams(contNum);

        if (paramResults.invalidReason != 'none') {
            return null;
        }

        // USer mode cannot be added we are validating the decrypted param in query because terms and agreement text on sign and submit page will not work
        List<Online_Credit_Application_Owner__c> ownerList = [
            SELECT Id, Online_Credit_Application__c, Online_Credit_Application__r.Dealer_Name__c
            FROM Online_Credit_Application_Owner__c
            WHERE Id = :paramResults.ocaId
            WITH SYSTEM_MODE
        ];

        return GC_OCA_TermsAndConditionsController.getInitializationDataFromGuest(ownerList[0].Online_Credit_Application__r.Dealer_Name__c, locale, isCatCard, ownerList[0].Online_Credit_Application__c);
    }

    @AuraEnabled
    public static List<GC_OnlineCreditAppController.PicklistOption> getStateList() {
        return GC_OnlineCreditAppController.getStateList();
    }

    //Since this is utilized by the guest user cannot add with user mode
    public static Online_Credit_Application_Owner__c getOwnersById(Id ownerId) {
        Online_Credit_Application_Owner__c result = [
            SELECT
                Id,
                Name,
                Online_Credit_Application__c,
                Submitter_has_Owner_Information__c,
                Middle_Name__c,
                Online_Credit_Application__r.Dual_Design_OCA__c,
                of_Ownership__c,
                Annual_Income__c,
                Home_Owner__c,
                Date_of_Birth__c,
                Net_Worth__c,
                Social_Security_Number__c,
                Drivers_Licence_Number__c,
                Medicare_ID__c,
                Drivers_License_Card_Number__c,
                Drivers_License_Country__c,
                Drivers_License_State__c,
                Legal_Name__c,
                Country_of_Birth__c,
                Gender__c,
                Mortgage__c,
                Nationality__c,
                Position_of_Occupation__c,
                Previous_Home_City__c,
                Previous_Home_Country__c,
                ID_Check_Complete__c,
                Document_Verification_Trust_Status__c,
                Previous_Home_Postal_Code__c,
                Previous_Home_State__c,
                Previous_Home_Street__c,
                Property_Value__c,
                State_of_Birth__c,
                Total_Net_Personal_Assets__c,
                Total_Net_Personal_Liabilities__c,
                Signed__c,
                Net_Income__c,
                Contact__r.Middle_Name__c,
                Contact__c,
                Contact__r.Name,
                Contact__r.FirstName,
                Contact__r.LastName,
                Contact__r.Second_Last_Name__c,
                Contact__r.Email,
                Contact__r.Phone,
                Contact__r.MailingCountry,
                Contact__r.MailingStreet,
                Contact__r.MailingCity,
                Contact__r.MailingState,
                Contact__r.MailingPostalCode,
                Contact__r.Years_As_Owner__c,
                is_Primary__c,
                Online_Credit_Application__r.isJointApp__c,
                Encrypted_String__c,
                Business_Email__c,
                Activated_Flag__c,
                Activated_Timestamp__c,
                Online_Credit_Application__r.Dealer_Name__c,
                Online_Credit_Application__r.OCA_Locale__c,
                Online_Credit_Application__r.Dealer_Name__r.Name,
                Online_Credit_Application__r.Dealer_Name__r.BillingAddress,
                Online_Credit_Application__r.Dealer_Name__r.Phone,
                Online_Credit_Application__r.Dealer_Name__r.Dealer_Email__c,
                Online_Credit_Application__r.Are_you_oca_owner__c,
                Business_Name__c,
                Co_Signer_Type__c,
                Co_Applicant_Type__c,
                First_Name__c,
                Last_Name__c,
                Online_Credit_Application__r.Account__r.Account_Country__c,
                Online_Credit_Application__r.Business_Type__c,
                Online_Credit_Application__r.business_contact__r.portal_locale__c,
                Is_this_a_mobile_phone__c,
                Have_you_resided_at_this_address_for_3__c,
                Politically_Exposed__c,
                Online_Credit_Application__r.business_contact__r.Mobile_Country_Code__c,
                Online_Credit_Application__r.RecordTypeId,
                Online_Credit_Application__r.RecordType.DeveloperName
            FROM Online_Credit_Application_Owner__c
            WHERE id = :ownerId
            WITH SYSTEM_MODE
        ];
        return result;
    }

    @AuraEnabled
    public static countrySettingsWrapper getCountrySettings(String countryName) {
        TA_Country__c country = GC_Utility.getCountrySettings(countryName);
        list<State_or_Territory__c> statelist = [
            SELECT id, name, Abbreviation__c
            FROM State_or_Territory__c
            WHERE country__r.country_code__c = :countryName
            WITH USER_MODE
            ORDER BY name
        ];
        countrySettingsWrapper resultwrapper = new countrySettingsWrapper();
        resultwrapper.country = country;
        resultwrapper.states = statelist;
        return resultwrapper;
    }

    public class countrySettingsWrapper {
        @AuraEnabled
        public TA_Country__c country { get; set; }
        @AuraEnabled
        public list<State_or_Territory__c> states { get; set; }
    }

    public class addressWrapper {
        public string addressName { get; set; }
        public string addressLine1 { get; set; }
        public string addressLine2 { get; set; }
        public string addressLine3 { get; set; }
        public string addressLine4 { get; set; }
        public string city { get; set; }
        public string county { get; set; }
        public string state { get; set; }
        public string postalCode { get; set; }
        public string country { get; set; }
        public string email { get; set; }
        public string phone { get; set; }
        public string addressType { get; set; }
    }

    public static Opportunity getOpp(string oppId) {
        Opportunity result = new Opportunity();
        try {
            result = [
                SELECT
                    Id,
                    LeadSource,
                    AccountId,
                    Account.Source__c,
                    Dealer__r.Supplier_Number__c,
                    Dealer__r.Dealer_code_short__c,
                    Term_in_Months__c,
                    CurrencyIsoCode,
                    Account.Billing_Country_OCA__c,
                    Account.Industry,
                    Account.Registry_Id__c,
                    Account.BillingAddress,
                    Account.BillingStreet,
                    Account.BillingCity,
                    Account.Customer_Contact_Name__c,
                    Account.County_Code__c,
                    Account.County__c,
                    SHOP_Order_Number__c,
                    Account.CS_CustomerNo__c,
                    Account.Account_Ship_To_Country__c,
                    Account.Account_Country__c,
                    Dealer__r.Dealer_Region__c,
                    Account.Customer_Classification__c,
                    Account.CurrencyISOCode,
                    Account.Cust_DBA__c,
                    Account.CustDBA__c,
                    Origination_System__c,
                    Transaction_Status__c,
                    TA_Finance_Product_Type__c,
                    Account.business_type__c,
                    Account.Cust_Business_Start_Date__c
                FROM Opportunity
                WHERE Id = :oppId
                WITH SYSTEM_MODE
            ];
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        return result;
    }

    public static list<Online_Credit_Application__c> getOCA(string oppId) {
        list<Online_Credit_Application__c> result = new List<Online_Credit_Application__c>();
        try {
            result = [
                SELECT
                    id,
                    Bankruptcy_Description__c,
                    Credit_Amount__c,
                    Federal_Tax_ID_Number__c,
                    Opportunity__c,
                    Account__c,
                    ACN__c,
                    Registration_Number__c,
                    Incorporation_State__c,
                    Business_Contact__c,
                    Prior_Bankruptcy__c,
                    Sales_Tax_Exempt__c,
                    Status__c,
                    Type_of_Equipment__c,
                    Gross_Annual_Revenue__c,
                    Name,
                    Account__r.Industry,
                    Account__r.Cust_DBA__c,
                    Dual_Number_of_Employees__c,
                    Retail_DF_Unique_Identifier__c,
                    OCA_Locale__c,
                    LastModifiedById,
                    Account__r.OCA_Industry__c,
                    LastModifiedBy.Name,
                    Business_Legal_Name__c,
                    SoS_Status__c,
                    ID_Check_Complete__c,
                    Retail_Account__r.County__c,
                    Retail_Account__r.County_Code__c,
                    Business_Contact__r.FirstName,
                    Business_Contact__r.LastName,
                    Business_Contact__r.Second_Last_Name__c,
                    Business_Contact__r.MailingStreet,
                    Business_Contact__r.MailingCity,
                    Business_Contact__r.MailingState,
                    Business_Contact__r.MailingPostalCode,
                    Business_Contact__r.MailingCountry,
                    Retail_Account__r.Sub_CIC_Code__c,
                    Retail_Account__r.Last_Dodd_Frank_Collected_Date__c,
                    Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c,
                    Business_Contact__r.email,
                    Business_Contact__r.Phone,
                    Business_Contact__r.MobilePhone,
                    Business_Contact__r.Fax,
                    Business_Contact__r.Middle_Name__c,
                    Total_Revenues_Turnover__c,
                    Are_you_oca_owner__c,
                    recordTypeID,
                    (SELECT id, createddate FROM signed_agreements__r)
                FROM Online_Credit_Application__c
                WHERE Opportunity__c = :oppId
                WITH SYSTEM_MODE
                ORDER BY createddate DESC
                LIMIT 1
            ];
        } catch (Exception e) {
            system.debug(e.getMessage());
        }
        return result;
    }

    public static Online_Credit_Application__c getOCAbyId(Id ocaId) {
        Online_Credit_Application__c result = [
            SELECT
                id,
                Bankruptcy_Description__c,
                Credit_Amount__c,
                Federal_Tax_ID_Number__c,
                Opportunity__c,
                Account__c,
                ACN__c,
                Registration_Number__c,
                Incorporation_State__c,
                Business_Contact__c,
                Prior_Bankruptcy__c,
                Sales_Tax_Exempt__c,
                Status__c,
                Type_of_Equipment__c,
                Gross_Annual_Revenue__c,
                Name,
                Account__r.Industry,
                Account__r.Cust_DBA__c,
                Dual_Number_of_Employees__c,
                Retail_DF_Unique_Identifier__c,
                OCA_Locale__c,
                LastModifiedById,
                Account__r.OCA_Industry__c,
                LastModifiedBy.Name,
                Business_Legal_Name__c,
                SoS_Status__c,
                ID_Check_Complete__c,
                Retail_Account__r.County__c,
                Retail_Account__r.County_Code__c,
                Business_Contact__r.FirstName,
                Business_Contact__r.LastName,
                Business_Contact__r.Second_Last_Name__c,
                Business_Contact__r.MailingStreet,
                Business_Contact__r.MailingCity,
                Business_Contact__r.MailingState,
                Business_Contact__r.MailingPostalCode,
                Business_Contact__r.MailingCountry,
                Retail_Account__r.Sub_CIC_Code__c,
                Retail_Account__r.Last_Dodd_Frank_Collected_Date__c,
                Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c,
                Business_Contact__r.email,
                Business_Contact__r.Phone,
                Business_Contact__r.MobilePhone,
                Business_Contact__r.Fax,
                Business_Contact__r.Middle_Name__c,
                Total_Revenues_Turnover__c,
                Are_you_oca_owner__c,
                recordTypeID
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId
            WITH SYSTEM_MODE
        ];

        return result;
    }

    public static Boolean isThisCatCardRecord(Id ocaRecordTypeID) {
        ID catRecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME, OCA_OBJECT_RECORDTYPE_CATCARD);
        if (catRecordTypeId == ocaRecordTypeID) {
            return true;
        }
        return false;
    }

    public static list<Online_Credit_Application_Owner__c> getOcaOwners(string ocaId) {
        list<Online_Credit_Application_Owner__c> result = new List<Online_Credit_Application_Owner__c>();
        try {
            result = [
                SELECT
                    of_Ownership__c,
                    Annual_Income__c,
                    Application_Status__c,
                    Date_of_Birth__c,
                    Drivers_Licence_Number__c,
                    Medicare_ID__c,
                    Drivers_License_Country__c,
                    Online_Credit_Application__r.Business_Type__c,
                    Document_Verification_Trust_Status__c,
                    ID_Check_Complete__c,
                    Track_Maximum_Number_of_Attempts__c,
                    Drivers_License_State__c,
                    Legal_Name__c,
                    Net_Worth__c,
                    Signed__c,
                    Social_Security_Number__c,
                    Total_Net_Personal_Assets__c,
                    Total_Net_Personal_Liabilities__c,
                    Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,
                    SoS_Status__c,
                    Business_Email__c,
                    Online_Credit_Application__r.Business_Phone__c,
                    Contact__r.FirstName,
                    Contact__r.LastName,
                    contact__r.Second_Last_Name__c,
                    contact__r.Middle_Name__c,
                    Contact__r.MailingStreet,
                    Contact__r.MailingCity,
                    Contact__r.MailingState,
                    contact__c,
                    CS_Relationship_Type__c,
                    Online_Credit_Application__r.Retail_Account__r.County_Code__c,
                    Online_Credit_Application__r.Retail_Account__r.County__c,
                    Online_Credit_Application__r.OCA_Locale__c,
                    Online_Credit_Application__r.RecordTypeId,
                    Contact__r.MailingPostalCode,
                    Contact__r.MailingCountry,
                    Contact__r.email,
                    Contact__r.Phone,
                    Contact__r.MobilePhone,
                    Contact__r.Years_As_Owner__c,
                    Contact__r.fax,
                    Last_Name__c,
                    First_Name__c,
                    Middle_Name__c,
                    Is_this_a_mobile_phone__c,
                    Country_of_Birth__c,
                    Gender__c,
                    Nationality__c,
                    State_of_Birth__c,
                    Position_of_Occupation__c,
                    Co_Applicant_Type__c,
                    Co_Signer_Type__c,
                    Is_Primary__c,
                    Business_Name__c,
                    (SELECT id, createddate FROM signed_agreements__r)
                FROM Online_Credit_Application_Owner__c
                WHERE Online_Credit_Application__c = :ocaId
                WITH SYSTEM_MODE
                ORDER BY Is_Primary__c DESC
            ];
        } catch (Exception e) {
            system.debug(e.getMessage());
        }

        return result;
    }

    public static list<Account> getCreatePartyList(Opportunity opp) {
        list<Account> result = new List<Account>();
        try {
            list<Account> accountFromOpp = new List<Account>();
            accountFromOpp = [
                SELECT id, Source__c, name, CS_CustomerNo__c, Registry_Id__c, Customer_Classification__c, Customer_Contact_Name__c, business_type__c, Cust_Business_Start_Date__c, Industry, Account_country__c, Account_Ship_To_Country__c, CurrencyISOCode, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, Billing_Country_OCA__c, ShippingStreet, ShippingCity, ShippingState, ShippingCountry, ShippingPostalCode, custDBA__c, Cust_DBA__c, County__c, County_Code__c
                FROM Account
                WHERE Id = :opp.AccountId
                WITH SYSTEM_MODE
            ];
            result.addall(accountFromOpp);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        return result;
    }

    private static final Map<String, String> REGION_TO_RO = new Map<String, String>{ 'MountainWest' => 'NABC-MTW', 'Midwest' => 'NABC-MW', 'PacificWest' => 'NABC-PW', 'Charlotte' => 'NABC-CHA', 'Jacksonville' => 'NABC-JAC', 'Northeast' => 'NABC-NE', 'South' => 'NABC-ST', 'Central' => 'NABC-CT', 'Los Angeles' => 'NABC-LA', 'Southeast' => 'NABC-SE' };

    private static String getRegionalOfficeCode(String dealerRegion) {
        if (String.isBlank(dealerRegion))
            return null;

        String key = dealerRegion.trim();
        return REGION_TO_RO.get(key);
    }

    public static CS_SF2CS_WSDL.partyInfo populatePartyInfo(Account acct) {
        CS_SF2CS_WSDL.partyInfo result = new CS_SF2CS_WSDL.partyInfo();
        CS_Setting__mdt indiCodes = [SELECT value__c FROM CS_Setting__mdt WHERE DeveloperName = 'Individual_Codes' WITH SYSTEM_MODE];
        list<string> indiCodeList = new List<string>();
        if (indiCodes != null) {
            indiCodeList = indiCodes.Value__c.split(';');
        }
        result.sfdcAccountId = acct.Id;
        result.csPartyId = acct.CS_CustomerNo__c;
        result.oebsPartyId = acct.Registry_Id__c;
        if (acct.Customer_Classification__c != null && indiCodeList.contains(acct.Customer_Classification__c)) {
            result.entityType = '1';
        } else {
            result.entityType = '0';
        }
        String Business_Type_Corporation = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification').Attribute_Value_Long__c;
        String Business_Type_Native = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Native_Ba').Attribute_Value_Long__c;
        String Business_Type_SoleProp = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Sole_Prop').Attribute_Value_Long__c;
        String Business_Type_Company = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Company').Attribute_Value_Long__c;
        String Business_Type_Subchapter = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Subchapte').Attribute_Value_Long__c;
        if (acct.Customer_Classification__c != null && Business_Type_Corporation != null && Business_Type_Corporation.containsIgnoreCase(acct.Customer_Classification__c)) {
            result.companyStructCode = 'CORPORATION';
        } else if (acct.Customer_Classification__c != null && Business_Type_Native != null && Business_Type_Native.containsIgnoreCase(acct.Customer_Classification__c)) {
            result.companyStructCode = 'NATIVE BAND';
        } else if (acct.Customer_Classification__c != null && Business_Type_SoleProp != null && Business_Type_SoleProp.containsIgnoreCase(acct.Customer_Classification__c)) {
            result.companyStructCode = 'INDIVIDUAL';
        } else if (acct.Customer_Classification__c != null && Business_Type_Company != null && Business_Type_Company.containsIgnoreCase(acct.Customer_Classification__c)) {
            result.companyStructCode = 'LIMITED LIABILITY COMPANY';
        } else if (acct.Customer_Classification__c != null && Business_Type_Subchapter != null && Business_Type_Subchapter.containsIgnoreCase(acct.Customer_Classification__c)) {
            result.companyStructCode = 'SUBCHAPTER S CORP';
        } else if (acct.Customer_Classification__c != null) {
            result.companyStructCode = acct.Customer_Classification__c.toUpperCase();
        } else if (acct.Customer_Classification__c != null) {
            result.companyStructCode = acct.Customer_Classification__c.toUpperCase();
        }

        result.dateBussEstablished = acct.Cust_Business_Start_Date__c;
        if (acct.Customer_Contact_Name__c != null) {
            result.FirstName = acct.Customer_Contact_Name__c.substringBeforeLast(' ');
            result.LastName = acct.Customer_Contact_Name__c.substringAfterLast(' ');
        }
        result.companyName = acct.Name;
        result.industryType = acct.Industry;
        if (acct.Account_country__c != '' && acct.Account_country__c != null) {
            result.jurisdictionCountry = acct.Account_country__c;
        } else {
            result.jurisdictionCountry = acct.Billing_Country_OCA__c;
        }
        result.currencyCode = acct.CurrencyISOCode;

        result.doingBusinessAs = acct.Cust_DBA__c;

        return result;
    }

    public static CS_SF2CS_WSDL.parties buildPartyPayload(Opportunity opp, Online_Credit_Application__c oca, list<Online_Credit_Application_Owner__c> ownerList) {
        CS_SF2CS_WSDL.parties result = new CS_SF2CS_WSDL.parties();
        result.partyInfo = new List<CS_SF2CS_WSDL.partyInfo>();
        list<Contact> contactList = new List<Contact>();
        list<Account> createPartyList = new List<Account>();
        createPartyList = getCreatePartyList(opp);
        boolean isSoleTrader = false;

        for (Account a : createPartyList) {
            CS_SF2CS_WSDL.partyInfo aVO = new CS_SF2CS_WSDL.partyInfo();
            aVO = populatePartyInfo(a);
            if (ownerList.size() > 0) {
                aVO.dateofBirth = ownerList[0].Date_of_Birth__c;
            }

            aVO.contacts = new CS_SF2CS_WSDL.contacts();
            aVO.contacts.contactInfo = new List<CS_SF2CS_WSDL.contactInfo>();

            if (oca.Id != null) {
                String countryName = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);
                aVO.primaryTaxId = oca.Federal_Tax_ID_Number__c;
                aVO.acNumber = oca.ACN__c;
                aVO.secondaryTaxId = countryName == 'AU' && GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId) ? oca.ACN__c : oca.Registration_Number__c;
                aVO.stateOfIncorpotation = oca.Incorporation_State__c;
                aVO.totalRevenues = oca.Total_Revenues_Turnover__c;
                if (countryName == 'US' && (GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId) || GC_OCA_Utils.isThisOCAOfRetailType(oca.RecordTypeId))) {
                    aVO.grossAnnualRevenue = String.valueOf(oca.Gross_Annual_Revenue__c);
                    aVO.industry = oca.Account__r.OCA_Industry__c;
                    aVO.doingBusinessAs = oca.Account__r.Cust_DBA__c;
                    aVO.numberOfEmployees = oca.Dual_Number_of_Employees__c;
                    aVO.uniqueIdentifier = oca.Retail_DF_Unique_Identifier__c;
                    aVO.sosstatus = oca.SoS_Status__c;
                    aVO.ocaname = oca.Name;
                    aVO.countyname = oca.Retail_Account__r.County__c;
                    aVO.countycode = oca.Retail_Account__r.County_Code__c;
                    aVO.cicsubcode = oca.Retail_Account__r.Sub_CIC_Code__c;
                    aVO.DoddFrankCompletionDate = String.valueOf(oca.Retail_Account__r.Last_Dodd_Frank_Collected_Date__c);
                    aVO.annualRevenueLastModifiedDate = String.valueOf(oca.Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c);
                    aVO.modifiedBy = oca.LastModifiedBy.Name;
                    aVO.Idverify = oca.ID_Check_Complete__c;
                    aVO.flagForDualApplication = String.valueOf(GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId));
                    if ((oca.SoS_Status__c == 'ACTIVE' || oca.SoS_Status__c == 'INACTIVE') && oca.ID_Check_Complete__c == 'Yes' && oca.Business_Legal_Name__c != null && oca.Business_Legal_Name__c != '') {
                        aVO.verifiedLegalName = oca.Business_Legal_Name__c;
                    }
                }

                if (oca.Prior_Bankruptcy__c == 'Yes') {
                    aVO.priorBankruptcy = '1';
                } else {
                    aVO.priorBankruptcy = '0';
                }

                if (oca.Sales_Tax_Exempt__c == true) {
                    aVO.customerTaxExmpt = 'Yes';
                } else {
                    aVO.customerTaxExmpt = 'No';
                }
                CS_SF2CS_WSDL.contactInfo cVOPrime = new CS_SF2CS_WSDL.contactInfo();
                cVOPrime.addresses = new CS_SF2CS_WSDL.addresses();
                cVOPrime.addresses.addressInfo = new List<CS_SF2CS_WSDL.addressInfo>();
                cVOPrime.FirstName = oca.Business_Contact__r.FirstName;
                cVOPrime.LastName = oca.Business_Contact__r.LastName;
                cVOPrime.secondLastName = oca.Business_Contact__r.Second_Last_Name__c;
                cVOPrime.isPrimary = '1';
                cVOPrime.mobilePhone = oca.Business_Contact__r.MobilePhone;
                cVOPrime.Phone = oca.Business_Contact__r.Phone;
                cVOPrime.Email = oca.Business_Contact__r.Email;
                cVOPrime.Fax = oca.Business_Contact__r.Fax;
                cVOPrime.middleName = oca.Business_Contact__r.Middle_Name__c;
                aVO.contacts.contactInfo.add(cVOPrime);
                if ((a.Customer_Classification__c == 'INDIVIDUAL' || a.Customer_Classification__c == 'Sole Proprietor' || a.Customer_Classification__c == 'Sole Trader') && oca.Are_you_oca_owner__c == true) {
                    isSoleTrader = true;
                    aVO.SSN = ownerList[0].Social_Security_Number__c;
                    aVO.FirstName = ownerList[0].Contact__r.FirstName;
                    aVO.LastName = ownerList[0].Contact__r.LastName;
                    aVO.secondLastName = ownerList[0].Contact__r.Second_Last_Name__c;
                    aVO.indivAnnualIncome = ownerList[0].Annual_Income__c;
                    aVO.dateOfBirth = ownerList[0].Date_of_Birth__c;
                    aVO.driverLicenseNum = ownerList[0].Drivers_Licence_Number__c;
                    if (ownerList[0].Drivers_License_Country__c != null) {
                        aVO.driverLicenseState = ownerList[0].Drivers_License_Country__c + ownerList[0].Drivers_License_State__c;
                    } else {
                        aVO.driverLicenseState = ownerList[0].Drivers_License_State__c;
                    }
                    if (ownerList[0].contact__c != null) {
                        aVO.middleName = ownerList[0].contact__r.Middle_Name__c;
                    }
                    aVO.indivNetWorth = ownerList[0].Net_Worth__c;
                    if (ownerList[0].Legal_Name__c != '' && ownerList[0].Legal_Name__c != null && ownerList[0].Document_Verification_Trust_Status__c != null && ownerList[0].Document_Verification_Trust_Status__c != '' && ownerList[0].Document_Verification_Trust_Status__c == 'Y') {
                        aVO.verifiedLegalName = ownerList[0].Legal_Name__c;
                    }
                    aVO.Idverify = ownerList[0].ID_Check_Complete__c == 'Failed' ? 'Callout Failed' : ownerList[0].ID_Check_Complete__c;
                    aVO.yearsAsOwner = ConverterUtil.tostring(ownerList[0].Contact__r.Years_As_Owner__c);
                    aVO.stateOfBirth = ownerList[0].state_of_birth__c;
                    aVO.countryOfBirth = ownerList[0].country_of_birth__c;
                    aVO.gender = ownerList[0].gender__c;
                    aVO.nationality = ownerList[0].nationality__c;
                    aVO.sosstatus = ownerList[0].SoS_Status__c;
                    aVO.position = ownerList[0].Position_of_Occupation__c;
                    if (ownerList[0].signed_agreements__r != null && ownerList[0].signed_agreements__r.size() > 0) {
                        aVO.dateCreditAppSigned = string.valueof(date.valueof(ownerList[0].signed_agreements__r[0].createddate));
                    }

                    if (ownerList[0].contact__c != oca.Business_Contact__c && ownerList[0].contact__c != null) {
                        CS_SF2CS_WSDL.contactInfo cVO = new CS_SF2CS_WSDL.contactInfo();
                        cVO.FirstName = ownerList[0].Contact__r.FirstName;
                        cVO.LastName = ownerList[0].Contact__r.LastName;
                        cVO.secondLastName = ownerList[0].Contact__r.Second_Last_Name__c;
                        cVO.mobilePhone = ownerList[0].Contact__r.mobilePhone;
                        cVO.Phone = ownerList[0].Contact__r.Phone;
                        cVO.Email = ownerList[0].Contact__r.email;
                        cVO.Fax = ownerList[0].Contact__r.Fax;
                        aVO.contacts.contactInfo.add(cVO);
                    }
                    Online_Credit_Application_Owner__c owner = ownerList.remove(0);
                }
            }
            string primaryContactId = '';
            if (oca.Id != null && oca.Business_Contact__c != null) {
                primaryContactId = oca.Business_Contact__c;
            }
            contactList = getContactList(createPartyList, primaryContactId);
            for (Contact c : contactList) {
                if (c.AccountId == a.Id) {
                    CS_SF2CS_WSDL.contactInfo cVO = new CS_SF2CS_WSDL.contactInfo();
                    cVO = populateContact(c);
                    aVO.contacts.contactInfo.add(cVO);
                }
            }
            boolean sameAddressFlag = true;
            if (a.ShippingStreet != a.BillingStreet || a.ShippingCity != a.BillingCity || a.ShippingState != a.BillingState || a.ShippingCountry != a.BillingCountry || a.ShippingPostalCode != a.BillingPostalCode) {
                sameAddressFlag = false;
            }
            aVO.addresses = new CS_SF2CS_WSDL.addresses();
            aVO.addresses.addressInfo = new List<CS_SF2CS_WSDL.addressInfo>();

            addressWrapper accountBilling = new addressWrapper();
            accountBilling.addressName = 'Bill To 1';
            accountBilling.addressLine1 = a.BillingStreet;
            accountBilling.city = a.BillingCity;
            accountBilling.state = a.BillingState;
            accountBilling.postalcode = a.BillingPostalCode;
            accountBilling.country = a.Billing_Country_OCA__c;
            if (accountBilling.country == 'FR') {
                accountBilling.state = 'FRILE';
            }
            accountBilling.addressType = 'BILL_TO';
            CS_SF2CS_WSDL.addressInfo billingAddVO = populateAddress(accountBilling);
            aVO.addresses.addressInfo.add(billingAddVO);

            if (!sameAddressFlag) {
                accountBilling.addressName = 'Ship To 2';
                accountBilling.addressType = 'SHIP_TO';
                billingAddVO = populateAddress(accountBilling);
                aVO.addresses.addressInfo.add(billingAddVO);
            }

            if (a.ShippingStreet != null) {
                addressWrapper accountShipping = new addressWrapper();
                accountShipping.addressName = 'Install At 1';
                accountShipping.addressLine1 = a.ShippingStreet;
                accountShipping.city = a.ShippingCity;
                accountShipping.state = a.ShippingState;
                accountShipping.postalCode = a.ShippingPostalCode;
                accountShipping.country = a.ShippingCountry;
                if (accountBilling.country == 'FR') {
                    accountShipping.country = 'FR';
                    accountShipping.state = 'FRILE';
                }
                accountShipping.addressType = 'INSTALL_AT';

                CS_SF2CS_WSDL.addressInfo shippingAddVO = populateAddress(accountShipping);
                aVO.addresses.addressInfo.add(shippingAddVO);
                accountShipping.addressType = 'SHIP_TO';
                accountShipping.addressName = 'Docs';
                shippingAddVO = populateAddress(accountShipping);
                aVO.addresses.addressInfo.add(shippingAddVO);
            }

            result.partyInfo.add(aVO);
        }

        //start populating OCA Object to partyInfo
        if (ownerList.size() > 0) {
            for (Online_Credit_Application_Owner__c o : ownerList) {
                CS_SF2CS_WSDL.partyInfo ocaVO = new CS_SF2CS_WSDL.partyInfo();
                ocaVO = populatePartyInfoFromOwner(o);

                result.partyInfo.add(ocaVO);
            }
        }

        return result;
    }

    public static list<Contact> getContactList(list<Account> acctList, string primaryContact) {
        list<Contact> result = new List<Contact>();
        try {
            result = [
                SELECT Id, AccountId, Contact_Type__c, MailingStreet, MailingCity, MailingState, MailingPostalCode, MailingCountry, FirstName, LastName, Second_Last_Name__c, Phone, Email, fax, Middle_Name__c, MobilePhone, Account.County_Code__c, Account.County__c
                FROM Contact
                WHERE AccountId IN :acctList AND Id != :primaryContact
                WITH SYSTEM_MODE
            ];
        } catch (Exception e) {
            System.debug(e.getMessage());
        }

        return result;
    }

    public static CS_SF2CS_WSDL.contactInfo populateContact(Contact contact) {
        CS_SF2CS_WSDL.contactInfo result = new CS_SF2CS_WSDL.contactInfo();

        result.FirstName = contact.FirstName;
        result.LastName = contact.LastName;
        result.secondLastName = contact.Second_Last_Name__c;
        result.contactType = contact.Contact_Type__c;
        result.Phone = contact.Phone;
        result.mobilePhone = contact.mobilePhone;
        result.Email = contact.Email;
        result.fax = contact.Fax;
        result.middleName = contact.Middle_Name__c;

        return result;
    }

    public static CS_SF2CS_WSDL.addressInfo populateAddress(addressWrapper addVO) {
        CS_SF2CS_WSDL.addressInfo result = new CS_SF2CS_WSDL.addressInfo();

        result.addressName = addVO.addressName;
        result.addressLine1 = addVO.addressLine1;
        result.addressLine2 = addVO.addressLine2;
        result.addressLine3 = addVO.addressLine3;
        result.addressLine4 = addVO.addressLine4;
        result.city = addVO.city;
        result.county = addVO.county;
        result.state = addVO.state;
        result.postalCode = addVO.postalCode;
        result.country = addVO.country;
        result.addressType = addVO.addressType;

        return result;
    }

    public static CS_SF2CS_WSDL.partyInfo populatePartyInfoFromOwner(Online_Credit_Application_Owner__c owner) {
        CS_SF2CS_WSDL.partyInfo result = new CS_SF2CS_WSDL.partyInfo();

        result.sfdcAccountId = owner.Id;
        if (owner.Co_Applicant_Type__c == 'Business') {
            result.entityType = '0';
            result.companyStructCode = 'CORPORATION';
        } else {
            result.entityType = '1';
            result.companyStructCode = 'INDIVIDUAL';
        }
        if (owner.Contact__c != null) {
            result.firstName = owner.Contact__r.FirstName;
            result.lastName = owner.Contact__r.LastName;
            result.middleName = owner.Contact__r.Middle_Name__c;
        } else {
            result.firstName = owner.First_Name__c;
            result.lastName = owner.Last_Name__c;
            result.middleName = owner.Middle_Name__c;
        }
        result.companyName = owner.Business_Name__c;
        result.secondLastName = owner.Contact__r.Second_Last_Name__c;
        result.SSN = owner.Social_Security_Number__c;
        result.indivAnnualIncome = owner.Annual_Income__c;
        result.dateOfBirth = owner.Date_of_Birth__c;
        result.driverLicenseNum = owner.Drivers_Licence_Number__c;
        if (owner.Drivers_License_Country__c != null) {
            result.driverLicenseState = owner.Drivers_License_Country__c + owner.Drivers_License_State__c;
        } else {
            result.driverLicenseState = owner.Drivers_License_State__c;
        }
        result.indivNetWorth = owner.Net_Worth__c;
        if (owner.Legal_Name__c != '' && owner.Legal_Name__c != null && owner.Document_Verification_Trust_Status__c != null && owner.Document_Verification_Trust_Status__c != '' && owner.Document_Verification_Trust_Status__c == 'Y') {
            result.verifiedLegalName = owner.Legal_Name__c;
        }
        result.stateOfBirth = owner.state_of_birth__c;
        result.countryOfBirth = owner.country_of_birth__c;
        result.gender = owner.gender__c;
        result.nationality = owner.nationality__c;
        result.Idverify = owner.ID_Check_Complete__c;
        result.sosstatus = owner.SoS_Status__c;
        result.position = owner.Position_of_Occupation__c;
        if (owner.signed_agreements__r != null && owner.signed_agreements__r.size() > 0) {
            result.dateCreditAppSigned = string.valueof(date.valueof(owner.signed_agreements__r[0].createddate));
        }
        result.contacts = new CS_SF2CS_WSDL.contacts();
        result.contacts.contactInfo = new List<CS_SF2CS_WSDL.contactInfo>();
        CS_SF2CS_WSDL.contactInfo cVO = new CS_SF2CS_WSDL.contactInfo();
        cVO.addresses = new CS_SF2CS_WSDL.addresses();
        cVO.addresses.addressInfo = new List<CS_SF2CS_WSDL.addressInfo>();
        CS_SF2CS_WSDL.addressInfo addVO = new CS_SF2CS_WSDL.addressInfo();
        CS_SF2CS_WSDL.addressInfo addVO2 = new CS_SF2CS_WSDL.addressInfo();
        if (owner.Contact__c != null) {
            cVO.FirstName = owner.Contact__r.FirstName;
            cVO.LastName = owner.Contact__r.LastName;
            cVO.secondLastName = owner.Contact__r.Second_Last_Name__c;
            cVO.mobilePhone = owner.Contact__r.mobilePhone;
            cVO.Phone = owner.Contact__r.Phone;
            cVO.Email = owner.Contact__r.email;
            cVO.Fax = owner.Contact__r.Fax;
            cVo.middleName = owner.contact__r.Middle_Name__c;

            addVO.addressType = 'BILL_TO';
            addVO.addressName = 'Bill to 1';
            addVO.addressLine1 = owner.Contact__r.MailingStreet;
            addVO.city = owner.Contact__r.MailingCity;
            addVO.state = owner.Contact__r.MailingState;
            addVO.postalCode = owner.Contact__r.MailingPostalCode;
            addVO.country = owner.Contact__r.MailingCountry;
            addVO.email = owner.Contact__r.email;
            addVO.mobilePhone = owner.Contact__r.mobilePhone;
            addVO.phone = owner.Online_Credit_Application__r.Business_Phone__c;
            cVO.addresses.addressInfo.add(addVO);
            addVO2.addressType = 'SHIP_TO';
            addVO2.addressName = 'Docs';
            addVO2.addressLine1 = owner.Contact__r.MailingStreet;
            addVO2.city = owner.Contact__r.MailingCity;
            addVO2.state = owner.Contact__r.MailingState;
            addVO2.postalCode = owner.Contact__r.MailingPostalCode;
            addVO2.country = owner.Contact__r.MailingCountry;
            addVO2.email = owner.Contact__r.email;
            addVO2.mobilePhone = owner.Contact__r.mobilePhone;
            addVO2.phone = owner.Contact__r.phone;
            cVO.addresses.addressInfo.add(addVO2);
            result.jurisdictionCountry = owner.Contact__r.MailingCountry;
            result.contacts.contactInfo.add(cVO);
        }

        return result;
    }

    public static list<Account> getRelatedPartyList(Opportunity opp) {
        list<Account> result = new List<Account>();
        try {
            result = [
                SELECT id, name, CS_CustomerNo__c, Registry_Id__c, Billing_Country_OCA__c, Cust_DBA__c, CustDBA__c, County_Code__c, County__c, (SELECT id, Customer_Relation_Code__c FROM related_parties__r)
                FROM account
                WHERE id IN (SELECT account__c FROM related_party__c WHERE opportunity__c = :opp.Id)
                WITH SYSTEM_MODE
            ];
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        return result;
    }

    public static list<IST__SuperTRUMP_Pricing_Quote__c> getQuotewithopp(string oppId) {
        list<IST__SuperTRUMP_Pricing_Quote__c> result = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        try {
            result = [SELECT id, IST__FinanceType__c, IST__Term__c, Opportunity__c FROM IST__SuperTRUMP_Pricing_Quote__c WHERE Opportunity__c = :oppId WITH system_mode LIMIT 1];
        } catch (Exception e) {
            system.debug(e.getMessage());
        }
        return result;
    }

    public static list<IST__SuperTRUMP_Pricing_Quote__c> getQuote(string quoteId) {
        list<IST__SuperTRUMP_Pricing_Quote__c> result = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        try {
            result = [SELECT id, IST__FinanceType__c, IST__Term__c FROM IST__SuperTRUMP_Pricing_Quote__c WHERE id = :quoteId WITH SYSTEM_MODE LIMIT 1];
        } catch (Exception e) {
        }
        return result;
    }

    public static CS_SF2CS_WSDL.pricingInfo populatePricing(IST__SuperTRUMP_Pricing_Quote__c quote) {
        CS_SF2CS_WSDL.pricingInfo result = new CS_SF2CS_WSDL.pricingInfo();

        result.termInMonths = ConverterUtil.toString(quote.IST__Term__c);
        result.financialProductType = quote.IST__FinanceType__c;
        return result;
    }

    public static CS_SF2CS_WSDL.assetInfo populateAsset(OpportunityLineItem oppProd) {
        CS_SF2CS_WSDL.assetInfo result = new CS_SF2CS_WSDL.assetInfo();
        result.catAssetId = oppProd.Product2.VMT_Asset_Id__c;
        result.newUsedStatus = oppProd.Used_or_New__c;
        result.assetTitle = oppProd.Product2.Name;
        result.equipmentType = oppProd.Product2.Product_Division__c;
        result.productFamily = oppProd.Product2.Family;
        result.manufacturer = 'CATERPILLAR';
        result.manufacturerYear = string.valueof(system.today().year());
        result.model = oppProd.Product2.Name;
        result.newUsedStatus = oppProd.Equipment_Status__c;
        result.assetQuantity = '1';
        result.assetCost = ConverterUtil.toString(oppProd.UnitPrice);
        result.stateTitled = oppProd.Opportunity.Account.Shippingstate;
        result.assetTypeCode = GC_OCA_Callout_Static_Value__mdt.getInstance('assetTypeCode_ATOM').Attribute_Value_Long__c;
        result.residualModelCount = GC_OCA_Callout_Static_Value__mdt.getInstance('residualModelCount_ATOM').Attribute_Value_Long__c;
        result.residualModelCount = GC_OCA_Callout_Static_Value__mdt.getInstance('residualModelCount_ATOM').Attribute_Value_Long__c;
        result.stdConstEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('stdConstEnvFlag_ATOM').Attribute_Value_Long__c;
        result.corrosiveEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('corrosiveEnvFlag_ATOM').Attribute_Value_Long__c;
        result.abrasiveEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('abrasiveEnvFlag_ATOM').Attribute_Value_Long__c;
        result.highImpactEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('highImpactEnvFlag_ATOM').Attribute_Value_Long__c;
        result.heavyIndusEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('heavyIndusEnvFlag_ATOM').Attribute_Value_Long__c;
        result.harshAbusiveEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('harshAbusiveEnvFlag_ATOM').Attribute_Value_Long__c;
        result.manureEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('manureEnvFlag_ATOM').Attribute_Value_Long__c;
        result.situatEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('situatEnvFlag_ATOM').Attribute_Value_Long__c;
        result.localHaulingFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('localHaulingFlag_ATOM').Attribute_Value_Long__c;
        result.longHaulingFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('longHaulingFlag_ATOM').Attribute_Value_Long__c;
        result.otherEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('otherEnvFlag_ATOM').Attribute_Value_Long__c;
        result.pwc = GC_OCA_Callout_Static_Value__mdt.getInstance('pwcFlag_ATOM').Attribute_Value_Long__c;
        if (oppProd.Opportunity.SHOP_Order_Number__c != null && oppProd.Opportunity.SHOP_Order_Number__c != '') {
            result.assetTypeCode = GC_OCA_Callout_Static_Value__mdt.getInstance('assetTypeCode_ATOM').Attribute_Value_Long__c;
            result.residualModelCount = GC_OCA_Callout_Static_Value__mdt.getInstance('residualModelCount_ATOM').Attribute_Value_Long__c;
        }

        result.assetConfigs = new CS_SF2CS_WSDL.assetConfigs();
        result.assetConfigs.assetConfigInfo = new CS_SF2CS_WSDL.assetConfigInfo();
        result.assetConfigs.assetConfigInfo.assetConfigCode = result.assetConfigs.assetConfigInfo.assetConfigCode = GC_OCA_Callout_Static_Value__mdt.getInstance('assetConfigCodeFlag_ATOM').Attribute_Value_Long__c;
        return result;
    }

    public static CS_SF2CS_WSDL.assetSubsidyInfo populateAssetSubsidy(OpportunityLineItem oppProd) {
        CS_SF2CS_WSDL.assetSubsidyInfo result = new CS_SF2CS_WSDL.assetSubsidyInfo();

        result.gcssCode = oppProd.Merchandise_Program1__r.GCS_Program_Code__c;
        result.usedPercentage = ConverterUtil.toString(oppProd.Merchandise_Program1__r.VariancePercent__c);
        result.usedAmount = ConverterUtil.toString(oppProd.Merchandise_Program1__r.VarianceAmount__c);
        return result;
    }

    public static CS_SF2CS_WSDL.transactionData populateTransactionData(Opportunity opp) {
        CS_SF2CS_WSDL.transactionData result = new CS_SF2CS_WSDL.transactionData();

        result.sfdcAccountId = opp.AccountId;
        result.csPartyId = opp.Account.CS_CustomerNo__c;
        result.oebsPartyId = opp.Account.Registry_Id__c;
        if (opp.LeadSource == 'Online Credit App') {
            //this is an OCA opportunity
            result.countryCode = opp.Account.Billing_Country_OCA__c;
        } else {
            //this is a QQ or Core opportunity
            if (opp.Account.Account_country__c != '' && opp.Account.Account_country__c != null) {
                result.countryCode = opp.Account.Account_country__c;
            } else {
                result.countryCode = opp.Account.Account_Ship_To_Country__c;
            }
        }

        result.currencyCode = opp.CurrencyISOCode;
        result.dealerCode = opp.Dealer__r.Dealer_code_short__c;
        result.dealerRegion = opp.Dealer__r.Dealer_Region__c;
        result.regionalOffice = getRegionalOfficeCode(opp.Dealer__r.Dealer_Region__c);
        result.dealerSupplierNum = opp.Dealer__r.Supplier_Number__c;
        if (opp.SHOP_Order_Number__c != null && opp.SHOP_Order_Number__c != '') {
            result.transactionDescription = GC_OCA_Callout_Static_Value__mdt.getInstance('transactionDescriptionFlag_ATOM').Attribute_Value_Long__c;
            result.externalDealFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('externalDealFlag_ATOM').Attribute_Value_Long__c;
            result.subSourceSystem = GC_OCA_Callout_Static_Value__mdt.getInstance('subSourceSystem_ATOM').Attribute_Value_Long__c;
            result.operatingUnit = GC_OCA_Callout_Static_Value__mdt.getInstance('operatingUnit_ATOM').Attribute_Value_Long__c;
            result.profitCenter = GC_OCA_Callout_Static_Value__mdt.getInstance('profitCenter_ATOM').Attribute_Value_Long__c;
            result.financeProgram = GC_OCA_Callout_Static_Value__mdt.getInstance('financeProgram_ATOM').Attribute_Value_Long__c;
            result.territoryManager = GC_OCA_Callout_Static_Value__mdt.getInstance('territoryManager_ATOM').Attribute_Value_Long__c;
            result.dealerSalesRep = GC_OCA_Callout_Static_Value__mdt.getInstance('dealerSalesRep_ATOM').Attribute_Value_Long__c;
            result.dealerSubmittalComments = GC_OCA_Callout_Static_Value__mdt.getInstance('dealerSubmittalComments_ATOM').Attribute_Value_Long__c;
        }
        if (opp.Account.Source__c != null) {
            result.profitCenter = opp.Account.Source__c.substringbetween('_');
        }
        return result;
    }

    public static CS_SF2CS_WSDL.relatedPartyInfo populateRelatedPartyFromOwner(Online_Credit_Application_Owner__c owner) {
        CS_SF2CS_WSDL.relatedPartyInfo result = new CS_SF2CS_WSDL.relatedPartyInfo();

        result.sfdcAccountId = owner.Id;
        result.ownershipPercentage = owner.of_Ownership__c;
        if (owner.Contact__r.Years_As_Owner__c != null) {
            result.yearsAsOwner = ConverterUtil.tostring(owner.Contact__r.Years_As_Owner__c);
        }
         String countryName = GC_OCA_Utils.getLanguageLocale(owner.Online_Credit_Application__r.OCA_Locale__c);
         result.relationshipType = countryName == 'AU' && GC_OCA_Utils.isThisOCAOfDualType(owner.Online_Credit_Application__r.RecordTypeId) ? 'GUAR' : owner.CS_Relationship_Type__c;
        if (result.relationshipType == 'GUAR') {
            result.guaranteeType = 'AMTOFLOAN';
        }
        if (owner.signed_agreements__r != null && owner.signed_agreements__r.size() > 0) {
            result.dateCreditAppSigned = string.valueof(date.valueof(owner.signed_agreements__r[0].createddate));
        }
        return result;
    }

    public static CS_SF2CS_WSDL.relatedPartyInfo populateRelatedParty(Account acct) {
        CS_SF2CS_WSDL.relatedPartyInfo result = new CS_SF2CS_WSDL.relatedPartyInfo();
        return result;
    }

    public static CS_SF2CS_WSDL.transactionData buildTransPayload(Opportunity opp, Online_Credit_Application__c oca, list<Online_Credit_Application_Owner__c> ownerList, string quoteId) {
        CS_SF2CS_WSDL.transactionData result = new CS_SF2CS_WSDL.transactionData();
        list<OpportunityLineItem> oppProdList = new List<OpportunityLineItem>();
        oppProdList = getOppProdList(opp);
        list<Account> rpList = new List<Account>();
        rpList = getRelatedPartyList(opp);
        list<IST__SuperTRUMP_Pricing_Quote__c> quoteList = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        if (quoteId != null && quoteId != '') {
            quoteList = getQuote(quoteId);
        }
        if (quoteId == null || quoteId == '') {
            quoteList = getQuotewithopp(opp.Id);
        }
        IST__SuperTRUMP_Pricing_Quote__c quote = new IST__SuperTRUMP_Pricing_Quote__c();

        result = populateTransactionData(opp);
        result.PricingInfo = new CS_SF2CS_WSDL.pricingInfo();
        if (quoteList.size() > 0) {
            quote = quoteList[0];
            result.PricingInfo = populatePricing(quote);
        }

        result.Assets = new CS_SF2CS_WSDL.assets();
        result.Assets.assetInfo = new List<CS_SF2CS_WSDL.assetInfo>();
        result.relatedParties = new CS_SF2CS_WSDL.relatedParties();
        result.relatedParties.relatedPartyInfo = new List<CS_SF2CS_WSDL.relatedPartyInfo>();

        for (OpportunityLineItem op : oppProdList) {
            CS_SF2CS_WSDL.assetInfo aVO = new CS_SF2CS_WSDL.assetInfo();
            CS_SF2CS_WSDL.assetSubsidyInfo asVO = new CS_SF2CS_WSDL.assetSubsidyInfo();
            aVO = populateAsset(op);
            asVO = populateAssetSubsidy(op);

            aVO.assetIdentifiers = new CS_SF2CS_WSDL.assetIdentifiers();
            aVO.assetIdentifiers.assetIdentifierInfo = new List<CS_SF2CS_WSDL.assetIdentifierInfo>();

            aVO.assetSubsidies = new CS_SF2CS_WSDL.assetSubsidies();
            aVO.assetSubsidies.assetSubsidyInfo = new List<CS_SF2CS_WSDL.assetSubsidyInfo>();
            aVO.assetSubsidies.assetSubsidyInfo.add(asVO);
            result.Assets.assetInfo.add(aVO);
        }

        for (Account acct : rpList) {
            CS_SF2CS_WSDL.relatedPartyInfo rpVO = new CS_SF2CS_WSDL.relatedPartyInfo();
            rpVO = populateRelatedParty(acct);
            result.relatedParties.relatedPartyInfo.add(rpVO);
        }

        if (oca.Id != null) {
            if (ownerList.size() > 0) {
                for (Online_Credit_Application_Owner__c o : ownerList) {
                    CS_SF2CS_WSDL.relatedPartyInfo rpVO = new CS_SF2CS_WSDL.relatedPartyInfo();
                    rpVO = populateRelatedPartyFromOwner(o);
                    result.relatedParties.relatedPartyInfo.add(rpVO);
                }
            }
        }

        return result;
    }

    public static list<OpportunityLineItem> getOppProdList(Opportunity opp) {
        list<OpportunityLineItem> result = new List<OpportunityLineItem>();
        try {
            result = [
                SELECT Id, OpportunityId, Product2.Name, Product2.VMT_Asset_Id__c, Product2.Family, Product2.Manufacturer__c, Product2.Product_Division__c, Quantity, UnitPrice, Equipment_Status__c, Opportunity.SHOP_Order_Number__c, Merchandise_Program1__r.VarianceAmount__c, Merchandise_Program1__r.VariancePercent__c, Merchandise_Program1__r.GCS_Program_Code__c, Used_or_New__c, Opportunity.Account.ShippingState
                FROM OpportunityLineItem
                WHERE OpportunityId = :opp.Id
                WITH SYSTEM_MODE
            ];
        } catch (Exception e) {
            System.debug(e.getMessage());
        }

        return result;
    }

    public static void createErrorCase(Account acct, Opportunity Opp, Online_Credit_Application__c oca, string errorMessage) {
        if (oca != null) {
            string errorClause = '';

            //for cat card error case
            if (isThisCatCardRecord(oca.recordTypeID)) {
                errorClause = acct.Account_Country__c + '_CA_CS_Error_Case_Creation';
            } else {
                errorClause = acct.Account_Country__c + '_CS_Error_Case_Creation';
            }

            list<CS_Error_Case_Creation__mdt> errorCase = [SELECT Case_Queue__c, Case_Type__c, Country__c FROM CS_Error_Case_Creation__mdt WHERE DeveloperName = :errorClause AND Country__c = :acct.account_country__c WITH SYSTEM_MODE];

            if (errorCase.size() > 0) {
                list<Group> queue = [SELECT id FROM Group WHERE name = :errorCase[0].Case_Queue__c AND type = 'Queue' WITH SYSTEM_MODE];
                Case newCase = new Case();
                recordtype caseRT = [SELECT Id FROM RecordType WHERE DeveloperName = 'Origination' WITH SYSTEM_MODE];
                newCase.OCA_Number__c = oca.Id;
                newCase.OCA_Contact_Name__c = oca.Business_Contact__c;
                newCase.AccountId = acct.Id;
                newCase.Country__c = acct.account_country__c;
                if (opp != null) {
                    newCase.Opportunity__c = Opp.Id;
                }
                newCase.RecordtypeId = caseRT.Id;
                newCase.Type = errorCase[0].Case_Type__c;
                if (queue.size() > 0) {
                    newCase.OwnerId = queue[0].Id;
                }
                newCase.OCA_Error_Message__c = errorMessage;
                Database.insert(newCase, false, System.AccessLevel.SYSTEM_MODE);
                String subArea;
                string emailId = [SELECT Id, email FROM Group WHERE Type = 'Queue' AND NAME = :errorCase[0].Case_Queue__c].email;
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                String[] toAddresses = new List<String>{ emailId };
                mail.setToAddresses(toAddresses);
                mail.setSubject('OCA Submittal Error case in the queue');
                string body = 'OCA Submittal Error case in the queue <br/>' + 'Case Details: <br/>' + 'Case Type: ' + errorCase[0].Case_Type__c + '<br/>' + 'Subject: ' + '<br/><br/>' + 'Error Message: ' + errorMessage;
                mail.setHtmlBody(body);
                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
            }
        }
    }

    public static string processResponse(Account acct, Opportunity Opp, CS_SF2CS_WSDL.buildTransactionResponse_element response) {
       // system.debug('Response: ' + response);
       // system.debug('Response AccountID: ' + response.sfdcAccountId);

        string result = system.label.CS_Opp_Update_Success;

        try {
            list<Account> acctList = new List<Account>();
            Account a = new Account();
            a.Id = response.sfdcAccountId;
            if (String.isNotBlank(response.csPartyId)) {
                a.CS_CustomerNo__c = response.csPartyId;
            }
            acctList.add(a);

            if (acctList.size() > 0) {
                Database.update(acctList, false, System.AccessLevel.SYSTEM_MODE);

            }
            if (response.relParties != null && response.relParties.relPartyInfo != null && response.relParties.relPartyInfo.size() > 0) {
                
                list<Online_Credit_Application_Owner__c> olist = new List<Online_Credit_Application_Owner__c>();

                for (CS_SF2CS_WSDL.relPartyInfo p : response.relParties.relPartyInfo) {
                    id relId = p.sfdcAccountId;
                    if (relId.getSobjectType().getDescribe().getName() == 'Online_Credit_Application_Owner__c') {
                        Online_Credit_Application_Owner__c o = new Online_Credit_Application_Owner__c();
                        o.Id = relId;
                        if (p.csPartyId != '' && p.csPartyId != null) {
                            o.CS_Party_ID__c = p.csPartyId;
                        }
                        olist.add(o);

                    }
                }

                if (oList.size() > 0) {
                    update oList;

                }
            }

            if (response.ResponseStatus.severity == 'ERROR') {
                return 'ERROR: ' + response.ResponseStatus.message;
            }
            if (response.csTrxNumber != '' && response.csTrxNumber != null) {
                opp.CS_Transaction_ID__c = response.csTrxNumber;
                opp.Origination_System__c = 'Capitalstream';
                opp.Transaction_Status__c = response.csTrxStatus;
            }
            Database.update(opp, false, System.AccessLevel.SYSTEM_MODE);
        } catch (exception e) {
            System.debug('getMessage====>' + e.getMessage() + 'At line' + e.getStackTraceString());
            return 'ERROR: ' + e.getMessage();
        }

        return result;
    }

    private static string SFtoCSOpp(string oppId, string source, string quoteId) {
        reqId = oppId;
        Opportunity opp = new Opportunity();
        opp = getOpp(oppId);
        Account acct = [SELECT id, CS_CustomerNo__c, Account_Country__c, Billing_Country_OCA__c FROM Account WHERE Id = :opp.AccountId WITH SYSTEM_MODE];
        list<Online_Credit_Application__c> ocaList = new List<Online_Credit_Application__c>();
        list<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>();

        ocaList = getOCA(opp.Id);
        //added this check to prevent callout from catCard
        if (!ocalist.isEmpty()) {
            if (isThisCatCardRecord(ocaList[0].recordTypeID)) {
                return '';
            }
        }

        Online_Credit_Application__c oca = new Online_Credit_Application__c();

        if (ocaList.size() > 0) {
            oca = ocaList[0];
        }

        if (oca.id != null) {
            ownerList = getOcaOwners(oca.id);

            String ocaRecordTypeName = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById().get(oca.RecordTypeId).getName();
            String countryName = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);
            List<GC_OCA_Callout_Mapping__mdt> csIntegrationConfigs = [
                SELECT
                    DeveloperName,
                    (
                        SELECT Code__c, Record_Type__c, User_Attributes__c, Value__c, GC_OCA_Callout_Mapping__r.CallOut__c, GC_OCA_Callout_Mapping__r.Country_Name__c
                        FROM GC_CA_OCA_Callout_Dynamic_Values__r
                        WHERE Record_Type__c = :ocaRecordTypeName
                    )
                FROM GC_OCA_Callout_Mapping__mdt
                WHERE Inactive__c = FALSE AND Country_Name__c = :countryName AND CallOut__c = 'CS'
                WITH SYSTEM_MODE
            ];

            if (!csIntegrationConfigs.isEmpty()) {
                for (GC_CA_OCA_Callout_Dynamic_Value__mdt csValue : csIntegrationConfigs[0].GC_CA_OCA_Callout_Dynamic_Values__r) {
                    if (csValue.Value__c == 'integrateParty')
                        integrateParty = Integer.valueOf(csValue.Code__c);
                    if (csValue.Value__c == 'createPartyRelations')
                        createPartyRelations = Integer.valueOf(csValue.Code__c);
                    if (csValue.Value__c == 'createTransaction')
                        createTransaction = Integer.valueOf(csValue.Code__c);
                }

                if (GC_OCA_Utils.isThisOCAOfRetailType(oca.RecordTypeId)) {
                    if (String.isNotBlank(opp.SHOP_Order_Number__c) && countryName == 'US') {
                        createTransaction = 1;
                    } else if (countryName != 'US') {
                        integrateParty = 0;
                        createPartyRelations = 1;
                        createTransaction = 1;
                    }
                }
            } else {
                CS_SF2CS_Create.integrateParty = 0;
                CS_SF2CS_Create.createPartyRelations = 1;
                CS_SF2CS_Create.createTransaction = 1;
            }
        }

        try {
            CS_SF2CS_WSDL.parties requestParties = new CS_SF2CS_WSDL.parties();
            CS_SF2CS_WSDL.transactionData requestTrans = new CS_SF2CS_WSDL.transactionData();

            requestParties = buildPartyPayload(opp, oca, ownerList);
            requestTrans = buildTransPayload(opp, oca, ownerList, quoteId);
            list<CS_Setting__mdt> csEnvList = [SELECT value__c FROM CS_Setting__mdt WHERE DeveloperName = 'CS_Instance' WITH SYSTEM_MODE];
            string csEnv = '';
            if (csEnvList.size() > 0) {
                csEnv = csEnvList[0].value__c;
            } else {
                csEnv = 'OPPREF';
            }
            csService.timeout_x = 120000;
            responseElement = csService.buildTransaction(source, oppId, csEnv, requestParties, requestTrans);

            string result = processResponse(acct, opp, responseElement);
            if (result.startswith('ERROR') && (quoteId == '' || quoteId == null)) {
                createErrorCase(acct, Opp, oca, result);
            }
            return result;
        } catch (exception e) {
            if (quoteId == '' || quoteId == null) {
                createErrorCase(acct, Opp, oca, e.getMessage());
            }

            return e.getMessage();
        }
    }

    @Future(callout=true)
    public static void SF2CSService(String oppid, String ocaid) {
        String ocastatus = [SELECT Status__c FROM Online_Credit_Application__c WHERE Id = :ocaid].Status__c;
        if (ocastatus == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED) {
            try {
                String webserviceResult = SFtoCSOpp(oppid, 'SFDC_OCA', '');
            } catch (exception e) {
                throw e;
            }
        }
    }

    public class downloadedDocWrapper {
        @AuraEnabled
        public String docPublicUrl { get; set; }
        @AuraEnabled
        public Boolean isSuccess { get; set; }
    }
    public static string queryAllFields(String strObjectAPIName) {
        DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get(strObjectAPIName).getDescribe();
        List<String> fieldNames = new List<String>(describeResult.fields.getMap().keySet());
        String queryFields = String.join(fieldNames, ',');
        return queryFields;
    }

    public static EmailTemplate getSubmittedEmailTemplate(Online_Credit_Application__c ocaData) {
        EmailTemplate SubmittedEmailTemplate;
        String templateName = 'GC_OCA_Coapplicant_email_confirmation'; // set default to Retail
        if (GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)) {
            if (ocadata.OCA_Locale__c.containsignorecase('fr_CA')) {
                templateName = GC_OCA_Coapp_email_confirm_CatCard_fr_CA;
            } else if (ocadata.OCA_Locale__c.containsignorecase('en_CA')) {
                templateName = GC_OCA_Coapp_email_confirm_CatCard_en_CA;
            } else {
                templateName = GC_OCA_Coapp_email_confirm_CatCard_en_US;
            }
        }
        SubmittedEmailTemplate = [SELECT Id, Subject, Markup, DeveloperName FROM EmailTemplate WHERE DeveloperName = :templateName WITH SYSTEM_MODE];

        return SubmittedEmailTemplate;
    }

    @AuraEnabled
    public static GC_OCA_CoApplicantController.OCADealerResponseWrapper getDealerInfoByOCAId(String token) {
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        String ocaId = (String) payloadMap.get('ocaId');

        GC_OCA_CoApplicantController.OCADealerResponseWrapper dealerInfo = new GC_OCA_CoApplicantController.OCADealerResponseWrapper();
        Online_Credit_Application__c oca = [
            SELECT Dealer_Name__r.Name, Dealer_Email__c, Dealer_Name__r.Dealer_Main_Phone__c, Dealer_Name__r.billingaddress
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId
            WITH SYSTEM_MODE
            LIMIT 1
        ];

        if (oca <> null) {
            dealerInfo.dealerName = oca.Dealer_Name__r.Name;
            dealerInfo.dealerEmailAddress = oca.Dealer_Email__c;
            dealerInfo.dealerPhone = oca.Dealer_Name__r.Dealer_Main_Phone__c;
            dealerInfo.dealerAddress = oca.Dealer_Name__r.billingaddress;
        }

        return dealerInfo;
    }

    public class OCADealerResponseWrapper {
        @AuraEnabled
        public String dealerName { get; set; }

        @AuraEnabled
        public Address dealerAddress { get; set; }

        @AuraEnabled
        public String dealerPhone { get; set; }

        @AuraEnabled
        public String dealerEmailAddress { get; set; }
    }

    @AuraEnabled
    public static List<GC_OCA_TermsAndConditionsController.LabelTranslations> getLabelTranslation(List<string> sfdclabels, string locale) {
        List<GC_OCA_TermsAndConditionsController.LabelTranslations> labelTranslations = GC_OCA_TermsAndConditionsController.getLabelTranslation(sfdclabels, locale);
        return labelTranslations;
    }
}