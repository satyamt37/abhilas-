/**
 * @author Niraj Baghele (Perficient)
 * @date 10/23/2023
 * @description This is in use for 'Gc_CPC_POS_AuthInput' component
 * last modified on:02 - 08 - 2024 (us-44843)
 * last modified by:Sanfiya Begum
******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 02-Aug-2024      Sanfiya Begum                            
 * 28-Oct-2024      Rajesh Meda      US: 52650, security updates
 */

 public with sharing class GC_CPC_POS_AuthInputController {
    
    /* In use for 'Gc_CPC_POS_AuthInput' component to get picklist values */
    @AuraEnabled
    public static List<Map<String, String>> getPicklistValues() {
        try {
            // Added field accessibilty check on Dealer_Invoice_Type__c, US 52650, Rajesh Meda 10/28/2024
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
            throw new AuraHandledException(e.getMessage());
        }
        
    }

    //36989 - Requested to make it as country configurable and remove custom metadata type.
    @AuraEnabled
    public static Boolean getAvailableCreditFlag(){
        try {
            Boolean flag;
            TA_Country__c countrySettings = GC_Utility.getCountrySettings();
            flag = countrySettings.GC_CA_Cat_Card_Apply_Credits_isVisible__c;

            return flag;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static TA_Country__c getCurrencyCode(string countryCode) {
        try {
            //61735 Added CPC_POS_NewTransactionView1__c
            list<TA_Country__c> codeCountry = [SELECT Id, GP_Currency_Code__c, CPC_POS_Currency_Code__c,CurrencyIsoCode, CPC_POS_NewTransactionView1__c FROM TA_Country__c WHERE Name = :countryCode WITH USER_MODE LIMIT 1]; 
            //system.debug('**codeCountry**'+codeCountry); 
             if(!codeCountry.isEmpty()){
                return codeCountry[0];
             }
             return null;
        } catch (Exception e) {
            //System.debug('Error in get Currency Code : ' + e.getMessage());
            return null;
        }
    }
    //37523 - Changes Start
    /**
     * Description: Reads data from a TransactionDataMap using a given key.
     * 
     * Parameters: 
     * transactionDataMap: A Map<String, Object> containing transaction data.
     * key: A String representing the key to retrieve data.
     * Returns: A String containing the retrieved data, or null if the key is not found.
    */
    private static string readDataFromTransactionDataMap(Map<String, Object> transactionDataMap, String key){
        return transactionDataMap.get(key) != null ? String.valueOf(transactionDataMap.get(key)) : null;
    }

    /**
     * Description: Builds and returns a POS_Transactions__c object from a given transaction account, corporate account ID, and transaction data.
     * 
     * @param transactionAccount The account associated with the transaction.
     * @param corporateAccountId The ID of the corporate account associated with the transaction.
     * @param transactionData A map containing data related to the transaction.
     * 
     * @return A POS_Transactions__c object representing the transaction.
     */
    private static POS_Transactions__c buildTransactionData(Account transactionAccount, String corporateAccountId, Map<String, Object> transactionData){

        POS_Transactions__c posOrder = new POS_Transactions__c();
        posOrder.Account__c = corporateAccountId;
        posOrder.Source_Database__c = transactionAccount.SOURCE__c;
        posOrder.Transacting_Account_Name__c = transactionAccount.Name;
        posOrder.Transacting_Account_Number__c = transactionAccount.accountNumber;
        posOrder.currencyIsoCode = readDataFromTransactionDataMap(transactionData, 'tenderCurrency');
        posOrder.Converted_Currency__c = readDataFromTransactionDataMap(transactionData, 'tenderForeignCurrency');
        posOrder.Sub_Account_Number__c = transactionAccount.parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? transactionAccount.parent.accountNumber : '';
        // In case account name was appended with 4 digit account number. e.g. "Some Account Name (1234)"
        posOrder.Sub_Account_Name__c = transactionAccount.parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? transactionAccount.parent.Name.removeEnd(' (' + transactionAccount.parent.accountNumber.substring(transactionAccount.parent.accountNumber.length() - 4) + ')') : '';
        
        // US 91691: Start
        String userPortalCountry = getUserPortalCountry();
        if(String.isBlank(posOrder.Source_Database__c)){
            GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(userPortalCountry);
            if(countryConfig == null){
                return null;
            }
        
            posOrder.Source_Database__c = countryConfig.Database_Source__c;
        }
        // US 91691: End
        
        return posOrder;
    }

    /**
     * Description: A class to hold the response data from the API.
     * 
     * allSuccess: A Boolean indicating whether all transactions were successful.
     * transactionsIds: A Set of Strings representing the IDs of the transactions.
     * transactionDetailsIds: A Set of Strings representing the IDs of the transaction details.
     */
    private class responseData {
        public Boolean allSuccess;
        public Set<String> transactionsIds;
        public Set<String> transactionDetailsIds;
        public String integrationLog;
        public Boolean sysErrorRecord;

        private responseData() {
            allSuccess = true;
            transactionsIds = new Set<String> ();
            transactionDetailsIds = new Set<String> ();
            integrationLog = '';
            sysErrorRecord = false;
        }
    }

    /**
     * Description: Runs Dealer Location Query in System Mode as Dealer Location visibility is Private for External Users.
     * 
     */
    public without sharing class DealerLocationsController {
        /**
         * Description: Retrieves a dealer location based on the provided ID.
         * 
         * @param selectedDealer The ID of the dealer location to retrieve.
         * 
         * @return A POS_Dealer_Locations__c object representing the dealer location.
         */
        public POS_Dealer_Locations__c getDealerLocation(String selectedDealer) {
            try {
           
                POS_Dealer_Locations__c selectedLocation = [
                    SELECT id, POS_Actions__c, Dealer_Location__c, Merchant_ID__c,/* *32625 */
                    Merchant_Category_Code__c, Dealer_Code__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Dealer_Location_Country__c
                    FROM POS_Dealer_Locations__c
                    WHERE Id =: selectedDealer
                    WITH USER_MODE 
                    LIMIT 1
                ];
                return selectedLocation;
            } catch (Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
                //System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
    public DealerLocationsController getDealerLocationsController() {
        return new DealerLocationsController();
    }

    /**
     * Description: Builds and returns a JSON string representing the response data.
     * 
     * @param allSuccess A Boolean indicating whether all transactions were successful.
     * @param insertedPosTransactionsIdsList A Set of Strings representing the IDs of the inserted POS transactions.
     * @param insertedPosTransactionDetailsIdsList A Set of Strings representing the IDs of the inserted POS transaction details.
     * 
     * @return A JSON string representing the response data.
     */
    private static String buildResponse(Boolean allSuccess, Set<String> insertedPosTransactionsIdsList, Set<String> insertedPosTransactionDetailsIdsList, String integrationLog, Boolean sysErrorRecord) {
        responseData responseWrapper = new responseData();
        responseWrapper.allSuccess = allSuccess;
        responseWrapper.transactionsIds.addAll(insertedPosTransactionsIdsList);
        responseWrapper.transactionDetailsIds.addAll(insertedPosTransactionDetailsIdsList);
        responseWrapper.integrationLog = integrationLog;
        responseWrapper.sysErrorRecord = sysErrorRecord;
        return JSON.serialize(responseWrapper);
    }
    //37523 - Changes End

    /* START: Added for 31132 */
    @AuraEnabled
    public static String createOrderAndTransaction(
        String serializedAccountData,
        String serializedTransactionList,
        Boolean approved,
        String selectedDealer
    ) {
        GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); // save data in system mode
        /* system.debug(serializedAccountData);
         system.debug(serializedTransactionList);
         system.debug(approved);
         system.debug(selectedDealer);*/
        // 1. Deserialize list of POS Transaction details
        List<Object> transactionList = new List<Object>();
        try {
            transactionList = (List<Object>)JSON.deserializeUntyped(serializedTransactionList);
        } catch(Exception e) {
            // System.debug(Logginglevel.ERROR, e.getMessage());
            // System.debug(Logginglevel.INFO, e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }

        if (transactionList.size() > 0) {
            // 2. Deserialize Account Data
            Map<String, Object> accountData = new Map<String, Object>();
            try {
                accountData = (Map<String, Object>)JSON.deserializeUntyped(serializedAccountData);
               // System.debug('accountData>>' + accountData);
            } catch(Exception e) {
                // System.debug(Logginglevel.ERROR, e.getMessage());
                // System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            }

            Object accountNameObj = accountData.get('AccountName');
            Object accountNumberObj = accountData.get('AccountNumber');
            Object subAccountNameObj = accountData.get('SubAccountName');
            Object subAccountNumberObj = accountData.get('SubAccountNumber');
            Object corpAccountNameObj = accountData.get('CorpAccountName');
            Object corpAccountNumberObj = accountData.get('CorpAccountNumber');

            if (accountNameObj == null ||
                accountNumberObj == null ||
                corpAccountNameObj == null ||
                corpAccountNumberObj == null
            ) {
                return null; // early exit for now
            }

            String accountName = String.valueOf(accountNameObj);
            String accountNumber = String.valueOf(accountNumberObj);
            String corpAccountName = String.valueOf(corpAccountNameObj);
            String corpAccountNumber = String.valueOf(corpAccountNumberObj);

            // In case account name was appended with 4 digit account number. e.g. "Some Account Name (1234)"
            accountName = accountName.removeEnd(' (' + accountNumber.substring(accountNumber.length() - 4) + ')');
            corpAccountName = corpAccountName.removeEnd(' (' + corpAccountNumber.substring(corpAccountNumber.length() - 4) + ')');
            
            // 3. Get Corporate Account from DB
           // Shankar: Remove string.escapeSingleQuotes , it is causing issues when there are special characters (') in the Name and bind variables dont need escape
           // Replaced SECURITY_ENFORCED with USER_MODE below, US 52650 Rajesh Meda 10/28/2024
            Account corpAccount = [
                SELECT ID, Name, AccountNumber, SOURCE__c
                FROM Account
                WHERE Name = :corpAccountName
                AND AccountNumber = :corpAccountNumber
                WITH USER_MODE
                LIMIT 1
            ];

            if (corpAccount == null) {
                return null; // early exit for now
            }

            POS_Dealer_Locations__c selectedLocation = new DealerLocationsController().getDealerLocation(selectedDealer);
            if(selectedLocation == null){
                return null;
            }
            //37523 - Changes Start
            // Shankar: Remove string.escapeSingleQuotes , it is causing issues when there are special characters (') in the Name and bind variables dont need escape
            // Replaced SECURITY_ENFORCED with USER_MODE below, US 52650 Rajesh Meda 10/28/2024
            Account transactionAccount = [SELECT Name, AccountNumber, SOURCE__c, Parent.Account_Classification_TSYS__c, Parent.AccountNumber, Parent.Name,Account_AR_Country__c
                                                FROM Account WHERE Name =: accountName AND 
                                                AccountNumber =: accountNumber WITH USER_MODE LIMIT 1];

            if (transactionAccount == null) {
                return null;
            }
            
            //Call Tsys request authorization.
            List<POS_Transactions__c> transactionsList = new List<POS_Transactions__c> ();
            List<POS_Transaction_Details__c> transactionDetailsList = new List<POS_Transaction_Details__c> ();
            // Boolean variable to track if all transactions are authorized
            Boolean allTransactionsAuthorized = true;
            String respCustomErrorMessage = '';
            String respErrorMessage = '';
			Boolean isCalloutSuccess = false; 

            // Loop through the transaction list from lwc
            for (Object xaction : transactionList) {
                // Cast the transaction object to a map
                Map<String, Object> transactionData = (Map<String,Object>)xaction;
                
                GC_CA_POS_APIGenericJSON.APIResponse responseWrapper = APIRequestAuthorization(transactionAccount, transactionData, selectedLocation);
                respCustomErrorMessage = responseWrapper.CustomErrorMessage;
                respErrorMessage = responseWrapper.errorMessage;
                isCalloutSuccess = responseWrapper.isSuccess;
                
                allTransactionsAuthorized = (responseWrapper.statusMsg == null || responseWrapper.errorMessage != null || responseWrapper.isSuccess == false) ? false : true;
                Boolean isImmediateCapture = approved;
                    // Call the buildTransactionData method to build the transaction data
                    POS_Transactions__c transactions = buildTransactionData(transactionAccount, corpAccount.Id, transactionData);
                    // System.debug('Transactions:'+transactions);
                    transactionsList.add(transactions);

                    POS_Transaction_Details__c transactionDetails = buildTransactionDetailsDataCommonAPI(transactionAccount, corpAccount.Id, transactionData, selectedLocation, isImmediateCapture, responseWrapper);
                    //  System.debug('Transaction Details:'+transactionDetails);
                    transactionDetailsList.add(transactionDetails);
            }

           // SavePoint sp = Database.setSavepoint();
            Set<String> insertedPosTransactionsIdsList = new Set<String>();
            Set<String> insertedPosTransactionDetailsIdsList = new Set<String>();
            String integrationLog = '';
            Boolean sysErrorRecord = false;

            try {
                // Check if there are any transactions to insert
                if(transactionsList.size() > 0) {
                    // Strip inaccessible fields from the transactions list
                    SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
                        AccessType.CREATABLE,
                        transactionsList
                    );
                    List<SObject> strippedTransactionsList = newCreatexaction.getRecords();

                    // Added USER_MODE to insert statement below, US 52650 Rajesh Meda 10/28/2024
                    Database.insert(strippedTransactionsList, true, Accesslevel.USER_MODE);
                    // System.debug('Transactions removed fields: '+newCreatexaction.getRemovedFields());
    
                    // Loop through the stripped transactions list and add the ids to the insertedPosTransactionsIdsList
                    for(Integer i=0; i< strippedTransactionsList.size(); i++){
                        SObject insertedTransaction = strippedTransactionsList[i];
                        POS_Transactions__c record = (POS_Transactions__c)insertedTransaction;
                        insertedPosTransactionsIdsList.add(record.Id);

                        // Set the POS transaction number for the transaction details
                        transactionDetailsList[i].POS_Transaction_Number__c = record.Id;
                    }

                    // Check if there are any transaction details to insert
                    if(transactionDetailsList.size() > 0) {
                        //Strip inaccessible fields from the transaction details list
                        SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                            AccessType.CREATABLE,
                            transactionDetailsList
                        );
                         /**start us:40981 */
                     //   GC_POS_SystemContext.executeDML(newCreatePosTrxDetail.getRecords(), false,true,false);
                        /**end us:40981 */
                        // Print removed fields
                       // System.debug('Transaction details removed fields: '+newCreatePosTrxDetail.getRemovedFields());

                        List<POS_Transaction_Details__c> createPosTRx = GC_POS_CreatePOSTransactionsWithRetry.insertTrxDetails(newCreatePosTrxDetail.getRecords());
                      //  System.debug('createPosTRx >>' + createPosTRx);
                        
                        // Loop through the inserted transaction details and add their IDs to the set
                        for(POS_Transaction_Details__c insertedTransactionDetails: createPosTRx){
                            POS_Transaction_Details__c record = insertedTransactionDetails;
                            insertedPosTransactionDetailsIdsList.add(record.Id);
                            if(insertedTransactionDetails.Transaction_Status__c == API_POS_Constants.SYSTEM_ERROR){
                                sysErrorRecord = true;
                            }
                        GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,respCustomErrorMessage,respErrorMessage,record.Id,isCalloutSuccess,approved == true ? 'Sale': 'Auth');
    
        					}
                        //deliberately using SYSTEM_MODE here as the Dealer will not have access to the Integration Logs.
           				integrationLog = [SELECT Id, Name FROM Integration_Logs__c WHERE POS_Transaction_Detail__c IN : createPosTRx WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1].Name;
                       
                    }
                }
            } catch (Exception e) {
                // Rollback the database transaction if an exception occurs
               //  System.debug('Message: ' + e.getMessage());  
               // System.debug('Line number: ' + e.getLineNumber());   
               // Database.rollback(sp);
                return null;
                 
            }

            // Call the buildResponse method to build the response data back to LWC.
            String responseData = buildResponse(allTransactionsAuthorized, insertedPosTransactionsIdsList, insertedPosTransactionDetailsIdsList, integrationLog, sysErrorRecord);
            return responseData;

            //37523 - Changes End
        }

        return null;
    }
    /* END: Added for 31132 */
   

    /* START: Added for 31122 */
    @AuraEnabled
    public static POS_Dealer_Locations__c getDefaultDealer() {
        try {
            Id userId = UserInfo.getUserId();
            Id contactId = [Select id, contactId from user where id =: userid WITH USER_MODE][0].contactId;
            // Replaced SECURITY_ENFORCED with USER_MODE below, US 52650 Rajesh Meda 10/28/2024
            List<POS_Dealer_Locations__c> dealerlocation = [SELECT id,Dealer_Location_Name__c,Contact__c,Default__c 
                                                                FROM POS_Dealer_Locations__c 
                                                                WHERE Default__c = true 
                                                                AND Contact__c =:contactId 
                                                                WITH USER_MODE
                                                                LIMIT 1];
            if(dealerlocation.size() == 0){
                return null;
            }
            return dealerlocation[0];
        } catch (Exception e) {
            // US 84595 Start: Removing throw statement from method (unless running a test) so dealers with only the POS - CAT Credit PS don't get an error
            if(Test.isRunningTest()){
                throw new AuraHandledException(e.getMessage());
            }
            System.debug('getDefaultDealer error: ' + e.getMessage());
            return null;
            // US 84595 End
        }
    }
    /* END: Added for 31122 */

    /* START: Added for 32624 */
    @AuraEnabled
    public static List<POS_Dealer_Locations__c> getAllDealers() {
        try {
            // Replaced current user query below with GC_Utility.currentUser.ContactId, US 52650 Rajesh Meda 10/28/2024
            List<POS_Dealer_Locations__c> dealerlocation;
            dealerlocation = [SELECT id,Dealer_Location_Name__c,Contact__c,Default__c 
                                                            FROM POS_Dealer_Locations__c
                                                            WHERE Contact__c = :GC_Utility.currentUser.ContactId 
                                                            WITH USER_MODE
                                                            ORDER BY Dealer_Location_Name__c asc];
            
            
            if(dealerlocation.size() == 0){
                return null;
            }
            return dealerlocation;
        } catch (Exception e) {
            // US 84595 Start: Removing throw statement from method (unless running a test) so dealers with only the POS - CAT Credit PS don't get an error
            if(Test.isRunningTest()){
                throw new AuraHandledException(e.getMessage());
            }
            System.debug('getAllDealers error: ' + e.getMessage());
            return null;
            // US 84595 End
        }
    }
    /* END: Added for 32624 */

    /* START: Added for 33641 */
     /*START: Added under 44843  */
      /**
     * @description: In this method, we calling without sharing class to get record data from TA_MerchandiseProgram__c.
     * @param: tenderamount,invoicetype,posaccessid
     * @return: Record data from TA_MerchandiseProgram__c.
     **/
    @AuraEnabled
    public static List<TA_MerchandiseProgram__c> getFinancingOffer(Decimal tenderamount,string invoicetype,Id posaccessid) {
        try {
            Set<Id> dealerLocationIds= New Set<Id>();
            List<POS_Dealer_Locations__c> dealerlocationRec=[SELECT Id, Name,Parent_Dealer_Location_Id__c,Dealer_Location__c
                                                            FROM POS_Dealer_Locations__c 
                                                            WHERE Id =: posaccessid WITH USER_MODE];
            if(dealerlocationRec.size()>0)
            {
                for(POS_Dealer_Locations__c dl:dealerlocationRec)
                {
                    if(dl.Parent_Dealer_Location_Id__c==null)
                    {
                        dealerLocationIds.add(dl.Dealer_Location__c); 
                    }   
                    else{
                        dealerLocationIds.add(dl.Parent_Dealer_Location_Id__c); 
                    }           
                }
            }
            List<TA_MerchandiseProgram__c> financingOfferDetails = new merchandiseProgramDetails().getMerchandiseProgram(tenderamount,invoicetype,dealerLocationIds);
            
            return financingOfferDetails;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private without sharing class merchandiseProgramDetails{
        private List<TA_MerchandiseProgram__c> getMerchandiseProgram(Decimal tenderamount,string invoicetype, Set<Id> dealerLocationIds) {
            String RecordTypeName = 'Cat_Card_Financing_Offer';
            Date currentDate = System.today();
            Set<Id> merchandiseProgrmIds= New Set<Id>();
            
            // User_Mode Check is not needed here. Because the calling method is executing Query on POS_Dealer_Locations__c in User Mode to get all the dealer Locations that user has access.
            List<merchandise_Dealer_Location__c> merchandiseProgrmRec=[SELECT Id, Name,Dealer_Location__c,Merchandise_Program__c
                                                                       FROM merchandise_Dealer_Location__c 
                                                                       WHERE Dealer_Location__c IN: dealerLocationIds
                                                                       with system_mode]; //WITH USER_MODE DR 
            if(merchandiseProgrmRec.size()>0)
            {
                for(merchandise_Dealer_Location__c mdl:merchandiseProgrmRec)
                {
                    merchandiseProgrmIds.add(mdl.Merchandise_Program__c);                
                }
            }
            //System.debug('merchandiseProgrmRec list '+merchandiseProgrmRec);
            List<TA_MerchandiseProgram__c> financingOffer = [SELECT Id, Name, Active__c, RecordType.Name,
                                                             Offer_Designation__c,Maximum_Cost__c,Minimum_Cost__c,
                                                             Start_Date__c,End_Date__c,Invoice_Type__c
                                                             FROM TA_MerchandiseProgram__c 
                                                             WHERE Active__c = true AND RecordType.DeveloperName =:RecordTypeName AND
                                                             Id IN:merchandiseProgrmIds  AND
                                                             Offer_Designation__c = 'In-Store' AND
                                                             Start_Date__c <=:currentDate AND End_Date__c >=:currentDate AND
                                                             (Maximum_Cost__c >=:tenderamount AND Minimum_Cost__c <=:tenderamount)
                                                             AND Invoice_Type__c INCLUDES (:invoicetype) with system_mode]; 
            //System.debug('financingOffer list '+financingOffer);
            if(financingOffer.size() == 0){
                return null;
            }
            return financingOffer;
        }
        
    }
    /*END: Added under 44843  */
    
    // Start US 43294
    @AuraEnabled
    public static String createSDSTrxTokenization(String token) {
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        decryptedString = EncodingUtil.urlDecode(decryptedString, 'UTF-8');
        //System.debug('decryptedString after urlDecode' + decryptedString);
        
        Map<String, Object> payloadMap;
        payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        // System.debug('payloadMap'+ payloadMap);
        GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); // save data in system mode

        Object SDSAccountDetails = payloadMap.get('SDSAccountDetails');
        Object SDSTransactionList =  payloadMap.get('SDSTransactionList');
        Boolean SDSapproved =(Boolean)  payloadMap.get('SDSapproved');
        String SDSselectedDealer = (String) payloadMap.get('SDSselectedDealer');
      
        List<Object> transactionList = (List<Object>) SDSTransactionList;

        if (transactionList.size() > 0) {
            Map<String, Object> accountData = (Map<String, Object>) SDSAccountDetails;

            Object accountNumberObj = accountData.get('individualAccNum'); //individual number
            Object accountSDSObj = accountData.get('isSameDaySale');
            Object corpacc = accountData.get('corpAcc');
          
            String accountNumber = String.valueOf(accountNumberObj);
            String corpaccId = String.valueOf(corpacc);
            
            POS_Dealer_Locations__c selectedLocation = new DealerLocationsController().getDealerLocation(SDSselectedDealer);
			String dealerLocCountry = selectedLocation.Dealer_Location_Country__c;
			//System.debug('dealerLocCountry' + dealerLocCountry);
            
            if(selectedLocation == null){
                return null;
            }

            Account transactionAccount1 = new Account(AccountNumber = accountNumber);
            
            //Call Tsys request authorization.
            List<POS_Transactions__c> transactionsList = new List<POS_Transactions__c> ();
            List<POS_Transaction_Details__c> transactionDetailsList = new List<POS_Transaction_Details__c> ();
            // Boolean variable to track if all transactions are authorized
            Boolean allTransactionsAuthorized = true;
            String respCustomErrorMessage = '';
            String respErrorMessage = '';
            Boolean isCalloutSuccess = false;

            // Loop through the transaction list from lwc
            for (Object xaction : transactionList) {
                // Cast the transaction object to a map
                Map<String, Object> transactionData = (Map<String,Object>)xaction;
                transactionData.put('SDSCheck', accountSDSObj);
                
                GC_CA_POS_APIGenericJSON.APIResponse responseWrapper = APIRequestAuthorization(transactionAccount1, transactionData, selectedLocation);
                respCustomErrorMessage = responseWrapper.CustomErrorMessage;
                respErrorMessage = responseWrapper.errorMessage;
                isCalloutSuccess = responseWrapper.isSuccess;
                
                allTransactionsAuthorized = (responseWrapper.statusMsg == null || responseWrapper.errorMessage != null || responseWrapper.isSuccess == false) ? false : true;
                Boolean isImmediateCapture = SDSapproved;
                    // Call the buildTransactionData method to build the transaction data
                    POS_Transactions__c transactions = buildTransactionData(transactionAccount1,corpaccId == '' ? null : corpaccId ,  transactionData);
                    // System.debug('Transactions:'+transactions);
                    transactionsList.add(transactions);

                    // Call the buildTransactionDetailsData method to build the transaction details data
                    POS_Transaction_Details__c transactionDetails = buildTransactionDetailsDataCommonAPI(transactionAccount1,corpaccId == '' ? null : corpaccId, transactionData, selectedLocation, isImmediateCapture, responseWrapper);
                    transactionDetailsList.add(transactionDetails);
            }

           // SavePoint sp = Database.setSavepoint();
            Set<String> insertedPosTransactionsIdsList = new Set<String>();
            Set<String> insertedPosTransactionDetailsIdsList = new Set<String>();
            String integrationLog = '';
            Boolean sysErrorRecord = false;

            try {
                // Check if there are any transactions to insert
                if(transactionsList.size() > 0) {
                    // Strip inaccessible fields from the transactions list
                    SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
                        AccessType.CREATABLE,
                        transactionsList
                    );
                    List<SObject> strippedTransactionsList = newCreatexaction.getRecords();

                    // Added USER_MODE to insert statement below
                    Database.insert(strippedTransactionsList, true, Accesslevel.USER_MODE);
                    // System.debug('Transactions removed fields: '+newCreatexaction.getRemovedFields());
    
                    // Loop through the stripped transactions list and add the ids to the insertedPosTransactionsIdsList
                    for(Integer i=0; i< strippedTransactionsList.size(); i++){
                        SObject insertedTransaction = strippedTransactionsList[i];
                        POS_Transactions__c record = (POS_Transactions__c)insertedTransaction;
                        insertedPosTransactionsIdsList.add(record.Id);

                        // Set the POS transaction number for the transaction details
                        transactionDetailsList[i].POS_Transaction_Number__c = record.Id;
                    }

                    // Check if there are any transaction details to insert
                    if(transactionDetailsList.size() > 0) {
                        //Strip inaccessible fields from the transaction details list
                        SObjectAccessDecision newCreatePosTrxDetail = Security.stripInaccessible(
                            AccessType.CREATABLE,
                            transactionDetailsList
                        );
                        
                       // GC_POS_SystemContext.executeDML(newCreatePosTrxDetail.getRecords(), false,true,false);
                        List<POS_Transaction_Details__c> createPosTRx = GC_POS_CreatePOSTransactionsWithRetry.insertTrxDetails(newCreatePosTrxDetail.getRecords());
                      //  System.debug('createPosTRx >>' + createPosTRx);
                       
                        // Loop through the inserted transaction details and add their IDs to the set
                        for(POS_Transaction_Details__c insertedTransactionDetails: createPosTRx){
                            POS_Transaction_Details__c record = insertedTransactionDetails;
                            insertedPosTransactionDetailsIdsList.add(record.Id);
                            if(insertedTransactionDetails.Transaction_Status__c == API_POS_Constants.SYSTEM_ERROR){
                                sysErrorRecord = true;
                            }
                            GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,respCustomErrorMessage,respErrorMessage,record.Id,isCalloutSuccess,SDSapproved == true ? 'Sale': 'Auth');
    
                        }
                        //deliberately using SYSTEM_MODE here as the Dealer will not have access to the Integration Logs.
                        integrationLog = [SELECT Id, Name FROM Integration_Logs__c WHERE POS_Transaction_Detail__c IN : createPosTRx WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1].Name;
                       
                    }
                }
            } catch (Exception e) {
                // Rollback the database transaction if an exception occurs
              //  Database.rollback(sp);
                return null;
            }

            // Call the buildResponse method to build the response data back to LWC.
            String responseData = buildResponse(allTransactionsAuthorized, insertedPosTransactionsIdsList, insertedPosTransactionDetailsIdsList, integrationLog, sysErrorRecord);
            // System.debug('responseData' + responseData);
            return responseData;    
        }
        return null;
    }
    // End US 43294
    
    // Start : US 60272
     /**
     * Description: Builds a generalized method for (TSYS/ FISERV) and returns request authorization object.
     * 
     * @param transactionAccount The account associated with the transaction.
     * @param transactionData A map containing data related to the transaction.
     * @param dealerLoc The dealer location associated with the transaction.
     * 
    */
    private static GC_CA_POS_APIGenericJSON.APIRequest buildAPIRequestAuthorization(Account transactionAccount, Map<String, Object> transactionData, POS_Dealer_Locations__c dealerLoc) {
        String userPortalCountry = getUserPortalCountry(); //US 68582
        GC_CA_POS_APIGenericJSON.APIRequest requestWrapper = new GC_CA_POS_APIGenericJSON.APIRequest();
        
        	requestWrapper.accountNumber = transactionAccount.AccountNumber;
            requestWrapper.accountCountry = userPortalCountry; //US 68582 changed to pull this value from the logged in user, not the dealer location country which pulls from Account
            requestWrapper.merchantCategoryCode = dealerLoc.Merchant_Category_Code__c; //dealerLoc.Dealer_Location__r.Merchant_Category_Code__c
            requestWrapper.storeNbr = dealerLoc.Merchant_ID__c; //dealerLoc.Dealer_Location__r.Merchant_ID__c
            requestWrapper.effectiveDate = System.now().date().format(); // current date/time
            requestWrapper.timeval = System.now().time().toString();
            requestWrapper.serviceFlag = 'D'; // Auth = D , Void = E
            requestWrapper.authorizationCurrency = readDataFromTransactionDataMap(transactionData, 'tenderCurrency');
            requestWrapper.amount = readDataFromTransactionDataMap(transactionData, 'SpendAmount');
            requestWrapper.isSameDaySale = readDataFromTransactionDataMap(transactionData, 'SDSCheck') != null ? Boolean.valueOf(readDataFromTransactionDataMap(transactionData, 'SDSCheck')) : false;
            requestWrapper.transactionTrackingId = API_POS_Utility.generateRandomNumber();
        
        return requestWrapper;
    }

	 /*
    * This method, APIRequestAuthorization, is a static method that requests authorization from TSYS/FISERV for a given transaction.
    * It takes in three parameters:
    * 1. transactionAccount: An Account object representing the account associated with the transaction
    * 2. transactionData: A Map<String, Object> containing the transaction data
    * 3. dealerLoc: A POS_Dealer_Locations__c object representing the dealer location where the transaction took place
    */    
    private static GC_CA_POS_APIGenericJSON.APIResponse APIRequestAuthorization(Account transactionAccount, Map<String, Object> transactionData, POS_Dealer_Locations__c dealerLoc ) {
        GC_CA_POS_APIGenericJSON.APIRequest requestWrapper = buildAPIRequestAuthorization(transactionAccount, transactionData, dealerLoc);
        GC_CA_POS_APIGenericJSON.APIResponse responseWrapper = new GC_CA_POS_APIGenericJSON.APIResponse();
        
        responseWrapper = GC_CA_POS_AuthHandler.getAuthRequest(requestWrapper);
        return responseWrapper;
    }
    
    
        /**
     * Description: Builds and returns a POS_Transaction_Details__c object from a given transaction account, corporate account ID, transaction data, dealer location, and other parameters.
     * 
     * @param transactionAccount The account associated with the transaction.
     * @param corporateAccountId The ID of the corporate account associated with the transaction.
     * @param transactionData A map containing data related to the transaction.
     * @param dealerLoc The dealer location associated with the transaction.
     * @param isImmediateCapture A Boolean indicating whether the transaction should be immediately captured.
     * @param responseWrapper A GC_CA_POS_APIGenericJSON.APIResponse object containing the response(TSYS/ FISERV).
     * 
     * @return A POS_Transaction_Details__c object representing the transaction details.
     */
    private static POS_Transaction_Details__c buildTransactionDetailsDataCommonAPI(Account transactionAccount, 
                                                            String corporateAccountId, 
                                                            Map<String, Object> transactionData, 
                                                            POS_Dealer_Locations__c dealerLoc, 
                                                            Boolean isImmediateCapture,
                                                            GC_CA_POS_APIGenericJSON.APIResponse responseWrapper){
   
		// System.debug('transactionData **' + transactionData);
        POS_Transaction_Details__c posTransDetail = new POS_Transaction_Details__c();
        /**start us:40981 */
        List<TA_Country__c> countryRecords = New List<TA_Country__c>();
         /**end us:40981 */
        posTransDetail.Account__c = corporateAccountId;
        posTransDetail.Transacting_Account_Name__c = transactionAccount.Name;
        posTransDetail.Transacting_Account_Number__c = transactionAccount.accountNumber;
        posTransDetail.Transacting_Account__c = transactionAccount.id;                                          
        posTransDetail.Sub_Account_Name__c = transactionAccount.parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? transactionAccount.parent.Name : '';
        posTransDetail.Sub_Account_Number__c = transactionAccount.parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? transactionAccount.parent.Name.removeEnd(' (' + transactionAccount.parent.accountNumber.substring(transactionAccount.parent.accountNumber.length() - 4) + ')') : '';
        String financingOfferId = readDataFromTransactionDataMap(transactionData, 'financingOfferId');
        posTransDetail.Financing_Offer__c = financingOfferId;
        posTransDetail.Source_Database__c = transactionAccount.source__c;
        posTransDetail.Auth_ID__c = responseWrapper.authId; // US 60272

        //US 59166 Start
        String userPortalCountry = getUserPortalCountry(); //US 68582

        if(String.isBlank(posTransDetail.Source_Database__c)){
            GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(userPortalCountry);
            if(countryConfig == null){
                return null;
            }
        
            posTransDetail.Source_Database__c = countryConfig.Database_Source__c;
        }
        //US 59166 End
                                                                
        Integer ExpirationDays = 30; // US 64739 // Adding default value for fall back option
        // Start US 43294

        /**start us:40981 */
        countryRecords = [Select Id, Name, Country_Code__c, Bank_Id_Number__c, POS_Auth_Expiration_Days__c FROM TA_Country__c 
                        WHERE Country_Code__c = :userPortalCountry WITH USER_MODE];

        if(!countryRecords.isEmpty()){
            posTransDetail.Country__c = countryRecords[0].Id;
            ExpirationDays = countryRecords[0].POS_Auth_Expiration_Days__c != null ? Integer.valueOf(countryRecords[0].POS_Auth_Expiration_Days__c) :ExpirationDays ;
        }                                                     
        
        posTransDetail.Dealer_Location__c = dealerLoc.Dealer_Location__c;
        /**end us:40981 */
        posTransDetail.Transaction_Type__c = financingOfferId != null ? API_POS_Constants.FINANCING_OFFER : API_POS_Constants.SALE;
        if(responseWrapper.statusMsg == null) {
             posTransDetail.Transaction_Status__c = API_POS_Constants.SYSTEM_ERROR;                                            
        }else{
            posTransDetail.Transaction_Status__c = (responseWrapper.statusMsg == API_POS_Constants.APPROVED || responseWrapper.statusMsg == API_POS_Constants.FISERV_APPROVED) &&  !isImmediateCapture ? API_POS_Constants.OPEN_AUTH : responseWrapper.statusMsg ;
        } 
        posTransDetail.Transaction_Date__c = system.now(); //Changed to system.now() for US 59221
        String tenderAmount = readDataFromTransactionDataMap(transactionData, 'SpendAmount');
        posTransDetail.Tender_Amount__c = tenderAmount != null ? Decimal.valueOf(tenderAmount) : null;
        posTransDetail.Tender_Amount_Converted__c = readDataFromTransactionDataMap(transactionData, 'SpendAmountConv');
        
        posTransDetail.Approval_Code__c = responseWrapper.approvalCode;
        posTransDetail.Auth_Expiration__c = system.today().addDays(ExpirationDays);
        //47877 Batch Status Should be Pending Capture only For Sale & TSYS Approved TRXs. For Auth or TSYS Declined TRXs, the Batch Status Should be blank.
        //So that TSYS Declined TRXs won't be submitted to DRAFT256 Process via batch Job POS_UpdateTransactionCapturingScheduler.cls which submits all Pending Capture Batch Status POS TRXs.
        posTransDetail.Batch_Status__c = isImmediateCapture == true && (responseWrapper.statusMsg == API_POS_Constants.APPROVED || responseWrapper.statusMsg == API_POS_Constants.FISERV_APPROVED) ? 'Pending Capture' : '';
        
        posTransDetail.Dealer_Code__c = dealerLoc.Dealer_Code__c; //dealerLoc.Dealer_Location__r.Dealer_Code__c
        posTransDetail.Dealer_Name__c = dealerLoc.Dealer_Name__c; //dealerLoc.Dealer_Location__r.Dealer_Name__c
        posTransDetail.Dealer_Location_Code__c = dealerLoc.Dealer_Location_Code__c; //dealerLoc.Dealer_Location__r.Name
        posTransDetail.Dealer_Location_Name__c = dealerLoc.Dealer_Location_Name__c; //dealerLoc.Dealer_Location__r.Dealer_Location_Name__c
        posTransDetail.Origination_System__c = 'POS';//Confirm
        /**US - 80042 Starts */
        String dealerCustomerNumber = readDataFromTransactionDataMap(transactionData, 'CustomerNumber');
            if (String.isNotBlank(dealerCustomerNumber)) {
                posTransDetail.Dealer_Customer_Number__c = dealerCustomerNumber.replaceAll('\\s+', '');
            }
        String dealerInvoiceNumber = readDataFromTransactionDataMap(transactionData, 'InvoiceNumber');
            if (String.isNotBlank(dealerInvoiceNumber)) {
                posTransDetail.Dealer_Invoice_Number__c = dealerInvoiceNumber.replaceAll('\\s+', '');
            }
        /**US - 80042 Ends */
        posTransDetail.Dealer_Invoice_Type__c = readDataFromTransactionDataMap(transactionData, 'InvoiceType');
        String invoiceAmount = readDataFromTransactionDataMap(transactionData, 'InvoiceAmount');
        if(invoiceAmount == null){
              posTransDetail.Dealer_Invoice_Total__c = null;                                           
        }else if(invoiceAmount == ''){
            posTransDetail.Dealer_Invoice_Total__c = 0;
        }else{
            posTransDetail.Dealer_Invoice_Total__c = Decimal.valueOf(invoiceAmount);
        }
        posTransDetail.Dealer_Invoice_Total_Converted__c = readDataFromTransactionDataMap(transactionData, 'InvoiceAmountConv');
        posTransDetail.CurrencyIsoCode = readDataFromTransactionDataMap(transactionData, 'tenderCurrency');
        posTransDetail.Converted_Currency__c = readDataFromTransactionDataMap(transactionData, 'tenderForeignCurrency');
        /** US- 80042 starts */
        String purchaseOrderNumber = readDataFromTransactionDataMap(transactionData, 'WorkOrderNumber');
            if (String.isNotBlank(purchaseOrderNumber)) {
                posTransDetail.Purchase_Order_Number__c = purchaseOrderNumber.replaceAll('\\s+', '');
            }
        /** US - 80042 Ends */
        system.debug('***responseWrapper**'+responseWrapper);
        if(responseWrapper.TransactionDate != null){
            posTransDetail.Effective_Date_FISV__c = responseWrapper.TransactionDate;
        }
        if(responseWrapper.TransactionTime != null){
            posTransDetail.Effective_Time_FISV__c = responseWrapper.TransactionTime;
        }
        return posTransDetail;
    }
    // End : US 60272

    //US 68582 Start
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