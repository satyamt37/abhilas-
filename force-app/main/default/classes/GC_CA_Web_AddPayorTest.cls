@isTest
private class GC_CA_Web_AddPayorTest {
    @TestSetup
    static void makeData(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_AddPayorURL';
        prop2.Long_Value__c = '/addpayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
    }

    @isTest
    static void testSubmitAddPayor() {
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(reqBody);
        String response='{"isSuccess":true,"message":"Payor added successfully.","resp":{"payorAdded":"true"},"statusCode":200}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        GC_CA_Web_AddPayor.WebResponse respList= GC_CA_Web_AddPayor.submitAddPayor(paramMap, 'TSYS_US');
        Test.stopTest();
        System.assertNotEquals(null, respList);
    }

    @isTest
    static void testSubmitAddPayorBadResponse() {
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(reqBody);
        String response='{"isSuccess":false,"message":"Some error.","resp":{"payorAdded":"false"},"statusCode":400}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,400));
        Test.startTest();
        try {
            GC_CA_Web_AddPayor.WebResponse respList= GC_CA_Web_AddPayor.submitAddPayor(paramMap, 'TSYS_US');
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testSubmitAddPayorError() {
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(reqBody);
        String response='{"error":{"title":"test title","status":400,"detail":"detail","typev":"test error","errors":[{"field":"address","message":"bad address"}]}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        GC_CA_Web_AddPayor.WebResponse respList= GC_CA_Web_AddPayor.submitAddPayor(paramMap, 'TSYS_US');
        Test.stopTest();
        System.assertNotEquals(null, respList);
    }
}