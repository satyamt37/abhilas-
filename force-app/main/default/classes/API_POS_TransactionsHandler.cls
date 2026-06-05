public with sharing class API_POS_TransactionsHandler extends API_POS_AbstractHandler{
    public static Request reqst;
    public static RestRequest restreqst;
    public static RestResponse resp;
    public static List<CPC_Prepaid_Credit_POS_Order__c> posOrderList;
    public static list<Dealer_Location__c> lstDealerLoc;
    public static map<string,Dealer_Location__c> dealerLocation = new map<string,Dealer_Location__c>();
    public static list<Account> lstAcc;
    public static void handle(RestRequest req, RestResponse rsp) {
        try{
            API_POS_Utility.uri = req.requestURI;
            API_POS_Utility.getApiInfo(API_POS_Utility.uri);
            restreqst = req;
            resp = rsp;
            if(API_POS_Utility.IS_CREDIT_DEALER){
                API_POS_AbstractHandler.handleGetReq(req,rsp);   
                reqst = API_POS_AbstractHandler.requestTyped;
                lstDealerLoc = [select Id,Name,Dealer_Code__c from Dealer_Location__c where id =:reqst.dealerLocationId];
                
                String QueryposOrderCond = ' where Account__c =\''+reqst.accountId+'\'';
                system.debug('**posTransactionNumber***'+reqst.posTransactionNumber);
                if(!string.isBlank(reqst.posTransactionNumber)){
                   QueryposOrderCond = QueryposOrderCond + ' and Name = \''+reqst.posTransactionNumber + '\'';
                }
                if(!lstDealerLoc.isEmpty() && lstDealerLoc[0].Dealer_Code__c != ''){
                    QueryposOrderCond = QueryposOrderCond + ' and CPC_Dealer_Code__c = \''+ lstDealerLoc[0].Dealer_Code__c + '\'';
                }
                QueryposOrderCond = QueryposOrderCond + ' LIMIT 25';
                system.debug('**QueryposOrderCond***'+QueryposOrderCond);
                GC_CA_DomainLayer.QueryEditor posOrderQuery = new GC_CA_DomainLayer.QueryEditor('CPC_Prepaid_Credit_POS_Order__c',QueryposOrderCond , 'SELECT ', ' Id,CPC_POS_Order_Spent_Amount__c,CPC_Dealer_Location_Code__c,CPC_Dealer_Invoice_Number__c,CPC_Dealer_Invoice_Amount__c,createddate,currencyISOCode ');
               system.debug('**posOrderQuery***'+posOrderQuery);
               posOrderList = (List <CPC_Prepaid_Credit_POS_Order__c> ) posOrderQuery.ResultSet;
                system.debug('**posOrderList***'+posOrderList);
                if(API_POS_AbstractHandler.err != null){
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                    return;
                }
                set<string> setDealerLocCOde = new set<string>();
                
                for(CPC_Prepaid_Credit_POS_Order__c pos: posOrderList){
                    if(pos.CPC_Dealer_Location_Code__c != null){
                        setDealerLocCOde.add(pos.CPC_Dealer_Location_Code__c);
                    }
                }
                system.debug('***setDealerLocCOde*'+setDealerLocCOde);
                for(Dealer_Location__c dloc : [select Id,Name from Dealer_Location__c where Name IN:setDealerLocCOde]){
                    system.debug('**dloc**'+dloc);
                    dealerLocation.put(dloc.Name,dloc);
                }
                validations();
                if(resp.responseBody != null){
                    return;
                }
                //Dealer validations
                CreditDealerValidations();
                if(resp.responseBody != null){
                    return;
                }
                rsp.statusCode = 200;
                rsp.responseBody = API_POS_Utility.serializeJson(generateResponseArray());
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                
            }else{
                API_POS_AbstractHandler.handle(req,rsp);
                reqst = API_POS_AbstractHandler.requestTyped;
                 posOrderList = [SELECT ID, Account__c,Account__r.Account_Country__c,Name FROM CPC_Prepaid_Credit_POS_Order__c WHERE ID =: reqst.posTransactionId
                        WITH USER_MODE];
                if(API_POS_AbstractHandler.err != null){
                  System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                    return;
                }
                validations();
                if(resp.responseBody != null){
                    return;
                }
                CreditCommerceValidations();
                if(resp.responseBody != null){
                    return;
                }
                CPC_Prepaid_Credit_POS_Order__c posOrder = posOrderList[0];
                posOrder.CPC_Dealer_Invoice_Number__c = reqst.dealerDocumentNumber;
                try{
                    update posOrder;
                    // Success
                    API_POS_Utility.Response response = new API_POS_Utility.Response(
                        posOrderList[0].ID,
                        posOrderList[0].Name,
                        'Captured'
                    );
                    rsp.statusCode = 200;
                    rsp.responseBody = API_POS_Utility.serializeJson(response);
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                    
                }catch(exception e){
                    system.debug('**Exception while update**'+e.getMessage());
                    rsp.statusCode = 400;
                    rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
                    return;
                }
            }
            system.debug('**Request***'+API_POS_AbstractHandler.requestUntyped);
            system.debug('**Request***'+API_POS_AbstractHandler.requestTyped);
            
        }catch(Exception ex){
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,ex,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return;
        }
        
        
    }
    // Dealer related validations 
    public static void CreditDealerValidations(){
        if(lstAcc.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'account not found'));
            return;
        }
        if(lstDealerLoc.isEmpty()){
            system.debug('**rsp***'+resp);
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealer location not found'));
            return;
        }
        if(!string.isBlank(reqst.posTransactionNumber) && posOrderList.isEmpty()){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'NO orders found'));
            return;
        }
        
    }
    // commerce realted validations
    public static void CreditCommerceValidations(){
        if (posOrderList.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('posTransactionId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionId not found'));
            return;
        }
        if(reqst.dealerCode != ''){
            system.debug('**DealerCode**'+reqst.dealerCode);
            List<Dealer_Location__c> DealerLocList= API_POS_Utility.populateDealerList(reqst.dealerCode,reqst.accountCountry);
            system.debug('**DealerLocList**'+DealerLocList);
            if (DealerLocList.isEmpty()) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerCode'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerCode not found'));
                return;
            }
        }
        system.debug('***email**'+reqst.userEmail+'**accId**'+reqst.accountId);
        list<Contact> lstContact = API_POS_Utility.populateContactList(posOrderList[0].Account__c,reqst.userEmail);
        system.debug('**lstContact***'+lstContact);
        if(lstContact.isEmpty()){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('userEmail'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'userEmail not found'));
            return;
        }
        if(reqst.accountId !='' && posOrderList[0].Account__c!= lstAcc[0].Id)
        {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'AccountId mismatch'));
            return;

        }
    }
    // generate Response
    
    public static Transactions generateResponseArray(){
        Transactions transactionCls = new Transactions();
        list<Response> lstTransactions = new list<Response>();
        for(CPC_Prepaid_Credit_POS_Order__c pos:posOrderList){
            Response rspCls = new Response();
            rspCls.posTransactionId = pos.Id;
            rspCls.transactionDate = pos.CreatedDate.format('yyyy-MM-dd');
            rspCls.dealerDocumentNumber = pos.CPC_Dealer_Invoice_Number__c;
            rspCls.tenderAmount = String.ValueOf(pos.CPC_POS_Order_Spent_Amount__c);
            rspCls.orderTotalAmount = String.ValueOf(pos.CPC_Dealer_Invoice_Amount__c);
            rspCls.tenderCurrency = pos.CurrencyIsoCode;
            if(pos.CPC_POS_Order_Spent_Amount__c >= 0){
                rspCls.status = 'TransactionReturned';
            }else{
                rspCls.status ='Captured';
            }
            system.debug('***dealerLocation**'+dealerLocation+'****'+pos?.CPC_Dealer_Location_Code__c);
            system.debug('**map**'+dealerLocation.containsKey(pos?.CPC_Dealer_Location_Code__c) );
            string locationId = '';
            if(dealerLocation.containsKey(pos?.CPC_Dealer_Location_Code__c)){
                locationId = dealerLocation.get(pos.CPC_Dealer_Location_Code__c).Id;
            }
            system.debug('**locationId***'+locationId);
            rspCls.dealerLocationId = locationId;
            lstTransactions.add(rspCls);    
        }
        transactionCls.transactions = lstTransactions;
        return transactionCls;
    }
    
    // Common validations 
    public static void validations(){
        system.debug('***posOrderList**'+posOrderList);
            lstAcc = [select Id,Name,Account_Country__c from Account where id =:reqst.accountId and recordtype.Name = 'Cat Credit Account Type'];
        system.debug('***lstAcc**'+lstAcc);
            if(reqst.accountId != '' && lstAcc.isEmpty() ) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'AccountId not found'));
                return;
            }
            if(!lstAcc.isEmpty() && lstAcc[0].Account_Country__c != reqst.accountCountry ) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry mismatch'));
                return;
            }
    }
}