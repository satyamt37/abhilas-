@isTest
public class API_POS_Card_Commerce_AuthorizeTest {
    // static Boolean isImmediateCapture=false;
    @testSetup
    static void setup() {
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_ReqAuthByCardnumber', Long_Value__c = 'getauthorizationsbycard'));
        insert gpProperties;
        
        Account testIndividualAccount = new Account(Name='Test Individual Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
                                                    Source__c = 'TSYS_MX', AccountNumber = '9876543210', Account_Country__c = 'MX', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
                                                   );
        insert testIndividualAccount;
        
        Dealer_Location__c testDealerLocation = new Dealer_Location__c(Dealer_Name__c = 'DN123', Dealer_Code__c = 'DC123', Country__c = 'MX', Name = 'DLC123', Dealer_location_Name__c = 'DLN123', API_User_Credentials__c='xxxxx-yyyy-DLC123');
        insert testDealerLocation;
        
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'MXN', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'MXN', Country_Code__c = 'MX');
        insert testCountry;
        
        String minCost = '1.00';
        String maxCost = '10,000.00';
        
        TA_MerchandiseProgram__c merchandiseProg = new TA_MerchandiseProgram__c(
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer'),
            Offer_Designation__c = 'Online',
            Country__c = testCountry.Id,
            Start_Date__c = Date.Today(),
            End_Date__c = Date.Today().addDays(10),
            Minimum_Cost__c = Decimal.valueOf(minCost.replaceAll(',', '')),
            Maximum_Cost__c = Decimal.valueOf(maxCost.replaceAll(',', '')),
            Invoice_Type__c = 'Parts'
        );
        insert merchandiseProg;
        
