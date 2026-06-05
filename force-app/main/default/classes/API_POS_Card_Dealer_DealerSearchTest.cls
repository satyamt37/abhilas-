/*******************************************************************************
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-03-26
 *  Description     :   This is a test class for the Apex class API_POS_Card_Dealer_DealerSearch.
                        It contains a set of test methods that validate the expected behavior of the class.
 *
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-03-26
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
@isTest
public with sharing class API_POS_Card_Dealer_DealerSearchTest {
    @TestSetup
    static void setup() {
        // Create test data
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='Test Location 1',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='USA',
            Dealer_Code__c='DL1123',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c='xxxxx-yyyy-111',
            Merchant_ID__c = '12345678'
        );
        insert location1;
        Dealer_Location__c location2 = new Dealer_Location__c(
            Name='Test Location 2',
            Address_Line_1__c='Test Line 3',
            Address_Line_2__c='Test Line 4',
            City__c='Test City',
            State__c='Test State',
            Postal_Code__c='24567',
            Country__c='USA',
            Dealer_Code__c='DL1123',
            Dealer_Location_Name__c='DLNM2',
            API_User_Credentials__c='xxxxx-yyyy-222'
        );

        Dealer_Location__c location3 = new Dealer_Location__c(
            Name='Test Location 3',
            Address_Line_1__c='Test Line 3',
            Address_Line_2__c='Test Line 3',
            City__c='Test City 3',
            State__c='Test State 3',
            Postal_Code__c='34567',
            Country__c='USA',
            Dealer_Code__c='DL1123',
            Dealer_Location_Name__c='DLNM3',
            API_User_Credentials__c='xxxxx-yyyy-333',Parent_Dealer__c=location1.Id,
            Merchant_ID__c = '12345678'
        );

        insert new List<Dealer_Location__c>{ location2, location3};
    }
    static RestRequest generateRequest(String dealerLocationId,String accountCountry, String accountName, String parentDealerCode, String postalZipCode, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/dealers';
        if(STring.isNotBlank(dealerLocationId)){
	        req.addParameter('dealerLocationId',dealerLocationId);    
        }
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
        }
        if(String.isNotBlank(postalZipCode)){
            req.addParameter('postalZipCode', postalZipCode);
        }
        req.httpMethod = 'GET';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-111');
        return req;
    }

    static void verifySuccessResponse(Map<String, List<API_POS_GenerateJSON.Response>> expectedResponseList, RestResponse actualResponse) {
        System.assertEquals(200, actualResponse.statusCode);
      //  System.assertEquals(JSON.serialize( expectedResponseList ,true ) , actualResponse.responseBody.toString());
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

    @isTest
    static void testHappyCaseWithAllRequiredFieldsPresentInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = 'DL1123';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE Country__c =: accountCountry AND API_User_Credentials__c='xxxxx-yyyy-333'];
       
        RestRequest req = generateRequest(expectedDealerLocations[0].Id,accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
        
        expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE Country__c =: accountCountry];
                           
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_DealerSearch.run();
        Test.stopTest();

        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);

        // Verify Success Response
        verifySuccessResponse(expectedDealersInResponse, actualResponse);
    }
    
    @isTest
    static void testByParntLocationIdInRequest() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = '';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE Country__c =: accountCountry AND API_User_Credentials__c='xxxxx-yyyy-111'];
       
        RestRequest req = generateRequest(expectedDealerLocations[0].Id,accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
        
        expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE Country__c =: accountCountry];
                           
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_DealerSearch.run();
        Test.stopTest();

        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);

        // Verify Success Response
        verifySuccessResponse(expectedDealersInResponse, actualResponse);
    }
    
      @isTest
    static void testHException() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = '';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE API_User_Credentials__c='xxxxx-yyyy-222'];
       
        RestRequest req = generateRequest1(expectedDealerLocations[0].Id,accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
        
        expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE API_User_Credentials__c='xxxxx-yyyy-222'];
        Boolean exceptionCaught = false; 
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
   
        try{  
        	 API_POS_Card_Dealer_DealerSearch.run();
             System.assertEquals(400, actualResponse.statusCode);
         }catch (Exception e) {
            exceptionCaught = true;
        }
        Test.stopTest();
    }
    
    @isTest
    static void testExceptionDealerCode() {
        // Create request
        String accountCountry = 'USA';
        String accountName = '';
        String parentDealerCode = 'PDC123';
        String postalZipCode = '';
        String originApplicationName = 'ERP';
        List<Dealer_Location__c> expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE Country__c =: accountCountry AND API_User_Credentials__c='xxxxx-yyyy-333'];
       
        RestRequest req = generateRequest(expectedDealerLocations[0].Id,accountCountry, accountName, parentDealerCode, postalZipCode, originApplicationName);
        
        expectedDealerLocations = [SELECT Id, Dealer_Location_Name__c, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Postal_Code__c, Country__c FROM Dealer_Location__c
                                                            WHERE Country__c =: accountCountry];
                           
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;

        API_POS_Card_Dealer_DealerSearch.run();
        Test.stopTest();

        Map<String, List<API_POS_GenerateJSON.Response>> expectedDealersInResponse = buildDealersResponsePayload(expectedDealerLocations);
		System.assertEquals(400, actualResponse.statusCode);
    }
    
    static RestRequest generateRequest1(String dealerLocationId,String accountCountry, String accountName, String parentDealerCode, String postalZipCode, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/dealer';
		req.addHeader('x-cat-consumer-key','xxxxx-yyyy-111'); 
        req.httpMethod = 'GET';
        return req;
    }


}