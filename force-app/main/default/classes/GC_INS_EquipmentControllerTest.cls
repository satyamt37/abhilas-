@IsTest 
private with sharing class GC_INS_EquipmentControllerTest {

    @testSetup 
    static void datasetup() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
    }
    
    @isTest
    static void testGetEquipments() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.INSRequest request;
        System.RunAs(wrapper.testDealer) {
            Test.startTest(); 
                request = GC_INS_EquipmentController.getEquipments(wrapper.request.Id);
            Test.stopTest();
        }
        Assert.areEqual(1, request.equipment.size());
        Assert.areEqual(wrapper.equipment.Id, request.equipment[0].get('equipData').sRecordId);
    }
    
    @isTest
    static void testGetEquipmentsNoFireSuppression() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.INSRequest request;
        update new Asset__c(
            Id = wrapper.equipment.Id,
            gc_INS_Outstanding_Loan__c = 'No',
            gc_INS_Logging__c = 'No',
            Automatic_Fire_Suppression_Devices__c = false,
            Extinguishers__c = false,
            No_Fire_Suppression_Devices__c = true
        );
        System.RunAs(wrapper.testDealer) {
            Test.startTest(); 
                request = GC_INS_EquipmentController.getEquipments(wrapper.request.Id);
            Test.stopTest();
        }
        Assert.areEqual(1, request.equipment.size());
        Assert.areEqual(wrapper.equipment.Id, request.equipment[0].get('equipData').sRecordId);
    }

    @isTest
    static void testGetEquipmentsNoEquipment() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.INSRequest request;
        delete new Asset__c(Id = wrapper.equipment.Id);
        System.RunAs(wrapper.testDealer) {
            Test.startTest(); 
                request = GC_INS_EquipmentController.getEquipments(wrapper.request.Id);
            Test.stopTest();
        }
        Assert.areEqual(1, request.equipment.size());
        Assert.isNull(request.equipment[0].get('equipData').sRecordId);
    }

    @isTest
    static void testGetEquipmentsInvalid() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.INSRequest request;
        System.RunAs(wrapper.testDealer) {
            Test.startTest();
                try{
                    request = GC_INS_EquipmentController.getEquipments(null);
                    Assert.isTrue(false, 'should throw an exception');
                } catch(Exception e){
                    Assert.isTrue(true, 'should throw an exception');
                }
            Test.stopTest();
        }
    }

    @isTest
    private static void testSaveEquipments() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestJson = '{"id":"' + wrapper.request.Id + '", "antitheft": "No", "hasCurrentPolicy": "true", "policyTerm": "12 Months", "policyNumber": "ABC123", "equipment": [{ "sRecordId": null, "antitheft": "No", "fireSuppression": ["Yes - Extinguishers", "Yes - Automatic Fire Suppression Devices"], "equipmentTheft": "big scary dog", "make": "ACME", "description": "Generator", "year": 2022, "serialNo": "ABC-123", "model": "XYZ100", "lossPayeeName": "CA", "insuredValue": "10000.00", "deductible": "$500", "loggingMachine": "Yes", "showLossPayeeSection": true, "lossPayeeName2": "Doe Enterprises", "citySelected": "Anytown", "selectedState": "CA", "selectedCountry": "US", "streetAddress": "123 Main St", "zipCode": "12345", "outstandingLoan": "No" }], "equipmentToDelete": []}';
        String result;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            try{
            result = GC_INS_EquipmentController.saveEquipments(requestJson, false);
             } catch(Exception e){
                Assert.isTrue(true, 'We should throw an exception');
            }
            Test.stopTest();
        } 
        Assert.areEqual('success', result, 'Result must be success');
    }

    
    @isTest
    private static void testSaveEquipmentsInProgress() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestJson = '{"id":"' + wrapper.request.Id + '", "antitheft": "No", "hasCurrentPolicy": "true", "policyTerm": "12 Months", "policyNumber": "ABC123", "equipment": [{ "sRecordId": null, "antitheft": "Yes", "equipmentTheft": "big scary dog", "fireSuppression" : ["No"], "maintenanceOfEquipment": "Yes", "whoMaintains": "Self", "make": "ACME", "description": "Generator", "year": 2022, "serialNo": "ABC-123", "model": "XYZ100", "lossPayeeName": "CA", "insuredValue": "10000.00", "deductible": "$500", "loggingMachine": "Yes", "showLossPayeeSection": true, "lossPayeeName2": "Doe Enterprises", "citySelected": "Anytown", "selectedState": "CA", "selectedCountry": "US", "streetAddress": "123 Main St", "zipCode": "12345", "outstandingLoan": "No" }], "equipmentToDelete": []}';
        String result;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            result = GC_INS_EquipmentController.saveEquipments(requestJson, false);
            Test.stopTest();
        } 
        Assert.areEqual('success', result, 'Result must be success');
    }

    @isTest
    private static void testSaveEquipmentsInvalid() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String requestJson = '{"id": "", "equipment": []}';
        String result;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            try{
                result = GC_INS_EquipmentController.saveEquipments(requestJson, true);
                Assert.isTrue(false, 'We should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'We should throw an exception');
            }
            Test.stopTest();
        }
    }

    @isTest
    private static void testSaveEquipmentsReadOnly() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        Request__c r = new Request__c(
            Account__c = wrapper.acc.id,
            Dealer_Name__c = wrapper.dealacc.Id,
            Business_Start_Year__c = '2020',
            RecordTypeId = GC_INS_Utility.insReqRecTypeId
        );
        insert r;
        Request__Share rs = new Request__Share(
            ParentId = r.Id,
            UserOrGroupId = wrapper.testDealer.Id,
            AccessLevel = 'Read'
        );
        insert rs;
        String requestJson = '{"id": "' + r.Id + '", "equipment": []}';
        String result;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            try{
                result = GC_INS_EquipmentController.saveEquipments(requestJson, true);
                Assert.isTrue(false, 'We should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'We should throw an exception');
            }
            Test.stopTest();
        }
    }

    @isTest
    private static void testSaveEquipmentsWithDelete() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        List<Asset__c> existing = [SELECT Id FROM Asset__c WHERE Request_Name__c = :wrapper.request.Id];
        List<Asset__c> equips = new List<Asset__c>();
        System.runAs(wrapper.testDealer){
            Integer i = 0;
            for(i=0; i < 3; i++){
                equips.add(
                    new Asset__c(
                        Request_Name__c = wrapper.request.Id,
                        Make__c = 'Test Make',
                        Model__c = 'Test Model',
                        Year__c = '2022',
                        RecordTypeId = GC_INS_Utility.insuranceEquipRTId
                    )
                );
            }
            insert equips;
        }
        List<Id> equipIds = new List<Id>();
        for(Asset__c asst : equips){
            equipIds.add(asst.Id);
        }
        System.debug('equipIds = ' + equipIds);
        List<Asset__c> assts = [SELECT Id FROM Asset__c WHERE Request_Name__c = :wrapper.request.Id];
        Assert.areEqual(existing.size() + equipIds.size(), assts.size());
        String requestJson = '{"id":"' + wrapper.request.Id + '", "antitheft": "No", "hasCurrentPolicy": "true", "policyTerm": "12 Months", "policyNumber": "ABC123", "equipment": [{ "sRecordId": "' + wrapper.equipment.Id + '", "make": "ACME", "description": "Generator", "year": 2022, "serialNo": "ABC-123", "model": "XYZ100", "lossPayeeName": "CA", "insuredValue": "10000.00", "deductible": "$500", "loggingMachine": "Yes", "showLossPayeeSection": true, "lossPayeeName2": "Doe Enterprises", "citySelected": "Anytown", "selectedState": "CA", "selectedCountry": "US", "streetAddress": "123 Main St", "zipCode": "12345", "outstandingLoan": "No" }], "equipmentToDelete": ["' + String.join(equipIds, '","') + '"]}'; 
        String result;
        System.runAs(wrapper.testDealer){
            Test.startTest();
            result = GC_INS_EquipmentController.saveEquipments(requestJson, false);
            Test.stopTest();
        }
        assts = [SELECT Id FROM Asset__c WHERE Request_Name__c = :wrapper.request.Id];
        Assert.areEqual('success', result, 'Result must be success');
        Assert.areEqual(existing.size(), assts.size());
    }

    @IsTest
    static void testgetDeductibleList(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        List<GC_INS_RequestModels.SelectOption> result;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            result = GC_INS_EquipmentController.getDeductibleList();
        }
        Test.stopTest();
        Schema.DescribeFieldResult fieldResult = Asset__c.Insurance_Deductible__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        Assert.areEqual(ple.size(), result.size());
    }
}