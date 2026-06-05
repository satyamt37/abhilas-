public with sharing class GC_LMP_TSYS_AutoSweepBatch implements Database.Batchable<SObject>, Schedulable, Database.Stateful, Database.AllowsCallouts{
    @TestVisible static HttpResponse testResponse;
    
    //Query Variables
    private static List<String> redemptionDetailStatuses = new List<String>{'PENDING','ERROR'};//TIMEOUT values need to be reviewed before being rerun
    private static List<String> redemptionDetailTypes = new List<String>{'ADD_AMT_ISSUED','DEDUCT_AMT_ISSUED'};
    //ERROR Messages
    private String apexCalloutsExceeded = 'Max Number of API Callouts Attempted during this transaction. Retry tomorrow.';
    private String tsysDatabaseInconsistency = 'TSYS Database Inconsistency. Amount Issued less than Amount Remaining.';
    private String duplicateLastFourVan = 'Duplicate Last 4 Digits of VAN, holding record until next run.';
    private String insufficentBalance = 'Cannot deduct from current available amount.';
    private String unrecognizedVAN = 'Unable to grab latest balance from TSYS based on provided VAN.';
    //Global Variables
    private List<RR_Rewards_Redemption_Detail__c> successfulDetailRecords = new List<RR_Rewards_Redemption_Detail__c>();
    private Map<Id,RR_Rewards_Redemption_Detail__c> failedDetailRecords = new Map<Id,RR_Rewards_Redemption_Detail__c>();
    private Map<String,List<RR_Rewards_Redemption_Detail__c>> vanToDetailConfirmed = new Map<String,List<RR_Rewards_Redemption_Detail__c>>();
    private Map<String, Account> vanToAmountIssued = new Map<String, Account>();
    private Map<String, Account> uniqueMapVirtualAccounts = new Map<String, Account>();
    //failsafe to ensure we do not accidentally trigger governer limits after updating tsys balances
    private Integer maxCallouts = 100;
    private Integer currentCallouts = 0;
    //TSYS Callout Variables
    private String timeoutError = 'TIMEOUT';
    private String standardError = 'ERROR';
    private String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
    private String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
    private String balanceCalloutName = GP_Properties__c.getInstance('GC_CA_Web_gettotalrewardsbalance').long_value__c;
    private String maintainCalloutName = GP_Properties__c.getInstance('GC_CA_Web_maintainvirtualacctbycard').long_value__c;
    private String balanceEndpoint = namedCred + addEnv + balanceCalloutName;
    private String maintainEndpoint = namedCred + addEnv + maintainCalloutName;

    public Database.QueryLocator start(Database.BatchableContext BC) {
        //Order from oldest to newest //AND ID = 'a5NO2000000YtWjMAK'
        return Database.getQueryLocator([SELECT ID, RR_Transaction_Type__c, RR_Redemption_Bucket_Amount__c, RR_Virtual_Account__c,RR_Virtual_Account__r.CurrencyIsoCode, RR_Virtual_Account__r.Van__c,  RR_Virtual_Account__r.Prepaid_Credit_Amount__c FROM RR_Rewards_Redemption_Detail__c WHERE RR_Virtual_Account__r.Van__c != null AND RR_API_Call_Status__c IN :redemptionDetailStatuses AND RR_Transaction_Type__c IN :redemptionDetailTypes WITH USER_MODE ORDER BY RR_Virtual_Account__c, RR_Redemption_Bucket_Amount__c ASC]);
    }
    
    public void execute(Database.BatchableContext BC, List<RR_Rewards_Redemption_Detail__c> redemptionsList) {
        //Ensure we do not exceed callout limit
        if(redemptionsList.size() > 99){
            return;
        }
        //Variable declaration
        Set<Account> uniqueVirtualAccounts = new Set<Account>();
        List<RR_Rewards_Redemption_Detail__c> cleanedRedemptionDetails = new List<RR_Rewards_Redemption_Detail__c>();
        List<String> vanLast4Numbers = new List<String>();
        List<RR_Rewards_Redemption_Detail__c> updateRedemptionDetails = new List<RR_Rewards_Redemption_Detail__c>();
        Map<String, List<RR_Rewards_Redemption_Detail__c>> vanToDetail = new Map<String, List<RR_Rewards_Redemption_Detail__c>>();
        Map<String,String> partialVanToFull = new Map<String,String>();
        
        //Mapping of Redemption Details to unique VAN numbers
        for(RR_Rewards_Redemption_Detail__c redemptions : redemptionsList){
            if(vanToDetail.get(redemptions.RR_Virtual_Account__r.Van__c) == null){
                vanToDetail.put(redemptions.RR_Virtual_Account__r.Van__c, new List<RR_Rewards_Redemption_Detail__c>{redemptions});
            } else{
                vanToDetail.get(redemptions.RR_Virtual_Account__r.Van__c).add(redemptions);
            }
        }
        
        //Check if the last four of our van numbers has any duplicates
        /* ENH - add on effective start date to last 4*/
        for(String van :vanToDetail.keySet()){
            if(!vanLast4Numbers.contains(van.right(4))){//If the last 4 is not a dupe we are fine
                vanLast4Numbers.add(van.right(4));
                cleanedRedemptionDetails.addAll(vanToDetail.get(van));
            } else{//If the last 4 has already been added, we have a duplicate - risk to the tsys latest balance - only identifier returned is the last 4
                populateErrorRecords(vanToDetail.get(van), duplicateLastFourVan,standardError);
                vanToDetail.remove(van);
            }
        }

        //How to get redemption detail sum without nested for loop?
            
        //Populate variable for the Virtual Accounts -> List<Account> virtualAccounts = callPrepaidAccount() -> Return list of updated cat credits
        for(String van :vanToDetail.keySet()){
            Account virtualAccount = new Account();//Virtual Account Details should be the same within the list, just grab [0]
            virtualAccount.Id = vanToDetail.get(van)[0].RR_Virtual_Account__c;
            virtualAccount.VAN__C = vanToDetail.get(van)[0].RR_Virtual_Account__r.VAN__C;
            virtualAccount.CurrencyISOCode = vanToDetail.get(van)[0].RR_Virtual_Account__r.CurrencyISOCode;
            virtualAccount.Prepaid_Credit_Amount__c = vanToDetail.get(van)[0].RR_Virtual_Account__r.Prepaid_Credit_Amount__c;
            uniqueVirtualAccounts.add(virtualAccount);
            uniqueMapVirtualAccounts.put(virtualAccount.VAN__C, virtualAccount);
            partialVanToFull.put(van.right(4),van);
        }
        
		currentCallouts = limits.getCallouts();
        try{
            if(currentCallouts < maxCallouts){
                vanToDetailConfirmed = callPrepaidAccount(uniqueVirtualAccounts, partialVanToFull,vanToDetail);
            } 
            //Confirm if any VANS did not get processed
            for(String vanNumber : vanToDetail.keySet()){
                if(vanToDetailConfirmed.containsKey(vanNumber)){
                    if(vanToDetailConfirmed.get(vanNumber).isEmpty()){
                    	populateErrorRecords(vanToDetail.get(vanNumber),unrecognizedVAN,standardError);
                	}
                } else{//If any Van numbers are not Confirmed to be processed and have not recieved a different error message, something went wrong with TSYS Callout
                    List<RR_Rewards_Redemption_Detail__c> newRecordsToFail = new List<RR_Rewards_Redemption_Detail__c>();
                    for(RR_Rewards_Redemption_Detail__c checkRedemptionRecords :vanToDetail.get(vanNumber)){
                        if(!failedDetailRecords.containsKey(checkRedemptionRecords.Id)){
                            newRecordsToFail.add(checkRedemptionRecords);
                        }
                    }
                    populateErrorRecords(newRecordsToFail,unrecognizedVAN,standardError);
                }
            }          
        } catch(exception e){
            //Error grabbing latest balances, exit all records failed
            List<RR_Rewards_Redemption_Detail__c> recordsToFail = new List<RR_Rewards_Redemption_Detail__c>();
            for(List<RR_Rewards_Redemption_Detail__c> detailList : vanToDetail.values()){
                recordsToFail.addAll(detailList);
            }
            populateErrorRecords(recordsToFail, e.getMessage(),standardError);
        }

        //For each virtual account, calculate newest balance and update amount issued
        for(String vanRecord : vanToDetailConfirmed.keySet()){
            try{
            	List<RR_Rewards_Redemption_Detail__c> relevantRedemptionDetails =  vanToDetailConfirmed.get(vanRecord);                
                Decimal newBalance = sumRedemptionDetails(relevantRedemptionDetails) + uniqueMapVirtualAccounts.get(vanRecord).Prepaid_Credit_Amount__c;
                //System.debug('VAN Number ' + vanRecord +' will be updated from ' + uniqueMapVirtualAccounts.get(vanRecord).Prepaid_Credit_Amount__c + ' to ' +newBalance);
                String currencyCode = uniqueMapVirtualAccounts.get(vanRecord).currencyISOCode;
                //Call Maintain API
                currentCallouts = limits.getCallouts();
                if(currentCallouts < maxCallouts){
                	callMaintainVirtualAccount(newBalance,vanRecord,currencyCode);
                } else{
                    populateErrorRecords(relevantRedemptionDetails, apexCalloutsExceeded,standardError);
                }
            }Catch(Exception e){
                populateErrorRecords(vanToDetailConfirmed.get(vanRecord), e.getMessage(),standardError);
            }
        }
           
        
        //Regardless of prior errors, attempt to update
        try{
            //checkRedemptionDupes();
            update failedDetailRecords.values();
            update successfulDetailRecords;
            //Update Virtual Account values with new calculated totals. We need to make sure the previous values do not include the failed records.
            if(!successfulDetailRecords.isEmpty()){
                //Remap succesful Redemption Detail records to the virtual accounts
                Map<String,List<RR_Rewards_Redemption_Detail__c>> creditsToDetailUpdate = new Map<String,List<RR_Rewards_Redemption_Detail__c>>();
                for(RR_Rewards_Redemption_Detail__c detailRecord : successfulDetailRecords){
                    if(creditsToDetailUpdate.get(detailRecord.RR_Virtual_Account__r.VAN__C) == null){
                        creditsToDetailUpdate.put(detailRecord.RR_Virtual_Account__r.VAN__C, new List<RR_Rewards_Redemption_Detail__c>{detailRecord});
                    } else{
                        creditsToDetailUpdate.get(detailRecord.RR_Virtual_Account__r.VAN__C).add(detailRecord);
                    }
                }
                List<Account> vansToUpdate = new List<Account>();
                //Loop through Virtual accounts and calculate new balance
                for(String vanToUpdate : creditsToDetailUpdate.keySet()){
                    account virtualAccountToUpdate = new Account();
                    Decimal balanceDelta = sumRedemptionDetails(creditsToDetailUpdate.get(vanToUpdate));
                    Decimal newBalance = balanceDelta + vanToAmountIssued.get(vanToUpdate).Prepaid_Credit_Amount__c;
                    Decimal newRemainingBalance = balanceDelta + vanToAmountIssued.get(vanToUpdate).Available_Amount__c;
                    virtualAccountToUpdate.Prepaid_Credit_Amount__c = newBalance;
                    virtualAccountToUpdate.Split_Party_2_Issued_Amts__c = newBalance;
                    virtualAccountToUpdate.Available_Amount__c = newRemainingBalance;
                    virtualAccountToUpdate.Id = creditsToDetailUpdate.get(vanToUpdate)[0].RR_Virtual_Account__r.Id;
                    vansToUpdate.add(virtualAccountToUpdate);
                }
                
                try{
                    update vansToUpdate;
                } Catch(Exception e){
                    System.debug('Exception on update');
                    //Fatal Error - reattempt partial save - send email?
                    List<Database.SaveResult> successResults = Database.insert(vansToUpdate, false);
        }
            }
        }Catch(Exception e){
            System.debug('Exception on update');
            //Fatal Error - reattempt partial save - send email?
            List<Database.SaveResult> erroredResults = Database.insert(failedDetailRecords.values(), false);
            List<Database.SaveResult> successResults = Database.insert(successfulDetailRecords, false);
        }
    }   
    //+++++++++TODO++++++++Confirm limit of # of records within single callout
    //Method to get latest amount remaining from TSYS - check against deductions
    public Map<String,List<RR_Rewards_Redemption_Detail__c>> callPrepaidAccount(Set<Account> relatedCatCredits, Map<String,String> partialVanToFull,Map<String, List<RR_Rewards_Redemption_Detail__c>> vanToDetail ){
        ResponseTSYSWrapper formattedResponse = new ResponseTSYSWrapper();
        RequestWrapper requestBody = new RequestWrapper();
        List<Account> returnedCatCredits = new List<Account>();
        Boolean missingAccounts = false;
        string responseString = '';
        List<String> sfCatCreditNumbers = new List<String>();
        Set<String> setCatCreditNumbers = new Set<String>();
        List<Account> validCatCredits = new List<Account>();
        Map<String, List<RR_Rewards_Redemption_Detail__c>>  recordsToProcess = new Map<String,List<RR_Rewards_Redemption_Detail__c>>();

        for(Account a:relatedCatCredits){
            sfCatCreditNumbers.add(a.Van__c);
        }
        
        //Confirm Transaction ID
        String timeVal = '' + DateTime.now().getTime();
        requestBody.transactionId = timeVal;
        requestBody.CatCreditsRewardBalReq = sfCatCreditNumbers;
        //Set Request Variables
        String payload =  json.serialize(requestBody);
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();              
        request.setEndpoint(balanceEndpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        //request.setTimeout(1);
        request.setBody(payload);

        try {
            if(!Test.isRunningTest()){
                try{
                	response = http.send(request);                    
                } catch (System.CalloutException e) {
                    List<RR_Rewards_Redemption_Detail__c> recordsToFail = new List<RR_Rewards_Redemption_Detail__c>();
                    for(List<RR_Rewards_Redemption_Detail__c> redemptionRecords : vanToDetail.values()){
                        recordsToFail.addAll(redemptionRecords);
                    }
                    // Check if the exception message specifically indicates a timeout
                    if (e.getMessage().contains('Read timed out')) {
                        // Handle the timeout error specifically
                        populateErrorRecords(recordsToFail,balanceEndpoint + ' || ' + e.getMessage(),timeoutError);
                        return recordsToProcess;
                        // Implement retry logic or alternative actions
                    } else {
                        // Handle other types of CalloutExceptions (e.g., connection error)
                        populateErrorRecords(recordsToFail,balanceEndpoint + ' || ' + e.getMessage(),standardError);
                        return recordsToProcess;
                    }
                }
            }else{
                response = testResponse;
            }
            if(response.getStatusCode() == 200 ){
                System.debug('Response of 200');
                responseString = response.getBody();
                formattedResponse = (ResponseTSYSWrapper)JSON.deserialize(responseString, ResponseTSYSWrapper.class);
                //Loop through Cat Credit Information 
                for(CatCreditsRewardBalRsp catCredit: formattedResponse.catCreditsRewardBalRsp){
                    if(catCredit.accountInformation != null && catCredit.Identifiers != null){
                        if(catCredit.Identifiers.virtualCardLast4 != null && catCredit.accountInformation.availableAmount != null){
                            //Get full Van Number
                            String fullVan = partialVanToFull.get(catCredit.Identifiers.virtualCardLast4);
                            vanToAmountIssued.put(fullVan,new Account(Prepaid_Credit_Amount__c=Decimal.valueOf(catCredit.accountInformation.creditLimit.value).setScale(2), Available_Amount__c=Decimal.valueOf(catCredit.accountInformation.availableAmount.value).setScale(2)));
                            //If Amount Issued is less than credit amount - Something is wrong, do not process
                            if(Decimal.valueOf(catCredit.accountInformation.creditLimit.value).setScale(2) < Decimal.valueOf(catCredit.accountInformation.availableAmount.value).setScale(2)){
                                populateErrorRecords(vanToDetail.get(fullVan), tsysDatabaseInconsistency,standardError);
                                continue;//Do not process any redemption detail records for this Van
                            }
                            //Amount Issued update will be based on real time TSYS value
                            uniqueMapVirtualAccounts.get(fullVan).Prepaid_Credit_Amount__c = Decimal.valueOf(catCredit.accountInformation.creditLimit.value).setScale(2);
                            
                            Decimal newValue = Decimal.valueOf(catCredit.accountInformation.availableAmount.value).setScale(2);
                            //Check sum of Redemption Details against availableamount
                            List<RR_Rewards_Redemption_Detail__c> detailRecordsToCheck = new List<RR_Rewards_Redemption_Detail__c>();
                            List<RR_Rewards_Redemption_Detail__c> detailRecordsToIncrease = new List<RR_Rewards_Redemption_Detail__c>();
                            List<RR_Rewards_Redemption_Detail__c> detailRecordsToDecrease = new List<RR_Rewards_Redemption_Detail__c>();
                            List<RR_Rewards_Redemption_Detail__c> detailRecordsToProcess = new List<RR_Rewards_Redemption_Detail__c>();
                            Decimal increaseIssuedAmount = 0;
                            Decimal decreaseIssuedAmount = 0;
                            detailRecordsToCheck.addAll(vanToDetail.get(fullVan));
                            for(RR_Rewards_Redemption_Detail__c detailRecord:detailRecordsToCheck){
                                if(detailRecord.RR_Transaction_Type__c =='ADD_AMT_ISSUED'){
                                    detailRecord.RR_Virtual_Account__r.Prepaid_Credit_Amount__c = Decimal.valueOf(catCredit.accountInformation.creditLimit.value).setScale(2);
                                    detailRecordsToIncrease.add(detailRecord);
                                    increaseIssuedAmount +=detailRecord.RR_Redemption_Bucket_Amount__c;
                                } else if (detailRecord.RR_Transaction_Type__c =='DEDUCT_AMT_ISSUED'){
                                    detailRecordsToDecrease.add(detailRecord);
                                    decreaseIssuedAmount +=detailRecord.RR_Redemption_Bucket_Amount__c;
                                }
                            }
                            
                            newValue+=increaseIssuedAmount;
                            detailRecordsToProcess.addAll(detailRecordsToIncrease);
                            //If the decrease amount brings our value below 0 we need to remove some detail records -> Check the full list first
                            if(newValue-decreaseIssuedAmount < 0){
                                for(RR_Rewards_Redemption_Detail__c detailRecord:detailRecordsToDecrease){
                                    if(newValue-detailRecord.RR_Redemption_Bucket_Amount__c >=0){
                                        detailRecord.RR_Virtual_Account__r.Prepaid_Credit_Amount__c = Decimal.valueOf(catCredit.accountInformation.creditLimit.value).setScale(2);
                                        detailRecordsToProcess.add(detailRecord);
                                        newValue-=detailRecord.RR_Redemption_Bucket_Amount__c;
                                    } else {
                                        populateErrorRecords(new List<RR_Rewards_Redemption_Detail__c>{detailRecord},insufficentBalance,standardError);
                                    }
                                }
                            } else{//The total subtraction won't bring us below 0, add all
                                detailRecordsToProcess.addAll(detailRecordsToDecrease);
                            }

                            //Populate Account Variable to return
                            if(!detailRecordsToProcess.isEmpty()){
                            	recordsToProcess.put(fullVan,detailRecordsToProcess);
                            }
                        }
                    } else if(catCredit.transactionId != null && catCredit.status != null && catCredit.meta != null){
                        String fullVan = partialVanToFull.get(catCredit.transactionId);
                        List<RR_Rewards_Redemption_Detail__c> newRecordsToFail = new List<RR_Rewards_Redemption_Detail__c>();
                        for(RR_Rewards_Redemption_Detail__c checkRedemptionRecords :vanToDetail.get(fullVan)){
                            if(!failedDetailRecords.containsKey(checkRedemptionRecords.Id)){
                                newRecordsToFail.add(checkRedemptionRecords);
                            }
                        }
                        populateErrorRecords(newRecordsToFail,catCredit.meta.errors[0].code + ' || ' + catCredit.meta.errors[0].description,standardError);
                    }
                }
                List<String> vansToSkip = new List<String>();
                //Identify if any van numbers were included without any redemption details
                for(String vanNumber :recordsToProcess.keySet()){
                    if( recordsToProcess.get(vanNumber).isEmpty()){
                        populateErrorRecords(vanToDetail.get(vanNumber),unrecognizedVAN,standardError);
                        vansToSkip.add(vanNumber);
                    }
                }
                if(!vansToSkip.isEmpty()){
                    for(String vanNumber : vansToSkip){
                        recordsToProcess.remove(vanNumber);
                    }
                }
                return recordsToProcess;
            } else{
                //Error occured, insert Integration log and end
                List<RR_Rewards_Redemption_Detail__c> recordsToFail = new List<RR_Rewards_Redemption_Detail__c>();
                for(List<RR_Rewards_Redemption_Detail__c> redemptionRecords : vanToDetail.values()){
                    recordsToFail.addAll(redemptionRecords);
                }
                populateErrorRecords(recordsToFail,response.getBody(),standardError);
                return recordsToProcess;
            }
        } Catch( Exception e){
            //Error making callout, exit
            List<RR_Rewards_Redemption_Detail__c> recordsToFail = new List<RR_Rewards_Redemption_Detail__c>();
            for(List<RR_Rewards_Redemption_Detail__c> redemptionRecords : vanToDetail.values()){
                recordsToFail.addAll(redemptionRecords);
            }
            populateErrorRecords(recordsToFail,e.getMessage(),standardError);
        }        
        List<String> vansToSkip = new List<String>();
        for(String vanNumber :recordsToProcess.keySet()){
            if(recordsToProcess.get(vanNumber).isEmpty()){
                populateErrorRecords(vanToDetail.get(vanNumber),unrecognizedVAN,standardError);
                vansToSkip.add(vanNumber);
            }
        }
        if(!vansToSkip.isEmpty()){
            for(String vanNumber : vansToSkip){
                recordsToProcess.remove(vanNumber);
            }
        }
        return recordsToProcess;
    }
   
    public void callMaintainVirtualAccount(Decimal newBalance,String vanRecord,String currencyCode){
        MaintainTSYSWrapper requestBody = new MaintainTSYSWrapper();
        creditLimit requestCreditLimit = new creditLimit();
        MaintainTSYSWrapperResponse formattedResponse = new MaintainTSYSWrapperResponse();
        string responseString = '';
        
        //Confirm Transaction ID
        String timeVal = '' + DateTime.now().getTime();
        requestBody.transactionId = timeVal;
        requestBody.virtualCardNumber = vanRecord;
        requestCreditLimit.replace_reserved_currency = currencyCode;
        requestCreditLimit.value = String.valueOf(newBalance.setScale(2));
        requestBody.creditLimit = requestCreditLimit;
        //Set Request Variables
        String payload =  json.serialize(requestBody).replace('replace_reserved_currency', 'currency');
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();              
        //CustomSetting
        request.setEndpoint(maintainEndpoint);
        request.setmethod('PUT');
        request.setTimeout(120000);
        request.setBody(payload);

        try {
            if(!Test.isRunningTest()){
                try{
                	response = http.send(request);
                }catch (System.CalloutException e) {
                    // Check if the exception message specifically indicates a timeout
                    if (e.getMessage().contains('Read timed out')) {
                        // Handle the timeout error specifically
                        populateErrorRecords(vanToDetailConfirmed.get(vanRecord),maintainEndpoint + '||' + e.getMessage(),timeoutError);
                        return;
                    } else {
                        // Handle other types of CalloutExceptions (e.g., connection error)
                        populateErrorRecords(vanToDetailConfirmed.get(vanRecord),maintainEndpoint + '||' + e.getMessage(),standardError);
                        return;
                    }
                }
                
            }else{
                response = testResponse;
            }
            if(response.getStatusCode() == 200 ){
                responseString = response.getBody();
                formattedResponse = (MaintainTSYSWrapperResponse)JSON.deserialize(responseString, MaintainTSYSWrapperResponse.class);
                if(formattedResponse.DatapowerError != null){
                    system.debug('DatapowerError not null');
                    populateErrorRecords(vanToDetailConfirmed.get(vanRecord), formattedResponse.DatapowerError.left(255),standardError);
                } else if(formattedResponse.status != null && formattedResponse.errors != null){
                    populateErrorRecords(vanToDetailConfirmed.get(vanRecord), formattedResponse.errors[0].message.left(255),standardError);
                } else if(formattedResponse.identifiers != null && formattedResponse.availableAmount != null){
                    for(RR_Rewards_Redemption_Detail__c successRedemptionRecords: vanToDetailConfirmed.get(vanRecord)){
                        successRedemptionRecords.RR_API_Call_Status__c = 'SUCCESS';
                        successRedemptionRecords.RR_API_Last_Invoke_Datetime__c = DateTime.now();
                        successRedemptionRecords.RR_API_Error_Message__c =responseString.left(255);
                        successfulDetailRecords.add(successRedemptionRecords);
                    }
                }
            } else{
                //Error occured, insert Integration log and end
                //vanToDetailConfirmed Global -> Grab detail records based on Van and update with error
                populateErrorRecords(vanToDetailConfirmed.get(vanRecord), response.getBody().left(255),standardError);
            }
        } Catch( Exception e){
            //Error making callout, exit
            populateErrorRecords(vanToDetailConfirmed.get(vanRecord), e.getMessage(),standardError);
        }        
    }
    
    //Logic Processing Callouts
    public static Decimal sumRedemptionDetails(List<RR_Rewards_Redemption_Detail__c> redemptionDetails){
        Decimal totalBalanceChange = 0;
        for(RR_Rewards_Redemption_Detail__c redemptionDetail : redemptionDetails){
            if(redemptionDetail.RR_Transaction_Type__c =='ADD_AMT_ISSUED'){
                totalBalanceChange+=redemptionDetail.RR_Redemption_Bucket_Amount__c;
            } else if (redemptionDetail.RR_Transaction_Type__c =='DEDUCT_AMT_ISSUED'){
                totalBalanceChange-=redemptionDetail.RR_Redemption_Bucket_Amount__c;
            }
        }
        return totalBalanceChange;
    }
    
    public void populateErrorRecords(List<RR_Rewards_Redemption_Detail__c> recordsToFail, String errorMessage, String errorType){
        for(RR_Rewards_Redemption_Detail__c redemptionRecord : recordsToFail){
            redemptionRecord.RR_API_Call_Status__c = errorType;
            redemptionRecord.RR_API_Error_Message__c = errorMessage.left(255);
            redemptionRecord.RR_API_Last_Invoke_Datetime__c = DateTime.now();
            failedDetailRecords.put(redemptionRecord.Id,redemptionRecord);
        }
    }
    
    //Batch Callouts
    public void finish(Database.BatchableContext BC) {
        // Any post-processing logic
    }    

    public void execute(SchedulableContext SC) {
        GC_LMP_TSYS_AutoSweepBatch btch = new GC_LMP_TSYS_AutoSweepBatch();
        database.executeBatch(btch,90);
    }

    //Wrapper Class definitions
    public class ResponseTSYSWrapper{
        public String transactionId;
        public List<CatCreditsRewardBalRsp> catCreditsRewardBalRsp;
        public String DatapowerError;
        public List<errors> errors;
        
        public ResponseTSYSWrapper(){}
    }
    //Maintain Response Wrapper
    public class MaintainTSYSWrapperResponse{
        public String transactionId;
        public String DatapowerError;
        public List<errors> errors;
        public String status;
        public identifiers identifiers;
        public availableAmount availableAmount;
        
        public MaintainTSYSWrapperResponse(){}
    }
    //Cat Credit Wrappers
    public class CatCreditsRewardBalRsp{
        public accountInformation accountInformation;
        public identifiers identifiers;
        public String status;
        public String transactionId;
        public meta meta;
        
        public CatCreditsRewardBalRsp(){}
    }
    public class meta{
        public List<errors> errors;
        
        public meta(){}
    }
    public class errors{
        public String code;
        public String description;
        public String message;
        
        public errors(){}
    }
    public class identifiers{
        public String virtualCardLast4;
        
        public identifiers(){}
    }
    public class accountInformation{
        public String primaryAccountNumber;
        public String expirationDate;
        public availableAmount availableAmount;
        public creditLimit creditLimit;
        
        public accountInformation(){}
    }
    public class availableAmount{
        public String value;
    }
    //MaintainWrapper
    public class MaintainTSYSWrapper{
        public String transactionId;
        public String virtualCardNumber;
        public creditLimit creditLimit;
        
        public MaintainTSYSWrapper(){}
    }

    public class creditLimit{
        public String replace_reserved_currency;
        public String value;
        public creditLimit(){}
    }

    //Request Wrapper Begin
    public class RequestWrapper{
        public String transactionId;
        public List<String> CatCardsRewardBalReq;
        public List<String> CatCreditsRewardBalReq;
        public RequestWrapper(){}
    }
}