/**
 * @File Name : GC_LMP_AutoSweepBatch.cls
 * @Description : A daily scheduled batch job to automatically redeem (sweep) loyalty points for eligible members into monthly Cat Credits. It handles matching loyalty accounts to prepaid credit accounts, burning points via an API callout, and then creating or updating the corresponding Cat Credit records.
 * @Author : 
 * @Last Modified By : Sakshi Sayre (Perficient)
 * @Last Modified On : 16 Jan 2026
 * @Modification Log : Removed the CPC Creation, Points Debit, Journal Creation When No CPC Matched Found
 *==============================================================================
 * Ver | Date | Author | Modification
 *==============================================================================
 * 1.0 | Sep 19, 2025 |      					  | Initial Version
 * 1.1 | Jan 16, 2026 | Sakshi Sayre (Perficient) | Removed the CPC Creation, Points Debit, Journal Creation When No CPC Matched Found
 *==============================================================================
 */
 
public with sharing class GC_LMP_AutoSweepBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {

    public GC_LMP_AutoSweepBatch(){
        //required empty constructor for Execute Anonymous & Batch invocation
    }
    // Use constants for strings and developer names to avoid magic strings and improve maintainability.
    private static final String PREPAID_CREDIT_RT_DEV_NAME = 'Prepaid_Credit_Account_Type';
    private static final String COMMERCIAL_ACC_RT_DEV_NAME = 'Commercial_Account_Type';
    private static final String CREDIT_TYPE_REWARDS = 'Rewards';
    private static final String CREDIT_STATUS_ACTIVE = 'Active';
    private static final String CREDIT_SOURCE = '_CPC';
    private static final String TYPE_REDEMPTION = 'Redemption';
    private static final String TXN_SOURCE_LOYALTY = 'Loyalty Rewards';
    private static final String LOYALTY_PROGRAM_NAME = '/' + EncodingUtil.urlEncode('Cat Vantage Rewards', 'UTF-8');
    private static final String LMP_PROGRAM_PROCESS_NAME_CRED = 'callout:LMP_ProgramProcess_API';
    private static final String PROCESS_NAME = 'RedemptionProcess';
    private static final String STATUS_PENDING = 'Pending';
    private static final String TXN_TYPE_INITIAL_AMT = 'INITIAL_AMT_ISSUED';
    private static final String TXN_TYPE_ADD_AMT = 'ADD_AMT_ISSUED';
    private static final String STATUS_C_SEND = 'Certificate Send';
    
    // Static variables to cache data for the entire batch job execution, reducing redundant queries.
    private static final String CPC_RECORD_TYPE_ID;
    private static final Map<String, GC_RR_Countries_Config__mdt> COUNTRY_CONFIG_MAP = new Map<String, GC_RR_Countries_Config__mdt>();

    // Static initializer block runs once when the class is loaded, And A single query for the entire transaction.
    static {
        CPC_RECORD_TYPE_ID = AdminUtility.getAccountRecordTypeId(PREPAID_CREDIT_RT_DEV_NAME);
        for (GC_RR_Countries_Config__mdt config : [SELECT MasterLabel, Country__c, Program_Id__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE]) {
            COUNTRY_CONFIG_MAP.put(config.Country__c, config);
        }
    }

    private final String cycleName;
    // Stateful member for tracking errors across all batch chunks
    public List<String> errorMessages = new List<String>();

    /**
     * @description Constructor that accepts the cycle name to process.
     * @param cycleName The 'AutoSweep_Intl_Cycle__c' value from country config metadata.
     */
    public GC_LMP_AutoSweepBatch(String cycleName) {
        this.cycleName = cycleName;
    }

    /**
     * @description Gathers LoyaltyMemberCurrency records for members with points to be swept.
     * @param BC The BatchableContext.
     * @return A QueryLocator for the records to be processed.
     */
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> sources = new Set<String>();
        // Query for enabled country sources based on the provided cycle name.
        for(GC_RR_Countries_Config__mdt sourceMdt : [
            SELECT Loyalty_Source_Value__c 
            FROM GC_RR_Countries_Config__mdt 
            WHERE AutoSweep_Intl_Cycle__c = :cycleName 
              AND Loyalty_Source_Value__c != null 
              AND IsIntlCountry__c = true
              AND CVR_2_0_Enabled__c = true WITH USER_MODE
        ]) {
            sources.add(sourceMdt.Loyalty_Source_Value__c);
        }

        if (!Test.isRunningTest()) {
            return Database.getQueryLocator([
                SELECT Id, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId, 
                    LoyaltyMember.Account.RR_CCID__c, LoyaltyMember.source__c, 
                    LoyaltyMember.Account.Name, LoyaltyMember.CurrencyIsoCode 
                FROM LoyaltyMemberCurrency 
                WHERE PointsBalance > 0 AND LoyaltyMember.source__c IN :sources 
                AND Name = 'Points'
                AND LoyaltyMember.Account.RR_Allow_Statement_Credit__c = false
                AND LoyaltyMember.Account.RR_Loyalty_Account_Status__c = 'Active' 
                AND LoyaltyMember.Account.GC_CA_ManagedAccount__c = false
                WITH USER_MODE
            ]);
        } else {
            return Database.getQueryLocator([
                SELECT Id, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId, 
                    LoyaltyMember.Account.RR_CCID__c, LoyaltyMember.source__c, 
                    LoyaltyMember.Account.Name, LoyaltyMember.CurrencyIsoCode 
                FROM LoyaltyMemberCurrency 
                WHERE Name = 'Points'
                AND LoyaltyMember.Account.RR_Allow_Statement_Credit__c = false
                AND LoyaltyMember.Account.RR_Loyalty_Account_Status__c = 'Active' 
                AND LoyaltyMember.Account.GC_CA_ManagedAccount__c = false
                WITH USER_MODE
            ]);
        }
    }

    /**
     * @description Processes each chunk of LoyaltyMemberCurrency records.
     * @param BC The BatchableContext.
     * @param scope The list of records for the current chunk.
     */
    public void execute(Database.BatchableContext BC, List<LoyaltyMemberCurrency> scope) {
        // validation: Abort if the required Account Record Type is not found.
        if (String.isBlank(CPC_RECORD_TYPE_ID)) {
            String criticalError = 'Prepaid Credit Account Type Record ID not found. Aborting job.';
            errorMessages.add(criticalError);
            System.abortJob(BC.getJobId());
            return;
        }

        // 1. Prepare data from the current chunk
        Map<Id, LoyaltyMemberCurrency> lmcByLoyaltyAccountId = new Map<Id, LoyaltyMemberCurrency>();
        Set<Id> loyaltyAccountIds = new Set<Id>();
        Set<Id> fullLoyaltyAccountIds = new Set<Id>();
        Set<String> ccids = new Set<String>();
        Map<Id, Id> ltyMemberIdVsAccountId = new Map<Id, Id>();
        List<Id> loyaltyAccountIdsToBlock = new List<Id>();

        for (LoyaltyMemberCurrency lmc : scope) {
            if (lmc.LoyaltyMember?.AccountId != null) {
                fullLoyaltyAccountIds.add(lmc.LoyaltyMember.AccountId);
            }
        }

        if (fullLoyaltyAccountIds.isEmpty()) return; // Nothing to process in this chunk
        
        // Addon - Collecting commercial accounts for block code filtration
        // We may have one or more cat card for the LoyaltyMember
        Id COMM_RECORD_TYPE_ID = AdminUtility.getAccountRecordTypeId(COMMERCIAL_ACC_RT_DEV_NAME);
        
		List<Account> commercialAccounts = [
            SELECT ID, Name, AccountNumber, CCAN__c, Comm_Acct_Num__c, Available_Credit__c, Outstanding_Balance__c, Credit_Limit__c, GC_CA_MCF_Custom_Title__c, Available_Amount__c, RR_Loyalty_Account_ID__c, VIP_Name_TSYS__c, Past_Due_Total__c, Past_Due_TSYS__c,
				Minimum_Payment_Due__c, Minimum_Payment_Date__c, Available_Credit_Comm_Acct__c, Next_Due_Date__c, Previous_Balance__c, SIC_Code__c, Status__c, Legal__c, Fraud__c, Direct_Debit__c, Rewards_Balance__c, Closed_TSYS__c, Credit_Revoked_TSYS__c, Date_Account_Closed__c,
					Product_Type_TSYS__c, Closed_Account_Reason__c, Account_Classification_TSYS__c, Actual_Days_Past_Due_TSYS__c,  Account_Days_Past_Due__c, SOURCE__c, Watch_Reason__c, Bankruptcy_Case_Open__c, Block_Code_1__c, Block_Code_2__c
                    	FROM Account 
            				WHERE RR_Loyalty_Account_ID__c IN :fullLoyaltyAccountIds
                            AND recordTypeId = :AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
                            AND Product_Type_TSYS__c IN ('Invoice Bill', 'Statement Bill')
                            AND Account_Classification_TSYS__c = 'Corporate'
                            WITH USER_MODE // collect all the necessary field so that batch will not error out
        ];

        //Check returned records against block codes
        loyaltyAccountIdsToBlock = commercialAccounts.isEmpty() ? new List<Id>(): checkCatCardBlockCodes(commercialAccounts);

        //Remove blocked Loyalty Accounts from processing
            //Above we now grab the full Set of unique Loyalty IDs from the scope variable
            //Use full Loyalty Ids to grab Commercial Accounts
            //Filter blocked Loyalty Accounts and do not process with !loyaltyAccountIdsToBlock.contains(lmc.LoyaltyMember?.AccountId)
        for (LoyaltyMemberCurrency lmc : scope) {
            if (lmc.LoyaltyMember?.AccountId != null && !loyaltyAccountIdsToBlock.contains(lmc.LoyaltyMember?.AccountId)) {
                loyaltyAccountIds.add(lmc.LoyaltyMember.AccountId);
                lmcByLoyaltyAccountId.put(lmc.LoyaltyMember.AccountId, lmc);
                ltyMemberIdVsAccountId.put(lmc.LoyaltyMember.Id, lmc.LoyaltyMember.AccountId);
                if (String.isNotBlank(lmc.LoyaltyMember.Account?.RR_CCID__c)) {
                    ccids.add(lmc.LoyaltyMember.Account.RR_CCID__c);
                }
            }
        }
        //Rare but we may filter out all remaining Loyalty Accounts
        if (loyaltyAccountIds.isEmpty()) return; // Nothing to process in this chunk

		
        // 2. Match or identify CPC Accounts to be created/linked
        CpcMatchingResult matchingResult = matchCpcAccounts(loyaltyAccountIds, ccids, lmcByLoyaltyAccountId);
        
        // 3. Redeem Points via API callout
        List<TransactionJournal> processedJournals = createTransactionJournals(matchingResult.loyaltyAccountsById, matchingResult.loyaltyIdToCreateJournal, ltyMemberIdVsAccountId, lmcByLoyaltyAccountId);
        if (processedJournals.isEmpty()) {
            errorMessages.add('No successful redemptions were processed in this chunk.');
            return;
        }

        // 4. Perform DML for CPC Accounts (Create/Link)
        handleCpcAccountDml(matchingResult);
        
        // 5. Create/Update CPC Credits and associated Transactions
        Map<Id, Id> finalLoyaltyToCpcIdMap = buildFinalCpcMap(matchingResult);
        processCreditsAndTransactions(processedJournals, finalLoyaltyToCpcIdMap);
    }

    /**
     * @description Logs the final status of the batch job.
     * @param BC The BatchableContext.
     */
    public void finish(Database.BatchableContext BC) {
        if (!errorMessages.isEmpty()) {
            System.debug('GC_LMP_AutoSweepBatch completed with errors: ' + String.join(errorMessages, '\n'));
        } else {
            System.debug('GC_LMP_AutoSweepBatch Batch job completed successfully.');
        }
    }

    // *** Helper Methods ***
    
    /**
     * @description Prepares Transaction Journal records for the API callout and retrieves the results.
     * @param loyaltyAccountsById A map of Loyalty Account ID to the corresponding Account record.
     * @param ltyMemberIdVsAccountId A map of Loyalty Member ID to its Account ID.
     * @param lmcByLoyaltyAccountId A map of Loyalty Account ID to its LoyaltyMemberCurrency record.
     * @return A list of successfully processed TransactionJournal records.
     */
    public List<TransactionJournal> createTransactionJournals(Map<Id, Account> loyaltyAccountsById, Map<Id, Boolean> loyaltyIdToCreateJournal, Map<Id, Id> ltyMemberIdVsAccountId, Map<Id, LoyaltyMemberCurrency> lmcByLoyaltyAccountId){
        List<TransactionJournal> generatedTransactionJournals = new List<TransactionJournal>();
        List<TransactionJournal> processedTransactionJournals = new List<TransactionJournal>();
        List<String> uniqueJournalKeys = new List<String>();
        Boolean transactionJournalSucceed = false;
        //Loop through our Loyalty member Records for prepare API callout body
        for(Id ltyMemId : ltyMemberIdVsAccountId.keySet()){
            Id ltyAccId = ltyMemberIdVsAccountId.get(ltyMemId);
            Account loyaltyAccount = loyaltyAccountsById.get(ltyAccId);
            Boolean createJournal = loyaltyIdToCreateJournal.get(ltyAccId);
            LoyaltyMemberCurrency currentLmc = lmcByLoyaltyAccountId.get(ltyAccId);
            if(loyaltyAccount == null || currentLmc == null || createJournal == false) continue;
            //Generate TransactionJournals to wrap into our callout
            TransactionJournal singleJournalRecord = new TransactionJournal();
            //Activity Date calculation
            DateTime now = DateTime.now();
            Timezone tz = UserInfo.getTimeZone();

            if(tz.getDisplayName() != 'GMT'){
                integer offset = tz.getOffset(now) * -1;
                now = now.addSeconds(offset/1000);
            }
            //Create Transaction Journal record
            singleJournalRecord.CCID__c = loyaltyAccount.RR_CCID__c;
            singleJournalRecord.ActivityDate = now;
            singleJournalRecord.TransactionAmount = currentLmc.PointsBalance;
            singleJournalRecord.Source__c = loyaltyAccount.source__c;
            singleJournalRecord.CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode;
            singleJournalRecord.MemberId = ltyMemId;
            singleJournalRecord.Status = STATUS_PENDING;

            generatedTransactionJournals.add(singleJournalRecord);
            uniqueJournalKeys.add(String.valueOf(singleJournalRecord.CCID__c) + '_' + String.valueOf(singleJournalRecord.ActivityDate).replaceAll('[^0-9]', ''));
        }

        if(!generatedTransactionJournals.isEmpty()){
            transactionJournalSucceed = processRedemptionJournals(generatedTransactionJournals);
        }

        //If the API callout Succeeded-> Loop through and grab unique key
        if(transactionJournalSucceed){
            if (!Test.isRunningTest()) {
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId END
                                                FROM TransactionJournal 
                                                WHERE ExternalTransactionNumber IN :uniqueJournalKeys WITH USER_MODE];
            } else{
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId END
                                                FROM TransactionJournal WITH USER_MODE];
            }
        }
        return processedTransactionJournals;
    }
    
    /**
     * @description Executes the HTTP callout to the Loyalty Management API to process point redemptions.
     * @param transactionRecords A list of TransactionJournal records to be processed.
     * @return A boolean indicating if the callout was successful.
     */
    public static Boolean processRedemptionJournals(List<TransactionJournal> transactionRecords) {
        Map<TransactionJournal, Boolean> transactionJournalResults = new Map<TransactionJournal, Boolean>();
        String requestBody = '';
        try{
            requestBody = wrapRequestBody(transactionRecords);
        } catch(Exception e){
            requestBody = '';
            System.debug('Exception encountered formatting request body');
        }
        String payload =  requestBody;
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();              
        //Sample endpoint
        ///services/data/v{{version}}/connect/loyalty/programs/:loyaltyProgramName/program-processes/:processName
        String endpoint = LMP_PROGRAM_PROCESS_NAME_CRED + LOYALTY_PROGRAM_NAME + '/program-processes/' + PROCESS_NAME;

        request.setEndpoint(endpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        try{
            request.setBody(payload);
        } catch(Exception e){
            System.debug('JSON Exception setting request Body');
        }
        // if(!Test.isRunningTest()){
            response = http.send(request);
        // }
        
        APIResponseWrapper calloutResponse;
        // if(!Test.isRunningTest()){
            calloutResponse = (APIResponseWrapper) JSON.deserialize(response.getBody(), APIResponseWrapper.class);
        // }

        if(calloutResponse != null && calloutResponse.Status != null){
            return Boolean.valueOf(calloutResponse.Status);
        } else {
            return false;
        }
    }
    
    /**
     * @description Serializes the list of TransactionJournal records into a JSON string suitable for the API request body.
     * @param generatedTransactionJournal The list of TransactionJournal records.
     * @return A JSON string representing the request body.
     */
    public static String wrapRequestBody(List<TransactionJournal> generatedTransactionJournal){
        //Wrap and Format the Request Body
        List<ProcessParameters> wrappedBody = new List<ProcessParameters>();
        //Wrap the Transaction Journal into ProcessParameter List
        for(TransactionJournal transJournal : generatedTransactionJournal){
            wrappedTransactionJournal stringTransactionJournal = new wrappedTransactionJournal();
            stringTransactionJournal.ActivityDate = String.valueOf(transJournal.ActivityDate).replace(' ','T') + 'Z'; 
            stringTransactionJournal.InvoiceDate = String.valueOf(transJournal.InvoiceDate);//'2024-10-14';
            stringTransactionJournal.JournalTypeName = TYPE_REDEMPTION;
            stringTransactionJournal.MemberId = String.valueOf(transJournal.MemberId);
            stringTransactionJournal.TransactionAmount = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.customOriginalTransactionAmountC = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.CurrencyIsoCode = String.valueOf(transJournal.CurrencyIsoCode);//'USD';
            stringTransactionJournal.Status = STATUS_PENDING;
            stringTransactionJournal.ExternalTransactionNumber = String.valueOf(transJournal.CCID__c) + '_' + stringTransactionJournal.ActivityDate.replaceAll('[^0-9]', '');
            stringTransactionJournal.customSourceC = transJournal.Source__c;//'Pending';
            stringTransactionJournal.customCCIDC = transJournal.CCID__c;//'Pending';
            Decimal PointsToDebit = transJournal.TransactionAmount;
            ProcessParameters wrappedSingleBody = new ProcessParameters();
            wrappedSingleBody.TransactionJournal = stringTransactionJournal;
            wrappedSingleBody.PointsToDebit = PointsToDebit;
            //Add to Primary Body
            wrappedBody.add(wrappedSingleBody);
        }
        RequestBody newRequest = new RequestBody();
        newRequest.processParameters = wrappedBody;
        //Turn Wrapped Request Body into JSON Format String
        String jsonString = JSON.serialize(newRequest,false);
        //Custom Field variable names should match
        String oldCCIDVariableName = 'customCCIDC';
        String newCCIDVariableName = 'CCID__c';
        String oldSourceVariableName = 'customSourceC';
        String newSourceVariableName = 'Source__c';
        String oldTransVariableName = 'customOriginalTransactionAmountC';
        String newTransVariableName = 'Original_Transaction_Amount__c';
        jsonString = jsonString.replace(oldCCIDVariableName,newCCIDVariableName);
        jsonString = jsonString.replace(oldSourceVariableName,newSourceVariableName);
        jsonString = jsonString.replace(oldTransVariableName,newTransVariableName);
    
        System.debug('Process Parameter Request');
        System.debug(jsonString);
        return jsonString;
    }
    
    /**
     * @description Finds or prepares CPC Account records corresponding to Loyalty Accounts.
     * @param loyaltyAccountIds A set of Loyalty Account IDs.
     * @param ccids A set of CCID strings for matching.
     * @param lmcMap A map of Loyalty Account ID to its LoyaltyMemberCurrency record.
     * @return A CpcMatchingResult wrapper containing lists of accounts to create, link, and maps of existing relationships.
     */
    private CpcMatchingResult matchCpcAccounts(Set<Id> loyaltyAccountIds, Set<String> ccids, Map<Id, LoyaltyMemberCurrency> lmcMap) {
        CpcMatchingResult result = new CpcMatchingResult();
        
        result.loyaltyAccountsById = new Map<Id, Account>([SELECT Id, Name, RR_CCID__c, CurrencyIsoCode, source__c, Dealer_Code_del__c, Dealer_Name__c, DCN__c
                                                            FROM Account 
                                                            WHERE Id IN :loyaltyAccountIds WITH USER_MODE]);

        Map<Id, Account> cpcByLoyaltyId = new Map<Id, Account>();
        Map<String, Account> cpcByCcid = new Map<String, Account>();
        for (Account cpc : [SELECT Id, RR_CCID__c, RR_Loyalty_Account_ID__c, Dealer_Code_del__c 
                            FROM Account 
                            WHERE RecordTypeId = :CPC_RECORD_TYPE_ID 
                            AND (RR_Loyalty_Account_ID__c IN :loyaltyAccountIds OR RR_CCID__c IN :ccids) WITH USER_MODE]) {
            if (cpc.RR_Loyalty_Account_ID__c != null) cpcByLoyaltyId.put(cpc.RR_Loyalty_Account_ID__c, cpc);
            if (cpc.RR_CCID__c != null) cpcByCcid.put(cpc.RR_CCID__c, cpc);
        }

        for (Account loyaltyAcc : result.loyaltyAccountsById.values()) {
            Account matchedCpc = cpcByLoyaltyId.get(loyaltyAcc.Id);

            if (matchedCpc != null) {
                if (matchedCpc.Dealer_Code_del__c == null) {
                    matchedCpc.Dealer_Code_del__c = loyaltyAcc.Dealer_Code_del__c;
                    matchedCpc.Dealer_Name__c = loyaltyAcc.Dealer_Name__c;
                    matchedCpc.DCN__c = loyaltyAcc.DCN__c;
                    result.accountsToLink.add(matchedCpc);
                }
                result.loyaltyIdToExistingCpcId.put(loyaltyAcc.Id, matchedCpc.Id);
            } else if (loyaltyAcc.RR_CCID__c != null && cpcByCcid.containsKey(loyaltyAcc.RR_CCID__c)) {
                matchedCpc = cpcByCcid.get(loyaltyAcc.RR_CCID__c);
                if (matchedCpc.RR_Loyalty_Account_ID__c == null) {
                    matchedCpc.RR_Loyalty_Account_ID__c = loyaltyAcc.Id;
                }
                if (matchedCpc.Dealer_Code_del__c == null) {
                    matchedCpc.Dealer_Code_del__c = loyaltyAcc.Dealer_Code_del__c;
                    matchedCpc.Dealer_Name__c = loyaltyAcc.Dealer_Name__c;
                    matchedCpc.DCN__c = loyaltyAcc.DCN__c;
                }
                result.accountsToLink.add(matchedCpc);
                result.loyaltyIdToExistingCpcId.put(loyaltyAcc.Id, matchedCpc.Id);
            } else {
				result.loyaltyIdToCreateJournal.put(loyaltyAcc.Id, false);
            }
        }
        return result;
    }

    /**
     * @description Handles the DML operations for creating and linking CPC Accounts.
     * @param result The CpcMatchingResult containing accounts to process.
     */
    private void handleCpcAccountDml(CpcMatchingResult result) {
        /*if (!result.accountsToCreate.isEmpty()) {
            Database.SaveResult[] createResults = Database.insert(result.accountsToCreate, false);
            for (Integer i = 0; i < createResults.size(); i++) {
                Database.SaveResult sr = createResults[i];
                Account originalAccount = result.accountsToCreate[i];
                if (sr.isSuccess()) {
                    result.newlyCreatedCpcMap.put(originalAccount.RR_Loyalty_Account_ID__c, sr.getId());
                } else {
                    logErrors('CPC Account creation', originalAccount.Name, sr.getErrors());
                }
            }
        }*/

        if (!result.accountsToLink.isEmpty()) {
            Map<Id, Account> uniqueAccountsToLink = new Map<Id, Account>(result.accountsToLink);
            Database.SaveResult[] updateResults = Database.update(uniqueAccountsToLink.values(), false);
            for (Integer i = 0; i < updateResults.size(); i++) {
                if (!updateResults[i].isSuccess()) {
                    logErrors('CPC Account linking', result.accountsToLink[i].Id, updateResults[i].getErrors());
                }
            }
        }
    }
    
    /**
     * @description Combines all matched and newly created CPC Account mappings into a single map.
     * @param result The CpcMatchingResult after DML operations.
     * @return A map of Loyalty Account ID to its final corresponding CPC Account ID.
     */
    private Map<Id, Id> buildFinalCpcMap(CpcMatchingResult result) {
        Map<Id, Id> finalMap = new Map<Id, Id>();
        finalMap.putAll(result.loyaltyIdToExistingCpcId);
        //finalMap.putAll(result.newlyCreatedCpcMap);
        return finalMap;
    }
    
    /**
     * @description Processes the successful redemption journals to create or update Cat Credits and create transaction records.
     * @param journals The list of successfully processed TransactionJournal records.
     * @param loyaltyToCpcIdMap A map of Loyalty Account ID to its final CPC Account ID.
     */
    private void processCreditsAndTransactions(List<TransactionJournal> journals, Map<Id, Id> loyaltyToCpcIdMap) {
        Set<Id> cpcAccountIds = new Set<Id>(loyaltyToCpcIdMap.values());
        if (cpcAccountIds.isEmpty()) return;
        
        Map<Id, Account> cpcAccountsById = new Map<Id, Account>([
            SELECT Id, Name, AccountNumber, SOURCE__c, CurrencyIsoCode, Dealer_Code_del__c
            FROM Account WHERE Id IN :cpcAccountIds WITH USER_MODE
        ]);

        Set<String> dealerCodes = new Set<String>();
        for(Account acc : cpcAccountsById.values()){
            if(String.isNotBlank(acc.Dealer_Code_del__c)){
                dealerCodes.add(acc.Dealer_Code_del__c);
            }
        }

        Map<String, Id> dealerLocationMap = new Map<String, Id>();
        if(!dealerCodes.isEmpty()){
            for(Dealer_Location__c loc : [
                SELECT Id, Name FROM Dealer_Location__c 
                WHERE Name IN :dealerCodes AND Active__c = true WITH USER_MODE
            ]){
                dealerLocationMap.put(loc.Name, loc.Id);
            }
        }
		String current_CREDIT_SOURCE = Journals[0].SOURCE__c.left(2) + CREDIT_SOURCE;
        Map<Id, CPC_Prepaid_Credit__c> existingCredits = new Map<Id, CPC_Prepaid_Credit__c>();
        for (CPC_Prepaid_Credit__c credit : [
            SELECT Id, CPC_Amount_Issued__c, Account__c, CurrencyIsoCode 
            FROM CPC_Prepaid_Credit__c 
            WHERE Account__c IN :cpcAccountIds 
            AND CreatedDate = THIS_MONTH 
            AND CPC_Status__c = :CREDIT_STATUS_ACTIVE 
            AND CPC_Credit_Type__c = :CREDIT_TYPE_REWARDS 
            AND Source__c = :current_CREDIT_SOURCE 
            AND CPC_Expiration_Date__c > NEXT_N_WEEKS:1 
            WITH USER_MODE
        ]) {
            existingCredits.put(credit.Account__c, credit);
        }

        List<CPC_Prepaid_Credit__c> creditsToCreate = new List<CPC_Prepaid_Credit__c>();
        List<CPC_Prepaid_Credit__c> creditsToUpdate = new List<CPC_Prepaid_Credit__c>();
        List<CPC_Prepaid_Credit_Transaction__c> transactionsToCreate = new List<CPC_Prepaid_Credit_Transaction__c>();
        Map<Id, CPC_Prepaid_Credit__c> finalCreditsMap = new Map<Id, CPC_Prepaid_Credit__c>();
        Map<Id, TransactionJournal> journalByCpcIdMap = new Map<Id, TransactionJournal>();

        for (TransactionJournal journal : journals) {
            Id loyaltyAccountId = journal.Member.AccountId;
            if (loyaltyAccountId == null) continue;

            Id cpcAccountId = loyaltyToCpcIdMap.get(loyaltyAccountId);
            if (cpcAccountId == null) continue; // Skip if no CPC account was found or created
            
            journalByCpcIdMap.put(cpcAccountId, journal);
            
            if (existingCredits.containsKey(cpcAccountId)) {
                CPC_Prepaid_Credit__c existingCredit = existingCredits.get(cpcAccountId);
                existingCredit.CPC_Amount_Issued__c += journal.TransactionAmount;
                creditsToUpdate.add(existingCredit);
                finalCreditsMap.put(existingCredit.Id, existingCredit);
            } else {
                String countryCode = journal.Source__c?.left(2);
                GC_RR_Countries_Config__mdt countryConfig = (countryCode != null) ? COUNTRY_CONFIG_MAP.get(countryCode) : null;

                Account parentCpcAccount = cpcAccountsById.get(cpcAccountId);
                String dealerCode = parentCpcAccount?.Dealer_Code_del__c;
                Id dealerLocationId = String.isNotBlank(dealerCode) ? dealerLocationMap.get(dealerCode) : null;
				
                //String current_CREDIT_SOURCE = parentCpcAccount.Source__c;
                creditsToCreate.add(new CPC_Prepaid_Credit__c(
                    Account__c = cpcAccountId,
                    CurrencyIsoCode = journal.CurrencyIsoCode,
                    CPC_Effective_Start_Date__c = System.today(),
                    CPC_Prepaid_Program__c = !Test.isRunningTest() ? countryConfig?.Program_Id__c : [SELECT Id FROM CPC_Prepaid_Program__c WHERE Name = 'Test Program For Auto Sweep' WITH USER_MODE LIMIT 1]?.Id,
                    CPC_Amount_Issued__c = journal.TransactionAmount,
                    CPC_Expiration_Date__c = System.today().addYears(2),
                    CPC_Status__c = CREDIT_STATUS_ACTIVE,
                    CPC_Email_Certificate_Status__c = STATUS_C_SEND,
                    CPC_Credit_Type__c = CREDIT_TYPE_REWARDS,
                    Source__c = current_CREDIT_SOURCE,
                    Dealer_Location_Code__c = dealerLocationId
                ));
            }
        }
        
        // Final DML operations
        try {
            List<CPC_Prepaid_Credit__c> creditsToUpsert = new List<CPC_Prepaid_Credit__c>();
            creditsToUpsert.addAll(creditsToUpdate);
            creditsToUpsert.addAll(creditsToCreate);

            if (!creditsToUpsert.isEmpty()) {
                Database.UpsertResult[] upsertResults = Database.upsert(creditsToUpsert, false);

                for(Integer i = 0; i < upsertResults.size(); i++) {
                    if(upsertResults[i].isSuccess()){
                        // Get the record that was processed
                        CPC_Prepaid_Credit__c upsertedCredit = creditsToUpsert[i];
                        
                        // If it a new record, get its new ID from the result
                        if(upsertResults[i].isCreated()){
                            upsertedCredit.Id = upsertResults[i].getId();
                        }
                        finalCreditsMap.put(upsertedCredit.Id, upsertedCredit);
                    }
                }
            }

            // Create and Insert Dummy POS Order records
            List<CPC_Prepaid_Credit_POS_Order__c> posOrdersToCreate = new List<CPC_Prepaid_Credit_POS_Order__c>();
            Map<Id, CPC_Prepaid_Credit_POS_Order__c> posOrderByCpcAccountId = new Map<Id, CPC_Prepaid_Credit_POS_Order__c>();

            for (CPC_Prepaid_Credit__c parentCredit : finalCreditsMap.values()) {
                Account cpcAccount = cpcAccountsById.get(parentCredit.Account__c);
                if (cpcAccount != null) {
                    CPC_Prepaid_Credit_POS_Order__c newPosOrder = new CPC_Prepaid_Credit_POS_Order__c(
                        Account__c = cpcAccount.Id,
                        Source__c = cpcAccount.SOURCE__c,
                        CPC_Transacting_Account_Number__c = cpcAccount.AccountNumber,
                        CPC_Transacting_Account_Name__c = cpcAccount.Name,
                        CurrencyIsoCode = cpcAccount.CurrencyIsoCode
                    );
                    posOrdersToCreate.add(newPosOrder);
                    posOrderByCpcAccountId.put(cpcAccount.Id, newPosOrder);
                }
            }
            
            if (!posOrdersToCreate.isEmpty()) {
                insert as user posOrdersToCreate;
            }

            // Create all child transaction records
            for(Id cpcCreditId : finalCreditsMap.keySet()) {
                CPC_Prepaid_Credit__c parentCredit = finalCreditsMap.get(cpcCreditId);
                Id cpcAccountId = parentCredit.Account__c;
                TransactionJournal journal = journalByCpcIdMap.get(cpcAccountId);
                Account cpcAccount = cpcAccountsById.get(cpcAccountId);
                CPC_Prepaid_Credit_POS_Order__c posOrder = posOrderByCpcAccountId.get(cpcAccountId);

                if(journal != null) {
                    transactionsToCreate.add(new CPC_Prepaid_Credit_Transaction__c(
                        CPC_Prepaid_Credit__c = cpcCreditId,
                        CPC_Prepaid_Credit_POS_Order__c = posOrder.Id,
                        CPC_Transaction_Journal_ID__c = journal.Id,
                        CPC_Transacting_Account_Name__c = cpcAccount.Name,
                        CPC_Transacting_Account_Number__c = cpcAccount.AccountNumber,
                        Source__c = cpcAccount.Source__c,
                        CPC_Transaction_Type__c = existingCredits.containsKey(cpcAccountId) ? TXN_TYPE_ADD_AMT : TXN_TYPE_INITIAL_AMT,
                        CPC_Transaction_Date__c = System.today(),
                        CPC_Transaction_Amount__c = journal.TransactionAmount,
                        CPC_Prepaid_Credit_Balance_Remaining__c = parentCredit.CPC_Amount_Issued__c,
                        CurrencyIsoCode = parentCredit.CurrencyIsoCode
                    ));
                }
            }

            if (!transactionsToCreate.isEmpty()) {
                insert as user transactionsToCreate;
            }
        } catch (DmlException e) {
            errorMessages.add('Error during Credit/Transaction DML. Message: ' + e.getMessage());
        }
    }
    
    /**
     * @description Factory method to construct a new CPC Account sObject.
     * @param lmc The LoyaltyMemberCurrency record.
     * @param loyaltyAcc The corresponding Loyalty Account record.
     * @return A new Account sObject ready for insertion.
     *//*
    private Account createCpcAccount(LoyaltyMemberCurrency lmc, Account loyaltyAcc) {
        String countryCode = lmc.LoyaltyMember.Source__c?.left(2);
        if (countryCode == null) return null;

        GC_RR_Countries_Config__mdt countryConfig = COUNTRY_CONFIG_MAP.get(countryCode);
        if (countryConfig == null) {
            errorMessages.add('Warning: No country metadata found for code: ' + countryCode + ' for Loyalty Account ' + loyaltyAcc.Id);
            return null;
        }

        return new Account(
            Name = loyaltyAcc.Name, 
            CurrencyIsoCode = lmc.LoyaltyMember.CurrencyIsoCode,
            Country__c = countryCode, 
            Account_Country__c = countryCode, 
            RecordTypeId = CPC_RECORD_TYPE_ID,
            GC_Record_Type__c = PREPAID_CREDIT_RT_DEV_NAME, 
            SOURCE__c = countryCode + '_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcc.Id, 
            RR_CCID__c = loyaltyAcc.RR_CCID__c,
            Program_Name__c = countryConfig.MasterLabel,
            Dealer_Code_del__c = loyaltyAcc.Dealer_Code_del__c,
            Dealer_Name__c = loyaltyAcc.Dealer_Name__c,
            DCN__c = loyaltyAcc.DCN__c
        );
    }*/

    /**
     * @description Filtering method to check related Commercial Accounts against Metadata Block Codes.
     * @param catCardAccountData The full list of related Commercial Accounts.
     * @return List of Loyalty Account Ids to block
     */
    private static List<Id> checkCatCardBlockCodes(List<Account>  catCardAccountData){
        Boolean blockRedemption = false;
        //Source of multiple Cat Cards will always be the same, cannot have TSYS_US + TSYS_CA sources combined
        String catCardSourceCountry = catCardAccountData[0].Source__c.right(2);
        //Grab Metadata Configs for block codes and map to Cat Card field names
        List<GC_RR_Countries_Config__mdt> countryConfigRecord = [Select ID, Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: catCardSourceCountry WITH USER_MODE LIMIT 1];
        List<GC_RR_Redeem_CatCard_BlockCode__mdt> fieldFilterRecords = [Select ID, GC_RR_Field_API_Name__c, GC_RR_Data_Type__c, GC_RR_Validation_Type__c,GC_RR_Validation_Value__c, GC_RR_Countries_Config__c From GC_RR_Redeem_CatCard_BlockCode__mdt WHERE GC_RR_Countries_Config__c  = : countryConfigRecord[0].Id WITH USER_MODE];
        if (countryConfigRecord.isEmpty()){
            system.debug('! No country config record found for country: ' + catCardSourceCountry);
            return new List<Id>(); //Prevents INVALID CROSS REFERENCE ID
        }
        // ====================== NEW LOGIC REQUIRED FOR 80841 =========================

		// If the country doesn’t have metadata, avoid batch failure
        if (fieldFilterRecords.isEmpty()) {
        return new List<Id>(); // return empty set → batch continues normally
        }
        
        // Ensure we do not accidentally use AU block codes for MX runs
        // catCardSourceCountry is taken from Account.Source__c (e.g., US, AU, MX)
        for (Integer i = fieldFilterRecords.size() - 1; i >= 0; i--) {
        if (fieldFilterRecords[i].GC_RR_Countries_Config__c != countryConfigRecord[0].Id) {
        fieldFilterRecords.remove(i);
        }
        }
        
        // Again protect the batch from failure if filtered list becomes empty
        if (fieldFilterRecords.isEmpty()) {
        return new List<Id>();
        }
        
        // ============================================================================

        Map <String, GC_RR_Redeem_CatCard_BlockCode__mdt> fieldFilterMap = new Map <String, GC_RR_Redeem_CatCard_BlockCode__mdt>();
        List<Id> loyaltyIdsToBlock = new List<Id>();
        //Get Mapping of Account fields
        Map <String, Schema.SObjectField> fieldDescribeMap = Schema.getGlobalDescribe().get('Account').getDescribe().fields.getMap();


        for(GC_RR_Redeem_CatCard_BlockCode__mdt customMetadataRecord : fieldFilterRecords){
            fieldFilterMap.put(customMetadataRecord.GC_RR_Field_API_Name__c, customMetadataRecord);
        }

        //Loop through Cat Cards and check against metadata retrieved earlier
        for(Account catCard :catCardAccountData){
            Boolean blockedRedemption = false;
            Account account = catCard;
            
            for(String fieldApiName : fieldFilterMap.keySet()){
                if(account.get(fieldApiName) != null && fieldDescribeMap.containsKey(fieldApiName)){
                    String recordValue = String.valueOf(account.get(fieldApiName));
                    
                    GC_RR_Redeem_CatCard_BlockCode__mdt fieldFilteringMetadata = fieldFilterMap.get(fieldApiName);

                    //We now have custom metadata defined filtering and a record mapping to filter against
                    if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Text'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Contains'){
    						String valuesStr = String.isNotBlank(fieldFilteringMetadata.GC_RR_Validation_Value__c) ? fieldFilteringMetadata.GC_RR_Validation_Value__c : '';
                            List<String> allowedValues = valuesStr.toLowerCase().split(';');

                            if(allowedValues.contains(recordValue.toLowerCase())){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        }
                        else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'isNull'){
                            if(recordValue == null){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        }
                    } else if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Checkbox'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Check True'){
                            if(Boolean.ValueOf(recordValue) == True){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Check False'){
                            if(Boolean.ValueOf(recordValue) == False){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        }
                    } else if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Number'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Maximum'){
                            if(Integer.ValueOf(recordValue) >= Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Minimum'){
                            if(Integer.ValueOf(recordValue) < Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        }
                    } else if(fieldFilteringMetadata.GC_RR_Data_Type__c == 'Date'){
                        if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Before Today'){
                            if(Date.ValueOf(recordValue).addDays(Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)) < System.today()){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'After Today'){
                            if(Date.ValueOf(recordValue).addDays(Integer.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)) > System.today()){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'After Date'){
                            if(Date.ValueOf(recordValue) < Date.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        } else if(fieldFilteringMetadata.GC_RR_Validation_Type__c == 'Before Date'){
                            if(Date.ValueOf(recordValue) > Date.valueOf(fieldFilteringMetadata.GC_RR_Validation_Value__c)){
                                blockRedemption = true;
                                loyaltyIdsToBlock.add(catCard.RR_Loyalty_Account_ID__c);
                                break;
                            }
                        }
                    }
                }
            }
        }
        //Trim loyaltyIdsToBlock to only hold unique values, multiple Cat Cards use case may cause duplicates
        Set<Id> uniqueLoyaltyIdsToBlock = new Set<Id>(loyaltyIdsToBlock);//Unique Values stored in uniqueLoyaltyIdsToBlock
        loyaltyIdsToBlock.clear();
        loyaltyIdsToBlock.addAll(uniqueLoyaltyIdsToBlock);// Add unique values back to the List
        return loyaltyIdsToBlock;
    }
    
    /**
     * @description Logs DML errors to the stateful errorMessages list.
     * @param operation A string describing the DML operation (e.g., 'CPC Account creation').
     * @param recordIdentifier An ID or Name of the record that failed.
     * @param errors The list of Database.Error objects.
     */
    private void logErrors(String operation, String recordIdentifier, List<Database.Error> errors) {
        for (Database.Error err : errors) {
            errorMessages.add(
                String.format('Error during {0} for record {1}. Status Code: {2}. Message: {3}. Fields: {4}',
                    new List<String>{
                        operation, recordIdentifier, err.getStatusCode().name(),
                        err.getMessage(), String.join(err.getFields(), ', ')
                    }
                )
            );
        }
    }

    /**
     * @description Inner wrapper class to hold the results of the CPC matching logic.
     */
    private class CpcMatchingResult {
        List<Account> accountsToCreate = new List<Account>();
        List<Account> accountsToLink = new List<Account>();
        Map<Id, Account> loyaltyAccountsById = new Map<Id, Account>();
        Map<Id, Id> loyaltyIdToExistingCpcId = new Map<Id, Id>();
        //Map<Id, Id> newlyCreatedCpcMap = new Map<Id, Id>(); // Maps Loyalty Account ID -> New CPC Account ID
        Map<Id, Boolean> loyaltyIdToCreateJournal = new Map<Id, Boolean>();// Added for blocking points debit when No CPC found at all - 16/01/2026

    }
    
    /**
     * @description API Request/Response classes.
     */
     
    public class RequestBody {
        public List<ProcessParameters> processParameters;
        
        public RequestBody(){}
    }

    public class ProcessParameters {
        public wrappedTransactionJournal TransactionJournal;
        public Decimal PointsToDebit;

        public ProcessParameters(){}
    }

    public class wrappedTransactionJournal {
        public String ActivityDate;
        public String ExternalTransactionNumber;
        public String InvoiceDate;
        public String JournalTypeName;
        public String MemberId;
        public String TransactionAmount;
        public String CurrencyIsoCode;
        public String Status;
        //Do not change variable names
        public String customSourceC;
        public String customCCIDC;
        public String customOriginalTransactionAmountC;
        
        public wrappedTransactionJournal(){}
    }

    public class APIResponseWrapper {
        public String Message ;
        public OutputParameters OutputParameters ;
        public SimulationDetails SimulationDetails ;
        public Boolean Status ;

        public APIResponseWrapper() {}
    }

    public class OutputParameters {
        public List<Results> Results;

        public OutputParameters(){}
    }

    public class Results {
        public Decimal PointsDebited ;
    }

    public class SimulationDetails {
        public SimulationDetails(){}
    }
}