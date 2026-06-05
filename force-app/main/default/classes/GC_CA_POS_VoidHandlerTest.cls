@isTest
public class GC_CA_POS_VoidHandlerTest {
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
            List<POS_Transaction_Details__c> posTransactionDetails = GC_POS_TrxDetailsModalController.getTransactionDetail(trxDetails.Id);
            POS_Transaction_Details__c posTransactionDetail = posTransactionDetails[0];
            String responseBody = '{"identifiers":{"cardLast4":"8528"},"authorizations":[{"type":"PURCHASE","amount":{"value":"1.00","currency":"MXN"},"dateTime":"2025-03-07T10:12:54.52-05:00","authorizationId":"REFURUFVVEh8MjAyNS0wMy0wN1QxMDoxMjo1NC41MjAsVElNRUFVVEh8MTAxMjU0NTIw","response":"APPROVED","status":"AMOUNT_NOT_INCLUDED","authorizationCode":"048785","accountCurrencyCode":"MXN","merchant":{"categoryCode":"5599"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":"8528","responseReason":"APPROVED"}}],"transactionId":"OV4580RTVN"}}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
            //List<Dealer_Location__c> lstDealerLocation = new TrxInfo().getDealerLocationDetails(posTransactionDetail.Dealer_Location__c);
            GC_CA_POS_APIGenericJSON.APIRequest jsonRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
            jsonRequest.accountNumber = posTransactionDetail.Transacting_Account_Number__c;
            jsonRequest.transactionDate = String.valueOf(posTransactionDetail.Transaction_Date__c);
            jsonRequest.effectiveDate = posTransactionDetail.Effective_Date_FISV__c;
            jsonRequest.timeval = posTransactionDetail.Effective_Time_FISV__c;
            jsonRequest.approvalCode = posTransactionDetail.Approval_Code__c;
            jsonRequest.amount = String.valueOf(posTransactionDetail.Tender_Amount__c);
            jsonRequest.authorizationCurrency = posTransactionDetail.CurrencyIsoCode;
            //jsonRequest.storeNbr = lstDealerLocation[0].Merchant_ID__c;
            jsonRequest.authId = posTransactionDetail.Auth_ID__c;
            GC_CA_POS_APIGenericJSON.APIResponse response = GC_CA_POS_VoidHandler.getVoidRequest(jsonRequest);
            Assert.isTrue(response.isSuccess, 'Error in response');
            Test.stopTest();
        }
    }
    @isTest
    static void testVoidAuthorizationAUError() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@exampleAU.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210012345' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}';
        System.runAs(usr){
            Test.startTest();
            List<POS_Transaction_Details__c> posTransactionDetails = GC_POS_TrxDetailsModalController.getTransactionDetail(trxDetails.Id);
            POS_Transaction_Details__c posTransactionDetail = posTransactionDetails[0];
            String responseBody = '{"identifiers":{"cardLast4":"8528"},"authorizations":[{"type":"PURCHASE","amount":{"value":"1.00","currency":"MXN"},"dateTime":"2025-03-07T10:12:54.52-05:00","authorizationId":"REFURUFVVEh8MjAyNS0wMy0wN1QxMDoxMjo1NC41MjAsVElNRUFVVEh8MTAxMjU0NTIw","response":"APPROVED","status":"AMOUNT_NOT_INCLUDED","authorizationCode":"048785","accountCurrencyCode":"MXN","merchant":{"categoryCode":"5599"},"authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","diversionIndicator":false,"processingInformation":"NORMAL_PROCESSING","meta":{"originalCardNumber":"8528","responseReason":"APPROVED"}}],"transactionId":"OV4580RTVN"}}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
            //List<Dealer_Location__c> lstDealerLocation = new TrxInfo().getDealerLocationDetails(posTransactionDetail.Dealer_Location__c);
            GC_CA_POS_APIGenericJSON.APIRequest jsonRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
            jsonRequest.accountNumber = posTransactionDetail.Transacting_Account_Number__c;
            jsonRequest.transactionDate = String.valueOf(posTransactionDetail.Transaction_Date__c);
            jsonRequest.effectiveDate = posTransactionDetail.Effective_Date_FISV__c;
            jsonRequest.timeval = posTransactionDetail.Effective_Time_FISV__c;
            jsonRequest.approvalCode = posTransactionDetail.Approval_Code__c;
            jsonRequest.amount = String.valueOf(posTransactionDetail.Tender_Amount__c);
            jsonRequest.authorizationCurrency = posTransactionDetail.CurrencyIsoCode;
            //jsonRequest.storeNbr = lstDealerLocation[0].Merchant_ID__c;
            jsonRequest.authId = posTransactionDetail.Auth_ID__c;
            GC_CA_POS_APIGenericJSON.APIResponse response = GC_CA_POS_VoidHandler.getVoidRequest(jsonRequest);
            Assert.isFalse(response.isSuccess, 'Error in response');
            Test.stopTest();
        }
    }

    @isTest
    static void testVoidAuthorizationAUSuccess() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@exampleAU.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Transaction_Details__c trxDetails = [SELECT Id FROM POS_Transaction_Details__c WHERE Transacting_Account_Number__c = '9876543210012345' LIMIT 1];
        String updatedTrxDetails = '{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}';
        System.runAs(usr){
            Test.startTest();
            List<POS_Transaction_Details__c> posTransactionDetails = GC_POS_TrxDetailsModalController.getTransactionDetail(trxDetails.Id);
            POS_Transaction_Details__c posTransactionDetail = posTransactionDetails[0];
            String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"9876543210012345","action":"A","reasonDesc":"AUTH SUCCESSFUL","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"SUCCESS"}}';
            Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
            //List<Dealer_Location__c> lstDealerLocation = new TrxInfo().getDealerLocationDetails(posTransactionDetail.Dealer_Location__c);
            GC_CA_POS_APIGenericJSON.APIRequest jsonRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
            jsonRequest.accountNumber = posTransactionDetail.Transacting_Account_Number__c;
            jsonRequest.transactionDate = String.valueOf(posTransactionDetail.Transaction_Date__c);
            jsonRequest.effectiveDate = posTransactionDetail.Effective_Date_FISV__c;
            jsonRequest.timeval = posTransactionDetail.Effective_Time_FISV__c;
            jsonRequest.approvalCode = posTransactionDetail.Approval_Code__c;
            jsonRequest.amount = String.valueOf(posTransactionDetail.Tender_Amount__c);
            jsonRequest.authorizationCurrency = posTransactionDetail.CurrencyIsoCode;
            //jsonRequest.storeNbr = lstDealerLocation[0].Merchant_ID__c;
            jsonRequest.authId = posTransactionDetail.Auth_ID__c;
            GC_CA_POS_APIGenericJSON.APIResponse response = GC_CA_POS_VoidHandler.getVoidRequest(jsonRequest);
            Assert.isTrue(response.isSuccess, 'Error in response');
            Test.stopTest();
        }
    }
}