@isTest
public with sharing class GC_CVA_PartDetailsController_Test {

    @TestSetup
    static void makeData(){
        GC_CVA_TestUtilities.TestCVAData testdata = GC_CVA_TestUtilities.generateServiceIntervalTestData();
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testdata.dealers[0].Id);
    }

    @isTest
    static void testRequestTransfer(){
        Case testCase = [
            SELECT Id, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User testUser = [
            SELECT Id
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        Test.startTest();
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        CaseShare cs = new CaseShare(
            CaseId = testCase.Id,
            UserOrGroupId = testUser.Id,
            CaseAccessLevel = 'Read',
            RowCause = 'Manual'
        );
        insert cs;
        String response;
        System.runAs(testUser){
            response = GC_CVA_PartDetailsController.createCaseForRequestTransfer('test', testCase.Id);
        }
        Test.stopTest();
        Assert.areEqual('success', response.toLowerCase());
    }

    @IsTest
    static void testRequestAddressChange(){
        Case testCase = [
            SELECT Id, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User testUser = [
            SELECT Id
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        User testDealer = [
            SELECT Id, AccountId, ContactId 
            FROM User 
            WHERE UserName LIKE 'testDealer%@fpd.cat.com'
            LIMIT 1
        ];
        
        Id dealerId = testDealer.AccountId;


        Test.startTest();
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        CaseShare cs = new CaseShare(
            CaseId = testCase.Id,
            UserOrGroupId = testUser.Id,
            CaseAccessLevel = 'Read',
            RowCause = 'Manual'
        );
        insert cs;
        String response;
        System.runAs(testUser){
            response = GC_CVA_PartDetailsController.createCaseForAddressChangeRequest('test', testCase.Id,dealerId);
        }
        Test.stopTest();
        Assert.areEqual('success', response.toLowerCase());
    }

    @IsTest
    static void testRequestContactChange(){
        Case testCase = [
            SELECT Id, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User testUser = [
            SELECT Id
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        Test.startTest();
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        CaseShare cs = new CaseShare(
            CaseId = testCase.Id,
            UserOrGroupId = testUser.Id,
            CaseAccessLevel = 'Read',
            RowCause = 'Manual'
        );
        insert cs;
        String response;
        System.runAs(testUser){
            response = GC_CVA_PartDetailsController.createCaseForAddContact('test', testCase.Id);
        }
        Test.stopTest();
        Assert.areEqual('success', response.toLowerCase());
    }

    @IsTest
    static void testPartDetails(){
        Case testCaseId = [
            SELECT Id, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        Test.startTest();
         CaseAssets__c testCase = [SELECT Id, Asset__r.Contract_Number__c, Case__c FROM CaseAssets__c WHERE Case__c = :testCaseId.Id LIMIT 1];
        GC_CVA_PartDetailsController.PartDetails results = GC_CVA_PartDetailsController.getPartDetails(testCase.id);
        //Assert.areNotEqual(null, results.detail);
        //Assert.isFalse(results.isTransferredCase);
        Test.stopTest();
    }

    @IsTest
    static void testRequestExtension() {
        Test.startTest();
        Case testCase = new Case();
        List<GC_CVA_PartDetailsController.PLEntry> reasonsList = GC_CVA_PartDetailsController.getExtensionPickListValues();
        testcase.CVA_Interval_Expiration_Date__c = Date.today(); 
        testcase.Detailed_Reason_for_Interval_Extension__c = 'test';
        insert testCase;
        GC_CVA_PartDetailsController.ExtensionRequestObj returnObj = GC_CVA_PartDetailsController.requestExtension(reasonsList[0].value, testCase.Id, 'test');
        Test.stopTest();
        Assert.isTrue(returnObj.Extended);
    }

    @IsTest
    static void testShowAccountsForAccordion(){
        Test.startTest();
        Case testCase = [
            SELECT Id, AccountId, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        List<Contact> contacts = new List<Contact>();
        for(Integer i=0; i<6; i++){
            contacts.add(
                new Contact(
                    AccountId = testCase.AccountId,
                    FirstName = 'Test',
                    LastName = 'Contact' + String.valueOf(i),
                    Email = 'test.contact' + ((i==1) ? '0' : String.valueOf(i)) + '@test.com',
                    Phone = (i==0) ? '' : '701-555-4321',
                    MobilePhone = (i==0) ? '' : '701-555-6789',
                    Contact_Type__c = 'CVA Contact',
                    Role__c = 'Other'
                )
            );
        }
        insert contacts;
        contacts = GC_CVA_PartDetailsController.showAccountsForAccordion(testCase.Id);
        Assert.areEqual(3, contacts.size());
    }

    @IsTest
    static void testShowAssetForAccordion(){
        Case testCase = [
            SELECT Id, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        Test.startTest();
        List<Asset__c> results = GC_CVA_PartDetailsController.showAssetForAccordion(testCase.Id);
        Test.stopTest();
        Assert.areEqual(false, results.isEmpty());
    }

    @IsTest
    static void testSaveDealerComment(){
        Case testCase = [
            SELECT Id, Dealer_Name__c, AccountId
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User dealer = [
            SELECT Id, AccountId
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        CaseShare sharing = new CaseShare();
        sharing.CaseId = testCase.Id;
        sharing.UserOrGroupId = dealer.Id;
        sharing.CaseAccessLevel = 'Edit';
        Database.insert(sharing, false);
        

        List<Public_Note__c> result1;
        List<Public_Note__c> result2;
        system.debug('test case dealer Id: ' + testCase.Dealer_Name__c);
        system.debug('test account Id: ' + testCase.AccountId);
        system.debug('dealer account Id: ' + dealer.AccountId);
        Test.startTest();
        System.runAs(dealer){
            result1 = GC_CVA_PartDetailsController.saveDealerComment(testCase.Id, 'This is a test');
            result2 = GC_CVA_PartDetailsController.saveDealerComment(testCase.Id, null);
        }
        Assert.areEqual(1, result1.size());
        Assert.areEqual(1, result2.size());
        Assert.areEqual(result1[0].Id, result2[0].Id);
        Test.stopTest();
    }
    
    @isTest
    public static void testCreateReimbursementRequestStandard() {
        Case testCase = [
            SELECT Id, Dealer_Name__c, Preventative_Maintenance__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User testUser = [
            SELECT Id
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        Test.startTest();
        update new Preventative_Maintenance__c(Id=testCase.Preventative_Maintenance__c, Cost__c = 100.10);
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        String result = GC_CVA_PartDetailsController.createReimbursementRequest('123', '12', false, false, '100.10', testCase.Id);
        Test.stopTest();
        Assert.areEqual('Success', result);
    }
    
    @isTest
    public static void testCreateReimbursementRequestException() {
        Case testCase = [
            SELECT Id, Dealer_Name__c, Preventative_Maintenance__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User testUser = [
            SELECT Id
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        Test.startTest();
        update new Preventative_Maintenance__c(Id=testCase.Preventative_Maintenance__c, Cost__c = 100.10);
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        String result = GC_CVA_PartDetailsController.createReimbursementRequest('123', '12', false, true, '102.10', testCase.Id);
        Test.stopTest();
        testCase = [SELECT Id, CVA_Reimbursement_Status__c FROM Case WHERE Id = :testCase.Id];
        Assert.areEqual('Success', result);
        Assert.areEqual('Submitted', testCase.CVA_Reimbursement_Status__c);
    }

    @isTest
    public static void testCreateReimbursementRequestApprovalNeeded() {
        Case testCase = [
            SELECT Id, Dealer_Name__c, Preventative_Maintenance__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ];
        User testUser = [
            SELECT Id
            FROM User
            WHERE AccountId = :testCase.Dealer_Name__c
            LIMIT 1
        ];
        Test.startTest();
        update new Preventative_Maintenance__c(Id=testCase.Preventative_Maintenance__c, Cost__c = 100.10);
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        String result = GC_CVA_PartDetailsController.createReimbursementRequest('123', '12', false, true, '120.10', testCase.Id);
        Test.stopTest();
        testCase = [SELECT Id, CVA_Reimbursement_Status__c FROM Case WHERE Id = :testCase.Id];
        Assert.areEqual('Success', result);
        Assert.areEqual('Approval Needed', testCase.CVA_Reimbursement_Status__c);
    }

    @isTest
    public static void testUpdateCheckBox() {
        String testCaseId = [
            SELECT Id, Dealer_Name__c
            FROM Case
            WHERE Type = 'Service Interval'
            LIMIT 1
        ].Id;
        CaseAssets__c testCase = [SELECT Id, Asset__r.Contract_Number__c, Case__c FROM CaseAssets__c WHERE Case__c = :testCaseId LIMIT 1];
        String testContractId = testCase.Asset__r.Contract_Number__c;
        Test.startTest();
        Boolean result1 = GC_CVA_PartDetailsController.updateCheckBox(testContractId, true);
        CaseAssets__c caseResult1 = [SELECT Id, Asset__r.Contract_Number__r.Dealer_Labor__c FROM CaseAssets__c WHERE Id = :testCase.Id];
        Boolean result2 = GC_CVA_PartDetailsController.updateCheckBox(testContractId, false);
        CaseAssets__c caseResult2 = [SELECT Id, Asset__r.Contract_Number__r.Dealer_Labor__c FROM CaseAssets__c WHERE Id = :testCase.Id];
        Assert.isTrue(result1);
        Assert.isTrue(result2);
        Assert.isTrue(caseResult1.Asset__r.Contract_Number__r.Dealer_Labor__c);
        Assert.isFalse(caseResult2.Asset__r.Contract_Number__r.Dealer_Labor__c);
        Test.stopTest();
    }

    @isTest
    public static void testcheckDuplicateRequests() {
        Test.startTest();
        Case testcase= [SELECT Id FROM Case LIMIT 1];

        CVA_Reimbursement_Request__c testReimbursementRequest = new CVA_Reimbursement_Request__c();
        testReimbursementRequest.Case_ID__c= testcase.Id;
        insert testReimbursementRequest;

        Boolean result= GC_CVA_PartDetailsController.checkduplicateReimburseRequest(testcase.Id);
        Test.stopTest();
        Assert.isTrue(result);
    }

    @isTest
    public static void testcheckDuplicateRequestsFalse() {
        Test.startTest();
        Case testcase= [SELECT Id FROM Case LIMIT 1];
        Boolean result= GC_CVA_PartDetailsController.checkduplicateReimburseRequest(testcase.Id);
        Test.stopTest();
        Assert.isFalse(result);
    }

    @IsTest
    static void testUpdateToggle(){
        Case testCase = [SELECT Id, Fulfilled__c FROM Case LIMIT 1];
        Id caseId = testCase.Id;
        Boolean fulfilled = testCase.Fulfilled__c;
        Test.startTest();
        Boolean result = GC_CVA_PartDetailsController.updateToggle(caseId, ! fulfilled);
        Test.stopTest();
        Assert.isTrue(result);
        Assert.areNotEqual(fulfilled, [SELECT Id, Fulfilled__c FROM Case WHERE Id = :caseId LIMIT 1].Fulfilled__c);
    }
    
    @isTest
    public static void testGetContractDetails_Success() {
        Test.startTest();
        Contract_c__c testContract = new Contract_c__c();
        insert testContract;
        Contract_c__c result= GC_CVA_PartDetailsController.getContractDetails(testContract.Id); 
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Expected contract record to be returned');
        System.assertEquals(testContract.Id, result.Id, 'Returned contract ID should match');
    }
    
    @IsTest
    static void testGetContractDetails_InvalidId_ThrowsException() {
        Boolean exceptionThrown = false;
        String fakeId = 'a0A000000000001AAA';
        Test.startTest();
        try {  
            GC_CVA_PartDetailsController.getContractDetails(fakeId);
        } catch (GC_CVA_Utilities.GC_CVA_Exception ex) {
            exceptionThrown = true;
            System.assertEquals('Please provide a valid contract.', ex.getMessage());
        }
        Test.stopTest();  
        System.assert(exceptionThrown, 'Expected GC_CVA_Exception to be thrown for invalid ID');
    }
    
    private static void assertAccessDeniedThrown(String methodName, String recordJson, String Id) {
        Boolean exceptionThrown = false;     
        try {
            if (methodName == 'transfer') {
                GC_CVA_PartDetailsController.createCaseForRequestTransfer(recordJson, Id);
            } else if (methodName == 'addContact') {
                GC_CVA_PartDetailsController.createCaseForAddContact(recordJson, Id);
            } else if (methodName == 'partDetails') {
                GC_CVA_PartDetailsController.getPartDetails(Id);
            } else if (methodName == 'reimburseRequest') {
                GC_CVA_PartDetailsController.checkduplicateReimburseRequest(Id);
            } 
            
        } catch (AuraHandledException e) {
            exceptionThrown = true;          
        }        
        System.assert(exceptionThrown, 'Expected AuraHandledException was not thrown for method: ' + methodName);
    }
    
    private static void assertAccessDeniedThrown(String methodName, String Id, Boolean checked) {
        Boolean exceptionThrown = false;
        try {
            if (methodName == 'updateCheckBox') {
                GC_CVA_PartDetailsController.updateCheckBox(Id, checked);
            } else if (methodName == 'updateToggle') {
                GC_CVA_PartDetailsController.updateToggle(Id,checked);
            } 
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        System.assert(exceptionThrown, 'Expected AuraHandledException was not thrown for method: ' + methodName);
    }

    
    @IsTest
    static void testAllMethodsThrowAccessDenied(){
       Case testcase= [SELECT Id FROM Case LIMIT 1]; 
        String recordJson = JSON.serialize(testcase);
        String fakeId = '001000000000001';
        
        Test.startTest();
        assertAccessDeniedThrown('transfer',recordJson,fakeId);
        assertAccessDeniedThrown('addContact',recordJson,fakeId);
        assertAccessDeniedThrown('partDetails',recordJson,fakeId);
        assertAccessDeniedThrown('ReimburseRequest',recordJson,fakeId);
        assertAccessDeniedThrown('updateCheckBox',fakeId,true);
        assertAccessDeniedThrown('updateToggle',fakeId,true);
        
        Test.stopTest(); 
         
    }
    
}