/*******************************************************************************
 *  Created By      :   shankar Vuppula
 *  Created Date    :   2024-04-01
 *  Description     :   This class is responsible for handling the catCard Dealer Authorize API
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
public with sharing class API_POS_Card_Dealer_AuthorizeHandler extends API_POS_AbstractHandler{
    public static Request reqst;
    public static RestResponse resp;
    public static list<Dealer_Location__c> lstDealerLoc = new list<Dealer_Location__c>();
    //36868
    public static RestRequest restReq;
    private static List<TA_Country__c> countryRecords = new List<TA_Country__c>();
    public static list<Account> catCardAccountList = new list<Account>();
    public static List<Account> catCardCorporateAccountList;
    public static void handleDealerSearchRequest(RestRequest req, RestResponse rsp){
        try {
            API_POS_Utility.uri = req.requestURI;
            API_POS_Utility.getApiInfo(API_POS_Utility.uri);
            resp=rsp;
            API_POS_AbstractHandler.handle(req,resp);
            reqst = API_POS_AbstractHandler.requestTyped;
            System.debug('**reqst** '+reqst);
            system.debug('**API_POS_AbstractHandler.err**'+API_POS_AbstractHandler.err);
            restReq = req;
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Required Fields validation error'));
                return;
            }
            catCardAccountList =  [
                SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name,Credit_Limit_CAFI_TSYS__c,Account_AR_Country__c,
                Aggregate_Available_Credit_TSYS__c,parent.Name,parent.AccountNumber,parent.Account_Classification_TSYS__c ,parent.Account_AR_Address__c,Product_Type_TSYS__c,SOURCE__c
                ,parent.Account_AR_City__c,parent.Account_AR_State__c,parent.Account_AR_Country__c,parent.Account_AR_Zip__c   
                FROM Account
                WHERE ID = :reqst.accountId and Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL and recordtype.Name = :API_POS_Constants.COMMERCIALACCOUNTTYPE
                WITH USER_MODE
            ];
            system.debug('**catCardAccountList***'+catCardAccountList);
            //36868
            try{
                Map<String, Object> dealerLocationBindMap = new Map<String, Object>{};
                String dealerLocationQuery = 'SELECT Id, Name, Merchant_Category_Code__c, Dealer_Name__c, Dealer_Location_Name__c, Dealer_Code__c, Country__c, Merchant_ID__c FROM Dealer_Location__c WHERE';
                if(API_POS_Utility.IS_CARD_DEALER){
                    dealerLocationBindMap.put('dealerLocationId',reqst.dealerLocationId);
                    dealerLocationQuery += ' Id =:dealerLocationId';
                }else{//Commerce
                    dealerLocationBindMap.put('dealerLocationCode',reqst.dealerCode);
                    dealerLocationQuery += ' Name =:dealerLocationCode';
                }
                system.debug('***dealerLocationQuery***'+dealerLocationQuery);
                lstDealerLoc = Database.queryWithBinds(String.escapeSingleQuotes(dealerLocationQuery), dealerLocationBindMap, AccessLevel.USER_MODE);
            } catch (Exception e){
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Dealer Location Query Exception'));
                System.debug('Dealer Location Query Exception:'+e.getMessage() + ' stack trace:'+e.getStackTraceString());
                return;
            }
            
            
            if(API_POS_Utility.IS_CARD_DEALER || API_POS_Utility.IS_CARD_COMMERCE){//36868
                if(API_POS_Utility.IS_CARD_COMMERCE) {
                    cardCommerceValidations();
                } else {
                    cardDealerValidations();
                }
                if(resp.responseBody != null){
                    return;
                }
                authorizeCallout();
                return ;
            }
            
            
        }catch(exception ex){
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,ex,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Exception'));
            return;
        }
    }
    /*
     * Once all the validations are done as part of Authorize API, we need to make callout to TSYS to Request Authorization from the Request we got from Authorize API
     * If TSYS will send a success message , we are creating a pos transaction and pos transaction detail and sending the response back to Auhtorize API
     * 
     */ 
    // Replacing TSYS call with Generic call to route the call based on the country
    public static void authorizeCallout(){
       // GC_CA_Web_TSYS_GenerateJSON.webRequest tsysReq = new GC_CA_Web_TSYS_GenerateJSON.webRequest();
       // GC_CA_Web_TSYS_GenerateJSON.WebResponse tsysResponse = new GC_CA_Web_TSYS_GenerateJSON.WebResponse();
       GC_CA_POS_APIGenericJSON.APIRequest authRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
       GC_CA_POS_APIGenericJSON.APIResponse authResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
       authRequest.accountNumber = catCardAccountList[0].AccountNumber;
        //tsysReq.transactionTrackingId = API_POS_Utility.generateRandomNumber();
       //GC_CA_Web_TSYS_GenerateJSON.amount reqAmt = new GC_CA_Web_TSYS_GenerateJSON.amount();
        authRequest.amount = reqst.tenderAmount;
        //authRequest.currencyv = reqst.tenderCurrency;
       // tsysReq.amount = reqAmt;
       authRequest.authorizationCurrency = reqst.tenderCurrency;
       authRequest.accountCountry = reqst.accountCountry;
       authRequest.merchantCategoryCode = lstDealerLoc[0].Merchant_Category_Code__c;
       authRequest.storeNbr = lstDealerLoc[0].Merchant_ID__c;
       // tsysReq.typev = API_POS_Constants.PURCHASE;
        //GC_CA_Web_TSYS_GenerateJSON.cardExpiration reqCardInfo = new GC_CA_Web_TSYS_GenerateJSON.cardExpiration();
       // reqCardInfo.nonExpiring = 'true';
       // reqCardInfo.unavailable = 'false';
        //reqCardInfo.datev = system.now().addYears(50).format('yyyy-MM-dd');
        //tsysReq.cardExpiration = reqCardInfo;
        //tsysResponse = GC_CA_Web_RequestAuthByCard.getAuthorizationsByCard(tsysReq);
        authResponse = GC_CA_POS_AuthHandler.getAuthRequest(authRequest);
        system.debug('***tsysResponse**'+authResponse);
        catCardCorporateAccountList = API_POS_Utility.FindParent(reqst.accountId);
        list<POS_Transactions__c> newCardTransactions = new list<POS_Transactions__c>();
        if(authResponse.errorMessage != null && !authResponse.isSuccess ){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage(String.valueOf(authResponse.statusCode),String.valueOf(authResponse.errorMessage)));
            String posId = API_POS_GenerateFailedPOSTransaction.generateFailedPOSTransaction(catCardAccountList, catCardCorporateAccountList, lstDealerLoc, authResponse);
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Error from callout',posId));
            return;
                
        }else if(authResponse.errorMessage == null && !authResponse.isSuccess){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('TsysErrorMessage',''));
            String posId = API_POS_GenerateFailedPOSTransaction.generateFailedPOSTransaction(catCardAccountList, catCardCorporateAccountList, lstDealerLoc, authResponse);
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Error from callout',posId));
            // System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'TSYS Auth Null Response Error'));
            return;
        }
        else{
            POS_Transactions__c posOrder = new POS_Transactions__c();
            posOrder.Account__c = catCardCorporateAccountList[0].ID;
            posOrder.Source_Database__c = catCardAccountList[0].SOURCE__c;
            posOrder.Transacting_Account_Name__c = catCardAccountList[0].Name;
            posOrder.Transacting_Account_Number__c = catCardAccountList[0].accountNumber;
            posOrder.currencyIsoCode = reqst.tenderCurrency;
            posOrder.Converted_Currency__c = reqst.tenderForeignCurrency;
            posOrder.Sub_Account_Number__c = catCardAccountList[0].parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? catCardAccountList[0].parent.accountNumber : '';
            posOrder.Sub_Account_Name__c = catCardAccountList[0].parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? catCardAccountList[0].parent.Name : '';
            newCardTransactions.add(posOrder);
            
        }
        list<POS_Transaction_Details__c> insertedPosTransDetail = new list<POS_Transaction_Details__c>();
        try {
            if (!newCardTransactions.isEmpty()) {
                SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
                    AccessType.CREATABLE,
                    newCardTransactions
                );
                insert newCreatexaction.getRecords();
                String posTransactionId = '';
                for (SObject strippedPos : newCreatexaction.getRecords()) {
                    posTransactionId = strippedPos.Id;
                }
                list<POS_Transaction_Details__c> lstPosTransDetail = new list<POS_Transaction_Details__c>(); 
                if(posTransactionId != ''){
                    POS_Transaction_Details__c posTransDetail = new POS_Transaction_Details__c();
                    /**start us:40981 */
                    List<TA_Country__c> countryRecord = New List<TA_Country__c>();
                    List<String> countryCode= New  List<String>();
                    /**end us:40981 */
                    posTransDetail.Account__c = catCardCorporateAccountList[0].ID;
                    posTransDetail.Transacting_Account_Name__c = catCardAccountList[0].Name;
                    posTransDetail.Transacting_Account_Number__c = catCardAccountList[0].accountNumber;
                    posTransDetail.Transacting_Account__c = catCardAccountList[0].id;   
                    posTransDetail.Sub_Account_Name__c = catCardAccountList[0].parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? catCardAccountList[0].parent.Name : '';
                    posTransDetail.Sub_Account_Number__c = catCardAccountList[0].parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? catCardAccountList[0].parent.accountNumber : '';
                    posTransDetail.Financing_Offer__c = (reqst.financingOfferId != null && reqst.financingOfferId != '') ? reqst.financingOfferId : null;
                    posTransDetail.Source_Database__c = catCardAccountList[0].source__c;
                    /**start us:40981 */
                    countryCode=posTransDetail.Source_Database__c.split('_');
                    if(!countryCode.isEmpty()){
                    countryRecord=[Select Id,Name,Country_Code__c,Bank_Id_Number__c,POS_Auth_Expiration_Days__c FROM TA_Country__c 
                       WHERE Country_Code__c=:countryCode[1] WITH USER_MODE];
                    }
                    Integer ExpirationDays = 30; // US 64739 // Adding default value for fall back option
                    if(!countryRecord.isEmpty()){
                        posTransDetail.Country__c = countryRecord[0].Id;
                        ExpirationDays =  countryRecord[0].POS_Auth_Expiration_Days__c != null ? Integer.valueOf(countryRecord[0].POS_Auth_Expiration_Days__c) :ExpirationDays ;
                    }
                    posTransDetail.Dealer_Location__c =  lstDealerLoc[0].Id;
                    /**end us:40981 */
                    posTransDetail.Transaction_Type__c = (reqst.financingOfferId != null && reqst.financingOfferId != '') ? API_POS_Constants.FINANCING_OFFER : API_POS_Constants.SALE;
                    if(API_POS_Utility.IS_CARD_COMMERCE){//36868
                        posTransDetail.Transaction_Status__c = authResponse.statusMsg == API_POS_Constants.APPROVED ? API_POS_Constants.OPEN_AUTH : API_POS_Constants.DECLINED;
                        posTransDetail.Batch_Status__c = '';
                        posTransDetail.Online_Order_ID__c = reqst.onlineOrderId;
                    } else {
                        posTransDetail.Transaction_Status__c = authResponse.statusMsg == API_POS_Constants.APPROVED &&  !reqst.isImmediateCapture ? API_POS_Constants.OPEN_AUTH : authResponse.statusMsg ;
                        //47591 - Batch Status should be Pending Capture only for Sale & TSYS Approved POS TRXs.
                        posTransDetail.Batch_Status__c = reqst.isImmediateCapture == true && authResponse.statusMsg == API_POS_Constants.APPROVED ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c : '';
                    }
                    
                    posTransDetail.Transaction_Date__c = system.now(); //Changed to system.now() for US 59221
                    posTransDetail.Tender_Amount__c = decimal.valueOf(reqst.tenderAmount);
                    posTransDetail.Tender_Amount_Converted__c = reqst.tenderAmountForeignCurrency;
                    posTransDetail.Approval_Code__c = authResponse.approvalCode;
                    posTransDetail.Auth_ID__c = authResponse.authId;
                    system.debug('**ExpirationDays***'+ExpirationDays);
                    posTransDetail.Auth_Expiration__c = system.today().addDays(ExpirationDays);
                    
                    posTransDetail.Dealer_Code__c = lstDealerLoc[0].Dealer_Code__c;
                    posTransDetail.Dealer_Name__c = lstDealerLoc[0].Dealer_Name__c;
                    posTransDetail.Dealer_Location_Code__c = lstDealerLoc[0].Name;
                    posTransDetail.Dealer_Location_Name__c = lstDealerLoc[0].Dealer_Location_Name__c;
                    posTransDetail.Origination_System__c = reqst.originApplicationName;
                    /**US - 80042 Starts */
                    String dealerCustomerNumber1 = reqst.dealerCustomerNumber;
                   if (String.isNotBlank(dealerCustomerNumber1)) {
                        posTransDetail.Dealer_Customer_Number__c = dealerCustomerNumber1.replaceAll('\\s+', '');
                   }
                   String dealerInvoiceNumber1 = reqst.dealerDocumentNumber;
                   if (String.isNotBlank(dealerInvoiceNumber1)) {
                        posTransDetail.Dealer_Invoice_Number__c = dealerInvoiceNumber1.replaceAll('\\s+', '');
                   }
                    /**US - 80042 Ends */
                    posTransDetail.Dealer_Invoice_Type__c = reqst.invoiceType;
                    //Check if orderTotalAmount value is available US:83434
                    if(reqst.orderTotalAmount != null && reqst.orderTotalAmount != ''){
                        posTransDetail.Dealer_Invoice_Total__c = decimal.valueOf(reqst.orderTotalAmount);
                    } 
                    posTransDetail.Dealer_Invoice_Total_Converted__c = reqst.orderTotalAmountForeignCurrency;
                    posTransDetail.CurrencyIsoCode = reqst.tenderCurrency;
                    posTransDetail.Converted_Currency__c = reqst.tenderForeignCurrency;
                    posTransDetail.POS_Transaction_Number__c = posTransactionId;
                    if(authResponse.TransactionDate != null){
                        posTransDetail.Effective_Date_FISV__c = authResponse.TransactionDate;
                    }
                    if(authResponse.TransactionTime != null){
                        posTransDetail.Effective_Time_FISV__c = authResponse.TransactionTime;
                    }
                    lstPosTransDetail.add(posTransDetail);
                    lstPosTransDetail = GC_POS_CreatePOSTransactionsWithRetry.insertTrxDetails(lstPosTransDetail);
                    System.debug('lstPosTransDetail---> '+lstPosTransDetail);
                    if (!lstPosTransDetail.isEmpty()) {
                        SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                            AccessType.CREATABLE,
                            lstPosTransDetail
                        );
                        // insert newCreatePosTrxDetail.getRecords();
                        for (SObject strippedPos : newCreatePosTrxDetail.getRecords()) {
                            insertedPosTransDetail.add((POS_Transaction_Details__c) strippedPos);
                        }
                    }
                }
                
                if(!insertedPosTransDetail.isEmpty()){
                    // System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                    Boolean systemError = false;
                    for(POS_Transaction_Details__c obj : insertedPosTransDetail) {
                        if(obj.Transaction_Status__c == 'SystemError') {
                            systemError = true;
                        }
                    }

                    if(systemError) {
                        resp.statusCode = 400;
                        resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateWebResponseCustomMessage('400',String.valueOf('There were problems with your request. See details for help.')));
                        System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Declined Response',insertedPosTransDetail[0].Id ));
                        return;
                    }

                    Response rspCls = new Response();
                    //36868
                    POS_Transaction_Details__c trxQueried = [SELECT Id, Name,Auth_Expiration__c FROM POS_Transaction_Details__c WHERE Id =: insertedPosTransDetail[0].Id WITH USER_MODE LIMIT 1];

                    if(API_POS_Utility.IS_CARD_COMMERCE){//36868
                        rspCls.posTransactionId = trxQueried.Id;
                        rspCls.posTransactionNumber = trxQueried.Name;
                        rspCls.status = authResponse.statusMsg == API_POS_Constants.APPROVED ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c ;
                    } else {
                        if(String.isBlank(authResponse.approvalCode) && authResponse.statusMsg == API_POS_Constants.DECLINED) {//Declined - 46868
                            API_POS_GenerateJSON.ErrorResponse errResp = API_POS_Utility.generateError('400', API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c);
                            System.debug('TSYS Request Auth By Card API Response - reason:' + authResponse.statusMsg);
                            System.debug('TSYS Request Auth By Card API Response - response:' + authResponse.statusMsg);
                            System.debug('TSYS Request Auth By Card API Response - approvalCode:' + authResponse.approvalCode);
                            list<details> details = new list<details>();
                            details det = API_POS_Utility.generateErrorDetail('', authResponse.statusMsg, '');//SubCode, Message, Field
                            details.add(det);
                            errResp.details = details;

                            resp.statusCode = 400;
                            resp.responseBody = API_POS_Utility.serializeJson(errResp);
                            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Declined Response',insertedPosTransDetail[0].Id ));
                            return;
                        }//46868 - Changes Ends.
                        
                        rspCls.posTransactionId = trxQueried.Id;
                        rspCls.posTransactionNumber = trxQueried.Name;
                        rspCls.authExpirationDate = datetime.newInstance(trxQueried.Auth_Expiration__c,Time.newInstance(0,0,0,0)).format('YYYY-MM-dd');  //system.now().adddays(30).format('YYYY-MM-dd');
                        // Need to get conditions for status field
                        rspCls.status = (authResponse.statusMsg == API_POS_Constants.APPROVED) && reqst.isImmediateCapture? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').API_Enum_Value__c : (authResponse.statusMsg == API_POS_Constants.APPROVED) && !reqst.isImmediateCapture ? API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Approved').API_Enum_Value__c : API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').API_Enum_Value__c ;
                        //(tsysResponse.response == API_POS_Constants.APPROVED) && !reqst.isImmediateCapture? 'TransactionApproved' : 'TransactionDeclined' ;
                    }
                    resp.statusCode = 200;
                    resp.responseBody = API_POS_Utility.serializeJson(rspCls);
                    System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Success Response',insertedPosTransDetail[0].Id));
                    return;
                }
                
            }
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.INFO, e.getStackTraceString());
            System.debug('Error Line Number+++ '+ e.getLineNumber());
            System.debug('Error Message+++ ' + e.getMessage());
            String posId = API_POS_GenerateFailedPOSTransaction.generateFailedPOSTransaction(catCardAccountList, catCardCorporateAccountList, lstDealerLoc, null);
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'POS Transaction Details Exception',posId));
            return;
        }
        
    }
    /*
     * ALL cat card dealer specific validations are done here  
     */ 
    public static void cardDealerValidations(){
        system.debug('**start cardDealerValidations**');
        validateAccountId();
        system.debug('**lstDealerLoc**'+lstDealerLoc);
        if(lstDealerLoc.isEmpty()){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            // String posId = API_POS_GenerateFailedPOSTransaction.generateFailedPOSTransaction(catCardAccountList, catCardCorporateAccountList, lstDealerLoc, null);
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found'));
            return;
        }
        
        validateAccountCountry();

        // Need to update this condition to match the AC
        if(!lstDealerLoc.isEmpty() && !catCardAccountList.isEmpty()){
            list<string> lstCountry = catCardAccountList[0].SOURCE__c.split('_');
            boolean countryCheck = lstCountry.contains(lstDealerLoc[0].Country__c);
            if(!countryCheck){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Acc Country and dealerlocation country doesnt match'));
                return;
            }
            
        }
        
        validateTenderAmount();
        validateTenderCurrency();//73467

        /*if(reqst.tenderAmountForeignCurrency != null && reqst.tenderAmountForeignCurrency > reqst.orderTotalAmountForeignCurrency){
            system.debug('**5**');
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
            return;
        }*/

        validateTenderForeignCurrencyIsRequired();

        //Note: reqst.invoiceType from API request is being validated against and all of them should be in Sync all the time in Order for API to work.
        // POS_Transaction_Details__c object Dealer_Invoice_Type__c picklist field values (Service, Parts, Sales, Rental, BalanceTransfer, Warranty, Rebuild), 
        // Also TA_MerchandiseProgram__c object Invoice_Type__c picklist field values (Service, Parts, Sales, Rental, BalanceTransfer) As of May 10th, 2024.
        // These picklist field values from both fields are matching with API Request InvoiceTypeEnum values (Service, Parts, Sales, Rental, BalanceTransfer, Warranty, Rebuild)
        Map<String,String> picklistValues = API_POS_Utility.picklistValues('POS_Transaction_Details__c','Dealer_Invoice_Type__c');
        if(!picklistValues.containsKey(reqst.invoiceType)){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('invoiceType'));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'invoiceType not found'));
            return;
        }
        if((reqst.financingOfferId != null && reqst.financingOfferId != '')){
            list<TA_MerchandiseProgram__c> merchandisePrg = [SELECT Id,Invoice_Type__c, Start_Date__c, End_Date__c, Minimum_Cost__c, Maximum_Cost__c from TA_MerchandiseProgram__c where Id =:reqst.financingOfferId and RecordType.Name = 'Cat Card Financing Offer' WITH USER_MODE];
            if(merchandisePrg.isEmpty()){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('financingOfferId'));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'financingOfferId not found'));
                return;
            }
            
            // Start: US 69881
            if(!(merchandisePrg[0].Invoice_Type__c.contains(reqst.invoiceType))){
				resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('financingOfferId', API_POS_Utility.IS_INVALID));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'financingOfferId is invalid for the invoiceType selected'));
                return;
            }
            // End: US 69881
           
            if(!(system.today() >= merchandisePrg[0].Start_Date__c && system.today() <= merchandisePrg[0].End_Date__c) ){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('financingOfferId'));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'financingOfferId not in Valid Dates'));
                return;
            }
            if(!(decimal.valueOf(reqst.tenderAmount) >= merchandisePrg[0].Minimum_Cost__c && decimal.valueOf(reqst.tenderAmount) <= merchandisePrg[0].Maximum_Cost__c)){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'financingOfferId amount not matching'));
                return;
            }
        }
        system.debug('**End cardDealerValidations**');
    }

    private static void getCountryRecords() {
        countryRecords = [SELECT Id, CurrencyIsoCode, CPC_POS_Currency_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c =: reqst.accountCountry WITH USER_MODE];
    }
    /*
     * 36868 - ALL cat card eCommerce specific validations are done here  
     */ 
    public static void cardCommerceValidations(){
        try{
            system.debug('**start cardCommerceValidations**');
            validateDealerCode();//Generic Error With Confidential__c as true in Error Sub Codes Custom Metadata Config
            
            validateAccountId();//Generic Error With Confidential__c as true in Error Sub Codes Custom Metadata Config
            
            validateAccountCountry();//Generic Error With Confidential__c as true in Error Sub Codes Custom Metadata Config
            
            reqst.tenderAmount = String.isNotBlank(reqst.tenderAmount) ? reqst.tenderAmount.replaceAll(',', '') : reqst.tenderAmount;
            reqst.orderTotalAmount = String.isNotBlank(reqst.orderTotalAmount) ? reqst.orderTotalAmount.replaceAll(',', '') : reqst.orderTotalAmount;
            reqst.tenderAmountForeignCurrency = String.isNotBlank(reqst.tenderAmountForeignCurrency) ? reqst.tenderAmountForeignCurrency.replaceAll(',', '') : reqst.tenderAmountForeignCurrency;
            reqst.orderTotalAmountForeignCurrency = String.isNotBlank(reqst.orderTotalAmountForeignCurrency) ? reqst.orderTotalAmountForeignCurrency.replaceAll(',', '') : reqst.orderTotalAmountForeignCurrency;
            validateTenderAmount();

            validateTenderAmountForeignCurrency();

            validateTenderForeignCurrencyIsRequired();

            validateTenderForeignCurrency();

            validateTenderCurrency();

            // Map<String,String> picklistValues = API_POS_Utility.picklistValues('POS_Transaction_Details__c','Dealer_Invoice_Type__c');
            list<string> lstInvoiceTypeForEcommerce = new list<string>{'parts'};//All lower case for case sensitivity proof
            //invoiceType is required so no need for null check before converting to lower case.
            if(!lstInvoiceTypeForEcommerce.contains(reqst.invoiceType.toLowerCase())){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('invoiceType'));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Invoice Type Validation Error'));
                return;
            }
            if((reqst.financingOfferId != null && reqst.financingOfferId != '')){
                list<TA_MerchandiseProgram__c> merchandisePrg = [SELECT Id, Start_Date__c, End_Date__c, Minimum_Cost__c, Maximum_Cost__c, (SELECT Id, Dealer_Location_Name__c, Dealer_Location__r.Name FROM merchandise_Dealer_Locations__r WHERE Dealer_Location__r.Dealer_Code__c =: lstDealerLoc[0].Dealer_Code__c) from TA_MerchandiseProgram__c where Id =:reqst.financingOfferId and RecordType.Name = 'Cat Card Financing Offer' AND Active__c = true AND Offer_Designation__c = 'Online' WITH USER_MODE];
                if(merchandisePrg.isEmpty()){
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('financingOfferId'));
                    System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Merchandise Program Not Found Error'));
                    return;
                }
                if(merchandisePrg[0].merchandise_Dealer_Locations__r.size() == 0){
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('financingOfferId'));
                    System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Merchandise Program Not Found Error'));
                    return;
                }
                Map<String,String> prgValues = API_POS_Utility.picklistValues('TA_MerchandiseProgram__c','Invoice_Type__c');
                system.debug('**prgValues**'+prgValues.keySet());
                if(!prgValues.containsKey(reqst.invoiceType)){
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('invoiceType'));
                    System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Merchandise Program Invoice Type Error'));
                    return;
                }
                if(!(system.today() >= merchandisePrg[0].Start_Date__c && system.today() <= merchandisePrg[0].End_Date__c) ){
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('financingOfferId'));
                    System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Merchandise Program Start, End Date Error'));
                    return;
                }
                if(!(decimal.valueOf(reqst.tenderAmount) >= merchandisePrg[0].Minimum_Cost__c && decimal.valueOf(reqst.tenderAmount) <= merchandisePrg[0].Maximum_Cost__c)){
                    resp.statusCode = 400;
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
                    System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Merchandise Program Minimum, Maximum Cost Error'));
                    return;
                }
            }
            system.debug('**End cardCommerceValidations**');

        } catch (Exception e) {
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Validation Exception' ));
            System.debug('Exception:'+e.getMessage() + ' stack trace:'+e.getStackTraceString());
            return;
        }
        
    }

    public static void validateDealerCode() {
        if(lstDealerLoc.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerCode'));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Dealer Location Not Found Error'));
            return;
        }
    }
    public static void validateAccountId() {
        if(catCardAccountList.isEmpty()){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
            // String posId = API_POS_GenerateFailedPOSTransaction.generateFailedPOSTransaction(catCardAccountList, catCardCorporateAccountList, lstDealerLoc, null);
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account Not Found Error'));
            return;
        }
    }
    public static void validateAccountCountry() {
        if(reqst.accountCountry != null && !catCardAccountList.isEmpty()){
            list<string> lstCountry = catCardAccountList[0].SOURCE__c.split('_');
            boolean countryCheck = lstCountry.contains(reqst.accountCountry);
            if(!countryCheck){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account Country does not contain in Account Source Error'));
                return;
            }
            getCountryRecords();
        }
    }
    public static void validateTenderAmount() {
        if(reqst.orderTotalAmount != null&& reqst.orderTotalAmount != '' && decimal.valueOf(reqst.tenderAmount) > decimal.valueOf(reqst.orderTotalAmount)){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Tender Amount is More than Order Total Amount Error'));
            return;
        }
    }
    public static void validateTenderAmountForeignCurrency() {
        if(reqst.tenderAmountForeignCurrency != null && reqst.orderTotalAmountForeignCurrency != null && decimal.valueOf(reqst.tenderAmountForeignCurrency) > decimal.valueOf(reqst.orderTotalAmountForeignCurrency)){
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmountForeignCurrency'));
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Tender Amount Foreign Currency is More than Order Total Amount Foreign Currency Error'));
            return;
        }
    }
    public static void validateTenderForeignCurrencyIsRequired() {
        if(reqst.tenderAmountForeignCurrency != null && reqst.tenderForeignCurrency == null){//Required ONLY When tenderAmountForeignCurrency is obtained
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('tenderForeignCurrency', API_POS_Utility.IS_REQUIRED));//tenderForeignCurrency is Required.
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Tender Foreign Currency is Required Error'));
            return;
        }
    }
    public static void validateTenderForeignCurrency() {
        if(reqst.tenderAmountForeignCurrency != null && reqst.tenderForeignCurrency != null && reqst.tenderForeignCurrency != countryRecords[0].CPC_POS_Currency_Code__c){//Valid data check for tenderForeignCurrency ONLY When tenderAmountForeignCurrency & tenderForeignCurrency is obtained
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('tenderForeignCurrency', API_POS_Utility.IS_INVALID));//tenderForeignCurrency is Invalid.
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Tender Foreign Currency is Not Same as Country Converted Currency (CPC_POS_Currency_Code__c) Error'));
            return;
        }
    }
    public static void validateTenderCurrency() {
        System.debug('countryRecords[0].GP_Currency_Code__c '+countryRecords[0].GP_Currency_Code__c);
        if(reqst.tenderCurrency != null && reqst.tenderCurrency != countryRecords[0].GP_Currency_Code__c){//Valid data check for tenderCurrency ONLY When tenderCurrency is obtained
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderCurrency'));//tenderCurrency is Invalid.
            System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Tender Currency is Not Same as Country Default Currency Code (GP_Currency_Code__c) Error'));
            return;
        }
    }

    private static String getUserPortalCountry(){
        Id userId = UserInfo.getUserId();
        List<User> users = [SELECT Id, Portal_Country__c FROM User WHERE Id = :userId WITH USER_MODE]; 

        if(users == null || users.isEmpty()){
            return null;
        } else{
            return users[0].Portal_Country__c;
        }
    }
    //US 68582 End
}