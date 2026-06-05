/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-03-26
 *  Description     :   This class is responsible for handling the dealer search request in the API_POS_Card_Dealer namespace.
 *                      It queries the Dealer_Location__c object based on the provided request parameters and returns a list of dealers.
 * 
 * 
 *  Changed By      :   Rajesh Meda
 *  Created Date    :   2024-03-26
 *  Description     :   Initial Implementation.
 *******************************************************************************/
public with sharing class API_POS_Card_Dealer_DealerSearchHandler extends API_POS_AbstractHandler {

    /**
     * This method handles the dealer search request.
     *
     * @param req - The REST request object containing the request parameters.
     * @param rsp - The REST response object to send the response to the client.
     */
    public static void handleDealerSearchRequest(RestRequest req, RestResponse rsp) {
        System.debug('Cat Card Dealer Search URI: '+ req.requestURI);
        try {
            API_POS_Utility.getApiInfo(req.requestURI);
            //Above method sets API_POS_Utility.IS_CREDIT_DEALER TO true if URI contains dealer AND catCredits (uri.contains('dealer') && lstUri.contains('catCredits') )
            // Validate the required fields
            API_POS_AbstractHandler.handleGetReq(req, rsp);
            if (API_POS_AbstractHandler.err != null) {
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }


            Request reqTyped = API_POS_AbstractHandler.requestTyped;
            Map<String, String> reqUntyped = new Map<String, String>();
            for (String fieldName : API_POS_AbstractHandler.requestUntyped.keySet()) {
                reqUntyped.put(fieldName, String.valueOf(API_POS_AbstractHandler.requestUntyped.get(fieldName)));
            }

            /*  IF postalZipCode, parentDealerCode and accountName are provided in the request
             *
             *  SELECT ID, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Country__c, Postal_Code__c, Dealer_Location_Name__c, Dealer_Code__c FROM Dealer_Location__c
                WHERE Country__c = :reqTyped.accountCountry
                AND Postal_Code__c = :reqTyped.postalZipCode
                AND Dealer_Code__c = :reqTyped.parentDealerCode
                AND Dealer_Location_Name__c LIKE  :'%' + reqTyped.accountName + '%'
                WITH USER_MODE
                ORDER BY Name ASC NULLS LAST
             *
             */

            /*  IF postalZipCode, parentDealerCode and accountName are Not provided in the request
             *
             *  SELECT ID, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Country__c, Postal_Code__c, Dealer_Location_Name__c, Dealer_Code__c FROM Dealer_Location__c
                WHERE Country__c = :reqTyped.accountCountry
                WITH USER_MODE
                ORDER BY Name ASC NULLS LAST
             *
             */
            Map<String, Object> constraintBindMap = new Map<String, Object>();
            constraintBindMap.put('country', reqTyped.accountCountry);

            String queryCmd = 'SELECT ID, Address_Line_1__c, Address_Line_2__c, City__c, State__c, Country__c, Postal_Code__c, Dealer_Location_Name__c, Dealer_Code__c, Merchant_ID__c FROM Dealer_Location__c';
            queryCmd += ' WHERE Country__c = :country';

            // Build a dynamic query for the optional fields obtained in the request
           /* if(String.isNotBlank(reqTyped.accountName)){
                String  accNameLikeStr = '%';
                
                //Search By Word
                List<String> nameWords = reqTyped.accountName.split(' ');
                if (nameWords.size() > 1) {
                    // exmaple query for 2 words in accountName
                    // AND ( Dealer_Location_Name__c LIKE :dealerLocationName0 OR Dealer_Location_Name__c LIKE :dealerLocationName1)
                    queryCmd += ' AND (';
                    for (integer i = 0; i < nameWords.size(); i++) {
                        constraintBindMap.put('dealerLocationName' + i, '%' + nameWords[i] + '%');
                        queryCmd += ' Dealer_Location_Name__c LIKE :dealerLocationName' + i;
                        queryCmd += ' OR';
                    }
                    queryCmd = queryCmd.removeEndIgnoreCase(' OR');
                    queryCmd += ')';
                } else {
                    //Example query for single word in accountName
                    // AND Dealer_Location_Name__c LIKE :dealerLocationName
                    constraintBindMap.put('dealerLocationName', accNameLikeStr + reqTyped.accountName + accNameLikeStr);
                    queryCmd += ' AND Dealer_Location_Name__c LIKE :dealerLocationName';
                }
            }

            if(API_POS_Utility.IS_CREDIT_DEALER){
                //postZipCode is required ONLY for "Cat Credit Dealer ERP" API call. Not required for "Cat Card Dealer ERP" API call.
                constraintBindMap.put('postalZipCode', reqTyped.postalZipCode);
                queryCmd += ' AND Postal_Code__c = :postalZipCode';
            }*/
            string APiCredential = (req.headers.get('x-cat-consumer-key'))!=null? (String)req.headers.get('x-cat-consumer-key'):'';
            if(!string.isBlank(APiCredential)){
                constraintBindMap.put('APiCredential', APiCredential);
                queryCmd += ' AND (API_User_Credentials__c = :APiCredential OR Parent_Dealer__r.API_User_Credentials__c = :APiCredential)';
            }
			if(API_POS_Utility.IS_CARD_DEALER){
                //Merchant Id is required/should not null ONLY for "Cat Card Dealer ERP" API call. Not required for "Cat Credit Dealer ERP" API call.
                queryCmd += ' AND Merchant_ID__c != null ';
            }

            queryCmd += ' ORDER BY Name ASC NULLS LAST';
             
            System.debug('queryCmd: ' + queryCmd);
            List<Dealer_Location__c> dealerLocationList = Database.queryWithBinds(String.escapeSingleQuotes(queryCmd), constraintBindMap, AccessLevel.USER_MODE);

            System.debug('dealer location List: ' + dealerLocationList);
            if (dealerLocationList.isEmpty()) {
                rsp.statusCode = 400;
                //Pass FieldName is passed as '' to API_POS_Utility.generateErrorResponse(''). 
                //So that Generic Error Message (Generic_Error_Message__c) From API_Error_Messages__mdt Custom Metadata for URI(/catCard/dealer/dealers) will be returned. 
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found'));
                return;
            }

            List<Dealer_Location__c> dealersList = new List<Dealer_Location__c>();
            //Dont add parentDealerCode validation. Because it is empty in request.
            if(String.isBlank(reqTyped.parentDealerCode) && dealerLocationList.size() > 0) {
                dealersList.addAll(dealerLocationList);
            }
            //add parentDealerCode validation when parentDealerCode is present and not empty in request AND dealers found in SF.
            if(String.isNotBlank(reqTyped.parentDealerCode) && dealerLocationList.size() > 0){
                //Loop through dealerLocationList and validate  each dealer with parentDealerCode.
                //If dealer location's dealer code is matched with parentDealerCode then add it to the dealers list.
                for(Dealer_Location__c dealerLocTemp : dealerLocationList){
                    if(dealerLocTemp.Dealer_Code__c == reqTyped.parentDealerCode){
                        dealersList.add(dealerLocTemp);
                    }
                }

                //parentDealerLocation validation completed.
                //Now Check if there are no valid dealers left after filtering by parentDealerCode, then throw an error.
                if(dealersList.size() == 0){
                    rsp.statusCode = 400;
                    String fieldName = 'parentDealerCode';
                    //Pass fieldName is passed as parentDealerCode to API_POS_Utility.generateErrorResponse(fieldName). 
                    //So that parentDealerCode specific Error Message (Error_Message__c) From 	API_Error_Sub_Code__mdt Custom Metadata for URI(/catCard/dealer/dealers) will be returned. 
                    API_POS_Utility.ErrorResponse errResp = API_POS_Utility.generateErrorResponse(fieldName);

                    //Above method creates error message with nodeName__c (fieldNameVal +' '+IS_INVALID). This does not consider the Error_Message__c field on API_Error_Sub_Code__mdt, so we need to create a custom error. 
                    if(API_POS_Utility.mapSubErrorMsgRec.containsKey(fieldName) && API_POS_Utility.mapSubErrorMsgRec.get(fieldName).Error_Message__c != null) {
                        errResp.details[0].message = API_POS_Utility.mapSubErrorMsgRec.get(fieldName).Error_Message__c;
                    }
                    rsp.responseBody = API_POS_Utility.serializeJson(errResp);
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'parentDealerCode not found'));
                    return;
                }
                System.debug('parentDealerCode filtered dealer location List: ' + dealersList);
            }

            // Now, populate the Dealer Search Response list
            List<Response> responseList = new List<Response>();
            responseList = getResponseListForCatCardDealerSearch(dealersList);
            
            Map<String, List<Response>> responsePayload = new Map<String, List<Response>>{'dealers' => responseList};
            rsp.statusCode = 200;
            rsp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
        } catch (exception e) {
            System.debug('Cat Card Dealer Search API Exception: ' + e.getMessage() + ' at line: ' + e.getLineNumber() + ' is caused by: ' + e.getCause());
            System.debug('Cat Card Dealer Search API Exception Stack Trace: ' + e.getStackTraceString());
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
        }        
    }

    /**
     * This method is used to generate the response list for CatCard dealer search.
     *
     * @param dealerLocationList - The list of dealer locations returned from the query.
     * @return List<Response> - A list of Response objects containing the dealer information.
     */
    private static List<Response> getResponseListForCatCardDealerSearch(List<Dealer_Location__c> dealerLocationList) {
        List<Response> responseList = new List<Response>();
        for (Dealer_Location__c dealer : dealerLocationList) {
            Response item = new Response();
            item.dealerLocationId = dealer.Id;
            item.dealerBranchName = dealer.Dealer_Location_Name__c;
            //Ex: Branch Address - Test Line 1, Test Line 2, Test City, Test State, 12345, USA
            item.dealerBranchAddress = dealer.Address_Line_1__c + ', ' +  dealer.Address_Line_2__c + ', ' + dealer.City__c + ', ' + dealer.State__c + ', ' + dealer.Postal_Code__c + ', ' + dealer.Country__c;
            item.dealerBranchAddress = replaceNullValues(item.dealerBranchAddress);
            responseList.add(item);
        }
        return responseList;
    }

    /**
     * This method replaces the null values in the string with an empty string.
     *
     * @param inputStr - The input string that may contain null values.
     * @return String - The string with null values replaced with an empty string.
     */
    private static String replaceNullValues(String inputStr){
        return inputStr.containsIgnoreCase('null, ') ? inputStr.replaceAll( 'null, ', '') : inputStr;
    }
}