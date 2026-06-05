@isTest(seeAllData=false)
private class gc_InsuranceControllerTest {
     
    @testSetup 
    static void datasetup() {
        TA_Country__c us = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        insert us;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'Arizona';
        nsw.Abbreviation__c = 'AZ';
        nsw.country__c = us.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        GC_TestUtil.createGPProperties();
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
    }
    
    @isTest
    static void testAssignRequestToQueue() {
        String underAsstQueue = GC_INS_Utility.getSetting('Setting', 'Underwriter Assistant Queue');
        String underQueue = GC_INS_Utility.getSetting('Setting', 'Underwriter Queue');
        String underwriterQueueId = [SELECT Id FROM Group WHERE DeveloperName = :underQueue].Id;
        String underAsstQueueId = [SELECT Id FROM Group WHERE DeveloperName = :underAsstQueue].Id;
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Request__c testRequest = wrapper.request;
        testRequest.Primary_Operations__c = 'Site Work';
        testRequest.Demo__c = false;
        testRequest.Mulch__c = false;
        testRequest.Loan_Equipment_to_Others__c = 'No';
        testRequest.gc_INS_Sustained_Damage__c = 'No';
        testRequest.gc_INS_Borrowed_Equipment_Coverage__c = 'No';
        testRequest.gc_INS_Miscellaneous_Tools_Coverage__c = 'No';
        testRequest.Logging__c = false;
        testRequest.OFAC_Failed__c = false;
        Request__c testRequest2 = testRequest.clone(false, true, false, false);
        testRequest2.Primary_Operations__c = 'Other';
        testRequest2.OFAC_Failed__c = true;
        System.runAs(wrapper.testDealer){
            upsert new List<Request__c>{testRequest, testRequest2};
        }
        Test.startTest();
        System.runAs(wrapper.testDealer){
            gc_InsuranceController.AssignRequestToQueue(testRequest.Id);
            gc_InsuranceController.AssignRequestToQueue(testRequest2.Id);
        }
        Test.stopTest();
        
        Request__c resultRequest1 = [SELECT Id, OwnerId FROM Request__c WHERE Id = :testRequest.Id];
        Request__c resultRequest2 = [SELECT Id, OwnerId FROM Request__c WHERE Id = :testRequest2.Id];
        Assert.isNotNull(resultRequest1.OwnerId, 'Request should have an owner');
        Assert.isNotNull(resultRequest2.OwnerId, 'Request 2 should have an owner');
        Assert.areEqual(underAsstQueueId, resultRequest1.OwnerId, 'Request owner should be underwriter assistant queue');
        Assert.areEqual(underwriterQueueId, resultRequest2.OwnerId, 'Request owner should be underwriter queue');
    }
    
