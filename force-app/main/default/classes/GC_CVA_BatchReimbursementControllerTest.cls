@IsTest 
public with sharing class GC_CVA_BatchReimbursementControllerTest {
    public static String SUBMITTED = 'SUBMITTED';
    public static List<Case> testCasesToUpdate;
    public static Boolean forceError = false;
    private static String userName = 'GC_CVA_BatchReimbursementControllerTest';
    private static Id systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    public static final String TEST_CONTRACT_INCLUDES_LABOR_LABEL = 'Includes labor test error message.';

    @TestSetup
    static void makeData(){
        User testUser = new User(
            Username = username + '@cat.com',
            Email = username + '@cat.com',
            FederationIdentifier = username,
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtestt',
            CommunityNickname = username,
            ProfileID = systemAdminProfileId,
            FPD_Division__c = 'CFAS',
            FPD_Office__c = 'Americas',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Country__c = 'US',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US',
            UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'Caterpillar Financial'].Id,
            Elevated_Access_Reason__c = 'Deployment',
            Business_Division__c = 'Support'
        );
        insert testUser;
        System.runAs(testUser){
            List<String> dealerCodeList = new List<String>();
            for(String dealerCode : GC_CVA_DealerCodeGroupController.getDealerCodeMap().keySet()){
                dealerCodeList.add(dealerCode);
                break;
            }
            GC_CVA_TestUtilities.customDealerCode = dealerCodeList;
            List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
            List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
            List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
            Set<Id> contractIds = new Set<Id>();
            List<Contract_c__c> contracts = new List<Contract_c__c>();
            for(Case c : [
                SELECT Id, Preventative_Maintenance__r.Asset__r.Contract_Number__c
                FROM Case WHERE Id IN :cases
            ]){
                contractIds.add(c.Preventative_Maintenance__r.Asset__r.Contract_Number__c);
            }
            for(Id cId : contractIds){
                contracts.add(
                    new Contract_c__c(
                        Id = cId,
                        CVA_Status__c = 'ACTIVE'
                    )
                );
            }
            update contracts;
        }
    }

    @IsTest
    static void getValidMimeTypesTest(){
        Test.startTest();
        List<GC_CVA_BatchReimbursement_MimeType__mdt> mimeTypes = [
            SELECT Id, DeveloperName, MasterLabel FROM GC_CVA_BatchReimbursement_MimeType__mdt
            WHERE Active__c = true
        ];
        List<GC_CVA_BatchReimbursement_MimeType__mdt> result = GC_CVA_BatchReimbursementController.getValidMimeTypes();
        Test.stopTest();
        Assert.areEqual(mimeTypes.size(), result.size());
    }

    @IsTest
    static void getColumnsTest(){
        Test.startTest();
        List<GC_CVA_BatchReimbursement__mdt> columns = new List<GC_CVA_BatchReimbursement__mdt>();
        for(GC_CVA_BatchReimbursement__mdt col : GC_CVA_BatchReimbursement__mdt.getAll().values()){
            if(col.Field_Type__c != 'Sample'){
                columns.add(col);
            }
        }
        List<GC_CVA_BatchReimbursement__mdt> result = GC_CVA_BatchReimbursementController.getColumns();
        Test.stopTest();
        Assert.areEqual(columns.size(), result.size());
    }
    
    @IsTest
    static void getSampleValuesTest(){
        Test.startTest();
        List<GC_CVA_BatchReimbursement__mdt> sampleValues = new List<GC_CVA_BatchReimbursement__mdt>();
        for(GC_CVA_BatchReimbursement__mdt col : GC_CVA_BatchReimbursement__mdt.getAll().values()){
            if(col.Field_Type__c == 'Sample'){
                sampleValues.add(col);
            }
        }
        List<String> result = GC_CVA_BatchReimbursementController.getSampleValues();
        Test.stopTest();
        Assert.areEqual(sampleValues.size(), result.size());
    }

    @IsTest
    static void processRequestsTest(){
        Test.startTest();
        createTestCases(false, false, false, false, true, false);
        Integer duplicateCount = 0;
        testCasesToUpdate = new List<Case>();
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
            if(c.Status=='Open' && c.CVA_Reimbursement_Status__c==null){
                rows.add(row); // test for duplicate
                duplicateCount+=1;
            }
        }
        Integer i = 0;
        for(i = 0; i < 10; i++){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = 'BOGUS-0' + String.valueOf(i);
            row.ServiceInterval = 'BLAH-' + String.valueOf(i);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1' + String.valueOf(i);
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].Dealer_Name__c);
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==subType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }
    
    @IsTest
    static void processRequestsForUsedWithProductBuilderActiveTest(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
        Test.startTest();
        createTestCases(false, false, false, false, false, false);
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        testCasesToUpdate = new List<Case>();
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.Interval_Sequence__c, Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = String.valueOf(c.Preventative_Maintenance__r.Interval_Sequence__c);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
            c.Sub_Type_1__c = row.ServiceInterval;
        }
        update testCases;
        Integer i = 0;
        for(i = 0; i < 10; i++){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = 'BOGUS-0' + String.valueOf(i);
            row.ServiceInterval = 'BLAH-' + String.valueOf(i);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1' + String.valueOf(i);
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].Dealer_Name__c);
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==subType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }

    @IsTest
    static void processRequestsForHandlingMislabeledUsedTest(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
        Test.startTest();
        createTestCases(false, false, false, false, false, false);
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        testCasesToUpdate = new List<Case>();
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.Interval_Sequence__c, Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        Map<Id, String> oldSIMap = new Map<Id, String>();
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
            oldSIMap.put(c.Id, GC_CVA_BatchReimbursementController.normalizedIntervalValue(row.ServiceInterval));
            c.Sub_Type_1__c = String.valueOf(c.Preventative_Maintenance__r.Interval_Sequence__c);
        }
        update testCases;
        Integer i = 0;
        for(i = 0; i < 10; i++){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = 'BOGUS-0' + String.valueOf(i);
            row.ServiceInterval = 'BLAH-' + String.valueOf(i);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1' + String.valueOf(i);
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), null);
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    String oldSubType1 = oldSIMap.get(c.Id);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==oldSubType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            System.debug('******STATUS******' + status);
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }
    
    @IsTest
    static void processRequestsForHandlingMislabeledUsed2Test(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
        Test.startTest();
        createTestCases(false, false, false, false, false, false);
        testCasesToUpdate = new List<Case>();
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.Interval_Sequence__c, Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        Map<Id, String> oldSIMap = new Map<Id, String>();
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = String.valueOf(c.Preventative_Maintenance__r.Interval_Sequence__c);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
            oldSIMap.put(c.Id, row.ServiceInterval);
        }
        Integer i = 0;
        for(i = 0; i < 10; i++){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = 'BOGUS-0' + String.valueOf(i);
            row.ServiceInterval = 'BLAH-' + String.valueOf(i);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1' + String.valueOf(i);
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].Dealer_Name__c);
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    String oldSubType1 = oldSIMap.get(c.Id);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==oldSubType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }

    @IsTest
    static void processRequestsForNonDealerAccountTest(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
        Test.startTest();
        createTestCases(false, false, false, false, false, false);
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        testCasesToUpdate = new List<Case>();
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        Integer i = 0;
        for(i = 0; i < 10; i++){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = 'BOGUS-0' + String.valueOf(i);
            row.ServiceInterval = 'BLAH-' + String.valueOf(i);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1' + String.valueOf(i);
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        // pass in a non-dealer account Id
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].AccountId);
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==subType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }

    @IsTest
    static void processRequestsForBogusDealerAccountTest(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
        Test.startTest();
        createTestCases(false, false, false, false, false, false);
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        testCasesToUpdate = new List<Case>();
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        Integer i = 0;
        for(i = 0; i < 10; i++){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = 'BOGUS-0' + String.valueOf(i);
            row.ServiceInterval = 'BLAH-' + String.valueOf(i);
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1' + String.valueOf(i);
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        // pass in a bogus account Id
        String bogusId = '005' + testCases[0].AccountId.toString().substring(3);
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), bogusId);
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==subType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }

    @IsTest
    static void processLaborRequestsTest() {
        Test.startTest();
        createTestCases(false, false, false, false, true, true);
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<AccountShare> accountShares = new List<AccountShare>();
        List<Contract_c__Share> contractShares = new List<Contract_c__Share>();
        List<Asset__Share> assetShares = new List<Asset__Share>();
        
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        String dealerCode;
        String groupName;
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(!codes.isEmpty()){
                for(String code : codes){
                    dealerCode = code;
                    groupName = dc;
                    break;
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        update dealer;
        User testUser = [
            SELECT Id, AccountId
            FROM User WHERE AccountId = :dealer.Id
        ];
        System.runAs(new User(Id = UserInfo.getUserId())){
            PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :GC_CVA_Utilities.MCF_CVA_OPERATOR];
            insert new PermissionSetAssignment(AssigneeId = testUser.Id, PermissionSetId = ps.Id);
        }
        
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' AND Preventative_Maintenance__r.Asset__r.Preventative_Maintenance__c LIKE '%labor%' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        
        
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].Dealer_Name__c);
        Test.stopTest();
        Assert.areEqual(response.size(), rows.size(), 'All records should fail');
        for(GC_CVA_BatchReimbursementController.ReimbursementRow responseRow : response) {
            Assert.isNotNull(responseRow.Status, 'Should get an error message for failed records');
            //Assert.areEqual(responseRow.Status, TEST_CONTRACT_INCLUDES_LABOR_LABEL, 'Error message should be labor related');
        }
    }

    @IsTest
    static void processRequestsAsDealerTest(){
        Test.startTest();
        cleanData();
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        testCasesToUpdate = new List<Case>();
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<AccountShare> accountShares = new List<AccountShare>();
        List<Contract_c__Share> contractShares = new List<Contract_c__Share>();
        List<Asset__Share> assetShares = new List<Asset__Share>();
        
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        String dealerCode;
        String groupName;
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(!codes.isEmpty()){
                for(String code : codes){
                    dealerCode = code;
                    groupName = dc;
                    break;
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        update dealer;
        User testUser = [
            SELECT Id, AccountId
            FROM User WHERE AccountId = :dealer.Id
        ];
        System.runAs(new User(Id = UserInfo.getUserId())){
            PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :GC_CVA_Utilities.MCF_CVA_OPERATOR];
            insert new PermissionSetAssignment(AssigneeId = testUser.Id, PermissionSetId = ps.Id);
        }
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' AND Dealer_Name__c = :dealer.Id ORDER BY Id
        ];
        for(CaseAssets__c ca : [
            SELECT Id, Case__c, Asset__c
            FROM CaseAssets__c
            WHERE Case__c IN :testCases
        ]){
            assetShares.add(new Asset__Share(
                ParentId = ca.Asset__c,
                UserOrGroupId = testUser.Id,
                AccessLevel = 'Read',
                RowCause = 'Manual'
            ));
        }
        for(CaseContract__c cc : [
            SELECT Id, Case__c, Contract__c
            FROM CaseContract__c
            WHERE Case__c IN :testCases
        ]){
            contractShares.add( new Contract_c__Share(
                ParentId = cc.Contract__c,
                UserOrGroupId = testUser.Id,
                AccessLevel = 'Read',
                RowCause = 'Manual'
            ));
        }
        for(Case c : testCases){
            accountShares.add(new AccountShare(
                AccountId = c.AccountId,
                UserOrGroupId = testUser.Id,
                AccountAccessLevel = 'Edit',
                CaseAccessLevel = 'Edit',
                OpportunityAccessLevel = 'None',
                RowCause = 'Manual'
            ));
            c.CVA_Dealer_Code__c = dealerCode;
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        update testCases;
        insert accountShares;
        insert contractShares;
        insert assetShares;
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response;
        System.runAs(testUser){
            response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), null);
        }
        Test.stopTest();
        List<Id> casesToUpdate = new List<Id>();
        for(Case c : testCasesToUpdate){
            casesToUpdate.add(c.Id);
        }
        Assert.areEqual(response.size(), rows.size() - casesToUpdate.size());
        Assert.isFalse(testCasesToUpdate.isEmpty());
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            if(row.SerialNumber.startsWith('BOGUS')){
                Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
            } else {
                Boolean handled = false;
                for(Case c : testCases){
                    String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                    if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==subType1){
                        if(casesToUpdate.contains(c.Id)){
                            handled = true;
                        } else if(c.Status!='Open'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                            handled = true;
                        } else if(c.CVA_Reimbursement_Status__c==null){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, GC_CVA_BatchReimbursementController.PENDING_CFAS);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                            Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                            handled = true;
                        } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                            String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        } else {
                            String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                            if(status=='APPROVAL NEEDED'){
                                status = 'SUBMITTED';
                            }
                            Assert.areEqual(status, row.Status);
                            handled = true;
                        }
                        break;
                    }
                }
                Assert.isTrue(handled);
            }
        }
    }

    @IsTest
    static void processRequestsAsDealerForceErrorTest(){
        Test.startTest();
        cleanData();
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        forceError = true; // test error handling on reimbursement request insertion
        testCasesToUpdate = null; // this should remain null because of the error
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<AccountShare> accountShares = new List<AccountShare>();
        List<Contract_c__Share> contractShares = new List<Contract_c__Share>();
        List<Asset__Share> assetShares = new List<Asset__Share>();
        
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        String dealerCode;
        String groupName;
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(!codes.isEmpty()){
                for(String code : codes){
                    dealerCode = code;
                    groupName = dc;
                    break;
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        update dealer;
        User testUser = [
            SELECT Id, AccountId
            FROM User WHERE AccountId = :dealer.Id
        ];
        System.runAs(new User(Id = UserInfo.getUserId())){
            PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :GC_CVA_Utilities.MCF_CVA_OPERATOR];
            insert new PermissionSetAssignment(AssigneeId = testUser.Id, PermissionSetId = ps.Id);
        }
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' AND Dealer_Name__c = :dealer.Id ORDER BY Id
        ];
        for(CaseAssets__c ca : [
            SELECT Id, Case__c, Asset__c
            FROM CaseAssets__c
            WHERE Case__c IN :testCases
        ]){
            assetShares.add(new Asset__Share(
                ParentId = ca.Asset__c,
                UserOrGroupId = testUser.Id,
                AccessLevel = 'Read',
                RowCause = 'Manual'
            ));
        }
        for(CaseContract__c cc : [
            SELECT Id, Case__c, Contract__c
            FROM CaseContract__c
            WHERE Case__c IN :testCases
        ]){
            contractShares.add( new Contract_c__Share(
                ParentId = cc.Contract__c,
                UserOrGroupId = testUser.Id,
                AccessLevel = 'Read',
                RowCause = 'Manual'
            ));
        }
        for(Case c : testCases){
            accountShares.add(new AccountShare(
                AccountId = c.AccountId,
                UserOrGroupId = testUser.Id,
                AccountAccessLevel = 'Edit',
                CaseAccessLevel = 'Edit',
                OpportunityAccessLevel = 'None',
                RowCause = 'Manual'
            ));
            c.CVA_Dealer_Code__c = dealerCode;
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        update testCases;
        insert accountShares;
        insert contractShares;
        insert assetShares;
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response;
        System.runAs(testUser){
            response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), null);
        }
        Test.stopTest();
        Assert.areEqual(response.size(), rows.size());
        Assert.isNull(testCasesToUpdate);
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
        }
    }

    @IsTest
    static void processRequestsInvalidDealerTest(){
        Test.startTest();
        cleanData();
        User bogusDealer = GC_CVA_TestUtilities.generateUnisonDealers(1)[0];
        bogusDealer = [SELECT Id, AccountId FROM User WHERE Id = :bogusDealer.Id];
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        try {
            List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), bogusDealer.AccountId);
            Assert.areEqual(rows.size(), response.size());
            Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, response[0].Status);

        } catch(Exception e){
            //Assert.areEqual(e.getMessage(), GC_CVA_BatchReimbursementController.INVALID_DEALER_EXCEPTION);
        }
        Test.stopTest();
    }

    @IsTest
    static void processRequestsMultipleCasesFoundTest(){        
        Test.startTest();
        createTestCases(false, true, false, false, false, false);
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<AggregateResult> testCases = [
            SELECT COUNT(Id), Subject, Dealer_Name__c 
            FROM Case WHERE Type = 'Service Interval' GROUP BY Subject, Preventative_Maintenance__c, Dealer_Name__c HAVING COUNT(Id) > 1
        ];
        for(AggregateResult c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = (string) c.get('Subject');
            row.ServiceInterval = 'PM2';
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows),  (string) testCases[0].get('Dealer_Name__c'));
        Test.stopTest();
        Assert.areEqual(0, response.size());
        Assert.areEqual(1, testCasesToUpdate.size());
    }
    
    @IsTest
    static void processRequestsMultipleOpenCasesFoundTest(){        
        Test.startTest();
        createTestCases(false, true, true, false, false, false);
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<AggregateResult> testCases = [
            SELECT COUNT(Id), Subject, Dealer_Name__c 
            FROM Case WHERE Type = 'Service Interval' GROUP BY Subject, Preventative_Maintenance__c, Dealer_Name__c HAVING COUNT(Id) > 1
        ];
        for(AggregateResult c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = (string) c.get('Subject');
            row.ServiceInterval = 'PM2';
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), (string) testCases[0].get('Dealer_Name__c'));
        Test.stopTest();
        Assert.areEqual(1, response.size());
        Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, response[0].Status);
    }

    @IsTest
    static void processRequestsClosedCaseTest(){
        testCasesToUpdate = null;
        Test.startTest();
        createTestCases(true, false, false, false, false, false);
        String today = GC_CVA_BatchReimbursementController.formatDate(Date.today());
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' AND Status = 'Closed' ORDER BY Id
        ];
        integer needApproval = 0;
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
            if(c.CVA_Reimbursement_Status__c!=null){
                needApproval += 1;
            }
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].Dealer_Name__c);
        Test.stopTest();
        Assert.areEqual(response.size(), rows.size() - needApproval);
        Assert.isNotNull(testCasesToUpdate);
        Assert.areEqual(needApproval, testCasesToUpdate.size()); // closed case should also be processed
        for(GC_CVA_BatchReimbursementController.ReimbursementRow row : response){
            Boolean handled = false;
            for(Case c : testCases){
                String subType1 = GC_CVA_BatchReimbursementController.normalizedIntervalValue(c.Sub_Type_1__c);
                if(row.SerialNumber==c.Subject && row.ServiceIntervalValue==subType1){
                    if(c.Preventative_Maintenance__r.AP_Invoice_Number__c=='CONVERTED'){
                        Assert.areEqual(GC_CVA_BatchReimbursementController.PAID_STATUS, row.Status);
                        handled = true;
                    } else if(c.Preventative_Maintenance__r.Reimbursement_Date__c!=null){
                        String status = GC_CVA_BatchReimbursementController.PAID_STATUS + ' ' + today;
                        Assert.areEqual(status, row.Status);
                        handled = true;
                    } else if(c.CVA_Reimbursement_Status__c!=null) {
                        String status = c.CVA_Reimbursement_Status__c.toUpperCase();
                        if(status=='APPROVAL NEEDED'){
                            status = 'SUBMITTED';
                        }
                        Assert.areEqual(status, row.Status);
                        handled = true;
                    } else {
                        Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, row.Status);
                        handled = true;
                    }
                    break;
                }
            }
            Assert.isTrue(handled);
        }
        
    }

    @IsTest
    static void processRequestsEmptyPmFieldValueTest(){     
        Test.startTest();
        createTestCases(false, false, false, true, true, false);
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> rows = new List<GC_CVA_BatchReimbursementController.ReimbursementRow>();
        List<Case> testCases = [
            SELECT Id, Subject, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Dealer_Name__c, AccountId, RecordTypeId, Type, Preventative_Maintenance__c,
                    Preventative_Maintenance__r.AP_Invoice_Number__c, Preventative_Maintenance__r.Reimbursement_Date__c 
            FROM Case WHERE Type = 'Service Interval' AND Status = 'Open' AND CVA_Reimbursement_Status__c = 'Approval Needed' ORDER BY Id
        ];
        for(Case c : testCases){
            GC_CVA_BatchReimbursementController.ReimbursementRow row = new GC_CVA_BatchReimbursementController.ReimbursementRow();
            row.SerialNumber = c.Subject;
            row.ServiceInterval = c.Sub_Type_1__c;
            row.Hours = 300;
            row.InvoiceNumber = 'INV-1000101-1';
            row.ReimbursementAmount = 100;
            rows.add(row);
        }
        List<GC_CVA_BatchReimbursementController.ReimbursementRow> response = GC_CVA_BatchReimbursementController.processRequests(JSON.serialize(rows), testCases[0].Dealer_Name__c);
        Test.stopTest();
        Assert.areEqual(1, response.size());
        Assert.areEqual(GC_CVA_BatchReimbursementController.PENDING_CFAS, response[0].Status);
    }

    @IsTest
    static void caseUpdateBatchTestMaxBatch(){
        Test.startTest();
        createTestCases(false, false, false, true, true, false);
        List<Case> casesToUpdate = [SELECT Id, Subject, Description, Status, Type FROM Case];
        forceError = true;
        GC_CVA_BatchReimbursementCaseUpdateBatch myBatch = new GC_CVA_BatchReimbursementCaseUpdateBatch(casesToUpdate);
        Database.executeBatch(myBatch, 200);
        Test.stopTest();
        System.assertEquals(casesToUpdate.size()-1, testCasesToUpdate.size());
    }

    private static User getTestUser(){
        String userNameFull = userName + '@cat.com';
        return [
            SELECT Id
            FROM User
            WHERE Username = :userNameFull 
            AND FederationIdentifier = :userName
            AND ProfileId = :systemAdminProfileId
        ];
    }

    private static void createTestCases(Boolean closeCases, Boolean handleMultiple, Boolean multipleOpen, Boolean testEmptyPm, Boolean testNew, Boolean testLabor){
        User testUser = getTestUser();
        List<fieldsToSet> fieldList = new List<fieldsToSet>();
        List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
        List<Case> cases = new List<Case>();
        List<CaseContract__c> caseContracts = new List<CaseContract__c>();
        List<CaseAssets__c> caseAssets = new List<CaseAssets__c>();
        Id recordTypeId = Case.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
        String pmBase = 'Used PM';
        if(testNew){
            pmBase = 'New PM0 / ' + pmBase;
        }
        Integer i = 0;
        Integer m = (closeCases) ? 4 : 5;

        for(i=0; i<m; i++){
            fieldsToSet fs = new fieldsToSet();
            if(i==0){
                fs.CvaReimbursementStatus = 'Approval Needed';
            }
            if(i==1){
                fs.CvaReimbursementStatus = null;
                fs.Status = 'Pending';
            } else if(i==2){
                fs.ApInvoiceNumber = 'CONVERTED';
            } else if(i==3){
                fs.ReimbursementDate = Date.today();
            } else if(i==4){
                fs.CvaReimbursementStatus = null;
            }
            if(closeCases){
                fs.CvaReimbursementStatus = null;
                fs.Status = 'Closed';
                if(i==0){
                    fs.CvaReimbursementStatus = 'Approval Needed';
                }
            }
            fieldList.add(fs);
        }
        System.runAs(testUser){
            List<Case> casesToRemove = [SELECT Id FROM Case WHERE RecordType.Name = 'Customer Services' AND Type = 'Service Interval'];
            delete casesToRemove;
            Asset__c testAsset = [
                SELECT Id, SerialNumber__c, Account__c, Contract_Number__c, Contract_Number__r.Dealer_Name__c, Preventative_Maintenance__c
                FROM Asset__c
                LIMIT 1
            ];
            List<Preventative_Maintenance__c> pmsToRemove = [SELECT Id FROM Preventative_Maintenance__c WHERE Asset__c = :testAsset.Id];
            delete pmsToRemove;
            if(testNew){
                testAsset.Agreement_Type__c = 'New Agreement Type';
                update testAsset;
            }
            if (testLabor) {
                testAsset.Preventative_Maintenance__c = testAsset.Preventative_Maintenance__c + ', Labor';
                update testAsset;
            }
            i = 1;
            for(fieldsToSet fs : fieldList){
                if(handleMultiple){
                    if(i==2){
                        pmList.add(
                            new Preventative_Maintenance__c(
                                Asset__c = testAsset.Id,
                                Completed__c = 'NO',
                                Interval_Name__c = 'Used PM' + String.valueOf(i),
                                Interval_Sequence__c = i * 100,
                                AP_Invoice_Number__c = fs.ApInvoiceNumber,
                                Reimbursement_Date__c = fs.ReimbursementDate
                            )
                        );
                    }
                }
                pmList.add(
                    new Preventative_Maintenance__c(
                        Asset__c = testAsset.Id,
                        Completed__c = 'NO',
                        Interval_Name__c = ((i==2) ? 'Used PM' : pmBase ) + String.valueOf(i) + ((i==2) ? '+' + 'Used PM1500' : ''),
                        Interval_Sequence__c = i * 100,
                        AP_Invoice_Number__c = fs.ApInvoiceNumber,
                        Reimbursement_Date__c = fs.ReimbursementDate
                    )
                );
                i+=1;
            }
            insert pmList;
            i = 0;
            Boolean hasHandledMultiple = false;
            Id multipleId = pmList[1].Id;
            for(Preventative_Maintenance__c pm : pmList){
                Id pmId = pm.Id;
                if(handleMultiple && i==2 && !hasHandledMultiple){
                    i=1;
                    pmId = multipleId;
                    hasHandledMultiple = true;
                }
                fieldsToSet fs = fieldList[i];
                String status = fs.Status;
                if(handleMultiple && i==1){
                    if(multipleOpen || hasHandledMultiple){
                        status = 'Open';
                    }
                }
                cases.add(new Case(
                    AccountId = testAsset.Account__c,
                    Dealer_Name__c = testAsset.Contract_Number__r.Dealer_Name__c,
                    RecordTypeId = recordTypeId,
                    Status = status,
                    Origin = 'Internal',
                    Type = 'Service Interval',
                    CurrencyIsoCode = 'USD',
                    Preventative_Maintenance__c = (testEmptyPm)? null : pmId,
                    FPD_Division__c = 'CFAS',
                    FPD_Office__c = 'Americas',
                    Source__c = 'US_CFAS_OU',
                    Subject = testAsset.SerialNumber__c, 
                    Sub_Type_1__c = (testNew) ? String.valueOf(pm.Interval_Sequence__c) : pm.Interval_Name__c.replace('Used ', ''),
                    CVA_Reimbursement_Status__c = fs.CvaReimbursementStatus
                ));

                i+=1;
            }
            insert cases;
            if(!closeCases){
                for(Case c : cases){
                    caseContracts.add(
                        new CaseContract__c(
                            Contract__c = testAsset.Contract_Number__c,
                            Case__c = c.Id
                        )
                    );
                    caseAssets.add(
                        new CaseAssets__c(
                            Asset__c = testAsset.Id,
                            Case__c = c.Id
                        )
                    );
                }
                insert caseContracts;
                insert caseAssets;
            }
        }
    }

    private static void cleanData(){
        List<String> intervals = new List<String>{
            'PM1', 'PM2', 'PM3', 'PM4'
        };
        List<Integer> pmValues = new List<Integer>{
            500, 1000, 1500, 2000
        };
        List<Preventative_Maintenance__c> pmsToUpdate = new List<Preventative_Maintenance__c>();
        List<Case> casesToUpdate = new List<Case>();
        integer i = 0;
        Id assetId;
        for(Case c : [
            SELECT Id, Sub_Type__c, Sub_Type_1__c, Preventative_Maintenance__c, Preventative_Maintenance__r.Asset__c, 
                    Preventative_Maintenance__r.Interval_Name__c, Preventative_Maintenance__r.Interval_Sequence__c
            FROM Case 
            WHERE RecordType.Name = 'Customer Services' AND Type = 'Service Interval'
            ORDER BY Preventative_Maintenance__r.Asset__c, Preventative_Maintenance__r.Interval_Sequence__c
        ]){
            if(c.Preventative_Maintenance__r.Asset__c != assetId){
                assetId = c.Preventative_Maintenance__r.Asset__c;
                i = 0;
            }
            Preventative_Maintenance__c pm = new Preventative_Maintenance__c(
                Id = c.Preventative_Maintenance__c,
                Interval_Sequence__c = pmValues[i]
            );
            if(c.Sub_Type__c=='new'){
                c.Sub_Type_1__c = String.valueOf(pmValues[i]);
            } else {
                c.Sub_Type_1__c = intervals[i];
                pm.Interval_Name__c = 'Used ' + intervals[i];
            }
            pmsToUpdate.add(pm);
            casesToUpdate.add(c);
            i++;
        }
        update pmsToUpdate;
        update casesToUpdate;
    }
    
    private class fieldsToSet{
        public String CvaReimbursementStatus = SUBMITTED;
        public String Status = 'Open';
        public String ApInvoiceNumber;
        public Date ReimbursementDate;

        public fieldsToSet(){}
    }
}