/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_AutoSweepIncCreditsBalBatch.cls
- @date : 13 NOV 2025
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- A daily scheduled batch job to automatically redeem (sweep) loyalty points for eligible members into Cat Credits(VPP). It handles the burning points via an API callout, and then creating or updating the corresponding Cat Credit(VPP) records with creation of Transaction(Redemption Detail) record.
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 13 NOV 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
 
public with sharing class GC_LMP_AutoSweepIncCreditsBalBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts{
	// Use constants for strings and developer names to avoid magic strings and improve maintainability.
    private static final String COMMERCIAL_ACC_RT_DEV_NAME = 'Commercial_Account_Type';
    private static final String VIRTUAL_ACC_RT_DEV_NAME = 'Virtual_Account_Type';
    private static final String POINTS = 'Points';
    private static final String CREDIT_TYPE_REWARDS = 'Rewards';
    private static final String CONT_CREDIT_TYPE = 'Other';
    private static final String CREDIT_STATUS_ACTIVE = 'Active';
    private static final String CREDIT_SOURCE = 'TSYS_VPP';
    private static final String TYPE_REDEMPTION = 'Redemption';
    private static final String LOYALTY_PROGRAM_NAME = '/' + EncodingUtil.urlEncode('Cat Vantage Rewards', 'UTF-8');
    private static final String LMP_PROGRAM_PROCESS_NAME_CRED = 'callout:LMP_ProgramProcess_API';
    private static final String PROCESS_NAME = 'RedemptionProcess';
    private static final String STATUS_PENDING = 'Pending';
	private static final String LOYALTY_ORIGINATION = 'Auto Sweep';
    private final String DETAIL_STATUS_PENDING = 'PENDING';
    private final String DETAIL_STATUS_NA = 'NA';
	private final String ADD_AMT_ISSUED = 'ADD_AMT_ISSUED';
    private final String INITIAL_AMT_ISSUED = 'INITIAL_AMT_ISSUED';
	private final String  CAT_CARD_REWARDS = 'Cat Card Rewards';
    
	// Static variables to cache data for the entire batch job execution, reducing redundant queries.
    private static final Map<String, GC_RR_Countries_Config__mdt> COUNTRY_CONFIG_MAP = new Map<String, GC_RR_Countries_Config__mdt>();
	private static final Map<String, Map<String, String>> COUNTRY_TO_PAN_MAP = new Map<String, Map<String, String>>();
    
    // Static initializer block runs once when the class is loaded, And A single query for the entire transaction.
    static {
        for (GC_RR_Countries_Config__mdt config : [SELECT MasterLabel, Country__c, Program_Id__c, Program_Name__c, CreatedDate_Filter__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE]) {
            COUNTRY_CONFIG_MAP.put(config.Country__c, config);
        }
    }
 
    // PAN Details
    static{
        Set<String> countryCodes = COUNTRY_CONFIG_MAP.keySet();
        // Query all countries for given codes
        List<TA_Country__c> countryList = [
            SELECT Id, Country_Code__c, GC_CA_PAN__c, GC_CA_Rewards_Source_DB__c
            FROM TA_Country__c
            WHERE Country_Code__c IN :countryCodes
            WITH USER_MODE
        ];
        
        // Collect PANs
        Set<String> panNumbers = new Set<String>();
        for (TA_Country__c country : countryList) {
            if (country.GC_CA_PAN__c != null) {
                panNumbers.add(country.GC_CA_PAN__c);
            }
        }
        
        // Query Accounts for all PANs
        Map<String, Account> panToAccountMap = new Map<String, Account>();
        if (!panNumbers.isEmpty()) {
            for (Account acc : [
                SELECT Id, Name, AccountNumber
                FROM Account
                WHERE AccountNumber IN :panNumbers
                WITH SECURITY_ENFORCED
            ]) {
                panToAccountMap.put(acc.AccountNumber, acc);
            }
        }
        
        // Build Country → {PAN, PAN_NAME} map
        for (TA_Country__c country : countryList) {
            String pan = country.GC_CA_PAN__c;
            String panName = (pan != null && panToAccountMap.containsKey(pan))
                ? panToAccountMap.get(pan).Name
                : null;

            Map<String, String> panDetails = new Map<String, String>();
            panDetails.put('PAN', pan);
            panDetails.put('PAN_NAME', panName);

            COUNTRY_TO_PAN_MAP.put(country.Country_Code__c, panDetails);
        }
    }
    
    private final String cycleName;
    // Stateful member for tracking errors across all batch chunks
    public List<String> errorMessages = new List<String>();

    /**
     * @description Constructor that accepts the cycle name to process.
     * @param cycleName The 'AutoSweep_Intl_Cycle__c' value from country config metadata.
     **/
    public GC_LMP_AutoSweepIncCreditsBalBatch(String cycleName) {
        this.cycleName = cycleName;
    }
    
	/*Start Method*/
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
              AND IsIntlCountry__c = false
              AND CVR_2_0_Enabled__c = true WITH USER_MODE
        ]) {
            sources.add(sourceMdt.Loyalty_Source_Value__c); // Expected US_LTY & CA_LTY
        }

        if (!Test.isRunningTest()) {
            // Getting lmc where points > 0
            return Database.getQueryLocator([
                SELECT Id, Name, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId, LoyaltyMember.Account.Dealer_Code_del__c,
                    LoyaltyMember.Account.RR_CCID__c, LoyaltyMember.Account.Source__c, LoyaltyMember.source__c, LoyaltyMember.Account.DCN__c, 
                    LoyaltyMember.Account.Name, LoyaltyMember.Account.CurrencyIsoCode, LoyaltyMember.CurrencyIsoCode, LoyaltyMember.Account.Account_AR_Country__c
                FROM LoyaltyMemberCurrency 
                WHERE PointsBalance > 0 AND Name =: POINTS AND LoyaltyMember.source__c IN :sources
                AND LoyaltyMember.Account.RR_Allow_Statement_Credit__c = false
                AND LoyaltyMember.Account.RR_Loyalty_Account_Status__c = 'Active' 
                AND LoyaltyMember.Account.GC_CA_ManagedAccount__c = false
                WITH USER_MODE
            ]);
        } else {
            return Database.getQueryLocator([
                SELECT Id, Name, PointsBalance, LoyaltyMemberId, LoyaltyMember.AccountId, LoyaltyMember.Account.Dealer_Code_del__c,
                    LoyaltyMember.Account.RR_CCID__c, LoyaltyMember.Account.Source__c, LoyaltyMember.source__c, LoyaltyMember.Account.DCN__c,
                    LoyaltyMember.Account.Name, LoyaltyMember.Account.CurrencyIsoCode, LoyaltyMember.CurrencyIsoCode, LoyaltyMember.Account.Account_AR_Country__c 
                FROM LoyaltyMemberCurrency WHERE Name =: POINTS AND LoyaltyMember.source__c IN :sources
                AND LoyaltyMember.Account.RR_Allow_Statement_Credit__c = false
                AND LoyaltyMember.Account.RR_Loyalty_Account_Status__c = 'Active' 
                AND LoyaltyMember.Account.GC_CA_ManagedAccount__c = false
                WITH USER_MODE
            ]);
        }
    }
    
    /*Execute Method*/
	/*
        a) Create a redemption transaction Journal record and Debit the points total from the member so that the total becomes 0 (Debit Action - API Call)
        b) Identify the Virtual account that will be modified from this process.
        c) Increase/Increment the Virtual Account balance (Prepaid_Credit_Amount__c field) the same amount that was debited from the member
        d) Create a Redemption Detail record on that Virtual Account with Transaction Type ADD_AMT_ISSUED.
	*/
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
        
        /** a1: Collect the Loyalty accounts to be blocked base on the Comm Acc flags
         * 		IF Managed flag (GC_CA_ManagedAccount__c = TRUE or 
		 *		Block_Cat_Card_Earnings__c = TRUE) present on the account, do not increment the cat credit and skip. 
		 **/
        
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
		// a2: Loyalty Accounts to skip or blocked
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

		/** a3: Remove blocked Loyalty Accounts from processing,
         *      Above we now grab the full Set of unique Loyalty IDs from the scope variable,
         *      Filter blocked Loyalty Accounts and do not process with !loyaltyAccountIdsToBlock.contains(lmc.LoyaltyMember?.AccountId)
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
        
        // a4: Redeem Points via API callout (Create Transaction Journal)
        List<TransactionJournal> processedJournals = createTransactionJournals(loyaltyAccountsById, ltyMemberIdVsAccountId, lmcByLoyaltyAccountId);
        if (processedJournals.isEmpty()) {
            errorMessages.add('No successful redemptions were processed in this chunk.');
            return;
        }
        
        /** b: Identifying the existing virtual accounts to be update or create new,
         * 	c: Perform DML for Vitual Accounts (Insert/Update),
         *  d: create Redemption Detail record with incremented values
         **/
        processCreditsAndTransactions(processedJournals, loyaltyAccountsById, commercialByLoyaltyAccountId);  
    }
    
    /*Finish Method*/
    /**
     * @description Logs the final status of the batch job.
     * @param BC The BatchableContext.
     */
    public void finish(Database.BatchableContext BC) {
        //DM, removed system debugs for security scan results
        /*
        if (!errorMessages.isEmpty()) {
            System.debug('GC_LMP_AutoSweepIncCreditsBalBatch completed with errors: ' + String.join(errorMessages, '\n'));
        } else {
            System.debug('GC_LMP_AutoSweepIncCreditsBalBatch Batch job completed successfully.');
        }
		*/
    }
    
    // *** Helper Methods *** //
    
    /**
     * @description Prepares Transaction Journal records for the API callout and retrieves the results.
     * @param loyaltyAccountsById A map of Loyalty Account ID to the corresponding Account record.
     * @param ltyMemberIdVsAccountId A map of Loyalty Member ID to its Account ID.
     * @param lmcByLoyaltyAccountId A map of Loyalty Account ID to its LoyaltyMemberCurrency record.
     * @return A list of successfully processed TransactionJournal records.
     */
    public List<TransactionJournal> createTransactionJournals(Map<Id, Account> loyaltyAccountsById, Map<Id, Id> ltyMemberIdVsAccountId, Map<Id, LoyaltyMemberCurrency> lmcByLoyaltyAccountId){
		List<TransactionJournal> generatedTransactionJournals = new List<TransactionJournal>();
        List<TransactionJournal> processedTransactionJournals = new List<TransactionJournal>();
        List<String> uniqueJournalKeys = new List<String>();
        Boolean transactionJournalSucceed = false;
	
        //Loop through our Loyalty member Records for prepare API callout body
        for(Id ltyMemId : ltyMemberIdVsAccountId.keySet()){
            Id ltyAccId = ltyMemberIdVsAccountId.get(ltyMemId);
            Account loyaltyAccount = loyaltyAccountsById.get(ltyAccId);
            LoyaltyMemberCurrency currentLmc = lmcByLoyaltyAccountId.get(ltyAccId);
            if(loyaltyAccount == null || currentLmc == null) continue;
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
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId, Source__c END
                                                FROM TransactionJournal 
                                                WHERE ExternalTransactionNumber IN :uniqueJournalKeys WITH USER_MODE];
            } else{
                processedTransactionJournals = [SELECT Id, CCID__c, ActivityDate, Status, TransactionAmount, Source__c, CurrencyIsoCode, MemberId, TYPEOF MEMBER WHEN LoyaltyProgramMember THEN AccountId, Source__c END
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
			API_CVR_Integration_Logs.log('API_LMP_AutoSweepIncCreditsBalBatch','processRedemptionJournals','Insertion','',calloutResponse.message,'',(Integer)(System.currentTimeMillis() - startTime));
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
            stringTransactionJournal.JournalTypeName = TYPE_REDEMPTION; //"Redemption"
            stringTransactionJournal.MemberId = String.valueOf(transJournal.MemberId);
            stringTransactionJournal.TransactionAmount = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.customOriginalTransactionAmountC = String.valueOf(transJournal.TransactionAmount);//'20.0';
            stringTransactionJournal.CurrencyIsoCode = String.valueOf(transJournal.CurrencyIsoCode);//'USD';
            stringTransactionJournal.Status = STATUS_PENDING; //"Pending",
            stringTransactionJournal.ExternalTransactionNumber = String.valueOf(transJournal.CCID__c) + '_' + stringTransactionJournal.ActivityDate.replaceAll('[^0-9]', ''); // "1111111111_20251118120000"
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
        return jsonString;
    }
    
    /**
     * @description Processes the successful redemption journals to create or update Cat Credits(VPP) and create transaction(Redemption Detail) records.
     * @param journals The list of successfully processed TransactionJournal records.
     * @param loyaltyAccountsById A map of Loyalty Account ID to the value of its record data.
     * @param commercialByLoyaltyAccountId A map of Commercial Account ID to the value of its record data.
     */
    private void processCreditsAndTransactions(List<TransactionJournal> journals, Map<Id, Account> loyaltyAccountsById, Map<Id, Account> commercialByLoyaltyAccountId) {
        Set<Id> ltyAccountIds = loyaltyAccountsById.keySet();
        if (ltyAccountIds.isEmpty()) return;
        
        // Build IN clause safely
        List<String> idStrings = new List<String>();
        for (Id accId : ltyAccountIds) {
            idStrings.add('\'' + accId + '\'');
        }
        String idClause = idStrings.isEmpty() ? 'null' : String.join(idStrings, ',');
        
        //Collect respective Rewards contact to the CVR
        Map<Id, Contact> contactByLoyaltyId = new Map<Id, Contact>();
        for(Contact con:
        	[SELECT Id, Email, Name, Eligible_for_SMC__c, AccountId, Mobile_Country_Code__c, MobilePhone, Account.RR_Loyalty_Account_ID__c, Account.RecordType.DeveloperName, Phone
             		FROM Contact WHERE (
                            (AccountId IN: ltyAccountIds)
                            OR
                            (
                                Account.RR_Loyalty_Account_ID__c IN: ltyAccountIds
                                AND
                                Account.RecordType.DeveloperName =: COMMERCIAL_ACC_RT_DEV_NAME
                            )
                        )
                    AND Contact_Type__c =: CONT_CREDIT_TYPE
                    AND Role__c =: CREDIT_TYPE_REWARDS
                    AND Email <> null
                    AND Inactive__c = false
                   	WITH SECURITY_ENFORCED
                    ORDER BY Account.RecordType.DeveloperName DESC]){
                        
                    if(con.Account.RR_Loyalty_Account_ID__c == null){
                        contactByLoyaltyId.put(con.AccountId, con);
                    } else{
                        contactByLoyaltyId.put(con.Account.RR_Loyalty_Account_ID__c, con);
                    }
             }
        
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

        Set<String> dealerCodes = new Set<String>();
        for(Account acc : loyaltyAccountsById.values()){
            if(String.isNotBlank(acc.Dealer_Code_del__c)){
                dealerCodes.add(acc.Dealer_Code_del__c);
            }
        }

        Map<String, Dealer_Location__c> dealerLocationMap = new Map<String, Dealer_Location__c>();
        if(!dealerCodes.isEmpty()){
            for(Dealer_Location__c loc : [
                SELECT Id, Name, Dealer_Code__c, Dealer_Name__c  FROM Dealer_Location__c 
                WHERE Name IN :dealerCodes AND Active__c = true WITH USER_MODE
            ]){
                dealerLocationMap.put(loc.Name, loc);
            }
        }

        Map<Id, Account> existingVpps = new Map<Id, Account>();
        // Build the query string dynamically
		// Build base query up to WHERE
		String baseQuery = 'SELECT Id, Prepaid_Credit_Amount__c, RR_Loyalty_Account_ID__c, LastModifiedDate, RR_CCID__c, CurrencyIsoCode ' +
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

        List<Account> vppToCreate = new List<Account>();
        List<Account> vppToUpdate = new List<Account>();
        List<RR_Rewards_Redemption_Detail__c> redemptionDetailToCreate = new List<RR_Rewards_Redemption_Detail__c>();
        Map<Id, Account> finalVppsMap = new Map<Id, Account>();
        Map<Id, TransactionJournal> journalByLtyIdMap = new Map<Id, TransactionJournal>();
        Map<Id,Boolean> checkVppOnJournal = new Map<Id,Boolean>();
        //Boolean isVppCreated = False;

        for (TransactionJournal journal : journals) {
            Id loyaltyAccountId = journal.Member.AccountId;
            if (loyaltyAccountId == null) continue;
            
            journalByLtyIdMap.put(loyaltyAccountId, journal);
            
            if (existingVpps.containsKey(loyaltyAccountId)) {
                checkVppOnJournal.put(journal.id,False);
                //isVppCreated = False;
                Account existingVpp = existingVpps.get(loyaltyAccountId);
                //existingVpp.Prepaid_Credit_Amount__c += journal.TransactionAmount;
                //vppToUpdate.add(existingVpp);
                finalVppsMap.put(existingVpp.Id, existingVpp);
            } else {
                checkVppOnJournal.put(journal.id,True);
                //isVppCreated = True;
                String countryCode = journal.Source__c?.left(2); //US,CA
				// Get the inner map for a specific country
				Map<String, String> panDetails = COUNTRY_TO_PAN_MAP.get(countryCode);
                
                Account parentLtyAccount = loyaltyAccountsById.get(loyaltyAccountId); //Loyalty Account from Journal
                String dealerCode = parentLtyAccount?.Dealer_Code_del__c;
                Dealer_Location__c dealerLocation = String.isNotBlank(dealerCode) ? dealerLocationMap.get(dealerCode) : null;
                vppToCreate.add(new Account(
                    Name = ltyAccountsById.containsKey(loyaltyAccountId) ? ltyAccountsById.get(loyaltyAccountId).Name : null,
                    RR_Loyalty_Account_ID__c = loyaltyAccountId,
                    ParentId = loyaltyAccountId,
					Prepaid_Credit_Amount__c = journal.TransactionAmount,
                    Split_Party_2_Issued_Amts__c = journal.TransactionAmount, // Split Party 2 Issued Amts
					Effective_Start_Date__c = System.today() + 1, //System.today.addDays(1)
                    Credit_Expiration_Date__c = System.today().addDays(1).addYears(2),
                    Customer_Contact_Name__c = contactByLoyaltyId.containsKey(loyaltyAccountId) ? contactByLoyaltyId.get(loyaltyAccountId).Name : null,
                    Email_to_send_Certificate__c = contactByLoyaltyId.containsKey(loyaltyAccountId) ? contactByLoyaltyId.get(loyaltyAccountId).Email : null,
                    Phone_Number__c = (contactByLoyaltyId.containsKey(loyaltyAccountId) ? contactByLoyaltyId.get(loyaltyAccountId).Mobile_Country_Code__c : '') + (contactByLoyaltyId.containsKey(loyaltyAccountId) ? contactByLoyaltyId.get(loyaltyAccountId).Phone : ''),
                    GC_CA_Email_Certificate_Status__c = null,
					Program_Name__c = (panDetails != null && panDetails.containsKey('PAN_NAME')) ? panDetails.get('PAN_NAME') : '',
                    PAN__c = (panDetails != null && panDetails.containsKey('PAN')) ? panDetails.get('PAN') : '',
					CurrencyIsoCode = journal.CurrencyIsoCode,  
                    Source__c = CREDIT_SOURCE + '_' + countryCode,
                    Account_Status__c = CREDIT_STATUS_ACTIVE,
                    Credit_Type__c = CREDIT_TYPE_REWARDS,
                    Dealer_Code__c = dealerLocationMap.containskey(dealerCode) ? dealerLocationMap.get(dealerCode).Dealer_Code__c : null,
                    Dealer_Code_del__c = dealerLocationMap.containskey(dealerCode) ? dealerLocationMap.get(dealerCode).Dealer_Code__c : null,
                    Dealer_Name__c = dealerLocationMap.containskey(dealerCode) ? dealerLocationMap.get(dealerCode).Dealer_Name__c : null,
                    RR_CCID__c = (parentLtyAccount != null) ? parentLtyAccount.RR_CCID__c : null,
                    DCN__c = (parentLtyAccount != null) ? parentLtyAccount.DCN__c : null,
                    RR_Loyalty_Origination__c = LOYALTY_ORIGINATION,
                    Account_AR_Country__c = (countryCode != null) ? countryCode : '',
                    RecordTypeId = AdminUtility.getAccountRecordTypeId(VIRTUAL_ACC_RT_DEV_NAME),
                    GC_CA_Dealer_Amount__c = 0, // Split Party 1 Issued Amts
                    Available_Amount__c = journal.TransactionAmount // Amount Remaining
                ));         
            }
        }
        
        // Final DML operations
        try {
            List<Account> vppsToUpsert = new List<Account>();
            //vppsToUpsert.addAll(vppToUpdate);
            vppsToUpsert.addAll(vppToCreate);

            if (!vppsToUpsert.isEmpty()) {
                List<Database.UpsertResult> upsertResults = Database.upsert(vppsToUpsert, false, AccessLevel.USER_MODE);

                for(Integer i = 0; i < upsertResults.size(); i++) {
                    if(upsertResults[i].isSuccess()){
                        // Get the record that was processed
                        Account upsertedVpps = vppsToUpsert[i];
                        
                        // If it a new record, get its new ID from the result
                        if(upsertResults[i].isCreated()){
                            upsertedVpps.Id = upsertResults[i].getId();
                        }
                        finalVppsMap.put(upsertedVpps.Id, upsertedVpps);
                    }
                }
            }
			
            // Create all child transaction records(Redemption Detail) - we will be having redemption detail here tied to the VPP
            for(Id vppId : finalVppsMap.keySet()) {
                Account parentVpp = finalVppsMap.get(vppId);
                Id ltyAccountId = parentVpp.RR_Loyalty_Account_ID__c;
                TransactionJournal journal = journalByLtyIdMap.get(ltyAccountId);
                Account commAcc = commercialByLoyaltyAccountId.get(ltyAccountId);

                try{
                    if(journal != null) {
                        redemptionDetailToCreate.add(new RR_Rewards_Redemption_Detail__c(
                            RR_Redemption_Date__c = System.Today(),
                            Source__c = journal.Source__c,
                            RR_Virtual_Account__c = parentVpp.Id,
                            RR_Redemption_Bucket__c = CAT_CARD_REWARDS,
                            RR_Redemption_Bucket_Amount__c = journal.TransactionAmount,
                            //RR_Cat_Card_Corp_Account__c = commAcc.Id,
                            CurrencyIsoCode = parentVpp.CurrencyIsoCode,
                            RR_Transaction_Journal_ID__c = journal.Id, /*Transaction Journal ID should be blank when the Rewards Redemption Bucket is Cat Card Rewards*/
                            RR_API_Call_Status__c = (checkVppOnJournal.get(journal.id)) ? DETAIL_STATUS_NA : DETAIL_STATUS_PENDING,
                            RR_Transaction_Type__c = (checkVppOnJournal.get(journal.id)) ? INITIAL_AMT_ISSUED : ADD_AMT_ISSUED
                            //RR_Maintain_Virtual_Account__c = True
                        ));
                	}
                }
                catch(DmlException e){
                	errorMessages.add('Error during Vpp/RedemptionDeatil DML. Message: ' + e.getMessage());
                }
            }
			
            if (!redemptionDetailToCreate.isEmpty()) {
                insert as user redemptionDetailToCreate;
            }
        } catch (DmlException e) {
            errorMessages.add('Error during Vpp/RedemptionDeatil DML. Message: ' + e.getMessage());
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