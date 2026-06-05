/**
*  Created By      :   Niraj Baghele
*  Created Date    :   2024-03-27
*  Description     :   This class is to handling the Cat Card Transactions.
* 
* 
*  Changed By      :   Niraj Baghele
*  Created Date    :   2024-03-27
*  Description     :   Initial Implementation.
*******************************************************************************/
public with sharing class API_POS_Card_Dealer_TransactionsHandler extends API_POS_AbstractHandler{
    /**
* This method handles the dealer search request.
*
* @param req - The REST request object containing the request parameters.
* @param rsp - The REST response object to send the response to the client.
*/
    
    public static Request reqst;
    public static RestResponse resp;
    public static String sourceValue;
    public static list<Account> accountList;
    public static list<Dealer_Location__c> dealerLocation;
    public static list<POS_Transaction_Details__c> posTransactionDetails;
    public static RestRequest restReq;
    
    public static void handle(RestRequest req, RestResponse rsp) {
        try {
            
            resp = rsp;
            API_POS_Utility.getApiInfo(req.requestURI);
            
            API_POS_AbstractHandler.handleGetReq(req,rsp);
            restReq = req;
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Required Fields validation error'));
                return;
            }
            
            if(API_POS_Utility.IS_CARD_DEALER){
                CardDealerValidations();                
            }else{
                API_POS_AbstractHandler.handle(req,rsp);
                reqst = API_POS_AbstractHandler.requestTyped;
                return;
            }
        } catch (exception e) {
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Exception occured'));
            return;
        }
    }
    
    /**
    * This method is used to generate the response list.
    *
    * @param posTransactionDetails - The list of Transactions Details returned from the query.
    * @return List<Response> - A list of Response objects containing the Transaction Details information.
    */
    private static List<Response> getResponseListForCatCardTransactionDetails(List<POS_Transaction_Details__c> posTransactionDetails) {
        List<Response> responseList = new List<Response>();
        try {
            /* Fetching related data from ‘POS_Transaction_Details__c’ for response */
            for (POS_Transaction_Details__c posTransactionDetailsList : posTransactionDetails) {
                Response item = new Response();
                
                DateTime dateTrans = posTransactionDetailsList.Transaction_Date__c; //Changed to DateTime for US 59221
                date dateAuthExp = posTransactionDetailsList.Auth_Expiration__c;
                // DateTime dateTransaction = DateTime.newInstance(dateTrans.date(), dateTrans.time()); //Commented out for US 59221
                DateTime dateAuthExpiration = dateAuthExp != null ? DateTime.newInstance(dateAuthExp.year(), dateAuthExp.month(),dateAuthExp.day()) : null;
                
                item.posTransactionId = posTransactionDetailsList.Id;
                item.posTransactionNumber = posTransactionDetailsList.Name;
                item.dealerDocumentNumber = posTransactionDetailsList.Dealer_Invoice_Number__c;
                item.tenderAmount = posTransactionDetailsList.Tender_Amount__c != null ? string.valueof(posTransactionDetailsList.Tender_Amount__c.format()) : '';
                item.orderTotalAmount = posTransactionDetailsList.Dealer_Invoice_Total__c != null ? string.valueof(posTransactionDetailsList.Dealer_Invoice_Total__c.format()) : '';
                item.tenderCurrency = posTransactionDetailsList.CurrencyIsoCode;
                item.transactionDate = dateTrans.format('yyyy-MM-dd');
                item.authExpirationDate = dateAuthExpiration != null ? dateAuthExpiration.format('yyyy-MM-dd') : '';
                String batchStatus = String.isNotBlank(posTransactionDetailsList.Batch_Status__c) ? posTransactionDetailsList.Batch_Status__c : 'blank';
                String batchEnumValue = API_POS_AbstractHandler.getEnumFromApiEnumToSFValueMap(batchStatus);
                String batchStatusEnum =  String.isNotBlank(batchEnumValue) ? batchEnumValue : batchStatus.deleteWhitespace();                
                String transactionStatus = String.isNotBlank(posTransactionDetailsList.Transaction_Status__c) ? posTransactionDetailsList.Transaction_Status__c : 'blank';
                String enumValue = API_POS_AbstractHandler.getEnumFromApiEnumToSFValueMap(transactionStatus);
                String transactionStatusEnum =  String.isNotBlank(enumValue) ? enumValue : transactionStatus.deleteWhitespace();
                system.debug('**Batch_Status__c**'+posTransactionDetailsList.Batch_Status__c);
                item.status = (posTransactionDetailsList.Batch_Status__c != null) ? batchStatusEnum : transactionStatusEnum;
                responseList.add(item);
            }
            
        } catch (Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        return responseList;
    }
    
    // Common validations 
    public static void CommanValidations(){}
    
    // Commerce related validations 
    public static void CardCommerceValidations(){}
    
    // Dealer related validations 
    public static void CardDealerValidations(){
        try {
            reqst = API_POS_AbstractHandler.requestTyped;
            //sourceValue = 'TSYS_'+reqst.accountCountry;
            GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(reqst.accountCountry);
            if (countryConfig == null) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'API routing not found '));
                return;
            }
            
            if(countryConfig != null){
                sourceValue = countryConfig.Database_Source__c;
            }
            
            accountList = [SELECT Id, Name, RecordType.Name,accountNumber 
                        FROM Account 
                        WHERE Id =:reqst.accountId
                        AND RecordType.Name = :API_POS_Constants.COMMERCIALACCOUNTTYPE 
                        AND Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL 
                        AND SOURCE__c =:sourceValue 
                        WITH USER_MODE 
                        LIMIT 1];
            
            // START: Build dynamic query for 'Dealer_Location__c' //             
            Map<String, Object> dealerLocationBindMap = new Map<String, Object>{};
            String dealerLocationQuery = 'SELECT Id, Name, Dealer_Code__c, Country__c FROM Dealer_Location__c WHERE';
        
            dealerLocationBindMap.put('dealerLocationId',reqst.dealerLocationId);
            dealerLocationBindMap.put('accountCountry',reqst.accountCountry);
            dealerLocationQuery += ' Id =:dealerLocationId';
            dealerLocationQuery += ' AND Country__c =:accountCountry';
            
            // if(posTransactionDetails.size() > 0){
            //     dealerLocationBindMap.put('dealerCode',posTransactionDetails[0].Dealer_Code__c);
            //     dealerLocationQuery += ' AND Dealer_Code__c =:dealerCode';
            // }
            dealerLocationQuery += ' LIMIT 1';
            // END: Build dynamic query for 'Dealer_Location__c' //
            
            dealerLocation = Database.queryWithBinds(String.escapeSingleQuotes(dealerLocationQuery), dealerLocationBindMap, AccessLevel.USER_MODE);

            if (accountList.isEmpty()) {
            //if (accountList.size() < 1) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account not found'));
                return;
            }
            if (dealerLocation.isEmpty()) {
            //if (dealerLocation.size() < 1) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Dealer location not found'));
                return;
            }
            /*if (accountList[0].Id != reqst.accountId) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                return;
            }
            if (dealerLocation[0].Id != reqst.dealerLocationId) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
                return;
            }*/
            
            // START: Build dynamic query for 'POS_Transaction_Details__c' //
            Map<String, Object> posTransactionDetailsBindMap = new Map<String, Object>{};
            String posTransactionDetailsQuery = 'SELECT Id, Name, Dealer_Code__c, Dealer_Invoice_Number__c, Tender_Amount__c, Dealer_Invoice_Total__c, CurrencyIsoCode, Transaction_Date__c, Auth_Expiration__c, Batch_Status__c, Transaction_Status__c, CreatedDate FROM POS_Transaction_Details__c WHERE';
            
            posTransactionDetailsBindMap.put('accountNumber',accountList[0].accountNumber);
            posTransactionDetailsBindMap.put('source',sourceValue);
            posTransactionDetailsBindMap.put('dealerCode',dealerLocation[0].Dealer_Code__c);//reqst.dealerLocationId);
            posTransactionDetailsQuery += ' Transacting_Account_Number__c =:accountNumber';
            posTransactionDetailsQuery += ' AND Source_Database__c =:source';
            posTransactionDetailsQuery += ' AND Dealer_Code__c =:dealerCode';
            if(String.isNotBlank(reqst.posTransactionNumber)){
                posTransactionDetailsBindMap.put('posTransactionNumber',reqst.posTransactionNumber);
                posTransactionDetailsQuery += ' AND Name =:posTransactionNumber';
            }
            posTransactionDetailsQuery += ' ORDER BY CreatedDate DESC LIMIT 25';
            // END: Build dynamic query for 'POS_Transaction_Details__c' //

            posTransactionDetails = Database.queryWithBinds(String.escapeSingleQuotes(posTransactionDetailsQuery), posTransactionDetailsBindMap, AccessLevel.USER_MODE);
            if(String.isNotBlank(reqst.posTransactionNumber)){
                if (posTransactionDetails.size() < 1) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('posTransactionNumber'));
                 System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'POS transaction Detail not found'));
                return;
            }
            }
            if (posTransactionDetails.isEmpty()) {
            //if (posTransactionDetails.size() < 1) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'POS transaction Detail record not found'));
                return;
            }
            
            // Now, populate the POS Transaction Details recordsResponse list
            List<Response> responseList = new List<Response>();
            responseList = getResponseListForCatCardTransactionDetails(posTransactionDetails);
            
            Map<String, List<Response>> responsePayload = new Map<String, List<Response>>{'transactions' => responseList};
            
            resp.statusCode = 200;
            //System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Success Response'));
            resp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Success Response'));
        } catch (Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Card Dealer validation Exception'));
        }
    }
}