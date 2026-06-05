/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesTestData
Created Date       : August 29, 2025
@description       : Creates test data for unit test classes
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   08-29-2025   Karl Houseknecht         Initial Version
*********************************************************
*/
@isTest
public with sharing class GC_OCA_SHOPServicesTestData {
    
    public static GC_OCA_SHOPServices.CreateOcaRequestBody createDefaulRequestBody(string dealerCode, string federationId, string email){
        datetime currentDateTime = datetime.now();

        GC_OCA_SHOPServices.CreateOcaRequestBody body = new GC_OCA_SHOPServices.CreateOcaRequestBody();
        body.orderHeader = new GC_OCA_SHOPServices.OrderHeader();
        body.orderHeader.orderId = string.valueOf(createRandomNumber(11));
        body.orderHeader.dealerCode = dealerCode;
        body.orderHeader.dealerName = 'Central Power and Machine'; //we don't use this because we match by dealerCode
        body.orderHeader.orderPlacedTime = createCurrentTimeString(); //  '2025-03-21T14:30:00Z'
        body.orderHeader.currencyCode = 'USD';

        body.customerDetails = new GC_OCA_SHOPServices.CustomerDetails();
        body.customerDetails.firstName = 'Carl';
        body.customerDetails.lastName = 'Customer';
        body.customerDetails.cwsId = generateRandomString(16);
        body.customerDetails.catrecId = federationId;
        body.customerDetails.ccId = string.valueOf(createRandomNumber(10));
        body.customerDetails.country = 'US';
        body.customerDetails.language = 'EN';
        body.customerDetails.email = email;

        body.orderAttributes = new GC_OCA_SHOPServices.OrderAttributes();
        body.orderAttributes.campaignName = 'Shop Build & Price Lead';
        body.orderAttributes.formName = '';
        body.orderAttributes.businessUnit = 'BCP';
        body.orderAttributes.estimatedTotalAmount = 73810.01;
        body.orderAttributes.estimatedMonthlyAmount = 2250;
        body.orderAttributes.estimatedApr = 0;
        body.orderAttributes.estimatedTerm = 12;
        body.orderAttributes.customerDownPayment = 2000;
        body.orderAttributes.customerFinanceApr = 0;
        body.orderAttributes.customerFinanceTerm = 10;
        body.orderAttributes.equipmentCondition = 'New';
        body.orderAttributes.industry = 'Electric Power';
        body.orderAttributes.locale = 'en_US';
        body.orderAttributes.extendedAttributes = new List<GC_OCA_SHOPServices.Attribute>();
        GC_OCA_SHOPServices.Attribute attr1 = new GC_OCA_SHOPServices.Attribute();
        attr1.name = 'isInterestedInAttachment';
        attr1.value = 'true';
        body.orderAttributes.extendedAttributes.add(attr1);
        GC_OCA_SHOPServices.Attribute attr2 = new GC_OCA_SHOPServices.Attribute();
        attr2.name = 'isInserestedInCVA';
        attr2.value = 'true';
        body.orderAttributes.extendedAttributes.add(attr2);
        GC_OCA_SHOPServices.Attribute attr3 = new GC_OCA_SHOPServices.Attribute();
        attr3.name = 'isInserestedInEPP';
        attr3.value = 'true';
        body.orderAttributes.extendedAttributes.add(attr3);
        GC_OCA_SHOPServices.Attribute attr4 = new GC_OCA_SHOPServices.Attribute();
        attr4.name = 'isInserestedInFinancing';
        attr4.value = 'true';
        body.orderAttributes.extendedAttributes.add(attr4);

        body.configurations = new List<GC_OCA_SHOPServices.Configurations>();
        GC_OCA_SHOPServices.Configurations config = new GC_OCA_SHOPServices.Configurations();
        body.configurations.add(config);
        config.partNumber = 'BCP-255';
        config.name = 'Excavator';
        config.price = 72350;
        config.attachments = new List<GC_OCA_SHOPServices.Attachment>();
        GC_OCA_SHOPServices.Attachment attach1 = new GC_OCA_SHOPServices.Attachment();
        config.attachments.add(attach1);
        attach1.partNumber = '279-5373';
        attach1.name = 'Buckets - Mini Hydraulic Excavator (0-10T)';
        attach1.price = 610;
        GC_OCA_SHOPServices.Attachment attach2 = new GC_OCA_SHOPServices.Attachment();
        config.attachments.add(attach2);
        attach2.partNumber = '279-5375';
        attach2.name = 'Buckets - Mini Hydraulic Excavator (11-20T)';
        attach2.price = 850;

        body.billingAddress = new GC_OCA_SHOPServices.BillingAddress();
        body.billingAddress.lastName = 'Thomas';
        body.billingAddress.firstName = 'Tony';
        body.billingAddress.companyName = 'Thomas Construction';
        body.billingAddress.address = new GC_OCA_SHOPServices.Address();
        body.billingAddress.address.state = 'TN';
        body.billingAddress.address.email = 'carl.customer@example.com';
        body.billingAddress.address.phone = '+1 (720)3187974';
        body.billingAddress.address.country = 'US';
        body.billingAddress.address.city = 'Centraltown';
        body.billingAddress.address.line1 = '123 Main St';
        body.billingAddress.address.line2 = 'Suite A';
        body.billingAddress.address.line3 = '';
        body.billingAddress.address.zipCode = '12345';

        body.incentives = new List<GC_OCA_SHOPServices.Incentive>();
        GC_OCA_SHOPServices.Incentive incentive1 = new GC_OCA_SHOPServices.Incentive();
        body.incentives.add(incentive1);
        incentive1.name = 'Caterpillar Discount';
        incentive1.value = 500;
        GC_OCA_SHOPServices.Incentive incentive2 = new GC_OCA_SHOPServices.Incentive();
        body.incentives.add(incentive2);
        incentive2.name = 'Military Discount';
        incentive2.value = 1000;
        return body;
    }

    public static TA_Country__c createTestCountryRecord(GC_OCA_SHOPServices.CreateOcaRequestBody request){
        TA_Country__c country = new TA_Country__c();
        country.Country_Code__c = request.customerDetails.country;
        country.GP_Currency_Code__c = request.orderHeader.currencyCode;
        insert country;
        return country;
    }

    public static Account createDealerAccount(string dealerCode){
        // Account Record Type
        Id dealerAccountRecordTypeId = Schema.SObjectType.Account
        .getRecordTypeInfosByDeveloperName()
        .get('Unison_Dealer_Account_Type')
        .getRecordTypeId();
        
        // Dealer Account
        Account dealerAccount = new Account(
        Name = 'Test Dealer',
        Dealer_Code_del__c = dealerCode,
        RecordTypeId = dealerAccountRecordTypeId,
        Enabled_for_OCA__c = true
        );
        insert dealerAccount;

        return dealerAccount;
    }
    
    public static Online_Credit_Application_Owner__c createOwner(Id ocaId, Id accountId, Id contactId){
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
        owner.Online_Credit_Application__c = ocaId;
        owner.Contact__c = contactId;
        insert owner;
        return owner;
    }

    public static List<PricebookEntry> createPricebookEntries(GC_OCA_SHOPServices.CreateOcaRequestBody request){
        
        List<Product2> products = new List<Product2>();

        for(GC_OCA_SHOPServices.Configurations config : request.configurations){
            products.add(new Product2(
            Name = config.partNumber, 
            ProductCode = config.partNumber, 
            vmt_asset_id__c = string.valueOf(createRandomNumber(8)),
            IsActive = true));
        }

        insert products;
        
        List<PricebookEntry> entries = new List<PricebookEntry>();

        for(Product2 product : products){
            entries.add(new PricebookEntry(
            Pricebook2Id =  Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 0,
            IsActive = true,
            CurrencyIsoCode = 'USD'
            ));
        }

        insert entries;
        return entries;
    }

    private static string createCurrentTimeString(){
        datetime current = datetime.now();
        string dateString = string.valueOf(current.year()) + '-' +
                            padNumberWithZeroes(current.month(), 2) + '-' + 
                            padNumberWithZeroes(current.day(), 2) + 'T' + 
                            padNumberWithZeroes(current.hour(), 2) + ':' + 
                            padNumberWithZeroes(current.minute(), 2) + ':' + 
                            padNumberWithZeroes(current.second(), 2) + 'Z';
        return dateString;
    }

   
    private static String padNumberWithZeroes(Integer myNumber, Integer totalLength) {
        String numberStr = String.valueOf(myNumber);
        while (numberStr.length() < totalLength) {
            numberStr = '0' + numberStr;
        }
        return numberStr;
    }


    public static string serializeRequest(GC_OCA_SHOPServices.CreateOcaRequestBody request){
        return JSON.serializePretty(request);
    }

    public static GC_OCA_SHOPServices.CreateOcaRequestBody deserializeRequest(string request){
        return (GC_OCA_SHOPServices.CreateOcaRequestBody)JSON.deserializeStrict(request,GC_OCA_SHOPServices.CreateOcaRequestBody.class);
    }

    // Generates a random alphanumeric string of a given length
    public static String generateRandomString(Integer length) {
        final String chars = 'abcdefghijklmnopqrstuvwxyz';
        String result = '';
        while (result.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            result += chars.substring(idx, idx+1);
        }
        return result;
    }

    // Generates a globally random email address
    public static String generateRandomEmail() {
        String localPart = generateRandomString(16);  
        String domain = generateRandomString(12);    
        String tld = 'com'; 
        return localPart + '@' + domain + '.' + tld;
    }

    public static string createRandomOrgDomainName(){
        return '@portal.catfinancial.com.' + generateRandomString(10);
    }

    public static User createIntegrationRunAsUser(){
        string emailAddress = generateRandomString(16) + '@cat.com';
        Id roleId = [select id from UserRole where DeveloperName = 'Caterpillar_Financial' WITH SYSTEM_MODE LIMIT 1].id;
        Id profileId = [select id from profile where name = 'FPD-Integration User' WITH SYSTEM_MODE limit 1].id;
        User testUser = new User(
            Username = emailAddress,
            UserRoleId = roleId,
            ProfileId = profileId,
            Alias = generateRandomString(8),
            Email = emailAddress,
            EmailEncodingKey = 'UTF-8',
            LastName = generateRandomString(10),
            FirstName = generateRandomString(10),
            CommunityNickname = generateRandomString(8),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = emailAddress
        );
        insert testUser;

        List<PermissionSet> psList = [SELECT Id FROM PermissionSet WHERE Name in ('OCA_SHOP_Integration') LIMIT 1];

        List<PermissionSetAssignment> psas = new List<PermissionSetAssignment>();
        
        for(PermissionSet ps : psList){
            PermissionSetAssignment psa = new PermissionSetAssignment(
            PermissionSetId = ps.Id,
            AssigneeId = testUser.id
            );
            psas.add(psa);
        }

        insert psas;

        return testUser;
    }

    private static integer createRandomNumber(integer length){
        return integer.valueOf(math.random() * integer.valueOf(math.pow(10,double.valueOf(length - 1))));
    }

    

     
}