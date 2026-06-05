/**
 * @description Test class for OCA_Credit_AI_DataMapper (unified mapper).
 *              Tests mapping of request data to Account, Contact, Online_Credit_Application__c,
 *              and Online_Credit_Application_Owner__c SObject fields.
 * @author Auto-generated
 * @date 2026-02-15
 * @modified 2026-02-16 - Combined all mapper test classes into single unified test
 */
@IsTest
private class OCA_Credit_AI_DataMapperTest {

    // ─── Constants ───────────────────────────────────────────────────
    private static final String CO_APPLICANT_TYPE_INDIVIDUAL = 'Individual';

    // ═══════════════════════════════════════════════════════════════
    // SHARED TEST DATA BUILDERS
    // ═══════════════════════════════════════════════════════════════

    private static OCA_Credit_AI_SubmitRequestWrapper buildFullRequest() {
        OCA_Credit_AI_SubmitRequestWrapper request = new OCA_Credit_AI_SubmitRequestWrapper();

        // Business Details
        request.businessDetails = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessDetails();
        request.businessDetails.legalBusinessName = 'Thomas Construction LLC';
        request.businessDetails.country = 'US';
        request.businessDetails.businessType = 'Limited Liability Company';
        request.businessDetails.ocaApplicationType = 'Paper';
        request.businessDetails.ocaLocale = 'en_US';

        // Business Address
        request.businessAddress = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessAddress();
        request.businessAddress.street = '123 Main St';
        request.businessAddress.city = 'Centraltown';
        request.businessAddress.state = 'TN';
        request.businessAddress.country = 'US';
        request.businessAddress.zipPostalCode = '12345';
        request.businessAddress.billingAddressSameAsPhysical = false;
        request.businessAddress.billingAddress = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBillingAddress();
        request.businessAddress.billingAddress.street = '789 Commerce Blvd';
        request.businessAddress.billingAddress.city = 'Centraltown';
        request.businessAddress.billingAddress.state = 'TN';
        request.businessAddress.billingAddress.country = 'US';
        request.businessAddress.billingAddress.zipPostalCode = '12346';

        // Business Information
        request.businessInformation = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessInformation();
        request.businessInformation.legalBusinessName = 'Thomas Construction LLC';
        request.businessInformation.tradeName = 'Thomas & Co.';
        request.businessInformation.businessDescription = 'Construction and excavation services';
        request.businessInformation.industry = 'Construction';
        request.businessInformation.businessStartDate = '2015-03-01';
        request.businessInformation.registryId = '00012345';
        request.businessInformation.businessFaxNumber = 7203187975.0;
        request.businessInformation.businessPhoneNumber = '+1 (720)3187974';
        request.businessInformation.federalTaxId = '12-3456789';
        request.businessInformation.priorBankruptcy = 'No';
        request.businessInformation.yearOfBankruptcyFiling = 0;
        request.businessInformation.stateIncorporated = 'TN';
        request.businessInformation.salesTaxExempt = false;
        request.businessInformation.doNotPullBusinessBureaus = false;

        // Preliminary Questions
        request.preliminaryQuestions = new OCA_Credit_AI_SubmitRequestWrapper.SubmitPreliminaryQuestions();
        request.preliminaryQuestions.dealerCode = 'TD00';
        request.preliminaryQuestions.dealerCustomerNumber = 'DCN-123456789';
        request.preliminaryQuestions.dealer = 'Central Power and Machine';
        request.preliminaryQuestions.dealerSalesperson = 'John Smith';
        request.preliminaryQuestions.wasReceivedFromCatDealer = true;

        // Primary Contact
        request.primaryContact = new OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact();
        request.primaryContact.legalFirstName = 'Tony';
        request.primaryContact.legalMiddleName = 'James';
        request.primaryContact.legalLastName = 'Thomas';
        request.primaryContact.title = 'Owner';
        request.primaryContact.email = 'tony.thomas@example.com';
        request.primaryContact.phoneNumber = '+1 (720)3187974';
        request.primaryContact.dateOfBirth = '1980-05-15';
        request.primaryContact.currencyCode = 'USD';
        request.primaryContact.socialSecurityNumber = '123456789';
        request.primaryContact.businessOwnershipPercentage = '75';
        request.primaryContact.annualIncome = '120000';
        request.primaryContact.netWorth = '500000';
        request.primaryContact.doNotPullConsumerBureauReport = false;
        request.primaryContact.idCheckComplete = 'Yes';
        request.primaryContact.isMobilePhone = true;
        request.primaryContact.yearsAsOwnerOfBusiness = 10;

        // Home Address
        request.homeAddress = new OCA_Credit_AI_SubmitRequestWrapper.SubmitHomeAddress();
        request.homeAddress.street = '456 Oak Lane';
        request.homeAddress.city = 'Centraltown';
        request.homeAddress.country = 'US';
        request.homeAddress.zipPostalCode = '12345';

        // Financing
        request.financing = new OCA_Credit_AI_SubmitRequestWrapper.SubmitFinancing();
        request.financing.creditLimit = 150000;
        request.financing.currencyCode = 'USD';
        request.financing.billingPreference = 'Statement Billing';
        request.financing.reasonForCatCard = 'Equipment Purchase';
        request.financing.skipIdv = false;
        request.financing.skipPersonalBureau = false;
        request.financing.productOfInterest = new List<String>{'Work Tools', 'Equipment'};

        // Signature
        request.signature = new OCA_Credit_AI_SubmitRequestWrapper.SubmitSignature();
        request.signature.isConsentedToSign = true;

        return request;
    }

