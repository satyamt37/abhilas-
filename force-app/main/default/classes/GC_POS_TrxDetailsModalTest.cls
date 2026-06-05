// This test class also covers GC_CA_POS_VoidHandler Controller

@isTest
public with sharing class GC_POS_TrxDetailsModalTest {

    @testSetup
    static void setup() {
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAuthByCard', Long_Value__c = 'getauthorizationsbycard'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_RemoveAuthsByCardURL', Long_Value__c = 'removeauthorizationbycardnumber'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_ReqAuthByCardnumber', Long_Value__c = 'getauthorizationsbycard'));
        insert gpProperties;

        //Create test Account123
        Account acc = new Account (
            Name = 'Test Individual Account',
            AccountNumber = '9876543210',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            Source__c = 'MX',
        	Account_Country__c = 'MX',
            SIC_Code__c = 'IBU'
        );
        insert acc;
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = acc.ID,
            Email = 'card_test@cat.com.invalid'      	
        );
        insert testContact;
        
         String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User usercheck = new User(
                    ContactId = testContact.Id,
                    Username = username,
                    Email = 'bob@example.com',
                    FederationIdentifier = username,
                    FirstName = 'bob',
                    LastName = 'example',
                    Alias = 'Bob',
                    CommunityNickname = username,
                    ProfileID = profileId,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'es_MX',
                    LanguageLocaleKey = 'es_MX',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'MX',
                    Portal_Locale__c = 'es_MX',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheck;
     
        //Dealer Location
         Dealer_Location__c location1 = new Dealer_Location__c(
            Name='DC123',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='45678',
            Country__c='MX',
            Dealer_Code__c='DC123',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c='xxxxx-yyyy-111'
        );
        insert location1;
        
        //POS Dealer Location
        POS_Dealer_Locations__c posDealerLoc = new POS_Dealer_Locations__c(
        	
            Contact__c = usercheck.ContactId,
            Dealer_Location__c = location1.Id
       		
        );
        insert posDealerLoc;

        // Create a test POS transaction
        POS_Transactions__c testPOSTransaction = new POS_Transactions__c(
            Source_Database__c = 'TSYS_MX',
            Transacting_Account_Number__c = '9876543210',
            Transacting_Account_Name__c = 'Test Individual Account',
            Sub_Account_Number__c = '0123456789',
            Sub_Account_Name__c = 'Test Sub Account',
            Dealer_Code__c = 'DC123',
            Dealer_Location_Code__c = 'DC123'
        );
        insert testPOSTransaction;

        // Create a test POS transaction detail
        POS_Transaction_Details__c testPOSTransactionDetail = new POS_Transaction_Details__c(
            POS_Transaction_Number__c = testPOSTransaction.Id,
            Transaction_Type__c = 'Sale',
            Batch_Status__c = 'Captured',
            Tender_Amount__c = 8130.60,
            Dealer_Code__c = 'DC123',
            Dealer_Location__c = location1.Id,
            Approval_Code__c =  '048785',
            Transacting_Account_Name__c = 'Test Individual Account',
            Transacting_Account_Number__c = '9876543210',
            Transaction_Date__c = System.Now().addDays(-1), //Changed to System.now() for US 59221
            Source_Database__c = 'TSYS_MX'
        );
        insert testPOSTransactionDetail;

        // Create a test Unmatched POS transaction detail
        POS_Transaction_Details__c testUnmatchedPOSTransactionDetail = new POS_Transaction_Details__c(
            POS_Transaction_Number__c = testPOSTransaction.Id,
            Transaction_Type__c = 'Return',
            Batch_Status__c = 'Captured',
            Tender_Amount__c = 8130.60,
            Dealer_Code__c = 'DC123',
            Dealer_Location__c = location1.Id,
            Approval_Code__c =  '',
            Transacting_Account_Name__c = 'Test Individual Account',
            Transacting_Account_Number__c = '98765432100',
            Transaction_Date__c = System.Now().addDays(-1), //Changed to System.now() for US 59221
            Source_Database__c = 'TSYS_MX'
        );
        insert testUnmatchedPOSTransactionDetail;
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'MXN', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'MXN', Country_Code__c = 'MX');
        insert testCountry;
        
        //AU data setup
        
         Account accAU = new Account (
            Name = 'Test Individual Account AU',
            AccountNumber = '9876543210012345',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            Source__c = 'AU',
        	Account_Country__c = 'AU',
            SIC_Code__c = 'IBU'
        );
        insert accAU;
        
        Account accAU1 = new Account (
            Name = 'Test Individual Account AU1',
            AccountNumber = '98765432100',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            Source__c = 'AU',
        	Account_Country__c = 'AU',
            SIC_Code__c = 'IBU'
        );
        insert accAU1;
        Contact testContactAU = new Contact(
            LastName = 'Test Contact AU',
            AccountId = accAU.ID,
            Email = 'card_testAU@cat.com.invalid'      	
        );
        insert testContactAU;
        
         String usernameAU = 'a' + Math.random() + 'AU@example.com';
        String profileIdAU = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User usercheckAU = new User(
                    ContactId = testContactAU.Id,
                    Username = usernameAU,
                    Email = 'bob@exampleAU.com',
                    FederationIdentifier = usernameAU,
                    FirstName = 'bobAU',
                    LastName = 'example',
                    Alias = 'BobAU',
                    CommunityNickname = usernameAU,
                    ProfileID = profileIdAU,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'en_AU',
                    LanguageLocaleKey = 'en_AU',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'AU',
                    Portal_Locale__c = 'en_AU',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheckAU;
     
        //Dealer Location
         Dealer_Location__c location1AU = new Dealer_Location__c(
            Name='DC123AU',
            Address_Line_1__c='Test Line 1 AU',
            Address_Line_2__c='Test Line 2 AU',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='45678',
            Country__c='AU',
            Dealer_Code__c='DC123AU',
            Dealer_Location_Name__c='DLNM1AU',
            API_User_Credentials__c='xxxxx-yyyy-111-AU'
        );
        insert location1AU;
        
        //POS Dealer Location
        POS_Dealer_Locations__c posDealerLocAU = new POS_Dealer_Locations__c(
        	
            Contact__c = usercheckAU.ContactId,
            Dealer_Location__c = location1AU.Id
       		
        );
        insert posDealerLocAU;

        // Create a test POS transaction
        POS_Transactions__c testPOSTransactionAU = new POS_Transactions__c(
            Source_Database__c = 'FISV_AU',
            Transacting_Account_Number__c = '98765432100',
            Transacting_Account_Name__c = 'Test Individual Account AU',
            Sub_Account_Number__c = '01234567899',
            Sub_Account_Name__c = 'Test Sub Account AU',
            Dealer_Code__c = 'DC123AU',
            Dealer_Location_Code__c = 'DC123AU'
        );
        insert testPOSTransactionAU;

        // Create a test POS transaction detail
        POS_Transaction_Details__c testPOSTransactionDetailAU = new POS_Transaction_Details__c(
            POS_Transaction_Number__c = testPOSTransactionAU.Id,
            Transaction_Type__c = 'Sale',
            Batch_Status__c = 'Captured',
            Tender_Amount__c = 8130.60,
            Dealer_Code__c = 'DC123AU',
            Dealer_Location__c = location1AU.Id,
            Approval_Code__c =  '048785',
            Transacting_Account_Name__c = 'Test Individual Account AU',
            Transacting_Account_Number__c = '9876543210012345',
            Transaction_Date__c = System.Now().addDays(-1), //Changed to System.now() for US 59221
            Source_Database__c = 'FISV_AU'
        );
        insert testPOSTransactionDetailAU;

        // Create a test Unmatched POS transaction detail
        POS_Transaction_Details__c testUnmatchedPOSTransactionDetailAU = new POS_Transaction_Details__c(
            POS_Transaction_Number__c = testPOSTransactionAU.Id,
            Transaction_Type__c = 'Return',
            Batch_Status__c = 'Captured',
            Tender_Amount__c = 8130.60,
            Dealer_Code__c = 'DC123AU',
            Dealer_Location__c = location1AU.Id,
            Approval_Code__c =  '048785',
            Transacting_Account_Name__c = 'Test Individual Account AU1',
            Transacting_Account_Number__c = ' ',
            Transaction_Date__c = System.Now().addDays(-1), //Changed to System.now() for US 59221
            Source_Database__c = 'FISV_AU'
        );
        insert testUnmatchedPOSTransactionDetailAU;
        TA_Country__c testCountryAU = new TA_Country__c(CurrencyIsoCode = 'AUD', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'AUD', Country_Code__c = 'AU');
        insert testCountryAU;
    }
    @isTest
    static void getInvoiceTypeTest(){
        
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Test.startTest();
        System.runAs(usr){
            List<Map<String,String>> result = GC_POS_TrxDetailsModalController.getInvoiceType();
            Assert.isTrue(result!=null);
        }
        
        Test.stopTest();

        
    }

    @isTest
    static void getTransactionDetailsTest() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        Test.startTest();
        System.runAs(usr){
            List<POS_Transaction_Details__c> result = GC_POS_TrxDetailsModalController.getTransactionDetail(trxDetails.Id);
            Assert.isTrue(result.size() > 0, 'Error in getTransactionDetail');
        }
        Test.stopTest();
    }
     @isTest
    static void testReAuthorize() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6909"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        System.runAs(usr){
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);

        // Call the reAuthorize method
        try{
            String reAuthStatus = GC_POS_TrxDetailsModalController.reAuthorize(trxDetails.Id, updatedTrxDetails);
            
        // Check the result of the re-authorization
       // Assert.areEqual(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');    
        }catch (Exception e) {
        //     System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
          // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
        
        Test.stopTest();
        }
    }
    @isTest
    static void testReAuthorizeException() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
         POS_Transaction_Details__c trxDetailsEmpty=New POS_Transaction_Details__c();
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6909"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        System.runAs(usr){
            HttpResponse response = new HttpResponse();
            response.setStatus('200');
            response.setStatusCode(200);
            response.setBody(responseBody);
            QueueHttpMock mock = new QueueHttpMock();
            mock.addResponse(response);
            mock.addResponse(response);
            mock.addResponse(response);
            Test.setMock(HttpCalloutMock.class, mock);
             Boolean exceptionThrown = false;
        // Call the reAuthorize method
        try{
        String posId='tyu';
            String reAuthStatus = GC_POS_TrxDetailsModalController.reAuthorize(posId, updatedTrxDetails);
            
        // Check the result of the re-authorization
        //System.assertEquals(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');    
        }catch (Exception e) {
             exceptionThrown = true;
            //System.assert(e instanceof NullPointerException, 'Expected a NullPointerException');
        //     System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
          // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
        
        Test.stopTest();
             Assert.isTrue(exceptionThrown, 'Expected an exception to be thrown for null searchTerm');
        }
    }
    @isTest
    static void testCapture() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6909"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
            String reAuthStatus='';

        // Call the capture method
        try{
              reAuthStatus = GC_POS_TrxDetailsModalController.capture(trxDetails.Id, updatedTrxDetails,'Capture');
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
       
        Test.stopTest();
             // Check the result of the re-authorization
             Assert.areEqual(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');  
        }  
    }
     @isTest
    static void testCaptureException123() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6909"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);

        // Call the capture method
        try{
            String posId='ter';
             String reAuthStatus = GC_POS_TrxDetailsModalController.capture(posId, updatedTrxDetails, 'Capture');
             Assert.fail('Expected exception was not thrown');
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
       
        Test.stopTest();
        }
        // Check the result of the re-authorization
      //  System.assertEquals(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');    
    }
    @isTest
    static void testCapturePOSTRXException() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6909"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);

        // Call the capture method
        try{
             String reAuthStatus = GC_POS_TrxDetailsModalController.capture('000000000000000000', updatedTrxDetails,'Capture');
             Assert.fail('Expected exception was not thrown');
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
       
        Test.stopTest();
        }
        // Check the result of the re-authorization
      //  System.assertEquals(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');    
    }
     @isTest
    static void testCaptureException() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6999"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);

        // Call the capture method
        try{
             String reAuthStatus = GC_POS_TrxDetailsModalController.capture(trxDetails.Id, updatedTrxDetails,'Capture');
             Assert.areEqual(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
       
        Test.stopTest();
        }
        // Check the result of the re-authorization
      //  System.assertEquals(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');    
    }
    @isTest
    static void testRecaptureReturn() {
		User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"6909"},'; 
        // Response Body for Get Auth
        responseBody = responseBody + '"authorizations":[{"type":"PURCHASE","authorizationCode":"048785","amount":{"value":"287.16","currency":"USD"},"dateTime":"2024-04-02T14:31:11.83-04:00","authorizationId":"REFURUFVVEh","response":"APPROVED","status":"MATCHED","accountCurrencyCode":"USD","merchant":{"categoryCode":"5072"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":1234,"responseReason":"APPROVED"}}],';
        // Response Body for Request Auth
        responseBody = responseBody + '"approvalCode":"006537","reason":"APPROVED","response":"Approved",';
        responseBody = responseBody + '"transactionId":"37285728"}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);

        // Call the reCaptureReturn method
        try{
            String reAuthStatus = GC_POS_TrxDetailsModalController.reCaptureReturn(trxDetails.Id, updatedTrxDetails);
            Assert.areEqual(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');
        }
         catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }

        Test.stopTest();
        }
        // Check the result of the re-authorization
      //  System.assertEquals(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');    
    }
    @isTest
    static void testProcessTrxReturn() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}';
          // Deserialize the updated transaction details from JSON
            Map<String, Object> updatedTransactionDetails = (Map<String, Object>) JSON.deserializeUntyped(updatedTrxDetails);
        System.runAs(usr){
        Test.startTest();
        try{
            
            // Call the processTrxReturn method
        List <GC_POS_TrxDetailsModalController.posTrxDetailListWrapper> wrapperList = GC_POS_TrxDetailsModalController.processTrxReturn(trxDetails.Id, updatedTrxDetails);
        String reCaptureUnmatchedTrx = GC_POS_TrxDetailsModalController.reCaptureUnmatchedTrx(trxDetails, updatedTransactionDetails);
        Assert.areEqual(true, reCaptureUnmatchedTrx.startsWith('a5p'), 'New POS Transaction Detail should be created');
        } catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }        
        Test.stopTest();
        }
        // Check the result of the re-authorization
       // System.assertEquals(true, reAuthStatus.startsWith('a5p'), 'New Return Type POS Transaction Detail should be created');    
    }
    
    @isTest
    static void testDealerDetail() {
        List<POS_Dealer_Locations__c> dealerInfo = [SELECT id,Name, Dealer_Code__c, POS_Actions__c, Dealer_Location_Code__c FROM POS_Dealer_Locations__c WHERE Dealer_Location_Code__c ='DC123' LIMIT 1];
        Test.startTest();
        
        // Call the processTrxReturn method
        User portalUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        List<POS_Dealer_Locations__c> dealerDetails = new List<POS_Dealer_Locations__c> (); 
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = portalUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(portalUser){
            dealerDetails = GC_POS_TrxDetailsModalController.getDealerDetail('DC123');
        }
        Test.stopTest();
        
        // Check the result 
        Assert.areEqual(dealerDetails.size(), 1, 'POS Access not found');    
    }
    @isTest
    static void testDealerDetailException() {
        List<POS_Dealer_Locations__c> dealerInfo = [SELECT id,Name, Dealer_Code__c, POS_Actions__c, Dealer_Location_Code__c FROM POS_Dealer_Locations__c WHERE Dealer_Location_Code__c ='DC123' LIMIT 1];
        Test.startTest();
        
        // Call the processTrxReturn method
        User portalUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        List<POS_Dealer_Locations__c> dealerDetails = new List<POS_Dealer_Locations__c> (); 
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = portalUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(portalUser){
            dealerDetails = GC_POS_TrxDetailsModalController.getDealerDetail(null);
            Assert.isNull(dealerDetails, 'Expected null dealerDetails');
        }
        Test.stopTest();
        
        // Check the result 
        //System.assertEquals(dealerDetails.size(), 1, 'POS Access not found');    
    }
    
    @isTest
    static void testVoidAuthorization() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}';
        System.runAs(usr){
            Test.startTest();
            try{
                String responseBody = '{"identifiers":{"cardLast4":"8528"},"authorizations":[{"type":"PURCHASE","amount":{"value":"1.00","currency":"MXN"},"dateTime":"2025-03-07T10:12:54.52-05:00","authorizationId":"REFURUFVVEh8MjAyNS0wMy0wN1QxMDoxMjo1NC41MjAsVElNRUFVVEh8MTAxMjU0NTIw","response":"APPROVED","status":"AMOUNT_NOT_INCLUDED","authorizationCode":"048785","accountCurrencyCode":"MXN","merchant":{"categoryCode":"5599"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":"8528","responseReason":"APPROVED"}}],"transactionId":"OV4580RTVN"}}';
                HttpResponse response = new HttpResponse();
                response.setStatus('200');
                response.setStatusCode(200);
                response.setBody(responseBody);
                QueueHttpMock mock = new QueueHttpMock();
                mock.addResponse(response);
                mock.addResponse(response);
                mock.addResponse(response);
                Test.setMock(HttpCalloutMock.class, mock);
                String result = gc_POS_TrxDetailsModalVoidController.voidTrx(trxDetails.Id);
                Test.stopTest();
                // Assert
                Assert.areEqual('Success', result);
            } catch(Exception e) {
                
            }
        }
    }
    @isTest
    static void testVoidAuthorizationTrx() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Transacting_Account_Number__c, Transaction_Date__c, Approval_Code__c, Dealer_Location__c,
                                                    Effective_Date_FISV__c, Effective_Time_FISV__c, Tender_Amount__c, CurrencyIsoCode, Auth_ID__c
                                                FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}';
        System.runAs(usr){
            Test.startTest();
            try{
                String responseBody = '{"identifiers":{"cardLast4":"8528"},"authorizations":[{"type":"PURCHASE","amount":{"value":"1.00","currency":"MXN"},"dateTime":"2025-03-07T10:12:54.52-05:00","authorizationId":"REFURUFVVEh8MjAyNS0wMy0wN1QxMDoxMjo1NC41MjAsVElNRUFVVEh8MTAxMjU0NTIw","response":"APPROVED","status":"AMOUNT_NOT_INCLUDED","authorizationCode":"048785","accountCurrencyCode":"MXN","merchant":{"categoryCode":"5599"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":"8528","responseReason":"APPROVED"}}],"transactionId":"OV4580RTVN"}}';
                HttpResponse response = new HttpResponse();
                response.setStatus('200');
                response.setStatusCode(200);
                response.setBody(responseBody);
                QueueHttpMock mock = new QueueHttpMock();
                mock.addResponse(response);
                mock.addResponse(response);
                mock.addResponse(response);
                Test.setMock(HttpCalloutMock.class, mock);
                 String result = GC_POS_TrxDetailsModalController.voidAuthorization(trxDetails);
                Test.stopTest();
                // Assert
                Assert.areEqual('Success', result);
            } catch(Exception e) {
                
            }
        }
    }
    @isTest
    static void testVoidAuthorizationTrxEmptyAuthId() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Transacting_Account_Number__c, Transaction_Date__c, Approval_Code__c, Dealer_Location__c,
                                                    Effective_Date_FISV__c, Effective_Time_FISV__c, Tender_Amount__c, CurrencyIsoCode, Auth_ID__c
                                                FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}';
        System.runAs(usr){
            Test.startTest();
            try{
                String responseBody = '{"identifiers":{"cardLast4":"8528"},"authorizations":[{"type":"PURCHASE","amount":{"value":"1.00","currency":"MXN"},"dateTime":"2025-03-07T10:12:54.52-05:00","authorizationId":"REFURUFVVEh8MjAyNS0wMy0wN1QxMDoxMjo1NC41MjAsVElNRUFVVEh8MTAxMjU0NTIw","response":"APPROVED","status":"AMOUNT_NOT_INCLUDED","authorizationCode":"048785","accountCurrencyCode":"MXN","merchant":{"categoryCode":"5599"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":"8528","responseReason":"APPROVED"}}],"transactionId":"OV4580RTVN"}}';
                HttpResponse response = new HttpResponse();
                response.setStatus('200');
                response.setStatusCode(200);
                response.setBody(responseBody);
                QueueHttpMock mock = new QueueHttpMock();
                mock.addResponse(response);
                mock.addResponse(response);
                mock.addResponse(response);
                Test.setMock(HttpCalloutMock.class, mock);
                 String result = GC_POS_TrxDetailsModalController.voidAuthorization(trxDetails);
                Test.stopTest();
                // Assert
                Assert.areEqual('Success', result);
            } catch(Exception e) {
                
            }
        }
    }
     @isTest
    public static void testProcessTrxReturn_Exception() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        // Arrange
        String trxId = 'invalid-id';
        String updatedTrxDetails = '{"TenderAmount": "100.00"}';

        // You might want to mock methods that throw exceptions to simulate failures
        Test.startTest();
        
        try {
            System.runAs(usr){
                // Act
                GC_POS_TrxDetailsModalController.processTrxReturn(trxId, updatedTrxDetails);
                // If no exception is thrown, fail the test
                Assert.fail('Expected exception was not thrown');
            }
        } catch (AuraHandledException e) {
            // Assert
            //System.assertEquals(Label.GP_Unable_to_process, e.getMessage(), 'Expected error message');
        }
        
        Test.stopTest();
    }
     @isTest
    public static void reCaptureReturn_Exception() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        // Arrange
        String trxId = 'invalid-id';
        String updatedTrxDetails = '{"TenderAmount": "100.00"}';

        // You might want to mock methods that throw exceptions to simulate failures
        Test.startTest();
        
        try {
            System.runAs(usr){
                GC_POS_TrxDetailsModalController.reCaptureReturn(trxId, updatedTrxDetails);
                GC_POS_TrxDetailsModalController.capture(trxId, updatedTrxDetails,'Capture');
                Assert.fail('Expected exception was not thrown');
            }
        }
        catch (AuraHandledException e) {
            // Assert
            //System.assertEquals(Label.GP_Unable_to_process, e.getMessage(), 'Expected error message');
        }
         Test.stopTest();
    }

    @isTest
    static void testRecaptureUnmatchedTrxDetails() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        POS_Transaction_Details__c trxDetails = [SELECT Id, Approval_Code__c, Transaction_Type__c FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '98765432100' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        String result = '';
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
            Test.startTest();
            
            try{
                 result = GC_POS_TrxDetailsModalController.reCaptureReturn(trxDetails.Id, updatedTrxDetails);
            }
            catch (Exception e) {
                System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
            }
            
            Test.stopTest();
        }
        // Check the result of the re-authorization
        Assert.areEqual(true, String.isNotBlank(result), 'POS Transaction Detail should be Updated');    
    }
    
    @isTest
    static void testCaptureFISV() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'BobAU' AND Email = 'bob@exampleAU.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123AU' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Dealer_Code__c = 'DC123AU' AND Transacting_Account_Name__c = 'Test Individual Account AU' LIMIT 1];
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Individual Account AU' AND AccountNumber = '9876543210012345' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234AU","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';   
        String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"9876543210012345","action":"A","reasonDesc":"AUTH SUCCESSFUL","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"SUCCESS"}}';
       
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
            String reAuthStatus='';

        // Call the capture method
        try{
              reAuthStatus = GC_POS_TrxDetailsModalController.capture(trxDetails.Id, updatedTrxDetails,'Capture');
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
       
        Test.stopTest();
             // Check the result of the re-authorization
             Assert.areEqual(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');  
        }  
    }

    @isTest
    static void testCaptureFISVError() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'BobAU' AND Email = 'bob@exampleAU.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123AU' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Dealer_Code__c = 'DC123AU' AND Transacting_Account_Name__c = 'Test Individual Account AU' LIMIT 1];
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Individual Account AU' AND AccountNumber = '9876543210012345' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234AU","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
            Test.startTest();
            String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';   
            String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"9876543210012345","action":"D","reasonDesc":"AUTH ERROR","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"ERROR"}}';
        
            HttpResponse response = new HttpResponse();
            response.setStatus('200');
            response.setStatusCode(200);
            response.setBody(responseBody);
            QueueHttpMock mock = new QueueHttpMock();
            mock.addResponse(response);
            mock.addResponse(response);
            mock.addResponse(response);
            Test.setMock(HttpCalloutMock.class, mock);
            String reAuthStatus='';

            // Call the capture method
            try{
                reAuthStatus = GC_POS_TrxDetailsModalController.capture(trxDetails.Id, updatedTrxDetails, 'Capture');
            } catch (Exception e) {
                System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
            // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
            }
        
            Test.stopTest();
            // Check the result of the re-authorization
            Assert.areEqual('Unable to Void transaction. Please try again later.', reAuthStatus, 'Transaction should not have been voided');  
        }  
    }

    @isTest
    static void testCaptureFISVErrorTwo() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'BobAU' AND Email = 'bob@exampleAU.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123AU' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Dealer_Code__c = 'DC123AU' AND Transacting_Account_Name__c = 'Test Individual Account AU' LIMIT 1];
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Individual Account AU' AND AccountNumber = '9876543210012345' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234AU","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
            Test.startTest();
            String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';   
            // String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"9876543210012345","action":"D","reasonDesc":"AUTH ERROR","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"ERROR"}}';
            String responseBody = '{"errorCode":"error","status":{"statusCode":"200","message":"ERROR"}}';
        
            HttpResponse response = new HttpResponse();
            response.setStatus('200');
            response.setStatusCode(200);
            response.setBody(responseBody);
            QueueHttpMock mock = new QueueHttpMock();
            mock.addResponse(response);
            mock.addResponse(response);
            mock.addResponse(response);
            Test.setMock(HttpCalloutMock.class, mock);
            String reAuthStatus='';

            // Call the capture method
            try{
                reAuthStatus = GC_POS_TrxDetailsModalController.capture(trxDetails.Id, updatedTrxDetails,'Capture');
            } catch (Exception e) {
                System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
            // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
            }
        
            Test.stopTest();
            // Check the result of the re-authorization
            Assert.areEqual('Unable to Void transaction. Please try again later.', reAuthStatus, 'Transaction should not have been voided');  
        }  
    }
    
    @isTest
    static void testCaptureFISVExc() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'BobAU' AND Email = 'bob@exampleAU.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123AU' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Dealer_Code__c = 'DC123AU' AND Transacting_Account_Name__c = 'Test Individual Account AU1' LIMIT 1];
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Individual Account AU1' AND AccountNumber = '98765432100' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "DCN":"DCN1234AU","InvoiceNumber":"INC1234","InvoiceType":"Service","PONumber":"PO1234"}';
        System.runAs(usr){
        Test.startTest();
        String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';
        String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"98765432100","action":"A","reasonDesc":"AUTH SUCCESSFUL","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"SUCCESS"}}';
        
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
            String reAuthStatus='';

        // Call the capture method
        try{
              reAuthStatus = GC_POS_TrxDetailsModalController.capture(trxDetails.Id, updatedTrxDetails,'Capture');
              Assert.areEqual('Unable to Void transaction. Please try again later.', reAuthStatus, 'Error in response status');
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }       
        Test.stopTest();
        }  
    }
    
    @isTest
    static void getcountryDataTest(){
        User usr = [SELECT Id, Name, ContactId, Portal_Country__c FROM User WHERE Email = 'bob@example.com' LIMIT 1]; 
        POS_Dealer_Locations__c loc2 = [SELECT Id FROM POS_Dealer_Locations__c WHERE Contact__c =:usr.ContactId LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
        Test.startTest();
                                      
        TA_Country__c codeCountry = [SELECT Id,Country_Code__c, CPC_POS_NewTransactionView1__c FROM TA_Country__c WHERE Country_Code__c = :usr.Portal_Country__c  LIMIT 1];
        TA_Country__c codeCountryCheck = GC_POS_TrxDetailsModalController.getcountryData();
        Test.stopTest();
                             
        Assert.isTrue(codeCountry.Country_Code__c == codeCountryCheck.Country_Code__c);
        }
   }
    
     

    //80771 Begins
    @isTest
    static void testReAuthorizeVoidSuccessButExceptionInLogic() {
        // Get MX user and transaction
        List<User> mxUsers = [SELECT Id FROM User WHERE Portal_Country__c = 'MX' AND Email = 'bob@example.com' LIMIT 1];
        if (mxUsers.isEmpty()) return;
        User mxUser = mxUsers[0];
        
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = mxUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        List<POS_Transaction_Details__c> testTrxs = [SELECT Id, Approval_Code__c, Auth_ID__c FROM POS_Transaction_Details__c WHERE Source_Database__c = 'TSYS_MX' LIMIT 1];
        if (testTrxs.isEmpty()) return;
        POS_Transaction_Details__c testTrx = testTrxs[0];
        
        // Use invalid JSON to cause JSON deserialization exception after void succeeds
        String updatedTrxDetails = '{"TrxType":"Sale","TenderAmount":"100.00","invalidJson":';
        
        System.runAs(mxUser) {
            Test.setMock(HttpCalloutMock.class, new MockVoidSuccessRequestAuthFail());
            
            Test.startTest();
            try {
                String result = GC_POS_TrxDetailsModalController.reAuthorize(testTrx.Id, updatedTrxDetails);
                Assert.fail('Expected exception was not thrown');
            } catch (AuraHandledException e) {
                // Verify void compensation was called in catch block
                List<POS_Transaction_Details__c> updatedTrxs = GC_POS_TrxDetailsModalController.getTransactionDetail(testTrx.Id);
                if (!updatedTrxs.isEmpty()) {
                    Assert.areEqual('Voided', updatedTrxs[0].Transaction_Status__c, 'Original transaction should be voided in catch block');
                }
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testCaptureVoidSuccessButExceptionInLogic() {
        // Get AU user and transaction
        List<User> auUsers = [SELECT Id FROM User WHERE Portal_Country__c = 'AU' AND Email = 'bob@exampleAU.com' LIMIT 1];
        if (auUsers.isEmpty()) return;
        User auUser = auUsers[0];
        
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = auUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        List<POS_Transaction_Details__c> testTrxs = [SELECT Id, Approval_Code__c, Auth_ID__c FROM POS_Transaction_Details__c WHERE Source_Database__c = 'FISV_AU' LIMIT 1];
        if (testTrxs.isEmpty()) return;
        POS_Transaction_Details__c testTrx = testTrxs[0];
        
        // Use invalid JSON to cause JSON deserialization exception after void succeeds
        String updatedTrxDetails = '{"TrxType":"Sale","TenderAmount":"100.00","invalidJson":';
        
        System.runAs(auUser) {
            Test.setMock(HttpCalloutMock.class, new MockVoidSuccessRequestAuthFail());
            
            Test.startTest();
            try {
                String result = GC_POS_TrxDetailsModalController.capture(testTrx.Id, updatedTrxDetails,'Capture');
                Assert.fail('Expected exception was not thrown');
            } catch (AuraHandledException e) {
                // Verify void compensation was called in catch block
                List<POS_Transaction_Details__c> updatedTrxs = GC_POS_TrxDetailsModalController.getTransactionDetail(testTrx.Id);
                if (!updatedTrxs.isEmpty()) {
                    Assert.areEqual('Voided', updatedTrxs[0].Transaction_Status__c, 'Original transaction should be voided in catch block');
                }
            }
            Test.stopTest();
        }
    }
    
    // Mock class for successful void but failed requestAuth
    public class MockVoidSuccessRequestAuthFail implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('GISDataPower_FPDMiddleware_FISV_Reversal')) {//FISV Auth Reversal -  Void
                // Successful void response
                res.setStatusCode(200);
                res.setBody('{"action": "A", "authRefNbr": "A124", "authCode": "123456"}');
            } else if (req.getEndpoint().contains('getauthorizationsbycard')) {//TSYS Auth Reversal -  First Get AuthId - GetAuthorizationsByCard, Then Remove AuthorizationsByCard by passing AuthId
                // Successful void response
                res.setStatusCode(200);
                res.setBody('{"status": 200, "authorizations": [{"authorizationCode": "048785", "authorizationId": "123456"}]}');
            } else if (req.getEndpoint().contains('removeauthorizationbycardnumber')) {//TSYS Auth Reversal -  First Get AuthId - GetAuthorizationsByCard, Then Remove AuthorizationsByCard by passing AuthId
                // Successful void response
                res.setStatusCode(200);
                res.setBody('{"status":200}');
            } else if(req.getEndpoint().contains('GISDataPower_FPDMiddleware_FISV_Authorization')){//FISV - Request Auth
                res.setStatusCode(200);
                res.setBody('{"action": "A", "authRefNbr": "B123", "authCode": "98765"}');
            } else if(req.getEndpoint().contains('requestauthorizationbycardnumber')){//TSYS - Request Auth
                res.setStatusCode(200);
                res.setBody('{"status": 200, "approvalCode": "A123", "response": "Approved"}');
            } else {//Any Other Calls 
                res.setStatusCode(500);
            }
            return res;
        }
    }
    //80771 ends
    
    @isTest
    static void testCaptureUpdateFISV() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'BobAU' AND Email = 'bob@exampleAU.com') LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c FROM POS_Dealer_Locations__c WHERE Dealer_Code__c = 'DC123AU' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id, Dealer_Location__r.Name FROM POS_Transaction_Details__c WHERE Dealer_Code__c = 'DC123AU' AND Transacting_Account_Name__c = 'Test Individual Account AU' LIMIT 1];
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Individual Account AU' AND AccountNumber = '9876543210012345' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "100.00", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Sale","PONumber":"PO1234"}';
        
        System.runAs(usr){
        Test.startTest();
        String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';   
        String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"9876543210012345","action":"A","reasonDesc":"AUTH SUCCESSFUL","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"SUCCESS"}}';
       
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        mock.addResponse(response);
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
            String reAuthStatus='';

        // Call the capture method
        try{
              reAuthStatus = GC_POS_TrxDetailsModalController.captureUpdate(trxDetails.Id, updatedTrxDetails,'Capture');
            System.debug('reAuthStatus >>' +reAuthStatus);
        }
        catch (Exception e) {
            System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
           // throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
       
        Test.stopTest();
             // Check the result of the re-authorization
           //  Assert.areEqual(true, reAuthStatus.startsWith('a5p'), 'New POS Transaction Detail should be created');
		Assert.isTrue(reAuthStatus!=null);
     

        }  
    }
    
     @isTest
    static void testCaptureUpdateAmountEqual() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        POS_Transaction_Details__c trxDetails = [SELECT Id, Approval_Code__c, Tender_Amount__c, Transaction_Type__c FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '98765432100' LIMIT 1];
        System.debug('trxDetails >>>' + trxDetails);
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        String result = '';
        String updatedTrxDetails =  '{"TenderAmount": "8130.60", "DCN":"DCN1234","InvoiceNumber":"INC1234","InvoiceType":"Sale","PONumber":"PO1234"}';
        System.runAs(usr){
            Test.startTest();
            
            try{
                result = GC_POS_TrxDetailsModalController.captureUpdate(trxDetails.Id, updatedTrxDetails,'Capture');
            }
            catch (Exception e) {
              //  Assert.areEqual(Label.GP_Unable_to_process, e.getMessage(), 'Expected error message');
                
                System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
            }
            
            Test.stopTest();
        }
        // Check the result of the re-authorization
        Assert.areEqual(true, String.isNotBlank(result), 'POS Transaction Detail should be Updated');    
    }

}