/**
*  Created By      :   Niraj Baghele
*  Created Date    :   2024-04-08
*  Description     :   This class is to handling the Financing Offers.
* 
* 
*  Changed By      :   Niraj Baghele
*  Created Date    :   2024-04-08
*  Description     :   Initial Implementation.
*******************************************************************************/
public with sharing class API_POS_Card_FinancingOffersHandler extends API_POS_AbstractHandler{
    /**
    * This method handles the dealer search request.
    *
    * @param req - The REST request object containing the request parameters.
    * @param rsp - The REST response object to send the response to the client.
    */
    public static Request reqst;
    public static RestResponse resp;
    public static RestRequest restreqst;
    public static list<Dealer_Location__c> dealerLocation;
    public static list<TA_MerchandiseProgram__c> merchandiseProgramList;

    public static void handle(RestRequest req, RestResponse rsp) {
        try {
            resp = rsp;
            restreqst = req;
            API_POS_Utility.getApiInfo(req.requestURI);
            API_POS_AbstractHandler.handleGetReq(req,rsp);
            reqst = API_POS_AbstractHandler.requestTyped;
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
           // reqst = API_POS_AbstractHandler.requestTyped;
            // START: Build dynamic query for 'Dealer_Location__c' //
            Map<String, Object> dealerLocationBindMap = new Map<String, Object>{};
            String dealerLocationQuery = 'SELECT Id, Name, Dealer_Code__c, Country__c FROM Dealer_Location__c WHERE';
            if(API_POS_Utility.IS_CARD_DEALER){
                dealerLocationBindMap.put('dealerLocationId',reqst.dealerLocationId);
                dealerLocationQuery += ' Id =:dealerLocationId';
            }else{
                dealerLocationBindMap.put('dealerLocationCode',reqst.dealerCode);
                 dealerLocationQuery += ' Name =:dealerLocationCode';
            }
            
            dealerLocationBindMap.put('accountCountry',reqst.accountCountry);
            
            dealerLocationQuery += ' AND Country__c =:accountCountry';
            dealerLocationQuery += ' LIMIT 1';
            system.debug('***dealerLocationQuery***'+dealerLocationQuery);
            dealerLocation = Database.queryWithBinds(String.escapeSingleQuotes(dealerLocationQuery), dealerLocationBindMap, AccessLevel.USER_MODE);
            // END: Build dynamic query for 'Dealer_Location__c' //


            //if(API_POS_Utility.IS_CARD_DEALER){
            CommonValidations();                
            if(resp.responseBody != null){
                return;
            }
            if(API_POS_Utility.IS_CARD_COMMERCE){
                CardCommerceValidations();
            }
            // START: Build dynamic query for 'TA_MerchandiseProgram__c' //
            Map<String, Object> merchandiseProgramBindMap = new Map<String, Object>{};
            String merchandiseProgramQuery = 'SELECT Id, Description__c, Offer_Designation__c, Disclaimer__c, Country__c,Country__r.Country_Code__c, Minimum_Cost__c, Maximum_Cost__c, CurrencyIsoCode, Start_Date__c, End_Date__c,Invoice_Type__c FROM TA_MerchandiseProgram__c WHERE';
            
            merchandiseProgramBindMap.put('recordTypeName','Cat Card Financing Offer');
            merchandiseProgramBindMap.put('accountCountry',reqst.accountCountry);
            merchandiseProgramBindMap.put('dealerCode',dealerLocation[0].Dealer_Code__c);
            merchandiseProgramQuery += ' Id IN(SELECT Merchandise_Program__c FROM merchandise_Dealer_Location__c WHERE';
            merchandiseProgramQuery += ' Dealer_Location__r.Dealer_Code__c =: dealerCode)';
            merchandiseProgramQuery += ' AND Id IN(SELECT Merchandise_Program__c FROM TA_DealerCountryMerchProgram__c WHERE';
            merchandiseProgramQuery += ' Country_Code__c =: accountCountry)';
            merchandiseProgramQuery += ' AND RecordType.Name =: recordTypeName';
            if(API_POS_Utility.IS_CARD_COMMERCE){
                list<string> lstInvoiceType = new list<string>{'Parts'};
                merchandiseProgramBindMap.put('offerDesignation', 'Online');
                merchandiseProgramQuery += ' AND Offer_Designation__c =: offerDesignation';
            }
            if(API_POS_Utility.IS_CARD_DEALER){
                merchandiseProgramBindMap.put('offerDesignation', 'In-Store');
                merchandiseProgramQuery += ' AND Offer_Designation__c =: offerDesignation';    
            }
            system.debug('***merchandiseProgramQuery***'+merchandiseProgramQuery);
            merchandiseProgramList = Database.queryWithBinds(String.escapeSingleQuotes(merchandiseProgramQuery), merchandiseProgramBindMap, AccessLevel.USER_MODE);
            // END: Build dynamic query for 'TA_MerchandiseProgram__c' //
            
            // Now, populate the Merchandise Program recordsResponse list
            List<Response> responseList = new List<Response>();
            responseList = getResponseListForMerchandiseProgram(merchandiseProgramList);
            
            Map<String, List<Response>> responsePayload = new Map<String, List<Response>>{'financingOffers' => responseList};
            //System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
            resp.statusCode = 200;
            resp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
            
        } catch (exception e) {
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return;
        }
    }
    
    /**
    * This method is used to generate the response list.
    *
    * @param merchandiseProgramList - The list of Merchandise Program returned from the query.
    * @return List<Response> - A list of Response objects containing the Merchandise Program information.
    */
    private static List<Response> getResponseListForMerchandiseProgram(List<TA_MerchandiseProgram__c> merchandiseProgramList) {
        List<Response> responseList = new List<Response>();
        try {
            Map<Id,TA_MerchandiseProgram__c> mapFinancingOffer = new Map<Id,TA_MerchandiseProgram__c>(merchandiseProgramList);
            Map<Id,TA_ProgramTranslation__c> mapOfferVsTranslation = new map<Id,TA_ProgramTranslation__c>();
            // Added Shankar : 47859 , getting the translated values of the offer from Program translation object and if no record found , default it to Merchandise progra,
            for(TA_ProgramTranslation__c prgTranslation : [select Id,Name,Description__c,Disclaimer__c,Language__c,Offer__c from TA_ProgramTranslation__c where Offer__c IN:merchandiseProgramList and Language__c =:reqst.languageCode with User_Mode]){
				mapOfferVsTranslation.put(prgTranslation.Offer__c,prgTranslation);
            }
            /* Fetching related data from ‘TA_MerchandiseProgram__c’ for response */
            for(TA_MerchandiseProgram__c posMerchandiseProgramList : merchandiseProgramList) {
                Response item = new Response();
                Date checkDate = system.today();
                list<string> lstInvoiceType = new list<string>();
                if(posMerchandiseProgramList.Invoice_Type__c != null){
                    lstInvoiceType = posMerchandiseProgramList.Invoice_Type__c.split(';');
                }
                item.financingOfferId = posMerchandiseProgramList.Id;
                item.financingOfferName	= (mapOfferVsTranslation.containsKey(posMerchandiseProgramList.Id) && mapOfferVsTranslation.get(posMerchandiseProgramList.Id).Description__c != null && mapOfferVsTranslation.get(posMerchandiseProgramList.Id).Description__c != '') ? mapOfferVsTranslation.get(posMerchandiseProgramList.Id).Description__c :  posMerchandiseProgramList.Description__c == null ? '' : posMerchandiseProgramList.Description__c;
                item.financingOfferDesignation	= posMerchandiseProgramList.Offer_Designation__c == null ? '' : posMerchandiseProgramList.Offer_Designation__c;
                item.description = (mapOfferVsTranslation.containsKey(posMerchandiseProgramList.Id) && mapOfferVsTranslation.get(posMerchandiseProgramList.Id).Disclaimer__c != null && mapOfferVsTranslation.get(posMerchandiseProgramList.Id).Disclaimer__c != '') ? mapOfferVsTranslation.get(posMerchandiseProgramList.Id).Disclaimer__c : posMerchandiseProgramList.Disclaimer__c == null ? '' : posMerchandiseProgramList.Disclaimer__c;
                item.countryCode = posMerchandiseProgramList.Country__c == null ? '' : posMerchandiseProgramList.Country__r.Country_Code__c;
                item.minOrderAmount = posMerchandiseProgramList.Minimum_Cost__c == null ? '' : string.valueof(posMerchandiseProgramList.Minimum_Cost__c);
                item.maxOrderAmount = posMerchandiseProgramList.Maximum_Cost__c == null ? '' : string.valueof(posMerchandiseProgramList.Maximum_Cost__c);
                item.currencyCode = posMerchandiseProgramList.CurrencyIsoCode == null ? '' : posMerchandiseProgramList.CurrencyIsoCode;
                if(checkDate >= posMerchandiseProgramList.Start_Date__c && checkDate <= posMerchandiseProgramList.End_Date__c){
                    if(API_POS_Utility.IS_CARD_COMMERCE && !lstInvoiceType.isEmpty() && lstInvoiceType.contains('Parts')){
                        responseList.add(item);		    
                    }
                    if(API_POS_Utility.IS_CARD_DEALER){
                        responseList.add(item);    
                    }
                }
            }
        } catch (Exception e) {
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        return responseList;
        
    }

    // Common validations 
    public static void CardDealerValidations(){} 
    
    // Commerce related validations 
    public static void CardCommerceValidations(){
        String dlName = '';
        String dlCountry = '';
        
        if (!dealerLocation.isEmpty()) {
        //if (dealerLocation.size() > 0) {
            dlName = dealerLocation[0].Name;
            dlCountry = dealerLocation[0].Country__c;
        }
        if (dlName != reqst.dealerCode) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerCode'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerCode not found'));
                return;
            }
            
            if (dlCountry != reqst.accountCountry) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry mismatch'));
                return;
            }

    }
    
    // Dealer related validations 
    public static void CommonValidations(){
        try {
            
            if (dealerLocation.isEmpty()) {
            //if (dealerLocation.size() < 1) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'DealerLocation record not found'));
                return;
            }
            
            /*if (dlId != reqst.dealerLocationId) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
                return;
            }
            
            if (dlCountry != reqst.accountCountry) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                return;
            }*/
            
        } catch (Exception e) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
}