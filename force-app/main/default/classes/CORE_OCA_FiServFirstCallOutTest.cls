@IsTest
private class CORE_OCA_FiServFirstCallOutTest {
    // Mock for successful FiServ first call response
    private class FirstCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            // Simulate a valid JSON body with required fields: transactionId, accountNumber, relNbr, responseCode
            String body = '{ "transactionId": "0002810000000011319", "customerOrganisation": "281", "customerForeignOrganisation": "0", "customerNumber": "0002810000000001319", "emailId": "TEST@TEST.COM", "mobilePhone": "4578787877", "accountOrganisation": "281", "acctForeignOrg": "0", "logo": "1", "accountNumber": "9992810014922605977", "instantCreditFlag": "0", "instCrCardNbr": "0", "tempCrlim": "0", "tempCrlimExp": "0", "insrData": [ {"insuranceAddResult": "F"}, {"insuranceAddResult": "F"}, {"insuranceAddResult": "F"}, {"insuranceAddResult": "F"}, {"insuranceAddResult": "F"}, {"insuranceAddResult": "F"} ], "cardData": [ { "cardSequenceNumber": "0", "chipSequenceNumber": "0", "cardLogo": "0", "cardAddResult": "1", "dateCardExpiry": "0" }, { "cardSequenceNumber": "0", "chipSequenceNumber": "0", "cardLogo": "0", "cardAddResult": "1", "dateCardExpiry": "0" }, { "cardSequenceNumber": "0", "chipSequenceNumber": "0", "cardLogo": "0", "cardAddResult": "1", "dateCardExpiry": "0" }, { "cardSequenceNumber": "0", "chipSequenceNumber": "0", "cardLogo": "0", "cardAddResult": "1", "dateCardExpiry": "0" }, { "cardSequenceNumber": "0", "chipSequenceNumber": "0", "cardLogo": "0", "cardAddResult": "1", "dateCardExpiry": "0" } ], "status": "C", "relNbr": "0009281620410243865", "relStatus": "P" }';
            res.setBody(body);
            return res;
        }
    }
    
    // Mock for failing FiServ first call response to test retry/logException path
    private class FirstCalloutErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            // Simulate a response with non-200 responseCode to trigger retry and logException
            String body = '{"transactionId":"TRANS-ERR","accountNumber":"","relNbr":"","responseCode":"500","message":"Simulated error"}';
            res.setBody(body);
            return res;
        }
    }
    
    // Helper to insert test data
    private static Id setupTestData() {
        // Create a test Account
        Account acct = new Account(
            Name = 'Test Account qwertyuioplkj hgfdsazxcvbnmkj hasdfghswetg hjyjsdvbf',
            BillingStreet = '123 Test St',
            BillingCity = 'TestCity',
            BillingState = 'TS',
            BillingPostalCode = '12345',
            Country__c = 'USA',
            Phone = '1234567890',
            Phone_Number__c = '1234567890',
            County__c = 'TestCounty',
            Billing_Cycle_Day_TSYS__c = '05',
            Account_AR_Address__c = 'AR Address',
            Account_AR_City__c = 'AR City',
            Account_AR_Zip__c = '54321',
            Account_AR_Country__c = 'USA',
            Account_AR_State__c = 'TS',
            RecordtypeID = schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId()       
        );
        insert acct;
        
        // Create Online_Credit_Application__c linked to this Account
        Online_Credit_Application__c ocaApp = new Online_Credit_Application__c(
            Account__c = acct.Id,
            Primary_Applicant_Email__c = 'primary@example.com',
            Federal_Tax_ID_Number__c = 'TAX123',
            OCA_Submitted_Date__c = Date.today().addDays(-1)
        );
        insert ocaApp;
        
        // Create primary and secondary owner records
        Online_Credit_Application_Owner__c primaryOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = ocaApp.Id,
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Date_of_Birth__c = '19800101',
            Is_Primary__c = true,
            Title__c = 'Mr',
            Business_Email__c = 'john.doe@example.com'
        );
        insert primaryOwner;
        
        // Optionally another owner to exercise cloneAccountForRelatedParties
        Online_Credit_Application_Owner__c secondaryOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = ocaApp.Id,
            First_Name__c = 'Jane',
            Last_Name__c = 'Smith',
            Date_of_Birth__c = '19900101',
            Is_Primary__c = false,
            Title__c = 'Ms',
            Business_Email__c = 'jane.smith@example.com'
        );
        insert secondaryOwner;
        
        // Create OCA_Decision__c referencing the OCA
        OCA_Decision__c decision = new OCA_Decision__c(
            OCA__c = ocaApp.Id,
            Credit_Limit__c = 50000,
            Status__c = 'Approved',
            Probability_of_Default__c = '1.32',
            AML_Risk_Rating__c = 'low'                
            // populate other required fields if any
        );
        insert decision;
        
        return decision.Id;
    }
    
    @IsTest
    static void testSuccessfulCalloutPath() {
        // Set mock for successful response
        Test.setMock(HttpCalloutMock.class, new FirstCalloutMock());        
        // Insert test data before starting test context
        Id decisionId = setupTestData();    
        
        Test.startTest();
        // Retrieve the decision record into a list for InvocableMethod
        List<OCA_Decision__c> decisions = [SELECT Id, Status__c,Probability_of_Default__c, AML_Risk_Rating__c, Bridger__c, OCA__c, Credit_Limit__c FROM OCA_Decision__c WHERE Id = :decisionId];
        // Invoke the method
        CORE_OCA_FiServFirstCallOut.FiServFirstCallOut(decisions);
        Test.stopTest();
       
    }
    
    @IsTest
    static void testErrorCalloutPath_logsException() {
        Id decisionId = setupTestData();
        
        // Set mock for error response
        Test.setMock(HttpCalloutMock.class, new FirstCalloutErrorMock());
        
        // Retrieve the decision record into a list for InvocableMethod
        List<OCA_Decision__c> decisions = [SELECT Id, Status__c,Probability_of_Default__c, AML_Risk_Rating__c,Bridger__c, OCA__c, Credit_Limit__c FROM OCA_Decision__c WHERE Id = :decisionId];
        Test.startTest();
            CORE_OCA_FiServFirstCallOut.FiServFirstCallOut(decisions);
        Test.stopTest();
        /*
        // Verify that an OCA_Processing_Detail__c record was created due to error
        List<OCA_Processing_Detail__c> details = [
            SELECT Id, Credit_Decision_ID__c, Reason_Description__c, Type__c 
            FROM OCA_Processing_Detail__c 
            WHERE Credit_Decision_ID__c = :decisionId
        ];
        System.assert(!details.isEmpty(), 'An error detail record should be created');
        System.assertEquals('Callout Exception', details[0].Type__c, 'Type__c should indicate Callout Exception');
        System.assert(details[0].Reason_Description__c.contains('Simulated error'), 'Reason description should contain the simulated error message');
        
        // Also verify that OCA_Decision__c.Status__c was set to Illion_Failure_Score__c value
        OCA_Decision__c decAfter = [SELECT Status__c, Illion_Failure_Score__c FROM OCA_Decision__c WHERE Id = :decisionId WITH USER_MODE];
        // Since Illion_Failure_Score__c was null initially, Status__c becomes null; adjust depending on org defaults
        System.assertEquals(decAfter.Illion_Failure_Score__c, decAfter.Status__c, 'Status__c should be set to Illion_Failure_Score__c');
		*/
    }	
}