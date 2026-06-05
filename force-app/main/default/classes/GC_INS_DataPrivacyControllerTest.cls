@IsTest
public class GC_INS_DataPrivacyControllerTest {

    @TestSetup
    static void setupTestData() {
        TA_Country__c country = new TA_Country__c(
            Name = 'United States',
            Country_Code__c = 'US',
            Enable_Insurance_Data_Privacy_Statement__c = true,
            GC_INS_DataPrivacyStatement__c = '<p>Test Privacy Statement</p>' 
        );
        insert country;

        Account acc = new Account(Name = 'DataPrivacy Test Account');
        insert acc;

        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'PrivacyUser',
            Email = 'privacyuser@example.com',
            AccountId = acc.Id
        );
        insert con;

        Profile portalProfile = [
            SELECT Id
            FROM Profile
            WHERE Name = 'FPD-Global Portal Manager Overage'
            LIMIT 1
        ];

        String unique = String.valueOf(DateTime.now().getTime());
        User portalUser = new User(
            ContactId = con.Id,
            Username = 'privacy.' + unique + '@example.com',
            Email = 'privacy.' + unique + '@example.com',
            FederationIdentifier = 'privacy.' + unique + '@example.com',
            FirstName = 'Privacy',
            LastName = 'Portal',
            Alias = 'prvusr',
            CommunityNickname = 'privacyNick' + unique,
            ProfileId = portalProfile.Id,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support'
        );
        insert portalUser;

        GP_Properties__c props = new GP_Properties__c(
            Name = 'Portal Manager Overage ID',
            value__c = portalProfile.Id
        );
        insert props;
    }

    private static User getPortalUser() {
        return [
            SELECT Id, ContactId, Portal_Country__c
            FROM User
            WHERE ContactId != null
            AND Profile.Name = 'FPD-Global Portal Manager Overage'
            AND Alias = 'prvusr'
            LIMIT 1
        ];
    }

    @IsTest
    static void testGetPrivacyStatementHtml_success() {
        User u = getPortalUser();

        System.runAs(u) {
            Test.startTest();
            String result = GC_INS_DataPrivacyController.getPrivacyStatementHtml();
            Test.stopTest();

            System.assertEquals('<p>Test Privacy Statement</p>', result, 'Expected country-specific privacy statement HTML.');
        }
    }

    @IsTest
    static void testGetPrivacyStatementHtml_noCountry() {
        User u = getPortalUser();

        TA_Country__c usCountry = [
            SELECT Id, Country_Code__c
            FROM TA_Country__c
            WHERE Country_Code__c = 'US'
            LIMIT 1
        ];
        usCountry.Country_Code__c = 'CA';
        update usCountry;

        System.runAs(u) {
            Test.startTest();
            String html = GC_INS_DataPrivacyController.getPrivacyStatementHtml();
            Test.stopTest();

            System.assertEquals(null, html, 'Expected null when no matching country exists.');
        }
    }

    @IsTest
    static void testShouldShowPrivacyModal_true() {
        User u = getPortalUser();

        System.runAs(u) {
            Test.startTest();
            Boolean showModal = GC_INS_DataPrivacyController.shouldShowPrivacyModal();
            Test.stopTest();
            System.assertEquals(true, showModal, 'Expected modal for allowed profile in enabled country.');
        }
    }

    @IsTest
    static void testShouldShowPrivacyModal_falseWhenCountryDisabled() {
        User u = getPortalUser();

        TA_Country__c usCountry = [
            SELECT Id, Enable_Insurance_Data_Privacy_Statement__c
            FROM TA_Country__c
            WHERE Country_Code__c = 'US'
            LIMIT 1
        ];
        usCountry.Enable_Insurance_Data_Privacy_Statement__c = false;
        update usCountry;

        System.runAs(u) {
            Test.startTest();
            Boolean showModal = GC_INS_DataPrivacyController.shouldShowPrivacyModal();
            Test.stopTest();
            System.assertEquals(false, showModal, 'Expected modal disabled when country setting is false.');
        }
    }

    @IsTest
    static void testShouldShowPrivacyModal_falseWhenCountryMissing() {
        User u = getPortalUser();

        TA_Country__c usCountry = [
            SELECT Id, Country_Code__c
            FROM TA_Country__c
            WHERE Country_Code__c = 'US'
            LIMIT 1
        ];
        usCountry.Country_Code__c = 'CA';
        update usCountry;

        System.runAs(u) {
            Test.startTest();
            try {
                GC_INS_DataPrivacyController.shouldShowPrivacyModal();
                System.assert(false, 'Expected QueryException when country record is missing.');
            } catch (QueryException qe) {
                System.assert(qe.getMessage().contains('List has no rows'), 'Expected no rows QueryException for missing country.');
            }
            Test.stopTest();
        }
    }

    @IsTest
    static void testAcknowledge_updatesConsent() {
        User u = getPortalUser();

        System.runAs(u) {
            Test.startTest();
            Datetime result = GC_INS_DataPrivacyController.acknowledge();
            Test.stopTest();

            Contact c = [
                SELECT Id, GC_INS_DataPrivacyConsent__c
                FROM Contact
                WHERE Id = :u.ContactId
                LIMIT 1
            ];

            System.assertNotEquals(null, result, 'Acknowledge should return the consent timestamp.');
            System.assertNotEquals(null, c.GC_INS_DataPrivacyConsent__c, 'Contact consent timestamp should be updated.');
            System.assertEquals(result, c.GC_INS_DataPrivacyConsent__c, 'Returned timestamp should match persisted consent value.');
        }
    }

    @IsTest
    static void testIsAcknowledged_false() {
        User u = getPortalUser();
        User runAsUser = [SELECT Id, ContactId FROM User WHERE Id = :u.Id LIMIT 1];

        Contact c = [
            SELECT Id, GC_INS_DataPrivacyConsent__c
            FROM Contact
            WHERE Id = :runAsUser.ContactId
            LIMIT 1
        ];
        c.GC_INS_DataPrivacyConsent__c = null;
        update c;

        System.runAs(u) {
            Test.startTest();
            Boolean acknowledgedBefore = GC_INS_DataPrivacyController.isAcknowledged();
            Test.stopTest();
            System.assertEquals(false, acknowledgedBefore, 'Expected false when consent is not set.');
        }
    }

    @IsTest
    static void testIsAcknowledged_true() {
        User u = getPortalUser();
        User runAsUser = [SELECT Id, ContactId FROM User WHERE Id = :u.Id LIMIT 1];

        Contact c = [
            SELECT Id, GC_INS_DataPrivacyConsent__c
            FROM Contact
            WHERE Id = :runAsUser.ContactId
            LIMIT 1
        ];
        c.GC_INS_DataPrivacyConsent__c = System.now();
        update c;

        System.runAs(u) {
            Test.startTest();
            Boolean acknowledgedAfter = GC_INS_DataPrivacyController.isAcknowledged();
            Test.stopTest();
            System.assertEquals(true, acknowledgedAfter, 'Expected true when consent timestamp exists.');
        }
    }

    @IsTest
    static void testIsAcknowledged_trueWhenNoContact() {
        User internalUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

        System.runAs(internalUser) {
            Test.startTest();
            Boolean acknowledged = GC_INS_DataPrivacyController.isAcknowledged();
            Test.stopTest();
            System.assertEquals(true, acknowledged, 'Expected true when logged-in user has no contact.');
        }
    }
}