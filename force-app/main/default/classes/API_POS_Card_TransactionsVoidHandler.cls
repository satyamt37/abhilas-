/*******************************************************************************
*  Created By      :   Sanfiya Begum
*  Created Date    :   2024-04-02
*  Description     :   This class is responsible for handling the Void Transactions for both ERP and PCC.

*@last modified on  : 06-06-2024
*@last modified by  : Sanfiya Begum
*******************************************************************************/
public with sharing class API_POS_Card_TransactionsVoidHandler extends API_POS_AbstractHandler {
    public static list<POS_Transaction_Details__c> posTransactionDetails;
    public static list<Account> accountList;
    public static list<Dealer_Location__c> dealerLocationList;
    public static Request reqst;
    public static RestResponse rsp;
    public static RestRequest restreqst;
    public static String posTrxId;
    public static void handle(RestRequest req, RestResponse rspt) {
        try {
            rsp = rspt;
            restreqst = req;
            API_POS_Utility.getApiInfo(req.requestURI);
            API_POS_AbstractHandler.handle(req,rsp);
            posTrxId = getPOSTransactionDetail(restreqst);
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error', String.isNotBlank(posTrxId) ? posTrxId : ''));
                return;
            }
            reqst = API_POS_AbstractHandler.requestTyped;
            if(API_POS_Utility.IS_CARD_DEALER){
                CardCommonValidations();
                if(rsp.responseBody != null){
                    return;
                }
                CardDealerValidations();
                if(rsp.responseBody != null){
                    return;
                }
                // apiAuthorizationsValidations();
                apiVoidValidations();
                if(rsp.responseBody != null){
                    return;
                }
                updateposTrxDetailRecord();
                if(rsp.responseBody != null){
                    return;
                }
            }
            if(API_POS_Utility.IS_CARD_COMMERCE){
                CardCommonValidations();
                if(rsp.responseBody != null){
                    return;
                }
                // apiAuthorizationsValidations();
                apiVoidValidations();
                if(rsp.responseBody != null){
                    return;
                }
                updateposTrxDetailRecord();
                if(rsp.responseBody != null){
                    return;
                }
                
            }          
        }
        catch (exception e) {
            System.debug('caught exception \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured', posTransactionDetails[0].Id));
            return;
        }
    }
    public static void CardCommonValidations()
    {
        posTransactionDetails = [Select Id, Name, Batch_Status__c,Transaction_Status__c,
                                 Dealer_Code__c,Dealer_Name__c,Transacting_Account_Name__c,Transacting_Account_Number__c,
                                 Tender_Amount__c,CurrencyIsoCode,Auth_ID__c,Approval_Code__c,
                                 Transaction_Date__c,Dealer_Location__r.Merchant_ID__c,Effective_Date_FISV__c,Effective_Time_FISV__c 
                                 FROM POS_Transaction_Details__c  WHERE Id =:reqst.posTransactionId
                                 WITH USER_MODE];
        
        if(posTransactionDetails.isEmpty()) {
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('posTransactionId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionDetailId not found'));
            return;
        }
        else{
            if(API_POS_Utility.IS_CARD_DEALER){
                if(posTransactionDetails[0].Transaction_Status__c == API_POS_Constants.RETURNED){
                    posTransactionDetails[0].Batch_Status__c = '';
                    posTransactionDetails[0].Transaction_Status__c = API_POS_Constants.VOIDED;
                    SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posTransactionDetails);
                    update updateOrder.getRecords();
                    API_POS_Utility.Response response=new API_POS_Utility.Response(
                        posTransactionDetails[0].Id,
                        posTransactionDetails[0].Name,
                        API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Voided').API_Enum_Value__c
                    );
                    rsp.statusCode = 200;
                    rsp.responseBody = API_POS_Utility.serializeJson(response);
                }
            }
            if((posTransactionDetails[0].Batch_Status__c != API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c  && posTransactionDetails[0].Batch_Status__c != null) ||(posTransactionDetails[0].Batch_Status__c == null&& posTransactionDetails[0].Transaction_Status__c !=API_POS_Constants.OPEN_AUTH))
            {
                string statusResponse ='';
                if(posTransactionDetails[0].Batch_Status__c != API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c && posTransactionDetails[0].Batch_Status__c != null)
                {
                    //statusResponse=posTransactionDetails[0].Batch_Status__c;
                    statusResponse= String.isNotBlank(posTransactionDetails[0].Batch_Status__c) ? posTransactionDetails[0].Batch_Status__c : 'blank';
                }
                else{
                    statusResponse= String.isNotBlank(posTransactionDetails[0].Transaction_Status__c) ? posTransactionDetails[0].Transaction_Status__c : 'blank';
                   // statusResponse=posTransactionDetails[0].Transaction_Status__c;
                }
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('trxStatus', statusResponse));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionDetail Status not Match', posTransactionDetails[0].Id));
                return ;
            }
        }
        //accountId obtained in request should satisfy below conditions
        if(reqst.accountId!='')
        {
            accountList = [SELECT
                           Id, Name, AccountNumber,Account_Country__c,SOURCE__c
                           FROM Account 
                           WHERE Id =:reqst.accountId
                           AND Name =: posTransactionDetails[0].Transacting_Account_Name__c
                           AND AccountNumber =: posTransactionDetails[0].Transacting_Account_Number__c
                           WITH USER_MODE];
            System.debug('accountList '+accountList);
            if (accountList.isEmpty()) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountId not found',posTransactionDetails[0].Id));
                return;
            }
            else{
                List<string> splitteddb= New List<string>();
                splitteddb=accountList[0].SOURCE__c.split('_');
                if(splitteddb[1]!=reqst.accountCountry)
                {
                    rsp.statusCode = 400;
                    rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                    System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry not match', posTransactionDetails[0].Id));
                    return;
                }
            }
        }   
    }
    public static void CardDealerValidations(){
        //dealerLocationId obtained in request should satisfy below conditions
        dealerLocationList = [SELECT 
                              Id, Name,Dealer_Name__c, Dealer_Code__c
                              FROM Dealer_Location__c 
                              WHERE Id =:reqst.dealerLocationId
                              AND Dealer_Name__c =:posTransactionDetails[0].Dealer_Name__c
                              AND Dealer_Code__c =:posTransactionDetails[0].Dealer_Code__c 
                              WITH USER_MODE 
                              LIMIT 1];
        if (dealerLocationList.isEmpty()) {
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found', posTransactionDetails[0].Id));
            return;
        }
    }
    
    public static void apiVoidValidations(){
        GC_CA_POS_APIGenericJSON.APIRequest authRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
        GC_CA_POS_APIGenericJSON.APIResponse authResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        DateTime dateTrans = posTransactionDetails[0].Transaction_Date__c; //Changed to DateTime for US 59221
        datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day());
        authRequest.accountNumber = posTransactionDetails[0].Transacting_Account_Number__c;
        authRequest.transactionDate = dateTransaction.format('yyyy-MM-dd');
       	authRequest.isSameDaySale = false;
        authRequest.accountCountry = reqst.accountCountry;
        authRequest.amount = String.valueOf(posTransactionDetails[0].Tender_Amount__c);
        authRequest.storeNbr = posTransactionDetails[0].Dealer_Location__r.Merchant_ID__c;
        authRequest.authId = posTransactionDetails[0].Auth_ID__c;
        authRequest.approvalCode = posTransactionDetails[0].Approval_Code__c;
        authRequest.timeval = posTransactionDetails[0].Effective_Time_FISV__c;
        authRequest.effectiveDate = posTransactionDetails[0].Effective_Date_FISV__c;
        authRequest.authorizationCurrency =  posTransactionDetails[0].currencyIsoCode;
        authResponse = GC_CA_POS_VoidHandler.getVoidRequest(authRequest);
        system.debug('***Void authResponse**'+authResponse);
        if(!authResponse.isSuccess){
            rsp.statusCode = 400; 
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage((string.valueOf(authResponse.statusCode)),authResponse.errorMessage));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'removeAuth api error',posTransactionDetails[0].Id));
            return;
        }
        
    }
    
    public static void apiAuthorizationsValidations()
    {
        //If auth id is empty or null need to dos step 1 ( get authorization us-37333)
        GC_CA_Web_TSYS_GenerateJSON.WebResponse webResponseGetAuth = New GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsGetAuth = New GC_CA_Web_TSYS_GenerateJSON.webRequest();
        GC_CA_Web_TSYS_GenerateJSON.Amount amountParamsRemoveAuth=New GC_CA_Web_TSYS_GenerateJSON.Amount() ;
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsRemoveAuth= New GC_CA_Web_TSYS_GenerateJSON.webRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse  webResponseRemoveAuth = New GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        string authId='';
        //step 1: get authorization us-37333
        DateTime dateTrans = posTransactionDetails[0].Transaction_Date__c; 
        datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day());
        reqParamsGetAuth.transactionId=API_POS_Utility.generateRandomNumber();
        reqParamsGetAuth.cardNumber=posTransactionDetails[0].Transacting_Account_Number__c;
        reqParamsGetAuth.fromv= dateTransaction.format('yyyy-MM-dd');
        reqParamsGetAuth.to=system.now().format('YYYY-MM-dd');
        webResponseGetAuth= GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(reqParamsGetAuth);
        System.debug('webResponseGetAuth +++ '+webResponseGetAuth);
        // //if we receive error from web response
        if(webResponseGetAuth.detail != null)
        {
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('TsysErrorMessage',''));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'getAuth api error',posTransactionDetails[0].Id));
            return;
            
        }
        //if integration is successfull need to find the authorization id
        else
        {
            for(GC_CA_Web_TSYS_GenerateJSON.authorizations objAuth: webResponseGetAuth.authorizations){
                //system.debug('*objAuth**'+objAuth);
                if(objAuth.authorizationCode == posTransactionDetails[0].Approval_Code__c ){
                    authId = objAuth.authorizationId;
                }
            } 
        }
        //If  auth id is empty or null then throw the custom error msg
        if(authId == ''){
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('TsysErrorMessage',''));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'authId is empty', posTransactionDetails[0].Id));
            return;
        }
        
        // If auth id is found then proceed with step 2
        else{
            //step 2: remove auth
            string amountValue=String.valueOf(posTransactionDetails[0].Tender_Amount__c);
            amountParamsRemoveAuth.value= amountValue;
            amountParamsRemoveAuth.currencyv=posTransactionDetails[0].CurrencyIsoCode;
            
            reqParamsRemoveAuth.cardNumber=posTransactionDetails[0].Transacting_Account_Number__c;
            reqParamsRemoveAuth.amount=amountParamsRemoveAuth;
            reqParamsRemoveAuth.authorizationId=authId;
            reqParamsRemoveAuth.virtualCardReversal=false;
            reqParamsRemoveAuth.typev=API_POS_Constants.PURCHASE_REVERSAL;
            
            webResponseRemoveAuth=GC_CA_Web_RemoveAuthorizations.removeAuthorizationsByCard(reqParamsRemoveAuth);
            if(webResponseRemoveAuth.detail != null && webResponseRemoveAuth.detail !='')
            { 
                rsp.statusCode = 400; 
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage((string.valueOf(webResponseRemoveAuth.status)),webResponseRemoveAuth.detail));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'removeAuth api error', posTransactionDetails[0].Id));
                return;
            }
        }
    }
    public static void updateposTrxDetailRecord()
    {
        posTransactionDetails[0].Batch_Status__c = '';
        posTransactionDetails[0].Transaction_Status__c = API_POS_Constants.VOIDED;
        SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posTransactionDetails);
        update updateOrder.getRecords();
        API_POS_Utility.Response response=new API_POS_Utility.Response(
            posTransactionDetails[0].Id,
            posTransactionDetails[0].Name,
            API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Voided').API_Enum_Value__c
        );
        rsp.statusCode = 200;
        rsp.responseBody = API_POS_Utility.serializeJson(response);
        System.enqueueJob(new IntegrationLogQueueable(restreqst,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'', posTransactionDetails[0].Id));
        return;
    }

    public static String getPOSTransactionDetail(RestRequest requestObj) {
        try{
            Blob trxDetail = requestObj.requestBody;
            String bodyString = trxDetail.toString();
            Map<String, Object> bodyMap = (Map<String, Object>) JSON.deserializeUntyped(bodyString);
			String posTrxId = (String) bodyMap.get('posTransactionId');
            return String.isNotEmpty(posTrxId) ? posTrxId : '';

        }catch(Exception e){
            System.debug('Exception Message: '+ e.getMessage());
            return null;
        }
    }
}