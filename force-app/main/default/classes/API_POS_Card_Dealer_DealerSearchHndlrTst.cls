/*******************************************************************************
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-03-26
 *  Description     :   Test class for the API_POS_Card_Dealer_DealerSearchHandler Apex class.
 *                      Contains test methods to ensure the successful execution of the
 *                      handleDealerSearchRequest method as well as negative test cases.
 *
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-03-26
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
@isTest
public with sharing class API_POS_Card_Dealer_DealerSearchHndlrTst {
    @TestSetup
    static void setup() {
        // Create test data
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='Test Location 1',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='45678',
            Country__c='USA',
            Dealer_Code__c='DL1123',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c='xxxxx-yyyy-111',
            Merchant_ID__c = '12345678'
        );
        Dealer_Location__c location2 = new Dealer_Location__c(
            Name='Test Location 2',
            Address_Line_1__c='Test Line 3',
            Address_Line_2__c='Test Line 4',
            City__c='Test City',
            State__c='Test State',
            Postal_Code__c='45678',
            Country__c='USA',
            Dealer_Code__c='DL2123',
            Dealer_Location_Name__c='DLNM2',
            API_User_Credentials__c='xxxxx-yyyy-111',
            Merchant_ID__c = '12345678'
        );

        Dealer_Location__c location3 = new Dealer_Location__c(
            Name='Test Location 3',
            Address_Line_1__c='Test Line 3',
            Address_Line_2__c='Test Line 3',
            City__c='Test City 3',
            State__c='Test State 3',
            Postal_Code__c='45678',
            Country__c='USA',
            Dealer_Code__c='DL3123',
            Dealer_Location_Name__c='DLNM3',
            API_User_Credentials__c='xxxxx-yyyy-111',
            Merchant_ID__c = '12345678'
        );

        insert new List<Dealer_Location__c>{location1, location2, location3};
            
               Dealer_Location__c location4 = new Dealer_Location__c(
            Name='Test Location 4',
            Address_Line_1__c='Test Line 4',
            Address_Line_2__c='Test Line 4',
            City__c='Test City 4',
            State__c='Test State 4',
            Postal_Code__c='45678',
            Country__c='MX',
            Dealer_Code__c='DL3124',
            Dealer_Location_Name__c='DLNM4',
            API_User_Credentials__c='xxxxx-yyyy-zzz',
            Merchant_ID__c = ''
        );
    }

    static RestRequest generateRequest(String accountCountry, String accountName, String parentDealerCode, String postalZipCode, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/dealers';
		req.addHeader('x-cat-consumer-key','xxxxx-yyyy-111'); 
        Dealer_Location__c parentDealerLocation = [Select Id FROM Dealer_Location__c WHERE Dealer_Code__c='DL3123' LIMIT 1];
        req.addParameter('dealerLocationId', parentDealerLocation.Id);
        if(String.isNotBlank(accountCountry)){
            req.addParameter('accountCountry', accountCountry);
        }
        if(String.isNotBlank(originApplicationName)){
            req.addParameter('originApplicationName', originApplicationName);
        }
        if(String.isNotBlank(accountName)){
            req.addParameter('accountName', accountName);
        }
        if(String.isNotBlank(parentDealerCode)){
            req.addParameter('parentDealerCode', parentDealerCode);
            List<Dealer_Location__c> dealerLocations = [Select Id FROM Dealer_Location__c WHERE Dealer_Code__c=:parentDealerCode LIMIT 1];
            if(dealerLocations.size() > 0){
                req.addParameter('dealerLocationId', dealerLocations[0].Id);
            }
            
        }
        if(String.isNotBlank(postalZipCode)){
            req.addParameter('postalZipCode', postalZipCode);
        }
        req.httpMethod = 'GET';
        return req;
    }

    static API_POS_GenerateJSON.details buildErrorDetails(String field, String subCode, String message) {
        API_POS_GenerateJSON.details  detail = new API_POS_GenerateJSON.details();
        detail.field = field;
        detail.subcode = subCode;
        detail.message = message;
        System.debug('Error Response detail:'+detail);
        return detail;
    }

    static API_POS_GenerateJSON.ErrorResponse buildErrorResponse(List<API_POS_GenerateJSON.details> details, String description, String code) {
        API_POS_GenerateJSON.ErrorResponse errResp = new API_POS_GenerateJSON.ErrorResponse();
        errResp.details = details;
        errResp.description = description;
        errResp.code = code;
        System.debug('Error Response:'+errResp);
        return errResp;
    }

    static Map<String, List<API_POS_GenerateJSON.Response>> buildDealersResponsePayload(List<Dealer_Location__c> dealerLocations) {
        List<API_POS_GenerateJSON.Response> dealersRespPayloadList = new List<API_POS_GenerateJSON.Response>();

        for(Dealer_Location__c dealer: dealerLocations){
            API_POS_GenerateJSON.Response resp = new API_POS_GenerateJSON.Response();
            resp.dealerLocationId = dealer.Id;
            resp.dealerBranchName = dealer.Dealer_Location_Name__c;
            resp.dealerBranchAddress = dealer.Address_Line_1__c + ', ' +  
            dealer.Address_Line_2__c + ', ' + 
            dealer.City__c + ', ' + 
            dealer.State__c + ', ' + 
            dealer.Postal_Code__c + ', ' + 
            dealer.Country__c;

            dealersRespPayloadList.add(resp);
        }

        Map<String, List<API_POS_GenerateJSON.Response>> successResponseBody = new Map<String, List<API_POS_GenerateJSON.Response>>{'dealers' => dealersRespPayloadList};
		System.debug('Dealer Response Payload:'+dealersRespPayloadList);
        return successResponseBody;
    }

    static void verifySuccessResponse(Map<String, List<API_POS_GenerateJSON.Response>> expectedResponseList, RestResponse actualResponse) {
        System.assertEquals(200, actualResponse.statusCode);
        System.assertEquals(JSON.serialize( expectedResponseList ,true ) , actualResponse.responseBody.toString());
    }

    @isTest
    static void testAllRequiredFieldsAreBlank() {
        // Create request
        String accountCountry = '';
        String accountName = 'DLNM';
        String parentDealerCode = 'DL3123';
        String postalZipCode = '45678';
        String originApplicationName = '';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, res);
        Test.stopTest();

        String errDescription = 'There were problems with your request. See details for help.';
        String errCode = '400';
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.Required__c) {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errCode, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

    @isTest
    static void testRequiredFieldAccountCountryIsBlank() {
        // Create request
        String accountCountry = '';
        String accountName = 'DLNM';
        String parentDealerCode = 'DL3123';
        String postalZipCode = '45678';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, res);
        Test.stopTest();

        String errDescription = 'There were problems with your request. See details for help.';
        String errCode = '400';
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'accountCountry') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errCode, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

    @isTest
    static void testHappyCaseWithAllRequiredFieldsPresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = '';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);

                            
        Test.startTest();
        RestResponse actualResponse = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();

        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c,API_User_Credentials__c FROM Dealer_Location__c WHERE Country__c =: accountCountry];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);

        // Verify Success Response
        verifySuccessResponse(expectedDealersInResponse, actualResponse);
    }

    @isTest
    static void testHappyCaseWithAllRequiredFieldsAndAllOptionalFieldsPresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = 'DLNM';
        String parentDealerCode = 'DL3123';
        String postalZipCode = '45678';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);

                            
        Test.startTest();
        RestResponse actualResponse = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();

        String accountNameLike = '%' + accountName + '%';

        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c,API_User_Credentials__c FROM Dealer_Location__c WHERE Country__c =: accountCountry AND Postal_Code__c =: postalZipCode AND Dealer_Code__c =: parentDealerCode AND Dealer_Location_Name__c LIKE :accountNameLike];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);

        // Verify Success Response
        verifySuccessResponse(expectedDealersInResponse, actualResponse);
    }

    @isTest
    static void testHappyCaseWithAllRequiredFieldsAndSomeOptionalFieldsAccountNameAndPostalZipCodePresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = 'DLNM';
        String parentDealerCode = '';
        String postalZipCode = '45678';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);

                            
        Test.startTest();
        RestResponse actualResponse = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();

        String accountNameLike = '%' + accountName + '%';

        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c,API_User_Credentials__c FROM Dealer_Location__c WHERE Country__c =: accountCountry AND Postal_Code__c =: postalZipCode AND Dealer_Location_Name__c LIKE :accountNameLike];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);

        // Verify Success Response
        verifySuccessResponse(expectedDealersInResponse, actualResponse);
    }

    @isTest
    static void testHappyCaseWithAllRequiredFieldsAndSomeOptionalFieldsParentDealerCodeAndPostalZipCodePresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = 'DL3123';
        String postalZipCode = '45678';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);

                            
        Test.startTest();
        RestResponse actualResponse = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();

        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c,API_User_Credentials__c FROM Dealer_Location__c WHERE Country__c =: accountCountry AND Postal_Code__c =: postalZipCode AND Dealer_Code__c =: parentDealerCode];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);
        
        // Verify Success Response
        verifySuccessResponse(expectedDealersInResponse, actualResponse);
    }

    @isTest
    static void testNegativeCaseWithAllRequiredFieldsAndSomeOptionalFieldsParentDealerCodePresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = 'DUMMY_DATA';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
                            
        Test.startTest();
        RestResponse actualResponse = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();

        String errDescription = 'There were problems with your request. See details for help.';
        String errCode = '400';
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'parentDealerCode') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errCode, errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, actualResponse.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), actualResponse.responseBody.toString());
    }

    /* No Longer needed as accountName validation is removed fromm API.
    @isTest
    static void testNegativeCaseWithAllRequiredFieldsAndSomeOptionalFieldsAccountNamePresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = 'DUMMY DATA';
        String parentDealerCode = '';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
                            
        Test.startTest();
        RestResponse actualResponse = new RestResponse();
        API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();
       
        String errDescription = 'There were problems with your request. See details for help.';
        String errCode = '400';
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        details.add( buildErrorDetails('', '400', 'There were problems with your request') );
        // Verify response
        System.assertEquals(400, actualResponse.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), actualResponse.responseBody.toString());
    }*/
    
    
    @isTest
    static void testEmptyDealerLocation() {
        // Create request
        String accountCountry = 'MX';
        String accountName = 'DLNM';
        String parentDealerCode = 'DL3124';
        String postalZipCode = '45678';
        String originApplicationName = 'ERP';
        RestRequest req = generateRequest(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
                    
        Test.startTest();
        	RestResponse actualResponse = new RestResponse();
        	API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
        Test.stopTest();

        String accountNameLike = '%' + accountName + '%';

        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c,API_User_Credentials__c FROM Dealer_Location__c WHERE Country__c =: accountCountry AND Postal_Code__c =: postalZipCode AND Dealer_Code__c =: parentDealerCode AND Dealer_Location_Name__c LIKE :accountNameLike];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);
		System.assertEquals(400, actualResponse.statusCode);
        
    }
    
     @isTest
    static void testException() {
        // Create request
        String accountCountry = 'MX';
        String accountName = 'DLNM5';
        String parentDealerCode = 'DL31245';
        String postalZipCode = 'true';
        String originApplicationName = 'PCC';
        RestRequest req = generateRequest1(accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
		Boolean exceptionCaught = false;
        RestResponse actualResponse = new RestResponse();
        Test.startTest();
         try{  
        	 API_POS_Card_Dealer_DealerSearchHandler.handleDealerSearchRequest(req, actualResponse);
             System.assertEquals(400, actualResponse.statusCode);
         }catch (Exception e) {
            exceptionCaught = true;
        }
        Test.stopTest();

        String accountNameLike = '%' + accountName + '%';

        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c,API_User_Credentials__c FROM Dealer_Location__c WHERE Country__c =: accountCountry AND Dealer_Code__c =: parentDealerCode AND Dealer_Location_Name__c LIKE :accountNameLike];
        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);
		//System.assertEquals(400, expectedDealersInResponse);
        System.assertEquals(400, actualResponse.statusCode);
        
    }
    
     static RestRequest generateRequest1(String accountCountry, String accountName, String parentDealerCode, String postalZipCode, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/dealer';
		req.addHeader('x-cat-consumer-key','xxxxx-yyyy-111'); 
        req.httpMethod = 'GET';
        return req;
    }

}