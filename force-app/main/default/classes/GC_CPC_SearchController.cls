/*<!--
- @author  CAT FI Perficient
- @date    19 DECEMBER 2023
- @group
-
- @description
- This is a handler class for SpendCredit web services used by both ERP and PCC
- @log
- =======================================================================================
- Date          Developer                               Description       
- =======================================================================================
- 19 DEC 2023   CAT FI Perficient (Sean Begna)          Added support for "IN" operator
- 21 DEC 2023   CAT FI Perficient (Sean Begna)          Implemented query binds
- 28 DEC 2023   CAT FI Perficient (Sean Begna)          Replaced 'getParentAccounts' method with 'getSubAccounts' method
-->*/
public with sharing class GC_CPC_SearchController {
    public static String availableBalance = '';

    public class ValueWrapper {
        public String type;
        public String value;
    }

    public class ConstraintWrapper {
        public String fieldPath;
        public String operator;
        public ValueWrapper value;
    }

    @AuraEnabled(cacheable=true)
    public static List<sObject> search(
        String base,
        String query,
        List<String> fieldArray,
        String serializedConstraintArray
    ) {       
         System.debug('base: ' + base);
         System.debug('query: ' + query);
         System.debug('fields: ' + fieldArray);
         System.debug('constraints (serialized): ' + serializedConstraintArray);

        // Early exit
        if (base == '' || fieldArray.size() == 0 || query == '') {
            return null;
        }

        List<ConstraintWrapper> constraintArray = new List<ConstraintWrapper>();
        if (String.isNotBlank(serializedConstraintArray)) {
            constraintArray = (List<ConstraintWrapper>)System.JSON.deserialize(serializedConstraintArray, List<ConstraintWrapper>.class);
        }

        // System.debug('constraints: ' + constraintArray);

        // Start building query
        String key = '%' + query + '%';
        String cmd = base;

        // Build where clause, skip if invalid
        if (cmd.indexOf(' WHERE') == -1) {
            cmd += ' WHERE ';
        }

        // Populate constraints in the binding map
        Map<String, Object> constraintBindMap = new Map<String, Object>{'key' => key};
        if (constraintArray.size() > 0) {
            for (Integer i = 0; i < constraintArray.size(); i++) {
                String constraintBindKey = 'constraintBindKey' + String.ValueOf(i);
                ConstraintWrapper constraintWrap = constraintArray[i];
                cmd += constraintWrap.fieldPath + ' ' + constraintWrap.operator + ' ';
                if (constraintWrap.operator.trim().toLowerCase() == 'in') {
                    ValueWrapper valueWrap = constraintWrap.value;
                    if (valueWrap.type.trim().toLowerCase() == 'list<string>') {
                        List<String> valueList = valueWrap.value.removeStart('[').removeEnd(']').trim().split('\\s*,\\s*');
                        constraintBindMap.put(constraintBindKey, valueList);
                        cmd += ':' + constraintBindKey;
                    } else {
                        throw new AuraHandledException(
                            'Unsupported type of constraint value with \'' +
                            constraintWrap.operator + '\' operator: ' + valueWrap.type
                        );
                    }
                } else {
                    if (constraintWrap.value == null) {
                        cmd += 'null';
                    } else {
                        ValueWrapper valueWrap = constraintWrap.value;
                        if (valueWrap.type.trim().toLowerCase() == 'string') {
                            constraintBindMap.put(constraintBindKey, valueWrap.value);
                            cmd += ':' + constraintBindKey;
                        }else if(valueWrap.type.trim().toLowerCase() == 'boolean'){
                            constraintBindMap.put(constraintBindKey, valueWrap.value);
                            cmd += boolean.valueOf(constraintBindKey);
                        }
                        else {
                            throw new AuraHandledException(
                                'Unsupported type of constraint value with \'' +
                                constraintWrap.operator + '\' operator: ' + valueWrap.type
                            );
                        }
                    }
                }
                cmd += ' AND ';
            }
            cmd += '(';
        }

        // Now, add fields to query the given key
        List<String> searchArray = new List<String>();
        for (String field : fieldArray) {
            if ('ID' == field.trim().toUpperCase()) {
                continue;
            }
            searchArray.add(field + ' LIKE :key');
        }
        cmd += String.join(searchArray, ' OR ');
        
        if (constraintArray.size() > 0) {
            cmd += ')';
        }
        
        Integer lmt = 10; // -1 for no limit
        if (lmt > -1) {
            cmd += ' LIMIT ' + lmt;
        }

         System.debug('constraintBindMap: ' + constraintBindMap);
         System.debug('search: ' + cmd);
        string querySatized = String.escapeSingleQuotes(cmd);
         system.debug('**querySatized**'+querySatized);
        List<Account> accountList =  Database.queryWithBinds(cmd, constraintBindMap, accesslevel.SYSTEM_MODE);
        // system.debug('**accountList**'+accountList);
        return accountList;
    }

    @AuraEnabled
    //52349 - security changes
    public static List<sObject> getPrepaidCredits(Id accountID) {
    accountID = String.escapeSingleQuotes(accountID);

    if(String.isNotBlank(accountID)){
        List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
        if(accCheck.size() == 0 && !Schema.sObjectType.Contact.isAccessible()){
            throw new AuraHandledException('Insufficient Permission.');
        }
    }

        List<CPC_Prepaid_Credit__c> prepaidCredits = [
            SELECT Name, Account__r.Name, CPC_Status__c, CPC_Expiration_Date__c, CPC_Amount_Remaining__c,
            CurrencyIsoCode, CPC_Prepaid_Program__r.CPC_Program_Short_Name_EXT_ID__c, Source__c
            FROM CPC_Prepaid_Credit__c
            WHERE Account__r.ID = :accountID AND CPC_Status__c = 'Active' AND CPC_Amount_Remaining__c > 0 with user_Mode 
            ORDER BY CPC_Expiration_Date__c ASC  
        ];

        // for (CPC_Prepaid_Credit__c ppc : prepaidCredits) {
        //     System.debug('Prepaid Credit Name: ' + ppc.Name);
        //     System.debug('Prepaid Credit Account Name: ' + ppc.Account__r.Name);
        //     System.debug('Prepaid Credit Expiration Date: ' + ppc.CPC_Expiration_Date__c);
        //     System.debug('Prepaid Credit Account Balance: ' + ppc.CPC_Amount_Remaining__c);
        //     System.debug('Prepaid Credit Currency ISO Code: ' + ppc.CurrencyIsoCode);
        //     System.debug('Prepaid Credit Program Short Name: ' + ppc.CPC_Prepaid_Program__r.CPC_Program_Short_Name_EXT_ID__c);
        // }
        return (List<sObject>)prepaidCredits;
    }

    @AuraEnabled
    //52349
    public static List<sObject> getCustomerContacts(Id accountID) {

    accountID = String.escapeSingleQuotes(accountID);
        
    if(String.isNotBlank(accountID)){
        List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
        if(accCheck.size() == 0 && !Schema.sObjectType.Contact.isAccessible()){
           throw new AuraHandledException('Insufficient Permission.');
        }
    }

        // NOTE: accountID passed here has already been filterred as 'Prepaid_Credit_Account_Type'
        List<Contact> customerContacts = [
            SELECT Name
            FROM Contact
            WHERE AccountId = :accountID AND Inactive__c = False
            
        ];
        // for (Contact con : customerContacts) {
        //     System.debug('Customer Name: ' + con.Name);
        // }
        return (List<sObject>)customerContacts;
    }

    @AuraEnabled
    public static List<Account> getSubAccounts(List<Id> subAccountIdList, String sourceDatabase ) {
        try {
            List<Account> subAccounts = [
                SELECT Id,
                Name,
                AccountNumber,
                Account_Classification_TSYS__c,
                BillingAddress,
                Credit_Limit_CAFI_TSYS__c,
                Aggregate_Available_Credit_TSYS__c,
                Product_Type_TSYS__c,
                SOURCE__c, 
                Parent.Name, Parent.AccountNumber, Parent.Account_Classification_TSYS__c, Parent.BillingAddress, Parent.Credit_Limit_CAFI_TSYS__c, Parent.Aggregate_Available_Credit_TSYS__c, Parent.Product_Type_TSYS__c, Parent.SOURCE__c, 
                (SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c, BillingAddress, Credit_Limit_CAFI_TSYS__c, Aggregate_Available_Credit_TSYS__c, Product_Type_TSYS__c, SOURCE__c FROM ChildAccounts)
                FROM Account
                WHERE Id IN :subAccountIdList
                AND SOURCE__c = :sourceDatabase
                AND RecordType.Name = 'Commercial Account Type'
                AND Account_Classification_TSYS__c =: API_POS_Constants.SUB_ACCOUNT
                AND Product_Type_TSYS__c IN ('Statement Bill', 'Invoice Bill')
                //52349
                WITH USER_MODE
            ];
            return subAccounts;
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /* *32625 */
    @AuraEnabled
    /**
     * This method fetches the POS actions for a Selected dealer location in MCF POS UI.
     * 
     * @param selectedDealerLocation The dealer location for which POS actions are to be fetched.
     * @return A list of POS actions for the Selected dealer location in MCF POS UI.
     */
    public static List<String> getPOSActions(String selectedDealerLocation) {
        List<String> posActions;
        try {
            // Create an instance of GC_CPC_POS_AuthInputController to access its methods.
            GC_CPC_POS_AuthInputController authInputController = new GC_CPC_POS_AuthInputController();
            POS_Dealer_Locations__c selectedLocation = authInputController.getDealerLocationsController().getDealerLocation(selectedDealerLocation);
            //Check if the selected location is not null and it has POS actions.
            if(selectedLocation != null && selectedLocation.POS_Actions__c != null) {
                posActions = new List<String>();
                if(selectedLocation.POS_Actions__c.containsIgnoreCase(';')){
                    posActions = selectedLocation.POS_Actions__c.split(';');
                } else {
                    posActions.add(selectedLocation.POS_Actions__c);
                }
            }
            //Return the list of POS actions.
            return posActions;
        } catch(Exception e) {
            //handle any unexpected errors and provide a user-friendly error message.
            System.debug('Fetch POS Actions exception: '+e.getMessage() + ' Cause: ' + e.getCause() + ' Stack Trace: '+ e.getStackTraceString());
            throw new AuraHandledException(Label.GP_Unable_to_Process);
        }
    }

    /* START : Added under 49538 */
    /**
     * This method  to get the Credit Available from TSYS api.
     * 
     * @param corpAccNum is corp account number.
     * @return get the Creadit Available.
     */
    @AuraEnabled
    public static DetailedResponse getCreditAvailable(String corpAccNum){
        DetailedResponse resp = new DetailedResponse();
        try {    
            /** This is new implementation, where we calling GC_CA_AccountBalanceHandler.getAccountBalance() */
            List<Account> acc = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber =: corpAccNum WITH USER_MODE LIMIT 1 ];
            if (!acc.isEmpty()) {
                Map<String, Object> paramMap = new Map<String, Object>{
                    'accountNumber' => corpAccNum,
                        'accountCountry' => GC_Utility.currentUserCountry,
                        'scheme' => '',
                        'panEncryption' => ''
                        };
                            
                            GC_CA_AccountBalanceHandler.AccountBalanceResponse checkRes = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
                
                //Below two lines are used (use only one) to mock the response for block code testing. The first one is for a response with codes and the 2nd one is for a response with null/blank codes.
                //GC_CA_AccountBalanceHandler.AccountBalanceResponse checkRes = mockAccountBalanceResponse(200, '1000', '10000', 'AUD', 'AU', true, 'E', '12', 'B', '05');
                //GC_CA_AccountBalanceHandler.AccountBalanceResponse checkRes = mockAccountBalanceResponse(200, null, '10000', 'AUD', 'AU', true, null, null, null, null);
                
                if(checkRes.statusCode == 200){
                    resp.isSuccess = true;
                    resp.creditAvailable = checkRes.availableCredit;
                    resp.creditLimit = checkRes.creditLimit;
                    resp.accNum = String.valueOf(paramMap.get('accountNumber')).right(4);
                    resp.creditAvailableCurrCode = checkRes.currencyCode;
                    resp.creditLimitCurrCode = checkRes.currencyCode;
                    resp.statusCode = Decimal.valueOf(checkRes.statusCode);
                    List<GC_CA_Web_TSYS_GetAccountStatus.Status> statusList= new List<GC_CA_Web_TSYS_GetAccountStatus.Status>(); //US-81050
                    statusList = checkRes.statuses; //US-81050
                    
                    // US 31814 Start
                    resp.enablePOSTransactions = true; //set this to true initially, will be set to false based on block codes
                    if(checkRes.evaluateBlockCodes == true){
                        POSBlock posBlock = new POSBlock(); //US-81050
                        if(statusList == null || statusList.isEmpty()){ //US-81050 this list will Empty for AU user.
                            posBlock = evaluateBlockCodes(checkRes.countryCode, checkRes.blockCode1, checkRes.blockCode1Priority, checkRes.blockCode2, checkRes.blockCode2Priority);
                        }else{ //US-81050 Starts
                            posBlock=evaluateStatusCodes(statusList,checkRes.countryCode);
                        }  //US-81050 Ends
                        resp.enablePOSTransactions = posBlock.enablePOSTransactions;
                        resp.blockCodeMessageLabel = posBlock.blockCodeMessageLabel;
                    }
                    // US 31814 End
                } else{
                    resp.creditAvailable = null;
                    resp.enablePOSTransactions = true;
                }
            } else{
                resp.creditAvailable = null;
            }
        } catch (Exception e) {
            resp.creditAvailable = null;
            resp.isSuccess = false;
            resp.enablePOSTransactions = true;
        }
        
        return resp;
    }
    /* END : Added under 49538 */
    /* START : Added under 43293 */
    /**
     * This is in use to get individual account info from TSYS call
     * @param - 16 digit account number entererd by user from same day sale modal
     * @return - Id account exist in TSYS then return account info 
     */
    @AuraEnabled
    public static DetailedResponse getCredit(String token){
        DetailedResponse resp = new DetailedResponse();
        try{
            //US 91683 - Added isSameDaySale and token parameters to this param map. Instead of passing the account number and country,
            //we now pass just the token to GC_CA_AccountBalanceHandler and decrypt it there to make it more secure so that GC_CA_AccountBalanceHandler can't
            //be brute forced with account numbers until a real one is found in the callout. Now attackers would need an encrypted token for SDS which is much
            //harder to attain. For non SDS scenarios, we still do an Account query with user mode to make sure the user has access to the account.
            Map<String, Object> paramMap = new Map<String, Object>{
                'accountNumber' => null,
                'accountCountry' => null,
                'scheme' => '',
                'panEncryption' => '',
                'isSameDaySale' => true,
                'token' => token
            };

            GC_CA_AccountBalanceHandler.AccountBalanceResponse accountBalanceResponse = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
           
            if(accountBalanceResponse.statusCode == 200){
                resp.isSuccess = true;
                resp.creditAvailable = accountBalanceResponse.availableCredit;
                resp.creditLimit = accountBalanceResponse.creditLimit;
                resp.accNum = String.valueOf(paramMap.get('accountNumber')).right(4);
                resp.creditAvailableCurrCode = accountBalanceResponse.currencyCode;
                resp.creditLimitCurrCode = accountBalanceResponse.currencyCode;
                resp.statusCode = Decimal.valueOf(accountBalanceResponse.statusCode);
            } else{
                resp.isSuccess = false;
                resp.creditAvailable = null;
            }
        } catch( Exception e){
            //System.debug('get credit error: ' + e.getMessage() + ' stack trace: ' + e.getStackTraceString());
            resp.isSuccess = false;
            resp.creditAvailable = null;
            // resp.creditAvailable = 'Get Available Balance error for: ' + cardNumber + ' \n ';
            // System.debug('Encountered an error with this card number \n ');
        }
        return resp;
    }
    
    @AuraEnabled(cacheable=true)
    public static GC_CA_Country_API_Configuration__mdt getCountryAPIConfig(String countryName) {
        GC_CA_Country_API_Configuration__mdt obj  = [SELECT Id, DeveloperName, API_Service_Name__c, Database_Source__c FROM GC_CA_Country_API_Configuration__mdt WHERE DeveloperName =:countryName WITH USER_MODE LIMIT 1]; 
        return obj != null ? obj : null;
    }

    //Inner class to return detailed response
    public class DetailedResponse {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public String accNum { get; set; }
        @AuraEnabled public String creditAvailable { get; set; }
        @AuraEnabled public String creditLimit { get; set; }
        @AuraEnabled public String creditAvailableCurrCode { get; set; }
        @AuraEnabled public String creditLimitCurrCode { get; set; }
        @AUraEnabled public Decimal statusCode { get; set; }

        // US 31814 Start
        @AuraEnabled public Boolean enablePOSTransactions { get; set; }
        @AuraEnabled public String blockCodeMessageLabel { get; set; }
        // US 31814 End

        public DetailedResponse() {
        }
    }
    /* START : Added under 43293 */

    // US 31814 Start
    @TestVisible
    private Static POSBlock evaluateBlockCodes(String countryCode, String blockCode1, String blockCode1Priority, String blockCode2, String blockCode2Priority){
        POSBlock posBlock = new POSBlock();
        String highestPriorityBlockCode;
        if(String.isNotBlank(blockCode1Priority) && String.isNotBlank(blockCode2Priority)){
            if(Integer.valueOf(blockCode1Priority) > Integer.valueOf(blockCode2Priority)){
                highestPriorityBlockCode = blockCode1;
            } else if(Integer.valueOf(blockCode2Priority) > Integer.valueOf(blockCode1Priority)){
                highestPriorityBlockCode = blockCode2;
            }  
        } else if(String.isNotBlank(blockCode1Priority) && String.isBlank(blockCode2Priority)){
            highestPriorityBlockCode = blockCode1;
        } else if(String.isBlank(blockCode1Priority) && String.isNotBlank(blockCode2Priority)){
            highestPriorityBlockCode = blockCode2;
        } 

        if(String.isNotBlank(highestPriorityBlockCode)){
            String developerName = highestPriorityBlockCode + '_' + countryCode;
            GC_CA_Country_Account_Block_Code_Config__mdt blockCodeConfig = GC_CA_Country_Account_Block_Code_Config__mdt.getInstance(developerName);
            if(blockCodeConfig != null){
                posBlock.enablePOSTransactions = blockCodeConfig.Enable_POS_Transactions__c;
                posBlock.blockCodeMessageLabel = blockCodeConfig.Message_Label_to_Use__c;
            } else{
                posBlock.enablePOSTransactions = true; //Sets this to true if we don't have a block code configuration for this block code, just to be safe
            }
        } else{
            posBlock.enablePOSTransactions = true; //Set to true if the callout returns null or blank block codes
        }
        return posBlock;
    }

    @TestVisible
    private class POSBlock {
        @TestVisible
        private Boolean enablePOSTransactions { get; set; }

        @TestVisible
        private String blockCodeMessageLabel { get; set; }
    }

    //US-81050 Starts
    //@description: This Method takes statusList and sort the status based on the Priority and provides the highest Priority status from the list of status.
    @TestVisible
    private static POSBlock  evaluateStatusCodes(List<GC_CA_Web_TSYS_GetAccountStatus.Status> statusList, String countryCode){
        POSBlock posBlock = new POSBlock();
        Map<String,String> statusCodeRankMap= new Map<String,String>();
        List<GC_CA_Country_Account_Block_Code_Config__mdt> countryStatusCodes=[select Id, DeveloperName,Priority__c, MasterLabel, Language, NamespacePrefix, Label, QualifiedApiName, SystemModstamp, Country_API_Configuration__c, Enable_POS_Transactions__c, Message_Label_to_Use__c from GC_CA_Country_Account_Block_Code_Config__mdt where Country_API_Configuration__r.DeveloperName =:countryCode with USER_MODE];
        for(GC_CA_Country_Account_Block_Code_Config__mdt code:countryStatusCodes ) {
            statusCodeRankMap.put(code.DeveloperName,code.Priority__c); 
        }
        String highestRankStatusCode=null;
        Integer currentHighestRank =null;
        for(GC_CA_Web_TSYS_GetAccountStatus.Status  statusCode: statusList){
            String code=statusCode.code+'_'+countryCode;
            
            if(statusCodeRankMap.containsKey(code)){
                Integer statusrank = Integer.valueOf(statusCodeRankMap.get(code));
                if(currentHighestRank == null || statusrank < currentHighestRank){
                    currentHighestRank =statusrank;
                    highestRankStatusCode=code;
                }
            }
        }
        if(String.isNotBlank(highestRankStatusCode)){
            GC_CA_Country_Account_Block_Code_Config__mdt blockCodeConfig = GC_CA_Country_Account_Block_Code_Config__mdt.getInstance(highestRankStatusCode);
            if(blockCodeConfig != null){
                posBlock.enablePOSTransactions = blockCodeConfig.Enable_POS_Transactions__c;
                posBlock.blockCodeMessageLabel = blockCodeConfig.Message_Label_to_Use__c;
             } 
        } else{
            posBlock.enablePOSTransactions= true;  //91345 - if the highestRankStatusCode is 'BLANK' then the POS Transaction should be enabled.
        }   
        return posBlock;
        
    }
        //US-81050 Ends

    //Only needed for testing, can remove once AU goes live
    // private Static GC_CA_AccountBalanceHandler.AccountBalanceResponse mockAccountBalanceResponse(Integer statusCode, String availableCredit, String creditLimit, String currencyCode, String countryCode, Boolean evaluateBlockCodes, String blockCode1, String blockCode1Priority, String blockCode2, String blockCode2Priority){
    //     GC_CA_AccountBalanceHandler.AccountBalanceResponse accountBalanceResponse = new GC_CA_AccountBalanceHandler.AccountBalanceResponse();
    //     accountBalanceResponse.statusCode = statusCode;
    //     accountBalanceResponse.isSuccess = true;
    //     accountBalanceResponse.availableCredit = availableCredit;
    //     accountBalanceResponse.creditLimit = creditLimit;
    //     accountBalanceResponse.currencyCode = currencyCode;
    //     accountBalanceResponse.countryCode = countryCode;
    //     accountBalanceResponse.evaluateBlockCodes = evaluateBlockCodes;
    //     accountBalanceResponse.blockCode1 = blockCode1;
    //     accountBalanceResponse.blockCode1Priority = blockCode1Priority;
    //     accountBalanceResponse.blockCode2 = blockCode2;
    //     accountBalanceResponse.blockCode2Priority = blockCode2Priority;
    //     return accountBalanceResponse;
    // }
    // US 31814 End
}