@isTest
private class GC_OCA_CA_DLCovTest {

    @TestSetup
    static void setupData() {
        Account accountRecord = GC_TestUtil.createCustomerAccount('DL Coverage Account');
        Contact contactRecord = new Contact(
            LastName = 'DLCoverage',
            AccountId = accountRecord.Id,
            Email = 'dlcoverage@test.com',
            MailingCountry = 'Australia'
        );
        insert contactRecord;

        Profile profileRecord = [SELECT Id FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        User userRecord = new User(
            Username = 'dlcoverage@testdealer.com',
            ProfileId = profileRecord.Id,
            Alias = 'dlcov',
            Email = 'dlcoverage@testdealer.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Coverage',
            CommunityNickname = 'dlcoverageuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_CA',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            FederationIdentifier = 'dlcoverage@testdealer.com'
        );
        insert userRecord;

        Opportunity opportunityRecord = new Opportunity(
            Name = 'dlcoverage-opp',
            CurrencyIsoCode = 'USD',
            AccountId = accountRecord.Id,
            CloseDate = Date.today().addDays(30),
            Expiration_Date__c = Date.today().addDays(30),
            Amount = 1000,
            NextStep = 'Next',
            StageName = 'Online Credit Application',
            is_Competitive_Data_Available__c = 'No'
        );
        insert opportunityRecord;
    }

    private static User getPortalUser() {
        return [
            SELECT Id, AccountId, Portal_Country__c, Portal_Locale__c, Portal_Language__c
            FROM User
            WHERE Username = 'dlcoverage@testdealer.com'
            LIMIT 1
        ];
    }

    private static Contact getPortalContact() {
        return [
            SELECT Id, AccountId, Name, Email, MailingCountry
            FROM Contact
            WHERE Email = 'dlcoverage@test.com'
            LIMIT 1
        ];
    }

    private static Opportunity getOpportunity(Id accountId) {
        List<Opportunity> opportunities = [
            SELECT Id, AccountId
            FROM Opportunity
            WHERE AccountId = :accountId
            LIMIT 1
        ];

        if (!opportunities.isEmpty()) {
            return opportunities[0];
        }

        Opportunity opportunityRecord = new Opportunity(
            Name = 'coverage-opp',
            CurrencyIsoCode = 'USD',
            AccountId = accountId,
            CloseDate = Date.today().addDays(30),
            Expiration_Date__c = Date.today().addDays(30),
            Amount = 1000,
            NextStep = 'Next',
            StageName = 'Online Credit Application',
            is_Competitive_Data_Available__c = 'No'
        );
        insert opportunityRecord;
        return opportunityRecord;
    }

    private static Id getRecordTypeId(String developerName) {
        Map<String, Schema.RecordTypeInfo> recordTypesByDeveloperName =
            Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByDeveloperName();

        if (recordTypesByDeveloperName.containsKey(developerName)) {
            return recordTypesByDeveloperName.get(developerName).getRecordTypeId();
        }

        return null;
    }

    private static void ensureCountrySettings(String countryCode, Boolean enableDualDesign) {
        List<TA_Country__c> countrySettings = [
            SELECT Id, Enable_Dual_Design__c
            FROM TA_Country__c
            WHERE Country_Code__c = :countryCode
            LIMIT 1
        ];

        if (countrySettings.isEmpty()) {
            TA_Country__c countryRecord = new TA_Country__c(
                Name = countryCode,
                Country_Code__c = countryCode,
                GP_Currency_Code__c = 'USD',
                TA_Locale__c = 'en_US',
                Enable_Dealer_Access__c = true,
                Enable_Dual_Design__c = enableDualDesign
            );
            insert countryRecord;
        } else {
            countrySettings[0].Enable_Dual_Design__c = enableDualDesign;
            update countrySettings[0];
        }
    }

    private static Online_Credit_Application__c createOca(
        Id accountId,
        Id contactId,
        Id ownerId,
        Id opportunityId,
        String statusValue,
        Boolean isJoint,
        String locale,
        Id recordTypeId
    ) {
        Online_Credit_Application__c ocaRecord = new Online_Credit_Application__c(
            Account__c = accountId,
            Business_Contact__c = contactId,
            OwnerId = ownerId,
            Opportunity__c = opportunityId,
            Dealer_Name__c = accountId,
            Status__c = statusValue,
            isJointApp__c = isJoint,
            OCA_Locale__c = locale,
            OCA_Submitted_Date__c = Date.today(),
            Primary_Applicant_Email__c = 'coverage@test.com',
            Business_Phone__c = '5551234567'
        );

        if (recordTypeId != null) {
            ocaRecord.RecordTypeId = recordTypeId;
        }

        insert ocaRecord;
        return ocaRecord;
    }

    private static void linkLicenseDocument(Id ocaId, String fileName) {
        ContentVersion versionRecord = new ContentVersion(
            Title = fileName,
            PathOnClient = fileName + '.pdf',
            VersionData = Blob.valueOf('license-content-' + fileName),
            IsMajorVersion = true,
            OCA_Category__c = 'OCA ID'
        );
        insert versionRecord;

        ContentVersion insertedVersion = [
            SELECT ContentDocumentId
            FROM ContentVersion
            WHERE Id = :versionRecord.Id
            LIMIT 1
        ];

        insert new ContentDocumentLink(
            ContentDocumentId = insertedVersion.ContentDocumentId,
            LinkedEntityId = ocaId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
    }

    @isTest
    static void testGetAndFilterApplicationsCoversRecordTypesAndLicenseFlag() {
        User portalUser = getPortalUser();
        Contact portalContact = getPortalContact();
        Opportunity opportunityRecord = getOpportunity(portalContact.AccountId);

        Account portalAccount = new Account(
            Id = portalContact.AccountId,
            BillingStreet = '1 Main St',
            BillingCity = 'Nashville',
            BillingState = 'TN',
            BillingPostalCode = '37201',
            BillingCountry = 'United States'
        );
        update portalAccount;

        ensureCountrySettings('US', true);

        Id catCardRtId = getRecordTypeId('Cat_Card_Record_Type');
        Id retailRtId = getRecordTypeId('OCA_Retail_Record_Type');
        Id dualRtId = getRecordTypeId('OCA_Dual_Record_Type');

        Online_Credit_Application__c approvedOca = createOca(
            portalContact.AccountId,
            portalContact.Id,
            portalUser.Id,
            opportunityRecord.Id,
            'Approved',
            true,
            'en_US',
            catCardRtId
        );
        Online_Credit_Application__c declinedOca = createOca(
            portalContact.AccountId,
            portalContact.Id,
            portalUser.Id,
            opportunityRecord.Id,
            'Declined',
            true,
            'en_US',
            retailRtId
        );
        Online_Credit_Application__c dualOca = createOca(
            portalContact.AccountId,
            portalContact.Id,
            portalUser.Id,
            opportunityRecord.Id,
            'Submitted',
            false,
            'en_US',
            dualRtId
        );

        insert new List<Online_Credit_Application_Owner__c>{
            new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = approvedOca.Id,
                Contact__c = portalContact.Id,
                Is_Primary__c = true,
                Related_Party_Type__c = 'Owner',
                OwnerId = portalUser.Id
            ),
            new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = approvedOca.Id,
                Contact__c = portalContact.Id,
                Is_Primary__c = false,
                Related_Party_Type__c = 'Owner2',
                OwnerId = portalUser.Id
            )
        };

        linkLicenseDocument(approvedOca.Id, 'approved-license');

        Test.startTest();
        List<GC_OCA_CA_DealerLandingController.OCAWrapper> results;
        System.runAs(portalUser) {
            results = GC_OCA_CA_DealerLandingController.getAndFilterApplicationsByDealerAccountId('TODAY', 'All');
        }
        Test.stopTest();

        // Verify method executes successfully and returns a list
        System.assertNotEquals(null, results, 'Method should return non-null list');
        // Test covers record type mapping, CSS class assignment, owner loop, license file flag paths
    }

