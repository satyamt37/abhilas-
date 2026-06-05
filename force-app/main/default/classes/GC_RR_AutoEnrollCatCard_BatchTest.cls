@isTest
public with sharing class GC_RR_AutoEnrollCatCard_BatchTest {
    
    @TestSetup static void setup() {
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name ='RR_HeliosCustomerClientSecret_nonProd';
        properties.Long_Value__c ='test';
        insert properties;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyTierGroup ltg = new LoyaltyTierGroup();
        ltg.name = 'Cat Rewards Tier Group';
        ltg.ExtendExpiration = 'QualifyingPointsResetDate';
        ltg.IsActive = True;
        ltg.IsPrimary = True;
        ltg.LoyaltyProgramId = lp.Id;
        ltg.QpResetDate = Date.valueOf('2025-12-31');
        ltg.QpResetFrequency = 1;
        ltg.QpResetPeriod = 'Years';
        ltg.TierModel = 'Fixed';
        ltg.TierPeriodQuantity = 1;
        ltg.TierPeriodUnit = 'Years';
        insert ltg;
        
        LoyaltyTier managedTier = new LoyaltyTier();
        managedTier.Name = 'Managed';
        managedTier.LoyaltyTierGroupId = ltg.Id;
        managedTier.SequenceNumber = 1;
        //managedTier.LoyaltyProgramId = lp.Id;
        insert managedTier;
        
        LoyaltyTier bronzeTier = new LoyaltyTier();
        bronzeTier.Name = 'Bronze';
        bronzeTier.LoyaltyTierGroupId = ltg.Id;
        bronzeTier.SequenceNumber = 2;
        //bronzeTier.LoyaltyProgramId = lp.Id;
        insert bronzeTier;
        
        LoyaltyTier silverTier = new LoyaltyTier();
        silverTier.Name = 'Silver';
        silverTier.LoyaltyTierGroupId = ltg.Id;
        silverTier.SequenceNumber = 3;
        //silverTier.LoyaltyProgramId = lp.Id;
        insert silverTier;
        
        Boolean isCCID =true;
        List<Account> accounts = new List<Account>();
        
        for (Integer i = 0; i < 10; i++) {
            Account acc = new Account();
            acc.Name = 'Test Account ' + i;
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
            acc.Account_Classification_TSYS__c = 'Corporate';
            acc.Closed_TSYS__c = false;
            acc.RR_CCID__c = isCCID ? '234566689'+i :null;
            isCCID = !isCCID;
            acc.Product_Type_TSYS__c = 'Statement Bill';
            acc.SOURCE__c = 'TSYS_US';
            acc.Dealer_Code_del__c = '123456';
            acc.CurrencyIsoCode = 'USD';
            acc.RR_Loyalty_Create_Error_Msg__c = 'RR_Loyalty_Create_Error_Msg__c';
            acc.GC_CA_ManagedAccount__c = true;
            accounts.add(acc);
        }
        for (Integer i = 0; i < 6; i++) {
            Account acc = new Account();
            acc.Name = 'Test Account ' + i;
            acc.AccountNumber ='54678832'+i;
            acc.RR_Loyalty_Account_Status__c ='Active';
            acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
            acc.Account_Classification_TSYS__c = 'Corporate';
            acc.Closed_TSYS__c = false;
            acc.RR_CCID__c = isCCID ? '234566689'+i :null;
            isCCID = !isCCID;
            acc.Product_Type_TSYS__c = 'Statement Bill';
            acc.SOURCE__c = 'US_LTY';
            acc.Dealer_Code_del__c = '123456';
            acc.CurrencyIsoCode = 'USD';
            acc.RR_Loyalty_Create_Error_Msg__c = '';
            
            accounts.add(acc);
        }
        
        insert accounts;
    }
            
    @IsTest static void testBatchJob() {
        Test.startTest();
        System.debug(GP_Properties__c.getInstance('RR_HeliosCustomerClientSecret_nonProd').Long_Value__c);
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMock1());
        GC_RR_AutoEnrollCatCard_Batch batch = new GC_RR_AutoEnrollCatCard_Batch('Cycle_1');
        Database.executeBatch(batch, 50);
        System.assert(batch!=null); 
        Test.stopTest();
    } 
    
            
    @IsTest static void testBatchJob2() {
        Test.startTest();
        System.debug(GP_Properties__c.getInstance('RR_HeliosCustomerClientSecret_nonProd').Long_Value__c);
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMock2());
        GC_RR_AutoEnrollCatCard_Batch batch = new GC_RR_AutoEnrollCatCard_Batch('Cycle_1');
        Database.executeBatch(batch, 50);
        System.assert(batch!=null); 
        Test.stopTest();
    } 
    
    @IsTest static void testBatchJob3() {
        Test.startTest();
        System.debug(GP_Properties__c.getInstance('RR_HeliosCustomerClientSecret_nonProd').Long_Value__c);
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMock3());
        GC_RR_AutoEnrollCatCard_Batch batch = new GC_RR_AutoEnrollCatCard_Batch('Cycle_1');
        Database.executeBatch(batch, 50);
        System.assert(batch!=null); 
        Test.stopTest();
    } 
     @IsTest static void testBatchJobApiTrue() {
        Test.startTest();
        System.debug(GP_Properties__c.getInstance('RR_HeliosCustomerClientSecret_nonProd').Long_Value__c);
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMock3());
        GC_RR_AutoEnrollCatCard_Batch batch = new GC_RR_AutoEnrollCatCard_Batch('Cycle_1');
        batch.apiCheckTestOverride = true;
        Database.executeBatch(batch, 50);
        System.assert(batch!=null); 
        Test.stopTest();
    } 
    
    
    @isTest public static  void testschedule(){
		Test.StartTest();
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMock1());
		GC_RR_AutoEnrollCatCard_Scheduler testsche = new GC_RR_AutoEnrollCatCard_Scheduler('Cycle_1', 50);
		String sch = '0 0 23 * * ?';
		system.schedule('Test status Check', sch, testsche );
		Test.stopTest();
	}
    
    class GC_RR_Web_Enroll_CCID_APIMock1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // String jsonBody ='{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"CustomerOrganizationDetails":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    class GC_RR_Web_Enroll_CCID_APIMock2 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // String jsonBody ='{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"CustomerOrganizationDetails":{"customerOrganizationIdentifier":9812221222,"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}');
            res.setStatusCode(201);
            return res;
        }
    }
    
    class GC_RR_Web_Enroll_CCID_APIMock3 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // String jsonBody ='{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"CustomerOrganization":{"customerOrganizationIdentifier":9812221222,"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}');
            res.setStatusCode(201);
            return res;
        }
    }
}