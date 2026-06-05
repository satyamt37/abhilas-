@IsTest 
public with sharing class GC_CVA_QuoteUtilityTest {
    private static String unisonDealerRecordType = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE;
    private static String unisonCustomerRecordType = FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE;
    private static String discountRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Discounts', null); 
    private static String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
    private static String testModel = '120-14';
    private static String testStatus = 'New';
    private static List<String> statuses = new List<String>{'New', 'Not New'};
    private static Integer itemCount = 3;
    private static Decimal cfasDiscount = 200;
    private static Decimal dealerDiscount = 150;
    private static Decimal fpdDiscount = 250;
    private static Decimal cfasCustomerDeposit = 180;
    private static Decimal taxRate = 0.65;
    private static String CCAN = '283746589';

    @TestSetup
    static void makeData(){
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct Admin ProfileId
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct NABC ProfileId
        insert nabcSetting;

        GC_CVA_Feature_Active__c isActive = new GC_CVA_Feature_Active__c(Name = 'Offers_and_Buydowns_API', Active__c = true);
        insert isActive;

        makeTestCvaQuoteData();
    }

    @IsTest
    static void testSaveCvaQuoteWithExistingCustomer(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        String newMobile = '701-555-4321'; // value should be editable
        String newEmail = 'joe.schmo.updated.test@fpd.cat.com'; // value should be editable
        String newFirstName = 'Joseph'; // value should be locked
        String newLastName = 'Schmoseph'; // value should be locked
        String newStreet2 = 'Executive Suite 444'; // value should be locked
        
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(true);
        }
        String oldFirstName = cvaQuote.quoteDetail.contactDetails[0].firstName;
        String oldLastName = cvaQuote.quoteDetail.contactDetails[0].lastName;
        String oldStreet2 = cvaQuote.quoteDetail.shipToAddress.street2;
        
        // alter some data to make sure data that should be locked is
        cvaQuote.quoteDetail.shipToAddress.street2 = newStreet2;
        cvaQuote.quoteDetail.contactDetails[0].firstName = newFirstName;
        cvaQuote.quoteDetail.contactDetails[0].lastName = newLastName;
        cvaQuote.quoteDetail.contactDetails[0].email = newEmail;
        cvaQuote.quoteDetail.contactDetails[0].mobile = newMobile;
        User testDealerUser = getTestDealerUser(cvaQuote.quoteDetail.dealerId);

        System.runAs(testDealerUser){
            // save our CVA Quote
            Test.startTest();
                savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            Test.stopTest();
        }
        
        Assert.isNotNull(savedCvaQuote.id);
        // spot check the quoteDetails
        Assert.areEqual(cvaQuote.quoteDetail.accountInfo.accountId, savedCvaQuote.quoteDetail.accountInfo.accountId);
        Assert.areEqual(cvaQuote.quoteDetail.accountInfo.taxRate, savedCvaQuote.quoteDetail.accountInfo.taxRate);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].email, savedCvaQuote.quoteDetail.contactDetails[0].email);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].mobile, savedCvaQuote.quoteDetail.contactDetails[0].mobile);
        Assert.areEqual(cvaQuote.quoteDetail.shipToAddress.street2, savedCvaQuote.quoteDetail.shipToAddress.street2);

        // spot check the products
        Assert.areEqual(cvaQuote.products.size(), savedCvaQuote.products.size());
        for(GC_CVA_QuoteModels.CVAProduct product : savedCvaQuote.products){
            Assert.isNotNull(product.id);
            Assert.areEqual(cfasDiscount, product.discounts.cfasDiscount);
            Assert.areEqual(dealerDiscount, product.discounts.dealerDiscount);
            Assert.areEqual(fpdDiscount, product.discounts.fpdDiscount);
            Assert.areEqual(cfasCustomerDeposit, product.discounts.cfasCustomerDeposit);
            Assert.areEqual(1, product.discounts.programs.size());
            for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
                Assert.isTrue(program.selected);
                Assert.isTrue(program.saved);
            }
            Assert.areEqual(1, product.cvaOffers.size());
            for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
                Assert.isNotNull(offer.id);
                Assert.isTrue(offer.selected || offer.accepted);
            }
        }
    }

    @IsTest
    static void testSaveCvaQuoteWithNewCustomer(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(false);
            Assert.isNull(cvaQuote.quoteDetail.accountInfo.accountId);
        }
        User testDealerUser = getTestDealerUser(cvaQuote.quoteDetail.dealerId);
        System.runAs(testDealerUser){
            // save our CVA Quote
            Test.startTest();
                savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            Test.stopTest();
        }

        Assert.isNotNull(savedCvaQuote.id);

        // spot check the quoteDetails
        Assert.isNotNull(savedCvaQuote.quoteDetail.accountInfo.accountId);
        Assert.areEqual(cvaQuote.quoteDetail.accountInfo.acctName, savedCvaQuote.quoteDetail.accountInfo.acctName);
        Assert.areEqual('prospect', savedCvaQuote.quoteDetail.accountInfo.accountType);
        Assert.areEqual(cvaQuote.quoteDetail.accountInfo.taxRate, savedCvaQuote.quoteDetail.accountInfo.taxRate);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].contactId, null);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].firstName, savedCvaQuote.quoteDetail.contactDetails[0].firstName);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].lastName, savedCvaQuote.quoteDetail.contactDetails[0].lastName);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].email, savedCvaQuote.quoteDetail.contactDetails[0].email);
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails[0].mobile, savedCvaQuote.quoteDetail.contactDetails[0].mobile);
        Assert.areEqual(cvaQuote.quoteDetail.shipToAddress.street1, savedCvaQuote.quoteDetail.shipToAddress.street1);
        Assert.areEqual(cvaQuote.quoteDetail.shipToAddress.street2, savedCvaQuote.quoteDetail.shipToAddress.street2);
        Assert.areEqual(cvaQuote.quoteDetail.shipToAddress.city, savedCvaQuote.quoteDetail.shipToAddress.city);
        Assert.areEqual(cvaQuote.quoteDetail.shipToAddress.state, savedCvaQuote.quoteDetail.shipToAddress.state);
        Assert.areEqual(cvaQuote.quoteDetail.shipToAddress.postalCode, savedCvaQuote.quoteDetail.shipToAddress.postalCode);
        Assert.areEqual(cvaQuote.quoteDetail.billToAddress.street1, savedCvaQuote.quoteDetail.billToAddress.street1);
        Assert.areEqual(cvaQuote.quoteDetail.billToAddress.street2, savedCvaQuote.quoteDetail.billToAddress.street2);
        Assert.areEqual(cvaQuote.quoteDetail.billToAddress.city, savedCvaQuote.quoteDetail.billToAddress.city);
        Assert.areEqual(cvaQuote.quoteDetail.billToAddress.state, savedCvaQuote.quoteDetail.billToAddress.state);
        Assert.areEqual(cvaQuote.quoteDetail.billToAddress.postalCode, savedCvaQuote.quoteDetail.billToAddress.postalCode);
        Assert.areEqual(cvaQuote.quoteDetail.equipmentAddress.street1, savedCvaQuote.quoteDetail.equipmentAddress.street1);
        Assert.areEqual(cvaQuote.quoteDetail.equipmentAddress.street2, savedCvaQuote.quoteDetail.equipmentAddress.street2);
        Assert.areEqual(cvaQuote.quoteDetail.equipmentAddress.city, savedCvaQuote.quoteDetail.equipmentAddress.city);
        Assert.areEqual(cvaQuote.quoteDetail.equipmentAddress.state, savedCvaQuote.quoteDetail.equipmentAddress.state);
        Assert.areEqual(cvaQuote.quoteDetail.equipmentAddress.postalCode, savedCvaQuote.quoteDetail.equipmentAddress.postalCode);

        // spot check the products
        Assert.areEqual(cvaQuote.products.size(), savedCvaQuote.products.size());
        for(GC_CVA_QuoteModels.CVAProduct product : savedCvaQuote.products){
            Assert.isNotNull(product.id);
            Assert.areEqual(cfasDiscount, product.discounts.cfasDiscount);
            Assert.areEqual(dealerDiscount, product.discounts.dealerDiscount);
            Assert.areEqual(fpdDiscount, product.discounts.fpdDiscount);
            Assert.areEqual(1, product.discounts.programs.size());
            for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
                Assert.isTrue(program.selected);
                Assert.isTrue(program.saved);
            }
            Assert.areEqual(1, product.cvaOffers.size());
            for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
                Assert.isNotNull(offer.id);
                Assert.isTrue(offer.selected|| offer.accepted);
            }
        }
    }

    
    @IsTest
    static void testUpdateCvaQuoteWithUnisonCustomer(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity updatedCvaQuote;
        String newStreet1 = '8767 S University Ave';
        String newStreet2 = 'Floor 12';
        String newCity = 'Minneapolis';
        String newState = 'MN';
        String newPostalCode = '55405';
        
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(true);
            Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
        }
        User testDealerUser = getTestDealerUser(cvaQuote.quoteDetail.dealerId);
        System.runAs(testDealerUser){
            // save our CVA Quote
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);

            // update our shipToAddress info
            savedCvaQuote.quoteDetail.shipToAddress.street1 = newStreet1;
            savedCvaQuote.quoteDetail.shipToAddress.street2 = newStreet2;
            savedCvaQuote.quoteDetail.shipToAddress.city = newCity;
            savedCvaQuote.quoteDetail.shipToAddress.state = newState;
            savedCvaQuote.quoteDetail.shipToAddress.postalCode = newPostalCode;
            Test.startTest();
            updatedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(savedCvaQuote);
            Test.stopTest();
        }
        Assert.isNotNull(savedCvaQuote.id);

        // check that the address info was NOT updated
        Assert.areEqual(savedCvaQuote.quoteDetail.accountInfo.acctName, updatedCvaQuote.quoteDetail.accountInfo.acctName);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.street1, updatedCvaQuote.quoteDetail.shipToAddress.street1);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.street2, updatedCvaQuote.quoteDetail.shipToAddress.street2);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.city, updatedCvaQuote.quoteDetail.shipToAddress.city);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.state, updatedCvaQuote.quoteDetail.shipToAddress.state);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.postalCode, updatedCvaQuote.quoteDetail.shipToAddress.postalCode);
    }

    @IsTest
    static void testUpdateCvaQuoteWithProspectCustomer(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity updatedCvaQuote;
        String newStreet1 = '8767 S University Ave';
        String newStreet2 = 'Floor 12';
        String newCity = 'Minneapolis';
        String newState = 'MN';
        String newPostalCode = '55405';
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(false);
            Assert.isNull(cvaQuote.quoteDetail.accountInfo.accountId);
        }
        User testDealerUser = getTestDealerUser(cvaQuote.quoteDetail.dealerId);
        System.runAs(testDealerUser){
            // save our CVA Quote
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);

            // update our shipToAddress info
            savedCvaQuote.quoteDetail.shipToAddress.street1 = newStreet1;
            savedCvaQuote.quoteDetail.shipToAddress.street2 = newStreet2;
            savedCvaQuote.quoteDetail.shipToAddress.city = newCity;
            savedCvaQuote.quoteDetail.shipToAddress.state = newState;
            savedCvaQuote.quoteDetail.shipToAddress.postalCode = newPostalCode;

            Test.startTest();
            updatedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(savedCvaQuote);
            Test.stopTest();
        }
        Assert.isNotNull(savedCvaQuote.id);

        // check that the address info was updated
        Assert.areEqual(savedCvaQuote.quoteDetail.accountInfo.acctName, updatedCvaQuote.quoteDetail.accountInfo.acctName);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.street1, updatedCvaQuote.quoteDetail.shipToAddress.street1);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.street2, updatedCvaQuote.quoteDetail.shipToAddress.street2);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.city, updatedCvaQuote.quoteDetail.shipToAddress.city);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.state, updatedCvaQuote.quoteDetail.shipToAddress.state);
        Assert.areEqual(savedCvaQuote.quoteDetail.shipToAddress.postalCode, updatedCvaQuote.quoteDetail.shipToAddress.postalCode);
    }

    @IsTest
    static void testacceptCvaOffer(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true);
        }
    }

    @IsTest
    static void testQuoteWithCFSCAccount(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true, 'US_CFSC_OU');
        }
        Account cfasAccount = [SELECT Id FROM Account WHERE SOURCE__c = 'US_CFAS_OU' AND CCAN__c = :CCAN];
        delete cfasAccount;
        String origAcctId = cvaQuote.quoteDetail.accountInfo.accountId;
        String finalAcctId;
        testUser = getTestDealerUser(cvaQuote.quoteDetail.dealerId);
        System.runAs(testUser){
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
            finalAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
        }
        Test.stopTest();
        Assert.isNotNull(finalAcctId);
        // Assert.areNotEqual(origAcctId, finalAcctId);
        Account finalAcct = [SELECT Id, SOURCE__c FROM Account WHERE Id = :finalAcctId];
        // Assert.areEqual('US_CFAS_OU', finalAcct.SOURCE__c);
    }

    @IsTest
    static void testQuoteWithCFSCAccountCFASExists(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true, 'US_CFSC_OU');
        }
        String origAcctId = cvaQuote.quoteDetail.accountInfo.accountId;
        Account cfscAccount = [
            SELECT Id, Name,BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordType.DeveloperName, SOURCE__c,Account_Ship_To_Address1__c,
            Account_Ship_To_City__c,Account_Ship_To_Country__c,Account_Ship_To_County__c,Account_Ship_To_Region__c,Account_Ship_To_State_Province__c,
            Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
            FROM Account WHERE Id = :origAcctId AND CCAN__c = :CCAN AND SOURCE__c = 'US_CFSC_OU'
        ];
        Account cfasAccount = [
            SELECT Id, Name,BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordType.DeveloperName, SOURCE__c,Account_Ship_To_Address1__c,
            Account_Ship_To_City__c,Account_Ship_To_Country__c,Account_Ship_To_County__c,Account_Ship_To_Region__c,Account_Ship_To_State_Province__c,
            Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
            FROM Account WHERE CCAN__c = :CCAN AND SOURCE__c = 'US_CFAS_OU'
        ];
        String finalAcctId;
        testUser = getTestDealerUser(cvaQuote.quoteDetail.dealerId);
        System.runAs(testUser){
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
            finalAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
        }
        Test.stopTest();
        Assert.isNotNull(finalAcctId);
        // Assert.areNotEqual(origAcctId, finalAcctId);
        // Assert.areEqual(cfasAccount.Id, finalAcctId);
    }

    @IsTest
    static void testMultipleContacts(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true);
        }
        String origAcctId = cvaQuote.quoteDetail.accountInfo.accountId;
        cvaQuote.quoteDetail.contactDetails.clear();
        List<Contact> contacts = new List<Contact>();
        Integer i = 0;
        for(i=0; i<3; i++){
            String mobile = ((i==0)?'+1':'') + '218555121' + String.valueOf(i);
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact' + String.valueOf(i),
                Email = 'test' + String.valueOf(i) + '@fpd.cat.com',
                MobilePhone = mobile,
                Contact_Type__c = 'CVA Contact',
                AccountId = origAcctId
            ));
        }
        insert contacts;
        List<Contact> existingContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        i=0;
        for(Contact c : contacts){
            String mobile = (i==0) ? c.MobilePhone.replace('+1', '') : '+1' + c.MobilePhone;
            cvaQuote.quoteDetail.contactDetails.add(
                new GC_CVA_QuoteModels.CVAQuoteContact(null, c.FirstName, c.LastName, c.Email, mobile, c.Contact_Type__c, i==0)
            );
            i+=1;
        }
        System.runAs(testUser){
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
        }
        Test.stopTest();
        List<Contact> finalContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails.size(), savedCvaQuote.quoteDetail.contactDetails.size());
        Assert.areEqual(existingContacts.size(), finalContacts.size());
    }

    @IsTest
    static void testMultipleContacts2(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true);
        }
        String origAcctId = cvaQuote.quoteDetail.accountInfo.accountId;
        cvaQuote.quoteDetail.contactDetails.clear();
        List<Contact> contacts = new List<Contact>();
        Integer i = 0;
        for(i=0; i<3; i++){
            String mobile = ((i==0)?'+1':'') + '218555121' + String.valueOf(i);
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact' + String.valueOf(i),
                Email = 'test' + String.valueOf(i) + '@fpd.cat.com',
                Phone = mobile,
                Contact_Type__c = 'CVA Contact',
                AccountId = origAcctId
            ));
        }
        insert contacts;
        List<Contact> existingContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        i=0;
        for(Contact c : contacts){
            String mobile = (i==0) ? c.Phone.replace('+1', '') : '+1' + c.Phone;
            cvaQuote.quoteDetail.contactDetails.add(
                new GC_CVA_QuoteModels.CVAQuoteContact(null, c.FirstName, c.LastName, c.Email, mobile, c.Contact_Type__c, i==0)
            );
            i+=1;
        }
        System.runAs(testUser){
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
        }
        Test.stopTest();
        List<Contact> finalContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails.size(), savedCvaQuote.quoteDetail.contactDetails.size());
        Assert.areEqual(existingContacts.size(), finalContacts.size());
    }

    @IsTest
    static void testMultipleContacts3(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true);
        }
        String origAcctId = cvaQuote.quoteDetail.accountInfo.accountId;
        cvaQuote.quoteDetail.contactDetails.clear();
        List<Contact> contacts = new List<Contact>();
        Integer i = 0;
        for(i=0; i<3; i++){
            String mobile = ((i==0)?'+1':'') + '218555121' + String.valueOf(i);
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact' + String.valueOf(i),
                Email = 'test' + String.valueOf(i) + '@fpd.cat.com',
                MobilePhone = mobile,
                Contact_Type__c = 'CVA Contact',
                AccountId = origAcctId
            ));
        }
        insert contacts;
        List<Contact> existingContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        i=0;
        for(Contact c : contacts){
            String mobile = (i==0) ? c.MobilePhone.replace('+1', '') : '+1' + c.MobilePhone;
            cvaQuote.quoteDetail.contactDetails.add(
                new GC_CVA_QuoteModels.CVAQuoteContact(null, c.FirstName, c.LastName, c.Email, mobile, c.Contact_Type__c, i==0)
            );
            i+=1;
        }
        System.runAs(testUser){
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
        }
        Test.stopTest();
        List<Contact> finalContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails.size(), savedCvaQuote.quoteDetail.contactDetails.size());
        Assert.areEqual(existingContacts.size(), finalContacts.size());
    }

    @IsTest
    static void testMultipleContacts4(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        Test.startTest();
        System.runAs(testUser){
            cvaQuote = buildTestCvaQuote(true);
        }
        String origAcctId = cvaQuote.quoteDetail.accountInfo.accountId;
        cvaQuote.quoteDetail.contactDetails.clear();
        List<Contact> contacts = new List<Contact>();
        Integer i = 0;
        for(i=0; i<3; i++){
            String mobile = ((i==0)?'+1':'') + '218555121' + String.valueOf(i);
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact' + String.valueOf(i),
                Email = 'test' + String.valueOf(i) + '@fpd.cat.com',
                Phone = mobile,
                Contact_Type__c = 'CVA Contact',
                AccountId = origAcctId
            ));
        }
        insert contacts;
        List<Contact> existingContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        i=0;
        for(Contact c : contacts){
            String mobile = (i==0) ? c.Phone.replace('+1', '') : '+1' + c.Phone;
            cvaQuote.quoteDetail.contactDetails.add(
                new GC_CVA_QuoteModels.CVAQuoteContact(null, c.FirstName, c.LastName, c.Email, mobile, c.Contact_Type__c, i==0)
            );
            i+=1;
        }
        System.runAs(testUser){
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
        }
        Test.stopTest();
        List<Contact> finalContacts = [SELECT Id FROM Contact WHERE AccountId = :origAcctId];
        Assert.areEqual(cvaQuote.quoteDetail.contactDetails.size(), savedCvaQuote.quoteDetail.contactDetails.size());
        Assert.areEqual(existingContacts.size(), finalContacts.size());
    }

    @IsTest
    static void testQuoteWithExistingContact(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            Contact custContact = [
                SELECT Id, FirstName, LastName, Email, MobilePhone
                FROM Contact
                WHERE AccountId = :cvaQuote.quoteDetail.accountInfo.accountId
                LIMIT 1
            ];
            GC_CVA_QuoteModels.CVAQuoteContact c = new GC_CVA_QuoteModels.CVAQuoteContact(
                custContact.Id, 'BogusFirstName', 'BogusLastName','bogus_'+ custContact.Email, '1-212-456-7890', 'CVA Contact', true
            );
            cvaQuote.quoteDetail.contactDetails[0] = c;
            Map<String, Object> cvaQuoteMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(cvaQuote));
            Test.startTest();
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuoteMap);
            Assert.areEqual(custContact.Id, savedCvaQuote.quoteDetail.contactDetails[0].contactId);
        }
    }
    
    @IsTest
    static void testSaveCvaQuoteException(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            String origOppId = savedCvaQuote.id;
            String origAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
            String origContactId = savedCvaQuote.quoteDetail.contactDetails[0].contactId;
            savedCvaQuote.id = alterId(origOppId);
            String errorMsg;
            try{
                savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(savedCvaQuote);
            } catch(Exception e){
                errorMsg = e.getMessage();
            }
            Assert.areEqual(System.Label.GC_CVA_Invalid_Quote, errorMsg);
        }
    }
    
    @IsTest
    static void testGetCvaQuoteException(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            String origOppId = savedCvaQuote.id;
            String origAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
            String origContactId = savedCvaQuote.quoteDetail.contactDetails[0].contactId;
            savedCvaQuote.id = alterId(origOppId);
            String errorMsg;
            try{
                savedCvaQuote = GC_CVA_QuoteUtility.getCvaQuote(alterId(origOppId));
            } catch(Exception e){
                errorMsg = e.getMessage();
            }
            Assert.areEqual(System.Label.GC_CVA_Invalid_Quote, errorMsg);
        }
    }
    
    @IsTest
    static void testInvalidCustomerException(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            String origOppId = savedCvaQuote.id;
            String origAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
            String origContactId = savedCvaQuote.quoteDetail.contactDetails[0].contactId;
            String errorMsg;
            savedCvaQuote.quoteDetail.accountInfo.accountId = alterId(origAcctId);
            try{
                savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(savedCvaQuote);
            } catch(Exception e){
                errorMsg = e.getMessage();
            }
            Assert.areEqual(System.Label.GC_CVA_Invalid_Customer, errorMsg);
        }
    }
    
    @IsTest
    static void testInvalidQuoteException(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            String origOppId = savedCvaQuote.id;
            String origAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
            String origContactId = savedCvaQuote.quoteDetail.contactDetails[0].contactId;
            String errorMsg;
            savedCvaQuote.quoteDetail = null;
            savedCvaQuote.id = alterId(origOppId);
            try{
                savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(savedCvaQuote);
            } catch(Exception e){
                errorMsg = e.getMessage();
            }
            Assert.areEqual(System.Label.GC_CVA_Invalid_Quote, errorMsg);
        }
    }
    
    @IsTest
    static void testvalidacceptCVAoffer(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            GC_CVA_TestUtilities.TestCVAData data = GC_CVA_TestUtilities.generateCvaQuoteTestData();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        for(Opportunity opp : data.opportunities) {
            opp.Renewal__c = true;
            opp.Renewal_Batch_Status__c = 'Created by Automation';
            oppsToUpdate.add(opp);
        }
        update oppsToUpdate;
        
        opportunity Opp = data.opportunities[0];
        Account acc = data.customers[0];

        string quoteRecordtypeid = Quote.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Quote_Type').getRecordTypeId();
        Quote q = new quote();
        q.name = 'test';
        q.opportunityid = opp.id;
        q.recordTypeId = quoteRecordtypeid;
        insert q;
        CVA_Quote_Offer__c cvaoffer= new CVA_Quote_Offer__c();
        cvaoffer.name = 'test';
        cvaoffer.Quote__c = q.Id;
        cvaoffer.cva_value__c = 1000;
        cvaoffer.CVA_Customer_Cost__c = 900;
        cvaoffer.CVA_Discounts_Applied__c = 100;
        insert cvaoffer;
            try{
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.acceptCvaOffer(cvaoffer.Id);
            Assert.areNotEqual(null, savedCvaQuote);
            } catch(Exception e){
               e.getMessage();
            }
            
        }
    }
    
    @IsTest
    static void testQuoteException(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
            GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            String origOppId = savedCvaQuote.id;
            String origAcctId = savedCvaQuote.quoteDetail.accountInfo.accountId;
            String origContactId = savedCvaQuote.quoteDetail.contactDetails[0].contactId;
            String errorMsg;
            savedCvaQuote.id = origOppId;
            Contact custContact = [
                SELECT Id, FirstName, LastName, Email, MobilePhone
                FROM Contact
                WHERE AccountId = :savedCvaQuote.quoteDetail.accountInfo.accountId
                LIMIT 1
            ];
            try{
                savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(savedCvaQuote);
            } catch (Exception e) {
                errorMsg = e.getMessage();
            }
            Assert.isNull(savedCvaQuote.quoteDetail.contactDetails[0].contactId);
        }
    }
    
    @IsTest
    static void testDocusignRecipientLogic(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote = buildTestCvaQuote(true);
        String aftermarketOpportunity = GC_CVA_Utilities.getSetting('Record Type', 'Opportunity', null);
        Id oppRecTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(aftermarketOpportunity).getRecordTypeId();
        Opportunity testOpp = new Opportunity(
            AccountId = cvaQuote.quoteDetail.accountInfo.accountId,
            Dealer__c = cvaQuote.quoteDetail.dealerId,
            Name = cvaQuote.quoteDetail.quoteName,
            StageName = 'Proposal/Quote',
            Amount = null,
            CloseDate = System.today() + 120,
            ForecastCategoryName = 'Pipeline',
            CurrencyIsoCode = UserInfo.getDefaultCurrency(),
            RecordTypeId = oppRecTypeId,
            LeadSource = 'MCF CVA - Internal'
        );
        insert testOpp;
        List<GC_CVA_QuoteModels.Recipient> result = new List<GC_CVA_QuoteModels.Recipient>();
        List<Map<String, Object>> recipientList = new List<Map<String, Object>>{
            new Map<String, Object>{
                'name' => 'Test CC Recipient1',
                'email' => 'Test.cc.Recipient1@fpd.cat.com'
            },
            new Map<String, Object>{
                'name' => 'Test CC Recipient2',
                'email' => 'Test.cc.Recipient2@fpd.cat.com'
            },
            new Map<String, Object>{
                'name' => 'Test CC Recipient3',
                'email' => 'Test.cc.Recipient3@fpd.cat.com'
            },
            new Map<String, Object>{
                'name' => 'Test CC Recipient4',
                'email' => 'Test.cc.Recipient4@fpd.cat.com'
            }
        };
        Test.startTest();
        System.runAs(testUser){
            result = GC_CVA_QuoteUtility.saveDocusignRecipients(testOpp.Id, recipientList);         
        }
        Test.stopTest();
        Opportunity opp = [
            SELECT Id, Copied_Recipient_1_Name__c, Copied_Recipient_1_Email__c, Copied_Recipient_2_Name__c, Copied_Recipient_2_Email__c, 
                   Copied_Recipient_3_Name__c, Copied_Recipient_3_Email__c, Copied_Recipient_4_Name__c, Copied_Recipient_4_Email__c
            FROM Opportunity WHERE Id = :testOpp.Id
        ];
        Assert.areEqual(4, result.size());
        for(Integer i=0;i<4;i++){
            GC_CVA_QuoteModels.Recipient recipient = result[i];
            String fieldBase = 'Copied_Recipient_' + String.valueOf(i+1) + '_';
            Assert.areEqual(recipient.name, (String) opp.get(fieldBase + 'Name__c'));
            Assert.areEqual(recipient.email, (String) opp.get(fieldBase + 'Email__c'));
        }
    }

    @IsTest
    static void testCloneCvaQuote(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testAdminUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity clonedCvaQuote;
        Test.startTest();
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(true);
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            clonedCvaQuote = GC_CVA_QuoteUtility.cloneCvaQuote(savedCvaQuote.id);
        }
        Test.stopTest();
        Assert.isNull(clonedCvaQuote.id);
    }

    @IsTest
    static void testOppLetterQueryUtilForCVA(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testAdminUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        SFWSSFrequestOppletter.OpportunityLetterRequestType result1;
        SFWSSFrequestOppletter.OpportunityLetterRequestType result2;
        String quoteLetter = GC_CVA_Utilities.getSetting('Setting', 'CVA_Quote_Letter', null);
        String contractLetter = GC_CVA_Utilities.getSetting('Setting', 'CVA_Contract_Letter', null);
        OppLetterQueryUtil.LetterReference quoteLetterRef;
        OppLetterQueryUtil.LetterReference contractLetterRef;
        List<String> refLetters = new List<String>{quoteLetter, contractLetter};
        for(Letter_Reference_Table__mdt ref1 : [
            SELECT Id, MasterLabel, DeveloperName, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,
                    Letter_Description__c, Manual_Fields__c
            FROM Letter_Reference_Table__mdt WHERE MasterLabel IN :refLetters
        ]){
            if(ref1.MasterLabel==quoteLetter){
                quoteLetterRef = new OppLetterQueryUtil.LetterReference(ref1);
            } else {
                contractLetterRef = new OppLetterQueryUtil.LetterReference(ref1);
            }
        }
        Test.startTest();
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(true);
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            OppLetterQueryUtil oppLetter = new OppLetterQueryUtil();
            result1 = oppLetter.populateToClass(quoteLetter, savedCvaQuote.Id, null, null, quoteLetterRef, null);
            result2 = oppLetter.populateToClass(contractLetter, savedCvaQuote.Id, null, null, contractLetterRef, null);
        }
        Test.stopTest();
        Assert.isNotNull(result1);
        Assert.isNotNull(result2);
        Assert.isNotNull(result1.Opportunity);
        Assert.isNotNull(result2.Opportunity);
        Assert.isNotNull(result1.Opportunity.CVAQuotes);
        Assert.isNotNull(result2.Opportunity.CVAQuotes);
    }

    
    @IsTest
    static void testOppLetterQueryUtilForCVA2(){
        User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testAdminUser.Id);
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
        GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        SFWSSFrequestOppletter.OpportunityLetterRequestType result1;
        SFWSSFrequestOppletter.OpportunityLetterRequestType result2;
        String quoteLetter = GC_CVA_Utilities.getSetting('Setting', 'CVA_Quote_Letter', null);
        String contractLetter = GC_CVA_Utilities.getSetting('Setting', 'CVA_Contract_Letter', null);
        OppLetterQueryUtil.LetterReference quoteLetterRef;
        OppLetterQueryUtil.LetterReference contractLetterRef;
        List<String> refLetters = new List<String>{quoteLetter, contractLetter};
        for(Letter_Reference_Table__mdt ref1 : [
            SELECT Id, MasterLabel, DeveloperName, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,
                    Letter_Description__c, Manual_Fields__c
            FROM Letter_Reference_Table__mdt WHERE MasterLabel IN :refLetters
        ]){
            if(ref1.MasterLabel==quoteLetter){
                quoteLetterRef = new OppLetterQueryUtil.LetterReference(ref1);
            } else {
                contractLetterRef = new OppLetterQueryUtil.LetterReference(ref1);
            }
        }
        Test.startTest();
        System.runAs(testAdminUser){
            cvaQuote = buildTestCvaQuote(true);
            savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
            Contact custContact = [
                SELECT Id, FirstName, LastName, Email, MobilePhone
                FROM Contact
                WHERE AccountId = :savedCvaQuote.quoteDetail.accountInfo.accountId
                LIMIT 1
            ];
            Database.update(new Account(Id=savedCvaQuote.quoteDetail.accountInfo.accountId, Account_Ship_To_Country__c='UK', SOURCE__c = ''));
            Database.update(new Contact(Id=custContact.Id, Contact_Type__c=''));
            OppLetterQueryUtil oppLetter = new OppLetterQueryUtil();
            result1 = oppLetter.populateToClass(quoteLetter, savedCvaQuote.Id, null, null, quoteLetterRef, null);
            result2 = oppLetter.populateToClass(contractLetter, savedCvaQuote.Id, null, null, contractLetterRef, null);
        }
        Test.stopTest();
        Assert.isNotNull(result1);
        Assert.isNotNull(result2);
        Assert.isNotNull(result1.Opportunity);
        Assert.isNotNull(result2.Opportunity);
        Assert.isNotNull(result1.Opportunity.CVAQuotes);
        Assert.isNotNull(result2.Opportunity.CVAQuotes);
    }

    private static String alterId(String idValue){
        List<String> letters = 'A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z'.split(',');
        String lastChar = idValue.right(1);
        Integer inx = letters.indexOf(lastChar) + 1;
        if(inx==letters.size()){
            inx = 0;
        }
        return idValue.substringBeforeLast(lastChar) + letters[inx];
    }

    @TestVisible 
    private static void makeTestCvaQuoteData(){
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
        Account testCustomer = customers[0];
        String SHIP_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
        testCustomer.Account_Ship_To_Address1__c = '1234 Main Ave E';
        testCustomer.Account_Ship_To_Address2__c = 'Suite 222';
        testCustomer.Account_Ship_To_City__c = 'West Fargo';
        testCustomer.Account_Ship_To_State_Province__c = 'ND';
        testCustomer.Account_Ship_To_Zip_Postal_Code__c = '58078';
        testCustomer.Account_Ship_To_Country__c = GC_CVA_TestUtilities.testCountry;
        testCustomer.CCAN__c = CCAN;
        Account testCustomer2 = testCustomer.clone(false, false, false, false);
        testCustomer2.Name = 'Test CFSC Customer';
        testCustomer2.SOURCE__c = 'US_CFSC_OU';
        testCustomer2.CCAN__c = CCAN;
        Database.upsert(new List<Account>{testCustomer, testCustomer2});
        CVA_EBS_Address__c testEbsAddress = GC_CVA_TestUtilities.generateTestEbsAddress(testCustomer.Id, SHIP_TO, GC_CVA_TestUtilities.testCountry);
        Database.insert(testEbsAddress);
        Contact custContact = new Contact(
            FirstName = 'Joe',
            LastName = 'Schmo',
            Email = 'Joe.Schmo.test1@fpd.cat.com',
            MobilePhone = '701-555-4673',
            Contact_Type__c = 'Customer',
            Role__c = 'Customer',
            AccountId = testCustomer.Id
        );
        Contact custContact2 = new Contact(
            FirstName = 'Joe',
            LastName = 'Schmo',
            Email = 'Joe.Schmo.test1@fpd.cat.com',
            MobilePhone = '701-555-4673',
            Contact_Type__c = 'Customer',
            Role__c = 'Customer',
            AccountId = testCustomer2.Id
        );
        Database.insert(new List<Contact>{custContact, custContact2});
        AccountShare as1 = new AccountShare(AccountId=testCustomer.Id, OpportunityAccessLevel = 'Edit', AccountAccessLevel = 'Edit', CaseAccessLevel = 'Edit', UserOrGroupId = dealers[0].Id);
        AccountShare as2 = new AccountShare(AccountId=testCustomer2.Id, OpportunityAccessLevel = 'Edit', AccountAccessLevel = 'Edit', CaseAccessLevel = 'Edit', UserOrGroupId = dealers[0].Id);
        Database.insert(new List<AccountShare>{as1, as2});
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(dealers[0].Id);
    }

    @TestVisible
    private static GC_CVA_QuoteModels.CVAOpportunity buildTestCvaQuote(Boolean useExistingCustomer){
        return buildTestCvaQuote(useExistingCustomer, 'US_CFAS_OU');
    }
    @TestVisible
    private static GC_CVA_QuoteModels.CVAOpportunity buildTestCvaQuote(Boolean useExistingCustomer, String SOURCE){
        GC_CVA_QuoteModels.CVAOpportunity cvaQuote = new GC_CVA_QuoteModels.CVAOpportunity();

        List<Id> offerIds = new List<Id>();
        Account dealer = [
            SELECT Id, Name, Dealer_Code_del__c
            FROM Account
            WHERE RecordType.DeveloperName = :unisonDealerRecordType
            LIMIT 1
        ];
        Account customer = [
            SELECT Id, Name, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c, 
                    Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c
            FROM Account
            WHERE RecordType.DeveloperName = :unisonCustomerRecordType AND SOURCE__c = :String.escapeSingleQuotes(SOURCE)
            LIMIT 1
        ];
        Contact custContact = [
            SELECT Id, FirstName, LastName, Email, MobilePhone
            FROM Contact
            WHERE AccountId = :customer.Id
            LIMIT 1
        ];
        List<TestOffer> catalogItems = generateTestOffers();
        GC_CVA_QuoteModels.CVAQuoteAddress address = new GC_CVA_QuoteModels.CVAQuoteAddress(
            customer.Account_Ship_To_Address1__c, customer.Account_Ship_To_Address2__c,
            customer.Account_Ship_To_City__c, customer.Account_Ship_To_State_Province__c,
            customer.Account_Ship_To_Zip_Postal_Code__c
        );

        // build out our quoteDetail
        cvaQuote.quoteDetail.quoteName = 'Test Quote';
        cvaQuote.quoteDetail.customerType = (useExistingCustomer) ? 'Existing' : 'New';
        cvaQuote.quoteDetail.dealerId = dealer.Id;
        Id acctId = (useExistingCustomer) ? customer.Id : null;
        cvaQuote.quoteDetail.accountInfo = new GC_CVA_QuoteModels.CVAQuoteAccount(
            acctId, 'unison', customer.Name, taxRate, 'USD'
        );
        GC_CVA_QuoteModels.CVAQuoteContact c = new GC_CVA_QuoteModels.CVAQuoteContact(
            null, custContact.FirstName, custContact.LastName, custContact.Email, custContact.MobilePhone,'CVA Contact', true
        );
        cvaQuote.quoteDetail.contactDetails.add(c);
        cvaQuote.quoteDetail.shipToAddress = address.copy();
        cvaQuote.quoteDetail.equipmentAddress = address.copy();
        cvaQuote.quoteDetail.billToAddress = address.copy();
        cvaQuote.quoteDetail.verification = true;
        cvaQuote.quoteDetail.disclosure = true;
        cvaQuote.quoteDetail.expirationDate = Date.today().addDays(180);

        // build out our products
        for(String status : statuses){
            GC_CVA_QuoteModels.CVAProduct product = new GC_CVA_QuoteModels.CVAProduct();
            product.modelNumber = testModel;
            product.status = status;
            product.serialNumber = status.substring(0,3).toUpperCase() + '97843';
            product.discounts.cfasDiscount = cfasDiscount;
            product.discounts.dealerDiscount = dealerDiscount;
            product.discounts.fpdDiscount = fpdDiscount;
            product.discounts.cfasCustomerDeposit=cfasCustomerDeposit;
            Boolean hasDiscount = false;
            Integer offerCtr = 0;
            for(TestOffer item : catalogItems){
                if(item.machineStatus==status){
                    if(item.type=='CVA Offer'){
                        GC_CVA_QuoteModels.CVAOffer offer = new GC_CVA_QuoteModels.CVAOffer();
                        offer.priceId = 'test12345';
                        offer.description = item.description;
                        offer.totalPrice = item.totalPrice;
                        offer.selected = Math.mod(offerCtr, 2)==0;
                        offer.accepted = true;
                        offerCtr+=1;
                        product.cvaOffers.add(offer);
                    }
                }
            }
            for(Integer i=0; i<itemCount; i++){
                GC_CVA_QuoteModels.CVAProgram discountProgram = new GC_CVA_QuoteModels.CVAProgram();
                discountProgram.refId = null;
                discountProgram.programCode = status.substring(0,3).toUpperCase() + 'STR2' + i.format() + 'GCICVA';
                discountProgram.businessUnit = 'CFSC';
                discountProgram.amount =  1000 + (500 * i);
                discountProgram.selected = !hasDiscount;
                discountProgram.saved = false;
                hasDiscount = true;
                product.discounts.programs.add(discountProgram);
            }
            Decimal discount = GC_CVA_QuoteUtility.handleNull(product.discounts.cfasDiscount) + 
                                GC_CVA_QuoteUtility.handleNull(product.discounts.dealerDiscount) + 
                                GC_CVA_QuoteUtility.handleNull(product.discounts.fpdDiscount);
            for(GC_CVA_QuoteModels.CVAProgram program : product.discounts.programs){
                if(program.selected==true){
                    discount += GC_CVA_QuoteUtility.handleNull(program.amount);
                    break;
                }
            }
            for(GC_CVA_QuoteModels.CVAOffer offer : product.cvaOffers){
                offer.discount = discount;
            }
            cvaQuote.products.add(product);
        }
        return cvaQuote;
    }

    private static User getTestDealerUser(String dealerId){
        return [
            SELECT Id FROM User 
            WHERE AccountId = :dealerId AND Username LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
    }

    private static List<TestOffer> generateTestOffers(){
        List<TestOffer> catalogItems = new List<TestOffer>();
        for(String status : statuses){
            for(Integer i=0; i<itemCount; i++){
                TestOffer item = new TestOffer();
                item.name = 'Test ' + status + ' Offer - ' + i.format();
                item.model = testModel;
                item.description = (i+2).format() + ' Years/' + (i+2).format() + '000 Hours/Parts Kits';
                item.totalPrice = (i+2) * 4000;
                item.term = (i+2).format() + ' Years';
                item.hours = (i+2).format() + '000 Hours';
                item.digitalService = 'Cat Essentials';
                item.machineStatus = status;
                item.productGroup = 'GCI';
                item.productCategory = 'New w/labor';
                item.effectiveDate = Date.today();
                item.type = 'CVA Offer';
                catalogItems.add(item);
            }
        }
        return catalogItems;
    }

    private inherited sharing class testOffer{
        public String name {get;set;}
        public String model{get;set;}
        public String description {get;set;}
        public Decimal totalPrice {get;set;}
        public String term {get;set;}
        public String hours {get;set;}
        public String digitalService {get;set;}
        public String machineStatus {get;set;}
        public String productGroup {get;set;}
        public String productCategory {get;set;}
        public Date effectiveDate {get;set;}
        public String type {get;set;}
    }
    
    @isTest
    private static void testClonecvaQuote_InvalidAccess() {
        AccessControllUtil.returnEmptyInTest = true;
        Opportunity opp = new Opportunity(Name = 'Test Opp', StageName = 'Prospecting', CloseDate = Date.today());
        insert opp;        
        Test.startTest();
        try {
            GC_CVA_QuoteModels.CVAOpportunity result = GC_CVA_QuoteUtility.clonecvaQuote(opp.Id);
            System.assertNotEquals(null, result);
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage().contains(Label.GC_CVA_Invalid_Quote), 'Expected exception message not found.');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testClonecvaQuote_Exception() {
        Id dummyOppId = '006000000000001AAA';
        AccessControllUtil.throwExceptionInTest = true;    
        Test.startTest();
        try {
            GC_CVA_QuoteModels.CVAOpportunity result = GC_CVA_QuoteUtility.clonecvaQuote(dummyOppId);
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException ex) {
            System.assertEquals(System.Label.GC_CVA_Invalid_Quote, ex.getMessage());
        }
        Test.stopTest();
    }


    @isTest
    static void testAcceptCvaOffer_nullOfferId() {
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            GC_CVA_QuoteUtility.acceptCvaOffer(null);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'AuraHandledException was expected but not thrown.');
    }
    
    @IsTest
    static void testAcceptCvaOffer_Exception() {
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            Id invalidOfferId = 'a1B000000000000'; 
            GC_CVA_QuoteUtility.acceptCvaOffer(invalidOfferId);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        System.assert(exceptionThrown, 'Expected AuraHandledException was not thrown.');
    }

    
    @isTest
    static void testGetDocusignRecipients_NoMatchingOpportunity() { 
        Id fakeId = '006000000000000AAA'; // non-existent ID
        try {
            GC_CVA_QuoteUtility.getDocusignRecipients(fakeId);
            System.assert(false, 'Expected exception was not thrown.');
        } catch (Exception e) {
            System.assert(e.getMessage().contains(Label.GC_CVA_Invalid_Quote));
        }
    }   
    
    @isTest
    static void testSaveDocusignRecipients_Exception() {
        Test.startTest();
        try {
            Id fakeId = '006000000000000AAA'; 
            List<GC_CVA_QuoteModels.Recipient> dummyRecipients = new List<GC_CVA_QuoteModels.Recipient>{
                new GC_CVA_QuoteModels.Recipient('Test Name', 'test@example.com')
                    };
                        GC_CVA_QuoteUtility.saveDocusignRecipients(fakeId, dummyRecipients);
            System.assert(false, 'Exception was expected but not thrown.');
        } catch (Exception e) {
            System.assert(e.getMessage().contains(Label.GC_CVA_Invalid_Quote));
        }
        Test.stopTest();
    }
    




     
}