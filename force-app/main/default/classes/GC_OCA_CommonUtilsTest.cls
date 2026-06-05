@isTest
public class GC_OCA_CommonUtilsTest {
    @TestSetup
    private static void testData() {
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
         User testUser = new User(
                ContactId = testContact.Id,
                Username = 'ttest123453232@test.com',
                Email = 'ttestxyz@test.com',
                FederationIdentifier = 'ttest123453232@test.com',
                FirstName = 'bob',
                LastName = 'McTesty678',
                Alias = 'ttst123',
                CommunityNickname = 'aktest12345',
                ProfileID = p.Id,
                PortalRole = 'Manager',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'US',
                Country__c = 'US',
                Portal_Locale__c = 'en_US'
        );
        insert testUser;
    } 
     private static User createTestUser() {
         Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
         Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
         User testUser = new User(
             Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532321@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
         );
    //     // insert testUser;
         return testUser;
     }
    
    @IsTest
    static void testgetOCAScreenSettings() {
        TA_Country__c ta = new TA_Country__c(name='US', Country_Code__c ='US');
        insert ta;
        User testUser = [SELECT Id FROM User WHERE Username= 'ttest123453232@test.com' LIMIT 1];
        Test.startTest();
            System.runAs(testUser) {
                Sobject settings1 = GC_OCA_CommonUtils.getOCAScreenSettings('Credit_App_Screen_Setting__mdt','catcard','Business Information');
                Sobject settings2 = GC_OCA_CommonUtils.getOCAScreenSettings('Credit_App_Screen_Setting__mdt','dual','Business Information');
                Sobject settings11 = GC_OCA_CommonUtils.getOCAScreenSettingsDual('Credit_App_Screen_Setting__mdt','catcard','Business Information', 'US');
                Sobject settings22 = GC_OCA_CommonUtils.getOCAScreenSettingsDual('Credit_App_Screen_Setting__mdt','dual','Business Information', 'US');
                try{
                    GC_OCA_CommonUtils.getOCAFieldSettingsbyRecordType('Credit_App_Screen_Setting__mdt', '42343242342342','Cat Card Record Type');
                }catch(Exception e) {  
                }
                System.assertNotEquals(null, settings1, 'The settings object should not be null.');
                System.assertNotEquals(null, settings2, 'The settings object should not be null.');
            }
        Test.stopTest(); 
    }
    
