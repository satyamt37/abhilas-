/*******************************************************************************
*  Created By      :   Shankar Vuppula , Sanfiya
*  Created Date    :   2024-04-01
*  Description     :   This class is responsible for handling the PATCH Call 
*1) get Authorization call to TSYS
2)  Remove AUthorization call to TSYS to  VOID trx in SFDC
3) request Authorization call to TSYS to create new trx
*  Created By      :   Shankar Vuppula
*  Created Date    :   2024-04-01
*  Description     :   Initial Implementaion.

*  Last Modified By      :   Sanfiya Begum
*  Last Modified Date    :   2024-06-13
*******************************************************************************/

public  with sharing class API_POS_Card_TransactionsPatchHandler extends API_POS_AbstractHandler{
    public static Request reqst;
    public static list<POS_Transaction_Details__c> posTransactionDetails;
    public static String statusResult;
    public static list<Account> accountList;
    public static list<Dealer_Location__c> dealerLocationList;
    public static RestRequest restreqst;
    public static RestResponse resp;
    public static  boolean isvoided = false;

    public static void handle(RestRequest req, RestResponse rsp) {
        try {
            resp = rsp;
            restreqst = req;
            API_POS_Utility.getApiInfo(req.requestURI);
            API_POS_AbstractHandler.handle(req,rsp);
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
            if(API_POS_Utility.IS_CARD_DEALER){
                reqst = API_POS_AbstractHandler.requestTyped;
                CardCommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                cardDealerValidations();
                //cardDealerValidationsNew();
                if(resp.responseBody != null){
                    return;
                }   
            }
            if(API_POS_Utility.IS_CARD_COMMERCE){
                reqst = API_POS_AbstractHandler.requestTyped;
                CardCommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                CardCommerceValidations(); 
                if(resp.responseBody != null){
                    return;
                }
                updateposTrxDetailRecordCommerce();
                if(resp.responseBody != null){
                    return;
                }

            }
        }
        catch (exception e) {
            system.debug('**in val 1**');
            
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            Blob trxDetail = restreqst.requestBody;
            String bodyString = trxDetail.toString();
            System.debug('bodyString '+bodyString);
            Map<String, Object> bodyMap = (Map<String, Object>) JSON.deserializeUntyped(bodyString);
			String posTrxId = String.isNotEmpty((String) bodyMap.get('posTransactionId')) ? (String) bodyMap.get('posTransactionId') : '';
            System.debug('posTrxId '+posTrxId);
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured', posTrxId));
            if(isvoided){
                updateVoidTrx(posTransactionDetails[0]);
            }
            return;
        }
    }
    public static void CardCommonValidations()
    {
        posTransactionDetails = [Select Id, Name, Batch_Status__c,Transaction_Status__c,Account__c,Sub_Account_Name__c,Sub_Account_Number__c,Financing_Offer__c,Source_Database__c,Transaction_Type__c,Dealer_Invoice_Type__c,
                                 Dealer_Code__c,Dealer_Name__c,Transacting_Account_Name__c,Transacting_Account_Number__c,Transacting_Account__c,Tender_Amount_Converted__c,Auth_Expiration__c,Dealer_Location_Code__c,Dealer_Location_Name__c,Dealer_Customer_Number__c,Dealer_Invoice_Number__c,Dealer_Invoice_Total__c,Dealer_Invoice_Total_Converted__c,Converted_Currency__c,POS_Transaction_Number__c,
                                 Tender_Amount__c,CurrencyIsoCode,Auth_ID__c,Dealer_Location__c,Transaction_Date__c,Approval_Code__c,Country__r.Country_Code__c,Effective_Date_FISV__c,Effective_Time_FISV__c
                                 FROM POS_Transaction_Details__c  WHERE Id =:reqst.posTransactionId
                                 WITH USER_MODE];
        System.debug('POs trx '+posTransactionDetails);
        if (posTransactionDetails.isEmpty()) {
            system.debug('**in val 2**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('posTransactionId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionDetailId not found'));
            return;
        }        
        else if(posTransactionDetails[0].Country__r.Country_Code__c != reqst.accountCountry){
             system.debug('**in val 4**');
             resp.statusCode = 400;
             resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage('400','accountCountry is invalid'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry is not valid/ check country is populated on record'));
            return;
        }
        else{
            if((String.isEmpty(posTransactionDetails[0].Approval_Code__c)) && posTransactionDetails[0].Transaction_Type__c == 'Return') {
                String Result = handleUnmatchedTrxPatch(posTransactionDetails);
                Boolean isSuccess = Result == 'Success' ? true : false;
                 system.debug('**in val 5**');
                if(isSuccess) {
                API_POS_Utility.Response response=new API_POS_Utility.Response(
                    posTransactionDetails[0].Id,
                    posTransactionDetails[0].Name,
                    API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c
                );
                resp.statusCode = 200;
                resp.responseBody = API_POS_Utility.serializeJson(response);
                return;
                } else {
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                    return;
                }
            }
            if((posTransactionDetails[0].Batch_Status__c != API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c  && posTransactionDetails[0].Batch_Status__c != null) ||(posTransactionDetails[0].Batch_Status__c == null&& posTransactionDetails[0].Transaction_Status__c !=API_POS_Constants.OPEN_AUTH))
            {
                 system.debug('**in val 6**');
                string statusResponse ='';
                if(posTransactionDetails[0].Batch_Status__c != API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c && posTransactionDetails[0].Batch_Status__c != null)
                {
                    statusResponse= String.isNotBlank(posTransactionDetails[0].Batch_Status__c) ? posTransactionDetails[0].Batch_Status__c : 'blank';
                }
                else{
                    statusResponse= String.isNotBlank(posTransactionDetails[0].Transaction_Status__c) ? posTransactionDetails[0].Transaction_Status__c : 'blank';
                }
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('batchStatus', statusResponse));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionDetail Status not Match'));
                return ;
            }
        }
        if(reqst.accountId!='')
        {
            accountList = [SELECT 
                           Id, Name, RecordType.Name,AccountNumber,Account_Classification_TSYS__c
                           FROM Account 
                           WHERE Id =:reqst.accountId
                           AND RecordType.Name = :API_POS_Constants.COMMERCIALACCOUNTTYPE 
                           AND Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL 
                           AND Name =: posTransactionDetails[0].Transacting_Account_Name__c
                           AND AccountNumber =: posTransactionDetails[0].Transacting_Account_Number__c
                           WITH USER_MODE];
            if (accountList.isEmpty()) {
                system.debug('**in val 8**');
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountId not found'));
                return;
            }
        }  
    }
    public static void CardCommerceValidations()
    {
        if(reqst.dealerCode != null)
        {
            if (reqst.dealerCode != posTransactionDetails[0].Dealer_Location_Code__c) {
                system.debug('**in val 4**');
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerCode'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerCode not match'));
                return;
            }
        }
        
    }
    // New method to use routingHandler
    public static void CardDealerValidations(){
         if((reqst.tenderAmountForeignCurrency != '' && reqst.tenderAmountForeignCurrency != null) && reqst.tenderForeignCurrency == null)
        {
            system.debug('**in val 5**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderForeignCurrency'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderForeignCurrency should not be empty'));
            return;
        }
        
        if(reqst.tenderAmount != null && reqst.tenderCurrency == null)
        {
            system.debug('**in val 6**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderCurrency'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderCurrency should not be empty'));

            return;
        
        }else if(posTransactionDetails[0].CurrencyIsoCode != reqst.tenderCurrency){
            system.debug('**in val 3**');
             resp.statusCode = 400;
             resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage('400','tenderCurrency is invalid'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderCurrency is not valid'));
            return;
        }
        dealerLocationList = [SELECT 
                              Id, Name,Dealer_Name__c, Dealer_Code__c,Merchant_Category_Code__c,Dealer_Location_Name__c, Merchant_ID__c 
                              FROM Dealer_Location__c 
                              WHERE Id =:reqst.dealerLocationId
                              AND Dealer_Name__c =:posTransactionDetails[0].Dealer_Name__c
                              AND Dealer_Code__c =:posTransactionDetails[0].Dealer_Code__c 
                              WITH USER_MODE];
        if (dealerLocationList.isEmpty()) {
            system.debug('**in val 7**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'delaerLocationId not found'));
            return;
        }
         list<POS_Transaction_Details__c> lstPosTransDetail = new list<POS_Transaction_Details__c>();
        list<POS_Transaction_Details__c> lstPosTransDetailInserted = new list<POS_Transaction_Details__c>();
       GC_CA_POS_APIGenericJSON.APIRequest authRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
       GC_CA_POS_APIGenericJSON.APIResponse authResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
         Datetime dateTrans = posTransactionDetails[0].Transaction_Date__c; //Changed to DateTime for US 59221
        authRequest.accountNumber = posTransactionDetails[0].Transacting_Account_Number__c;
        authRequest.transactionDate = dateTrans.format('yyyy-MM-dd');
        string amountValue=String.valueOf(posTransactionDetails[0].Tender_Amount__c);
        authRequest.patchAmount = reqst.tenderAmount;
        authRequest.accountCountry = reqst.accountCountry;
        authRequest.amount = amountValue;
        authRequest.merchantCategoryCode = dealerLocationList[0].Merchant_Category_Code__c;
        authRequest.authorizationCurrency = posTransactionDetails[0].CurrencyIsoCode;
        authRequest.approvalCode = posTransactionDetails[0].Approval_Code__c;
        authRequest.authId = posTransactionDetails[0].Auth_ID__c;
        authRequest.storeNbr = dealerLocationList[0].Merchant_ID__c;
        authRequest.timeval = posTransactionDetails[0].Effective_Time_FISV__c;
        authRequest.effectiveDate = posTransactionDetails[0].Effective_Date_FISV__c;
        system.debug('**patch Request**'+authRequest);
        authResponse = GC_CA_POS_PatchHandler.patchRequest(authRequest);
        system.debug('***Patch authResponse***'+authResponse);
        isvoided = authResponse.isvoided;
        if(isvoided){
            updateVoidTrx(posTransactionDetails[0]);
        }
        if(authResponse.isSuccess && authResponse.statusCode == 200){
            //create new POSTrxDetailrecord with below details
            POS_Transaction_Details__c posTransDetail = new POS_Transaction_Details__c();
            /**start us:40981 */
            List<TA_Country__c> countryRecord = New List<TA_Country__c>();
            List<String> countryCode= New  List<String>();
            /**end us:40981 */
            posTransDetail.Account__c = posTransactionDetails[0].Account__c;
            posTransDetail.Transacting_Account_Name__c = posTransactionDetails[0].Transacting_Account_Name__c;
            posTransDetail.Transacting_Account_Number__c = posTransactionDetails[0].Transacting_Account_Number__c;
            posTransDetail.Transacting_Account__c = posTransactionDetails[0].Transacting_Account__c;  
            posTransDetail.Sub_Account_Name__c = posTransactionDetails[0].Sub_Account_Name__c;
            posTransDetail.Sub_Account_Number__c = posTransactionDetails[0].Sub_Account_Number__c;
            posTransDetail.Financing_Offer__c = posTransactionDetails[0].Financing_Offer__c;
            posTransDetail.Source_Database__c = posTransactionDetails[0].Source_Database__c;
            /**start us:40981 */
            countryCode=posTransDetail.Source_Database__c.split('_');
            if(!countryCode.isEmpty()){
                countryRecord=[Select Id,Name,Country_Code__c,Bank_Id_Number__c,POS_Auth_Expiration_Days__c FROM TA_Country__c 
                               WHERE Country_Code__c=:countryCode[1] WITH USER_MODE];
            }
            Integer ExpirationDays = 30;  // US 64739 // Adding default value for fall back option
            if(!countryRecord.isEmpty()){
                posTransDetail.Country__c = countryRecord[0].Id;
                ExpirationDays = countryRecord[0].POS_Auth_Expiration_Days__c != null ? Integer.valueOf(countryRecord[0].POS_Auth_Expiration_Days__c) :ExpirationDays ;
            }
            posTransDetail.Dealer_Location__c =  dealerLocationList[0].Id;
            /**end us:40981 */
            boolean isDeclined = false;
            if( !String.isBlank(authResponse?.approvalCode) || !String.isBlank(authResponse?.authId)){
                isDeclined = true;
            }
            posTransDetail.Transaction_Type__c = posTransactionDetails[0].Transaction_Type__c;
            posTransDetail.Transaction_Status__c = isDeclined == true ? posTransactionDetails[0].Transaction_Status__c : API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').SF_Value__c ;
            posTransDetail.Transaction_Date__c = system.now(); //Changed to system.now() for US 59221
            posTransDetail.Tender_Amount__c = (reqst.tenderAmount != null && reqst.tenderAmount != '') ? decimal.valueOf(reqst.tenderAmount) :posTransactionDetails[0].Tender_Amount__c;
            posTransDetail.Tender_Amount_Converted__c = reqst.tenderAmountForeignCurrency != null ? reqst.tenderAmountForeignCurrency : posTransactionDetails[0].Tender_Amount_Converted__c;
            posTransDetail.Approval_Code__c = authResponse?.approvalCode;
            posTransDetail.Auth_ID__c = authResponse?.authId;
            posTransDetail.Auth_Expiration__c = system.today().addDays(ExpirationDays);
            posTransDetail.Batch_Status__c = authResponse.approvalCode != null ? posTransactionDetails[0].Batch_Status__c :'';
            posTransDetail.Dealer_Code__c = dealerLocationList[0].Dealer_Code__c;
            posTransDetail.Dealer_Name__c = dealerLocationList[0].Dealer_Name__c;
            posTransDetail.Dealer_Location_Code__c = dealerLocationList[0].Name;
            posTransDetail.Dealer_Location_Name__c = dealerLocationList[0].Dealer_Location_Name__c;
            posTransDetail.Origination_System__c = reqst.originApplicationName;
            /**US - 80042 Starts */
            String dealerCustomerNumber = posTransactionDetails[0].Dealer_Customer_Number__c;
            if (String.isNotBlank(dealerCustomerNumber)) {
                posTransDetail.Dealer_Customer_Number__c = dealerCustomerNumber.replaceAll('\\s+', '');
            }
            String dealerInvoiceNumber1 = reqst.dealerDocumentNumber != null ? reqst.dealerDocumentNumber :posTransactionDetails[0].Dealer_Invoice_Number__c;
            if (String.isNotBlank(dealerInvoiceNumber1)) {
                posTransDetail.Dealer_Invoice_Number__c = dealerInvoiceNumber1.replaceAll('\\s+', '');
            }
            /**US - 80042 Ends */
            posTransDetail.Dealer_Invoice_Type__c = posTransactionDetails[0].Dealer_Invoice_Type__c;
            posTransDetail.Dealer_Invoice_Total__c = posTransactionDetails[0].Dealer_Invoice_Total__c;
            posTransDetail.Dealer_Invoice_Total_Converted__c = posTransactionDetails[0].Dealer_Invoice_Total_Converted__c;
            posTransDetail.CurrencyIsoCode = reqst.tenderCurrency != null ? reqst.tenderCurrency : posTransactionDetails[0].CurrencyIsoCode;
            posTransDetail.Converted_Currency__c = reqst.tenderForeignCurrency != null ? reqst.tenderForeignCurrency : posTransactionDetails[0].Converted_Currency__c;
            posTransDetail.POS_Transaction_Number__c = posTransactionDetails[0].POS_Transaction_Number__c;
            posTransDetail.Effective_Date_FISV__c = authResponse.TransactionDate;
            posTransDetail.Effective_Time_FISV__c = authResponse.TransactionTime;
            lstPosTransDetail.add(posTransDetail);
            
            if (!lstPosTransDetail.isEmpty()) {
                SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                    AccessType.CREATABLE,
                    lstPosTransDetail
                );

                lstPosTransDetailInserted = GC_POS_CreatePOSTransactionsWithRetry.insertTrxDetails(newCreatePosTrxDetail.getRecords());

                // insert newCreatePosTrxDetail.getRecords();
                // for (SObject strippedPos : newCreatePosTrxDetail.getRecords()) {
                //     lstPosTransDetailInserted.add((POS_Transaction_Details__c) strippedPos);
                // }      
                // lstPosTransDetailInserted =  newCreatePosTrxDetail.getRecords(); 
                
            }
            if(isvoided){
                updateVoidTrx(posTransactionDetails[0]);
            }
            if(String.isBlank(authResponse.approvalCode) && String.isBlank(authResponse.authId) && authResponse.statusMsg == API_POS_Constants.DECLINED) {//Declined - 46868
                API_POS_GenerateJSON.ErrorResponse errResp = API_POS_Utility.generateError('400', API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c);
                //System.debug('Request Auth By Card API Response - reason:' + authResponse.errorMessage);
                System.debug('Request Auth By Card API Response - response:' + authResponse.statusMsg);
                System.debug('Request Auth By Card API Response - approvalCode:' + authResponse.approvalCode);
                list<details> details = new list<details>();
                details det = API_POS_Utility.generateErrorDetail('', authResponse.errorMessage, '');//SubCode, Message, Field
                details.add(det);
                errResp.details = details;
                
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(errResp);
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'',lstPosTransDetailInserted[0].Id));
                return;
            }//46868 - Changes Ends.
            list<POS_Transaction_Details__c> lstPosTransDetailInsertedQuery = [Select Id, Name, Dealer_Invoice_Number__c, Tender_Amount__c, Transaction_Date__c,Auth_Expiration__c from POS_Transaction_Details__c WHERE Id IN: lstPosTransDetailInserted WITH USER_MODE ];  
             system.debug('**lstPosTransDetail**'+lstPosTransDetail);
             system.debug('**lstPosTransDetailinserted**'+lstPosTransDetailInserted);
            system.debug('**Batch_Status__c**'+lstPosTransDetail[0].Batch_Status__c);
            if(!lstPosTransDetailInserted.isEmpty()){
                Boolean systemError = false;
                for(POS_Transaction_Details__c obj : lstPosTransDetailInserted) {
                    if(obj.Transaction_Status__c == 'SystemError') {
                        systemError = true;
                    }
                }

                if(systemError) {
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage('400',String.valueOf(System.label.GC_POS_CalloutRequestError)));
                    System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Declined Response',lstPosTransDetailInserted[0].Id ));
                    return;
                }
                Response rspCls = new Response();
                
                rspCls.posTransactionId = lstPosTransDetailInsertedQuery[0].Id; 
                rspCls.posTransactionNumber = lstPosTransDetailInsertedQuery[0].Name; 
                rspCls.dealerDocumentNumber = lstPosTransDetailInsertedQuery[0].Dealer_Invoice_Number__c; 
                rspCls.authAmount = lstPosTransDetailInsertedQuery[0].Tender_Amount__c; 
                rspCls.transactionDate = string.valueOf(lstPosTransDetailInsertedQuery[0].Transaction_Date__c); 
                rspCls.authExpirationDate = datetime.newInstance(lstPosTransDetailInsertedQuery[0].Auth_Expiration__c,Time.newInstance(0,0,0,0)).format('YYYY-MM-dd'); //system.now().adddays(30).format('YYYY-MM-dd');
                // Need to get conditions for status field
                rspCls.status = string.isBlank(lstPosTransDetail[0].Batch_Status__c) && lstPosTransDetail[0].Transaction_Status__c == API_POS_Constants.OPEN_AUTH ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : lstPosTransDetail[0].Batch_Status__c == API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c && lstPosTransDetail[0].Transaction_Status__c == API_POS_Constants.APPROVED ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').API_Enum_Value__c : API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c;
                //(tsysResponse.response == API_POS_Constants.APPROVED) && !reqst.isImmediateCapture? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : 'TransactionDeclined' ;
                resp.statusCode = 200;
                resp.responseBody = API_POS_Utility.serializeJson(rspCls);
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'',lstPosTransDetailInsertedQuery[0].Id));
                return;
            }
        }else if(!authResponse.isSuccess && authResponse.statusCode != 200){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage('400',authResponse.errorMessage));
            POS_Transaction_Details__c clonedPOSRecord = posTransactionDetails[0].clone(false, true, false, false);
            clonedPOSRecord.Transaction_Status__c ='SystemError';
            
            SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                AccessType.CREATABLE,
                new List<POS_Transaction_Details__c> {clonedPOSRecord}
                );
                insert newCreatePosTrxDetail.getRecords();
                
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,authResponse.errorMessage,newCreatePosTrxDetail.getRecords()[0].Id));
            return;

        }
        return;
    }
   /* public static void CardDealerValidationsOld()
    {
        if((reqst.tenderAmountForeignCurrency != '' && reqst.tenderAmountForeignCurrency != null) && reqst.tenderForeignCurrency == null)
        {
            system.debug('**in val 5**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderForeignCurrency'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderForeignCurrency should not be empty'));
            return;
        }
        
        if(reqst.tenderAmount != null && reqst.tenderCurrency == null)
        {
            system.debug('**in val 6**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderCurrency'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderCurrency should not be empty'));

            return;
        }
        dealerLocationList = [SELECT 
                              Id, Name,Dealer_Name__c, Dealer_Code__c,Merchant_Category_Code__c,Dealer_Location_Name__c 
                              FROM Dealer_Location__c 
                              WHERE Id =:reqst.dealerLocationId
                              AND Dealer_Name__c =:posTransactionDetails[0].Dealer_Name__c
                              AND Dealer_Code__c =:posTransactionDetails[0].Dealer_Code__c 
                              WITH USER_MODE];
        if (dealerLocationList.isEmpty()) {
            system.debug('**in val 7**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'delaerLocationId not found'));
            return;
        }
        //STEP 1: Get Authorization - US:37333(need to do)
        list<POS_Transaction_Details__c> lstPosTransDetail = new list<POS_Transaction_Details__c>();
        list<POS_Transaction_Details__c> lstPosTransDetailInserted = new list<POS_Transaction_Details__c>();
        system.debug('***TSYS Step 1 getAuth*****');
        GC_CA_Web_TSYS_GenerateJSON.WebResponse webResponse = New GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        String AuthId = '';
        GC_CA_Web_TSYS_GenerateJSON.WebResponse webResponseAuth = new GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsAuth = new GC_CA_Web_TSYS_GenerateJSON.webRequest();
        reqParamsAuth.transactionId = API_POS_Utility.generateRandomNumber();
        reqParamsAuth.cardNumber = posTransactionDetails[0].Transacting_Account_Number__c;
        Datetime dateTrans = posTransactionDetails[0].Transaction_Date__c; //Changed to DateTime for US 59221
        // datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day()); //Commented out for US 59221 since Transaction Date is already a DateTime
        reqParamsAuth.to = system.now().format('YYYY-MM-dd');
        reqParamsAuth.fromv = dateTrans.format('yyyy-MM-dd');
        webResponseAuth = GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(reqParamsAuth);
        system.debug('***webResponseAuth 80***'+webResponseAuth);
        //if we receive error from web response
        if(webResponseAuth.detail != null)
        {
            system.debug('*** insidde if webResponseAuth 103***'+webResponseAuth.detail);
            system.debug('**in val 8**');
            string statusCode= String.valueOf(webResponseAuth.status);
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage(statusCode,webResponseAuth.detail));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tsys error for get auth'));
            return;
            
        }
        //if integration is successfull need to find the authorization id
        else
        {
            for(GC_CA_Web_TSYS_GenerateJSON.authorizations objAuth: webResponseAuth.authorizations){
                system.debug('*objAuth**'+objAuth);
                if(objAuth.authorizationCode == posTransactionDetails[0].Approval_Code__c ){
                    system.debug('**objAuth.authorizationId***'+objAuth.authorizationId);
                    AuthId = objAuth.authorizationId;
                    break;
                }
            } 
            system.debug('**AuthId**'+AuthId);
        }
        //If no auth id is found throw the custom error msg
        if(AuthId == ''){
            system.debug('**in val 9**');
            string statusCode= '404';
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage(statusCode,'Unable to Void transaction. Please try again later.'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'auth id is empty'));
            return;
        }
        else
        {
            // If we have Auth Id from above call then using the AuthId perform the void call
            // STEP 2:remove auth code starts here - US: 29768
            system.debug('***TSYS step 2 In Void callout***');
            GC_CA_Web_TSYS_GenerateJSON.webRequest reqParams= New GC_CA_Web_TSYS_GenerateJSON.webRequest();
            GC_CA_Web_TSYS_GenerateJSON.Amount amountParams = New GC_CA_Web_TSYS_GenerateJSON.Amount();
            webResponse = New GC_CA_Web_TSYS_GenerateJSON.WebResponse();
            string amountValue=String.valueOf(posTransactionDetails[0].Tender_Amount__c);
            amountParams.value= amountValue;
            amountParams.currencyv=posTransactionDetails[0].CurrencyIsoCode;
            
            reqParams.cardNumber=posTransactionDetails[0].Transacting_Account_Number__c;
            reqParams.amount=amountParams;
            reqParams.authorizationId=AuthId;
            reqParams.virtualCardReversal=false;
            reqParams.typev=API_POS_Constants.PURCHASE_REVERSAL;
            
            
            webResponse=GC_CA_Web_RemoveAuthorizations.removeAuthorizationsByCard(reqParams);
            System.Debug('***web response for remove auth***'+webResponse);
            
            
        } 
        //If Integration is Unsuccessful send response to ERP
        if(webResponse.detail != null)
        {   
            System.Debug('web response detail for remove auth '+webResponse.detail);
            system.debug('**in val 10**');
            string statusCode= String.valueOf(webResponse.status);
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage(statusCode,webResponse.detail));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tsys error for remove auth'));
            return;
        }
        //if above integration is successfull then proceed step 3
        else{
            isvoided = true;
            // STEP 3: create new authorization 
            // get req auth : US- 28632
            system.debug('***TSYS step 3 In Authorization***');
            GC_CA_Web_TSYS_GenerateJSON.WebResponse reqAuthwebResponse = new GC_CA_Web_TSYS_GenerateJSON.WebResponse();
            GC_CA_Web_TSYS_GenerateJSON.webRequest reqAuthParams = new GC_CA_Web_TSYS_GenerateJSON.webRequest();
            GC_CA_Web_TSYS_GenerateJSON.Amount reqAuthamountParams = new GC_CA_Web_TSYS_GenerateJSON.Amount();
            GC_CA_Web_TSYS_GenerateJSON.CardExpiration reqAuthCardExpiration = new GC_CA_Web_TSYS_GenerateJSON.CardExpiration();
            
            string reqAuthAmount=String.valueOf(posTransactionDetails[0].Tender_Amount__c);
            system.debug('*reqst.tenderAmount**'+reqst.tenderAmount);
            reqAuthamountParams.value= (reqst.tenderAmount != null && reqst.tenderAmount != '')  ?  reqst.tenderAmount : reqAuthAmount; //reqAuthAmount;
            reqAuthamountParams.currencyv=posTransactionDetails[0].CurrencyIsoCode;
            reqAuthCardExpiration.unavailable='false';
            reqAuthCardExpiration.nonExpiring='true';
            reqAuthCardExpiration.datev=system.now().addYears(50).format('yyyy-MM-dd');
            
            reqAuthParams.typev=API_POS_Constants.PURCHASE;
            reqAuthParams.transactionId=API_POS_Utility.generateRandomNumber();
            reqAuthParams.merchantCategoryCode=dealerLocationList[0].Merchant_Category_Code__c;
            reqAuthParams.cardNumber=accountList[0].AccountNumber;
            reqAuthParams.cardExpiration=reqAuthCardExpiration;
            reqAuthParams.authorizationCurrency=reqst.tenderCurrency != null ? reqst.tenderCurrency : posTransactionDetails[0].CurrencyIsoCode ;//what if it is empty?- this is not req. params
            reqAuthParams.amount=reqAuthamountParams;
            reqAuthwebResponse=GC_CA_Web_RequestAuthByCard.getAuthorizationsByCard(reqAuthParams);
            if(reqAuthwebResponse.detail != null)
            {  
                
                //send error response to ERP
                if(isvoided){
                    updateVoidTrx(posTransactionDetails[0]);
                }
                system.debug('**in val 11**');
                string statusCode= String.valueOf(webResponse.status);
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage(statusCode,webResponse.detail));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tsys error for reqest authorization'));
                return;
            }
            else{
                //create new POSTrxDetailrecord with below details
                POS_Transaction_Details__c posTransDetail = new POS_Transaction_Details__c();
                //start us:40981 
                List<TA_Country__c> countryRecord = New List<TA_Country__c>();
                List<String> countryCode= New  List<String>();
                //end us:40981 
                posTransDetail.Account__c = posTransactionDetails[0].Account__c;
                posTransDetail.Transacting_Account_Name__c = posTransactionDetails[0].Transacting_Account_Name__c;
                posTransDetail.Transacting_Account_Number__c = posTransactionDetails[0].Transacting_Account_Number__c;
                posTransDetail.Sub_Account_Name__c = posTransactionDetails[0].Sub_Account_Name__c;
                posTransDetail.Sub_Account_Number__c = posTransactionDetails[0].Sub_Account_Number__c;
                posTransDetail.Financing_Offer__c = posTransactionDetails[0].Financing_Offer__c;
                posTransDetail.Source_Database__c = posTransactionDetails[0].Source_Database__c;
                //start us:40981
                countryCode=posTransDetail.Source_Database__c.split('_');
                if(!countryCode.isEmpty()){
                    countryRecord=[Select Id,Name,Country_Code__c,Bank_Id_Number__c FROM TA_Country__c 
                                   WHERE Country_Code__c=:countryCode[1] WITH USER_MODE];
                }
                if(!countryRecord.isEmpty()){
                    posTransDetail.Country__c = countryRecord[0].Id;
                }
                posTransDetail.Dealer_Location__c =  dealerLocationList[0].Id;
                // end us:40981
                posTransDetail.Transaction_Type__c = posTransactionDetails[0].Transaction_Type__c;
                posTransDetail.Transaction_Status__c = reqAuthwebResponse.approvalCode != null ? posTransactionDetails[0].Transaction_Status__c : API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').SF_Value__c ;
                posTransDetail.Transaction_Date__c = system.now(); //Changed to system.now() for US 59221
                posTransDetail.Tender_Amount__c = (reqst.tenderAmount != null && reqst.tenderAmount != '') ? decimal.valueOf(reqst.tenderAmount) :posTransactionDetails[0].Tender_Amount__c;
                posTransDetail.Tender_Amount_Converted__c = reqst.tenderAmountForeignCurrency != null ? reqst.tenderAmountForeignCurrency : posTransactionDetails[0].Tender_Amount_Converted__c;
                posTransDetail.Approval_Code__c = reqAuthwebResponse.approvalCode;
                posTransDetail.Auth_Expiration__c = system.today().addDays(30);
                posTransDetail.Batch_Status__c = reqAuthwebResponse.approvalCode != null ? posTransactionDetails[0].Batch_Status__c :'';
                posTransDetail.Dealer_Code__c = dealerLocationList[0].Dealer_Code__c;
                posTransDetail.Dealer_Name__c = dealerLocationList[0].Dealer_Name__c;
                posTransDetail.Dealer_Location_Code__c = dealerLocationList[0].Name;
                posTransDetail.Dealer_Location_Name__c = dealerLocationList[0].Dealer_Location_Name__c;
                posTransDetail.Origination_System__c = reqst.originApplicationName;
                posTransDetail.Dealer_Customer_Number__c = posTransactionDetails[0].Dealer_Customer_Number__c;
                posTransDetail.Dealer_Invoice_Number__c = reqst.dealerDocumentNumber != null ? reqst.dealerDocumentNumber :posTransactionDetails[0].Dealer_Invoice_Number__c;
                posTransDetail.Dealer_Invoice_Type__c = posTransactionDetails[0].Dealer_Invoice_Type__c;
                posTransDetail.Dealer_Invoice_Total__c = posTransactionDetails[0].Dealer_Invoice_Total__c;
                posTransDetail.Dealer_Invoice_Total_Converted__c = posTransactionDetails[0].Dealer_Invoice_Total_Converted__c;
                posTransDetail.CurrencyIsoCode = reqst.tenderCurrency != null ? reqst.tenderCurrency : posTransactionDetails[0].CurrencyIsoCode;
                posTransDetail.Converted_Currency__c = reqst.tenderForeignCurrency != null ? reqst.tenderForeignCurrency : posTransactionDetails[0].Converted_Currency__c;
                posTransDetail.POS_Transaction_Number__c = posTransactionDetails[0].POS_Transaction_Number__c;
                lstPosTransDetail.add(posTransDetail);
                
                if (!lstPosTransDetail.isEmpty()) {
                    SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                        AccessType.CREATABLE,
                        lstPosTransDetail
                    );
                    insert newCreatePosTrxDetail.getRecords();
                    // for (SObject strippedPos : newCreatePosTrxDetail.getRecords()) {
                    //     lstPosTransDetailInserted.add((POS_Transaction_Details__c) strippedPos);
                    // }      
                    lstPosTransDetailInserted =  newCreatePosTrxDetail.getRecords(); 
                    
                }
                if(isvoided){
                    updateVoidTrx(posTransactionDetails[0]);
                }
                if(String.isBlank(reqAuthwebResponse.approvalCode) && reqAuthwebResponse.response == API_POS_Constants.DECLINED) {//Declined - 46868
                    API_POS_GenerateJSON.ErrorResponse errResp = API_POS_Utility.generateError('400', API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c);
                    System.debug('TSYS Request Auth By Card API Response - reason:' + reqAuthwebResponse.reason);
                    System.debug('TSYS Request Auth By Card API Response - response:' + reqAuthwebResponse.response);
                    System.debug('TSYS Request Auth By Card API Response - approvalCode:' + reqAuthwebResponse.approvalCode);
                    list<details> details = new list<details>();
                    details det = API_POS_Utility.generateErrorDetail('', reqAuthwebResponse.reason, '');//SubCode, Message, Field
                    details.add(det);
                    errResp.details = details;

                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(errResp);
                    System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                    return;
                }//46868 - Changes Ends.
                list<POS_Transaction_Details__c> lstPosTransDetailInsertedQuery = [Select Id, Name, Dealer_Invoice_Number__c, Tender_Amount__c, Transaction_Date__c from POS_Transaction_Details__c WHERE Id IN: lstPosTransDetailInserted WITH USER_MODE ];  
                // system.debug('**lstPosTransDetail**'+lstPosTransDetail);
                // system.debug('**lstPosTransDetailinserted**'+lstPosTransDetailInserted);
                if(!lstPosTransDetailInserted.isEmpty()){
                    
                    Response rspCls = new Response();
                    
                    rspCls.posTransactionId = lstPosTransDetailInsertedQuery[0].Id; 
                    rspCls.posTransactionNumber = lstPosTransDetailInsertedQuery[0].Name; 
                    rspCls.dealerDocumentNumber = lstPosTransDetailInsertedQuery[0].Dealer_Invoice_Number__c; 
                    rspCls.authAmount = lstPosTransDetailInsertedQuery[0].Tender_Amount__c; 
                    rspCls.transactionDate = string.valueOf(lstPosTransDetailInsertedQuery[0].Transaction_Date__c); 
                    rspCls.authExpirationDate = system.now().adddays(30).format('YYYY-MM-dd');
                    // Need to get conditions for status field
                    rspCls.status = lstPosTransDetail[0].Batch_Status__c == null && lstPosTransDetail[0].Transaction_Status__c == API_POS_Constants.OPEN_AUTH ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : lstPosTransDetail[0].Batch_Status__c == API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c && lstPosTransDetail[0].Transaction_Status__c == API_POS_Constants.APPROVED ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').API_Enum_Value__c : API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c;
                    //(tsysResponse.response == API_POS_Constants.APPROVED) && !reqst.isImmediateCapture? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : 'TransactionDeclined' ;
                    resp.statusCode = 200;
                    resp.responseBody = API_POS_Utility.serializeJson(rspCls);
                    System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                    return;
                }
                //Response successResponse = new Response();
                //successResponse.posTransactionId = posTransDetail.Id;
                //successResponse.posTransactionNumber = posTransDetail.Name;
                //successResponse.authExpirationDate = system.now().adddays(30).format('YYYY-MM-dd');
                //successResponse.status =   posTransDetail.Batch_Status__c == null && posTransDetail.Transaction_Status__c == API_POS_Constants.OPEN_AUTH ? 'pending Captured' :posTransDetail.Batch_Status__c == API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c && posTransDetail.Transaction_Status__c == API_POS_Constants.APPROVED ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : 'TransactionDeclined';
                //'Pending Capture';//or Transaction Approved (need to confirm)
                //rsp.statusCode = 200;
                //rsp.responseBody = API_POS_Utility.serializeJson(successResponse);
                //return;
            }
        }
        
    } */
    
    // }
    // FOR PCC - After step 2 is successful, VOIDED transaction in TSYS, update the record in SF to VOIDED
    public static void updateVoidTrx(POS_Transaction_Details__c posTransactionDetails){
        
        list<POS_Transaction_Details__c> lstPosTransDetailUpdate = new list<POS_Transaction_Details__c>();
        POS_Transaction_Details__c posTransDetailUpdate = new POS_Transaction_Details__c();
        posTransDetailUpdate.Id = posTransactionDetails.Id;
        posTransDetailUpdate.Batch_Status__c = '';
        posTransDetailUpdate.Transaction_Status__c = API_POS_Constants.VOIDED;
        lstPosTransDetailUpdate.add(posTransDetailUpdate);
        if(!lstPosTransDetailUpdate.isEmpty()){
            SObjectAccessDecision updatePosTrxDetail = Security.stripInaccessible(
                AccessType.CREATABLE,
                lstPosTransDetailUpdate
            );
            
            //START: Modified code under 45805
            // update updatePosTrxDetail.getRecords();
            GC_POS_SystemContext.executeDML(updatePosTrxDetail.getRecords(),false,false,true);
            // END: Modified code under 45805
        }
    } 
    public static void updateposTrxDetailRecordCommerce()
    {
        if(reqst.dealerDocumentNumber == null||reqst.dealerDocumentNumber=='')
        {
            posTransactionDetails[0].Dealer_Invoice_Number__c=posTransactionDetails[0].Dealer_Invoice_Number__c;
        }
        else{
            posTransactionDetails[0].Dealer_Invoice_Number__c=reqst.dealerDocumentNumber;
        }
        SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posTransactionDetails);
        update updateOrder.getRecords();
        API_POS_Utility.Response response=new API_POS_Utility.Response(
            posTransactionDetails[0].Id,
            posTransactionDetails[0].Name,
            API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c
        );
        resp.statusCode = 200;
        resp.responseBody = API_POS_Utility.serializeJson(response);
        System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'',posTransactionDetails[0].Id));
        return;
    }

    public static String handleUnmatchedTrxPatch(List<POS_Transaction_Details__c>posTransactionDetails) {
        try {
            posTransactionDetails[0].Tender_Amount__c = (reqst.tenderAmount != null && reqst.tenderAmount != '') ? decimal.valueOf(reqst.tenderAmount) :posTransactionDetails[0].Tender_Amount__c;
            posTransactionDetails[0].Tender_Amount_Converted__c = (reqst.tenderAmountForeignCurrency != null && reqst.tenderAmountForeignCurrency != '') ? String.valueOf(reqst.tenderAmountForeignCurrency) :posTransactionDetails[0].Tender_Amount_Converted__c;
            posTransactionDetails[0].CurrencyIsoCode = (reqst.tenderCurrency != null && reqst.tenderCurrency != '') ? String.valueOf(reqst.tenderCurrency) :posTransactionDetails[0].CurrencyIsoCode;
            posTransactionDetails[0].Converted_Currency__c = (reqst.tenderForeignCurrency != null && reqst.tenderForeignCurrency != '') ? String.valueOf(reqst.tenderForeignCurrency) :posTransactionDetails[0].Converted_Currency__c;
            posTransactionDetails[0].Credit_Invoice_Number__c = (reqst.dealerDocumentNumber != null && reqst.dealerDocumentNumber != '') ? String.valueOf(reqst.dealerDocumentNumber) :posTransactionDetails[0].Credit_Invoice_Number__c;
            posTransactionDetails[0].Dealer_Location__c = (reqst.dealerLocationId != null && reqst.dealerLocationId != '') ? String.valueOf(reqst.dealerLocationId) :posTransactionDetails[0].Dealer_Location__c;
            posTransactionDetails[0].Origination_System__c = (reqst.originApplicationName != null && reqst.originApplicationName != '') ? String.valueOf(reqst.originApplicationName) :posTransactionDetails[0].Origination_System__c;
            SObjectAccessDecision updatedTrxDetails = Security.stripInaccessible(
                        AccessType.CREATABLE,
                        posTransactionDetails
                    );
        
            GC_POS_SystemContext.executeDML(updatedTrxDetails.getRecords(), false,false,true);
            List<POS_Transaction_Details__c> lstPosTransDetailUpdated = new List<POS_Transaction_Details__c>();
            lstPosTransDetailUpdated = updatedTrxDetails.getRecords();
            return 'Success';
        } catch (Exception e) {
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return 'Error';
        }
    }
}