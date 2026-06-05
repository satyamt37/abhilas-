/*<!--
- @author  CAT FI PERFICIENT
- @date    21 APR 2025
- @group 
-
- @description
- Test Class for GC_SMCEmailInvocation and GC_SMCSendEmail
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 21 APR 2025     CAT FI PERFICIENT         Initial Creation
-->*/
@isTest
private class GC_SMCSendEmailTest {
    // Mock class to simulate HTTP response
    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"eventInstanceId": "evt123", "message": "Success", "status": "OK", "errorcode": null, "statusCode": 200}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest static void validateSendEmail() {
        // Set mock response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact testContact = GC_TestUtil.createContact(testAccount); 
        MCF_Secure_Message_Center__c testMessage = GC_TestUtil.createSecureMessageCenter(testAccount ,testContact);
        System.debug('SecureMessageTestDetails: '+testMessage);
         // Create test GP_Properties__c records
        GP_Properties__c sandboxProp = new GP_Properties__c(
            Name = 'GC_SMC_EventDefinitionKey_Sandbox',
            Long_Value__c = 'SandboxKey'
        );
        insert sandboxProp;

        GP_Properties__c prodProp = new GP_Properties__c(
            Name = 'GC_SMC_EventDefinitionKey_Prod',
            Long_Value__c = 'ProdKey'
        );
        insert prodProp;
        GC_SMCEmailInvocation.sendSMCEmail(new List<Id>{testMessage.Id});
        Test.stopTest();
         // Validate status update
        MCF_Secure_Message_Center__c updatedSM = [SELECT Id, Secure_Message_Email_Status__c FROM MCF_Secure_Message_Center__c WHERE Id = :testMessage.Id];
        System.assertEquals('Sent', updatedSM.Secure_Message_Email_Status__c);
    }
    
}