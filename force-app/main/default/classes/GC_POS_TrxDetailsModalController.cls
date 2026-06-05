/**
 *  Created By      :   Niraj Baghele
 *  Created Date    :   2024-05-30
 *  @description    :   This class handles the data for Transaction Details Modal on click of row item from gc_CPC_POS_TransactionFilter datatable
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 30 MAY 2024      CAT FI Perficient (Niraj Baghele)       Initial Creation
 * 18 June 2024     Rajesh Meda         32612               Re-authorizes a transaction by voiding the existing authorization and requesting a new one.
 * 18 June 2024     Rajesh Meda         32612               Re-captures a transaction by voiding the existing authorization and requesting a new one.
 * 18 June 2024     Rajesh Meda         32612               Captures a transaction by voiding the existing authorization and requesting a new one.
 * 27 June 2024     Rajesh Meda         32613               Added logic for creating a New return type trasnaction from existing transaction when Return Button is clicked in MCF POS Existing transaction Details Modal.
 * 01 July 2024     CAT FI Perficient (Niraj Baghele)       Under 41574, commented out 'WITH USER_MODE' in 'TrxInfo' method
 * 03-OCT-2024      CAT FI Perficient (Dimpy Rangari)       Under US 50716, Added toLabel() to few fields in Query 
**/