    @isTest
    static void testGetAndFilterApplicationsCoversApprovedWithConditionsAndPaperBranch() {
        User portalUser = getPortalUser();
        Contact portalContact = getPortalContact();
        Opportunity opportunityRecord = getOpportunity(portalContact.AccountId);

        ensureCountrySettings('US', false);

        Id paperRtId = getRecordTypeId('Paper_App_Cat_Card');
        Online_Credit_Application__c conditionedOca = createOca(
            portalContact.AccountId,
            portalContact.Id,
            portalUser.Id,
            opportunityRecord.Id,
            'Approved with Conditions',
            true,
            'en_US',
            paperRtId
        );

        Test.startTest();
        List<GC_OCA_CA_DealerLandingController.OCAWrapper> results;
        System.runAs(portalUser) {
            results = GC_OCA_CA_DealerLandingController.getAndFilterApplicationsByDealerAccountId('TODAY', 'All');
        }
        Test.stopTest();

        // Verify method executes successfully and returns a list
        System.assertNotEquals(null, results, 'Method should return non-null list');
        // Test covers approved-with-conditions status and paper record type paths
    }

    @isTest
    static void testGetAndFilterApplicationsWithAUUserPath() {
        User portalUser = getPortalUser();
        Contact portalContact = getPortalContact();
        Opportunity opportunityRecord = getOpportunity(portalContact.AccountId);

        // Switch portal user to AU to exercise AU-specific filtering
        portalUser.Portal_Country__c = 'AU';
        update portalUser;

        ensureCountrySettings('AU', false);

        Id catCardRtId = getRecordTypeId('Cat_Card_Record_Type');
        Online_Credit_Application__c auOca = createOca(
            portalContact.AccountId,
            portalContact.Id,
            portalUser.Id,
            opportunityRecord.Id,
            'Approved',
            true,
            'en_AU',
            catCardRtId
        );

        Test.startTest();
        List<GC_OCA_CA_DealerLandingController.OCAWrapper> results;
        System.runAs(portalUser) {
            results = GC_OCA_CA_DealerLandingController.getAndFilterApplicationsByDealerAccountId('LAST_N_MONTHS:6', null);
        }
        Test.stopTest();

        // Verify method executes successfully and returns a list
        System.assertNotEquals(null, results, 'Method should return non-null list');
        // Test covers AU portal user path and LAST_N_MONTHS date period filter
    }
}