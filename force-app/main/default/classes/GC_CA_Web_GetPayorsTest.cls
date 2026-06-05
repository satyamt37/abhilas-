@isTest
private class GC_CA_Web_GetPayorsTest {
    @TestSetup
    static void makeData(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_RetrPayorsByPmtSrcURL';
        prop2.Long_Value__c = '/getpayorsbypmntsrc';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
    }

    @isTest
    static void testGetPayorsByPmtSrc() {
        String reqBody ='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4", "accountNumber":"0987654322"}';
    	String response ='{"payors": [{"routingNumber": "061100606","address": {"city": "COLUMBUS","postalCode": "319010000","stateProvince": "GA", ' +
                '"line2": "","line1": "1000 ONE TSYS WAY"},"accountTitle": "Test Primary","accountType": "CHECKING","name": "TVQA2321", ' +
                '"bankName": "CB&T A Div of Synovus BK","lastModifiedPaymentSource": "LCAPMNT","isBusinessAccount": "false","accountNumber": "98787681"' +
                '},{"routingNumber": "061100606","address": {"city": "BANGLORE","postalCode": "319010000","stateProvince": "GA","line2": "", ' +
                '"line1": "1000 TWO TSYS WAY"},"accountTitle": "Test Primary","accountType": "CHECKING","name": "PRIMARY AC", ' +
                '"bankName": "CB&T A Div of Synovus BK","lastModifiedPaymentSource": "PMNTSRC","isBusinessAccount": "true","accountNumber": "98767681"' +
                '}]}';
        String paramTest ='{"payors": [{"routingNumber": "061100606","address": {"city": "COLUMBUS","postalCode": "319010000","stateProvince": "GA", ' +
                '"line2": "","line1": "1000 ONE TSYS WAY"},"accountTitle": "Test Primary","accountType": "CHECKING","name": "TVQA2321", ' +
                '"bankName": "CB&T A Div of Synovus BK","lastModifiedPaymentSource": "LCAPMNT","isBusinessAccount": false,"accountNumber": "98787681"' +
                '},{"routingNumber": "061100606","address": {"city": "BANGLORE","postalCode": "319010000","stateProvince": "GA","line2": "", ' +
                '"line1": "1000 TWO TSYS WAY"},"accountTitle": "Test Primary","accountType": "CHECKING","name": "PRIMARY AC", ' +
                '"bankName": "CB&T A Div of Synovus BK","lastModifiedPaymentSource": "PMNTSRC","isBusinessAccount": true,"accountNumber": "98767681"' +
                '}]}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        String accid = 'TSYS_US';
        Test.startTest();
        Map<String, Object> params = GC_CA_Web_GetPayors.buildParams((GC_CA_Web_GetPayors.GetPayorResp) JSON.deserialize(paramTest, GC_CA_Web_GetPayors.GetPayorResp.class));
        GC_CA_Web_GetPayors.WebResponse respList = GC_CA_Web_GetPayors.getPayorsByPmtSrc((Map<String, Object>) JSON.deserializeUntyped(reqBody), accid);
        System.assert(respList != null);
        Test.stopTest();
    }

    @isTest
    static void testGetPayorsByPmtSrcFailure() {
        String reqBody ='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response ='{"detail":"The Resource you requested cannot be found. Please check your inputs","type":"INVALID_REQUEST","title":"Resource not found","status":"404"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        String accid = 'TSYS_US';
        Test.startTest();
        GC_CA_Web_GetPayors.WebResponse respList = GC_CA_Web_GetPayors.getPayorsByPmtSrc((Map<String, Object>) JSON.deserializeUntyped(reqBody), accid);
        System.assert(respList != null);
        Test.stopTest();
    }

    @isTest
    static void testGetPayorsByPmtSrc404() {
        String reqBody ='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response ='{"title":"test title","status":400,"detail":"detail","typev":"test error","errors":[{"field":"address","message":"bad address"}]}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,404));
        String accid = 'TSYS_US';
        Test.startTest();
        try{
            GC_CA_Web_GetPayors.WebResponse respList = GC_CA_Web_GetPayors.getPayorsByPmtSrc((Map<String, Object>) JSON.deserializeUntyped(reqBody), accid);
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
        }
        Test.stopTest();
    }
}