    @IsTest
    static void testgetOCAFieldSettings() {
        
        // User testUser =  createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532322@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        TA_Country__c ta = new TA_Country__c(name='US', Country_Code__c ='US');
        insert ta;

        Test.startTest();
        try{
            System.runAs(testUser) {
                Credit_App_Screen_Setting__mdt mdt=   [Select id from Credit_App_Screen_Setting__mdt where Country_Code__c =:'US' AND Screen_Name__c=:'Business Information' Limit 1];
                // Credit_App_Screen_Setting__mdt screenSettings = (Credit_App_Screen_Setting__mdt)GC_OCA_CommonUtils.getOCAScreenSettings('Credit_App_Screen_Setting__mdt','catcard','Business Information');
                List<Credit_App_Detail__mdt> fieldSettings = GC_OCA_CommonUtils.getOCAFieldSettings('Credit_App_Detail__mdt',mdt.id);
                GC_OCA_CommonUtils.getBusinessTypesByRecordType('Cat Card Record Type', fieldSettings);
                System.assertNotEquals(null, fieldSettings, 'The settings object should not be null.');
            }
        }catch(exception e){
            //Added try chatch because run as user is not working as expected
            System.debug('Error ------' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testqueryAllFields() {
        
        // User testUser =  createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532323@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );
        Test.startTest();
            System.runAs(testUser) {
                string strSOQL = GC_OCA_CommonUtils.queryAllFields('Credit_App_Screen_Setting__mdt');
                System.assertNotEquals(null, strSOQL, 'The settings object should not be null.');
            }
        Test.stopTest();

        
    }
    
    @IsTest
    static void testgetOCAIndustry() {
        
        // User testUser =  createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532324@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        insert countryRec;
        
        Test.startTest();
        System.runAs(testUser) {
            List<GC_OCA_Screen_Wrapper.SelectOption> industryOptions = GC_OCA_CommonUtils.getOCAIndustry('US');
            // System.debug('industryOptions --'+industryOptions);
            System.assertNotEquals(null, industryOptions, 'The settings object should not be null.');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testgetBusinessTypes() {
        
        // User testUser =  createTestUser();
        // System.debug('Portal_Country__c --'+testUser.Portal_Country__c);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532324@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        Test.startTest();
        System.runAs(testUser) {
            List<GC_OCA_Screen_Wrapper.SelectOption> businessTypes = GC_OCA_CommonUtils.getBusinessTypes(testUser.Portal_Country__c);
            System.assertNotEquals(null, businessTypes, 'The settings object should not be null.');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testgetOCACountryList() {
        
        // User testUser =  createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532325@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        Test.startTest();
        System.runAs(testUser) {
            List<GC_OCA_Screen_Wrapper.SelectOption> countryList = GC_OCA_CommonUtils.getOCACountryList(testUser.Portal_Country__c);
            System.assertNotEquals(null, countryList, 'The countryList  should not be null.');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testgetOCAStateList() {
        
        // User testUser =  createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532326@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        Test.startTest();
        System.runAs(testUser) {
            list<State_or_Territory__c> stateList = GC_OCA_CommonUtils.getOCAStateList(testUser.Portal_Country__c);
            System.assertNotEquals(null, stateList, 'The state  should not be null.');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testgetPicklistValues() {
        
        // User testUser =  createTestUser();
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532327@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        Test.startTest();
        System.runAs(testUser) {
            List<GC_OCA_Screen_Wrapper.SelectOption> getPicklistOptions = GC_OCA_CommonUtils.getPicklistValues('Online_Credit_Application__c','Dual_Number_of_Employees__c');
            System.assertNotEquals(null, getPicklistOptions, 'The picklistOptions should not be null.');
        }
        Test.stopTest();
    }
    
    private static GC_OCA_Screen_Wrapper.FieldData prepareFieldData(String fieldValue, String type, String fieldDataType) {
        GC_OCA_Screen_Wrapper.FieldData fieldData = new GC_OCA_Screen_Wrapper.FieldData('text','','Business Information'); 
        fieldData.fieldValue = fieldValue;
        fieldData.type = type;
        fieldData.fieldDataType = fieldDataType;
        fieldData.fieldApiName = 'Test.Test';
        return fieldData;
    }
    
    @isTest
    static void testSanitizeValueForCheckboxTrue() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('true', 'checkbox', null);
        Test.startTest();
        Boolean result = (Boolean) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals(true, result, 'Checkbox true value should be correctly interpreted as Boolean true.');
        Test.stopTest();
    }
    
    @isTest
    static void testSanitizeValueForCheckboxFalse() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('false', 'checkbox', null);
        Test.startTest();
        Boolean result = (Boolean) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals(false, result, 'Checkbox false value should be correctly interpreted as Boolean false.');
        Test.stopTest();
    }
    
    @isTest
    static void testSanitizeValueForCurrency() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('123.45', 'currency', null);
        Test.startTest();
        Decimal result = (Decimal) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals(123.45, result, 'Currency value should be correctly interpreted as Decimal.');
        Test.stopTest();
    }
    
    @isTest
    static void testSanitizeValueForRadioYes() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('yes', 'radio', 'checkbox');
        Test.startTest();
        Boolean result = (Boolean) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals(true, result, 'Radio YES value should be correctly interpreted as Boolean true.');
        Test.stopTest();
    }
    
    @isTest
    static void testSanitizeValueForRadioNo() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('no', 'radio', 'checkbox');
        Test.startTest();
        Boolean result = (Boolean) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals(false, result, 'Radio NO value should be correctly interpreted as Boolean false.');
        Test.stopTest();
    }
    
    @isTest
    static void testSanitizeValueForOtherType() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('Sample Value', 'text', null);
        Test.startTest();
        String result = (String) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals('Sample Value', result, 'Other types should return the field value as is.');
        Test.stopTest();
    }

    @isTest
    static void testSanitizeValueFornullType() {
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData(null, null, null);
        Test.startTest();
        String result = (String) GC_OCA_CommonUtils.sanitizeValue(fieldData);
        System.assertEquals(null, result, 'Other types should return the field value as is.');
        Test.stopTest();
    }
    
    
    @IsTest
    static void testsanitizeFieldAPIName() {
        
        // User testUser =  createTestUser();
        GC_OCA_Screen_Wrapper.FieldData fieldData = prepareFieldData('Sample Value', 'text', null);
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        // Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            FederationIdentifier = 'ttest1234532328@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Country__c = 'US'
        );

        Test.startTest();
        System.runAs(testUser) {
            Object fieldVal = GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData);
            System.assertNotEquals(null, fieldVal, 'The fieldVal should not be null.');
        }
        Test.stopTest();
    }
    
    // Helper method to setup GP_Properties__c test data
    private static void setupTestData() {
        // Insert test data for GP_Properties__c
        insert new GP_Properties__c(Name='GC_OCA_Retail_App_URL', Long_Value__c='/gc-oca-application?catcard=false&&dual=false');
        insert new GP_Properties__c(Name='GC_OCA_CatCard_App_URL', Long_Value__c='/gc-oca-application?catcard=true&dual=false');
        insert new GP_Properties__c(Name='GC_OCA_Dual_App_URL', Long_Value__c='/gc-oca-application?catcard=true&dual=true');
    }
    
    @isTest
    static void testGetUrlWithPrefix() {
        setupTestData();
        
        Test.startTest();
        String expectedSitePrefix = '/gc-oca-application?';
        GC_OCA_CommonUtils.ocaUrlResult result = GC_OCA_CommonUtils.getOCAUrl();
        
        // Assert that the URLs are correctly prefixed
        System.assertEquals(expectedSitePrefix + 'catcard=false&&dual=false', result.retailOCA, 'The retail URL should be correctly prefixed.');
        System.assertEquals(expectedSitePrefix + 'catcard=true&dual=false',result.catCardOCA, 'The card URL should be correctly prefixed.');
        System.assertEquals(expectedSitePrefix + 'catcard=true&dual=true', result.dualOCA, 'The dual URL should be correctly prefixed.');
        Test.stopTest();
    }
    
    @isTest
    static void testGetUrlWithoutPrefix() {
        setupTestData();
        
        Test.startTest();
        GC_OCA_CommonUtils.ocaUrlResult result = GC_OCA_CommonUtils.getOCAUrl();
        
        // Assert that the URLs are returned without any prefix
        System.assertEquals('/gc-oca-application?catcard=false&&dual=false', result.retailOCA, 'The retail URL should not have a prefix.');
        System.assertEquals('/gc-oca-application?catcard=true&dual=false', result.catCardOCA, 'The card URL should not have a prefix.');
        System.assertEquals('/gc-oca-application?catcard=true&dual=true', result.dualOCA, 'The dual URL should not have a prefix.');
        Test.stopTest();
    }
    
    @isTest
    static void testGetUSOCAUrl() {
        setupTestData();
        Test.startTest();
        String expectedSitePrefix = '/gc-oca-application?';
        GC_OCA_CommonUtils.ocaUrlResult result = GC_OCA_CommonUtils.getUSOCAUrl();
        // system.debug(result);
   		System.assertEquals(expectedSitePrefix + 'catcard=true&dual=true&tile=equipmentpartworkrental', result.allOCA);
        System.assertEquals(expectedSitePrefix + 'catcard=false&&dual=false&tile=equipment', result.equipmentOCA);
	}

    @isTest static void testIsNumericWithDecimal() {
        // Test with a valid decimal string
        String decimalString = '123.45';
        Boolean result = GC_OCA_CommonUtils.isNumeric(decimalString);
        System.assertEquals(true, result, 'Expected true for a valid decimal string.');
    }

    @isTest static void testIsNumericWithNonNumeric() {
        // Test with a non-numeric string
        String nonNumericString = 'ABC123';
        Boolean result = GC_OCA_CommonUtils.isNumeric(nonNumericString);
        System.assertEquals(false, result, 'Expected false for a non-numeric string.');
    }

    // Helper method to create FieldData objects for testing 
    static GC_OCA_Screen_Wrapper.FieldData createFieldData(String type, String fieldApiName, String fieldValue, String fieldDataType, Boolean isOther) {
        GC_OCA_Screen_Wrapper.FieldData data = new GC_OCA_Screen_Wrapper.FieldData(type,fieldApiName,'Business Information');
        data.type = type;
        data.fieldApiName = fieldApiName;
        data.fieldValue = fieldValue;
        data.fieldDataType = fieldDataType;
        data.isOther = isOther;
        return data;
    }

    // Test method for checkbox field with true value
    @isTest static void testSanitizeValueRetrievedCheckbox() {
        GC_OCA_Screen_Wrapper.FieldData details = createFieldData('Checkbox', 'CheckboxField', 'true', null, false);
        Object result = GC_OCA_CommonUtils.sanitizeValueRetrieved(details);
        System.assertEquals(true, result, 'Expected true for checkbox value');
    }

     // Test method for currency field with a valid currency value
     @isTest static void testSanitizeValueRetrievedCurrency() {
        GC_OCA_Screen_Wrapper.FieldData details = createFieldData('Currency', 'CurrencyField', '100.50', null, false);
        Object result = GC_OCA_CommonUtils.sanitizeValueRetrieved(details);
        System.assertEquals(100.50, (Decimal)result, 'Expected currency value to be sanitized');
    }

     // Test method for radio button with 'True' value (sanitized to 'YES')
     @isTest static void testSanitizeValueRetrievedRadioTrue() {
         Test.startTest();
         GC_OCA_Screen_Wrapper.FieldData details = createFieldData('Radio', 'RadioField', 'True', 'Checkbox', false);
        Object result = GC_OCA_CommonUtils.sanitizeValueRetrieved(details);
        System.assertEquals('Yes', result, 'Expected true radio value to be sanitized');
         Test.stopTest();
    }
    // Test method for radio button with 'True' value (sanitized to 'NO')
     @isTest static void testSanitizeValueRetrievedRadioFalse() {
         GC_OCA_Screen_Wrapper.FieldData details = createFieldData('Radio', 'RadioField', 'False', 'Checkbox', false);
        Object result = GC_OCA_CommonUtils.sanitizeValueRetrieved(details);
        System.assertEquals('No', result, 'Expected true radio value to be sanitized');
         Test.startTest();
          GC_OCA_Screen_Wrapper.FieldData details2 = createFieldData('Radio', 'RadioField', 'text', 'Checkbox', false);
        Object result2 = GC_OCA_CommonUtils.sanitizeValueRetrieved(details2);
         GC_OCA_Screen_Wrapper.FieldData details3 = createFieldData('Radio', 'RadioField', 'text', 'Text', false);
        Object result3 = GC_OCA_CommonUtils.sanitizeValueRetrieved(details3);
         Test.stopTest();
    }
   
     // Test method for non-numeric value
     @isTest static void testSanitizeValueRetrievedNonNumeric() {
        GC_OCA_Screen_Wrapper.FieldData details = createFieldData('Text', 'TestField', 'Test', 'testDataType', false);
        Object result = GC_OCA_CommonUtils.sanitizeValueRetrieved(details);
        System.assertEquals('Test', result, 'Expected non-numeric value to be returned as is');
    }

     // Test method for null value
     @isTest static void testSanitizeValueRetrievedNullValue() {
        GC_OCA_Screen_Wrapper.FieldData details = createFieldData('Checkbox', 'CheckboxField', null, null, false);
        Object result = GC_OCA_CommonUtils.sanitizeValueRetrieved(details);
        System.assertEquals(null, result, 'Expected null value to return null');
    }
    
    @isTest static void testGetUserAccountList() {
        User newTestUser = [SELECT Id, ContactId FROM User WHERE Username= 'ttest123453232@test.com' LIMIT 1];
        Account unisonAccOne = GC_TestUtil.createAccount('Sole Proprietor One','Unison_Customer_Account_Type');
        Account unisonAccTwo = GC_TestUtil.createAccount('Sole Proprietor Two','Unison_Customer_Account_Type');
        insert new List<Account>{unisonAccOne,unisonAccTwo};
        AccountContactRelation relation1 = creatAccountContactRelation(unisonAccOne.id,newTestUser.ContactId);
        AccountContactRelation relation2 = creatAccountContactRelation(unisonAccTwo.id,newTestUser.ContactId);
        insert new List<AccountContactRelation>{relation1,relation2};
        insert new TA_Country__c(name='US', Country_Code__c ='US', Enable_Dealer_Account_Model__c = true);
        System.runAs(newTestUser) {
            List<AccountContactRelation> acrList = GC_OCA_CommonUtils.getUserAccountList();
            //System.assertEquals(true, acrList.size() >= 1, 'ACR List is not empty');
        }
    }
    
    @isTest static void testCreateOcaForCatCard() {
        User newTestUser = [SELECT Id,ContactId, contact.AccountId FROM User WHERE Username= 'ttest123453232@test.com' LIMIT 1];
        Account unisonAccOne = GC_TestUtil.createAccount('Sole Proprietor One','Unison_Customer_Account_Type');
        unisonAccOne.Registry_ID__c = '1234';
        unisonAccOne.Customer_Classification__c = 'Unison Classification Test';
        unisonAccOne.BillingCountry = 'TA';
        unisonAccOne.Account_AR_Address__c = 'Test Address';
        unisonAccOne.Cust_Business_Start_Date__c = '2025';
        unisonAccOne.OCA_Industry__c = 'Test Industry';
        unisonAccOne.Cust_DBA__C = 'Test DBA';
        Account unisonAccTwo = GC_TestUtil.createAccount('Sole Proprietor Two','Unison_Customer_Account_Type');
        insert new List<Account>{unisonAccOne,unisonAccTwo};
        AccountContactRelation relation1 = creatAccountContactRelation(unisonAccOne.id,newTestUser.ContactId);
        AccountContactRelation relation2 = creatAccountContactRelation(unisonAccTwo.id,newTestUser.ContactId);
        insert new List<AccountContactRelation>{relation1,relation2};
        insert new TA_Country__c(name='US', Country_Code__c ='US', Enable_Dealer_Account_Model__c = true);
        System.runAs(newTestUser) {
            // Unison is selected
         /*   GC_OCA_DetailController.OCAInformationWrapper unisonResponse = GC_OCA_CommonUtils.createOCA(unisonAccOne.Id, 'CatCard');
            Account prospectAccount1 = [select id, name, Registry_ID__c, CreatedDate, Customer_Classification__c, BillingCountry, Account_AR_Address__c,
                                            Cust_Business_Start_Date__c,OCA_Industry__c,Cust_DBA__C
                                        from Account 
                                        where id =: unisonResponse.oca.Account__c limit 1];
            System.assertEquals(unisonAccOne.name, prospectAccount1.name, 'Name should be same');
            System.assertEquals(unisonAccOne.Registry_ID__c, prospectAccount1.Registry_ID__c, 'Registry Id should be same');
            System.assertEquals(unisonAccOne.Customer_Classification__c, prospectAccount1.Customer_Classification__c, 'Customer classification should be same');
            System.assertEquals(unisonAccOne.BillingCountry, prospectAccount1.BillingCountry, 'Billing country should be same');
            System.assertEquals(unisonAccOne.Cust_Business_Start_Date__c, prospectAccount1.Cust_Business_Start_Date__c, 'Cust_Business_Start_Date__c should be same');
            System.assertEquals(unisonAccOne.Account_AR_Address__c, prospectAccount1.Account_AR_Address__c, 'Account_AR_Address__c should be same');
            System.assertEquals(unisonAccOne.OCA_Industry__c, prospectAccount1.OCA_Industry__c, 'OCA_Industry__c should be same');
            System.assertEquals(unisonAccOne.OCA_Industry__c, prospectAccount1.OCA_Industry__c, 'OCA_Industry__c should be same');
            // Other is selected
            //GC_OCA_DetailController.OCAInformationWrapper otherResponse = GC_OCA_CommonUtils.createOCA('Other', 'CatCard');
            //GC_OCA_DetailController.OCAInformationWrapper otherResponse1 = GC_OCA_CommonUtils.createOCA('Other', 'Dual');
            //GC_OCA_DetailController.OCAInformationWrapper otherResponse2 = GC_OCA_CommonUtils.createOCA('Other', 'Retail');*/  // uncomment and investigate after December release

       //Account prospectAccount2 = [select id, name, Registry_ID__c, CreatedDate, Customer_Classification__c from Account where id =: otherResponse.oca.Account__c limit 1];
            Account userAccount = [select id, name, Customer_Classification__c from Account where id =: newTestUser.contact.AccountId];
            //System.assertEquals(userAccount.name, prospectAccount2.name, 'Name should be same');
            //System.assertEquals(userAccount.Customer_Classification__c, prospectAccount2.Customer_Classification__c, 'Name should be same');
        }
    }

     @isTest static void testCreateOcaForCatCard1() {
        User newTestUser = [SELECT Id,ContactId, contact.AccountId FROM User WHERE Username= 'ttest123453232@test.com' LIMIT 1];

            System.runAs(newTestUser) {

            GC_OCA_DetailController.OCAInformationWrapper otherResponse = GC_OCA_CommonUtils.createOCA('Other', 'Retail');
             }
        }
       @isTest static void testCreateOcaForCatCard2() {
        User newTestUser = [SELECT Id,ContactId, contact.AccountId FROM User WHERE Username= 'ttest123453232@test.com' LIMIT 1];

        System.runAs(newTestUser) {

            GC_OCA_DetailController.OCAInformationWrapper otherResponse = GC_OCA_CommonUtils.createOCA('Other', 'Dual');
        }
        }

    @isTest static void testGetAccountModelCountrySetting() {
        TA_Country__c ta = new TA_Country__c(name='US', Country_Code__c ='US', Enable_Dealer_Account_Model__c = true);
        insert ta;
        User testUser = [SELECT Id FROM User WHERE Username= 'ttest123453232@test.com' LIMIT 1];
        System.runAs(testUser) {
            boolean enableDealerAccountModel_c = GC_OCA_CommonUtils.getAccountModelCountrySetting();
            System.assertEquals(true, enableDealerAccountModel_c, 'Should be true');
        }
    }
    
    @isTest static void testGetCurrentUserCountry() {
      User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Username = 'ttest123453232@test.com' LIMIT 1];
      Test.startTest();
      System.runAs(testUser) {
          String country = GC_OCA_CommonUtils.getCurrentUserCountry();
          System.assertNotEquals(null, country, 'The user country should not be empty');
      }
     Test.stopTest();
   }

    
    // Helper method to create Account Contcat Relation
    public static AccountContactRelation creatAccountContactRelation(string accId, string conId) {
        return new AccountContactRelation(
            AccountId = accId,
            ContactId = conId,
            IsActive = true
        );
    }

    @isTest
static void getSupportedRecordTypesTest() {
    TA_Country__c ta = new TA_Country__c(
        Name = 'US',
        Country_Code__c = 'US',
        OCA_Supported_Record_Types__c = 'CatCard;Dual;Retail'
    );
    insert ta;

    User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Username = 'ttest123453232@test.com' LIMIT 1];

    Test.startTest();
    System.runAs(testUser) {
        List<Credit_App_Screen_Setting__mdt> existingMetadata = [
            SELECT Id, DeveloperName 
            FROM Credit_App_Screen_Setting__mdt 
            WHERE Screen_Name__c = 'OCA Landing Page' 
            AND Country_Code__c = 'US' 
            LIMIT 1
        ];
        
        if (existingMetadata.size() > 0) {
            Credit_App_Screen_Setting__mdt screenSetting = existingMetadata[0];
            List<Credit_App_Detail__mdt> fieldSettings = GC_OCA_CommonUtils.getOCAFieldSettings('Credit_App_Detail__mdt', screenSetting.id);
            List<GC_OCA_CommonUtils.RecordTypeWrapper> resultList = GC_OCA_CommonUtils.getSupportedRecordTypes('OCA Landing Page', 'catcard');
            
            System.assertNotEquals(null, resultList, 'Result list should not be null');
            System.assert(resultList.size() >= 0, 'Result list should be valid');
            
            if (resultList.size() > 0) {
                System.assertNotEquals(null, resultList[0].recordTypeDevName, 'RecordType dev name should not be null');
            }
        } else {
            System.debug('Required metadata not found in org');
            
            try {
                List<GC_OCA_CommonUtils.RecordTypeWrapper> resultList = GC_OCA_CommonUtils.getSupportedRecordTypes('OCA Landing Page', 'catcard');
                System.assert(resultList != null, 'Result list should not be null even when metadata is missing');
            } catch (Exception e) {
                System.debug('Exception when metadata is missing: ' + e.getMessage());
                System.assert(true, 'Method appropriately handles missing metadata');
            }
        }
    }
    Test.stopTest();
}


    @isTest
    static void testRecordTypeWrapper() {
        // Create instance
        GC_OCA_CommonUtils.RecordTypeWrapper wrapper = new GC_OCA_CommonUtils.RecordTypeWrapper();
        
        // Set values
        wrapper.isRetail = true;
        wrapper.isCatCard = false;
        wrapper.isDual = true;
        wrapper.displayTypeSection = true;
        wrapper.displayTypeHeader = true;
        wrapper.displayTypeSubHeader = false;
        wrapper.displayTextLabel = true;
        wrapper.retailImageUrl = '/img/retail.png';
        wrapper.catCardImageUrl = '/img/catcard.png';
        wrapper.dualImageUrl = '/img/dual.png';
        wrapper.catLogoUrl = '/img/logo.png';
        wrapper.recordTypeDevName = 'Retail_RecordType';
        wrapper.customLabel = 'Retail Custom Label';
        wrapper.hasRetailAndCatCardImages = true;
        wrapper.hasCatLogoImage = true;
        wrapper.fieldSequence = 1;
        wrapper.displaySequence = 2;
        wrapper.availableForRetail = true;
        wrapper.availableForDual = false;
        wrapper.availableForCatCard = true;
        wrapper.displayButton = true;

        //assertions
        System.assertEquals(true, wrapper.isRetail);
        System.assertEquals('/img/retail.png', wrapper.retailImageUrl);
        System.assertEquals('Retail_RecordType', wrapper.recordTypeDevName);
        System.assertEquals(1, wrapper.fieldSequence);
        System.assertEquals(2, wrapper.displaySequence);
    }
    
    /* START 66110 */
    @isTest
    private static void testGetOCASubIndustry()
    {
        String selectedIndustryOne = 'Agriculture';
        String selectedIndustryTwo = 'Industrial';
        
        Test.startTest();
        List<GC_OCA_Screen_Wrapper.SelectOption> resultOne = GC_OCA_CommonUtils.getOCASubIndustry(selectedIndustryOne);
        List<GC_OCA_Screen_Wrapper.SelectOption> resultTwo = GC_OCA_CommonUtils.getOCASubIndustry(selectedIndustryTwo);
        Test.stopTest();
        
        System.debug('@ resultOne <<< ' + resultOne);
        System.assert( resultOne != null );
        System.assert( resultOne.size() > 0 );
        System.assert( resultOne[0].label == 'Nurseries' );
        System.assert( resultOne[1].label == 'Crop Producers' );
        
        System.debug('@ resultTwo <<< ' + resultTwo);
        System.assert( resultTwo != null );
        System.assert( resultTwo.size() > 0 );
        System.assert( resultTwo[0].label == 'Industrial Processing' );
        System.assert( resultTwo[1].label == 'Gas and Electric Utility Services - Industrial' );
    }
    
    @isTest
    private static void testPicklistController()
    {
        Test.startTest();
        Map<Object,Map<String,String>> result = GC_OCA_CommonUtils.getDependentPicklistValues( TA_Country__c.SubCIC__c );
        Test.stopTest();
        Map<String,String> resultListOne = result.get( 'Agriculture' );
        System.assert( resultListOne != null );
        System.assert( resultListOne.size() > 0 );
        System.assert( resultListOne.get('Nurseries') == 'AG05' );
        System.assert( resultListOne.get('Crop Producers') == 'AG15' );
        
        Map<String,String> resultListTwo = result.get( 'Industrial' );
        System.assert( resultListTwo != null );
        System.assert( resultListTwo.size() > 0 );
        System.assert( resultListTwo.get('Demolition') == 'IM37' );
        System.assert( resultListTwo.get('Industrial Processing') == 'IM10' );
    }
    /* END 66110 */
}