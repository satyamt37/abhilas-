@IsTest 
public with sharing class GC_CVA_CreateQuoteControllerTest {
    private static User u() {
        User tUser = new User();
        tUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(tUser.Id);
        return tUser;
    }
    @TestSetup
    static void makeData(){
        //  GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createGPProperties();
        GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateCvaQuoteTestData();
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testData.dealers[0].Id);
    }
    @IsTest
    static void testGetCustomerSearchResults(){
        User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
        Opportunity testOpp = [
            SELECT Id, AccountId, Dealer__c
            FROM Opportunity
            WHERE Dealer__c = :testDealer.AccountId
        ];
        insert new OpportunityShare(
            OpportunityId = testOpp.Id,
            OpportunityAccessLevel = 'Edit',
            RowCause = 'Manual',
            UserOrGroupId = testDealer.Id
        );
        List<Id> fixedSearchResults= new List<Id>{testOpp.AccountId};
        Test.setFixedSearchResults(fixedSearchResults);
        System.runAs(testDealer){
            List<Account> test1 = GC_CVA_CreateQuoteController.getCustomerSearchResults('Test');
            System.assertEquals(1, test1.size());
        }
    }
    
    @IsTest
    static void testGetCustomerContacts(){
       /* User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];*/
        
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> customers = [SELECT Id, Name FROM Account WHERE RecordType.Id = :unisonCustomerAccountTypeId];
        Id acctId = customers[0].Id;
        List<Contact> testContacts = [SELECT Id FROM Contact WHERE AccountId = :acctId];
        List<Contact> results;
        Test.startTest();
        System.runAs(u()){
        try{
            results = GC_CVA_CreateQuoteController.getCustomerContacts(acctId);
            }
        catch(Exception e){}
        }
        Test.stopTest();
        System.assertEquals(testContacts.size(), results.size());
    }

   @IsTest
    static void testRequestAddressChange(){
        User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
        Opportunity testOpp = [
            SELECT Id, AccountId, Dealer__c
            FROM Opportunity
            WHERE Dealer__c = :testDealer.AccountId
        ];
        insert new OpportunityShare(
            OpportunityId = testOpp.Id,
            OpportunityAccessLevel = 'Edit',
            RowCause = 'Manual',
            UserOrGroupId = testDealer.Id
        );
        Id acctId = testOpp.AccountId;
        Id dealerId = testDealer.AccountId;
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testDealer);
        String response;
        Boolean result;
        Test.startTest();
        System.runAs(testDealer){
            response = GC_CVA_CreateQuoteController.createCaseForAddressChangeRequest('test', acctId, dealerId);
            result = GC_CVA_CreateQuoteController.getCaseStatus(acctId);
        }
        Test.stopTest();
        Assert.areEqual('success', response.toLowerCase());
        Assert.isTrue(result);
        
    }
    
    @IsTest
    static void testGetCaseStatusTrue(){
        User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> customers = [SELECT Id, Name FROM Account WHERE RecordType.Id = :unisonCustomerAccountTypeId];
        Id acctId = customers[0].Id;
        Id dealerId = testDealer.AccountId;
        Boolean result;
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('CN');
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        System.runAs(testUser){
            GC_CVA_CreateQuoteController.createCaseForAddressChangeRequest('test', acctId, dealerId);
        }
        List<Case> testCase = [SELECT Id, Status, Type FROM case WHERE AccountId = :acctId AND Type = 'Address Change' AND Status = 'Open'];
        Assert.areEqual(1, testCase.size());
        Test.startTest();
        System.runAs(u()){
        try{
            result = GC_CVA_CreateQuoteController.getCaseStatus(acctId);
            }
        catch(Exception e){}
        }
        Test.stopTest();
        Assert.isTrue(result);   
    }

    @IsTest
    static void testGetCaseStatusFalse(){
        User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> customers = [SELECT Id, Name FROM Account WHERE RecordType.Id = :unisonCustomerAccountTypeId];
        Id acctId = customers[0].Id;
        List<Case> testCase = [SELECT Id, Status, Type FROM case WHERE AccountId = :acctId AND Type = 'Address Change' AND Status = 'Open'];
        Assert.areEqual(0, testCase.size());
        Boolean result;
        Test.startTest();
        System.runAs(u()){
        try{
            result = GC_CVA_CreateQuoteController.getCaseStatus(acctId);
            GC_CVA_CreateQuoteController.getContactTypes();
            }
        catch(Exception e){}
        }
        Test.stopTest();
        Assert.isFalse(result);   
    }

    @IsTest
    static void testGetPrimaryEBSAddresses(){
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        String SHIP_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
        String BILL_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Bill', null);
        String INSTALL_AT = GC_CVA_Utilities.getSetting('Field', 'Site Use - Install', null);
        List<String> contexts = new List<String>{
            SHIP_TO,
            BILL_TO,
            INSTALL_AT
        };
        List<Account> customers = [SELECT Id, Name FROM Account WHERE RecordType.Id = :unisonCustomerAccountTypeId];
        List<CVA_EBS_Address__c> testAddresses = new List<CVA_EBS_Address__c>();
        for(Account acc : customers){
            acc.Account_Ship_To_Country__c = GC_CVA_TestUtilities.testCountry;
            for(String type : contexts){
                testAddresses.add(GC_CVA_TestUtilities.generateTestEbsAddress(acc.Id, type, acc.Account_Ship_To_Country__c));
            }
        }
        Test.startTest();
        update customers;
        insert testAddresses;
        Map<String, CVA_EBS_Address__c> primaryEbsAddresses = GC_CVA_CreateQuoteController.getPrimaryEBSAddresses(customers[0].Id, contexts);
        Test.stopTest();
        Assert.isNotNull(primaryEbsAddresses.get(SHIP_TO));
        Assert.isNotNull(primaryEbsAddresses.get(BILL_TO));
        Assert.isNotNull(primaryEbsAddresses.get(INSTALL_AT));
        Assert.areNotEqual(primaryEbsAddresses.get(SHIP_TO).Id, primaryEbsAddresses.get(INSTALL_AT).Id);
    }
    
    @IsTest
    static void testGetPrimaryEBSAddressesNoInstallAt(){
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        String SHIP_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
        String BILL_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Bill', null);
        String INSTALL_AT = GC_CVA_Utilities.getSetting('Field', 'Site Use - Install', null);
        List<String> contexts = new List<String>{
            SHIP_TO,
            BILL_TO
        };
        List<Account> customers = [SELECT Id, Name FROM Account WHERE RecordType.Id = :unisonCustomerAccountTypeId];
        List<CVA_EBS_Address__c> testAddresses = new List<CVA_EBS_Address__c>();
        for(Account acc : customers){
            acc.Account_Ship_To_Country__c = GC_CVA_TestUtilities.testCountry;
            for(String type : contexts){
                testAddresses.add(GC_CVA_TestUtilities.generateTestEbsAddress(acc.Id, type, acc.Account_Ship_To_Country__c));
            }
        }
        Test.startTest();
        update customers;
        insert testAddresses;
        contexts.add(INSTALL_AT);
        Map<String, CVA_EBS_Address__c> primaryEbsAddresses = GC_CVA_CreateQuoteController.getPrimaryEBSAddresses(customers[0].Id, contexts);
        Test.stopTest();
        Assert.isNotNull(primaryEbsAddresses.get(SHIP_TO));
        Assert.isNotNull(primaryEbsAddresses.get(BILL_TO));
        Assert.isNotNull(primaryEbsAddresses.get(INSTALL_AT));
        Assert.areEqual(primaryEbsAddresses.get(SHIP_TO).Id, primaryEbsAddresses.get(INSTALL_AT).Id);
    }

    @IsTest
    static void testGetQuoteStepperItems(){
        GC_CVA_CreateQuoteController.QuoteStepsWrapper wrapper;
        User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
        List<GC_CVA_QuoteStepperStep__mdt> steps = GC_CVA_QuoteStepperStep__mdt.getAll().values();
        List<GC_CVA_QuoteStepperSection__mdt> sections = GC_CVA_QuoteStepperSection__mdt.getAll().values();
        System.runAs(testDealer){
            Test.startTest();
            wrapper = GC_CVA_CreateQuoteController.getQuoteStepperItems();
            Test.stopTest();
        }
        Assert.isNotNull(wrapper);
        Assert.isNotNull(wrapper.steps);
        Assert.isNotNull(wrapper.sections);
        Assert.areEqual(wrapper.steps.size(), steps.size());
        Assert.areEqual(wrapper.sections.size(), sections.size());
       GC_CVA_CreateQuoteController.DocusignDoc docs = new GC_CVA_CreateQuoteController.DocusignDoc();
    }
    
}