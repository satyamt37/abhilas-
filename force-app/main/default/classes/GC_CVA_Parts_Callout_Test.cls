@isTest
public with sharing class GC_CVA_Parts_Callout_Test {
    @TestSetup
    static void TestData(){
        Asset__c newAsset = new Asset__c();
        newAsset.Name = 'test New Asset';
        newAsset.Agreement_Type__c = 'Convenience - New';
        newAsset.SerialNumber__c = 'testNew';
        newAsset.generation__c = 'test';
        newAsset.Preventative_Maintenance__c = 'test';
        newAsset.equipment_configuration__c = 'test';
        newAsset.agreement_type__c = 'test';
        newAsset.Filter_Discount_Code__c = 5.0;
        insert newAsset;
    }
    private class Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
                string sampleResponse = '{"getPartsListResponse":{"partsList":[{"serialNumber":"XDJ","reimbursementAmount":48.14,"partNumber":"290-2288","partName":"Cab Air Filter Recirculating","quantity":1,"price":48.14,"contentId":"Major Parts Kits","totalPrice":48.14}]}}';                
                res.setBody(sampleResponse);
                res.setStatusCode(200);
                res.setStatus('OK');
                return res;
        }
    }

    static testmethod void testBatch() {
        asset__c asset = [select id, name, serialnumber__c, preventative_maintenance__c, generation__c, 
                                equipment_configuration__c, agreement_type__c, Filter_Discount_Code__c from asset__c 
                                where name = 'test New Asset' limit 1];
        String dealerCode = 'B240';
        Test.setMock(HttpCalloutMock.class, new Mock());
        GC_CVA_Parts_Callout.partsWrapper result = new GC_CVA_Parts_Callout.partsWrapper();
        test.starttest();
        result = GC_CVA_Parts_Callout.partsCallout(asset.serialnumber__c, '1000', asset.equipment_configuration__c, asset.generation__c, asset.preventative_maintenance__c, dealerCode, String.valueOf(asset.Filter_Discount_Code__c));
        test.stoptest();
        system.assertequals (result.status, 'OK');
    }
    
    //  Exception thrown
    private class ExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            throw new CalloutException('Simulated callout failure');
        }
    }
    
    // Test: Successful callout
    static testmethod void testSuccessResponse() {
        Asset__c asset = [SELECT Id, Name, SerialNumber__c, Preventative_Maintenance__c, Generation__c, 
                          Equipment_Configuration__c, Agreement_Type__c, Filter_Discount_Code__c 
                          FROM Asset__c WHERE Name = 'test New Asset' LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new Mock());

        Test.startTest();
        GC_CVA_Parts_Callout.partsWrapper result = GC_CVA_Parts_Callout.partsCallout(
            asset.SerialNumber__c, '1000', asset.Equipment_Configuration__c,
            asset.Generation__c, asset.Preventative_Maintenance__c, 'B240', 
            String.valueOf(asset.Filter_Discount_Code__c)
        );
        Test.stopTest();

        System.assertEquals(false, result.isError);
        System.assertEquals('OK', result.status);
        System.assert(result.getPartsListResponse.partsList.size() > 0);
    }
    

    //  Test: Exception thrown
    static testmethod void testExceptionThrown() {
        Asset__c asset = [SELECT SerialNumber__c, Equipment_Configuration__c, Generation__c, Preventative_Maintenance__c, Filter_Discount_Code__c 
                          FROM Asset__c WHERE Name = 'test New Asset' LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new ExceptionMock());

        Test.startTest();
        GC_CVA_Parts_Callout.partsWrapper result = GC_CVA_Parts_Callout.partsCallout(
            asset.SerialNumber__c, '1000', asset.Equipment_Configuration__c,
            asset.Generation__c, asset.Preventative_Maintenance__c, 'B240', null
        );
        Test.stopTest();

        System.assertNotEquals(null, result.status);
        System.assert(result.status.contains('Simulated callout failure'));
    }
    
}