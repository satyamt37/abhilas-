public with sharing class GC_RR_AccountProcess_Validate_Controller {
    // static variables
    @TestVisible   private static LoyaltyProgramMember lpm;
    //private static GC_RR_Countries_Config__mdt configCountry;
    @TestVisible static HttpResponse testResponse;
    
    public static String validateProcess(TA_Country__c countryRecord, String requestAction, String requestCustomerName, String requestCountryName, String requestCustomerOrginizationIdentifier, String requestDealerCode, String requestOriginApplicationName, String requestRedeemTotalCombinedCreditsBalance, String requestCatVantageRewardsPoints, String requestCatCreditsAmount, String requestOriginApplicationUserName, String requestUserEmail, String requestUserName, String requestCatrecId, List<String> requestDealerCustomerNumbers) {
        //Variable Definitions
        String sourceValue = countryRecord.Country_Code__c + '_LTY';
        Account loyaltyAccount = new Account();
        Contact rewardsContact = new Contact();
        GC_RR_Countries_Config__mdt configCountry = new GC_RR_Countries_Config__mdt();
        Boolean isRewardsContact = False;
        String response = '';
        loyaltyAccount = activeLoyaltyAccountCheck(sourceValue, requestCustomerOrginizationIdentifier);
       
        // fetch configuration fo lpm Api
        List<GC_RR_Countries_Config__mdt> configs =[SELECT Id, LMP_Validate_API_Enabled__c,CVR_2_0_Enabled__c FROM GC_RR_Countries_Config__mdt 
                                                    WHERE Country__c= :countryRecord.Country_Code__c WITH USER_MODE];
        //Check LMP_Validate_API_Enabled__c enabled     
        if(!configs.isEmpty() && configs[0].LMP_Validate_API_Enabled__c){
            configCountry =configs[0];
            if(loyaltyAccount != null || loyaltyAccount.Id != null){
                List<LoyaltyProgramMember> members =  [SELECT Id,MembershipNumber, AccountId, source__c FROM LoyaltyProgramMember
                                                       WHERE AccountId =:loyaltyAccount.Id WITH USER_MODE LIMIT 1];
                //check loyalty program memeber exists or not
                if(members.isEmpty()){
                    return 'Active CVR Account does not exist for the country.';
                }
                lpm=members[0];
            }
            
        }
        
        //Check Active CVR Account
        if(loyaltyAccount != null || loyaltyAccount.Id != null){
            if(loyaltyAccount.RR_Loyalty_Account_Status__c == 'Active'){
                //Check Rewards Contact
                rewardsContact = rewardsContactCheck(loyaltyAccount, requestUserEmail);
                if(rewardsContact != null && rewardsContact.Id != null){
                    isRewardsContact = True;                    
                }
                //Call TSYS to formulate response
                response = callTSYS(configs[0].CVR_2_0_Enabled__c, loyaltyAccount.Id, isRewardsContact, loyaltyAccount.AccountNumber, requestCustomerOrginizationIdentifier, loyaltyAccount.CurrencyIsoCode, loyaltyAccount.rr_total_Cat_Rewards_Balance__c,configCountry);
                return response;
            } else{
                return 'Active CVR Account does not exist for the country.';
            }
        } else{
            return 'Active CVR Account does not exist for the country. ';
        }
    }

    public static Account activeLoyaltyAccountCheck(String sourceValue, String requestCustomerOrginizationIdentifier){
        Account activeLoyaltyAccount = new Account();
        try{
            activeLoyaltyAccount = [SELECT Id, name, SOURCE__c, CurrencyIsoCode, RR_Loyalty_Account_Status__c, AccountNumber, rr_total_Cat_Rewards_Balance__c FROM Account WHERE recordtype.developername = 'Loyalty_Account_Type' AND RR_CCID__c = :requestCustomerOrginizationIdentifier AND SOURCE__c =: sourceValue WITH USER_MODE LIMIT 1];
            return activeLoyaltyAccount;
        } catch(exception e){
            return activeLoyaltyAccount;
        }
    }

    public static Contact rewardsContactCheck(Account loyaltyAccount, String requestUserEmail){
        Contact rewardsContact = new Contact();
        try{
            rewardsContact = [SELECT Id, Name FROM Contact WHERE (accountid =: loyaltyAccount.Id OR (account.RR_Loyalty_Account_ID__c =: loyaltyAccount.Id AND account.recordtype.developername = 'Commercial_Account_Type')) AND Contact_Type__c = 'Other' AND Role__c = 'Rewards' AND email =: requestUserEmail AND Inactive__c = false WITH USER_MODE ORDER BY account.recordtype.developername DESC LIMIT 1];
        	return rewardsContact;
        } Catch(Exception e){
            return rewardsContact;
        }
    }

    public static List<Account> relatedCatCardCheck(String loyaltyAccountID){
        List<Account> relatedCatCards = new List<Account>();
        try{
            relatedCatCards = [SELECT Id, CCAN__c FROM Account WHERE recordtype.developername = 'Commercial_Account_Type' AND  RR_Loyalty_Account_ID__c =: loyaltyAccountID and Account_Classification_TSYS__c in ('Corporate') and Product_Type_TSYS__c in ('Statement Bill', 'Invoice Bill') WITH USER_MODE];
            return relatedCatCards;
        } catch(exception e){
            return relatedCatCards;
        }
    }

    public static List<Account> relatedCatCreditCheck(String loyaltyAccountID){
        List<Account> relatedCatCredits = new List<Account>();
        try{
            relatedCatCredits = [SELECT Id, Van__c, available_amount__c FROM Account WHERE recordtype.developername = 'Virtual_Account_Type' AND  RR_Loyalty_Account_ID__c =: loyaltyAccountID and SOURCE__c like 'TSYS_VPP%' and Account_Status__c ='ACTIVE' and GC_CA_Virtual_Account_Status__c = 'ACTIVE' and Credit_Type__c in ( 'Rewards', 'Misc. Prepaids', 'Milestone Credit') and VAN__c <> null and Available_Amount__c > 0 WITH USER_MODE];
            //System.debug('[4] returned credits' + relatedCatCredits);
            return relatedCatCredits;
        } catch(exception e){
            return relatedCatCredits;
        }
    }

    
    private static String callTSYS(Boolean disableCatCardPoints, String loyaltyAccountID, Boolean isRewardsContact, String loyaltyAccountNumber, String requestCustomerOrginizationIdentifier, String loyaltyAccountCurrency, decimal totalBalance, GC_RR_Countries_Config__mdt configCountry) {
        List<Account> relatedCatCards = new List<Account>();
        List<Account> relatedCatCredits = new List<Account>();
        String Response = '';
        RestResponse res = new RestResponse();
        if (Test.isRunningTest()) {
            System.debug('No web callout for TSYS when test is running');
            return 'Test is running';
        } else {
            if(!disableCatCardPoints){
                relatedCatCards = relatedCatCardCheck(loyaltyAccountID);
            }
            relatedCatCredits = relatedCatCreditCheck(loyaltyAccountID);
            Response = callPrepaidAccount(loyaltyAccountID, relatedCatCards, relatedCatCredits, isRewardsContact, loyaltyAccountNumber, requestCustomerOrginizationIdentifier, loyaltyAccountCurrency, totalBalance, configCountry);
            return Response;
        }
    }

    public static string callPrepaidAccount(string accountId, List<Account> relatedCatCards, List<Account> relatedCatCredits, Boolean isRewardsContact, String loyaltyAccountNumber, String requestCustomerOrginizationIdentifier, String loyaltyAccountCurrency, decimal totalBalance, GC_RR_Countries_Config__mdt configCountry){
        ResponseTSYSWrapper formattedResponse = new ResponseTSYSWrapper();
        RequestWrapper requestBody = new RequestWrapper();
        List<catCreditstoApply> tempcatCreditstoApply = new List<catCreditstoApply>();
        responseWrapper res = new responseWrapper();
        List<Account> returnedCatCredits = new List<Account>();
        List<Account> returnedCatCards = new List<Account>();
        Boolean missingAccounts = false;
        string responseString = '';
        List<String> sfCatCardNumbers = new List<String>();
        List<String> sfCatCardNumbersFull = new List<String>();
        List<String> sfCatCreditNumbers = new List<String>();
        Set<String> setCatCreditNumbers = new Set<String>();
        Set<String> setCatCardNumbers = new Set<String>();
        
        for(Account a:relatedCatCards){
            sfCatCardNumbers.add(a.CCAN__c.right(4));
            sfCatCardNumbersFull.add(a.CCAN__C);
        }
        for(Account a:relatedCatCredits){
            sfCatCreditNumbers.add(a.Van__c);
        }
        
        //Confirm Transaction ID
        String timeVal = '' + DateTime.now().getTime();
        requestBody.transactionId = timeVal;
        requestBody.CatCardsRewardBalReq = sfCatCardNumbersFull;
        requestBody.CatCreditsRewardBalReq = sfCatCreditNumbers;
        //System.debug('[1] ' + json.serialize(requestBody.CatCardsRewardBalReq));
        //System.debug('[2] ' + json.serialize(requestBody.CatCreditsRewardBalReq));
        //System.debug('[3] ' + json.serialize(requestBody));
        //Set Request Variables
        String payload =  json.serialize(requestBody);
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();              
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_gettotalrewardsbalance').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        request.setEndpoint(endpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        request.setBody(payload);
        //System.debug('Request@@@@@:'+request.getBody());

        try {
            if(!Test.isRunningTest()){
                response = http.send(request);
                //System.debug('Response@@@@ '+ response.getBody().toString());
            }else{
                response = testResponse;
            }
            if(response.getStatusCode() == 200 ){
                System.debug('Response of 200');
                responseString = response.getBody();
                formattedResponse = (ResponseTSYSWrapper)JSON.deserialize(responseString, ResponseTSYSWrapper.class);
                //Loop through Cat Card Information
                Decimal catCardTotalBalance = 0;
                for(CatCardsRewardBalRsp catCard: formattedResponse.catCardsRewardBalRsp){
                    if(catCard.transactionId != null){
                        setCatCardNumbers.add(catCard.transactionId);
                        //System.debug('[Individual card info] = ' + catCard.transactionId);
                        if(catCard.rewardsBalance != null){
                            if(configCountry.CVR_2_0_Enabled__c){
                                catCardTotalBalance += 0;
                                totalBalance += 0;
                                Account recordCatCard = new Account(rewards_Balance__c = 0, AccountNumber = catCard.transactionId);
                                returnedCatCards.add(recordCatCard);
                            } else{
                                catCardTotalBalance += decimal.valueOf(catCard.rewardsBalance.available.value).round(System.RoundingMode.FLOOR);
                                totalBalance += decimal.valueOf(catCard.rewardsBalance.available.value).round(System.RoundingMode.FLOOR);
                                Account recordCatCard = new Account(rewards_Balance__c = Double.valueOf(catCard.rewardsBalance.available.value), AccountNumber = catCard.transactionId);
                                returnedCatCards.add(recordCatCard);
                            }
                        } else if(catCard.canRedeemRewards == 'false'){
                            //Closed Cat Card -> Treat as 0 Balance
                            Account recordCatCard = new Account(rewards_Balance__c = 0.00, AccountNumber = catCard.transactionId);
                       	 	returnedCatCards.add(recordCatCard);
                        } else {
                            missingAccounts = true;
                        }
                    }
                }
                //Loop through Cat Credit Information 
                for(CatCreditsRewardBalRsp catCredit: formattedResponse.catCreditsRewardBalRsp){
                    //System.debug('[Individual Credit info] = ' + catCredit.accountInformation);
                    if(catCredit.accountInformation != null && catCredit.Identifiers != null){
                        if(catCredit.Identifiers.virtualCardLast4 != null){
                            setCatCreditNumbers.add(catCredit.Identifiers.virtualCardLast4);
                        	//System.debug('[Individual Credit number] = ' + catCredit.Identifiers.virtualCardLast4);
                        }
                        //System.debug('[Individual Credit amount] = ' + catCredit.accountInformation.availableAmount.value);
                        if(catCredit.accountInformation.availableAmount != null){
                            Account recordCatCredit = new Account(AccountNumber = catCredit.accountInformation.primaryAccountNumber, Prepaid_Credit_Amount__c = Double.valueOf(catCredit.accountInformation.availableAmount.value));
                        	returnedCatCredits.add(recordCatCredit);
                            catCreditstoApply tempcatCredittoApply = new catCreditstoApply();
                            tempcatCredittoApply.catCreditsAccountNumber = catCredit.Identifiers.virtualCardLast4;
                            //Date Formatting
                                String formattedDate = Datetime.newInstance(Date.valueOf(catCredit.accountInformation.expirationDate), Time.newInstance(0, 0, 0, 0)).format('MM/dd/yyyy');
                            tempcatCredittoApply.expirationDate = formattedDate;
                            tempcatCredittoApply.amount = String.valueOf(Decimal.valueOf(catCredit.accountInformation.availableAmount.value).setScale(2));
                                
                            tempcatCreditstoApply.add(tempcatCredittoApply);
                        } else {
                            missingAccounts = true;
                        }
                    }
                }
                //Confirm returned information matches SF
                for(String accountNumber : sfCatCreditNumbers){
                    if(!setCatCreditNumbers.contains(accountNumber.right(4))){
                        //System.debug('Van missing = ' + accountNumber);
                        missingAccounts = true;
                    }
                }
                System.debug('*****');
                //System.debug('SF Credits = ' + sfCatCreditNumbers);
                //System.debug('TSYS Credits = ' + setCatCreditNumbers);
                System.debug('*****');
                for(String accountNumber : sfCatCardNumbers){
                    if(!setCatCardNumbers.contains(accountNumber)){
                        //System.debug('Cat Card missing = ' + accountNumber);
                        missingAccounts = true;
                    }
                }
                
                if(!missingAccounts){
                    decimal totalCatCreditsBalance = 0;
                    for(Account accCatCredit : returnedCatCredits){
                        totalCatCreditsBalance += accCatCredit.Prepaid_Credit_Amount__c;
                    }
                	decimal totalRewardsBalance = totalBalance + totalCatCreditsBalance;
                	
                    //Wrap the response
                    res.description = 'Validation was successful';
                    res.accountNumber = loyaltyAccountNumber;
                    res.customerOrganizationIdentifier = requestCustomerOrginizationIdentifier;
                    res.accountCurrency = loyaltyAccountCurrency;
                    res.totalCatVantagePointsBalance = string.valueof(Integer.valueOf(totalBalance));
                    res.totalCatCreditsBalance = string.valueof(totalCatCreditsBalance.setScale(2));
                    res.totalCombinedCreditsandPointsBalance = string.valueof(totalRewardsBalance);
                    res.isRewardsContact = isRewardsContact;
                    System.debug(configCountry);
                    // check lpm config if it's enabled then we will modify standard response in if block
                    if(configCountry!=null && configCountry.LMP_Validate_API_Enabled__c){
                        // added member number in response
                        res.accountNumber = lpm?.MembershipNumber;
                        Decimal pointBalance=0; 
                        Decimal currentTierSpend = 0; 
                        Integer currentTierMachineCount = 0;
                        // fetch LoyaltyMemberCurrency for lpm to count PointsBalance
                        List<LoyaltyMemberCurrency> lmcList =[SELECT Id, LoyaltyProgramCurrency.Name,LoyaltyProgramCurrency.CurrencyType, LoyaltyMemberId,LoyaltyProgramCurrencyId,PointsBalance FROM LoyaltyMemberCurrency
                                                               WHERE LoyaltyMemberId=:lpm.Id WITH USER_MODE];
                        for(LoyaltyMemberCurrency lmc :lmcList){
                            if(lmc.LoyaltyProgramCurrency.Name == 'Points' && !configCountry.CVR_2_0_Enabled__c){
                                pointBalance += lmc.PointsBalance;
                                pointBalance += catCardTotalBalance;
                            } else if(lmc.LoyaltyProgramCurrency.Name == 'Total Purchase Amount' && lmc.LoyaltyProgramCurrency.CurrencyType == 'Qualifying' && configCountry.CVR_2_0_Enabled__c){
                                currentTierSpend += lmc.PointsBalance;
                            } else if(lmc.LoyaltyProgramCurrency.Name == 'Machine Count' && lmc.LoyaltyProgramCurrency.CurrencyType == 'Qualifying' && configCountry.CVR_2_0_Enabled__c){
                                currentTierMachineCount += Integer.valueOf(lmc.PointsBalance);
                            } 
                        }
                        
                        //CVR 2.0 Non-Qualifying Points Balance will always be 0
                        if(configCountry.CVR_2_0_Enabled__c){
                            pointBalance = 0;
                            /* Tier Response Update, adding the following parameters
                                String currentMemberTier;
                                String nextMemberTier;
                                double currentTierSpend;//Above
                                integer currentTierMachineCount;//Above
                                double spendAmountNeededForTierPromotion;
                                integer machineCountNeededForTierPromotion;
                            */
                            String currentMemberTier = 'UNKNOWN';
                            String nextMemberTier = 'UNKNOWN';
                            Integer currentTierSequenceNumber = 0;
                            Decimal spendAmountNeededForTierPromotion = 0;
                            Integer machineCountNeededForTierPromotion = 0;
                            //Grab all Tiers
                            Map<Integer, LoyaltyTier> tiersBySequenceNumber = new Map<Integer, LoyaltyTier>();
                            for (LoyaltyTier tier : [SELECT Id, Name, SequenceNumber FROM LoyaltyTier WHERE LoyaltyTierGroup.LoyaltyProgram.Name = 'Cat Vantage Rewards' AND LoyaltyTierGroup.Name = 'Cat Rewards Tier Group' WITH USER_MODE ORDER BY SequenceNumber DESC]) {
                                tiersBySequenceNumber.put(tier.SequenceNumber, tier);
                            }
                            //Begin by querying all related tiers, Loyalty Program Member stored in 'lpm' variable
                            List<LoyaltyMemberTier> currentMemberTierList = new List<LoyaltyMemberTier>();
                            currentMemberTierList = [Select Id, LoyaltyMemberId, LoyaltyTierId, LoyaltyTier.Name, LoyaltyTier.SequenceNumber, EffectiveDate, TierExpirationDate, ChangeReasonType FROM LoyaltyMemberTier  WHERE LoyaltyMemberId =: lpm.Id AND EffectiveDate <= TODAY AND (TierExpirationDate = null OR TierExpirationDate >= TODAY ) WITH USER_MODE];
                             if(currentMemberTierList.size() == 1 && currentMemberTierList[0].LoyaltyTier.Name == 'Managed'){
                                currentMemberTier = currentMemberTierList[0].LoyaltyTier.Name;
                                nextMemberTier = 'None';
                                currentTierSpend = 0;
                                currentTierMachineCount = 0;
                                spendAmountNeededForTierPromotion = 0;
                                machineCountNeededForTierPromotion = 0;
                            } else if(currentMemberTierList.size() == 1 && currentMemberTierList[0].LoyaltyTier.Name != 'Managed'){
                                currentMemberTier = currentMemberTierList[0].LoyaltyTier.Name;
                                currentTierSequenceNumber =currentMemberTierList[0].LoyaltyTier.SequenceNumber;
                                LoyaltyTier nextTier = new LoyaltyTier();
                                nextTier = tiersBySequenceNumber.get(currentTierSequenceNumber+1);
                                if(nextTier != null){
                                    nextMemberTier = nextTier.Name;
                                    List<Id> qualifyingCurrencyIds = new List<Id>();
                                    for(LoyaltyMemberCurrency currencyRecord : lmcList){
                                        if(currencyRecord.LoyaltyProgramCurrency.CurrencyType == 'Qualifying'){
                                            qualifyingCurrencyIds.add(currencyRecord.LoyaltyProgramCurrencyId);
                                        }
                                    }
                                    //Grab Tier Configs to calculate tier promotion requirement
                                    List<RR_Tier_Configuration__c> tierConfigs = new List<RR_Tier_Configuration__c>();
                                    tierConfigs = [SELECT Id, Loyalty_Tier_ID__c, Threshold_Value__c, Loyalty_Program_Currency_ID__c, Loyalty_Program_Currency_ID__r.Name, source__c FROM RR_Tier_Configuration__c
                                    WHERE Loyalty_Tier_ID__c =: nextTier.ID AND Loyalty_Program_Currency_ID__c in: qualifyingCurrencyIds AND Source__c =: lpm.Source__c WITH USER_MODE];
                                    if(!tierConfigs.isEmpty()){
                                        for(RR_Tier_Configuration__c tierConfig : tierConfigs){
                                            if(tierConfig.Loyalty_Program_Currency_ID__r.Name == 'Total Purchase Amount'){
                                                spendAmountNeededForTierPromotion = tierConfig.Threshold_Value__c - currentTierSpend;
                                                if(currentTierSpend < 0){
                                                    currentTierSpend = 0;
                                                }
                                            }else if(tierConfig.Loyalty_Program_Currency_ID__r.Name == 'Machine Count'){
                                                machineCountNeededForTierPromotion = Integer.valueOf(tierConfig.Threshold_Value__c - currentTierMachineCount);
                                                if(machineCountNeededForTierPromotion < 0){
                                                    machineCountNeededForTierPromotion = 0;
                                                }
                                            }
                                        }
                                    } else{
                                        currentMemberTier = 'UNKNOWN';
                                        nextMemberTier = 'UNKNOWN';
                                        currentTierSpend = 0;
                                        currentTierMachineCount = 0;
                                        spendAmountNeededForTierPromotion = 0;
                                        machineCountNeededForTierPromotion = 0;
                                    }
                                } else {
                                    nextMemberTier = 'None';
                                    spendAmountNeededForTierPromotion = 0;
                                    machineCountNeededForTierPromotion = 0;
                                }
                            } else{
                                currentMemberTier = 'UNKNOWN';
                                nextMemberTier = 'UNKNOWN';
                                currentTierSpend = 0;
                                currentTierMachineCount = 0;
                                spendAmountNeededForTierPromotion = 0;
                                machineCountNeededForTierPromotion = 0;
                            }
                            //Populate Response Object
                            res.currentMemberTier = currentMemberTier;
                            res.nextMemberTier = nextMemberTier;
                            res.currentTierSpend = string.valueof(currentTierSpend.setScale(2));
                            res.currentTierMachineCount = currentTierMachineCount;
                            res.spendAmountNeededForTierPromotion = string.valueof(spendAmountNeededForTierPromotion.setScale(2));
                            res.machineCountNeededForTierPromotion = machineCountNeededForTierPromotion;
                        }
                        // added total point balance in response
                        res.totalCombinedCreditsandPointsBalance = string.valueof((totalCatCreditsBalance + Integer.valueOf(pointBalance)).setScale(2));
                        res.totalCatVantagePointsBalance = string.valueof(Integer.valueOf(pointBalance));
                      }
                }
            } 
            for(catCreditstoApply vppAccount :tempcatCreditstoApply){
                    for(String accountNumber : sfCatCreditNumbers){
                        if(vppAccount.catCreditsAccountNumber == accountNumber.right(4)){
                            vppAccount.catCreditsAccountNumber = accountNumber.replaceAll('.{4}', '$0-').substringBeforeLast('-');
                        }
                    }
            }
            if(!missingAccounts){
                if(isRewardsContact){
                    //Only Send list of Cat Credits when user is a rewards Contact
                    res.catCreditstoApply = tempcatCreditstoApply;
                    responseString = JSON.serialize(res);
                } else{
                    res.catCreditstoApply = new List<catCreditstoApply>();
                    responseString = JSON.serialize(res);
                }
                List<Account> vppsToUpdate = new List<Account>();
                //Update Existing VPP's if they do not match
                for(Account a:relatedCatCredits){
                    for(catCreditstoApply vppAccount :tempcatCreditstoApply){
                        if((a.VAN__c.replaceAll('.{4}', '$0-').substringBeforeLast('-') == vppAccount.catCreditsAccountNumber) && (a.Available_Amount__c != Decimal.valueOf(vppAccount.amount))){
                            a.Available_Amount__c = Decimal.valueOf(vppAccount.amount);
                            vppsToUpdate.add(a);
                        }
                    }
                }
                if(!vppsToUpdate.isEmpty()){
                    try{
                        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
            			ssv.doUpdate(vppsToUpdate);
                    }catch(Exception e){
                        return responseString = e.getMessage();
                    }
                }
            } else{
                responseString = 'Unable to get the rewards balance.';
            }
            
        } catch(System.CalloutException e) {
            //System.debug('Callout error: '+ e.getMessage());
            //System.debug(response.getBody().toString());
            
            responseString = 'Error';
            
        }
        return responseString;
    }

    //Request Wrapper Begin
    public class RequestWrapper{
        public String transactionId;
        public List<String> CatCardsRewardBalReq;
        public List<String> CatCreditsRewardBalReq;
        public RequestWrapper(){}
    }
    
    //TSYS Response Wrapper Begin
    public class ResponseTSYSWrapper{
        public String transactionId;
        public List<CatCardsRewardBalRsp> catCardsRewardBalRsp;
        public List<CatCreditsRewardBalRsp> catCreditsRewardBalRsp;
        
        public ResponseTSYSWrapper(){}
    }
    //Cat Card Wrapper
        public class CatCardsRewardBalRsp{
            public String transactionId;
            public String canRedeemRewards;
            public rewardsBalance rewardsBalance;
            
            public CatCardsRewardBalRsp(){}
        }
        public class rewardsBalance{
            public availableAmount available;
            
            public rewardsBalance(){}
        }
        public class available{
            public String value;
            
            public available(){}
        }
    //Cat Credit Wrappers
        public class CatCreditsRewardBalRsp{
            public accountInformation accountInformation;
            public identifiers identifiers;
            
            public CatCreditsRewardBalRsp(){}
        }
    public class identifiers{
            public String virtualCardLast4;
            
            public identifiers(){}
        }
        public class accountInformation{
            public String primaryAccountNumber;
            public String expirationDate;
            public availableAmount availableAmount;
            
            public accountInformation(){}
        }
        public class availableAmount{
            public String value;
        }
    
   	//Response Wrapper
    public class responseWrapper{
        public String description;
        public String accountNumber;
        public String customerOrganizationIdentifier;
        public String accountCurrency;
        public String totalCatVantagePointsBalance;
        public String totalCatCreditsBalance;
        public String totalCombinedCreditsandPointsBalance;
        public Boolean isRewardsContact;
        public List<catCreditstoApply> catCreditstoApply;
        public String currentMemberTier;
        public String nextMemberTier;
        public String currentTierSpend;
        public Integer currentTierMachineCount;
        public String spendAmountNeededForTierPromotion;
        public Integer machineCountNeededForTierPromotion;
    }
    
    public class catCreditstoApply{
        public String catCreditsAccountNumber;
        public String expirationDate;
        public String amount;
    }
   
}