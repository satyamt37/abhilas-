@isTest
private class GC_CA_Web_DeletePayorTest {
    @TestSetup
    static void makeData(){
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DeletePayorURL';
        prop2.Long_Value__c = '/removepayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
    }
    
    @isTest
    static void testSubmitDeletePayor() {
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
    	String response='{"payorDeleted":true,"transactionId":"219508433433233231614950257636"}';
        String accid = 'TSYS_US';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_Web_DeletePayor.submitDeletePayor((Map<String, Object>) JSON.deserializeUntyped(reqBody), accid);
        Test.stopTest();
        System.assertNotEquals(null, respList);
    }

    @isTest
    static void testSubmitDeletePayorBadResponse() {
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
        String response='{"isSuccess":false,"message":"Some error.","resp":{"payorDeleted":false,"transactionId":"219508433433233231614950257636"},"statusCode":400}';
        String accid = 'TSYS_US';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,400));
        Test.startTest();
        try {
            GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_Web_DeletePayor.submitDeletePayor((Map<String, Object>) JSON.deserializeUntyped(reqBody), accid);
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testSubmitAddPayorError() {
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
        String response='{"title":"test title","status":400,"detail":"detail","typev":"test error","errors":[{"field":"address","message":"bad address"}]}';
        String accid = 'TSYS_US';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_Web_DeletePayor.submitDeletePayor((Map<String, Object>) JSON.deserializeUntyped(reqBody), accid);
        Test.stopTest();
        System.assertNotEquals(null, respList);
    }
}