public with sharing class GC_POS_TrxDetailsModalController {
    // Use a private static variable to store the voided status
    private static boolean isVoided = false;

    /**
     * @description: Get the picklist value for Invoice type from POS Transaction Detail.
     * @param: NA.
     * @return: Picklist value of Dealer Invoice Type from POS Transaction Detail.
     **/
    @AuraEnabled
    public static List<Map<String, String>> getInvoiceType(){
        // Use a try-catch block to handle any exceptions
        try {
            // Added field accessibilty check on Dealer_Invoice_Type__c, US 99290, Clay Phillips 03/18/2025
            if(Schema.sObjectType.POS_Transaction_Details__c.fields.Dealer_Invoice_Type__c.isAccessible()){
                //US 99290 Start
                TA_Country__c countrySettings = GC_Utility.getCountrySettings();
                Boolean isJapan = countrySettings?.Country_Code__c == 'JP';
                //US 99290 End

                List<Schema.PicklistEntry> entries = POS_Transaction_Details__c.Dealer_Invoice_Type__c.getDescribe().getPicklistValues();
                List<Map<String, String>> values = new List<Map<String, String>>();

                for (Schema.PicklistEntry entry : entries) {
                    Map<String, String> valueMap = new Map<String, String>();
                    valueMap.put('label', entry.getLabel());
                    valueMap.put('value', entry.getValue());

                    //US 99290: If the invoice type value isn't 'REB', add it. If the dealer is Japanese, add all values including 'REB'
                    if(entry.getValue() != 'REB' || isJapan){ 
                        values.add(valueMap);
                    }
                }

                return values;
            } else{
                //System.debug('no access to POS_Transaction_Details__c.Dealer_Invoice_Type__c');
                return null;
            }
        } catch (Exception e) {
            // Log the exception and return null
            return null;
        }
    }
    /**
     * @description: Get the POS Transaction Details, specific to row of datatable from gc_CPC_POS_TransactionFilter .
     * @param: POS Transaction Detail Id: On row click of datatable from gc_CPC_POS_TransactionFilter.
     * @return: Record data from POS Transaction Detail respective to datatable row item.
     **/
    @AuraEnabled
    public static List<POS_Transaction_Details__c> getTransactionDetail(Id transactionDetailId){
        try {

            //Santize Inputs
            String sanitizedTrxDetailId = String.escapeSingleQuotes(transactionDetailId);
            List<POS_Transaction_Details__c> dataTransactionDetails = new TrxInfo().getTrxDetails(sanitizedTrxDetailId);
            return dataTransactionDetails;
        } catch (Exception e) {
            return null;
        }
    }

    //Kevin's Change 33628

    @AuraEnabled
    public static List<POS_Dealer_Locations__c> getDealerDetail(String dealerLocCode){
        try {
            //Santize Inputs
            String sanitizedTrxDealerLocCode = String.escapeSingleQuotes(dealerLocCode);
            
            User loggedInUser = [SELECT Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE];
            List<POS_Dealer_Locations__c> dealerDetails = [
                    SELECT id,Name, POS_Actions__c, Dealer_Location_Code__c //32613 Tender_Amount__c (Credit Invoice Amount) is already added
                    FROM POS_Dealer_Locations__c
                    WHERE Dealer_Location_Code__c =: sanitizedTrxDealerLocCode
                    AND Contact__c =: loggedInUser.ContactId
                    WITH USER_MODE
                ];
            return dealerDetails;
        } catch (Exception e) {
            return null;
        }
    }

    private static List<String> getUserAssociatedDealerLocations() {
        List<String> dealerLocationCodes = new List<String> ();
        User loggedInUser = [SELECT Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE];
        for(POS_Dealer_Locations__c posAccess: [SELECT Id, Dealer_Code__c, Dealer_Location_Code__c  FROM POS_Dealer_Locations__c WHERE Contact__c =: loggedInUser.ContactId WITH USER_MODE]){
            
            dealerLocationCodes.add(posAccess.Dealer_Location_Code__c); //DR
        }
        return dealerLocationCodes;
    }

    /**
     * @description: Trampoline to "bounce" up into "with sharing" context.
     * @param: POS Transaction Detail Id: On row click of datatable from gc_CPC_POS_TransactionFilter.
     * @return: Record data from POS Transaction Detail respective to datatable row item.
     **/
    private without sharing class TrxInfo{
        private List<POS_Transaction_Details__c> getTrxDetails(Id trxId){
            try {
                List<POS_Transaction_Details__c> getTrxDetail = [
                    SELECT id,Name, Transaction_Date__c,toLabel(Dealer_Invoice_Type__c) dealerInvoice,Dealer_Invoice_Type__c,Dealer_Location_Name__c,
                    toLabel(Transaction_Status__c) trxStatus,Transaction_Status__c, Tender_Amount__c,Dealer_Invoice_Number__c, Dealer_Customer_Number__c,
                    Purchase_Order_Number__c,Auth_Expiration__c,toLabel(Transaction_Type__c) trxType,Transaction_Type__c, Transacting_Account_Number__c, Transacting_Account__c,   
                    Batch_Status__c,Transacting_Account_Name__c,CurrencyIsoCode,Online_Order_ID__c,Financing_Offer__c,
                    POS_Transaction_Number__r.Invoice_Type__c,CreatedBy.Name,Account__r.Name,Account__r.AccountNumber,Financing_Offer__r.Name,
                    Approval_Code__c, Dealer_Name__c, Dealer_Code__c, Account__c, Sub_Account_Name__c, Sub_Account_Number__c, Converted_Currency__c, //32612
                    Source_Database__c, Tender_Amount_Converted__c, Dealer_Invoice_Total__c, Dealer_Invoice_Total_Converted__c, POS_Transaction_Number__c, //32612
                    Merchant_Category_Code__c, Dealer_Location__c, Dealer_Location_Code__c, Origination_System__c, //32612
                    Credit_Invoice_Number__c, POS_Transaction_Number__r.POS_Transaction_Amount_Spent__c, //32613 Tender_Amount__c (Credit Invoice Amount) is already added
                    Dealer_Location__r.Name,Auth_ID__c,Account__r.Account_AR_Country__c,Effective_Date_FISV__c,Effective_Time_FISV__c//US-60281
                    FROM POS_Transaction_Details__c
                    WHERE Id =: trxId
                    WITH SYSTEM_MODE
                ];

                //Validate Dealer User Has access to dealer location that is stored on Trx.
                List<String> userAccessibleDealerLocations = getUserAssociatedDealerLocations();
                List<POS_Transaction_Details__c> trxsWithAccess = new List<POS_Transaction_Details__c> ();
                for(POS_Transaction_Details__c trx: getTrxDetail){
                    if(userAccessibleDealerLocations.contains(trx.Dealer_Location__r.Name)){
                        trxsWithAccess.add(trx);
                    }
                }
                if (trxsWithAccess.size() > 0) {
                    return trxsWithAccess;
                } else {//Got valid TrxId that does not belong to any of the dealer locations that dealer user has access. 
                    return null;
                }
            } catch (Exception e) {
                
                return null;
            }
        }

        //Using SYSTEM_MODE as external user shall not have access Dealer_Location__c records
        private List<Dealer_Location__c> getDealerLocationDetails(String dealerLocationId) {
            List<Dealer_Location__c> lstDealerLocation = [SELECT Id, Merchant_ID__c FROM Dealer_Location__c WHERE Id =: dealerLocationId WITH SYSTEM_MODE];
            return lstDealerLocation;
        }
    }

    

    /**32612 */
    /**
     * Creates a web request parameter object for TSYS authorization request.
     * 
     * @param posTransactionDetail the POS transaction detail object
     * @return a web request parameter object
     */
    private static GC_CA_Web_TSYS_GenerateJSON.webRequest createAuthRequestParams(POS_Transaction_Details__c posTransactionDetail) {
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsAuth = new GC_CA_Web_TSYS_GenerateJSON.webRequest();
        reqParamsAuth.transactionId = API_POS_Utility.generateRandomNumber();
        reqParamsAuth.cardNumber = posTransactionDetail.Transacting_Account_Number__c;
        reqParamsAuth.to = System.now().format('YYYY-MM-dd');
        Datetime dateTrans = posTransactionDetail.Transaction_Date__c; //Changed to DateTime for US 59221
        datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day());
        reqParamsAuth.fromv = dateTransaction.format('YYYY-MM-dd');
        return reqParamsAuth;
    }

    /**
     * Retrieves the authorization ID from a list of TSYS authorizations.
     * 
     * @param authorizations the list of authorizations
     * @param approvalCode the approval code to match
     * @return the authorization ID, or null if not found
     */
    private static String getMatchingAuthorizationId(List<GC_CA_Web_TSYS_GenerateJSON.authorizations> authorizations, String approvalCode) {
        for (GC_CA_Web_TSYS_GenerateJSON.authorizations objAuth : authorizations) {
            if (objAuth.authorizationCode == approvalCode) {
                return objAuth.authorizationId;
            }
        }
        return null;
    }

    /**
     * Retrieves the authorization ID for a given transaction.
     * 
     * @param posTransactionDetail the POS transaction detail object
     * @return the authorization ID, or null if not found
     */
    private static String getAuthId(POS_Transaction_Details__c posTransactionDetail) {
        try {
            return getAuthorizationId(posTransactionDetail);
        } catch (Exception e) {
            throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
    }
    
    /**
     * Retrieves the authorization ID from TSYS for a given transaction ID.
     * 
     * @param posTransactionDetail the POS transaction detail object
     * @return the authorization ID, or null if not found in TSYS
     */
    private static String getAuthorizationId(POS_Transaction_Details__c posTransactionDetail) {
        // Create a new web request to retrieve authorizations by card
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsAuth = createAuthRequestParams(posTransactionDetail);
        // Call the TSYS web service to retrieve authorizations by card
        GC_CA_Web_TSYS_GenerateJSON.WebResponse webResponseAuth = GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(reqParamsAuth);
        
        // If an error occurs, return null
        if (webResponseAuth.detail != null) {
            return null;
        }
        // Iterate through the authorizations and find the matching one. If no matching authorization is found, return null
        return getMatchingAuthorizationId(webResponseAuth.authorizations, posTransactionDetail.Approval_Code__c);
    }

    /**
     * Creates a web request parameter object for TSYS remove authorization.
     * 
     * @param posTransactionDetail the POS transaction detail object
     * @param authId the authorization ID
     * @return a web request parameter object
     */
    private static GC_CA_POS_APIGenericJSON.APIRequest createRemoveAuthRequestParams(POS_Transaction_Details__c posTransactionDetail, String authId) {
        
        List<Dealer_Location__c> lstDealerLocation = new TrxInfo().getDealerLocationDetails(posTransactionDetail.Dealer_Location__c);
        GC_CA_POS_APIGenericJSON.APIRequest jsonRequest = new GC_CA_POS_APIGenericJSON.APIRequest();
        jsonRequest.accountNumber = posTransactionDetail.Transacting_Account_Number__c;
        jsonRequest.transactionDate = String.valueOf(posTransactionDetail.Transaction_Date__c);
        jsonRequest.effectiveDate = posTransactionDetail.Effective_Date_FISV__c;
        jsonRequest.timeval = posTransactionDetail.Effective_Time_FISV__c;
        jsonRequest.approvalCode = posTransactionDetail.Approval_Code__c;
        jsonRequest.amount = String.valueOf(posTransactionDetail.Tender_Amount__c);
        jsonRequest.authorizationCurrency = posTransactionDetail.CurrencyIsoCode;
        jsonRequest.storeNbr = lstDealerLocation[0].Merchant_ID__c;
        jsonRequest.authId = posTransactionDetail.Auth_ID__c;
        
        return jsonRequest;
    }

    /**
     * Removes an authorization for a given transaction and authorization ID.
     * 
     * @param posTransactionDetail the POS transaction detail object
     * @param authId the authorization ID
     * @return true if the authorization is removed successfully, false otherwise
     */
    private static Boolean removeAuth(POS_Transaction_Details__c posTransactionDetail, String authId) {
        try {
            return removeAuthorization(posTransactionDetail, authId);
        } catch (Exception e) {
            throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
    }

    /**
     * Removes an authorization for a given transaction and authorization ID.
     * 
     * This method retrieves the latest transaction details for the given transaction ID,
     * constructs a request to remove the authorization, and calls the TSYS 
     * removeAuthorizationsByCard method. If the response indicates an error, it returns false.
     * Otherwise, it returns true.
     * 
     * @param posTransactionDetail the POS transaction detail object
     * @param authId the authorization ID
     * @return true if the authorization is removed successfully, false otherwise
     */
    private static Boolean removeAuthorization(POS_Transaction_Details__c posTransactionDetail, String authId) {
        
        GC_CA_POS_APIGenericJSON.APIRequest jsonRequest = createRemoveAuthRequestParams(posTransactionDetail, authId);
        GC_CA_POS_APIGenericJSON.APIResponse response = GC_CA_POS_VoidHandler.getVoidRequest(jsonRequest);
        return response.isSuccess;
    }

    /**
     * Requests authorization for a POS transaction.
     * 
     * @param posTransactionDetail The POS transaction details.
     * @param updatedTransactionDetails The updated transaction details map.
     * @return the New Transaction Id if authorization is successful, null otherwise
     */
    private static String requestAuth(POS_Transaction_Details__c posTransactionDetail, Map<String, Object> updatedTransactionDetails, String posAction) {
        // Try to request authorization
        try {
            return requestAuthorization(posTransactionDetail, updatedTransactionDetails, posAction);
        } 
        // Catch any exceptions and rethrow as an AuraHandledException
        catch (Exception e) {
            
            System.debug('getMessagee -------> '+e.getMessage());
            System.debug('getLineNumber -------> '+e.getLineNumber());
            throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
    }

    /**
     * TSYS Request authorization for a transaction using the provided transaction ID.
     * 
     * This method retrieves the latest transaction details, and account information
     * for the given transaction ID. It then generates a JSON request for authorization and sends it
     * to the TSYS system. If the response is successful, it creates a new transaction with the
     * approval code.
     * 
     * @param posTransactionDetail The POS transaction detail object.
     * @param updatedTransactionDetails The updated transaction details map.
     * @return the New Transaction Id if authorization is successful, null otherwise
     */
    private static String requestAuthorization(POS_Transaction_Details__c posTransactionDetail, Map<String, Object> updatedTransactionDetails, String posAction) {
        
    
        // Get accounts for the transaction
        List<Account> accountList = getAccountsByTransactingAccountNameAndNumber(posTransactionDetail.Transacting_Account_Name__c, posTransactionDetail.Transacting_Account_Number__c);
        if (accountList.isEmpty() && posTransactionDetail.Account__c != null) { // skip condition if Same Day Sale , if Account__c is null meaning same day sale : SV
            return null;
        }
        // For Same Day Sale , we will be passing Individual account to TSYS as there is no corp yet , else passing corp account
        string accNumber = !accountList.isEmpty() ? accountList[0].AccountNumber : posTransactionDetail.Transacting_Account_Number__c ;
        // Create JSON request for authorization
        GC_CA_POS_APIGenericJSON.APIRequest reqAuthParams = createAuthorizationRequestParams(posTransactionDetail, accNumber, updatedTransactionDetails);
    
        // Send request for authorization
        GC_CA_POS_APIGenericJSON.APIResponse reqAuthwebResponse = GC_CA_POS_AuthHandler.getAuthRequest(reqAuthParams);
    
        // Check response status
        /**45858 Commented out return null as New Trx Should be created for both TSYS Request Auth Approved Or Declined as part of AC 32612 */
        if (reqAuthwebResponse.errorMessage != null || (String.isBlank (reqAuthwebResponse.approvalCode) && String.isBlank (reqAuthwebResponse.authId)) ) {//45075 Create trx details for both approved and declined.
            
            updatedTransactionDetails.put('TrxStatus', API_POS_Constants.SYSTEM_ERROR); //API_POS_Constants.SYSTEM_ERROR, API_POS_Constants.DECLINED
            updatedTransactionDetails.put('TrxBatchStatus', '');
        } 
        if(reqAuthwebResponse.TransactionDate != null){
            updatedTransactionDetails.put('TransactionDate',reqAuthwebResponse.TransactionDate );
        }
        if(reqAuthwebResponse.TransactionTime != null){
            updatedTransactionDetails.put('TransactionTime',reqAuthwebResponse.TransactionTime );
        }
        
        // Create new transaction with approval code
     //   return createNewTransaction(posTransactionDetail, reqAuthwebResponse.approvalCode,reqAuthwebResponse.authId, updatedTransactionDetails);
        
        String createNewTrx = createNewTransaction(posTransactionDetail, reqAuthwebResponse.approvalCode,reqAuthwebResponse.authId, updatedTransactionDetails);
        GC_POS_GenerateIntegrationLogs.logsToBeInserted.add(GC_POS_GenerateIntegrationLogs.generateIntegrationLogsForLaterInsertion(API_POS_Utility.Source,reqAuthwebResponse.customErrorMessage, reqAuthwebResponse.errorMessage, createNewTrx,reqAuthwebResponse.isSuccess,posAction));
    	return createNewTrx;
    }

    /**
     * Retrieves a list of commercial accounts that match the provided transacting account name and number.
     * 
     * This method uses a SOQL query to fetch accounts with the specified record type, classification, name, and account number.
     * 
     * @param transactingAccountName the name of the transacting account
     * @param transactingAccountNumber the number of the transacting account
     * @return a list of matching commercial accounts
     */
    private static List<Account> getAccountsByTransactingAccountNameAndNumber(String transactingAccountName, String transactingAccountNumber) {
            // Use a SOQL query to retrieve the commercial accounts
            return [
                SELECT 
                    Id, Name, RecordType.Name, AccountNumber, Account_Classification_TSYS__c
                FROM 
                    Account 
                WHERE 
                    RecordType.Name = :API_POS_Constants.COMMERCIALACCOUNTTYPE 
                    AND Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL 
                    AND Name = :transactingAccountName 
                    AND AccountNumber = :transactingAccountNumber
            WITH 
                USER_MODE
            ];
    }

    /**
     * Creates a web request parameter object for authorization with required details.
     * 
     * @param posTransactionDetail The POS transaction detail object.
     * @param account The account object.
     * @param updatedTransactionDetails The updated transaction details map.
     * @return A web request parameter object with authorization details.
     */
    private static GC_CA_POS_APIGenericJSON.APIRequest createAuthorizationRequestParams(
        POS_Transaction_Details__c posTransactionDetail, 
        string accountNumber,
        Map<String, Object> updatedTransactionDetails
    ) {
        List<Dealer_Location__c> lstDealerLocation = new TrxInfo().getDealerLocationDetails(posTransactionDetail.Dealer_Location__c);
        GC_CA_POS_APIGenericJSON.APIRequest requestWrapper = new  GC_CA_POS_APIGenericJSON.APIRequest();
        	requestWrapper.accountNumber =accountNumber;
            requestWrapper.accountCountry = getUserPortalCountry();
            requestWrapper.merchantCategoryCode = posTransactionDetail.Merchant_Category_Code__c;
            requestWrapper.effectiveDate = System.now().date().format();
            requestWrapper.timeval = System.now().time().toString();
        	requestWrapper.storeNbr = lstDealerLocation[0].Merchant_ID__c; 
            requestWrapper.serviceFlag = 'D'; 
            requestWrapper.authorizationCurrency = posTransactionDetail.CurrencyIsoCode;
            String amount;

        if (updatedTransactionDetails.containsKey('TenderAmount')) {
            // Use tender amount from updated transaction details if available
            amount = String.valueOf(updatedTransactionDetails.get('TenderAmount'));
        } else {
            // Fall back to tender amount from POS transaction detail if not available
            amount = posTransactionDetail.Tender_Amount__c != null ? String.valueOf(posTransactionDetail.Tender_Amount__c) : '';
        }
        requestWrapper.amount =amount;
            requestWrapper.transactionTrackingId = API_POS_Utility.generateRandomNumber();
       

        return requestWrapper;
    }
     
    /**
     * Fetch portal country of logged in user
	**/
    private static String getUserPortalCountry(){
        Id userId = UserInfo.getUserId();
        List<User> users = [SELECT Id, Portal_Country__c FROM User WHERE Id = :userId WITH USER_MODE]; 

        if(users == null || users.isEmpty()){
            return null;
        } else{
            return users[0].Portal_Country__c;
        }
    }

    /**
     * Retrieves the ID of a country from the source database based on the country code.
     * 
     * @param sourceDatabase the source database string, e.g. 'TSYS_US'
     * @return the ID of the country record, or null if not found
     */
    private static list<TA_Country__c> getCountryIdFromSourceDatabase(String sourceDatabase) {
            // Query the TA_Country__c object to find the matching country record
            List<TA_Country__c> countryRecord = [
                SELECT 
                    Id, Name, Country_Code__c, Bank_Id_Number__c,POS_Auth_Expiration_Days__c
                FROM 
                    TA_Country__c 
                WHERE 
                    Country_Code__c = :sourceDatabase.split('_')[1] 
            WITH 
                USER_MODE
            ];

            // Return the ID of the first matching country record, or null if none found
            return countryRecord.isEmpty()? null : countryRecord;
    }

    /**
     * Creates a new POS Transaction Details record with the provided details.
     * 
     * @param posTransactionDetail record
     * @param approvalCode Approval code for the transaction
     * @param updatedTransactionDetails The updated transaction details map.
     * @return New Transaction Id if the record is inserted successfully, null otherwise
     */
    private static String createNewTransaction(POS_Transaction_Details__c posTransactionDetail, 
                                            String approvalCode, string authId,
                                            Map<String, Object> updatedTransactionDetails) {
            // Create a new list to store the POS Transaction Details record
            List<POS_Transaction_Details__c> lstPosTransDetail = new List<POS_Transaction_Details__c>();
        
            // Create a new POS Transaction Details record
            POS_Transaction_Details__c posTransDetail = new POS_Transaction_Details__c();
        	//check for declined status if both authId and approvalCode are blank . for FISV we will have authId and TSYS approvalCode
        	boolean isDeclinedStatus = false;
            if(approvalCode != null || authId != null ){
              isDeclinedStatus = true;                                      
            }
            // Set the account details
            posTransDetail.Account__c = posTransactionDetail.Account__c;
            posTransDetail.Transacting_Account_Name__c = posTransactionDetail.Transacting_Account_Name__c;
            posTransDetail.Transacting_Account_Number__c = posTransactionDetail.Transacting_Account_Number__c;
            posTransDetail.Transacting_Account__c = posTransactionDetail.Transacting_Account__c;   
            posTransDetail.Sub_Account_Name__c = posTransactionDetail.Sub_Account_Name__c;
            posTransDetail.Sub_Account_Number__c = posTransactionDetail.Sub_Account_Number__c;
            posTransDetail.Financing_Offer__c = posTransactionDetail.Financing_Offer__c;
            posTransDetail.Source_Database__c = posTransactionDetail.Source_Database__c;
        	Integer ExpirationDays = 30; // US 64739 // Adding default value for fall back option
            // Extract the country code from the source database
            if(String.isNotBlank(posTransDetail.Source_Database__c) && posTransDetail.Source_Database__c.contains('_')) {
                list<TA_Country__c> countryRec = getCountryIdFromSourceDatabase(posTransactionDetail.Source_Database__c);
                if(!countryRec.isEmpty()){
                    posTransDetail.Country__c = countryRec[0].Id;
                     ExpirationDays = countryRec[0].POS_Auth_Expiration_Days__c != null ? Integer.valueOf(countryRec[0].POS_Auth_Expiration_Days__c) :ExpirationDays ;
                }
                
            }
        
            // Set the dealer location details
            posTransDetail.Dealer_Location__c = posTransactionDetail.Dealer_Location__c;
            posTransDetail.Dealer_Code__c = posTransactionDetail.Dealer_Code__c;
            posTransDetail.Dealer_Name__c = posTransactionDetail.Dealer_Name__c;
            posTransDetail.Dealer_Location_Code__c = posTransactionDetail.Dealer_Location_Code__c;
            posTransDetail.Dealer_Location_Name__c = posTransactionDetail.Dealer_Location_Name__c;
        
            // Set the transaction details
            /**32613 added mapping for Trx Type, Trx Status */
            posTransDetail.Transaction_Type__c = updatedTransactionDetails.containsKey('TrxType') ? String.valueOf(updatedTransactionDetails.get('TrxType')) : posTransactionDetail.Transaction_Type__c;
            posTransDetail.Transaction_Status__c = updatedTransactionDetails.containsKey('TrxStatus') ? String.valueOf(updatedTransactionDetails.get('TrxStatus')) : isDeclinedStatus? posTransactionDetail.Transaction_Status__c : 
                                                API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Declined').SF_Value__c;
            posTransDetail.Transaction_Date__c = System.now(); //Changed to system.now() for US 59221
            posTransDetail.Tender_Amount__c = updatedTransactionDetails.containsKey('TenderAmount') ? Decimal.valueOf(String.valueOf(updatedTransactionDetails.get('TenderAmount')).replaceAll(',', '')) : posTransactionDetail.Tender_Amount__c;
            /**32613 added mapping for Credit Invoice Number */
            posTransDetail.Credit_Invoice_Number__c = updatedTransactionDetails.containsKey('CreditInvoiceNumber') ? String.valueOf(updatedTransactionDetails.get('CreditInvoiceNumber')) : posTransactionDetail.Credit_Invoice_Number__c;
            posTransDetail.Tender_Amount_Converted__c = posTransactionDetail.Tender_Amount_Converted__c;
            posTransDetail.Approval_Code__c = approvalCode;
            posTransDetail.Auth_ID__c = authId;
            posTransDetail.Auth_Expiration__c = System.today().addDays(ExpirationDays);
            /**32613 added mapping for Trx Batch Status */
            posTransDetail.Batch_Status__c = updatedTransactionDetails.containsKey('TrxBatchStatus') ? String.valueOf(updatedTransactionDetails.get('TrxBatchStatus')) : isDeclinedStatus ? posTransactionDetail.Batch_Status__c : '';
            posTransDetail.Origination_System__c = String.isNotEmpty(posTransDetail.Origination_System__c) ? posTransDetail.Origination_System__c : 'POS';
            /**Us - 80042 Starts */
            String dealerCustomerNumber1 = updatedTransactionDetails.containsKey('DCN') ? String.valueOf(updatedTransactionDetails.get('DCN')) : posTransactionDetail.Dealer_Customer_Number__c;
            if (String.isNotBlank(dealerCustomerNumber1)) {
                posTransDetail.Dealer_Customer_Number__c = dealerCustomerNumber1.replaceAll('\\s+', '');
            } else {
                posTransDetail.Dealer_Customer_Number__c = dealerCustomerNumber1;
            }
            String dealerInvoiceNumber1 = updatedTransactionDetails.containsKey('InvoiceNumber') ? String.valueOf(updatedTransactionDetails.get('InvoiceNumber')) : posTransactionDetail.Dealer_Invoice_Number__c;
            if (String.isNotBlank(dealerInvoiceNumber1)) {
                posTransDetail.Dealer_Invoice_Number__c = dealerInvoiceNumber1.replaceAll('\\s+', '');
            } else {
                posTransDetail.Dealer_Invoice_Number__c = dealerInvoiceNumber1;
            }
             /**Us - 80042 Ends */
            posTransDetail.Dealer_Invoice_Type__c = updatedTransactionDetails.containsKey('InvoiceType') ? String.valueOf(updatedTransactionDetails.get('InvoiceType')) : posTransactionDetail.Dealer_Invoice_Type__c;
            posTransDetail.Dealer_Invoice_Total__c = posTransactionDetail.Dealer_Invoice_Total__c;
            posTransDetail.Dealer_Invoice_Total_Converted__c = posTransactionDetail.Dealer_Invoice_Total_Converted__c;
            /**US - 80042 starts */
            String purchaseOrderNumber1 = updatedTransactionDetails.containsKey('PONumber') ? String.valueOf(updatedTransactionDetails.get('PONumber')) : posTransactionDetail.Purchase_Order_Number__c;
            if (String.isNotBlank(purchaseOrderNumber1)) {
                posTransDetail.Purchase_Order_Number__c = purchaseOrderNumber1.replaceAll('\\s+', '');
            } else {
                posTransDetail.Purchase_Order_Number__c = purchaseOrderNumber1;
            }
            /**US - 80042 Ends */
            posTransDetail.CurrencyIsoCode = posTransactionDetail.CurrencyIsoCode;
            posTransDetail.Converted_Currency__c = posTransactionDetail.Converted_Currency__c;
            posTransDetail.POS_Transaction_Number__c = posTransactionDetail.POS_Transaction_Number__c;
            posTransDetail.Effective_Date_FISV__c = updatedTransactionDetails.containsKey('TransactionDate') ? String.valueOf(updatedTransactionDetails.get('TransactionDate')) : '';
            posTransDetail.Effective_Time_FISV__c = updatedTransactionDetails.containsKey('TransactionTime') ? String.valueOf(updatedTransactionDetails.get('TransactionTime')) : '';
        
            // Add the POS Transaction Details record to the list
            lstPosTransDetail.add(posTransDetail);
        
            // Insert the POS Transaction Details record with security access check
            SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                AccessType.CREATABLE,
                lstPosTransDetail
            );
            //Insert POS_Transaction_Details__c in System Context. Becuase we are populating Dealer_Location__c on POS_Transaction_Details__c object and MCF Dealer External Users does not have access to Dealer_Location__c.
            //So to fix error INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, insufficient access rights on cross-reference id: a3v7X000000AbAw: []
            //We need to run this DML in System context or 
            //We should give Read/Create Access on Dealer_Location__c for MCF Dealer External Users.
            //GC_POS_SystemContext.executeDML(newCreatePosTrxDetail.getRecords(), false,true,false);
           GC_POS_CreatePOSTransactionsWithRetry.insertTrxDetails(newCreatePosTrxDetail.getRecords());
        
            // Get the inserted POS Transaction Details record
            List<POS_Transaction_Details__c> lstPosTransDetailInserted = new List<POS_Transaction_Details__c>();
            lstPosTransDetailInserted = newCreatePosTrxDetail.getRecords();
            // Return New Transaction Id if the record is inserted successfully, null otherwise
            return lstPosTransDetailInserted.isEmpty()? null : lstPosTransDetailInserted[0].Id;
    }

    /**
     * Voids an existing authorization for a POS transaction.
     * 
     * @param posTransactionDetail The POS transaction details object.
     * @return A success message if the authorization is voided successfully, 
     *         otherwise an error message.
     */
    public static string voidAuthorization(POS_Transaction_Details__c posTransactionDetail) {
            // Get the authorization ID for the transaction
            String authId = getAuthId(posTransactionDetail);
            if (String.isBlank(authId)) {
                // If no auth ID is found, return an error message
                return System.Label.GC_POS_Unable_To_Get_Auth_Id;//Unable to Get Auth Id for transaction. Please try again later.
            }

            // Void the existing authorization
            isVoided = removeAuth(posTransactionDetail, authId);
            if (!isVoided) {
                // If voiding fails, return an error message
                return System.label.gc_CPC_POS_UnableToVoid;
            } 
            return 'Success';
    }
    
    public static string voidAuthorizationNew(POS_Transaction_Details__c posTransactionDetail) {
            // Get the authorization ID for the transaction
            
             GC_CA_POS_VoidHandler.createIntegrationLog = true; //setting createIntegrationLog to true to create integration log for voiding authorization
             GC_CA_POS_VoidHandler.posTRXId = posTransactionDetail.Id; //setting posTRXId to the transaction ID to create integration log for voiding authorization
             GC_CA_POS_APIGenericJSON.APIRequest jsonRequest = createRemoveAuthRequestParams(posTransactionDetail,'');
        	 GC_CA_POS_APIGenericJSON.APIResponse response = GC_CA_POS_VoidHandler.getVoidRequest(jsonRequest);
             isvoided=response.isSuccess;
        	 
            if (!response.isSuccess) {
                //deliberately using SYSTEM_MODE here as the Dealer will not have access to the Integration Logs.
                String integrationLog = [SELECT Id, Name FROM Integration_Logs__c WHERE POS_Transaction_Detail__c =: posTransactionDetail.Id WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1].Name;
                // If voiding fails, return an error message
                return Test.isRunningTest() ? 'Unable to Void transaction. Please try again later.' : System.label.gc_CPC_POS_UnableToVoid + ' ' + integrationLog;
            } 
            return 'Success';
    }
    

    /**
     * Re-authorizes a transaction by voiding the existing authorization and requesting a new one.
     * 
     * @param trxId The transaction ID to re-authorize.
     * @param updatedTrxDetails The updated transaction details map in JSON String.
     * @return The status of the re-authorization request.
     */
    @AuraEnabled
    public static String reAuthorize(String trxId, String updatedTrxDetails) {
        List<POS_Transaction_Details__c> posTransactionDetails;
        try {
            //Santize Inputs
            String sanitizedTrxId = String.escapeSingleQuotes(trxId);
            //Santize Inputs
            String sanitizedUpdatedTrxDetails = String.escapeSingleQuotes(updatedTrxDetails);
            // Get the latest transaction details for the given transaction ID
            posTransactionDetails = getTransactionDetail(sanitizedTrxId);
        
            // Check for null or empty transaction details
            if (posTransactionDetails.isEmpty()) {
                return null;
            }

            // Void the existing authorization
            String voidAuthStatus = voidAuthorizationNew(posTransactionDetails[0]);

            // Check if voiding authorization failed
            if(voidAuthStatus != 'Success') {
                GC_POS_GenerateIntegrationLogs.insertLogsAsync();
                return voidAuthStatus;
            }

            // Deserialize the updated transaction details from JSON
            Map<String, Object> updatedTransactionDetails = (Map<String, Object>) JSON.deserializeUntyped(sanitizedUpdatedTrxDetails);
            
            // Request a new authorization for the newly created transaction
            String reqAuthStatus = requestAuth(posTransactionDetails[0], updatedTransactionDetails,'Re-Authorize');

            // Void the old transaction
            if(isVoided) {
                // Update the old transaction details to reflect the voided status
                API_POS_Card_TransactionsPatchHandler.updateVoidTrx(posTransactionDetails[0]);
            }            

            GC_POS_GenerateIntegrationLogs.insertLogsAsync();
			List < posTrxDetailListWrapper > posTrxList = new List < posTrxDetailListWrapper > ();
            // Check if re-authorization is successful and new POS_Transaction_Details__c  with keyPrefix is a5p is created or not.
            if (reqAuthStatus.startsWith('a5p')) {
                // Return the status of the re-authorization request
               // return reqAuthStatus;
                    //deliberately using SYSTEM_MODE here as the Dealer will not have access to the Integration Logs.
                String integrationLog = [SELECT Id, Name FROM Integration_Logs__c WHERE POS_Transaction_Detail__c =: reqAuthStatus WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1].Name;
                List<POS_Transaction_Details__c> dataTrxDetails = new TrxInfo().getTrxDetails(reqAuthStatus);
                if(dataTrxDetails != Null){
                   posTrxDetailListWrapper pw = new posTrxDetailListWrapper(dataTrxDetails[0].Id,dataTrxDetails[0].Transaction_Status__c,dataTrxDetails[0].Name,integrationLog);
                   posTrxList.add(pw);
                }
                return JSON.serialize(posTrxList);
            } else {
                // If re-authorization fails, return an error message
                return System.Label.GC_POS_Unable_To_Request_Auth;//Unable to Request Authorization for transaction. Please try again later.
            }
        } catch (Exception e) {
            //80771 Void the old transaction if API response is success but received an exception from other logic in the method. Then make sure existing trx is updated and voided.
            if(isVoided && posTransactionDetails != null && !posTransactionDetails.isEmpty() && posTransactionDetails.size() > 0) {
                // Update the old transaction details to reflect the voided status
                API_POS_Card_TransactionsPatchHandler.updateVoidTrx(posTransactionDetails[0]);
            }
            throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
    }

    /**
     * Captures a transaction and updates its details.
     * 
     * @param trxId The ID of the transaction to capture.
     * @param updatedTrxDetails The updated transaction details in JSON format.
     * @return The status of the re-authorization request or an error message.
     */
    @AuraEnabled
    public static String capture(String trxId, String updatedTrxDetails, String posAction) {
        List<POS_Transaction_Details__c> posTransactionDetails;
        try {
            //Santize Inputs
            String sanitizedTrxId = String.escapeSingleQuotes(trxId);
            //Santize Inputs
            String sanitizedUpdatedTrxDetails = String.escapeSingleQuotes(updatedTrxDetails);
            // Get the latest transaction details for the given transaction ID
            posTransactionDetails = getTransactionDetail(sanitizedTrxId);
        
            // Check if transaction details are found
            if (posTransactionDetails.isEmpty()) {
                return null;
            }

            // Void the existing authorization
            String voidAuthStatus = voidAuthorizationNew(posTransactionDetails[0]);

            // Check if voiding authorization failed
            if(voidAuthStatus != 'Success') {
                return voidAuthStatus;
            }

            // Deserialize the updated transaction details from JSON
            Map<String, Object> updatedTransactionDetails = (Map<String, Object>) JSON.deserializeUntyped(sanitizedUpdatedTrxDetails);
            
            // Request a new authorization for the newly created transaction
            String reqAuthStatus = requestAuth(posTransactionDetails[0], updatedTransactionDetails, posAction == Label.GC_POS_Capture ? 'Capture' : 'Re-Capture');

            // Void the old transaction
            if(isVoided) {
                // Update the old transaction details to reflect the voided status
                API_POS_Card_TransactionsPatchHandler.updateVoidTrx(posTransactionDetails[0]);
            }
            GC_POS_GenerateIntegrationLogs.insertLogsAsync();
            // Check if re-authorization is successful and new POS_Transaction_Details__c  with keyPrefix is a5p is created or not.
            if (reqAuthStatus.startsWith('a5p')) {
                // Return the status of the re-authorization request
                return reqAuthStatus;
            } else {
                // If re-authorization fails, return an error message
                return System.Label.GC_POS_Unable_To_Request_Auth;//Unable to Request Authorization for transaction. Please try again later.
            }
        } catch (Exception e) {
            //80771 Void the old transaction if API response is success but received an exception from other logic in the method. Then make sure existing trx is updated and voided.
            if(isVoided && posTransactionDetails != null && !posTransactionDetails.isEmpty() && posTransactionDetails.size() > 0) {
                // Update the old transaction details to reflect the voided status
                API_POS_Card_TransactionsPatchHandler.updateVoidTrx(posTransactionDetails[0]);
            }
            System.debug('getMessagee -------> '+e.getMessage());
            System.debug('getLineNumber -------> '+e.getLineNumber());
            throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
    }

    /*]\
     * Re-captures a return transaction with updated details.
     * 
     * @param trxId The ID of the original transaction.
     * @param updatedTrxDetails The updated transaction details in JSON format.
     * @return The ID of the new return transaction, or an error message if the re-capture fails.
     */
    @AuraEnabled
    public static String reCaptureReturn(String trxId, String updatedTrxDetails) {
        List<POS_Transaction_Details__c> posTransactionDetails;
        try {
            //Santize Inputs
            String sanitizedTrxId = String.escapeSingleQuotes(trxId);
            //Santize Inputs
            String sanitizedUpdatedTrxDetails = String.escapeSingleQuotes(updatedTrxDetails);
            // Get the latest transaction details for the given transaction ID
            posTransactionDetails = getTransactionDetail(sanitizedTrxId);
       
            // Check if transaction details are found
            if (posTransactionDetails.isEmpty()) {
                return null;
            }
            // Deserialize the updated transaction details from JSON
            Map<String, Object> updatedTransactionDetails = (Map<String, Object>) JSON.deserializeUntyped(sanitizedUpdatedTrxDetails);

            if(String.isEmpty(posTransactionDetails[0].Approval_Code__c) && String.isEmpty(posTransactionDetails[0].Auth_ID__c)) {
                return reCaptureUnmatchedTrx(posTransactionDetails[0], updatedTransactionDetails);
            }
            // Void the existing authorization
            // Update the transaction details to reflect the voided status
            API_POS_Card_TransactionsPatchHandler.updateVoidTrx(posTransactionDetails[0]);

            
            // Create new return type transaction with updated transaction details from UI. No TSYS Calls are needed for Return Type POS Transaction Details.
            String returnTrxCreationStatus = createNewTransaction(posTransactionDetails[0], posTransactionDetails[0].Approval_Code__c,posTransactionDetails[0].Auth_ID__c, updatedTransactionDetails);

            // Check if the new transaction was created successfully
            if (String.isNotBlank(returnTrxCreationStatus)) {
                // Return the ID of the new return transaction
                return returnTrxCreationStatus;
            } else {
                // If Re-Capture fails, return an error message
                return System.Label.GC_POS_Unable_To_Re_Capture_Auth;//Unable to Re-Capture this returned transaction. Please try again later.
            }
        } catch (Exception e) {
            //80771 Void the old transaction if API response is success but received an exception from other logic in the method. Then make sure existing trx is updated and voided.
            if(posTransactionDetails != null && !posTransactionDetails.isEmpty() && posTransactionDetails.size() > 0){
                API_POS_Card_TransactionsPatchHandler.updateVoidTrx(posTransactionDetails[0]);
            }
            throw new AuraHandledException('Error requesting authorization: ' + Label.GP_Unable_to_process);
        }
    }
    /** 32613
     * Added logic for creating a New return type trasnaction from existing transaction when Return Button is clicked in MCF POS Existing transaction Details Modal.
     * Return transaction with updated details. No TSYS Calls are required.
     * 
     * @param trxId The ID of the original transaction.
     * @param updatedTrxDetails The updated transaction details in JSON format.
     * @return The ID of the new return transaction, or null if the return fails.
     */
    @AuraEnabled
    public static list<posTrxDetailListWrapper> processTrxReturn(String trxId, String updatedTrxDetails) {
        try {
            //Santize Inputs
            String sanitizedTrxId = String.escapeSingleQuotes(trxId);
            //Santize Inputs
            String sanitizedUpdatedTrxDetails = String.escapeSingleQuotes(updatedTrxDetails);
            // Get the latest transaction details for the given transaction ID
            List<POS_Transaction_Details__c> posTransactionDetails = getTransactionDetail(sanitizedTrxId);
        
            // Check if transaction details are found
            if (posTransactionDetails.isEmpty()) {
                return null;
            }

            // Deserialize the updated transaction details from JSON
            Map<String, Object> updatedTransactionDetails = (Map<String, Object>) JSON.deserializeUntyped(sanitizedUpdatedTrxDetails);

            updatedTransactionDetails.put('TrxType', API_POS_Constants.RETURNC);
            updatedTransactionDetails.put('TrxStatus', API_POS_Constants.APPROVED);
            updatedTransactionDetails.put('TrxBatchStatus', API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c);

            /**32613 Updating Credit Invoice Amount from MCF POS Return UI as Inverse Amount (-) for Approved Transaction Status and Return Type Transaction Details */
            if(updatedTransactionDetails.containsKey('TenderAmount')) {
                Decimal creditInvoiceReturnAmount = -1 * Decimal.valueOf(String.valueOf(updatedTransactionDetails.get('TenderAmount')).replaceAll(',', ''));

                updatedTransactionDetails.put('TenderAmount', creditInvoiceReturnAmount);
            }
            

            
            // Create new return type transaction with updated transaction details from UI. 
            // No TSYS Calls are needed for Return Type POS Transaction Details.
            String returnTrxCreationStatus = createNewTransaction(posTransactionDetails[0], posTransactionDetails[0].Approval_Code__c, posTransactionDetails[0].Auth_ID__c,updatedTransactionDetails);
            /** US - 85154 starts */
            //Santize Inputs
            String sanitizedTrxDetailId = String.escapeSingleQuotes(returnTrxCreationStatus);
            List<POS_Transaction_Details__c> dataTransactionDetails = new TrxInfo().getTrxDetails(sanitizedTrxDetailId);
            String sysErrorRecord ='';
            String posTrxId='';
            String posTrxNumber='';
            List < posTrxDetailListWrapper > posTrxList = new List < posTrxDetailListWrapper > ();
            if(dataTransactionDetails != Null){
                posTrxId=dataTransactionDetails[0].Id;
                sysErrorRecord = dataTransactionDetails[0].Transaction_Status__c;
                posTrxNumber=dataTransactionDetails[0].Name;
               posTrxDetailListWrapper pw = new posTrxDetailListWrapper(posTrxId,sysErrorRecord,posTrxNumber,'');
               posTrxList.add(pw); 
            }
            return posTrxList;
          /**Us - 85154 Ends */
        } catch (Exception e) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }
    }

    public static String reCaptureUnmatchedTrx(POS_Transaction_Details__c objTrxDetails, Map<String, Object> updatedTransactionDetails) {
        List<POS_Transaction_Details__c> objTrxDetailsToUpdate = new List<POS_Transaction_Details__c>();
        objTrxDetails.Tender_Amount__c = updatedTransactionDetails.containsKey('TenderAmount') ? Decimal.valueOf(String.valueOf(updatedTransactionDetails.get('TenderAmount')).replaceAll(',', '')) : objTrxDetails.Tender_Amount__c;
        objTrxDetails.Credit_Invoice_Number__c = updatedTransactionDetails.containsKey('CreditInvoiceNumber') ? String.valueOf(updatedTransactionDetails.get('CreditInvoiceNumber')) : objTrxDetails.Credit_Invoice_Number__c;
        objTrxDetailsToUpdate.add(objTrxDetails);
        SObjectAccessDecision updatedTrxDetails = Security.stripInaccessible(
                    AccessType.CREATABLE,
                    objTrxDetailsToUpdate
                );
    
        GC_POS_SystemContext.executeDML(updatedTrxDetails.getRecords(), false,false,true);
        List<POS_Transaction_Details__c> lstPosTransDetailUpdated = new List<POS_Transaction_Details__c>();
        lstPosTransDetailUpdated = updatedTrxDetails.getRecords();
            
        // Return New Transaction Id if the record is updated successfully, null otherwise
        return lstPosTransDetailUpdated.isEmpty() ? null : lstPosTransDetailUpdated[0].Id;
    }
    
    @AuraEnabled
    public static TA_Country__c getcountryData(){
        User loggedInUser = GC_Utility.currentUser;
        List<TA_Country__c> countries = [SELECT Id, Country_Code__c, CPC_POS_NewTransactionView1__c FROM TA_Country__c WHERE Country_Code__c = :loggedInUser.Portal_Country__c WITH USER_MODE LIMIT 1 ];
        try{
            if(!countries.isEmpty()){
                return countries[0];
             }
             return null;
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**US - 83902 starts */
     @AuraEnabled
      public static String captureUpdate(String trxId, String updatedTrxDetails,String actionName) {
        List<POS_Transaction_Details__c> posTransactionDetails;
        String result;
        String actionPerformed=actionName;
        try {
            //Santize Inputs
            String sanitizedTrxId = String.escapeSingleQuotes(trxId);
            //Santize Inputs
            String sanitizedUpdatedTrxDetails = String.escapeSingleQuotes(updatedTrxDetails);
            // Get the latest transaction details for the given transaction ID
            posTransactionDetails = getTransactionDetail(sanitizedTrxId);
            // Check if transaction details are found
            if (posTransactionDetails.isEmpty()) {
                return null;
            }
             // Deserialize the updated transaction details from JSON
            Map<String, Object> updatedTransactionDetails = (Map<String, Object>) JSON.deserializeUntyped(sanitizedUpdatedTrxDetails);

             Object transactionAmount = updatedTransactionDetails.get('TenderAmount');
             Decimal tenderAmount = Decimal.valueOf(String.valueOf(transactionAmount));
             String dcn = (String)updatedTransactionDetails.get('DCN');
             String invoiceNumber = (String)updatedTransactionDetails.get('InvoiceNumber');
             String poNumber = (String)updatedTransactionDetails.get('PONumber');
             List < posTrxDetailListWrapper > posTrxList = new List < posTrxDetailListWrapper > ();
            
             if(tenderAmount == posTransactionDetails[0].Tender_Amount__c)
            {
               // Update the old transaction details
                posTransactionDetails[0].Tender_Amount__c = tenderAmount;
                if(String.isNotBlank(dcn)){
                    posTransactionDetails[0].Dealer_Customer_Number__c = dcn;
                }
                posTransactionDetails[0].Dealer_Invoice_Number__c = invoiceNumber;
                if(String.isNotBlank(poNumber)){
                posTransactionDetails[0].Purchase_Order_Number__c = poNumber;
                 }
                 if(actionPerformed==Label.GC_POS_Capture || actionPerformed==Label.GC_POS_Re_Capture){
                posTransactionDetails[0].Batch_Status__c = 'Pending Capture';
                posTransactionDetails[0].Transaction_Status__c = 'Approved';
                 }
                 else if(actionPerformed==Label.GC_POS_Re_Authorize){
                     posTransactionDetails[0].Batch_Status__c = '';
                posTransactionDetails[0].Transaction_Status__c = 'Open Auth';
                 }
                SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posTransactionDetails);
                //update updateOrder.getRecords(); 92524
                GC_POS_SystemContext.executeDML(updateOrder.getRecords(),false,false,true);
                List<POS_Transaction_Details__c> lstPosTransDetailUpdated = new List<POS_Transaction_Details__c>();
                lstPosTransDetailUpdated = updateOrder.getRecords();
            
        // Return New Transaction Id if the record is updated successfully
        String posTransactionDetailsId= lstPosTransDetailUpdated[0].Id;
        List<POS_Transaction_Details__c> dataTrxDetails = new TrxInfo().getTrxDetails(posTransactionDetailsId);
          if(dataTrxDetails != Null){
                        posTrxDetailListWrapper pw = new posTrxDetailListWrapper(dataTrxDetails[0].Id,dataTrxDetails[0].Transaction_Status__c,dataTrxDetails[0].Name,'');
                        posTrxList.add(pw);
                	}
                result =  JSON.serialize(posTrxList);
             //result =posTransactionDetailsId;
            }
            else if(actionPerformed==Label.GC_POS_Capture || actionPerformed==Label.GC_POS_Re_Capture){
              String captureResult = capture(trxId,updatedTrxDetails, actionPerformed);
                String integrationLog = '';
                if(captureResult.startsWith('a5p')){
                    //deliberately using SYSTEM_MODE here as the Dealer will not have access to the Integration Logs.
                    integrationLog = [SELECT Id, Name FROM Integration_Logs__c WHERE POS_Transaction_Detail__c =: captureResult WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1].Name;
                    List<POS_Transaction_Details__c> dataTrxDetails = new TrxInfo().getTrxDetails(captureResult);
                    if(dataTrxDetails != Null){
                        posTrxDetailListWrapper pw = new posTrxDetailListWrapper(dataTrxDetails[0].Id,dataTrxDetails[0].Transaction_Status__c,dataTrxDetails[0].Name,integrationLog);
                        posTrxList.add(pw);
                	}
                result =  JSON.serialize(posTrxList);
                }else{
					result = captureResult;                      
                }
               		
            }
             return result;
        }
        catch (Exception e) {   
            System.debug('getMessagee -------> '+e.getMessage());
            System.debug('getLineNumber -------> '+e.getLineNumber());
            throw new AuraHandledException('Error in updating pos trx record ' + Label.GP_Unable_to_process);
        }
    }
    /**US - 83902 Ends */
    /**US - 85154 starts */
      public class posTrxDetailListWrapper {
        @AuraEnabled
        public String posTrxDetailId;
        @AuraEnabled
        public String systemError; 
         @AuraEnabled
        public String posTrxNumber;
        @AuraEnabled
        public String integrationLog;
        
        public posTrxDetailListWrapper(String posTrxDetailId, String systemError,String posTrxNumber,String integrationLog) {
            this.posTrxDetailId = posTrxDetailId;
            this.systemError = systemError;
            this.posTrxNumber=posTrxNumber;
            this.integrationLog= integrationLog;
        }
    }
    /**US - 85154 Ends */

}