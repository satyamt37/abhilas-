@isTest(seeAllData = false)
private class TA_Cls_VMTResidualService_Test {
    static Product2 prod;
    static List < TA_Cls_VMTResidualService.VMTRequest > LstReq = new List < TA_Cls_VMTResidualService.VMTRequest > ();

    static TA_Cls_VMTResidualService.VMTRequest req = new TA_Cls_VMTResidualService.VMTRequest();
    static {

        prod = new Product2();
        prod.Name = '320E';
        prod.Family = 'CAT';
        insert prod;

        req.dealerName = 'Test';
        req.dealerCode = 'E130KJB';
        req.reqCountry = 'US';
        req.reqCurrency = 'USD';
        req.requestAssetModel = '320E';
        req.requestAssetSerialNumber = '';
        req.requestAssetVIN = '';
        req.requestAssetCurrentUsage = '10';
        req.requestAssetYearMade = '2018';
        req.requestAssetStatus = 'Active';
        req.requestAssetCost = '10000';
        req.requestAssetApplication = 'Standard';
        req.requestAssetQuantity = '1';
        req.requestUsageAmt = '10000';
        req.requestVMTConfig = new List < String > {         'Cab'       };

        Map < String, String > mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');

        TA_Country__c country = new TA_Country__c();
        country.Name = 'US';
        country.Country_code__c = 'US';
        insert country;

        TA_QuoteSetting__c quoteOutSetting = new TA_QuoteSetting__c();
        quoteOutSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Result_Record_Type');
        quoteOutSetting.Database_Field__c = 'Term';
        quoteOutSetting.English_field_Name__c = 'Customer Rate';
        quoteOutSetting.Field_Type__c = 'Free Form-Amount';
        quoteOutSetting.default_value__c = '12,48';
        quoteOutSetting.Country_Field__c = country.id;

        insert quoteOutSetting;

    }
    static testMethod void VMTResidualCall() {
        LstReq.add(req);
        Test.setMock(WebServiceMock.class, new vmtServicesMock('CaseA'));

        Test.startTest();

        List < TA_Cls_VMTResidualService.Response > resp = TA_Cls_VMTResidualService.getResidual(LstReq);

        Test.stopTest();

    }
    static testMethod void VMTResidualFail() {
        LstReq.add(req);
        Test.setMock(WebServiceMock.class, new vmtServicesMock('CaseB'));
        Test.startTest();
        List < TA_Cls_VMTResidualService.Response > resp2 = TA_Cls_VMTResidualService.getResidual(LstReq);
        Test.stopTest();

    }

    static testMethod void VMTResidualErr() {
        LstReq.add(req);
        Test.setMock(WebServiceMock.class, new vmtServicesMock('CaseC'));
        Test.startTest();
        List < TA_Cls_VMTResidualService.Response > resp2 = TA_Cls_VMTResidualService.getResidual(LstReq);
        Test.stopTest();

    }

    static testMethod void VMTResidualNoErr() {
        LstReq.add(req);
        Test.setMock(WebServiceMock.class, new vmtServicesMock('CaseD'));
        Test.startTest();
        List < TA_Cls_VMTResidualService.Response > resp2 = TA_Cls_VMTResidualService.getResidual(LstReq);
        Test.stopTest();

    }

}