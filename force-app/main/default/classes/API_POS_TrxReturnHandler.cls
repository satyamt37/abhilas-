/**
 *  Created By      :   
 *  Created Date    :   
 *  @description    :   
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 13 JAN 2025      CAT FI Perficient (Clay Phillips)       Added 'with sharing' to class declaration and changed all of the non main methods to private since they're only used in this class
**/

public with sharing class API_POS_TrxReturnHandler extends API_POS_AbstractHandler{
    public static Request reqst;
    public static RestRequest Restreqst;
    public static RestResponse resp;
    public static List<CPC_Prepaid_Credit_POS_Order__c> posOrderList;
    public static  List<Account> catCreditAccountList;
    public static List<Dealer_Location__c> dealerLocationList;
    public static List<CPC_Prepaid_Credit_Transaction__c> catCreditTrxList;
    public static Decimal returnAmnt;
    public static CPC_Prepaid_Credit_POS_Order__c posOrder;

    public static void handle(RestRequest req, RestResponse rsp) {
        
        try{
            API_POS_Utility.uri = req.requestURI;
            API_POS_Utility.getApiInfo(API_POS_Utility.uri);
            resp=rsp;
            Restreqst = req;
            API_POS_AbstractHandler.handle(req,resp);
            reqst = API_POS_AbstractHandler.requestTyped;
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
            if(String.isNotBlank(reqst.returnAmount)) { //validating the Return Amount value. It should not contain more than 2 digits after decimal
                Boolean validated = handleReturnAmount(reqst.returnAmount);
                if(!validated) {
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'returnAmount is not a valid increment.'));
                    return;
                }
            } 
            if(API_POS_Utility.IS_CREDIT_DEALER){
                CreditCommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                CreditDealerValidations();
                if(resp.responseBody != null){
                    return;
                }
                createRecord();
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                
            }
            else{
                CreditCommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                CreditCommerceValidations();
                if(resp.responseBody != null){
                    return;
                }
                createRecord();
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
            }
            
        }catch(Exception ex){
            System.debug('**Exception **'+ex.getMessage());
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,ex,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return;
        }
    }
    
    private static void CreditCommonValidations(){
        posOrderList = [ Select Id,Name,Account__c,CPC_POS_Order_Spent_Amount__c,CPC_Dealer_Location_Code__c,CPC_Dealer_Invoice_Number__c,
                        currencyISOCode,Source__c ,POS_Order_Spent_Amount_Converted__c,Account__r.Account_Country__c,CPC_Dealer_Code__c
                        FROM CPC_Prepaid_Credit_POS_Order__c WHERE Id =:reqst.posTransactionId WITH USER_MODE
                       ];
        if (posOrderList.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('posTransactionId'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionId not found'));
            return;
        }
        posOrder = posOrderList[0];
        
    }

    private static void CreditDealerValidations(){
        if((reqst.returnAmount== '' )|| (reqst.returnAmount.containsWhitespace()))
        {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('returnAmount'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'returnAmount is not valid'));
            return;
        }
        returnAmnt = Decimal.valueOf(reqst.returnAmount).setScale(2, RoundingMode.HALF_UP); // US 47156
        
        if(returnAmnt > (posOrderList[0].CPC_POS_Order_Spent_Amount__c*-1).setScale(2, RoundingMode.HALF_UP)) // US 47156
        {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('returnAmount'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'return amount greater than spent amount'));
            return;
        }
        if(reqst.tenderCurrency!='' && reqst.tenderCurrency!=posOrderList[0].currencyISOCode)
        {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderCurrency'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderCurrency mismatch'));
            return;
            
        }
        if(reqst.accountId != '' && reqst.accountId != null)
        {
            catCreditAccountList = [
                SELECT ID, Name, AccountNumber, Account_Country__c, RecordType.Name
                FROM Account
                WHERE ID = :reqst.accountId AND RecordType.Name = 'Cat Credit Account Type'  AND
                ID =: posOrderList[0].Account__c
                WITH USER_MODE 
            ];
            if(catCreditAccountList.isEmpty())
            {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountId not found'));
                return;
            }
            dealerLocationList = [SELECT Id, Name, Dealer_Name__c, Dealer_Code__c, 
                                  Dealer_Location_Name__c FROM Dealer_Location__c 
                                  WHERE id =: reqst.dealerLocationId AND
                                  Country__c != '' AND Country__c =:catCreditAccountList[0].Account_Country__c AND
                                  Dealer_Code__c =: posOrderList[0].CPC_Dealer_Code__c
                                  WITH USER_MODE];
            
            if (dealerLocationList.isEmpty() ) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
                System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerlocationId not found'));
                return;
            } 
        }
        
    }

    private static void CreditCommerceValidations(){
        if(posOrder.CPC_POS_Order_Spent_Amount__c == 0) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('returnAmount'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'order spend amount is zero'));
            return;
        }
        
        if(reqst.accountId != posOrder.Account__c) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountId not found'));
            return;
        }
        if(reqst.accountCountry != posOrder.Account__r.Account_Country__c) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry mismatch'));
            return;
        }
         // User Email address check condition , check if active and associated to the contact
         // Validation is done
        list<Contact> lstCon = API_POS_Utility.populateContactList(posOrder.Account__c,reqst.userEmail);
        if(lstCon.isEmpty()){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('userEmail'));
            System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'userEmail not found'));
            return;
        }
        
    }

    private static void createRecord()
    {
        List<CPC_Prepaid_Credit_Transaction__c> newCreditTransactions = new List<CPC_Prepaid_Credit_Transaction__c>();
        catCreditTrxList=[Select  Id,Name,CPC_Transaction_Amount__c,CPC_Prepaid_Credit__c,CPC_Prepaid_Credit__r.Id,
                          CPC_Prepaid_Credit_Balance_Remaining__c,CPC_Transacting_Account_Name__c,CPC_Transacting_Account_Number__c,
                          CPC_Prepaid_Credit_POS_Order__c,CPC_Transaction_Type__c,CPC_Prepaid_Credit__r.CurrencyIsoCode,CPC_Transaction_Date__c
                          FROM CPC_Prepaid_Credit_Transaction__c WHERE CPC_Transaction_Type__c =: 'PURCHASE' AND
                          CPC_Prepaid_Credit_POS_Order__c=: posOrderList[0].Id  WITH USER_MODE  ORDER BY Name DESC];
        if(!catCreditTrxList.isEmpty())
        {
            Integer lstsize=catCreditTrxList.size();
            Decimal transactionAmount ;
            Decimal returnAmount1;
            Decimal remainingCreditBalance ;
            Decimal remainingReturnBalance ;
            for(CPC_Prepaid_Credit_Transaction__c cpc:catCreditTrxList)
            {
                
                CPC_Prepaid_Credit_Transaction__c prepCreditTransaction = New CPC_Prepaid_Credit_Transaction__c();
                prepCreditTransaction.CPC_Prepaid_Credit_POS_Order__c= posOrderList[0].Id;
                prepCreditTransaction.CPC_Transaction_Type__c='Return';
                transactionAmount = cpc.CPC_Transaction_Amount__c;
                if(API_POS_Utility.IS_CREDIT_DEALER){
                    returnAmount1 =  Math.max( -1*returnAmnt, transactionAmount);
                    remainingReturnBalance = returnAmnt - (-1*returnAmount1);
                    remainingCreditBalance = cpc.CPC_Prepaid_Credit_Balance_Remaining__c - returnAmount1;
                }
               else{
                    returnAmount1 = transactionAmount;
                    remainingCreditBalance = cpc.CPC_Prepaid_Credit_Balance_Remaining__c - returnAmount1;
                }
                prepCreditTransaction.CPC_Transaction_Amount__c= (returnAmount1 * -1).setScale(2, RoundingMode.HALF_UP); // US 47156;
                prepCreditTransaction.CPC_Prepaid_Credit_Balance_Remaining__c = remainingCreditBalance;
                prepCreditTransaction.Source__c=posOrderList[0].Source__c;
                prepCreditTransaction.CPC_Prepaid_Credit__c=cpc.CPC_Prepaid_Credit__r.Id;
                prepCreditTransaction.CurrencyIsoCode=cpc.CPC_Prepaid_Credit__r.CurrencyIsoCode;
                prepCreditTransaction.CPC_Transacting_Account_Name__c = cpc.CPC_Transacting_Account_Name__c;
                prepCreditTransaction.CPC_Transacting_Account_Number__c = cpc.CPC_Transacting_Account_Number__c;
                prepCreditTransaction.CPC_Transaction_Date__c = Date.today();
                newCreditTransactions.add(prepCreditTransaction);
                returnAmnt = remainingReturnBalance;
                if(remainingReturnBalance<=0)
                {
                   break;
                }
            }
            try {
                if (!newCreditTransactions.isEmpty()) {
                    SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
                        AccessType.CREATABLE,
                        newCreditTransactions
                    );
                    insert as user newCreatexaction.getRecords();
                }
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                resp.statusCode = 400;
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
                return;
            }
        }
        if(!(API_POS_Utility.IS_CREDIT_DEALER))
        {
            List<CPC_Prepaid_Credit_POS_Order__c> posOrdersUpdateList = new  List<CPC_Prepaid_Credit_POS_Order__c> ();
                posOrder.POS_Order_Spent_Amount_Converted__c = null;
                posOrdersUpdateList.add(posOrder);
                // Update Cat Credit POS Order
                try {
                    SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posOrdersUpdateList);
                    update updateOrder.getRecords();
                } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                    System.enqueueJob(new IntegrationLogQueueable(Restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
                    return;
                }
           
            
        }
        API_POS_Utility.Response response=new API_POS_Utility.Response(
            posOrderList[0].Id,
            posOrderList[0].Name,
            'TransactionReturned'
            );
            resp.statusCode = 200;
            resp.responseBody = API_POS_Utility.serializeJson(response);
    }


    public static Boolean handleReturnAmount(String returnAmount) {
        try {
            Decimal returnDec = Decimal.valueOf(returnAmount);
            if (returnDec.scale() > 2 || returnDec < 0) {
                RestResponse res = RestContext.response;
                res.addHeader('Content-Type', 'application/json');
                res.statusCode = 400;
                
                List<Map<String, Object>> details = new List<Map<String, Object>>{
                    new Map<String, Object>{'subcode' => '400','message' => 'returnAmount is not a valid increment.','field' => 'returnAmount'}
                };
                    
                Map<String, Object> errorResponse = new Map<String, Object>{'details' => details,'description' => 'There were problems with your request. See details for help.','code' => '400'};
                res.responseBody = Blob.valueOf(JSON.serialize(errorResponse));
               
                return false;
            } else {
                return true;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Invalid return amount format.');
        }
    }
}