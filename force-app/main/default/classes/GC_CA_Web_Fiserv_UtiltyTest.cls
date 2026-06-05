/**
 * @description Test class for GC_CA_Web_Fiserv_Utilty
 * @author medar
 * @date 2025-06-05
 */
@isTest
public with sharing class GC_CA_Web_Fiserv_UtiltyTest {
    @TestSetup
    static void setupTestData() {
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        // Create a test user with portal_Locale__c as AU
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_AU',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_AU',
            ProfileId = p.Id,
            portal_Locale__c = 'AU',
            FederationIdentifier = 'PSP-7896' + String.valueOf(randomNumber)
        );
        insert testUser;
        
        // Create test account
        Account testAcct = new Account(
            AccountNumber = '9876543210987615',
            CCAN__c = '9876543210987654',
            Company_Number_TSYS__c = '9876543210987654',
            Account_Classification_TSYS__c = 'Corporate',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_AU_54321',
            Cust_Type_of_Business__c='F',
            Source__c='FISV_AU',
            Name='AU Test Account',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            OwnerId = testUser.Id
        );
        insert testAcct;
        
        // Create individual account for testing
        Account individualAcct = new Account(
            AccountNumber = '1234567890123456',
            CCAN__c = '1234567890123456',
            Company_Number_TSYS__c = '1234567890123456',
            Account_Classification_TSYS__c = 'Individual',
            Available_Credit__c = 0,
            Credit_Limit__c = 5000,
            ACCOUNT_EXT_ID__c = 'PORTAL_AU_12345',
            Cust_Type_of_Business__c='I',
            Source__c='FISV_AU',
            Name='AU Individual Account',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            OwnerId = testUser.Id
        );
        insert individualAcct;
    }
    
    /**
     * @description Test method for getFiservAccountNumberPrefix
     */
    @isTest
    static void testGetFiservAccountNumberPrefix() {
        // Get test accounts
        Account corporateAccount = [SELECT Id, Account_Classification_TSYS__c FROM Account WHERE Account_Classification_TSYS__c = 'Corporate' LIMIT 1];
        Account individualAccount = [SELECT Id, Account_Classification_TSYS__c FROM Account WHERE Account_Classification_TSYS__c = 'Individual' LIMIT 1];
        
        // Test corporate account prefix
        Test.startTest();
        String corporatePrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(corporateAccount);
        System.assertEquals('999', corporatePrefix, 'Corporate account should return prefix 999');
        
        // Test individual account prefix
        String individualPrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(individualAccount);
        System.assertEquals('000', individualPrefix, 'Individual account should return prefix 000');
        Test.stopTest();
    }
    
    /**
     * @description Test method for convertSFAmountInDollarsToFiservAmountInCents
     */
    @isTest
    static void testConvertSFAmountInDollarsToFiservAmountInCents() {
        Test.startTest();
        
        // Test valid amount conversion
        String result1 = GC_CA_Web_Fiserv_Utilty.convertSFAmountInDollarsToFiservAmountInCents('100.50');
        System.assertEquals('10050', result1, 'Amount $100.50 should convert to 10050 cents');
        
        // Test zero amount
        String result2 = GC_CA_Web_Fiserv_Utilty.convertSFAmountInDollarsToFiservAmountInCents('0.00');
        System.assertEquals('0', result2, 'Amount $0.00 should convert to 0 cents');
        
        // Test null input - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertSFAmountInDollarsToFiservAmountInCents(null);
            System.assert(false, 'Expected exception was not thrown for null input');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Amount value cannot be blank'), 'Exception message should indicate blank value');
        }
        
        // Test empty string - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertSFAmountInDollarsToFiservAmountInCents('');
            System.assert(false, 'Expected exception was not thrown for empty string');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Amount value cannot be blank'), 'Exception message should indicate blank value');
        }
        
        // Test invalid input - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertSFAmountInDollarsToFiservAmountInCents('abc');
            System.assert(false, 'Expected exception was not thrown for invalid input');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Failed to convert Salesforce dollar amount'), 'Exception message should indicate conversion failure');
        }
        
        Test.stopTest();
    }
    
    /**
     * @description Test method for convertFiservAmountInCentsToAmountInDollars
     */
    @isTest
    static void testConvertFiservAmountInCentsToAmountInDollars() {
        Test.startTest();
        
        // Test valid amount conversion
        String result1 = GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars('10050');
        System.assertEquals('100.50', result1, '10050 cents should convert to $100.50');
        
        // Test zero amount
        String result2 = GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars('0');
        System.assertEquals('0.00', result2, '0 cents should convert to $0.00');
        
        // Test null input - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars(null);
            System.assert(false, 'Expected exception was not thrown for null input');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Fiserv amount value cannot be blank'), 'Exception message should indicate blank value');
        }
        
        // Test empty string - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars('');
            System.assert(false, 'Expected exception was not thrown for empty string');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Fiserv amount value cannot be blank'), 'Exception message should indicate blank value');
        }
        
        // Test invalid input - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars('abc');
            System.assert(false, 'Expected exception was not thrown for invalid input');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Failed to convert Fiserv cents'), 'Exception message should indicate conversion failure');
        }
        
        Test.stopTest();
    }
    
    /**
     * @description Test method for convertFiservDateToSFDate
     */
    @isTest
    static void testConvertFiservDateToSFDate() {
        Test.startTest();
        
        // Test valid date conversion
        String result1 = GC_CA_Web_Fiserv_Utilty.convertFiservDateToSFDate('20250605');
        System.assertEquals('2025-06-05', result1, 'Date 20250605 should convert to 2025-06-05');
        
        // Test null input - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertFiservDateToSFDate(null);
            System.assert(false, 'Expected exception was not thrown for null input');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Fiserv date value must be in YYYYMMDD format'), 'Exception message should indicate format issue');
        }
        
        // Test empty string - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertFiservDateToSFDate('');
            System.assert(false, 'Expected exception was not thrown for empty string');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Fiserv date value must be in YYYYMMDD format'), 'Exception message should indicate format issue');
        }
        
        // Test invalid length - should throw exception
        try {
            GC_CA_Web_Fiserv_Utilty.convertFiservDateToSFDate('2025');
            System.assert(false, 'Expected exception was not thrown for invalid length');
        } catch (GC_CA_Web_Fiserv_Utilty.FiservConversionException e) {
            System.assert(e.getMessage().contains('Fiserv date value must be in YYYYMMDD format'), 'Exception message should indicate format issue');
        }
        
        Test.stopTest();
    }
    
    /**
     * @description Test method for hasErrorInFiservResponse
     */
    @isTest
    static void testHasErrorInFiservResponse() {
        Test.startTest();
        
        Map<String, Object> responseMap1 = new Map<String, Object>{'errorCode'=>'FS000006','resultCode'=>'465','message'=>'Backend request failed'};
        
        Boolean result1 = GC_CA_Web_Fiserv_Utilty.hasErrorInFiservResponse(200, responseMap1);
        System.assertEquals(true, result1, 'hasErrorInFiservResponse should return true');
        
        Map<String, Object> responseMap2 = new Map<String, Object>{'currencyCode'=> '36', 'currencyNod'=> '2', 'nbrAuths'=> '11'};
        Boolean result2 = GC_CA_Web_Fiserv_Utilty.hasErrorInFiservResponse(200, responseMap2);
        System.assertEquals(false, result2, 'hasErrorInFiservResponse should return false');
        
        Test.stopTest();
    }
}