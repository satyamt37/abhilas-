@IsTest 
public with sharing class GC_CVA_OfferingsAndBuydownCalloutTest {
    @TestSetup
    static void makeData(){
        GC_CVA_TestUtilities.customDealerCode = new List<String>{'B420'};
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
    }

    private static string startDate = Date.today().addDays(-30).toString().split(' ')[0];
    private static string endDate = Date.today().addDays(30).toString().split(' ')[0];

    private static string successResponse = '{' + 
        '"message" : "Success",' + 
        '"severity" : "INFO",' + 
        '"code" : "CVA-399990",' + 
        '"numOfbuyDownRecords" : 2,' + 
        '"buydownPrograms" : [ {' + 
            '"financeEligible" : "Yes",' + 
            '"businessUnitCode" : "MBD",' + 
            '"machineStatus" : "New",' + 
            '"endDate" : "' + endDate + '",' + 
            '"startDate" : "' + startDate + '",' + 
            '"currencyCode" : "USD",' + 
            '"countryCode" : "US",' + 
            '"buydownAmount" : 3361,' + 
            '"programCode" : "STR24GCICVA2H",' + 
            '"model" : "745-04"' + 
        '}, {' + 
            '"financeEligible" : "Yes",' + 
            '"businessUnitCode" : "MBD",' + 
            '"machineStatus" : "New",' + 
            '"endDate" : "' + endDate + '",' + 
            '"startDate" : "' + startDate + '",' + 
            '"currencyCode" : "USD",' + 
            '"countryCode" : "US",' + 
            '"buydownAmount" : 6722,' + 
            '"programCode" : "STR24GCICVA2",' + 
            '"model" : "745-04"' + 
        '} ],' + 
        '"numOfofferingRecords" : 3,' + 
        '"offerings" : [ {' + 
            '"productFamily" : "AT",' + 
            '"productGroup" : "GCI",' + 
            '"effectiveEndDate" : "' + endDate + '",' + 
            '"effectiveStartDate" : "' + startDate + '",' + 
            '"isDefault" : true,' +
            '"currencyCode" : "USD",' + 
            '"totalPrice" : 9303,' + 
            '"digitalService" : "ConnectPro",' + 
            '"protectionCoverage" : "",' + 
            '"preventativeMaintenance" : "Parts Kits, Oil Sampling",' + 
            '"serviceInterval" : "500 Standard Interval",' + 
            '"hours" : "4000 Hours",' + 
            '"term" : "4 Years",' + 
            '"model" : "745-04",' + 
            '"country" : "USA",' + 
            '"productCategory" : "New w/out labor",' + 
            '"machineStatus" : "New",' + 
            '"priceDescription" : "4 Years/4000 Hours/Parts Kits, Oil Sampling/ConnectPro",' + 
            '"priceId" : "N10408520010484000230"' + 
        '}, {' + 
            '"productFamily" : "AT",' + 
            '"productGroup" : "GCI",' + 
            '"effectiveEndDate" : "' + endDate + '",' + 
            '"effectiveStartDate" : "' + startDate + '",' + 
            '"isDefault" : true,' +
            '"currencyCode" : "USD",' + 
            '"totalPrice" : 6722,' + 
            '"digitalService" : "ConnectPro",' + 
            '"protectionCoverage" : "",' + 
            '"preventativeMaintenance" : "Parts Kits, Oil Sampling",' + 
            '"serviceInterval" : "500 Standard Interval",' + 
            '"hours" : "3000 Hours",' + 
            '"term" : "3 Years",' + 
            '"model" : "745-04",' + 
            '"country" : "USA",' + 
            '"productCategory" : "New w/out labor",' + 
            '"machineStatus" : "New",' + 
            '"priceDescription" : "3 Years/3000 Hours/Parts Kits, Oil Sampling/ConnectPro",' + 
            '"priceId" : "N10408520010363000230"' + 
        '}, {' + 
            '"productFamily" : "AT",' + 
            '"productGroup" : "GCI",' + 
            '"effectiveEndDate" : "' + endDate + '",' + 
            '"effectiveStartDate" : "' + startDate + '",' +
            '"isDefault" : true,' + 
            '"currencyCode" : "USD",' + 
            '"totalPrice" : 11965,' + 
            '"digitalService" : "ConnectPro",' + 
            '"protectionCoverage" : "",' + 
            '"preventativeMaintenance" : "Parts Kits, Oil Sampling",' + 
            '"serviceInterval" : "500 Standard Interval",' + 
            '"hours" : "5000 Hours",' + 
            '"term" : "5 Years",' + 
            '"model" : "745-04",' + 
            '"country" : "USA",' + 
            '"productCategory" : "New w/out labor",' + 
            '"machineStatus" : "New",' + 
            '"priceDescription" : "5 Years/5000 Hours/Parts Kits, Oil Sampling/ConnectPro",' + 
            '"priceId" : "N10408520010605000230"' + 
        '} ]' + 
    '}'
    ;

    private class Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String jsonStr = req.getBody();  
            HTTPResponse res = new HTTPResponse();
            string sampleResponse = successResponse;
            res.setBody(sampleResponse);
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
        }
    }
    
    private class MockFail implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String jsonStr = req.getBody();  
            HTTPResponse res = new HTTPResponse();
            string sampleResponse = successResponse;
            res.setBody(sampleResponse);
            res.setStatusCode(400);
            res.setStatus('INVALID');
            return res;
        }
    }

    @IsTest
    static void testOfferingsAndBuydownCallout() {
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        Account dealer = [SELECT Id, Name FROM Account WHERE Name LIKE 'Test Dealer%' AND RecordTypeId = :unisonDealerAccountTypeId LIMIT 1];
        GC_CVA_OfferingsAndBuydownCallout.RequestWrapper req = new GC_CVA_OfferingsAndBuydownCallout.RequestWrapper();
        req.model = '745-04';
        req.machineStatus = 'New';
        req.dealerId = dealer.Id;
        req.dealerDefaultOffers = true;
        req.internalCvaOverride = true;
        req.oppId = null;
        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        GC_CVA_OfferingsAndBuydownCallout.ResponseWrapper response = GC_CVA_OfferingsAndBuydownCallout.getOffersAndBuydowns(req);
        Test.stopTest();
        Assert.areEqual(200, response.responseStatus.statusCode);
        Assert.areEqual('Success', response.responseStatus.message);
    }
    
    @IsTest
    static void testOfferingsAndBuydownCalloutErrorResponse(){
		Id dealerId = '001O00000FGHIJKLMN';
        GC_CVA_OfferingsAndBuydownCallout.RequestWrapper req = new GC_CVA_OfferingsAndBuydownCallout.RequestWrapper();
        req.model = '745-04';
        req.machineStatus = 'New';
        req.dealerId = dealerId;
        req.dealerDefaultOffers = true;
        req.internalCvaOverride = true;
        req.oppId = null;
        Test.setMock(HttpCalloutMock.class, new MockFail());
        Test.startTest();
        GC_CVA_OfferingsAndBuydownCallout.ResponseWrapper response = GC_CVA_OfferingsAndBuydownCallout.getOffersAndBuydowns(req);
        Test.stopTest();
        Assert.areEqual(400, response.responseStatus.statusCode);
        Assert.areEqual('INVALID', response.responseStatus.message);
    }
    
    @IsTest
    static void testOfferingsAndBuydownCalloutThrowException(){
		Id dealerId = '001O00000FGHIJKLMN';
        GC_CVA_OfferingsAndBuydownCallout.RequestWrapper req = new GC_CVA_OfferingsAndBuydownCallout.RequestWrapper();
        req.model = '745-04';
        req.machineStatus = 'New';
        req.dealerId = dealerId;
        req.dealerDefaultOffers = true;
        req.internalCvaOverride = true;
        req.oppId = null;
        // Test.setMock(HttpCalloutMock.class, new MockFail());
        Test.startTest();
        try{
        	GC_CVA_OfferingsAndBuydownCallout.ResponseWrapper response = GC_CVA_OfferingsAndBuydownCallout.getOffersAndBuydowns(req);
			Assert.isTrue(false, 'should throw an exception');
        } catch(Exception e){
            Assert.isTrue(true, 'should throw an exception');
        }
        Test.stopTest();
    }
}