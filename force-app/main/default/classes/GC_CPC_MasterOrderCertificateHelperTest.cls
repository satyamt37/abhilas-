@isTest
public class GC_CPC_MasterOrderCertificateHelperTest {

    @isTest
    static void testVirtualAccountContactCreate() {
        // Create test data

        // Create a record type for Account if not already available
        Id catCreditAccountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();
        if (catCreditAccountRecordType == null) {
            System.assert(false, 'RecordType Prepaid_Credit_Account_Type not found. Please create it in the org.');
        }

        // Create test TA_Country__c records
        TA_Country__c country1 = new TA_Country__c(Name = 'USA', Country_Code__c = 'US', GC_Enable_Secure_Message_Center__c = true);
        TA_Country__c country2 = new TA_Country__c(Name = 'Canada', Country_Code__c = 'CA', GC_Enable_Secure_Message_Center__c = false);
        insert new List<TA_Country__c> {country1, country2};

        CPC_Prepaid_Program__c program = new CPC_Prepaid_Program__c(
            Name='Test Program 1',
            Source__c = 'US_CPC',
            Country__c = 'US'
        );
        insert program; 
        
        // Create test cpc_Order_Temp__c records
        cpc_Order_Temp__c order1 = new cpc_Order_Temp__c(
            Country__c = 'US',
            CurrencyIsoCode = 'USD',
            Company_Name__c = 'Company A',
            Reference__c = 'Ref123',
            Email__c = 'test1@example.com',
            Phone_Number__c = '1234567890',
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Cat_Credit_Program_ID__c = program.Id,
            AmountIssued__c = 100.00,
            Expiration_Date__c = Date.today().addDays(10)
        );
        
        cpc_Order_Temp__c order2 = new cpc_Order_Temp__c(
            Country__c = 'MX',
            CurrencyIsoCode = 'USD',
            Company_Name__c = 'Company B',
            Reference__c = 'Ref456',
            Email__c = 'test2@example.com',
            Phone_Number__c = '0987654321',
            First_Name__c = 'Jane',
            Last_Name__c = 'Smith',
            Cat_Credit_Program_ID__c = program.Id,
            AmountIssued__c = 200.00,
            Expiration_Date__c = Date.today().addDays(10)
        );

        insert new List<cpc_Order_Temp__c>{order1, order2};

        Test.startTest();

        List<Id> bridgerPassedRecords = new List<Id>{order1.Id, order2.Id};
        try {
            GC_CPC_MasterOrderCertificateHelperInt.virtualAccountContactCreate(bridgerPassedRecords);

            List<Account> accounts = [SELECT Id, Name, RecordTypeId FROM Account WHERE RecordTypeId = :catCreditAccountRecordType];
            System.assert(accounts.size() > 0, 'Accounts should be created.');

            List<Contact> contacts = [SELECT Id, Email, FirstName, LastName FROM Contact WHERE Email IN ('test1@example.com', 'test2@example.com')];
            System.assert(contacts.size() == 2, 'Two contacts should be created.');

            List<CPC_Prepaid_Credit__c> credits = [SELECT Id, Account__c, CPC_Email_Certificate_Status__c FROM CPC_Prepaid_Credit__c];
            System.assert(credits.size() == 2, 'Two CPC_Prepaid_Credit__c records should be created.');

        } catch (Exception e) {
            System.assert(false, 'Method failed with exception: ' + e.getMessage());
        }

        Test.stopTest();
    }
    
    @isTest
    static void testGetMatchingAccount() {
        Account testAccount1 = new Account(Name = 'Test Company A');
        Account testAccount2 = new Account(Name = 'Test Company B');
        insert new List<Account>{testAccount1, testAccount2};

        Map<String, Account> idToAccountMap = new Map<String, Account>{
            testAccount1.Id => testAccount1,
            testAccount2.Id => testAccount2
        };

        Map<String, String> conEmailAccSourceToAccIdMap = new Map<String, String>{
            'key1' => testAccount1.Id,
            'key2' => testAccount2.Id
        };
        /*
        Test.startTest();
        Account resultAccount = GC_CPC_MasterOrderCertificateHelperInt.getMatchingAccount(
            idToAccountMap, conEmailAccSourceToAccIdMap, 'key1', 'Test Company A', 0.9
        );
        Test.stopTest();

        System.assertNotEquals(null, resultAccount, 'A matching account should be found.');
        System.assertEquals(testAccount1.Id, resultAccount.Id, 'The returned account should match the expected account.');

        Account noKeyResult = GC_CPC_MasterOrderCertificateHelperInt.getMatchingAccount(
            idToAccountMap, conEmailAccSourceToAccIdMap, 'key3', 'Test Company A', 0.9
        );
        System.assertEquals(null, noKeyResult, 'No account should be returned for an invalid key.');

        Account noFuzzyMatchResult = GC_CPC_MasterOrderCertificateHelperInt.getMatchingAccount(
            idToAccountMap, conEmailAccSourceToAccIdMap, 'key1', 'Non-Matching Name', 0.9
        );
        System.assertEquals(null, noFuzzyMatchResult, 'No account should be returned if the fuzzy match fails.');
        */
    }

    @isTest
    static void testFuzzyMatch() {
        Boolean isMatch = GC_CPC_MasterOrderCertificateHelperInt.fuzzyMatch('Test Company A', 'Test Company A', 0.9);
        System.assert(isMatch, 'The names should match with a high similarity score.');

        Boolean isNotMatch = GC_CPC_MasterOrderCertificateHelperInt.fuzzyMatch('Test Company A', 'Different Name', 0.9);
        System.assert(!isNotMatch, 'The names should not match if they are too different.');
    }
}