        merchandise_Dealer_Location__c mdl = new merchandise_Dealer_Location__c(
            Dealer_Location__c = testDealerLocation.Id,
            Merchandise_Program__c = merchandiseProg.Id
        );
        insert mdl;
    }
    
    static RestRequest generateRequestWithValidData() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Name ='Test Individual Account'];
        TA_MerchandiseProgram__c merchandiseProg = [SELECT Id FROM TA_MerchandiseProgram__c WHERE RecordTypeId =: AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer')];
        
        String accountId = testIndividualAccount.Id;//Required - Cant be blank, Type Should be Commercial Account and Classification should be Individual
        String accountCountry = 'MX';//Required - Cant be blank, Account Exist first and then it's Source Should contain MX
        String tenderAmountForeignCurrency = '135.51';//Optional. But If Present it should be <= orderTotalAmountForeignCurrency (30,000.00)
        String tenderForeignCurrency = 'USD';//Optional. But Required if tenderAmountForeignCurrency (135.51) is Present in Request. Valid Only when it matches with Country CPC_POS_Currency_Code__c (USD)
        String onlineOrderId = '10000100';
        String tenderAmount = '130.60';//Required - Cant be blank, should be <= orderTotalAmount (500.00) AND tenderAmount should be >= Minimum Cost and <= Maximum Cost on Merchandise Program
        String tenderCurrency = 'MXN';//Required - Cant be blank, Valid Only when it matches with Country currencyIsoCode (MXN)
        String invoiceType = 'Parts';//Required - Cant be blank, Should be Parts
        String dealerCustomerNumber = 'DCN123';//Required - Cant be blank
        String financingOfferId = merchandiseProg.Id;//Optional. But If Present, Then it should be Active, Today's Date B/W Start and End Date, Tender Amount should be B?W Mimimum and Maximum Cost, Offer_Designation__c as Online, Record Type Should Be Cat Card Financing Offer
        String dealerCode = 'DLC123';//Required - Cant be blank, Valid Only when Dealer Location with this Name should exist and It's API Credentials should contain this dealer code
        String originApplicationName = 'PCC';//Required - Cant be blank
        
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/authorize';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
            '  "accountId": "' + accountId + '",' +
            '  "accountCountry": "' + accountCountry + '",' +
            '  "onlineOrderId": "' + onlineOrderId + '",' +
            '  "tenderAmount": "' + tenderAmount + '",' +
            '  "tenderAmountForeignCurrency": "' + tenderAmountForeignCurrency + '",' +
            '  "orderTotalAmount": "500.00",' +
            '  "orderTotalAmountForeignCurrency": "30,000.00",' +
            '  "tenderCurrency": "' + tenderCurrency + '",' +
            '  "tenderForeignCurrency": "' + tenderForeignCurrency + '",' +
            '  "invoiceType": "' + invoiceType + '",' +
            '  "dealerDocumentNumber": "10000100",' +
            '	 "dealerCustomerNumber": "' + dealerCustomerNumber + '",' +
            '	 "financingOfferId": "' + financingOfferId + '",' +
            '	 "dealerCode": "' + dealerCode + '",' +
            '  "originApplicationName": "' + originApplicationName + '"' +
            '}';
        
        req.requestBody = Blob.valueOf(jsonBody);
        System.debug('Request Body:' + jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-DLC123'); 
        return req;
    }
    
    @isTest
    static void testHappyCase() {
        RestRequest req = generateRequestWithValidData();
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(200, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
        Map<String, Object> resUntyped = API_POS_Utility.convertBlobToUntypedMap(API_POS_Card_Dealer_AuthorizeHandler.resp.responseBody);
        System.assertEquals('TransactionApproved', resUntyped.get('status'));
    }
    
    @isTest
    static void testTsysAuthAPIRespNegativeCase() {
        RestRequest req = generateRequestWithValidData();
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"detail": "Account not found.", "title": "Account not found", "code": "404"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 404));
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        Map<String, Object> resUntyped = API_POS_Utility.convertBlobToUntypedMap(API_POS_Card_Dealer_AuthorizeHandler.resp.responseBody);
    }
    
    @isTest
    static void testFailureCaseAccountId() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('accountId' , '00000000000');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseAccountId() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('accountId' , '');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseAccountCountryInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('accountCountry' , 'US');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseTenderAmountInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('tenderAmount' , '13,000.60');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseTenderAmountForeignCurrencyInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('tenderAmountForeignCurrency' , '90,000.00');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testFailureCasevalidateTenderForeignCurrencyIsRequired() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('tenderAmountForeignCurrency ' , '168.66');
        reqUntyped.put('tenderForeignCurrency' , null);
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseTenderForeignCurrencyInRequired() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('tenderForeignCurrency' , '');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseTenderForeignCurrencyInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('tenderForeignCurrency' , 'MXN');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseTenderCurrencyInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('tenderCurrency' , 'USD');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseInvoiceTypeInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('invoiceType' , 'Service');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseDealerCodeInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('dealerCode' , 'DLC123Invalid');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testNegativeCaseFinancingOfferInvalid() {
        RestRequest req = generateRequestWithValidData();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('financingOfferId' , 'Invalid');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    @isTest
    static void testHandleDealerSearchRequestException() {
        RestRequest req = generateRequestWithValidData();
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        // String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        String responseBody = ' ';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Commerce_Authorize.run();
        Test.stopTest();
        
        //System.assertEquals(200, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
        Map<String, Object> resUntyped = API_POS_Utility.convertBlobToUntypedMap(API_POS_Card_Dealer_AuthorizeHandler.resp.responseBody);
        //System.assertEquals('TransactionApproved', resUntyped.get('status'));
    }
    
      static RestRequest generateRequestWithValidData1() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Name ='Test Individual Account'];
        TA_MerchandiseProgram__c merchandiseProg = [SELECT Id FROM TA_MerchandiseProgram__c WHERE RecordTypeId =: AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer')];
        Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Name__c, Dealer_Code__c From Dealer_Location__c WHERE (Dealer_Name__c = 'DN123' AND Dealer_Code__c = 'DC123')];
               
          
        String accountId = testIndividualAccount.Id;//Required - Cant be blank, Type Should be Commercial Account and Classification should be Individual
        String accountCountry = 'MX';//Required - Cant be blank, Account Exist first and then it's Source Should contain MX
        String tenderAmountForeignCurrency = '135.51';//Optional. But If Present it should be <= orderTotalAmountForeignCurrency (30,000.00)
        String tenderForeignCurrency = 'USD';//Optional. But Required if tenderAmountForeignCurrency (135.51) is Present in Request. Valid Only when it matches with Country CPC_POS_Currency_Code__c (USD)
        String onlineOrderId = '10000100';
        String tenderAmount = '130.60';//Required - Cant be blank, should be <= orderTotalAmount (500.00) AND tenderAmount should be >= Minimum Cost and <= Maximum Cost on Merchandise Program
        String tenderCurrency = 'MXN';//Required - Cant be blank, Valid Only when it matches with Country currencyIsoCode (MXN)
        String invoiceType = 'Parts';//Required - Cant be blank, Should be Parts
        String dealerCustomerNumber = 'DCN123';//Required - Cant be blank
        String financingOfferId = merchandiseProg.Id;//Optional. But If Present, Then it should be Active, Today's Date B/W Start and End Date, Tender Amount should be B?W Mimimum and Maximum Cost, Offer_Designation__c as Online, Record Type Should Be Cat Card Financing Offer
        String dealerCode = 'DLC123';//Required - Cant be blank, Valid Only when Dealer Location with this Name should exist and It's API Credentials should contain this dealer code
        String originApplicationName = 'ERP';//Required - Cant be blank
        String dealerLocationId = dealerLoc.Id;
        String dealerDocumentNumber = '10000100';
        
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/authorize';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
            '  "accountId": "' + accountId + '",' +
            '  "accountCountry": "' + accountCountry + '",' +
            '  "onlineOrderId": "' + onlineOrderId + '",' +
            '  "tenderAmount": "' + tenderAmount + '",' +
            '  "tenderAmountForeignCurrency": "' + tenderAmountForeignCurrency + '",' +
            '  "orderTotalAmount": "500.00",' +
            '  "orderTotalAmountForeignCurrency": "30,000.00",' +
            '  "tenderCurrency": "' + tenderCurrency + '",' +
            '  "tenderForeignCurrency": "' + tenderForeignCurrency + '",' +
            '  "invoiceType": "' + invoiceType + '",' +
            '  "dealerDocumentNumber": "10000100",' +
            '	 "dealerCustomerNumber": "' + dealerCustomerNumber + '",' +
            '	 "financingOfferId": "' + financingOfferId + '",' +
            '	 "dealerCode": "' + dealerCode + '",' +
            '  "originApplicationName": "' + originApplicationName + '",' +
            '  "dealerLocationId": "' + dealerLocationId + '"' +
            '}';
        
        req.requestBody = Blob.valueOf(jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-DLC123'); 
        return req;
    }

	 @isTest
    static void testHappyCaseCatCard() {
        RestRequest req = generateRequestWithValidData1();
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        Map<String, Object> resUntyped = API_POS_Utility.convertBlobToUntypedMap(API_POS_Card_Dealer_AuthorizeHandler.resp.responseBody);
        System.assert(resUntyped!=null);
    }    
    
     @isTest
    static void testHappyCaseCatCard2() {
        RestRequest req = generateRequestWithValidData1();
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
     
        String responseBody = '';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 400));
        
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
        Map<String, Object> resUntyped = API_POS_Utility.convertBlobToUntypedMap(API_POS_Card_Dealer_AuthorizeHandler.resp.responseBody);

    }    
    
    @isTest
    static void testFailureCaseInvoiceType() {
        RestRequest req = generateRequestWithValidData1();
        
        Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('invoiceType' , 'parts');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
   @isTest
    static void testCatCardfinancingOfferIdInvalid() {
        RestRequest req = generateRequestWithValidData1();
         Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('financingOfferId' , 'Invalid');
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);   
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
  
     @isTest
    static void testCatCardMerchandisePrgInvoiceTypeInvalid() {
		TA_MerchandiseProgram__c merchandiseProg = [SELECT Id FROM TA_MerchandiseProgram__c WHERE RecordTypeId =: AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer')];
        merchandiseProg.Invoice_Type__c = 'Rental';
        update merchandiseProg;
        
        RestRequest req = generateRequestWithValidData1();
         Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('financingOfferId' , merchandiseProg.Id);
        
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);   
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }
    
    @isTest
    static void testCatCardMerchandisePrgInvalidDate() {
       TA_MerchandiseProgram__c merchandiseProg = [SELECT Id FROM TA_MerchandiseProgram__c WHERE RecordTypeId =: AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer')];
        merchandiseProg.Minimum_Cost__c = 0.00;
        merchandiseProg.Maximum_Cost__c = 100.00;
        merchandiseProg.Start_Date__c = Date.Today().addDays(-10);
        merchandiseProg.End_Date__c = Date.Today().addDays(-5);
        
        update merchandiseProg;
        
        RestRequest req = generateRequestWithValidData1();
         Map<String, Object> reqUntyped = API_POS_Utility.convertBlobToUntypedMap(req.requestBody);
        reqUntyped.put('financingOfferId' , merchandiseProg.Id);
        reqUntyped.put('tenderAmount' , '1000');
        // Convert updated reqUntyped map back to JSON
        String updatedJsonData = JSON.serialize(reqUntyped);
        req.requestBody = Blob.valueOf(updatedJsonData);        
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }

    static RestRequest generateRequestWithValidData2() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Name ='Test Individual Account'];
        TA_MerchandiseProgram__c merchandiseProg = [SELECT Id FROM TA_MerchandiseProgram__c WHERE RecordTypeId =: AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer')];
        Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Name__c, Dealer_Code__c From Dealer_Location__c WHERE (Dealer_Name__c = 'DN123' AND Dealer_Code__c = 'DC123')];
               
          
        String accountId = testIndividualAccount.Id;//Required - Cant be blank, Type Should be Commercial Account and Classification should be Individual
        String accountCountry = 'MX';//Required - Cant be blank, Account Exist first and then it's Source Should contain MX
        String tenderAmountForeignCurrency = '135.51';//Optional. But If Present it should be <= orderTotalAmountForeignCurrency (30,000.00)
        String isImmediateCapture = String.valueOf(true);
        
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/authorize';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
            '  "accountId": "' + accountId + '",' +
            '  "accountCountry": "' + accountCountry + '",' +
            '  "tenderAmountForeignCurrency": "' + tenderAmountForeignCurrency + '",' +
             '  "isImmediateCapture": "' + isImmediateCapture + '"' +
            '}';
        
        req.requestBody = Blob.valueOf(jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-DLC123'); 
        return req;
    }

	 @isTest
    static void testCaseException() {
        RestRequest req = generateRequestWithValidData2();
        
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        
        API_POS_Card_Dealer_Authorize.run();
        Test.stopTest();
        
        Map<String, Object> resUntyped = API_POS_Utility.convertBlobToUntypedMap(API_POS_Card_Dealer_AuthorizeHandler.resp.responseBody);
        System.assertEquals(400, API_POS_Card_Dealer_AuthorizeHandler.resp.statusCode);
    }    
}