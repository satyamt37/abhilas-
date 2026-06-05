/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_AutoSweepDecCreditsBalBatch.cls
- @date : 18 NOV 2025
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- A daily scheduled batch job to automatically Credit (sweep) loyalty points for eligible members from Cat Credits(VPP). It handles the credit points via an API callout, and then creating or updating the corresponding Cat Credit(VPP) records with creation of Transaction(Redemption Detail) record.
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 18 NOV 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
public with sharing class GC_LMP_AutoSweepDecCreditsBalBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts{
	// Use constants for strings and developer names to avoid magic strings and improve maintainability.
    private static final String COMMERCIAL_ACC_RT_DEV_NAME = 'Commercial_Account_Type';
    private static final String VIRTUAL_ACC_RT_DEV_NAME = 'Virtual_Account_Type';
    private static final String POINTS = 'Points';
    private static final String CREDIT_TYPE_REWARDS = 'Rewards';
    private static final String CONT_CREDIT_TYPE = 'Other';
    private static final String CREDIT_STATUS_ACTIVE = 'Active';
    private static final String CREDIT_SOURCE = 'TSYS_VPP';
    private static final String TYPE_MANUAL_ADJ = 'Manual Points Adjustment';
    private static final String LOYALTY_PROGRAM_NAME = '/' + EncodingUtil.urlEncode('Cat Vantage Rewards', 'UTF-8');
    private static final String LMP_PROGRAM_PROCESS_NAME_CRED = 'callout:LMP_ProgramProcess_API';
    private static final String PROCESS_NAME = 'CreditPointstoMember';
    private static final String STATUS_PENDING = 'Pending';
    private static final String DETAIL_STATUS_PENDING = 'PENDING';
    private static final String DEDUCT_AMT_ISSUED = 'DEDUCT_AMT_ISSUED';
    private static final String CAT_CARD_REWARDS = 'Cat Card Rewards';
    
    // Static variables to cache data for the entire batch job execution, reducing redundant queries.
    private static final Map<String, GC_RR_Countries_Config__mdt> COUNTRY_CONFIG_MAP = new Map<String, GC_RR_Countries_Config__mdt>();

    // Static initializer block runs once when the class is loaded, And A single query for the entire transaction.
    static {
        for (GC_RR_Countries_Config__mdt config : [SELECT MasterLabel, Country__c, Program_Id__c, Program_Name__c, CreatedDate_Filter__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE]) {
            COUNTRY_CONFIG_MAP.put(config.Country__c, config);
        }
    }
    
    private final String cycleName;
    // Stateful member for tracking errors across all batch chunks
    public List<String> errorMessages = new List<String>();

    
    /**
     * @description Constructor that accepts the cycle name to process.
     * @param cycleName The 'AutoSweep_Intl_Cycle__c' value from country config metadata.
     **/
    public GC_LMP_AutoSweepDecCreditsBalBatch(String cycleName) {
        this.cycleName = cycleName;
    }
    
    /*Start Method*/
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> sources = new Set<String>();
        // Query for enabled country sources based on the provided cycle name.
        for(GC_RR_Countries_Config__mdt sourceMdt : [
            SELECT Loyalty_Source_Value__c 
            FROM GC_RR_Countries_Config__mdt 
            WHERE AutoSweep_Intl_Cycle__c = :cycleName
              AND Loyalty_Source_Value__c != null 
              AND IsIntlCountry__c = false
              AND CVR_2_0_Enabled__c = true WITH USER_MODE
        ]) {
            sources.add(sourceMdt.Loyalty_Source_Value__c); // Expected US_LTY & CA_LTY
        }
        if (!Test.isRunningTest()) {
            return Database.getQueryLocator([
                SELECT Id, Name, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId, LoyaltyMember.Account.Dealer_Code_del__c,
                	LoyaltyMember.Account.RR_CCID__c, LoyaltyMember.Account.Source__c, LoyaltyMember.source__c, LoyaltyMember.Account.DCN__c,
                    LoyaltyMember.Account.Name, LoyaltyMember.Account.CurrencyIsoCode, LoyaltyMember.CurrencyIsoCode, LoyaltyMember.Account.Account_AR_Country__c
                FROM LoyaltyMemberCurrency 
                WHERE PointsBalance < 0 AND Name =: POINTS AND LoyaltyMember.source__c IN :sources
                AND LoyaltyMember.Account.RR_Allow_Statement_Credit__c = false
                AND LoyaltyMember.Account.RR_Loyalty_Account_Status__c = 'Active' 
                //AND LoyaltyMember.Account.GC_CA_ManagedAccount__c = false//Removing Managed Account check per discussion with Matt.
               	WITH USER_MODE
        	]);
        }
        else {
            return Database.getQueryLocator([
                SELECT Id, Name, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId, LoyaltyMember.Account.Dealer_Code_del__c,
                	LoyaltyMember.Account.RR_CCID__c, LoyaltyMember.Account.Source__c, LoyaltyMember.source__c, LoyaltyMember.Account.DCN__c,
                    LoyaltyMember.Account.Name, LoyaltyMember.Account.CurrencyIsoCode, LoyaltyMember.CurrencyIsoCode, LoyaltyMember.Account.Account_AR_Country__c
                FROM LoyaltyMemberCurrency 
                WHERE Name =: POINTS AND LoyaltyMember.source__c IN :sources
                AND LoyaltyMember.Account.RR_Allow_Statement_Credit__c = false
                AND LoyaltyMember.Account.RR_Loyalty_Account_Status__c = 'Active' 
                //AND LoyaltyMember.Account.GC_CA_ManagedAccount__c = false//Removing Managed Account check per discussion with Matt.
                WITH USER_MODE
            ]);
        }
    }
    
    /*Execute Method*/
    /**
	 * 1. Block the Loyalty Account with commercial blocks (GC_CA_ManagedAccount__c = TRUE or Block_Cat_Card_Earnings__c = TRUE) present on the account, do not increment the cat credit and skip.
	 * 2. Grab the Virtual Account to this member 
	 * 3. Do the necessary calcuations to check if VPP had enough balance to credit balance to the member
	 * 		3.1. If Yes, Deduct the amount from VPP and credit to member via creating TransactionJournal (Credit Action - API call)
	 * 		3.2. If No, Credit the Vpps available amount to the member pointsBalance
	 * 4. Update Virtual Account and Create the Redemption Detail Record with deduction amount issued 
	 **/
    public void execute(Database.BatchableContext BC, List<LoyaltyMemberCurrency> scope) {
        // Prepare data from the current chunk        
        Set<Id> fullLoyaltyAccountIds = new Set<Id>();
		List<Id> loyaltyAccountIdsToBlock = new List<Id>();
        Map<Id, Account> commercialByLoyaltyAccountId = new Map<Id, Account>();
        Set<Id> loyaltyAccountIds = new Set<Id>();
		Map<Id, Account> loyaltyAccountsById = new Map<Id, Account>();
        Map<Id, LoyaltyMemberCurrency> lmcByLoyaltyAccountId = new Map<Id, LoyaltyMemberCurrency>();
        Map<Id, Id> ltyMemberIdVsAccountId = new Map<Id, Id>();
        
        for (LoyaltyMemberCurrency lmc : scope) {
            if (lmc.LoyaltyMember?.AccountId != null) {
                fullLoyaltyAccountIds.add(lmc.LoyaltyMember.AccountId);
            }
        }

        if (fullLoyaltyAccountIds.isEmpty())
            return; // Nothing to process in this chunk
        
        // 1: Collect the Loyalty accounts to be blocked base on the Comm Acc flags and collect necessary data
        //Use full Loyalty Ids to grab Commercial Accounts
		List<Account> commercialAccounts = [
            SELECT ID, Name, AccountNumber, CCAN__c, Comm_Acct_Num__c, Available_Credit__c, Outstanding_Balance__c, Credit_Limit__c, GC_CA_MCF_Custom_Title__c, Available_Amount__c, RR_Loyalty_Account_ID__c, VIP_Name_TSYS__c, Past_Due_Total__c, Past_Due_TSYS__c, LastModifiedDate,
				Minimum_Payment_Due__c, Minimum_Payment_Date__c, Available_Credit_Comm_Acct__c, Next_Due_Date__c, Previous_Balance__c, SIC_Code__c, Status__c, Legal__c, Fraud__c, Direct_Debit__c, Rewards_Balance__c, Closed_TSYS__c, Credit_Revoked_TSYS__c, Date_Account_Closed__c,
					Product_Type_TSYS__c, Closed_Account_Reason__c, Account_Classification_TSYS__c, Actual_Days_Past_Due_TSYS__c,  Account_Days_Past_Due__c, SOURCE__c, Watch_Reason__c, Bankruptcy_Case_Open__c, Block_Code_1__c, Block_Code_2__c, GC_CA_ManagedAccount__c, Block_Cat_Card_Earnings__c
                    	FROM Account 
            				WHERE RR_Loyalty_Account_ID__c IN :fullLoyaltyAccountIds
                            AND recordTypeId = :AdminUtility.getAccountRecordTypeId(COMMERCIAL_ACC_RT_DEV_NAME)
                            AND Product_Type_TSYS__c IN ('Invoice Bill', 'Statement Bill')
                            AND Account_Classification_TSYS__c = 'Corporate'
                            WITH USER_MODE
        ];
		// Collect Loyalty Accounts to skip or blocked
        if(!commercialAccounts.isEmpty()){
            for(Account commAcc : commercialAccounts){
                /*
                if(commAcc.GC_CA_ManagedAccount__c == true || commAcc.Block_Cat_Card_Earnings__c == true){
                    loyaltyAccountIdsToBlock.add(commAcc.RR_Loyalty_Account_ID__c);
                }
                else{
                   commercialByLoyaltyAccountId.put(commAcc.RR_Loyalty_Account_ID__c, commAcc);
                }
				*/
                //Block Code check removed by Dan, Feb 2026 -> Request by business to check Managed account directly against Loyalty. Block Cat Card Earnings is only for Accrual
                commercialByLoyaltyAccountId.put(commAcc.RR_Loyalty_Account_ID__c, commAcc);
            }
        }
        
        /** Remove blocked Loyalty Accounts from processing,
         *  Above we now grab the full Set of unique Loyalty IDs from the scope variable,
         *  Filter blocked Loyalty Accounts and do not process with !loyaltyAccountIdsToBlock.contains(lmc.LoyaltyMember?.AccountId)
		 **/
		for (LoyaltyMemberCurrency lmc : scope) {
            if (lmc.LoyaltyMember?.AccountId != null && !loyaltyAccountIdsToBlock.contains(lmc.LoyaltyMember?.AccountId)) {
                loyaltyAccountIds.add(lmc.LoyaltyMember.AccountId);
                lmcByLoyaltyAccountId.put(lmc.LoyaltyMember.AccountId, lmc);
                loyaltyAccountsById.put(lmc.LoyaltyMember.AccountId, lmc.LoyaltyMember.Account);// This is where we are getting the loyalty account to be mapped further
                ltyMemberIdVsAccountId.put(lmc.LoyaltyMember.Id, lmc.LoyaltyMember.AccountId);
            }
        }
        
        if (loyaltyAccountIds.isEmpty()) return; // Nothing to process
        
        // 2: Identifying the existing virtual accounts to be updated with calculated balance
       	// 3: Create the Transaction Journal(Credit Points via API callout) and populate the Vpp amount
        GC_LMP_AutoSweepDecCreditsBalBatch.ProcessingDetails processedJournals = createTransactionJournals(loyaltyAccountsById, ltyMemberIdVsAccountId, lmcByLoyaltyAccountId);
        if (processedJournals == null) {
            errorMessages.add('No successful redemptions were processed in this chunk.');
            return;
        }
        
        // 4: Perform DML for Vitual Accounts (Update only) and create respective Redemption Detail
        processCreditsAndTransactions(processedJournals, loyaltyAccountsById, commercialByLoyaltyAccountId);  
    }
    
    /*Finish Method*/
    /**
     * @description Logs the final status of the batch job.
     * @param BC The BatchableContext.
     */
    public void finish(Database.BatchableContext BC) {
        if (!errorMessages.isEmpty()) {
            System.debug('GC_LMP_AutoSweepDecCreditsBalBatch completed with errors: ' + String.join(errorMessages, '\n'));
        } else {
            System.debug('GC_LMP_AutoSweepDecCreditsBalBatch Batch job completed successfully.');
        }
    }
    
    // *** Helper Methods *** //
    
    /**
     * @description Prepares Transaction Journal records for the API callout and retrieves the results.
     * @param loyaltyAccountsById A map of Loyalty Account ID to the corresponding Account record.
     * @param ltyMemberIdVsAccountId A map of Loyalty Member ID to its Account ID.
     * @param lmcByLoyaltyAccountId A map of Loyalty Account ID to its LoyaltyMemberCurrency record.
     * @return A Wrapper of successfully processed TransactionJournal records and the Virtual account needs to be perform DML on.
     */
    public ProcessingDetails createTransactionJournals(Map<Id, Account> loyaltyAccountsById, Map<Id, Id> ltyMemberIdVsAccountId, Map<Id, LoyaltyMemberCurrency> lmcByLoyaltyAccountId){
		List<TransactionJournal> generatedTransactionJournals = new List<TransactionJournal>();
        List<TransactionJournal> processedTransactionJournals = new List<TransactionJournal>();
		Map<Id, Account> vppToProcess = new Map<Id, Account>();
        
        List<String> uniqueJournalKeys = new List<String>();
        
        Boolean transactionJournalSucceed = false;
        Decimal memberBalance;
        Decimal requiredCredit;
       	Decimal vppBalance;
        
        Set<Id> ltyAccountIds = loyaltyAccountsById.keySet();
        if (ltyAccountIds.isEmpty()) {
            // Nothing to process, return empty list
            return new ProcessingDetails();
        }
        
        // Build IN clause safely
        List<String> idStrings = new List<String>();
        for (Id accId : ltyAccountIds) {
            idStrings.add('\'' + accId + '\'');
        }
        String idClause = idStrings.isEmpty() ? 'null' : String.join(idStrings, ',');
        
        Map<Id, Account> ltyAccountsById = new Map<Id, Account>([
            SELECT Id, Name, AccountNumber, SOURCE__c, CurrencyIsoCode, Dealer_Code_del__c
            FROM Account WHERE Id IN :ltyAccountIds WITH USER_MODE
        ]);
        
        // Iterate and collect the source values
		Set<String> sourcePrefixes = new Set<String>();
        Set<String> createdDateFilter = new Set<String>();

        for (Account acc : ltyAccountsById.values()) {
            if (acc.SOURCE__c != null) {
                String countryCode = acc.SOURCE__c.left(2);
                sourcePrefixes.add(countryCode);
                createdDateFilter.add((countryCode != null && COUNTRY_CONFIG_MAP.containsKey(countryCode)) ? COUNTRY_CONFIG_MAP.get(countryCode).CreatedDate_Filter__c : null);
            }
        }
        
        // Build list of quoted Source__c values for IN clause
        List<String> sourceValues = new List<String>();
        for (String prefix : sourcePrefixes) {
            sourceValues.add('\'' + CREDIT_SOURCE + '_' + prefix + '\'');
        }
        
        // Fetch the Virtual Account and make the calculations (If necessary seperate out the method for getting virtual accounts)
		Map<Id, Account> existingVpps = new Map<Id, Account>();
        // Build the query string dynamically
		// Build base query up to WHERE
		String baseQuery = 'SELECT Id, Prepaid_Credit_Amount__c, Available_Amount__c, RR_Loyalty_Account_ID__c, LastModifiedDate, RR_CCID__c, CurrencyIsoCode ' +
                           'FROM Account WHERE RR_Loyalty_Account_ID__c IN (' + idClause + ') ' +
                           'AND recordTypeId = \'' + AdminUtility.getAccountRecordTypeId(VIRTUAL_ACC_RT_DEV_NAME) + '\' ' +
                           'AND Account_Status__c = \'' + CREDIT_STATUS_ACTIVE + '\' ' +
                           'AND GC_CA_Virtual_Account_Status__c = \'' + CREDIT_STATUS_ACTIVE + '\' ' +
                           'AND Credit_Type__c = \'' + CREDIT_TYPE_REWARDS + '\' ' +
                           'AND Credit_Expiration_Date__c >= NEXT_N_DAYS:60 ' +
                           'AND Source__c IN (' + String.join(sourceValues, ',') + ') ';
        
        // Add CreatedDate filters
        List<String> conditions = new List<String>();
		for (String filter : createdDateFilter) {
			if (filter != null) {
				conditions.add('CreatedDate >= ' + filter);
			}
		}
		if (!conditions.isEmpty()) {
			baseQuery += 'AND (' + String.join(conditions, ' OR ') + ') ';
		}
                    
		// Finish query
		String finalQuery = baseQuery +
                           'WITH USER_MODE ' +
                           'ORDER BY Credit_Expiration_Date__c DESC ';
        
        List<Account> VirtualAccounts = Database.query(finalQuery);
        for (Account vpp : VirtualAccounts) {
            existingVpps.put(vpp.RR_Loyalty_Account_ID__c, vpp);
        }
        
        //Loop through our Loyalty member Records for prepare API callout body
        for(Id ltyMemId : ltyMemberIdVsAccountId.keySet()){
            Id ltyAccId = ltyMemberIdVsAccountId.get(ltyMemId);
            Account loyaltyAccount = loyaltyAccountsById.get(ltyAccId);
            // Get virtual account
            Account vppAccount = (existingVpps.containsKey(ltyAccId)) ? existingVpps.get(ltyAccId) : null;
            if(vppAccount != null){
                LoyaltyMemberCurrency currentLmc = lmcByLoyaltyAccountId.get(ltyAccId);
            
                if(loyaltyAccount == null || currentLmc == null) continue;
                
                memberBalance = currentLmc.PointsBalance; // negative
                requiredCredit = Math.abs(memberBalance);
                vppBalance = vppAccount != null ? vppAccount.Available_Amount__c : 0;
                Decimal journalAmount;
                
                if (vppBalance >= requiredCredit){
                    // Enough balance → call API to create transaction journal
                    // Deduct virtual account balance  
                    // VPP Balance update will handled by TSYS Balance API
                    // vppAccount.Available_Amount__c -= requiredCredit;
                    journalAmount = requiredCredit;
                    vppToProcess.Put(vppAccount.RR_Loyalty_Account_ID__c, vppAccount);
                }
                else {
                    // VPP Balance update will handled by TSYS Balance API
                    // vppAccount.Available_Amount__c -= vppBalance;
                    journalAmount = vppBalance;
                    vppToProcess.Put(vppAccount.RR_Loyalty_Account_ID__c, vppAccount);
                }
    
                // Generate TransactionJournals to wrap into our callout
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
                singleJournalRecord.TransactionAmount = journalAmount;// balance to level up member balance to zero
                singleJournalRecord.Source__c = loyaltyAccount.source__c;
                singleJournalRecord.CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode;
                singleJournalRecord.MemberId = ltyMemId;
                singleJournalRecord.Status = STATUS_PENDING;
     
                generatedTransactionJournals.add(singleJournalRecord);
                uniqueJournalKeys.add(String.valueOf(singleJournalRecord.CCID__c) + '_' + String.valueOf(singleJournalRecord.ActivityDate).replaceAll('[^0-9]', ''));	
            }	
        }
        
        if(!generatedTransactionJournals.isEmpty()){
            transactionJournalSucceed = processRedemptionJournals(generatedTransactionJournals);
        }

        //If the API callout Succeeded-> Loop through and grab unique key
        if(transactionJournalSucceed){
            if (!Test.isRunningTest()) {
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId, Source__c END
                                                FROM TransactionJournal 
                                                WHERE ExternalTransactionNumber IN :uniqueJournalKeys WITH USER_MODE];
            } else{
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId, Source__c END
                                                FROM TransactionJournal WITH USER_MODE];
            }
        }
        
        // Returning wrapper collects List<TransactionJournal>, Updated VPPs against their loyalty account Id
        return new ProcessingDetails(processedTransactionJournals, vppToProcess);
    }
    
    /**
     * @description Executes the HTTP callout to the Loyalty Management API to process point redemptions.
     * @param transactionRecords A list of TransactionJournal records to be processed.
     * @return A boolean indicating if the callout was successful.
     */
    public static Boolean processRedemptionJournals(List<TransactionJournal> transactionRecords) {
        Map<TransactionJournal, Boolean> transactionJournalResults = new Map<TransactionJournal, Boolean>();
        String requestBody = '';
        // Capture Response Time Start
        long startTime = System.currentTimeMillis();
        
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

        response = http.send(request);
        
        APIResponseWrapper calloutResponse;
        calloutResponse = (APIResponseWrapper) JSON.deserialize(response.getBody(), APIResponseWrapper.class);

        if (calloutResponse != null && calloutResponse.Status != null && calloutResponse.message == null) {
            return Boolean.valueOf(calloutResponse.Status);
        }
        else {
			API_CVR_Integration_Logs.log('API_LMP_AutoSweepDecCreditsBalBatch','processRedemptionJournals','Insertion','',calloutResponse.message,'',(Integer)(System.currentTimeMillis() - startTime));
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
            stringTransactionJournal.ActivityDate = String.valueOf(transJournal.ActivityDate).replace(' ','T') + 'Z'; //"2025-11-18T12:00:00Z"
            stringTransactionJournal.InvoiceDate = String.valueOf(transJournal.InvoiceDate); //"2024-10-14";
            stringTransactionJournal.JournalTypeName = TYPE_MANUAL_ADJ; //"Manual Points Adjustment"
            stringTransactionJournal.MemberId = String.valueOf(transJournal.MemberId);
            stringTransactionJournal.TransactionAmount = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.customOriginalTransactionAmountC = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.CurrencyIsoCode = String.valueOf(transJournal.CurrencyIsoCode);//'USD';
            stringTransactionJournal.Status = STATUS_PENDING; //"Pending",
            stringTransactionJournal.ExternalTransactionNumber = String.valueOf(transJournal.CCID__c) + '_' + stringTransactionJournal.ActivityDate.replaceAll('[^0-9]', ''); // "1111111111_20251118120000"
            stringTransactionJournal.customSourceC = transJournal.Source__c;//'Pending';
            stringTransactionJournal.customCCIDC = transJournal.CCID__c;//'Pending';
            Decimal PointsToCredit = transJournal.TransactionAmount;
            ProcessParameters wrappedSingleBody = new ProcessParameters();
            wrappedSingleBody.TransactionJournal = stringTransactionJournal;
            wrappedSingleBody.PointsToCredit = PointsToCredit;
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
        return jsonString;
    }
    
    /** 
     * @description Processes the successful redemption journals to update Cat Credits(VPP) and create transaction(Redemption Detail) records.
     * @param processingData List of journals and Map of Virtual accounts against loyalty account Id
     * @param loyaltyAccountsById A map of Loyalty Account ID to the value of its record data.
     * @param commercialByLoyaltyAccountId A map of Commercial Account ID to the value of its record data.
     */
    private void processCreditsAndTransactions(ProcessingDetails processingData, Map<Id, Account> loyaltyAccountsById, Map<Id, Account> commercialByLoyaltyAccountId) {
        Set<Id> ltyAccountIds = loyaltyAccountsById.keySet();
		if (loyaltyAccountsById.isEmpty()) return;
        
        Map<Id, Account> ltyAccountsById = new Map<Id, Account>([
            SELECT Id, Name, AccountNumber, SOURCE__c, CurrencyIsoCode, Dealer_Code_del__c
            FROM Account WHERE Id IN :ltyAccountIds WITH USER_MODE
        ]);
		
        // Extract Processing data
        List<TransactionJournal> journals = processingData.Journals;
        Map<Id, Account> accountsMap = processingData.VirtualToLoyaltyMap;

        // List<Account> vppToUpdate = new List<Account>();
        List<RR_Rewards_Redemption_Detail__c> redemptionDetailToCreate = new List<RR_Rewards_Redemption_Detail__c>();
        Map<Id, Account> finalVppsMap = new Map<Id, Account>();
        Map<Id, TransactionJournal> journalByLtyIdMap = new Map<Id, TransactionJournal>();

        for (TransactionJournal journal : journals) {
            Id loyaltyAccountId = journal.Member.AccountId;
            if (loyaltyAccountId == null) continue;

            journalByLtyIdMap.put(loyaltyAccountId, journal);
            
            if (accountsMap.containsKey(loyaltyAccountId)) {
                Account existingVpp = accountsMap.get(loyaltyAccountId);
                /*Already populated with required amount while validation to create journal*/
				// VPP Balance update will handled by TSYS Balance API
                // vppToUpdate.add(existingVpp);
                finalVppsMap.put(existingVpp.Id, existingVpp);
            } else {
                continue;
            }
        }
        
        // Final DML operations
		// DML to update the VPP balance will be handled by the TSYS Balance API
        try {
            /*if (!vppToUpdate.isEmpty()) {
			List<Database.SaveResult> updateResults = Database.update(vppToUpdate, false, AccessLevel.USER_MODE);

                for(Integer i = 0; i < updateResults.size(); i++) {
                    if(updateResults[i].isSuccess()){
                        // Update the record that for the journal processed
                        Account updatedVpp = vppToUpdate[i];
                        finalVppsMap.put(updatedVpp.Id, updatedVpp);
                    }
                    else {
						logErrors('Vpp Update', vppToUpdate[i].Id, updateResults[i].getErrors());
                    }
                }
            }*/


            // Create all child transaction records
            for(Id vppId : finalVppsMap.keySet()) {
                Account parentVpp = finalVppsMap.get(vppId);
                Id ltyAccountId = parentVpp.RR_Loyalty_Account_ID__c;
                TransactionJournal journal = journalByLtyIdMap.get(ltyAccountId);
                Account commAcc = commercialByLoyaltyAccountId.get(ltyAccountId);

                if(journal != null) {
                    redemptionDetailToCreate.add(new RR_Rewards_Redemption_Detail__c(
                        RR_Redemption_Date__c = System.Today(),
                        Source__c = journal.Member.Source__c,
                        RR_Virtual_Account__c = vppId,
                        RR_Redemption_Bucket__c = CAT_CARD_REWARDS,
                        RR_Redemption_Bucket_Amount__c = journal.TransactionAmount,
                        //RR_Cat_Card_Corp_Account__c = (commAcc != null) ? commAcc.Id : null,
                        CurrencyIsoCode = parentVpp.CurrencyIsoCode,
                        RR_Transaction_Journal_ID__c = journal.Id,/*Transaction Journal ID should be blank when the Rewards Redemption Bucket is Cat Card Rewards*/
                        RR_API_Call_Status__c = DETAIL_STATUS_PENDING,
                        RR_Transaction_Type__c = DEDUCT_AMT_ISSUED
                        //RR_Maintain_Virtual_Account__c = True
                    ));
                }
            }

            if (!redemptionDetailToCreate.isEmpty()) {
                insert as user redemptionDetailToCreate;
            }
        } catch (DmlException e) {
            errorMessages.add('Error during Credit/Transaction DML. Message: ' + e.getMessage());
        }
    }
    
    /**
     * @description Logs DML errors to the stateful errorMessages list.
     * @param operation A string describing the DML operation (e.g., 'VPP Account creation').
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
    
    //Wrappers
    public class RequestBody {
        public List<ProcessParameters> processParameters;
        
        public RequestBody(){}
    }

    public class ProcessParameters {
        public wrappedTransactionJournal TransactionJournal;
        public Decimal PointsToCredit;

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
        public Decimal PointsCredited ;
    }

    public class SimulationDetails {
        public SimulationDetails(){}
    }
    
    public class ProcessingDetails {
        public List<TransactionJournal> Journals;// Processed Journals
        public Map<Id, Account> VirtualToLoyaltyMap;// Virtual Accounts to update
        
        public ProcessingDetails(List<TransactionJournal> Journals, Map<Id, Account> VirtualToLoyaltyMap){
            this.Journals = Journals;
            this.VirtualToLoyaltyMap = VirtualToLoyaltyMap;
        }
        
        // No-arg constructor
        public ProcessingDetails() {
            Journals = new List<TransactionJournal>();
            VirtualToLoyaltyMap = new Map<Id, Account>();
        }
    }
}