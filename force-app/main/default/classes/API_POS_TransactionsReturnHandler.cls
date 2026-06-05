/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-05
 *  Description     :   This class handles the processing of dealer transactions return requests. It extends API_POS_AbstractHandler for shared functionality.
 *              		It validates Required fields, various parameters and creates POS transaction details return records.
 * 
 * 
 *  Changed By      :   Rajesh Meda
 *  Created Date    :   2024-04-05
 *  Description     :   Initial Implementation.
 *******************************************************************************/
 public with sharing class API_POS_TransactionsReturnHandler extends API_POS_AbstractHandler {
    private static List<POS_Transaction_Details__c> posTransactionDetails = new List<POS_Transaction_Details__c>();
    private static List<Account> accounts = new List<Account>();
    private static List<Dealer_Location__c> dealerLocations = new List<Dealer_Location__c>();
    private static List<TA_Country__c> countryRecords = new List<TA_Country__c>();
    private static Map<String, String> subAndCorpAccountDetailsMap = new Map<String, String>();
    private static Decimal returnAmountDecimal;
    private static Boolean validationFailed = false;
    public static Request reqst;
    public static RestResponse resp;
    public static RestRequest restReq;
    public static String posId;

    
    /**
     * Description: Handles the dealer transactions return request.
     *              Checks for required fields Based on URI and custom metadata API_Error_Messages__mdt , API_Error_Sub_Code__mdt.
     *              If any validation errors occur, generates appropriate error responses.
     *              If all validations pass, creates POS transaction details return records and sends success response.
     *              
     * @param req The REST request object containing the request details.
     * @param rsp The REST response object used to generate responses.
     */
    public static void handleDealerTransactionsReturnRequest(RestRequest req, RestResponse rsp) {
        System.debug('Dealer Transactions Return API URI: '+ req.requestURI);
        try {
            API_POS_Utility.uri = req.requestURI;
            API_POS_Utility.getApiInfo(req.requestURI);
            //Above method sets API_POS_Utility.IS_CREDIT_DEALER TO true if URI contains dealer AND catCredits (uri.contains('dealer') && lstUri.contains('catCredits') )
            // Validate the required fields
            API_POS_AbstractHandler.handle(req, rsp);
             reqst = API_POS_AbstractHandler.requestTyped;
            restReq = req;
            posId = getPOSTransactionDetail(restReq);
            if (API_POS_AbstractHandler.err != null) {
                System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Required Fields validation error'));
                return;
            }


            Request reqTyped = API_POS_AbstractHandler.requestTyped;
            Map<String, String> reqUntyped = new Map<String, String>();
            for (String fieldName : API_POS_AbstractHandler.requestUntyped.keySet()) {
                reqUntyped.put(fieldName, String.valueOf(API_POS_AbstractHandler.requestUntyped.get(fieldName)));
            }
            //accountCountry*, accountId*, dealerLocationId*, originApplicationName* - RestResponse rsp = generateGenericError(rsp); return;
            //posTransactionId, returnAmount*, invoiceCurrency, dealerCreditInvoiceNumber - 
            
            String returnAmountCleaned = reqTyped.returnAmount.replaceAll('[^0-9.]', '');
            returnAmountDecimal = Decimal.valueOf(returnAmountCleaned);
        
            // Check if we have a POS Transaction Detail Id in the request
            if(String.isNotBlank(reqTyped.posTransactionId)) {
                handlePOSTransactionId(reqTyped, rsp);
                if(validationFailed) {
                    //System.enqueueJob(new IntegrationLogQueueable(restReq,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Required Fields validation error'));
                    return;
                }
            } 
			
            //check returnAmount contains more than two digits after decimal.
            if(String.isNotBlank(reqTyped.returnAmount)) {
                Boolean validated = handleReturnAmount(reqTyped.returnAmount);
                if(!validated) {
                    System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'returnAmount is not a valid increment.', posId));
                    return;
                }
            } 
            
            // Check if we have accountId in the request
            if(String.isNotBlank(reqTyped.accountId)) {
                //Check Account Record Type is Commercial_Account_Type And Account_Classification_TSYS__c is 'Individual'
                checkAccountIdIsValid(reqTyped, rsp);
                getSubAndCorpAccountDetails();
                if(validationFailed) {
                    return;
                }
            }

            // Check if we have dealerLocationId in the request
            if(String.isNotBlank(reqTyped.dealerLocationId)) {
                //Check dealerLocationId Matches with Dealer Code on POS Transaction Detail Record
                checkDealerLocationIdIsValid(reqTyped, rsp);
                if(validationFailed) {
                    return;
                }
            }

            // Check if we have accountCountry in the request. It should Match with 
            //If Account Id Provided - Account Country of AccountId AND
            //If Dealer Location Id Provided - Country on Dealer Location Id
            if(String.isNotBlank(reqTyped.accountCountry) && String.isNotBlank(reqTyped.dealerLocationId) && String.isNotBlank(reqTyped.accountId)) {
                //Check accountCountry Matches with Account Country of AccountId, Country of Delaer Location Id
                checkAccountCountryIsValid(reqTyped, rsp);
                getCountryRecords(reqTyped);
                if(validationFailed) {
                    return;
                }
            }

            //Validations passed so create transaction return and send success response.
            createPOSTransactionDetailsReturn(reqTyped, rsp);

        } catch (exception e) {
            System.debug('Dealer Transactions Return API Exception: ' + e.getMessage() + ' at line: ' + e.getLineNumber() + ' is caused by: ' + e.getCause() + ' Stack Trace: ' + e.getStackTraceString());
            rsp = generateGenericError(rsp); 
            return;
        }        
    }

    /**
     * Description: Retrieves the specific error message associated with the given field name in custom metadata API_Error_Messages__mdt , API_Error_Sub_Code__mdt for this URI.
     * 
     * @param fieldName The name of the field for which the error message is to be retrieved.
     * @return String The specific error message associated with the field, or an empty string if not found.
     */
    private static String getFieldSpecificErrorMessage(String fieldName) {
        String fieldSpecificErrorMessage = '';

        if(API_POS_Utility.mapSubErrorMsgRec.containsKey(fieldName) && API_POS_Utility.mapSubErrorMsgRec.get(fieldName).Error_Message__c != null) {
            fieldSpecificErrorMessage = API_POS_Utility.mapSubErrorMsgRec.get(fieldName).Error_Message__c;
        }
        return fieldSpecificErrorMessage;
    }

    /**
     * Description: Generates a field-specific error response for the REST API for the given field name in custom metadata API_Error_Messages__mdt , API_Error_Sub_Code__mdt for this URI.
     *              Sets the status code of the response to 400 (Bad Request).
     *              Constructs an error response payload with details based on the field name and error message.
     *              Serializes the error response payload into JSON format and sets it as the response body.
     * 
     * @param rsp The REST response object to be populated with the error response.
     * @param fieldName The name of the field associated with the error.
     * @param fieldSpecificErrorMessage The specific error message to be included in the response, if available.
     * @return RestResponse The populated REST response object containing the error response details.
     */
    private static RestResponse generateFieldSpecificErrorResponse(RestResponse rsp, String fieldName, String fieldSpecificErrorMessage) {
        validationFailed = true;
        rsp.statusCode = 400;
        //custom mdt - confidential is false then error message will be fieldName + ' ' + API_POS_Utility.IS_INVALID
        API_POS_Utility.ErrorResponse errResp = API_POS_Utility.generateErrorResponse(fieldName);
        
        if(String.isNotBlank(fieldSpecificErrorMessage)) {
            errResp.details[0].message = fieldSpecificErrorMessage;
        }
        System.debug('errResp:' + errResp);
        rsp.responseBody = API_POS_Utility.serializeJson(errResp);
       //Q System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
        return rsp;
    }
    
    /**
     * Description: Generates a generic error response for the REST API.
     *              Sets the status code of the response to 400 (Bad Request).
     *              Constructs an error response payload with default details.
     *              Serializes the error response payload into JSON format and sets it as the response body.
     * 
     * @param rsp The REST response object to be populated with the error response.
     * @return RestResponse The populated REST response object containing the generic error response details.
     */
    private static RestResponse generateGenericError(RestResponse rsp) {
        validationFailed = true;
        rsp.statusCode = 400;
        rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
        return rsp;
    }

    private static void handlePOSTransactionId(Request reqTyped, RestResponse rsp) {
        // Get the transaction details from DB and check if it exists
        posTransactionDetails= [SELECT Id, Auth_ID__c, Dealer_Code__c, Auth_Expiration__c, Batch_Status__c, POS_Transaction_Number__r.POS_Transaction_Amount_Spent__c, 
                                Account__c, Transacting_Account_Name__c, Transacting_Account_Number__c, Transacting_Account__c, Sub_Account_Name__c, Sub_Account_Number__c, Approval_Code__c, Transaction_Status__c,
                                Dealer_Customer_Number__c, Dealer_Invoice_Number__c, Dealer_Invoice_Total__c, Dealer_Invoice_Total_Converted__c, Dealer_Invoice_Type__c, Transaction_Location_Name__c,
                                Purchase_Order_Number__c, Financing_Offer__c, Company_Account_Name__c, Company_Account_Number__c, Converted_Currency__c, Transaction_Date__c,
                                Credit_Invoice_Number__c, CurrencyIsoCode, Dealer_Location_Code__c, Dealer_Location_Name__c, Dealer_Name__c, Dealer_Work_Order_Number__c, Transaction_Code__c,
                                Online_Order_ID__c, Origination_System__c, Origination_System_Username__c, POS_Transaction_Number__c, Promo_ID__c, Source_Database__c, Tender_Amount__c,
                                Tender_Amount_Converted__c, Transaction_Type__c

                                FROM POS_Transaction_Details__c
                                WHERE Id =: reqTyped.posTransactionId WITH USER_MODE
                            ];

        //Now Check if there are valid pos transaction details with batch status as Captured and returnAmount <= amount spent on transaction.
        if(posTransactionDetails.size() > 0) {
            checkPOSTransactionDetailRecordIsValid(posTransactionDetails[0], reqTyped, rsp);
        }
        else {//no valid pos transaction details, then throw an error.
            String fieldName = 'posTransactionId';
            String fieldSpecificErrorMessage = getFieldSpecificErrorMessage(fieldName);
            rsp = generateFieldSpecificErrorResponse(rsp, fieldName, fieldSpecificErrorMessage);
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'POS TRX not found'));
            return;
        }
    }

    /**
     * Description: Handles the processing of a POS transaction ID provided in the request.
     *              Retrieves transaction details from the database based on the provided ID.
     *              Validates the existence of the transaction details and its status.
     *              If transaction details are found, further validation is performed.
     *              If no valid transaction details are found, generates a field-specific error response.
     * 
     * @param reqTyped The typed request object containing the transaction ID to be handled.
     * @param rsp The REST response object to be populated with error response, if applicable.
     */
    private static void checkPOSTransactionDetailRecordIsValid(POS_Transaction_Details__c posTransactionDetail, Request reqTyped, RestResponse rsp) {
        if(posTransactionDetail.Transaction_Type__c != API_POS_Constants.SALE && posTransactionDetail.Transaction_Type__c != API_POS_Constants.FINANCING_OFFER){
            String fieldName = 'transactionType';
            String fieldSpecificErrorMessage = getFieldSpecificErrorMessage(fieldName);
            String transactionType = String.isNotBlank(posTransactionDetail.Transaction_Type__c) ? posTransactionDetail.Transaction_Type__c : 'blank';
            String enumValue = API_POS_AbstractHandler.getEnumFromApiEnumToSFValueMap(transactionType);
            String transactionTypeEnum =  String.isNotBlank(enumValue) ? enumValue : transactionType.deleteWhitespace();
            fieldSpecificErrorMessage = fieldSpecificErrorMessage.replace('{0}', transactionTypeEnum);
            rsp = generateFieldSpecificErrorResponse(rsp, fieldName, fieldSpecificErrorMessage);
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Transaction Type error', posId));
            return;
        }

        if(String.isBlank(posTransactionDetail.Batch_Status__c) && posTransactionDetail.Batch_Status__c != API_POS_Constants.CAPTURED && String.isNotBlank(posTransactionDetails[0].Transaction_Status__c) ){
            String fieldName = 'batchStatus';
            String fieldSpecificErrorMessage = getFieldSpecificErrorMessage(fieldName);
            String transactionStatus = String.isNotBlank(posTransactionDetail.Transaction_Status__c) ? posTransactionDetail.Transaction_Status__c : 'blank';
            //Business wants to show real value stored in the field.
            fieldSpecificErrorMessage = fieldSpecificErrorMessage.replace('{0}', transactionStatus);
            rsp = generateFieldSpecificErrorResponse(rsp, fieldName, fieldSpecificErrorMessage);
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Batch Status error', posId));
            return;
        }

        if(posTransactionDetail.Batch_Status__c != API_POS_Constants.CAPTURED){
            String fieldName = 'batchStatus';
            String fieldSpecificErrorMessage = getFieldSpecificErrorMessage(fieldName);
            String batchStatus = String.isNotBlank(posTransactionDetail.Batch_Status__c) ? posTransactionDetail.Batch_Status__c : 'blank';
            String enumValue = API_POS_AbstractHandler.getEnumFromApiEnumToSFValueMap(batchStatus);
            String batchStatusEnum =  String.isNotBlank(enumValue) ? enumValue : batchStatus.deleteWhitespace();
            fieldSpecificErrorMessage = fieldSpecificErrorMessage.replace('{0}', batchStatusEnum);
            rsp = generateFieldSpecificErrorResponse(rsp, fieldName, fieldSpecificErrorMessage);
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'batch status captured error',posId));
            return;
        }
        
        if(returnAmountDecimal > posTransactionDetail.POS_Transaction_Number__r.POS_Transaction_Amount_Spent__c){
            String fieldName = 'returnAmount';
            String fieldSpecificErrorMessage = fieldName + ' ' + API_POS_Utility.IS_INVALID;
            rsp = generateFieldSpecificErrorResponse(rsp, fieldName, fieldSpecificErrorMessage);
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Return amount greater than trx amount',posId));
            return;
        }
        /**US - 98942 starts */
        String sourceDb = posTransactionDetail.Source_Database__c;
        String trxType = posTransactionDetail.Transaction_Type__c;
        Decimal amtSpent = posTransactionDetail.POS_Transaction_Number__r.POS_Transaction_Amount_Spent__c;
        if (sourceDb != null && sourceDb.startsWith('FISV_') &&  trxType == API_POS_Constants.FINANCING_OFFER &&  amtSpent != 0 && returnAmountDecimal != amtSpent) {           
            resp.statusCode = 500;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('returnAmount'));
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Return amount greater than trx amount',posId));
            return;
        }
         /**US - 98942 Ends */
    }

    /**
     * Description: Checks the validity of the provided account ID.
     *              Retrieves account details from the database based on the provided ID.
     *              Validates that the account exists, has a specific record type, and classification.
     *              If the account ID provided does not exist or does not meet the required criteria, generates a generic error response.
     * 
     * @param reqTyped The typed request object containing the account ID to be validated.
     * @param rsp The REST response object to be populated with error response, if applicable.
     */
    private static void checkAccountIdIsValid(Request reqTyped, RestResponse rsp) {
        accounts = [SELECT Id, RecordType.DeveloperName, Account_Classification_TSYS__c, Account_Country__c, SOURCE__c, AccountNumber, Name, 
                    ParentId, Parent.Account_Classification_TSYS__c, Parent.AccountNumber, Parent.Name,  //Sub Account
                    Parent.ParentId, Parent.Parent.Account_Classification_TSYS__c, Parent.Parent.AccountNumber, Parent.Parent.Name  //Corporate Account
                    FROM Account 
                    WHERE Id =: reqTyped.accountId AND RecordType.DeveloperName = :API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE AND Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL WITH USER_MODE];
        if(accounts.size() == 0) {
            //Account Id Provided does not exist in SF DB.
            rsp = generateGenericError(rsp); 
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'AccountId is invalid',posId));
            return;
        }
    }

    /**
     * Description: Checks the validity of the provided dealer location ID.
     *              Retrieves dealer location details from the database based on the provided ID.
     *              Validates that the dealer location exists and matches the dealer code of the associated POS transaction details.
     *              If the dealer location ID provided does not exist or does not match, generates a generic error response.
     * 
     * @param reqTyped The typed request object containing the dealer location ID to be validated.
     * @param rsp The REST response object to be populated with error response, if applicable.
     */
    private static void checkDealerLocationIdIsValid(Request reqTyped, RestResponse rsp) {
        dealerLocations = [SELECT Id, Country__c, Dealer_Code__c, Dealer_Name__c, Name, Dealer_Location_Name__c FROM Dealer_Location__c WHERE Id=: reqTyped.dealerLocationId WITH USER_MODE];

        if(dealerLocations.size()  > 0) {
            //Dealer Location Id exist in SF. And it should Match with posTransactionId if Provided.So validate it.
            if(posTransactionDetails.size() > 0 && dealerLocations[0].Dealer_Code__c != posTransactionDetails[0].Dealer_Code__c) {
                rsp = generateGenericError(rsp); 
                System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'DealerCode mismatch',posId));
                return;
            }
        } else {
            //Dealer Location Id Provided does not exist in SF DB.
            rsp = generateGenericError(rsp); 
            System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerlocationId  not found',posId));
            return;
        }
    }

    /**
     * Description: Checks the validity of the account country based on the provided dealer location and account details.
     *              Validates that both dealer location and account details exist and match the provided country.
     *              If the account country does not match the provided criteria, generates a generic error response.
     * 
     * @param reqTyped The typed request object containing the account country and related details to be validated.
     * @param rsp The REST response object to be populated with error response, if applicable.
     */
    private static void checkAccountCountryIsValid(Request reqTyped, RestResponse rsp) {
        //ONLY when dealerLocationId is Present in request and exist in SFDB, accountId is Present in request and exist in SFDB.
        if(dealerLocations.size() > 0 && accounts.size() > 0) {
            //Throw Error if dealerLocation Country does not match with accountCountry received in request OR Source on Account does not Match accountCountry recevied in request.
            if(reqTyped.accountCountry != dealerLocations[0].Country__c &&  !accounts[0].SOURCE__c.ContainsIgnoreCase(reqTyped.accountCountry)) {
                rsp = generateGenericError(rsp); 
                System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'AccountCountry mismatch',posId));
                return;
            }
        }
    }

    private static void getCountryRecords(Request reqTyped) {
        countryRecords = [SELECT Id, CurrencyIsoCode, CPC_POS_Currency_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c =: reqTyped.accountCountry WITH USER_MODE];
    }

    /**
     * Description: Retrieves and populates sub-account and corporate account details based on the individual account.
     *              Checks if the individual account has a sub-account or is associated with a corporate account.
     *              If a sub-account exists, populates sub-account details in the subAndCorpAccountDetailsMap.
     *              If a corporate account exists, populates corporate account details in the subAndCorpAccountDetailsMap.
     */
    private static void getSubAndCorpAccountDetails() {
        Account individualAccount = accounts[0];//Individual Account from API Request

        //When Individual Accuont has Sub Account.
        if (individualAccount.ParentId != null && individualAccount.Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT) {
            
            subAndCorpAccountDetailsMap.put('subAccountNumber', individualAccount.Parent.AccountNumber);
            subAndCorpAccountDetailsMap.put('subAccountName', individualAccount.Parent.Name);

            //If Sub Account Has Corporate Account, then Populate Corp Account Details
            if (individualAccount.Parent.ParentId != null && individualAccount.Parent.Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE) {
                
                subAndCorpAccountDetailsMap.put('corpAccountId', individualAccount.Parent.ParentId);
            }
        }
        //When Individual Account has No Sub Account. ONLY Corporate Account
        if (individualAccount.ParentId != null && individualAccount.Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE) {
            
            subAndCorpAccountDetailsMap.put('corpAccountId', individualAccount.ParentId);
        }
        System.debug('subAndCorpAccountDetailsMap: '+subAndCorpAccountDetailsMap);
    }

    /**
     * Description: Builds a new POS Transactions record based on the provided account, sub-account, and country details.
     *              Populates relevant fields of the POS Transactions record including source database, transacting account details,
     *              sub-account details, and currency information.
     * 
     * @return A new POS Transactions record populated with relevant details.
     */
    private static POS_Transactions__c buildNewPOSTransactionsRecord() {
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        //POS_Transaction_Amount_Spent__c is Rollup SUM of Transaction Amount of POSTransactionDetails
        if(accounts.size() > 0) {
            Account individualAccount = accounts[0];
            posTransactions.Source_Database__c = individualAccount.SOURCE__c;
            posTransactions.Transacting_Account_Number__c = individualAccount.AccountNumber;
            posTransactions.Transacting_Account_Name__c = individualAccount.Name;

            if(subAndCorpAccountDetailsMap.size() > 0) {
                posTransactions.Account__c = subAndCorpAccountDetailsMap.containsKey('corpAccountId') ? subAndCorpAccountDetailsMap.get('corpAccountId') : null;

                posTransactions.Sub_Account_Number__c = subAndCorpAccountDetailsMap.containsKey('subAccountNumber') ? subAndCorpAccountDetailsMap.get('subAccountNumber') : null;
                posTransactions.Sub_Account_Name__c = subAndCorpAccountDetailsMap.containsKey('subAccountName') ? subAndCorpAccountDetailsMap.get('subAccountName') : null;
            }

            //TA Country Data related to Account Country Received in Request.
            if(countryRecords.size() > 0) {
                //Note: This mapping should match with mapping defined in API_POS_Card_Dealer_AuthorizeHandler.cls.
                // Because this class Authorizes transaction with TSYS system and uses the tenderCurrency (GP_Currency_Code__c) as the transactionCurrency in Authorization Request to TSYS.
                // So when returns are processed, Return Request to TSYS (RemoveAuthorization API) Should also use same currency code as RequestAuthorization.
                posTransactions.CurrencyIsoCode = countryRecords[0].GP_Currency_Code__c;
                posTransactions.Converted_Currency__c = countryRecords[0].CPC_POS_Currency_Code__c;
            }
        }
		System.debug('posTransactions: '+posTransactions);
        return posTransactions;
    }

    /**
     * Description: Copies relevant fields from an existing POS Transaction Details record to a new instance.
     *              Performs a clone operation to create a fresh copy without preserving system audit fields data and auto number data.
     * 
     * @param existingTransactionDetails The existing POS Transaction Details record to be copied from.
     * @return A new instance of POS Transaction Details populated with relevant details from the existing record.
     */
    private static POS_Transaction_Details__c copyFromExistingPOSTransactionDetailsRecord(POS_Transaction_Details__c existingTransactionDetails) {
        //Required POS transaction details and removed POS_Transaction_Number__r.POS_Transaction_Amount_Spent__c from query to avoid clone record to have this relationship data which causes dml insert error "Cannot specify both an external ID reference and a salesforce id"
        List<POS_Transaction_Details__c> existingPosTrxDetail = [SELECT Id, Auth_ID__c, Dealer_Code__c, Auth_Expiration__c, Batch_Status__c, 
                                Account__c, Transacting_Account_Name__c, Transacting_Account_Number__c,Transacting_Account__c, Sub_Account_Name__c, Sub_Account_Number__c, Approval_Code__c, Transaction_Status__c,
                                Dealer_Customer_Number__c, Dealer_Invoice_Number__c, Dealer_Invoice_Total__c, Dealer_Invoice_Total_Converted__c, Dealer_Invoice_Type__c, Transaction_Location_Name__c,
                                Purchase_Order_Number__c, Financing_Offer__c, Company_Account_Name__c, Company_Account_Number__c, Converted_Currency__c, Transaction_Date__c,
                                Credit_Invoice_Number__c, CurrencyIsoCode, Dealer_Location_Code__c, Dealer_Location_Name__c, Dealer_Name__c, Dealer_Work_Order_Number__c, Transaction_Code__c,
                                Online_Order_ID__c, Origination_System__c, Origination_System_Username__c, POS_Transaction_Number__c, Promo_ID__c, Source_Database__c, Tender_Amount__c,
                                Tender_Amount_Converted__c, Transaction_Type__c

                                FROM POS_Transaction_Details__c
                                WHERE Id =: existingTransactionDetails.Id WITH USER_MODE
                            ];

        POS_Transaction_Details__c posTransactionDetail = new POS_Transaction_Details__c();
        //Clone - preserveId : false, isDeepClone : true, preserveReadOnlyTimeStamps : false, preserveAutoNumber : false. 
        //Because we are creating new transaction details for return So no need to duplicate Id, copy any of system audit fields data and Auto number data. we want fresh data.
        posTransactionDetail = existingPosTrxDetail[0].clone(false, false, false, false);

        return posTransactionDetail;
    }

    /**
     * Description: Constructs a new instance of POS Transaction Details based on the provided parameters.
     *              If an existing POS Transaction Details record matches the given criteria, relevant details are copied from it.
     *              Otherwise, a new record is created with details extracted from the request and related data.
     * 
     * @param posTransactionsRecordId The ID of the associated POS Transactions record.
     * @param reqTyped The request object containing transaction details.
     * @return A new instance of POS Transaction Details populated with appropriate data.
     */
    private static POS_Transaction_Details__c buildNewPOSTransactionDetailsRecord(Id posTransactionsRecordId, Request reqTyped) {
        POS_Transaction_Details__c newPOSTransactionDetail = new POS_Transaction_Details__c();
        if(posTransactionDetails.size() > 0) {

            //Matched Scenario - Copy Some details from Existing Transansaction Details
            POS_Transaction_Details__c existingTransactionDetails = posTransactionDetails[0];
            newPOSTransactionDetail = copyFromExistingPOSTransactionDetailsRecord(existingTransactionDetails);
        } 
        else {

            //Unmatched Scenario - posTransactionDetailsId in request does not exist in SF. So Creating brand new one.
            if(accounts.size() > 0) {
                Account individualAccount = accounts[0];
                newPOSTransactionDetail.Transacting_Account_Number__c = individualAccount.AccountNumber;
                newPOSTransactionDetail.Transacting_Account_Name__c = individualAccount.Name;
                
                if(subAndCorpAccountDetailsMap.size() > 0) {
                    newPOSTransactionDetail.Account__c = subAndCorpAccountDetailsMap.containsKey('corpAccountId') ? subAndCorpAccountDetailsMap.get('corpAccountId') : null;
    
                    newPOSTransactionDetail.Sub_Account_Number__c = subAndCorpAccountDetailsMap.containsKey('subAccountNumber') ? subAndCorpAccountDetailsMap.get('subAccountNumber') : null;
                    newPOSTransactionDetail.Sub_Account_Name__c = subAndCorpAccountDetailsMap.containsKey('subAccountName') ? subAndCorpAccountDetailsMap.get('subAccountName') : null;
                }
            }
        }

        //Common Data in Both Scenarios.
        Account individualAccount = accounts[0];
        newPOSTransactionDetail.Source_Database__c = individualAccount.SOURCE__c;
        newPOSTransactionDetail.Transaction_Type__c = API_POS_Constants.RETURNC;
        newPOSTransactionDetail.Transaction_Status__c = API_POS_Constants.APPROVED;
        newPOSTransactionDetail.Batch_Status__c = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c;
        newPOSTransactionDetail.Origination_System__c = API_POS_Constants.ERP;
        newPOSTransactionDetail.Transaction_Date__c = System.now(); //Changed to system.now() for US 59221
        newPOSTransactionDetail.Tender_Amount__c = -1 * returnAmountDecimal; // Transaction Amount. Insert as inverse
        newPOSTransactionDetail.POS_Transaction_Number__c = posTransactionsRecordId;// POS Transactions (Newly Created One - Unmatched Scenario, Existing one - Matched Scenario)
        newPOSTransactionDetail.Credit_Invoice_Number__c = reqTyped.dealerCreditInvoiceNumber;
        newPOSTransactionDetail.Transacting_Account__c = individualAccount.id;  

        //Dealer Location Data related to Dealer Location Id Received in Request.
        if(dealerLocations.size()  > 0) {
            newPOSTransactionDetail.Dealer_Code__c = dealerLocations[0].Dealer_Code__c;
            newPOSTransactionDetail.Dealer_Name__c = dealerLocations[0].Dealer_Name__c;
            newPOSTransactionDetail.Dealer_Location_Code__c = dealerLocations[0].Name;
            newPOSTransactionDetail.Dealer_Location_Name__c = dealerLocations[0].Dealer_Location_Name__c;
            newPOSTransactionDetail.Dealer_Location__c = dealerLocations[0].Id; //DR US 53820 (07 Nov 2024)
        }
        
        //TA Country Data related to Account Country Received in Request.
        if(countryRecords.size() > 0) {
            //Note: This mapping should match with mapping defined in API_POS_Card_Dealer_AuthorizeHandler.cls.
            // Because this class Authorizes transaction with TSYS system and uses the tenderCurrency (GP_Currency_Code__c) as the transactionCurrency in Authorization Request to TSYS.
            // So when returns are processed, Return Request to TSYS (RemoveAuthorization API) Should also use same currency code as RequestAuthorization.
            newPOSTransactionDetail.CurrencyIsoCode = countryRecords[0].GP_Currency_Code__c;
            newPOSTransactionDetail.Converted_Currency__c = countryRecords[0].CPC_POS_Currency_Code__c;
            newPOSTransactionDetail.Country__c = countryRecords[0].Id;
        }
		System.debug('newPOSTransactionDetail:'+newPOSTransactionDetail);
        return newPOSTransactionDetail;
    }
    
    /**
     * Description: Creates new records provided in the recordsList after performing CRUD security checks.
     * 
     * @param recordsList A list of SObject records to be created.
     * @param rsp The REST response object to be updated in case of errors.
     * @return A list of newly created SObject records, or null if an error occurs during creation.
     */
    private static List<SObject> createSobjects(List<SObject> recordsList, RestResponse rsp) {
        try {
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, recordsList);
            System.debug('Fields removed by stripInaccessible: '+securityDecision.getRemovedFields());
            List<SObject> newRecords = securityDecision.getRecords();
            Database.insert(newRecords, AccessLevel.USER_MODE);
            return newRecords;
        } catch (Exception e) {
            rsp.statusCode = 500; 
            rsp.responseBody = Blob.valueOf('Could not create ' + recordsList[0].getSObjectType());
            return null;
        }
    }

    /**
     * Description: Creates POS transaction details return based on the provided request data.
     * 
     * @param reqTyped The typed request object containing transaction details.
     * @param rsp The REST response object to be updated in case of errors or successful creation.
     */
    private static void createPOSTransactionDetailsReturn(Request reqTyped, RestResponse rsp) {
        Id posTransactionsRecordId;
        if(posTransactionDetails.size() > 0){
            //POS Transaction Details Exist in SF
            posTransactionsRecordId = posTransactionDetails[0].POS_Transaction_Number__c;
        }
        else {

            //Create POS Transactions
            List<POS_Transactions__c> posTransactions = new List<POS_Transactions__c>();
            posTransactions.add(buildNewPOSTransactionsRecord());
            List<POS_Transactions__c> posTransactionsCreated = createSobjects(posTransactions, rsp);

            posTransactionsRecordId = posTransactionsCreated[0].Id;
        }

        //Create POS Transaction Return
        list<POS_Transaction_Details__c> posTransactionDetailsList = new List<POS_Transaction_Details__c>();
        posTransactionDetailsList.add(buildNewPOSTransactionDetailsRecord(posTransactionsRecordId, reqTyped));
        List<POS_Transaction_Details__c> posTransactionDetailsCreated = createSobjects(posTransactionDetailsList, rsp);

        //Return Success Response
        returnSuccessResponse(posTransactionDetailsCreated, rsp);
    }

    /**
     * Description: Constructs and returns a success response containing details of the created POS transaction.
     * 
     * @param returnedPOSTransactionDetails List of returned POS transaction details.
     * @param rsp The REST response object to be updated with the success response.
     */
    private static void returnSuccessResponse(List<POS_Transaction_Details__c> returnedPOSTransactionDetails, RestResponse rsp) {
        List<POS_Transaction_Details__c> returns = [SELECT Id, Name FROM POS_Transaction_Details__c WHERE Id =: returnedPOSTransactionDetails[0].Id WITH USER_MODE];
        API_POS_GenerateJSON.Response responsePayload = new API_POS_GenerateJSON.Response ();
        responsePayload.posTransactionId = returns[0].Id;
        responsePayload.posTransactionNumber = returns[0].Name;
        responsePayload.status = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Returned').API_Enum_Value__c;

        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
        System.enqueueJob(new IntegrationLogQueueable(restReq,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,'Success Response',returnedPOSTransactionDetails[0].Id));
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

    public static Boolean handleReturnAmount(String returnAmount) {
        try {
            Decimal returnDec = Decimal.valueOf(returnAmount);
            if (returnDec.scale() > 2) {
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