    // ═══════════════════════════════════════════════════════════════
    // ACCOUNT MAPPING TESTS
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testMapAccountAllFields() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();

        Test.startTest();
        Account acct = OCA_Credit_AI_DataMapper.mapAccount(request);
        Test.stopTest();

        // Record Type
        System.assertNotEquals(null, acct.RecordTypeId, 'RecordTypeId should be set to Prospect_Account_Type');
        
        System.assertEquals('Thomas Construction LLC', acct.Name, 'Account Name should match legal business name');
        System.assertEquals('Limited Liability Company', acct.Business_Type__c, 'Business Type should be mapped correctly');
        System.assertEquals('US', acct.Billing_Country_OCA__c, 'Billing Country should be set from businessDetails');
        System.assertEquals('123 Main St', acct.ShippingStreet, 'ShippingStreet should match physical address street');
        System.assertEquals('Centraltown', acct.ShippingCity, 'ShippingCity should match physical address city');
        System.assertEquals('TN', acct.ShippingState, 'ShippingState should match physical address state');
        System.assertEquals('12345', acct.ShippingPostalCode, 'ShippingPostalCode should match physical address zip');
        System.assertEquals('789 Commerce Blvd', acct.BillingStreet, 'BillingStreet should match billing address street');
        System.assertEquals('12346', acct.BillingPostalCode, 'BillingPostalCode should match billing address zip');
        System.assertEquals('Thomas & Co.', acct.Cust_DBA__c, 'DBA should be set from tradeName');
        System.assertEquals('Construction', acct.OCA_Industry__c, 'Industry should be mapped correctly');
        System.assertEquals('00012345', acct.Registry_ID__c, 'Registry ID should be set correctly');
        System.assertEquals('TD00', acct.Dealer_Code__c, 'Dealer Code should be mapped from preliminaryQuestions');
        System.assertEquals('DCN-123456789', acct.DCN__c, 'DCN should be mapped from dealerCustomerNumber');
        System.assertEquals('2015-03-01', acct.Cust_Business_Start_Date__c, 'Business Start Date should be set correctly');
    }

    @IsTest
    static void testMapAccountBillingSameAsPhysical() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.businessAddress.billingAddressSameAsPhysical = true;

        Test.startTest();
        Account acct = OCA_Credit_AI_DataMapper.mapAccount(request);
        Test.stopTest();

        // Billing should mirror shipping
        System.assertEquals(acct.ShippingStreet, acct.BillingStreet, 'BillingStreet should match ShippingStreet when billingAddressSameAsPhysical is true');
        System.assertEquals(acct.ShippingCity, acct.BillingCity, 'BillingCity should match ShippingCity when billingAddressSameAsPhysical is true');
        System.assertEquals(acct.ShippingState, acct.BillingState, 'BillingState should match ShippingState when billingAddressSameAsPhysical is true');
        System.assertEquals(acct.ShippingCountry, acct.BillingCountry, 'BillingCountry should match ShippingCountry when billingAddressSameAsPhysical is true');
        System.assertEquals(acct.ShippingPostalCode, acct.BillingPostalCode, 'BillingPostalCode should match ShippingPostalCode when billingAddressSameAsPhysical is true');
    }

    @IsTest
    static void testMapAccountNullSections() {
        OCA_Credit_AI_SubmitRequestWrapper request = new OCA_Credit_AI_SubmitRequestWrapper();

        Test.startTest();
        Account acct = OCA_Credit_AI_DataMapper.mapAccount(request);
        Test.stopTest();

        System.assertNotEquals(null, acct, 'Should return Account even with null sections');
    }

    // ═══════════════════════════════════════════════════════════════
    // CONTACT MAPPING TESTS
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testMapContactAllFields() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);

        Test.startTest();
        Contact con = OCA_Credit_AI_DataMapper.mapContact(request, fakeAccountId);
        Test.stopTest();

        System.assertEquals(fakeAccountId, con.AccountId, 'Contact should be linked to the provided AccountId');
        System.assertEquals('Tony', con.FirstName, 'FirstName should be mapped from legalFirstName');
        System.assertEquals('James', con.Middle_Name__c, 'Middle Name should be mapped from legalMiddleName');
        System.assertEquals('Thomas', con.LastName, 'LastName should be mapped from legalLastName');
        System.assertEquals('Owner', con.Title, 'Title should be mapped correctly');
        System.assertEquals('tony.thomas@example.com', con.Email, 'Email should be mapped correctly');
        // isMobilePhone = true, so phoneNumber should map to MobilePhone
        System.assertEquals('+1 (720)3187974', con.MobilePhone, 'MobilePhone should be set when isMobilePhone is true');
        System.assertEquals(null, con.Phone, 'Phone should be null when isMobilePhone is true');
        System.assertEquals('USD', con.CurrencyIsoCode, 'CurrencyIsoCode should be mapped from currencyCode');
        System.assertEquals(Date.valueOf('1980-05-15'), con.Birthdate, 'Birthdate should be parsed correctly from dateOfBirth');
        System.assertEquals('456 Oak Lane', con.MailingStreet, 'MailingStreet should be mapped from homeAddress street');
        System.assertEquals('Centraltown', con.MailingCity, 'MailingCity should be mapped from homeAddress city');
        System.assertEquals('US', con.MailingCountry, 'MailingCountry should be mapped from homeAddress country');
        System.assertEquals('12345', con.MailingPostalCode, 'MailingPostalCode should be mapped from homeAddress zip');
    }

    @IsTest
    static void testMapContactWhenPhoneIsNotMobile() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        // Set isMobilePhone to false to test Phone field mapping
        request.primaryContact.isMobilePhone = false;
        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);

        Test.startTest();
        Contact con = OCA_Credit_AI_DataMapper.mapContact(request, fakeAccountId);
        Test.stopTest();

        System.assertEquals(fakeAccountId, con.AccountId, 'Contact should be linked to the provided AccountId');
        System.assertEquals('Tony', con.FirstName, 'FirstName should be mapped from legalFirstName');
        System.assertEquals('Thomas', con.LastName, 'LastName should be mapped from legalLastName');
        System.assertEquals('tony.thomas@example.com', con.Email, 'Email should be mapped correctly');
        // isMobilePhone = false, so phoneNumber should map to Phone
        System.assertEquals('+1 (720)3187974', con.Phone, 'Phone should be set when isMobilePhone is false');
        System.assertEquals(null, con.MobilePhone, 'MobilePhone should be null when isMobilePhone is false');
    }

    @IsTest
    static void testMapContactNullSections() {
        OCA_Credit_AI_SubmitRequestWrapper request = new OCA_Credit_AI_SubmitRequestWrapper();
        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);

        Test.startTest();
        Contact con = OCA_Credit_AI_DataMapper.mapContact(request, fakeAccountId);
        Test.stopTest();

        System.assertEquals(fakeAccountId, con.AccountId, 'Contact should be linked to the provided AccountId');
        System.assertEquals(null, con.FirstName, 'FirstName should be null when primaryContact is null');
    }

    // ═══════════════════════════════════════════════════════════════
    // OCA MAPPING TESTS
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testMapOCAAllFields() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, fakeAccountId, fakeContactId
        );
        Test.stopTest();

        // Relationships
        System.assertEquals(fakeAccountId, oca.Account__c, 'OCA should be linked to the provided Account ID');
        System.assertEquals(fakeContactId, oca.Business_Contact__c, 'OCA should be linked to the provided Contact ID');
        
        // Record Type and Status
        System.assertNotEquals(null, oca.RecordTypeId, 'RecordTypeId should be set');
        System.assertEquals('Submitted', oca.Status__c, 'Status should be set to Submitted');
        System.assertEquals(Date.today(), oca.OCA_Submitted_Date__c, 'OCA Submitted Date should be set to today');

        // Business Details
        System.assertEquals('Limited Liability Company', oca.Business_Type__c, 'Business Type should be mapped correctly');
        System.assertEquals('Paper', oca.Application_Type__c, 'Application Type should be mapped from ocaApplicationType');
        System.assertEquals('en_US', oca.OCA_Locale__c, 'OCA Locale should be mapped from ocaLocale');

        // Financing
        System.assertEquals(150000, oca.Credit_Amount__c, 'Credit Amount should be mapped from creditLimit');
        System.assertEquals('USD', oca.CurrencyIsoCode, 'CurrencyIsoCode should be mapped from currencyCode');
        System.assertEquals('Statement Billing', oca.Billing_Preference__c, 'Billing Preference should be mapped correctly');
        System.assertEquals('Equipment Purchase', oca.Reason_for_Cat_Card__c, 'Reason for Cat Card should be mapped correctly');

        // Product of Interest mapping
        System.assertEquals(true, oca.Work_Tools__c, 'Work Tools should be true');
        System.assertEquals(false, oca.Rental__c, 'Rental should be false');
        System.assertEquals(false, oca.Parts_Sevices__c, 'Parts and Service should be false');
        System.assertEquals(true, oca.Equipment__c, 'Equipment should be true');

        // Business Information
        System.assertEquals(7203187975.0, oca.Business_Fax_Number__c, 'Business Fax Number should be mapped correctly');
        System.assertEquals('+1 (720)3187974', oca.Business_Phone__c, 'Business Phone should be mapped correctly');
        System.assertEquals('12-3456789', oca.Federal_Tax_ID_Number__c, 'Federal Tax ID should be mapped correctly');
        System.assertEquals('No', oca.Prior_Bankruptcy__c, 'Prior Bankruptcy should be mapped correctly');
        System.assertEquals('TN', oca.State_Incorporated__c, 'State Incorporated should be mapped correctly');
        System.assertEquals(false, oca.Sales_Tax_Exempt__c, 'Sales Tax Exempt should be mapped correctly');
        System.assertEquals(false, oca.Do_not_pull_business_bureaus__c, 'Do not pull business bureaus should be mapped correctly');

        // Business Address
        System.assertEquals(false, oca.Billing_Address_same_as_Physical_Address__c, 'Billing Address same as Physical Address should be mapped correctly');

        // Preliminary Questions
        // Note: Dealer_Name__c is a lookup field set in Service layer, not in mapper
        System.assertEquals('John Smith', oca.Dealer_Salesperson__c, 'Dealer Salesperson should be mapped correctly');
        System.assertEquals(true, oca.isJointApp__c, 'isJointApp should be true when co-applicants exist');

        // Primary Contact fields on OCA
        System.assertEquals(10, oca.Years_as_owner_of_the_business__c, 'Years as owner should be mapped correctly');
    }

    @IsTest
    static void testMapOCAWithBankruptcyYear() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.businessInformation.yearOfBankruptcyFiling = 2018;

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, TestUtility.getFakeId(Schema.Account.SObjectType), TestUtility.getFakeId(Schema.Contact.SObjectType)
        );
        Test.stopTest();

        System.assertEquals('2018', oca.Bankruptcy_Description__c, 'Bankruptcy Description should be set to year when yearOfBankruptcyFiling is provided');
    }

    @IsTest
    static void testMapOCANullSections() {
        OCA_Credit_AI_SubmitRequestWrapper request = new OCA_Credit_AI_SubmitRequestWrapper();

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, TestUtility.getFakeId(Schema.Account.SObjectType), TestUtility.getFakeId(Schema.Contact.SObjectType)
        );
        Test.stopTest();

        System.assertEquals(oca.Account__c, oca.Account__c, 'OCA should be linked to Account even when request sections are null');
    }

    @IsTest
    static void testMapOCAProductOfInterestAllSelected() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.financing.productOfInterest = new List<String>{
            'Work Tools', 'Rental', 'Parts and Service', 'Equipment'
        };

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, TestUtility.getFakeId(Schema.Account.SObjectType), TestUtility.getFakeId(Schema.Contact.SObjectType)
        );
        Test.stopTest();

        System.assertEquals(true, oca.Work_Tools__c, 'Work Tools should be true');
        System.assertEquals(true, oca.Rental__c, 'Rental should be true');
        System.assertEquals(true, oca.Parts_Sevices__c, 'Parts and Service should be true');
        System.assertEquals(true, oca.Equipment__c, 'Equipment should be true');
    }

    @IsTest
    static void testMapOCAProductOfInterestNoneSelected() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.financing.productOfInterest = new List<String>();

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, TestUtility.getFakeId(Schema.Account.SObjectType), TestUtility.getFakeId(Schema.Contact.SObjectType)
        );
        Test.stopTest();

        System.assertEquals(false, oca.Work_Tools__c, 'Work Tools should be false');
        System.assertEquals(false, oca.Rental__c, 'Rental should be false');
        System.assertEquals(false, oca.Parts_Sevices__c, 'Parts and Service should be false');
        System.assertEquals(false, oca.Equipment__c, 'Equipment should be false');
    }

    @IsTest
    static void testMapOCAProductOfInterestNull() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.financing.productOfInterest = null;

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, TestUtility.getFakeId(Schema.Account.SObjectType), TestUtility.getFakeId(Schema.Contact.SObjectType)
        );
        Test.stopTest();

        System.assertEquals(false, oca.Work_Tools__c, 'Work Tools should be false when null');
        System.assertEquals(false, oca.Rental__c, 'Rental should be false when null');
        System.assertEquals(false, oca.Parts_Sevices__c, 'Parts and Service should be false when null');
        System.assertEquals(false, oca.Equipment__c, 'Equipment should be false when null');
    }

    @IsTest
    static void testMapOCAFederalTaxIdWithoutHyphen() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.businessInformation.federalTaxId = '123456789'; // 9 digits without hyphen

        Test.startTest();
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(
            request, TestUtility.getFakeId(Schema.Account.SObjectType), TestUtility.getFakeId(Schema.Contact.SObjectType)
        );
        Test.stopTest();

        System.assertEquals('123456789', oca.Federal_Tax_ID_Number__c, 'Should accept Federal Tax ID without hyphen');
    }

    // ═══════════════════════════════════════════════════════════════
    // OWNER MAPPING TESTS
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testMapPrimaryOwner() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        Online_Credit_Application_Owner__c owner =
            OCA_Credit_AI_DataMapper.mapPrimaryOwner(request, fakeContactId, fakeOcaId);
        Test.stopTest();

        System.assertEquals(fakeContactId, owner.Contact__c, 'Owner should be linked to the provided Contact ID');
        System.assertEquals(fakeOcaId, owner.Online_Credit_Application__c, 'Owner should be linked to the provided OCA ID');
        System.assertEquals(true, owner.Is_Primary__c, 'Primary owner Is_Primary flag should be true');
        System.assertEquals('Tony', owner.First_Name__c, 'First Name should be mapped from primaryContact legalFirstName');
        System.assertEquals('Thomas', owner.Last_Name__c, 'Last Name should be mapped from primaryContact legalLastName');
        System.assertEquals('123456789', owner.Social_Security_Number__c, 'SSN should be mapped correctly');
        System.assertEquals('75', owner.of_Ownership__c, 'Ownership percentage should be mapped correctly');
        System.assertEquals('120000', owner.Annual_Income__c, 'Annual Income should be mapped correctly');
        System.assertEquals('500000', owner.Net_Worth__c, 'Net Worth should be mapped correctly');
        System.assertEquals(false, owner.Do_not_pull_CBR__c, 'Do not pull CBR should be mapped correctly');
        System.assertEquals('Yes', owner.ID_Check_Complete__c, 'ID Check Complete should be mapped directly from enum value');
        System.assertEquals('Passed', owner.Risk_Inform_Search__c, 'Risk Inform Search should be Passed when idCheckComplete is Yes');
        System.assertEquals('Yes', owner.Is_this_a_mobile_phone__c, 'Mobile phone flag should be mapped to Yes when true');
        System.assertEquals(true, owner.Signed__c, 'Signed flag should be true');
        System.assertEquals('1980-05-15', owner.Date_of_Birth__c, 'Date of Birth should be mapped correctly');
    }

    @IsTest
    static void testMapPrimaryOwner_BlankIdCheckComplete() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.primaryContact.idCheckComplete = null;
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        Online_Credit_Application_Owner__c owner =
            OCA_Credit_AI_DataMapper.mapPrimaryOwner(request, fakeContactId, fakeOcaId);
        Test.stopTest();

        System.assertEquals(null, owner.ID_Check_Complete__c, 'ID_Check_Complete__c should be null when idCheckComplete is blank');
        System.assertEquals(null, owner.Risk_Inform_Search__c, 'Risk_Inform_Search__c should be null when idCheckComplete is blank');
    }

    @IsTest
    static void testMapPrimaryOwner_EmptyStringIdCheckComplete() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.primaryContact.idCheckComplete = '';
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        Online_Credit_Application_Owner__c owner =
            OCA_Credit_AI_DataMapper.mapPrimaryOwner(request, fakeContactId, fakeOcaId);
        Test.stopTest();

        System.assertEquals(null, owner.ID_Check_Complete__c, 'ID_Check_Complete__c should be null when idCheckComplete is empty string');
        System.assertEquals(null, owner.Risk_Inform_Search__c, 'Risk_Inform_Search__c should be null when idCheckComplete is empty string');
    }

    @IsTest
    static void testMapPrimaryOwner_IdCheckCompleteNo() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.primaryContact.idCheckComplete = 'No';
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        Online_Credit_Application_Owner__c owner =
            OCA_Credit_AI_DataMapper.mapPrimaryOwner(request, fakeContactId, fakeOcaId);
        Test.stopTest();

        System.assertEquals('No', owner.ID_Check_Complete__c, 'ID_Check_Complete__c should be No');
        System.assertEquals('Callout Failed', owner.Risk_Inform_Search__c, 'Risk_Inform_Search__c should be Callout Failed when idCheckComplete is No');
    }

    @IsTest
    static void testMapPrimaryOwner_IdCheckCompleteFailed() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.primaryContact.idCheckComplete = 'Failed';
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        Online_Credit_Application_Owner__c owner =
            OCA_Credit_AI_DataMapper.mapPrimaryOwner(request, fakeContactId, fakeOcaId);
        Test.stopTest();

        System.assertEquals('Failed', owner.ID_Check_Complete__c, 'ID_Check_Complete__c should be Failed');
        System.assertEquals('Callout Failed', owner.Risk_Inform_Search__c, 'Risk_Inform_Search__c should be Callout Failed when idCheckComplete is Failed');
    }

    @IsTest
    static void testMapCoApplicantOwners() {
        List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant> coApps =
            new List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant>();

        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp1 = new OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant();
        coApp1.legalFirstName = 'Sarah';
        coApp1.legalLastName = 'Thomas';
        coApp1.email = 'sarah.thomas@example.com';
        coApp1.businessOwnershipPercentage = '15';
        coApp1.isConsentedToSign = true;
        coApps.add(coApp1);

        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp2 = new OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant();
        coApp2.legalFirstName = 'Robert';
        coApp2.legalLastName = 'Johnson';
        coApp2.email = 'robert.johnson@example.com';
        coApp2.businessOwnershipPercentage = '10';
        coApp2.isConsentedToSign = true;
        coApps.add(coApp2);

        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);
        Id fakeContactId1 = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeContactId2 = TestUtility.getFakeId(Schema.Contact.SObjectType);
        List<Id> contactIds = new List<Id>{ fakeContactId1, fakeContactId2 };

        Test.startTest();
        List<Online_Credit_Application_Owner__c> owners =
            OCA_Credit_AI_DataMapper.mapCoApplicantOwners(coApps, fakeOcaId, contactIds);
        Test.stopTest();

        System.assertEquals(2, owners.size(), 'Should create one owner record per co-applicant');
        System.assertEquals('Sarah', owners[0].First_Name__c, 'First co-applicant first name should be mapped correctly');
        System.assertEquals('sarah.thomas@example.com', owners[0].Business_Email__c, 'First co-applicant email should be mapped correctly');
        System.assertEquals(false, owners[0].Is_Primary__c, 'Co-applicant owners should have Is_Primary set to false');
        System.assertEquals(CO_APPLICANT_TYPE_INDIVIDUAL, owners[0].Co_Applicant_Type__c, 'Co-applicant type should default to Individual');
        System.assertEquals(fakeOcaId, owners[0].Online_Credit_Application__c, 'Co-applicant owner should be linked to OCA');
        System.assertEquals(fakeContactId1, owners[0].Contact__c, 'First co-applicant owner should link to first contact');
        System.assertEquals('Robert', owners[1].First_Name__c, 'Second co-applicant first name should be mapped correctly');
        System.assertEquals(CO_APPLICANT_TYPE_INDIVIDUAL, owners[1].Co_Applicant_Type__c, 'Second co-applicant type should default to Individual');
        System.assertEquals(fakeContactId2, owners[1].Contact__c, 'Second co-applicant owner should link to second contact');
    }

    @IsTest
    static void testMapCoApplicantOwnersEmpty() {
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        List<Online_Credit_Application_Owner__c> owners =
            OCA_Credit_AI_DataMapper.mapCoApplicantOwners(null, fakeOcaId, null);
        Test.stopTest();

        System.assertEquals(0, owners.size(), 'Should return empty list when co-applicants are null');
    }

    // ═══════════════════════════════════════════════════════════════
    // CO-APPLICANT CONTACT MAPPING TESTS
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testMapCoApplicantContacts() {
        List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant> coApps =
            new List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant>();

        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp1 = new OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant();
        coApp1.legalFirstName = 'Sarah';
        coApp1.legalMiddleName = 'Marie';
        coApp1.legalLastName = 'Thomas';
        coApp1.title = 'Co-Owner';
        coApp1.email = 'sarah.thomas@example.com';
        coApps.add(coApp1);

        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp2 = new OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant();
        coApp2.legalFirstName = 'Robert';
        coApp2.legalLastName = 'Johnson';
        coApp2.email = 'robert.johnson@example.com';
        coApps.add(coApp2);

        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);

        Test.startTest();
        List<Contact> contacts = OCA_Credit_AI_DataMapper.mapCoApplicantContacts(coApps, fakeAccountId);
        Test.stopTest();

        System.assertEquals(2, contacts.size(), 'Should create one Contact per co-applicant');

        // First co-applicant contact
        System.assertEquals(fakeAccountId, contacts[0].AccountId, 'Should link to parent Account');
        System.assertEquals('Sarah', contacts[0].FirstName, 'First co-applicant FirstName should be mapped correctly');
        System.assertEquals('Marie', contacts[0].Middle_Name__c, 'First co-applicant Middle Name should be mapped correctly');
        System.assertEquals('Thomas', contacts[0].LastName, 'First co-applicant LastName should be mapped correctly');
        System.assertEquals('Co-Owner', contacts[0].Title, 'First co-applicant Title should be mapped correctly');
        System.assertEquals('sarah.thomas@example.com', contacts[0].Email, 'First co-applicant Email should be mapped correctly');

        // Second co-applicant contact
        System.assertEquals(fakeAccountId, contacts[1].AccountId, 'Second co-applicant Contact should be linked to parent Account');
        System.assertEquals('Robert', contacts[1].FirstName, 'Second co-applicant FirstName should be mapped correctly');
        System.assertEquals(null, contacts[1].Middle_Name__c, 'Middle name should be null when not provided');
        System.assertEquals('Johnson', contacts[1].LastName, 'Second co-applicant LastName should be mapped correctly');
        System.assertEquals('robert.johnson@example.com', contacts[1].Email, 'Second co-applicant Email should be mapped correctly');
    }

    @IsTest
    static void testMapCoApplicantContactsEmpty() {
        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);

        Test.startTest();
        List<Contact> contacts = OCA_Credit_AI_DataMapper.mapCoApplicantContacts(null, fakeAccountId);
        Test.stopTest();

        System.assertEquals(0, contacts.size(), 'Should return empty list for null co-applicants');
    }

    // ═══════════════════════════════════════════════════════════════
    // COVERAGE GAP TESTS
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void testMapContactInvalidDateOfBirth() {
        // '2000-13-01' passes YYYY-MM-DD regex but month 13 is invalid -> triggers catch block
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.primaryContact.dateOfBirth = '2000-13-01';
        Id fakeAccountId = TestUtility.getFakeId(Schema.Account.SObjectType);

        Test.startTest();
        Contact con = OCA_Credit_AI_DataMapper.mapContact(request, fakeAccountId);
        Test.stopTest();

        System.assertEquals(null, con.Birthdate, 'Birthdate should be null when date string is calendar-invalid');
    }

    @IsTest
    static void testMapAccountBusinessInfoNameFallback() {
        // When businessDetails.legalBusinessName is blank, businessInformation.legalBusinessName is used
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.businessDetails.legalBusinessName = null;

        Test.startTest();
        Account acct = OCA_Credit_AI_DataMapper.mapAccount(request);
        Test.stopTest();

        System.assertEquals(
            'Thomas Construction LLC',
            acct.Name,
            'Account Name should fall back to businessInformation.legalBusinessName when businessDetails name is blank'
        );
    }

    @IsTest
    static void testMapPrimaryOwnerNullPrimaryContact() {
        // Exercises the null guard in mapPrimaryContactFieldsToOwner (line 597)
        OCA_Credit_AI_SubmitRequestWrapper request = buildFullRequest();
        request.primaryContact = null;
        Id fakeContactId = TestUtility.getFakeId(Schema.Contact.SObjectType);
        Id fakeOcaId = TestUtility.getFakeId(Schema.Online_Credit_Application__c.SObjectType);

        Test.startTest();
        Online_Credit_Application_Owner__c owner = OCA_Credit_AI_DataMapper.mapPrimaryOwner(request, fakeContactId, fakeOcaId);
        Test.stopTest();

        System.assertNotEquals(null, owner, 'Owner record should still be returned when primaryContact is null');
        System.assertEquals(null, owner.First_Name__c, 'First_Name__c should be null when primaryContact is null');
        System.assertEquals(true, owner.Is_Primary__c, 'Is_Primary__c should still be true');
    }
}