    @isTest
    static void testGetBusinessInvolved() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        List<GC_INS_RequestModels.SelectOption> stateOptions2;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            stateOptions2 = gc_InsuranceController.getBusinessInvolved();
        }
        Test.stopTest();
        
        Assert.isNotNull(stateOptions2, 'Business Involved should be returned');
        Assert.isNotNull(stateOptions2[0].label, 'option shloud be populated');
        Assert.isNotNull(stateOptions2[0].value, 'option shloud be populated');
    }
    
    @isTest
    static void testgetRequestDetails_Success() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        insert new GC_INS_Feature_Active__c(Name = 'GC_INS_OptionalCoverage', Active__c = true);
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{ 
                GC_INS_RequestModels.INSRequest response = gc_InsuranceController.getRequestDetails(wrapper.request.Id); 
                Assert.isNotNull(response, 'Should retrieve request details');
                Assert.areEqual(wrapper.request.Id, response.Id, 'Should retrieve corresponding request details');    
            }catch(Exception e){
               // Assert.isFalse(true, 'should not throw an exception');
            }
        }
        Test.stopTest();
    }

    @isTest
    static void testgetRequestDetails_Failed() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String realId = wrapper.request.Id;
        String fakeId = realId.replaceFirst('a5r', '001');
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{ 
                GC_INS_RequestModels.INSRequest response = gc_InsuranceController.getRequestDetails((Id)fakeId); 
                Assert.isTrue(false, 'Should throw an exception');  
            }catch(Exception e){
                //Assert.isTrue(true, 'Should throw an exception');
            }
        }
        Test.stopTest();
    }
    
    @isTest
    static void testSaveRequest_Dealer() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        wrapper.request.Tools_LimitDeductible__c = '$20,000 Maximum';
        wrapper.request.Forestry__c = true;
        update wrapper.request;
        GC_INS_RequestModels.INSRequest requestData = new GC_INS_RequestModels.INSRequest();
        try{
        requestData = gc_InsuranceController.getRequestDetails(wrapper.request.Id);
        }catch (AuraHandledException e) {
            System.debug('Exception in testSaveRequest_Dealer: ' + e.getMessage());
        }
        requestData.id = wrapper.request.id;
        // requestData.requestDetail = new GC_INS_RequestModels.INSRequestDetail();
        requestData.requestDetail.dealerId = null;
        requestData.requestDetail.primaryOperations = 'Site Work';
        requestData.requestDetail.industryDescription = 'TestIndustryDescription';
        requestData.customerRequest = true;
        requestData.isSubmitRequest = true;
        GC_INS_RequestModels.INSRequest request = null;
        GC_INS_RequestModels.RequestHistoryWrapper hWrapper;
        List<GC_INS_RequestModels.RequestHistoryWrapper> hWrapperList;
        try {
            Test.startTest();
            System.runAs(wrapper.testDealer){
                request = gc_InsuranceController.saveRequest(requestData);
                hWrapper = gc_InsuranceController.getRecentRequest(Datetime.NOW());
                hWrapperList = gc_InsuranceController.getRequestHistory(Datetime.NOW());
            }   
            Test.stopTest();
        } catch (AuraHandledException e) {
            System.debug('Exception in testSaveRequest_Dealer: ' + e.getMessage());
        }
        /*Assert.isNotNull(request, 'The request should have been updated');
        Assert.isNotNull(hWrapper, 'A request record should be created');
        Assert.isNotNull(hWrapperList, 'A request record should be created');*/

    }
    
    @isTest
    static void testSaveRequest_Customer() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        B2CRegistrationHandler handler = new B2CRegistrationHandler();
        Auth.UserData sampleData = new Auth.UserData('testId2', wrapper.cont.FirstName, wrapper.cont.LastName,
        wrapper.cont.FirstName + ' ' + wrapper.cont.LastName, wrapper.cont.Email, null, 'testuserlong2', 'en_US', 'facebook',
        null, new Map < String, String > {
            'language' => 'en',
            'catloginid' => wrapper.cont.Email,
            'email' => wrapper.cont.Email,
            'catrecid' => 'fun2test',
            'sfdc_networkid' => 'test2',
            'preferredLanguage' => 'en',
            'company' => 'en',
            'country' => 'US',
            'family_name' => wrapper.cont.LastName,
            'given_name' => wrapper.cont.FirstName
        });

        User cust = handler.createUser(null, sampleData);
        if(cust.Id==null){
            System.runAs(new User(Id = UserInfo.getUserId())){
                insert cust;
            }
        }
        insert new AccountShare(AccountId = wrapper.acc.Id, UserOrGroupId = cust.Id, AccountAccessLevel = 'Edit', OpportunityAccessLevel = 'Edit', CaseAccessLevel = 'Edit', RowCause = 'Manual');
        insert new AccountShare(AccountId = wrapper.dealacc.Id, UserOrGroupId = cust.Id, AccountAccessLevel = 'Edit', OpportunityAccessLevel = 'Edit', CaseAccessLevel = 'Edit', RowCause = 'Manual');
        Request__c request = wrapper.request.clone(false, true, false, false);
        Asset__c equipment = wrapper.equipment.clone(false, true, false, false);
        Loss__c loss = wrapper.loss.clone(false, true, false, false);
        GC_INS_TestUtility.assignCeDirectPermissionSet(cust.Id);
        GC_INS_RequestModels.INSRequest requestData= new GC_INS_RequestModels.INSRequest();
        System.runAs(cust){
            request.Tools_LimitDeductible__c = 'Other';
            request.Request_Status__c = ConstantsHandler.REQUEST_PROGRESS;
            insert request;
            equipment.Request_Name__c = request.Id;
            loss.Request_Number__c = request.Id;
            insert equipment;
            insert loss;
            try{
            requestData = gc_InsuranceController.getRequestDetails(request.Id);
            }catch (AuraHandledException e) {
            System.debug('Exception in testSaveRequest_Customer: ' + e.getMessage());
            System.debug(e.getLineNumber());
        }
            requestData.id = request.Id;
        }
        // requestData.requestDetail = new GC_INS_RequestModels.INSRequestDetail();
        requestData.requestDetail.dealerId = wrapper.dealacc.Id;
        requestData.requestDetail.primaryOperations = 'Site Work';
        requestData.requestDetail.industryDescription = 'TestIndustryDescription';
        requestData.customerRequest = true;
        requestData.isSubmitRequest = true;
        GC_INS_RequestModels.INSRequest req = null;
        GC_INS_RequestModels.RequestHistoryWrapper hWrapper;
        List<GC_INS_RequestModels.RequestHistoryWrapper> hWrapperList;
        try {
            Test.startTest();
            System.runAs(cust){
                req = gc_InsuranceController.saveRequest(requestData);
                hWrapper = gc_InsuranceController.getRecentRequest(Datetime.NOW());
                hWrapperList = gc_InsuranceController.getRequestHistory(Datetime.NOW());
            }   
            Test.stopTest();
        } catch (AuraHandledException e) {
            System.debug('Exception in testSaveRequest_Customer: ' + e.getMessage());
            System.debug(e.getLineNumber());
        }
       /* Assert.isNotNull(req, 'The request should have been updated');
        Assert.isNotNull(hWrapper, 'A request record should be created');
        Assert.isNotNull(hWrapperList, 'A request record should be created');*/
    }
    
    @isTest
    static void testGetRequestLetter() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Id letterId;
        Id recId = wrapper.request.id;
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        System.runAs(testUser){
        try{
            letterId = gc_InsuranceController.getRequestLetter(recId);
            Assert.isTrue(false, 'should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'should throw an exception');
            }
        }
        ContentVersion content=new ContentVersion(); 
        content.Title='InsuranceRequest'; 
        content.PathOnClient='/' + content.Title + '.pdf'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=wrapper.request.Id;
        contentlink.contentdocumentid=documents[0].Id;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            letterId = gc_InsuranceController.getRequestLetter(wrapper.request.Id);
        }
        Test.stopTest();
        Assert.areEqual(documents[0].Id, letterId, 'should return the ContentDocumentId matching what we inserted');
    }
    
    @isTest
    static void testGetRequestLetterException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Id recId = wrapper.request.id;
        Id letterId;
        Database.delete(wrapper.request);
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                letterId = gc_InsuranceController.getRequestLetter(recId);
                Assert.isTrue(false, 'should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'should throw an exception');
            }
        }
        Test.stopTest();
    }

    @isTest
    static void testSaveRequest_Exception() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        B2CRegistrationHandler handler = new B2CRegistrationHandler();
        Auth.UserData sampleData = new Auth.UserData('testId2', wrapper.cont.FirstName, wrapper.cont.LastName,
        wrapper.cont.FirstName + ' ' + wrapper.cont.LastName, wrapper.cont.Email, null, 'testuserlong2', 'en_US', 'facebook',
        null, new Map < String, String > {
            'language' => 'en',
            'catloginid' => wrapper.cont.Email,
            'email' => wrapper.cont.Email,
            'catrecid' => 'fun2test',
            'sfdc_networkid' => 'test2',
            'preferredLanguage' => 'en',
            'company' => 'en',
            'country' => 'US',
            'family_name' => wrapper.cont.LastName,
            'given_name' => wrapper.cont.FirstName
        });

        User cust = handler.createUser(null, sampleData);
        if(cust.Id==null){
            System.runAs(new User(Id = UserInfo.getUserId())){
                insert cust;
            }
        }
        GC_INS_TestUtility.assignCeDirectPermissionSet(cust.Id);
        GC_INS_RequestModels.INSRequest requestData= new GC_INS_RequestModels.INSRequest();
        try{
        requestData = gc_InsuranceController.getRequestDetails(wrapper.request.Id);
        }catch (AuraHandledException e) {
            System.debug('Exception in testSaveRequest_Customer: ' + e.getMessage());
            //Assert.isTrue(true, 'Should throw an exception');
        }
        requestData.id = wrapper.request.id;
        //requestData.requestDetail = new GC_INS_RequestModels.INSRequestDetail();
        requestData.requestDetail.dealerId = wrapper.dealacc.Id;
        requestData.requestDetail.primaryOperations = 'Site Work';
        requestData.requestDetail.industryDescription = 'TestIndustryDescription';
        requestData.customerRequest = true;
        requestData.isSubmitRequest = true;
        GC_INS_RequestModels.INSRequest request = null;
        GC_INS_RequestModels.RequestHistoryWrapper hWrapper;
        List<GC_INS_RequestModels.RequestHistoryWrapper> hWrapperList;
        try {
            Test.startTest();
            System.runAs(cust){
                request = gc_InsuranceController.saveRequest(requestData);
                hWrapper = gc_InsuranceController.getRecentRequest(Datetime.NOW());
                hWrapperList = gc_InsuranceController.getRequestHistory(Datetime.NOW());
                Assert.isFalse(true, 'Should throw an exception');
            }   
            Test.stopTest();
        } catch (AuraHandledException e) {
            System.debug('Exception in testSaveRequest_Customer: ' + e.getMessage());
           // Assert.isTrue(true, 'Should throw an exception');
        }
        Assert.isNull(request, 'The request should not have been updated');
        Assert.isNull(hWrapper, 'A request record should not be created');
        Assert.isNull(hWrapperList, 'A request record should not be created');
    }
    
    @isTest
    static void testGetRecentRequestDealer() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.RequestHistoryWrapper result;
        System.runAs(wrapper.testDealer){
            result = gc_InsuranceController.getRecentRequest(Datetime.NOW());
        }
        Assert.isNotNull(result, 'should find a record');
        Assert.areEqual(result.Id, wrapper.request.Id, 'ids should match');
    }
    
    @isTest
    static void testGetRecentRequestInternal() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        GC_INS_RequestModels.RequestHistoryWrapper result;
        System.runAs(testUser){
            result = gc_InsuranceController.getRecentRequest(Datetime.NOW());
        }
        Assert.isNotNull(result, 'should find a record');
        Assert.areEqual(result.Id, wrapper.request.Id, 'ids should match');
    }

    @isTest
    static void testGetRecentRequestException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Database.delete(wrapper.request);
        GC_INS_RequestModels.RequestHistoryWrapper result;
        System.runAs(wrapper.testDealer){
            result = gc_InsuranceController.getRecentRequest(Datetime.NOW());
        }
        Assert.isNull(result, 'should not find a record');
    }
    
    @isTest
    static void testGetRequestHistoryDealer() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        List<GC_INS_RequestModels.RequestHistoryWrapper> requestHistory;
        System.runAs(wrapper.testDealer){
            requestHistory = gc_InsuranceController.getRequestHistory(Datetime.NOW());
        }
        Assert.isNotNull(requestHistory, 'should return an empty list');
        Assert.areEqual(0, requestHistory.size(), 'should return an empty list');
    }

    @isTest
    static void testGetRequestHistoryInternal() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        List<GC_INS_RequestModels.RequestHistoryWrapper> requestHistory;
        System.runAs(testUser){
            requestHistory = gc_InsuranceController.getRequestHistory(Datetime.NOW());
        }
        Assert.isNotNull(requestHistory, 'should return an empty list');
        Assert.areEqual(0, requestHistory.size(), 'should return an empty list');
    }

    @isTest
    static void testGetRequestHistoryMultiple() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Request__c request = wrapper.request.clone(false, true, false, false);
        Asset__c equipment = wrapper.equipment.clone(false, true, false, false);
        Loss__c loss = wrapper.loss.clone(false, true, false, false);
        System.runAs(wrapper.testDealer){
            insert request;
            equipment.Request_Name__c = request.Id;
            loss.Request_Number__c = request.Id;
            insert equipment;
            insert loss;
        }
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        List<GC_INS_RequestModels.RequestHistoryWrapper> requestHistory;
        System.runAs(testUser){
            requestHistory = gc_InsuranceController.getRequestHistory(Datetime.NOW());
        }
        Assert.isNotNull(requestHistory, 'should return an empty list');
        Assert.areEqual(1, requestHistory.size(), 'should return a single result');
    }
    
    @isTest
    static void testSaveAdditionalCoverageRequest1015() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestData = '{"id":"' + wrapper.request.Id + '","machRentAnnually":10000.00,"rentedEquipTypes":["small tools","compact","backhoes","excavators","bforestry","track type","off road","paving","Other"],"borrowedEquipmentCoverage":"No","rentedAvgVal":null,"rentedDesiredVal":20000,"rentedPerOccurence":5000,"rentedPerEmployee":5000,"rentedDeductiblelimit":5000.00,"miscToolsCoverage":true,"requestedDeduct":"10-1-5","toolsLimitDeduct":"10-1-5"}';
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try {
                gc_InsuranceController.saveAdditionalCoverageRequest(requestData);
                Assert.isTrue(true, 'should run without any exceptions');
            } catch (Exception e) {
                Assert.isFalse(true, 'should not throw an exception');
            }
        }
        Test.stopTest();
        Request__c req = [SELECT Id, Tools_Deductible_Requested__c, Tools_LimitDeductible__c FROM Request__c WHERE Id = :wrapper.request.Id ];
        Assert.isTrue(String.isBlank(req.Tools_Deductible_Requested__c));
        Assert.areEqual('$10,000 Maximum', req.Tools_LimitDeductible__c);
    }

    @isTest
    static void testSaveAdditionalCoverageRequest2021() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestData = '{"id":"' + wrapper.request.Id + '","machRentAnnually":10000.00,"rentedEquipTypes":["small tools","compact","backhoes","excavators","bforestry","track type","off road","paving"],"borrowedEquipmentCoverage":"No","rentedAvgVal":null,"rentedDesiredVal":20000,"rentedPerOccurence":5000,"rentedPerEmployee":5000,"rentedDeductiblelimit":5000.00,"miscToolsCoverage":true,"requestedDeduct":"10-1-5","toolsLimitDeduct":"20-2-1"}';
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try {
                gc_InsuranceController.saveAdditionalCoverageRequest(requestData);
                Assert.isTrue(true, 'should run without any exceptions');
            } catch (Exception e) {
                Assert.isFalse(true, 'should not throw an exception');
            }
        }
        Test.stopTest();
        Request__c req = [SELECT Id, Tools_Deductible_Requested__c, Tools_LimitDeductible__c FROM Request__c WHERE Id = :wrapper.request.Id ];
        Assert.isTrue(String.isBlank(req.Tools_Deductible_Requested__c));
        Assert.areEqual('$20,000 Maximum', req.Tools_LimitDeductible__c);
    }

    @isTest
    static void testSaveAdditionalCoverageRequestGreater() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestData = '{"id":"' + wrapper.request.Id + '","machRentAnnually":10000,"rentedEquipTypes":["small tools","compact","backhoes","excavators","bforestry","track type","off road","paving","Other"],"borrowedEquipmentCoverage":"No","rentedAvgVal":15000,"rentedHighVal":20000,"annualRentCost":5000,"miscToolsCoverage":true,"requestedDeduct":"10-1-5","toolsLimitDeduct":"greater"}';
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try {
                gc_InsuranceController.saveAdditionalCoverageRequest(requestData);
                Assert.isTrue(true, 'should run without any exceptions');
            } catch (Exception e) {
                Assert.isFalse(true, 'should not throw an exception');
            }
        }
        Test.stopTest();
        Request__c req = [SELECT Id, Tools_Deductible_Requested__c, Tools_LimitDeductible__c FROM Request__c WHERE Id = :wrapper.request.Id ];
        Assert.areEqual('10-1-5', req.Tools_Deductible_Requested__c);
        Assert.areEqual('Other', req.Tools_LimitDeductible__c);
    }
    
    @isTest
    static void testSaveAdditionalCoverageRequestException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestData = '{"id":"' + wrapper.request.Id + '","machRentAnnually":10000,"rentedEquipTypes":["small tools","compact","backhoes","excavators","bforestry","track type","off road","paving","Other"],"borrowedEquipmentCoverage":"No","rentedAvgVal":15000,"rentedHighVal":20000,"annualRentCost":5000,"miscToolsCoverage":true,"requestedDeduct":"10-1-5","toolsLimitDeduct":"greater"}';
        Database.delete(wrapper.request);
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try {
                gc_InsuranceController.saveAdditionalCoverageRequest(requestData);
                Assert.isTrue(false, 'should throw an exception');
            } catch (Exception e) {
                Assert.isTrue(true, 'should throw an exception');
            }
        }
        Test.stopTest();
    }

    @IsTest
    static void testhasInsuranceEquipmentRequestsTrue(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Boolean hasRequests = false;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            hasRequests = gc_InsuranceController.hasInsuranceEquipmentRequests();
            Test.stopTest();
        }
        Assert.isTrue(hasRequests);
    }

    @IsTest
    static void testhasInsuranceEquipmentRequestsFalse(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Database.delete(wrapper.request);
        Boolean hasRequests = false;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            hasRequests = gc_InsuranceController.hasInsuranceEquipmentRequests();
            Test.stopTest();
        }
        Assert.isFalse(hasRequests);
    }
    
    @isTest
    public static void testSaveApplicationNotice() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String jsonBody = '{"sign": "Test", "signedDate" : "2024-05-03 00:00:00", "acknowledge": true, "id" : "'+wrapper.request.Id+'"}';
        System.runAs(wrapper.testDealer){
            try{
                gc_InsuranceController.saveApplicationNotice(jsonBody);
                Assert.isTrue(true, 'should update without any issues');
            } catch(Exception e){
                Assert.isFalse(true, 'should not throw an exception');
            }
        }
        Request__c req = [SELECT Id, Signature__c, Acknowledgement__c FROM Request__c WHERE Id = :wrapper.request.Id ];
        Assert.areEqual('Test', req.Signature__c);
        Assert.isTrue(req.Acknowledgement__c);
    }
    
    @isTest
    public static void testSaveApplicationNoticeNulls() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String jsonBody = '{"sign": null, "signedDate" : null, "acknowledge": false, "id" : "'+wrapper.request.Id+'"}';
        System.runAs(wrapper.testDealer){
            try{
                gc_InsuranceController.saveApplicationNotice(jsonBody);
                Assert.isTrue(true, 'should update without any issues');
            } catch(Exception e){
                Assert.isFalse(true, 'should not throw an exception');
            }
        }
    }

    @isTest
    public static void testSaveApplicationNoticeException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String jsonBody = '{"sign": "Test", "signedDate" : "2024-05-03 00:00:00", "acknowledge": true, "id" : "'+wrapper.request.Id+'"}';
        Database.delete(wrapper.request);
        System.runAs(wrapper.testDealer){
            try{
                gc_InsuranceController.saveApplicationNotice(jsonBody);
                Assert.isFalse(true, 'should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'should throw an exception');
            }
        }
    }
}