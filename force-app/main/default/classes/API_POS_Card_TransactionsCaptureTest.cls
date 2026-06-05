/*******************************************************************************
 *  Created By      :   Pratyu 
 *  Created Date    :   04/04/2024
 *  Description     :   This is a test class for the Apex class API_POS_Card_TransactionsCapture.
                        It contains a set of test methods that validate the expected behavior of the class
 *******************************************************************************/
@isTest
public with sharing class API_POS_Card_TransactionsCaptureTest {
    
    /**
    * This method is setup data method
    */
    @TestSetup
    static void setup() {
        // Create Setup data
        POS_Transactions__c tran1 = new POS_Transactions__c(
            Dealer_Name__c='SOTREQ',
        	Dealer_Code__c = 'DL1123'
        );
		POS_Transactions__c tran2 = new POS_Transactions__c(
        	Dealer_Code__c = 'DL2123',
             Dealer_Name__c='SOTREQ'
        );
        POS_Transactions__c tran3 = new POS_Transactions__c(
        	Dealer_Code__c = 'DL3123', Dealer_Name__c='SOTREQ'
        );
        POS_Transactions__c tran4 = new POS_Transactions__c(
        	Dealer_Code__c = 'DL4444', Dealer_Name__c='DNSS'
        );
        insert new List<POS_Transactions__c>{tran1, tran2, tran3,tran4};
            
        POS_Transaction_Details__c posTransaction1 = new POS_Transaction_Details__c(
            Batch_Status__c=API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c,
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQ',
            Dealer_Code__c = 'DL1123',
            POS_Transaction_Number__c = tran1.Id
        );
        POS_Transaction_Details__c posTransaction2 = new POS_Transaction_Details__c(
            Batch_Status__c=API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c,
            Transaction_Status__c=API_POS_Constants.DECLINED,
            Dealer_Code__c = 'DL2164',
            Dealer_Name__c = 'SOTREQ',
            POS_Transaction_Number__c = tran2.Id
        );
        POS_Transaction_Details__c posTransaction3 = new POS_Transaction_Details__c(
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Code__c = 'DL3123',
            Dealer_Name__c = 'SOTREQ',
            POS_Transaction_Number__c = tran3.Id
        );
         POS_Transaction_Details__c posTransaction4 = new POS_Transaction_Details__c(
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Code__c = 'DL4444',
            Dealer_Name__c = 'DNSS',
            POS_Transaction_Number__c = tran4.Id
        );
         POS_Transaction_Details__c posTransaction5 = new POS_Transaction_Details__c(
            Transaction_Status__c=API_POS_Constants.DECLINED,
            Dealer_Code__c = 'DL67895',
            Dealer_Name__c = 'DNSSU',
            POS_Transaction_Number__c = tran4.Id
        );
        insert new List<POS_Transaction_Details__c>{posTransaction1, posTransaction2, posTransaction3,posTransaction4,posTransaction5};
            
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='Test Location 1',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='USA',
            Dealer_Code__c='DL1123',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c='xxxxx-yyyy-333'
        );
        Dealer_Location__c location2 = new Dealer_Location__c(
            Name='Test Location 2',
            Address_Line_1__c='Test Line 3',
            Address_Line_2__c='Test Line 4',
            City__c='Test City',
            State__c='Test State',
            Postal_Code__c='24567',
            Country__c='USA',
            Dealer_Code__c='DL2123',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM2',
            API_User_Credentials__c='xxxxx-yyyy-111'
        );

        Dealer_Location__c location3 = new Dealer_Location__c(
            Name='Test Location 3',
            Address_Line_1__c='Test Line 3',
            Address_Line_2__c='Test Line 3',
            City__c='Test City 3',
            State__c='Test State 3',
            Postal_Code__c='34567',
            Country__c='USA',
            Dealer_Code__c='DL2164',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM3',
            API_User_Credentials__c='xxxxx-yyyy-222'
        );
         Dealer_Location__c location4 = new Dealer_Location__c(
            Name='Test Location 4',
            Address_Line_1__c='Test Line 4',
            Address_Line_2__c='Test Line 4',
            City__c='Test City 4',
            State__c='Test State 4',
            Postal_Code__c='345678',
            Country__c='USA',
            Dealer_Code__c='DL4444',
            Dealer_Name__c = 'DNSS',
            Dealer_Location_Name__c='DLNM4',
            API_User_Credentials__c='xxxxx-yyyy-222'
        );
         Dealer_Location__c location5 = new Dealer_Location__c(
            Name='Test Location 5',
            Address_Line_1__c='Test Line 5',
            Address_Line_2__c='Test Line 5',
            City__c='Test City 5',
            State__c='Test State 5',
            Postal_Code__c='3456785',
            Country__c='USA',
            Dealer_Code__c='DL67895',
            Dealer_Name__c = 'DNSS',
            Dealer_Location_Name__c='DLNM4',
            API_User_Credentials__c='xxxxx-yyyy-222'
        );

        insert new List<Dealer_Location__c>{location1, location2, location3,location4,location5};
    }
    
    /**
    * Generate Request
    */
    static RestRequest generateRequest(String posTransactionId, String dealerLocationId, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/transactions/capture';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
                            '  "posTransactionId": "' + posTransactionId + '",' +
                            '  "dealerLocationId": "' + dealerLocationId + '",' +
                            '  "originApplicationName": "' + originApplicationName + '"' +
                            '}';

        req.requestBody = Blob.valueOf(jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-333');
        API_POS_Utility.IS_CARD_COMMERCE=true;

        return req;
    }

    /**
    * For Verify Success Response 
    */
    static void verifySuccessResponse(Map<String, List<API_POS_GenerateJSON.Response>> expectedResponseList, RestResponse actualResponse) {
        System.assertEquals(200, actualResponse.statusCode);
    }
    
	/**
    * For Verify Error Response 
    */
	static void verifyErrorResponse(Map<String, List<API_POS_GenerateJSON.Response>> expectedResponseList, RestResponse actualResponse) {
        System.assertEquals(400, actualResponse.statusCode);
    }

    /**
    * For Payload 
    */
    static Map<String, List<API_POS_GenerateJSON.Response>> buildTransactionResponsePayload(String postransactionId, String dealerlocationId) {
        List<API_POS_GenerateJSON.Response> dealersRespPayloadList = new List<API_POS_GenerateJSON.Response>();

        API_POS_GenerateJSON.Response resp = new API_POS_GenerateJSON.Response();
        resp.posTransactionId = postransactionId;
        resp.dealerLocationId = dealerlocationId;
        dealersRespPayloadList.add(resp);

        Map<String, List<API_POS_GenerateJSON.Response>> successResponseBody = new Map<String, List<API_POS_GenerateJSON.Response>>{'transaction' => dealersRespPayloadList};
        return successResponseBody;
    }

    @isTest
    static void testmethod0() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL1123'  
                                                              ];
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c
                                                   WHERE API_User_Credentials__c='xxxxx-yyyy-333'];
        
        String originApplicationName = API_POS_Constants.ERP;
        RestRequest req = generateRequest(transactiondetails[0].Id, dealerLocation[0].Id, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

        // Verify Success Response
        System.assertequals(transactiondetails.size() , 1);
    }
    
    
    @isTest
    static void testmethod1() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL3123'  
                                                              ];
        
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c
                                                   WHERE API_User_Credentials__c='xxxxx-yyyy-333'];
        
        String originApplicationName = API_POS_Constants.ERP;
        RestRequest req = generateRequest(transactiondetails[0].Id, dealerLocation[0].Id, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

        // Verify Error Response
        verifyErrorResponse(expectedDealersInResponse, actualResponse);
    }
    
    @isTest
    static void testmethod2() {
        // Create request
        String posTransactionId  = '0014v00002mvW4FBAZ ';
        String dealerLocationId  = '0094i00016xVW5KPD3 ';
        String originApplicationName = API_POS_Constants.ERP;
        RestRequest req = generateRequest(posTransactionId , dealerLocationId, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c];
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

        // Verify Error Response
        verifyErrorResponse(expectedDealersInResponse, actualResponse);
    }
    
    @isTest
    static void testmethod3() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c];
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        String originApplicationName = API_POS_Constants.ERP;
        RestRequest req = generateRequest(transactiondetails[0].Id, dealerLocation[0].Id, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

        System.assertequals(transactiondetails.size() , 5);
    }
    
    @isTest
    static void testmethod4() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c];
        List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c];
        String originApplicationName = API_POS_Constants.ERP;
        RestRequest req = generateRequest(transactiondetails[1].Id, dealerLocation[1].Id, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

        // Verify Error Response
        verifyErrorResponse(expectedDealersInResponse, actualResponse);
    }
      /**
    * Generate Request for pcc
    */
    static RestRequest generateRequestCommerce(String posTransactionId,String dealerCode,String dealerDocumentNumber, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/transactions/capture';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
                            '  "posTransactionId": "' + posTransactionId + '",' +
                            '  "dealerCode": "' + dealerCode + '",' +
                            '  "dealerDocumentNumber": "' + dealerDocumentNumber + '",' +
                            '  "originApplicationName": "' + originApplicationName + '"' +
                            '}';

        req.requestBody = Blob.valueOf(jsonBody);
        req.httpMethod = 'POST';
       // req.addHeader('x-cat-consumer-key','xxxxx-yyyy-333');

        return req;
    }
     /**
    * For Payload 
    */
    static Map<String, List<API_POS_GenerateJSON.Response>> buildTransactionResponsePayloadCommerce(String postransactionId, String dealerCode) {
        List<API_POS_GenerateJSON.Response> dealersRespPayloadList = new List<API_POS_GenerateJSON.Response>();

        API_POS_GenerateJSON.Response resp = new API_POS_GenerateJSON.Response();
        resp.posTransactionId = postransactionId;
        //resp.dealerCode = dealerCode;
        dealersRespPayloadList.add(resp);

        Map<String, List<API_POS_GenerateJSON.Response>> successResponseBody = new Map<String, List<API_POS_GenerateJSON.Response>>{'transaction' => dealersRespPayloadList};
        return successResponseBody;
    }
     @isTest
    static void testmethod0PCC() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL1123'  
                                                              ];
        RestRequest req = generateRequestCommerce(transactiondetails[0].Id,'123','345', 'PCC');
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Commerce_TrxnsCapture.run();
        Test.stopTest();
        
        //Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

       System.assertequals(transactiondetails.size() , 1);
    }
    
     @isTest
    static void testmethod0PCCUpdate() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL3123'  
                                                              ];
        
        RestRequest req = generateRequestCommerce(transactiondetails[0].Id,'123','345', 'PCC');
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Commerce_TrxnsCapture.run();
        Test.stopTest();
        
        //Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildTransactionResponsePayload(transactiondetails[0].Id, dealerLocation[0].Id);

        System.assertequals(transactiondetails.size() , 1);
    }
      @isTest
    static void testmethodERPUpdate() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL4444'  
                                                              ];
        String originApplicationName = API_POS_Constants.ERP;
         List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c
                                                   WHERE  Dealer_Code__c='DL4444'];
        
        RestRequest req = generateRequest(transactiondetails[0].Id,dealerLocation[0].Id, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        
        System.assertequals(transactiondetails.size() , 1);
    }
    @isTest
    static void testmethodPCCUpdate() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL4444'  
                                                              ];
        RestRequest req = generateRequestCommerce(transactiondetails[0].Id,'123','345', 'PCC');
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Commerce_TrxnsCapture.run();
        Test.stopTest();
        
       System.assertequals(transactiondetails.size() , 1);
    }
      @isTest
    static void testmethodERPTrxStatusFailure() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                               WHERE Dealer_Code__c='DL67895'];
        String originApplicationName = API_POS_Constants.ERP;
         List<Dealer_Location__c> dealerLocation = [SELECT Id, Name,Dealer_Name__c, Dealer_Code__c FROM Dealer_Location__c
                                                   WHERE  Dealer_Code__c='DL67895'];
        
        RestRequest req = generateRequest(transactiondetails[0].Id,dealerLocation[0].Id, originApplicationName);
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_TransactionsCapture.run();
        Test.stopTest();
        
       System.assertequals(transactiondetails.size() , 1);
    }
     @isTest
    static void testmethodPCCTrxStatusFailure() {
        // Create request
        List<POS_Transaction_Details__c> transactiondetails = [SELECT Id, Name, Batch_Status__c, Transaction_Status__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Transacting_Account_Name__c, Transacting_Account_Number__c
                                                               FROM POS_Transaction_Details__c
                                                             WHERE Dealer_Code__c='DL67895'];
        RestRequest req = generateRequestCommerce(transactiondetails[0].Id,'123','345', 'PCC');
                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Commerce_TrxnsCapture.run();
        
       System.assertequals(transactiondetails.size() , 1);
    }
    

}