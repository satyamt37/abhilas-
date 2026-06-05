public with sharing class API_CVR_AccountProcess_Redeem_Controller { 

    @TestVisible static HttpResponse testResponse; // used for test class
    
    public static final String VIRTUAL_ACCOUNT_TYPE_ID = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
    public static final String ACCOUNT_STATUS_ACTIVE ='ACTIVE';
    public static final String ACCOUNT_STATUS_EXPIRED ='EXPIRED';
    public static final String ACCOUNT_STATUS_CANCELLED ='CANCELLED';
    public static final String CAT_PREPAID_CAMPAIGN_NAME = 'Cat Prepaid Campaign';
    public static final string FOACCOUNT = 'FO';
    public static final string SUBACCOUNT = 'Sub Account';
    public static final string CREDIT_TYPE = 'Rewards';
    public static final Integer LEAP_YEARS_DAYS = 366;
    public static final Integer NON_LEAP_YEARS_DAYS = 365;
    public static final String CERTIFICATE_SEND = 'Certificate Send';
    public static final String EMAIL_CERTIFICATE_STATUS = 'Certificate Resend';
    public static final string CAT_REWARDS_TYPE = 'Cat Rewards';
    public static final string CAT_CARD_REWARDS_TYPE = 'Cat Card Rewards';
    
    public static boolean isLMPPCCRedemptionEnabled = false;
    public static LoyaltyProgramMember lpm;
    public static decimal pointBalance = 0;

    public static String validateProcess(TA_Country__c countryRecord, String requestAction, String requestCustomerName, String requestCountryName, String requestCustomerOrginizationIdentifier, String requestDealerCode, String requestOriginApplicationName, String requestRedeemTotalCombinedCreditsBalance, String requestCatVantageRewardsPoints, String requestCatCreditsAmount, String requestOriginApplicationUserName, String requestUserEmail, String requestUserName, String requestCatrecId, List<String> requestDealerCustomerNumbers) {
        //Secure Save Definition
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        //Variable Definitions
            String sourceValue = countryRecord.Country_Code__c + '_LTY';
        	String redemptionResponse = '';
            Account loyaltyAccount = new Account();
            List<Account> relatedCatCredits = new List<Account>();
            List<Account> relatedCatCards = new List<Account>();
            Contact rewardsContact = new Contact();
            Decimal calculatedCreditSum = 0;
            Decimal totalPointsBeforeRedemption = 0;//Decimal.valueOf(requestCatVantageRewardsPoints);
            Decimal pointsToRedeem = 0;
        	Boolean isRewardsContact = False;
        	Boolean hasVipCatCard = False;
        	String response = '';
        //Check Active CVR Account
        loyaltyAccount = activeLoyaltyAccountCheck(sourceValue, requestCustomerOrginizationIdentifier);
                
        //Fetch configuration for lpm Api from GC_RR_Countries_Config__mdt
        List<GC_RR_Countries_Config__mdt> countryConfig = new List<GC_RR_Countries_Config__mdt>();
        countryConfig = [Select Id, Label, Country__c, LMP_PCC_Redemption_Enabled__c, CVR_2_0_Enabled__c From GC_RR_Countries_Config__mdt Where Country__c =: countryRecord.Country_Code__c WITH USER_MODE];
        
        if(!countryConfig.isEmpty() && countryConfig[0].LMP_PCC_Redemption_Enabled__c){
            isLMPPCCRedemptionEnabled = countryConfig[0].LMP_PCC_Redemption_Enabled__c;
            if(loyaltyAccount != null || loyaltyAccount.Id != null){
                List<LoyaltyProgramMember> members =  [SELECT Id, CCID__c, source__c, CurrencyIsoCode, MembershipNumber, AccountId FROM LoyaltyProgramMember WHERE AccountId =:loyaltyAccount.Id WITH USER_MODE LIMIT 1];
                
                //Check loyalty program memeber exists or not
                if(members.isEmpty()){
                    return 'Active CVR Account does not exist for the country.';
                }
                lpm = members[0];
                
                //Fetch LoyaltyMemberCurrency for lpm to count PointsBalance
                List<LoyaltyMemberCurrency> lmcList =[SELECT Id, LoyaltyMemberId, LoyaltyProgramCurrencyId, PointsBalance FROM LoyaltyMemberCurrency WHERE LoyaltyMemberId=:lpm.Id AND LoyaltyProgramCurrency.Name='Points' WITH USER_MODE];
            	for(LoyaltyMemberCurrency lmc :lmcList){
                	//pointBalance += Integer.valueOf(lmc.PointsBalance);
                    pointBalance += (lmc.PointsBalance).round(System.RoundingMode.FLOOR);
                }
                //CVR 2.0 changes, points balance should always be 0 - Do not ever allow redemption so force points to 0
                if(countryConfig[0].CVR_2_0_Enabled__c){
                    pointBalance = 0;
                }
            }
        }
        
        if(loyaltyAccount != null || loyaltyAccount.Id != null){
            if(loyaltyAccount.RR_Loyalty_Account_Status__c == 'Active'){
                //Check Rewards Contact
                rewardsContact = rewardsContactCheck(loyaltyAccount, requestUserEmail);
                if(rewardsContact != null && rewardsContact.Id != null){
                    isRewardsContact = True;
                    relatedCatCredits = relatedCatCreditCheck(loyaltyAccount.Id);
                    //CVR 2.0 changes, points balance should always be 0 - TSYS Points should not be grabbed
                    if(!countryConfig[0].CVR_2_0_Enabled__c){
                        relatedCatCards = relatedCatCardCheck(loyaltyAccount.Id);
                    }
                    for(Account acc : relatedCatCards){
                        if(acc.VIP_Name_TSYS__c != null && acc.VIP_Name_TSYS__c != ''){
                            hasVipCatCard = True;
                        }
                    }
                    if(!(relatedCatCards.size() > 1)){
                        if(!hasVipCatCard){
                            //Perform Realtime Cat Card Balance check here
                            relatedCatCards = grabLatestCardCardBalance(loyaltyAccount, relatedCatCards, isRewardsContact, requestCustomerOrginizationIdentifier);
                            for(Account acc : relatedCatCards){
                                acc.Rewards_Balance__c = acc.Rewards_Balance__c.round(System.RoundingMode.FLOOR);
                                totalPointsBeforeRedemption += acc.Rewards_Balance__c;
                            }
                            if(!isLMPPCCRedemptionEnabled){
                            	totalPointsBeforeRedemption += loyaltyAccount.RR_Total_Cat_Rewards_Balance__c;
                            }
                            else{
                                totalPointsBeforeRedemption += pointBalance;
                            }
                            
                            //End Realtime Cat Card Balance check
                            //Don't allow Redemption for multiple Cat Cards
                            if(relatedCatCards.size() <= 1){
                                //Calculate Cat Credit Sum
                                for(Account credit : relatedCatCredits){
                                    calculatedCreditSum += credit.Available_Amount__c;
                                }
                                if(Decimal.valueOf(requestRedeemTotalCombinedCreditsBalance) > calculatedCreditSum){
                                    //We will only redeem the difference
                                    pointsToRedeem = (Decimal.valueOf(requestRedeemTotalCombinedCreditsBalance) - calculatedCreditSum).round(System.RoundingMode.CEILING);
                                    //compare rewards balance to submitted points
                                    if(totalPointsBeforeRedemption >= pointsToRedeem){
                                        //Calculate points from Cat Card vs Loyalty
                                        Decimal loyaltyPoints;
                                        if(!isLMPPCCRedemptionEnabled){
                                        	loyaltyPoints = loyaltyAccount.RR_Total_Cat_Rewards_Balance__c;
                                        }
                                        else{
                                            loyaltyPoints = pointBalance;
                                        }
                                        Decimal catCardPoints = 0;
                                        Decimal loyaltyPointsRedeem = 0;
                                        Decimal catCardPointsRedeem = 0; 
                                        
                                        if(loyaltyPoints != null && loyaltyPoints > 0){
                                                if(loyaltyPoints < pointsToRedeem){
                                                    loyaltyPointsRedeem = loyaltyPoints;
                                                } else{
                                                    loyaltyPointsRedeem = pointsToRedeem;
                                                }
                                            } 
                                        if(relatedCatCards.size() == 1){
                                            catCardPoints = relatedCatCards[0].rewards_balance__c;//5830.51
                                            if(loyaltyPointsRedeem < pointsToRedeem){
                                                catCardPointsRedeem = pointsToRedeem - loyaltyPointsRedeem;
                                            } 
                                            
                                            if(catCardPointsRedeem > 0){
                                                //update catCard
                                                GC_CA_Web_RedeemPoints.webResponse catCardResponse = updateCatCardRewardsBalance(relatedCatCards[0].CCAN__c, String.valueOf(catCardPointsRedeem));
                                                if(catCardResponse.isSuccess != null && catCardResponse.isSuccess != false){
                                                    //Redeem with Cat Card Points
                                                    redemptionResponse = redeemProcess(loyaltyAccount, relatedCatCards[0], loyaltyPointsRedeem, catCardPointsRedeem);
                                                } else {
                                                    //Error
                                                    System.debug('[DM] Cat Card API Error');
                                                    return 'Cat Card API Error';
                                                }
                                            } else{
                                                //Redeem no Cat Card Points
                                                System.debug('[DM] Redeeming no Cat Card Points');
                                                redemptionResponse = redeemProcess(loyaltyAccount, relatedCatCards[0], pointsToRedeem, 0);
                                            }   
                                        } else if(relatedCatCards.size() == 0){
                                            //Redeem no Cat Card Points
                                            System.debug('[DM] No Cat Cards Found');
                                            Account nullCatCard = new Account();
                                            redemptionResponse = redeemProcess(loyaltyAccount, nullCatCard, loyaltyPointsRedeem, 0);
                                        } else{
                                            return 'Multiple Cat Cards Detected';
                                        }
                                    } else{
                                        //Error
                                        return 'Insufficient Combined Cat Credits Balance';
                                    }
                                } else{
                                    //They already have enough Cat Credits, don't need to redeem
                                    pointsToRedeem = 0;
                                    //return 'No Redemption Necessary';
                                    redemptionResponse = 'No Redemption Necessary';
                                }
} else{
                                redemptionResponse = 'Cannot perform Redemption since multiple Cat Card accounts are linked to the CVR Account.';
                            }
                        } else{
                            redemptionResponse = 'Cannot perform Redemption since VIP Cat Card is linked to CVR Account.';
                        } 
                    } else{
                        redemptionResponse = 'Cannot perform Redemption since multiple Cat Card accounts are linked to the CVR Account.';
                    }
                } else{
                     isRewardsContact = False;
                     return 'Only Primary User (Rewards Contact) of the CVR Account can redeem.';
                }
                //Successful Redemption?
                if(redemptionResponse == 'Success' || redemptionResponse == 'No Redemption Necessary') {
                    //Response Wrapper
                    responseWrapper res = new responseWrapper();
                    List<catCreditstoApply> tempcatCreditstoApply = new List<catCreditstoApply>();
                    //Start Cat Credit Check
                    List<Account> sfCatCreditsToApply = relatedCatCreditCheck(loyaltyAccount.Id);
                    Decimal creditPointsSoFar = 0;
                    for(Account vppAccount : sfCatCreditsToApply){
                        if (creditPointsSoFar < Decimal.valueOf(requestRedeemTotalCombinedCreditsBalance)){
                            if(creditPointsSoFar + vppAccount.Available_Amount__c > Decimal.valueOf(requestRedeemTotalCombinedCreditsBalance)){
                                vppAccount.Available_Amount__c =  Decimal.valueOf(requestRedeemTotalCombinedCreditsBalance) - creditPointsSoFar;
                            }
                            
                            catCreditstoApply tempcatCredittoApply = new catCreditstoApply();
                            tempcatCredittoApply.catCreditsAccountNumber = vppAccount.Van__c.escapeHTML4().replaceAll('.{4}', '$0-').substringBeforeLast('-');
                            //Date Formatting
                            	String formattedDate = Datetime.newInstance(Date.valueOf(String.valueOf(vppAccount.Credit_Expiration_Date__c).escapeHTML4()), Time.newInstance(0, 0, 0, 0)).format('MM/dd/yyyy');
                            tempcatCredittoApply.expirationDate = formattedDate;
                            tempcatCredittoApply.amount = String.valueOf(vppAccount.Available_Amount__c.setScale(2)).escapeHTML4();
                            tempcatCreditstoApply.add(tempcatCredittoApply);
                            
                            creditPointsSoFar += vppAccount.Available_Amount__c;
                            
                        } else{
                            
                            break;
                        }
                    }
                    
                   	  //Create the rest of the response
                      res.description = 'Redemption was successful';
                      res.accountNumber = loyaltyAccount.accountNumber.escapeHTML4(); //: {CVR Account number from Step-2}
                      res.customerOrganizationIdentifier = requestCustomerOrginizationIdentifier.escapeHTML4();  //{From Input Request :      CustomerOrganizationIdentifier}
                      res.accountCurrency = loyaltyAccount.CurrencyIsoCode.escapeHTML4(); //{CVR_ISO_Currency_Code from Step-2},
                      res.totalCatVantagePointsBalance = String.valueOf(Integer.valueOf(totalPointsBeforeRedemption - pointsToRedeem)).escapeHTML4(); //: tot_avlbl_Points_Bal_b4_redemption - Points_to_redeem 
                      res.totalCatCreditsBalance = String.valueOf((calculatedCreditSum + pointsToRedeem).setScale(2)).escapeHTML4(); //: tot_avlbl_Cat_Credits_b4_redemption + Points_to_redeem  ,
                      res.totalCombinedCreditsandPointsBalance = String.valueOf(totalPointsBeforeRedemption + calculatedCreditSum).escapeHTML4(); //: totalCatVantagePointsBalance + totalCatCreditsBalance
                      res.isRewardsContact = isRewardsContact; //: {is_Rewards_Contact from Step-4}
                   	  res.catCreditstoApply = tempcatCreditstoApply;
                    response = JSON.serialize(res);
                    
                } else  {
                    response = redemptionResponse;
                } 
                
                return response;
            } else{
                return 'Active CVR Account does not exist for the country.';
            }
        } else{
            return 'Active CVR Account does not exist for the country. ';
        }
    }
    
    public static List<Account> grabLatestCardCardBalance(Account ltyAcc, List<Account> relatedCatCards, Boolean isRewardsContact, String requestCustomerOrginizationIdentifier){
        List<Account> returnRelatedCatCards = new List<Account>();
        //Start Callout
        formattedResponseTSYSWrapper formattedResponse = new formattedResponseTSYSWrapper();
        RequestWrapper requestBody = new RequestWrapper();
        	//Variable Definitions
        	List<String> sfCatCardNumbersFull = new List<String>();
        	String newTransactionID = '' + DateTime.now().getTime();
        	string responseString = '';
        	Decimal totalBalance = 0;
        
        for(Account a:relatedCatCards){
            sfCatCardNumbersFull.add(a.CCAN__C);
        }
        
        requestBody.transactionId = newTransactionID;
        requestBody.CatCardsRewardBalReq = sfCatCardNumbersFull;
        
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
                formattedResponse = (formattedResponseTSYSWrapper)JSON.deserialize(responseString, formattedResponseTSYSWrapper.class);
                //system.debug(formattedResponse);
                //system.debug('[credit]' + formattedResponse.catCreditsRewardBalRsp);
                //System.debug('[Credits returned] = ' + formattedResponse.catCreditsRewardBalRsp.size());
                //Loop through Cat Card Information
                for(CatCardsRewardBalRsp catCard: formattedResponse.catCardsRewardBalRsp){
                    for(Account catCardSF: relatedCatCards){
                        if(catCard.transactionId != null){
                        	//System.debug('[Individual card info] = ' + catCard.transactionId);
                            if(catCard.rewardsBalance != null && catCardSF.CCAN__c.right(4) == catCard.transactionId){
                                totalBalance += decimal.valueOf(catCard.rewardsBalance.available.value).round(System.RoundingMode.FLOOR);
                                catCardSF.rewards_Balance__c = Double.valueOf(catCard.rewardsBalance.available.value);
                                //Account recordCatCard = new Account(rewards_Balance__c = Double.valueOf(catCard.rewardsBalance.available.value), AccountNumber = catCard.transactionId);
                                returnRelatedCatCards.add(catCardSF);
                        	}
                    	}
                        
                    }
                
                    
                }
            } 
        } Catch(Exception e){
            System.debug('Exception on line 206 - Cat Card Tsys Callout');
        }
        
        //End Callout
        return returnRelatedCatCards;
    }

    public static String redeemProcess(Account ltyAcc, Account catCardAcc, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard){
        // Capture Response Time Start
        long startTime = System.currentTimeMillis();
        String operation;
        String status;
        String message;
        String statusCode; 
        Integer responseTime; 
        
        // Class and Method Definitions
        String className = 'API_CVR_AccountProcess_Redeem_Controller';
        String methodName = 'redeemProcess';

        String loyaltyAccountId = ltyAcc.Id;
        String catCardAccountId = '';
        if(catCardAcc != null){
             catCardAccountId = catCardAcc.Id;
        }
        if(redeemAmountFromLoyalty >= 0 && redeemAmountFromCatCard >= 0){
            // 1. Create Cat Rewards transaction or Transaction Journal according to config LMP_PCC_Redemption_Enabled__c
            RR_Rewards_Transaction__c xaction = null;
            TransactionJournal xjournal = null;
            
             // 2. Create VPP Account
            Account vppAccount = createVirtualAccountShare(
                loyaltyAccountId,
                redeemAmountFromLoyalty,
                redeemAmountFromCatCard
            );
            
            // 3. Quick unsuccessful exit if Virtual Account (VPP) was not created
            if (vppAccount == null) {
                // Indicates there is an error
                return 'Failure';
            }
            // 4. Callout to TSYS first
            String response = 'Error in TSYS Callout';
            try{
                response = callTSYS(vppAccount);
            } catch(Exception e){
                return e.getMessage();
            }
           	
            if(response != 'Error in TSYS Callout'){
                vppAccount.Van__c = response;
            } else {
                vppAccount.Van__c = null;
                vppAccount.Error_Messages__c = 'Error in TSYS Callout';
            }
                
            if (redeemAmountFromLoyalty > 0) {
                try{
                    if(!isLMPPCCRedemptionEnabled){
                        xaction = createRewardsTransactionShare(
                            loyaltyAccountId,
                            redeemAmountFromLoyalty
                        ); 
                        
                        if(xaction != null){
                        //Secure Save Definition
                            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                            try{
                                ssv.doInsert(vppAccount);
                            } catch(Exception e){
                                long endTime = System.currentTimeMillis();
                                operation = 'Insertion';
                                status = '';
                                message = e.getMessage();
                                statusCode = '';
                                responseTime = (Integer)(endTime - startTime);
                                API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                                return e.getMessage();
                            }
                        } else{
                            return 'Error in Redemption Process';
                        }
                    }
                    else{
                        xjournal = createTransactionJournalShare(
                            loyaltyAccountId,
                            redeemAmountFromLoyalty
                        );
                        if(xjournal != null){
                        //Secure Save Definition
                            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                            try{
                                ssv.doInsert(vppAccount);
                            } catch(Exception e){
                                //long endTime = System.currentTimeMillis();
                                //operation = 'Insertion';
                                //status = '';
                                //message = e.getMessage();
                                //statusCode = '';
                                //responseTime = (Integer)(endTime - startTime);
                                API_CVR_Integration_Logs.log(className, methodName, 'Insertion', '', e.getMessage(), '', (Integer)(System.currentTimeMillis() - startTime));
                                return e.getMessage();
                            }
                        } else{
                            return 'Error in Redemption Process';
                        }
                    }
                    
                } catch(Exception e){
                    //long endTime = System.currentTimeMillis();
                    //operation = 'Insertion';
                    //status = '';
                    //message = e.getMessage();
                    //statusCode = '';
                    //responseTime = ;
                    API_CVR_Integration_Logs.log(className, methodName, 'Insertion', '', e.getMessage(), '', (Integer)(System.currentTimeMillis() - startTime));
                    return e.getMessage();
                }
            } else if(redeemAmountFromLoyalty == 0 && redeemAmountFromCatCard > 0){
                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                try{
                    ssv.doInsert(vppAccount);
                } catch(Exception e){
                    long endTime = System.currentTimeMillis();
                    operation = 'Insertion';
                    status = '';
                    message = e.getMessage();
                    statusCode = '';
                    responseTime = (Integer)(endTime - startTime);
                    API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                    return e.getMessage();
                }
            }
        
            // 5. Create Rewards Redemption details
            // Validation Rule: Virtual Account (VPP) is mandatory for Redemption Details.
            List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>();
            if(!isLMPPCCRedemptionEnabled){
                if (redeemAmountFromLoyalty > 0 && xaction != null) {
                    System.debug('[DM] Creating Redemption Detail');
                    RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                        RR_Redemption_Date__c = Date.today(),
                        RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                        RR_Cat_Reward_Transaction_ID__c = xaction.ID,
                        RR_Redemption_Bucket_Amount__c = redeemAmountFromLoyalty,
                        RR_Virtual_Account__c = vppAccount.ID,
                        // Currency of VPP should have been associated with Loyalty Account's currency already
                        CurrencyIsoCode = vppAccount.CurrencyIsoCode
                    );
                    detailList.add(loyaltyRewardsDetail);
                }
            }
            else{
                    if (redeemAmountFromLoyalty > 0 && xjournal != null) {
                    System.debug('[DM] Creating Redemption Detail');
                    RR_Rewards_Redemption_Detail__c loyaltyRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                        RR_Redemption_Date__c = Date.today(),
                        RR_Redemption_Bucket__c = CAT_REWARDS_TYPE,
                        RR_Transaction_Journal_ID__c = xjournal.Id,
                        RR_Redemption_Bucket_Amount__c = redeemAmountFromLoyalty,
                        RR_Virtual_Account__c = vppAccount.ID,
                        // Currency of VPP should have been associated with Loyalty Account's currency already
                        CurrencyIsoCode = vppAccount.CurrencyIsoCode
                    );
                    detailList.add(loyaltyRewardsDetail);
                }
            }
            
            if (String.isNotBlank(catCardAccountId) && redeemAmountFromCatCard > 0) {
                RR_Rewards_Redemption_Detail__c catCardRewardsDetail = new RR_Rewards_Redemption_Detail__c(
                    RR_Redemption_Date__c = Date.today(),
                    RR_Redemption_Bucket__c = CAT_CARD_REWARDS_TYPE,
                    RR_Redemption_Bucket_Amount__c = redeemAmountFromCatCard,
                    RR_Cat_Card_Corp_Account__c = catCardAccountId,
                    RR_Virtual_Account__c = vppAccount.ID,
                    // Currency of VPP should have been associated with Loyalty Account's currency already
                    CurrencyIsoCode = vppAccount.CurrencyIsoCode
                );
                detailList.add(catCardRewardsDetail);
            }
            if (detailList.size() > 0) {
                try{
                    createRewardsRedemptionDetailShare(loyaltyAccountId, detailList);
                } catch(Exception e){
                    return e.getMessage();
                }
            }
            // Indicates everything succeeded
            if(vppAccount.Van__c == null){
                return 'Failure';
            } else{
            	return 'Success';
            }

        }else{
                return 'Error in Redemption Process';
            }
    }
	
    //Create Transaction Journal
    public static TransactionJournal createTransactionJournalShare(String loyaltyAccountId, Decimal redeemAmountFromLoyalty){
        long startTime = System.currentTimeMillis();
        JournalType journalType = [SELECT Id, Name From JournalType Where Name = 'Redemption' WITH USER_MODE LIMIT 1];
        LoyaltyProgram loyaltyProgm = [SELECT Id, Name From LoyaltyProgram Where Name = 'Cat Vantage Rewards' WITH USER_MODE LIMIT 1];
        TransactionJournal xjournal = new TransactionJournal();
        TransactionJournal recordedXjournal = null;
        try {
            
            //Update Activate Date to match GMT Timezone
            DateTime now = DateTime.now();
            Timezone tz = UserInfo.getTimeZone();

            if(tz.getDisplayName() != 'GMT'){
                integer offset = tz.getOffset(now) * -1;
                now = now.addSeconds(offset/1000);
            }
            //Create Transaction Journal record
            xjournal.CCID__c = lpm.CCID__c;
            xjournal.ActivityDate = now;
            xjournal.TransactionAmount = redeemAmountFromLoyalty;
            xjournal.Source__c = lpm.source__c;
            xjournal.JournalTypeId = journalType.Id;
            xjournal.CurrencyIsoCode = lpm.CurrencyIsoCode;
            xjournal.LoyaltyProgramId = loyaltyProgm.Id;
            xjournal.MemberId = lpm.Id;
            xjournal.Status = 'Pending';
			/*
                //Secure Save Definition
                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                ssv.doInsert(xjournal);
			*/
            Boolean successRedeemed = false;
            if(Test.isRunningTest()){
                successRedeemed = true;
            }else{
               successRedeemed = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(xjournal);
            }

            if(successRedeemed){
               String expectedExtTransNumber =  String.valueOf(xjournal.CCID__c) + '_' + String.valueOf(xjournal.ActivityDate).replaceAll('[^0-9]', '');
                try {
                    recordedXjournal = [
                        SELECT ID, Name
                        FROM TransactionJournal
                        WHERE ExternalTransactionNumber = :expectedExtTransNumber
                        WITH SECURITY_ENFORCED
                    ];
        		} catch(Exception e) {
            		System.debug('Generic Catch Error');
        		}
            }
            if(Test.isRunningTest()){
                recordedXjournal = xjournal;
            }
        } catch(Exception e) {
            System.debug('Generic Catch Error');
        }
        if (recordedXjournal == null) {
            return null;
        }
        return recordedXjournal;
    }
    
    //
    public static RR_Rewards_Transaction__c createRewardsTransactionShare(String loyaltyAccountId, Decimal redeemAmountFromLoyalty) {
        long startTime = System.currentTimeMillis();
        // 1. Get Loyalty Account from DB
        Account acc = null;
        try {
            acc = [
                SELECT ID, AccountNumber, CurrencyIsoCode, SOURCE__c, RR_CCID__c, RR_Total_Cat_Rewards_Balance__c
                FROM Account
                WHERE ID = :loyaltyAccountId
                WITH SECURITY_ENFORCED
            ];
        } catch(Exception e) {
            System.debug('Generic Catch Error');
        }
        if (acc == null) {
            return null;
        }

        // 2. Create new Rewards Transaction object
        RR_Rewards_Transaction__c xaction = new RR_Rewards_Transaction__c(
            RR_Loyalty_Account_ID__c = acc.ID,
            Source__c = acc.SOURCE__c,
            RR_CCID__c = acc.RR_CCID__c,
            RR_Transaction_Date__c = Date.today(),
            RR_Reward_Transaction_Type__c = 'Redemption',
            RR_Reward_Units_Earned__c = -1 * redeemAmountFromLoyalty,  // Insert as negative
            RR_Processing_Status__c = 'Processed',
            RR_Processing_Date__c = Datetime.now(),
            CurrencyIsoCode = acc.CurrencyIsoCode
        );

        // 3. Insert new Rewards Transaction object securely
        //Secure Save Definition
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        try{
            ssv.doInsert(xaction);
        }
        catch(Exception e){
            long endTime = System.currentTimeMillis();
            String operation = 'Insertion';
            String status = '';
            String message = e.getMessage();
            String statusCode = '';
            Integer responseTime = (Integer)(endTime - startTime);
            API_CVR_Integration_Logs.log('API_CVR_AccountProcess_Redeem_Controller', 'createRewardsTransactionShare', operation, status, message, statusCode, responseTime);
        	System.debug('Generic Catch Error');
        }

        
        Decimal totalBalance = 0;
        if (acc.RR_Total_Cat_Rewards_Balance__c != null) {
            totalBalance = acc.RR_Total_Cat_Rewards_Balance__c;
        }

        // 4. Update RR_Total_Cat_Rewards_Balance__c field of Loyalty Account securely
        Decimal updatedBalance = totalBalance + xaction.RR_Reward_Units_Earned__c;

        acc.RR_Total_Cat_Rewards_Balance__c = updatedBalance;
        ssv.doUpdate(acc);

        // 5. Get Rewards Transaction Number (i.e. AutoNumber generated after insert)
        RR_Rewards_Transaction__c recordedXaction = null;
        try {
            recordedXaction = [
                SELECT ID, Name
                FROM RR_Rewards_Transaction__c
                WHERE ID = :xaction.ID
                WITH SECURITY_ENFORCED
            ];
        } catch(Exception e) {
            System.debug('Generic Catch Error');
        }
        if (recordedXaction == null) {
            return null;
        }
        return recordedXaction;
    }

    public static Account createVirtualAccountShare(String loyaltyAccountId, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard) {
        // 1. Get Loyalty Account from DB
        Account acc = null;
        try {
            acc = [
                SELECT ID, Name, CurrencyIsoCode, Dealer_Name__c,Dealer_Code_del__c , SOURCE__c, RR_CCID__c, DCN__c
                FROM Account
                WHERE ID = :loyaltyAccountId
                WITH SECURITY_ENFORCED
            ];
        } catch(Exception e) {
            System.debug('Generic Catch Error');
        }
        if (acc == null) {
            return null;
        }

        // 2. Calculate expiration date, taking the leap years into consideration
        Integer expirationDays = 0;
        Datetime todayDate = System.now();
        Datetime nextYearToday = todayDate.addYears(1);
        Boolean isThisYearLeap = Date.isLeapYear(todayDate.Year());
        Boolean isNextYearLeap = Date.isLeapYear(nextYearToday.Year());
        
        // TODO: This doesn't look exactly right. Double-check!!!
        if (isThisYearLeap && todayDate.Month() <= 2) {
            expirationDays = LEAP_YEARS_DAYS + 1;
        } else if (isNextYearLeap && todayDate.Month() >= 2) {
            expirationDays = LEAP_YEARS_DAYS + 1;
        } else {
            expirationDays = NON_LEAP_YEARS_DAYS + 1;
        }   

        // 3. Populate fields for VPP account
        String arCountry = acc.SOURCE__c.left(2);
        Decimal totalRedeemAmount = redeemAmountFromLoyalty + redeemAmountFromCatCard;
        Account vppAccount = new Account(
            RecordTypeId = VIRTUAL_ACCOUNT_TYPE_ID,
            RR_Loyalty_Account_ID__c = acc.ID,
            ParentId = acc.ID,
            Name = acc.Name,
            Account_AR_Country__c = arCountry,
            Prepaid_Currency__c = acc.CurrencyIsoCode,
            CurrencyIsoCode = acc.CurrencyIsoCode,
            Email_to_send_Certificate__c = getContactEmailShare(acc.ID),
            Customer_Contact_Name__c = getContactName(acc.ID),
            Phone_Number__c = (getContactMobileShare(acc.ID) != null) ? getContactMobileShare(acc.ID) : '',
            Account_Status__c = ACCOUNT_STATUS_ACTIVE,
            Credit_Expiration_Date__c = Date.today().addDays(expirationDays - 1).addYears(1),
            Effective_Start_Date__c = Date.today().addDays(0),
            Prepaid_Credit_Amount__c = totalRedeemAmount,  // TODO: Sanity check!!!
            Available_Amount__c = totalRedeemAmount,   // TODO: Sanity check!!!
            GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND,
            //Program_Name__c = acc.Name,
            Dealer_Name__c = String.isBlank(acc.Dealer_Name__c) ? system.label.GC_TYSYS_None : acc.Dealer_Name__c,
            Credit_Type__c = CREDIT_TYPE,
            TYSYS_Callout__c = true,
            RR_CCID__c = String.isBlank(acc.RR_CCID__c) ? '' : acc.RR_CCID__c,
            DCN__c = String.isBlank(acc.DCN__c) ? '' : acc.DCN__c,
            RR_Loyalty_Origination__c = 'PCC Redemption'
        );

        if(!String.isBlank(acc.Dealer_Code_del__c)){
            vppAccount.Dealer_Code_del__c = acc.Dealer_Code_del__c;
            vppAccount.Dealer_Code__c = acc.Dealer_Code_del__c;
        }
        

        // 4. Get PAN from country object
        
        //QueryEditor queryCountryResult = new QueryEditor('TA_Country__c', 'WHERE Country_Code__c =\''+ arCountry + '\'');
        List<TA_Country__c> countryList = [Select Id, GC_CA_PAN__c, GC_CA_Rewards_Source_DB__c FROM TA_Country__c WHERE Country_Code__c =: arCountry WITH USER_MODE];
        
        if (countryList.size() > 0) {
            if (countryList[0].GC_CA_PAN__c != null) {
                //  Get accountName for PAN from country object
                //QueryEditor queryPANAccountResult = new QueryEditor('Account', 'WHERE AccountNumber =\''+ countryList[0].GC_CA_PAN__c + '\'');
                List<Account> accountList = [Select Id, Name From Account WHERE AccountNumber =: countryList[0].GC_CA_PAN__c WITH USER_MODE];
                vppAccount.Program_Name__c = accountList.size() > 0 ? accountList[0].Name : '';
                vppAccount.PAN__c = countryList[0].GC_CA_PAN__c;
            }
            if (countryList[0].GC_CA_Rewards_Source_DB__c != null) {
                vppAccount.SOURCE__c = countryList[0].GC_CA_Rewards_Source_DB__c;
            }
        }

        // 5. Insert new VPP Account object securely
        //secureSave.doInsert(vppAccount);
        return vppAccount;
    }

    public static void createRewardsRedemptionDetailShare(String loyaltyAccountId, List<RR_Rewards_Redemption_Detail__c> detailList) {
        long startTime = System.currentTimeMillis();
        // 1. Get Loyalty Account from DB
        Account acc = null;
        try {
            acc = [
                SELECT ID, SOURCE__c
                FROM Account
                WHERE ID = :loyaltyAccountId
                WITH SECURITY_ENFORCED
            ];
        } catch(Exception e) {
            System.debug('Generic Catch Error');
        }
        // 2. Sanitize RR_Rewards_Redemption_Detail__c objects to pass through validation rules
        List<RR_Rewards_Redemption_Detail__c> sanitizedDetails = new List<RR_Rewards_Redemption_Detail__c>();
        for (RR_Rewards_Redemption_Detail__c detail : detailList) {
            if (detail.RR_Redemption_Bucket__c == CAT_CARD_REWARDS_TYPE) {
                String catCardAccountId = detail.RR_Cat_Card_Corp_Account__c;
                Account catCardAccount = [
                    SELECT ID, CurrencyIsoCode
                    FROM Account
                    WHERE ID = :catCardAccountId
                    WITH SECURITY_ENFORCED
                ];
                detail.CurrencyIsoCode = catCardAccount.CurrencyIsoCode;
            } else if (detail.RR_Redemption_Bucket__c == CAT_REWARDS_TYPE) {
                System.debug('Redemption Bucket: ' + CAT_REWARDS_TYPE);
            } else {
                throw new AuraHandledException('Invalid Redemption Bucket: ' + detail.RR_Redemption_Bucket__c);
            }
            // Also, update Source__c from Loyalty Account
            if (acc != null) {
                detail.Source__c = acc.SOURCE__c;
            }
            sanitizedDetails.add(detail);
        }
        // 3. Insert sanitized RR_Rewards_Redemption_Detail__c objects securely
        //Secure Save Definition
        	GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        try{
            ssv.doInsert(sanitizedDetails);
        } catch(Exception e){
            long endTime = System.currentTimeMillis();
            String operation = 'Insertion';
            String status = '';
            String message = e.getMessage();
            String statusCode = '';
            Integer responseTime = (Integer)(endTime - startTime);
            API_CVR_Integration_Logs.log('API_CVR_AccountProcess_Redeem_Controller', 'createRewardsRedemptionDetailShare', operation, status, message, statusCode, responseTime);
            System.debug('Generic Catch Error - Redemption Detail Insert');
        }
    }

    private static String callTSYS(Account vppAccount) {
        String Response = '';
        if (Test.isRunningTest()) {
            System.debug('No web callout for TSYS when test is running');
        } else {
            Response = callPrepaidAccount(vppAccount);
        }
        return Response;
    }

    public static string callPrepaidAccount(Account vppAccount){//Account virtualAccount){
        List<Account> lstAccounts = new List<Account>();
        if(vppAccount != null){
            lstAccounts.add(vppAccount);
        }
        final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        string responseString = '';
        String payload =  getAccounts(lstAccounts);
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();              
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_virtualacctnbrcardsync').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        request.setEndpoint(endpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        
        request.setBody(payload);
        try {
            if(!Test.isRunningTest()){
                response = http.send(request);
            }
            if(response.getStatusCode() == 200 ){
                responseString = response.getBody();
                ResponseTSYSWrapper formattedResponse = (ResponseTSYSWrapper)JSON.deserialize(responseString, ResponseTSYSWrapper.class);
                responseString = formattedResponse.virtualCardNumber == null || formattedResponse.virtualCardNumber == '' ? 'Error in TSYS Callout' : formattedResponse.virtualCardNumber;
            } else {
                responseString = 'Error in TSYS Callout';
            }
            
        } catch(System.CalloutException e) {
                responseString = 'Error in TSYS Callout';
        }
        return responseString;
    }

    public static Account activeLoyaltyAccountCheck(String sourceValue, String requestCustomerOrginizationIdentifier){
        Account activeLoyaltyAccount = new Account();
        String santizedCCID = String.escapeSingleQuotes(requestCustomerOrginizationIdentifier);
        String santizedSource = String.escapeSingleQuotes(sourceValue);
        try{
            activeLoyaltyAccount = [SELECT Id, name, accountNumber, SOURCE__c, CurrencyIsoCode, RR_Loyalty_Account_Status__c, RR_Total_Cat_Rewards_Balance__c FROM Account WHERE recordtype.developername = 'Loyalty_Account_Type' AND RR_CCID__c = :requestCustomerOrginizationIdentifier AND SOURCE__c =: sourceValue WITH USER_MODE LIMIT 1];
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

    public static List<Account> relatedCatCreditCheck(String loyaltyAccountID){
        List<Account> relatedCatCredits = new List<Account>();
        try{
            relatedCatCredits = [SELECT Id, Van__c, Available_Amount__c, Credit_Expiration_Date__c FROM Account WHERE recordtype.developername = 'Virtual_Account_Type' AND  RR_Loyalty_Account_ID__c =: loyaltyAccountID and SOURCE__c like 'TSYS_VPP%' and Account_Status__c ='ACTIVE' and GC_CA_Virtual_Account_Status__c = 'ACTIVE' and Credit_Type__c in ( 'Rewards', 'Misc. Prepaids', 'Milestone Credit') and VAN__c <> null and Available_Amount__c > 0 WITH USER_MODE ORDER BY Credit_Expiration_Date__c ASC];
            return relatedCatCredits;
        } catch(exception e){
            return relatedCatCredits;
        }
    }

    public Static String getContactName(String loyaltyAccountId) {
        try {
            List<Contact> contactName = [
                SELECT Name
                FROM Contact
                WHERE (
                    (AccountId = :loyaltyAccountId)
                    OR
                    (
                        Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
                        AND
                        Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                    )
                )
                AND Contact_Type__c = 'Other'
                AND Role__c = 'Rewards'
                AND Email <> null
                AND Inactive__c = false
                WITH SECURITY_ENFORCED
                ORDER BY Account.RecordType.DeveloperName DESC
                LIMIT 1
            ];
            if (!contactName.isEmpty()) {
                return contactName[0].Name;
            }
            return null;
        } catch(Exception e) {
            System.debug('Generic Catch Error');
            return null;
        }
    }

    public Static String getContactEmailShare(String loyaltyAccountId) {
        try {
            List<Contact> contactEmails = [
                SELECT Email
                FROM Contact
                WHERE (
                    (AccountId = :loyaltyAccountId)
                    OR
                    (
                        Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
                        AND
                        Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                    )
                )
                AND Contact_Type__c = 'Other'
                AND Role__c = 'Rewards'
                AND Email <> null
                AND Inactive__c = false
                WITH SECURITY_ENFORCED
                ORDER BY Account.RecordType.DeveloperName DESC
                LIMIT 1
            ];
            if (!contactEmails.isEmpty()) {
                return contactEmails[0].Email;
            }
            return null;
        } catch(Exception e) {
            System.debug('Generic Catch Error');
            return null;
        }
    }

    public Static String getContactMobileShare(String loyaltyAccountId) {
        try {
            Contact contactData = [
                SELECT Email,  Mobile_Country_Code__c, MobilePhone
                FROM Contact
                WHERE (
                    (AccountId = :loyaltyAccountId)
                    OR
                    (
                        Account.RR_Loyalty_Account_ID__c = :loyaltyAccountId
                        AND
                        Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                    )
                )
                AND Contact_Type__c = 'Other'
                AND Role__c = 'Rewards'
                AND Email <> null
                AND Inactive__c = false
                WITH SECURITY_ENFORCED
                ORDER BY Account.RecordType.DeveloperName DESC
                LIMIT 1
            ];
            if (contactData.Mobile_Country_Code__c != null && contactData.MobilePhone != null) {
                String mobileCountryCode = contactData.Mobile_Country_Code__c;
                String mobileToReturn = mobileCountryCode.substringBetween('(',')') + ' ' + contactData.MobilePhone;
                return mobileToReturn;
            }
            return null;
        } catch(Exception e) {
            System.debug('Generic Catch Error');
            return null;
        }
    }

    public static List<Account> relatedCatCardCheck(String loyaltyAccountID){
        List<Account> relatedCatCards = new List<Account>();
        try{
            relatedCatCards = [SELECT Id, CCAN__c, Rewards_Balance__c, VIP_Name_TSYS__c FROM Account WHERE recordtype.developername = 'Commercial_Account_Type' AND  RR_Loyalty_Account_ID__c =: loyaltyAccountID and Account_Classification_TSYS__c in ('Corporate') and Product_Type_TSYS__c in ('Statement Bill', 'Invoice Bill') WITH USER_MODE];
            return relatedCatCards;
        } catch(exception e){
            return relatedCatCards;
        }
    }

    public static GC_CA_Web_RedeemPoints.webResponse updateCatCardRewardsBalance(String cardNum, String redeemAmount) {
        try {
            Map<String, Object> paramMap = new Map<String, Object>{
                'cardNumber' => String.valueOf(cardNum),
                'rewardsValue' => String.valueOf(redeemAmount)
            };
            GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = GC_CA_Web_RedeemPoints.submitRedemption(paramMap);
            return rewardsUpdateResponse;
        } catch(Exception e) {
            System.debug('Generic Catch Exception');
            return null;
        }
    }

    //Format TSYS Callout Body
        public static String getAccounts(List<Account> scopeList)
        {
            
            Account acc = scopeList[0];
            //Map<Id, Account> accountsMap = new Map<Id, Account>();
            String accountName;
            String country;
            String dealername;
            String programname;
            String Email;
            Map<String,string> accountcountryMap = new Map<String,String>();
            
            /*
            for(Account acc:scopeList)
            {
                if(!accountsMap.containsKey(acc.name)){
                    accountsMap.put(acc.name, acc);
                    //accountcountryMap.put(acc.name,acc.Account_AR_Country__c);
                }
            }*/
            
            Map<String,TA_Country__c> countrycodeTAcountryMap = new Map<String,TA_Country__c>();
            
            for(TA_Country__c tc: [Select Country_Code__c,ProcessingModel__c,Processing_Id__c,FinanceId__c from TA_Country__c where Country_Code__c=:acc.Account_AR_Country__c WITH USER_MODE]){
                countrycodeTAcountryMap.put(tc.Country_Code__c,tc);   
            }
                     
            String timVal = '' + DateTime.now().getTime();
            
            JSONGenerator gen = JSON.createGenerator(true);        
            gen.writeStartObject();        
         
            gen.writeObjectField('transactionId', timVal);
            //gen.writeFieldName('Accounts');
            //gen.writeStartArray();
            
           
                accountname = acc.name;
                country = acc.Account_AR_Country__c;
                dealername = acc.Dealer_Name__c;
                programname= acc.Program_Name__c;
                Email=acc.Email_to_send_Certificate__c;                
                //gen.writeStartObject();       
                //gen.writeObjectField('AccountId',acc.Id);
                if(acc.Credit_Expiration_Date__c == null){
                    gen.writeNullField('effectiveEndDate');
                }
                else{
                    gen.writeObjectField('effectiveEndDate',acc.Credit_Expiration_Date__c); 
                }
                
                if(acc.Account_Status__c == null){
                    gen.writeNullField('statusType');
                }
                else{
                    gen.writeObjectField('statusType',acc.Account_Status__c);
                   }
               
                gen.writeFieldName('allowedAuthorizationLimits');
                gen.writeStartObject();       
                gen.writeObjectField('authorizationAmountIndicator','false');
                gen.writeEndObject();
                
                if(acc.Credit_Expiration_Date__c == null){
                    gen.writeNullField('settlementDate');
                }
                else{
                    gen.writeObjectField('settlementDate',formatDate(acc.Credit_Expiration_Date__c.addDays(2)));/* (Date should be formatted as YYYY-MM-DD) */
                }
                                    
                if (countrycodeTAcountryMap.containsKey(country)){
                    if(countrycodeTAcountryMap.get(country).ProcessingModel__c == null){
                        gen.writeNullField('processingModel');
                    }
                    else{
                        gen.writeObjectField('processingModel', countrycodeTAcountryMap.get(country).ProcessingModel__c);
                    }
                } 
                
                // system.debug('accountname@@@ ' + accountname);
                // system.debug('accountname length@@@ ' + accountname.length());
                
                // system.debug('Email@@@ ' + Email);
                // system.debug('Email length@@@ ' + Email.length());
                
                if(accountname != null && accountname.length() > 16){
                    accountName = acc.Name.subString(0,16);
                }
              
                gen.writeObjectField('customerName',accountName);
                
                if (countrycodeTAcountryMap.containsKey(country)){
                    if(countrycodeTAcountryMap.get(country).Processing_Id__c == null){
                        gen.writeNullField('processingId');
                    }
                    else{
                        gen.writeObjectField('processingId', countrycodeTAcountryMap.get(country).Processing_Id__c);
                    }
                }
                
                
                if(acc.Effective_Start_Date__c == null){
                    gen.writeNullField('effectiveStartDate');
                }
                else{
                    gen.writeObjectField('effectiveStartDate',formatDate(acc.Effective_Start_Date__c)); /* (Date should be formatted as YYYY-MM-DD)*/
                     }
              
                gen.writeFieldName('creditLimit');
                gen.writeStartObject();       
                gen.writeObjectField('currency',acc.CurrencyIsoCode);
                
                if(acc.Prepaid_Credit_Amount__c == null){
                    gen.writeNullField('value');
                }
                else{
                    gen.writeObjectField('value',string.valueof(acc.Prepaid_Credit_Amount__c.setScale(2)));
                }
                
                gen.writeEndObject();
                
                if (countrycodeTAcountryMap.containsKey(country)){
                    if(countrycodeTAcountryMap.get(country).FinanceId__c == null){
                        gen.writeNullField('financeId');
                    }
                    else{
                        gen.writeObjectField('financeId', countrycodeTAcountryMap.get(country).FinanceId__c);
                    }
                }
                
                
                if(acc.PAN__c == null){
                    gen.writeNullField('cardNumber');
                }
                else{
                    gen.writeObjectField('cardNumber',acc.PAN__c);
                }          
                gen.writeFieldName('allowedAuthorizationMethods');
                gen.writeStartObject(); 
                gen.writeObjectField('creditAdjustment','true');
                gen.writeObjectField('eCommerce','true');
                gen.writeObjectField('returnAuthorization','true');
                gen.writeObjectField('mailPhoneOrder','true');
                gen.writeObjectField('purchase','true');
                gen.writeObjectField('cash','true');
                gen.writeObjectField('debitAdjustment','true');
                gen.writeEndObject();
                
                if(acc.Credit_Expiration_Date__c == null){
                    gen.writeNullField('expirationDate');
                }
                else{
                    gen.writeObjectField('expirationDate',formatDate(acc.Credit_Expiration_Date__c));/*acc.Credit_Expiration_Date__c (Date should be formatted as YYYY-MM-DD)*/
                }
                
                gen.writeFieldName('userAttributes');
                
                gen.writeStartObject(); 
                if(acc.Phone_Number__c == null){
                    gen.writeObjectField('attribute1','');
                }
                else{
                    gen.writeObjectField('attribute1',acc.Phone_Number__c);
                }  
                
                if(dealername == null){
                   gen.writeObjectField('attribute2',''); 
                }
                else if(dealername != null && dealername.length() > 16){
                    dealername = acc.Dealer_Name__c.subString(0,16);
                    gen.writeObjectField('attribute2',dealername);
                }else{
                    gen.writeObjectField('attribute2',dealername);
                }
                
                if (acc.Email_to_send_Certificate__c == null){
                    gen.writeObjectField('attribute3','');
                }
                else if (Email.length() > 25) {
                    Email = acc.Email_to_send_Certificate__c.subString(0,25);
                    gen.writeObjectField('attribute3',Email);
                }else{
                    gen.writeObjectField('attribute3',Email);
                }
                if(programname == null){
                    gen.writeObjectField('attribute4','');
                }
                else if(programname != null && programname.length() > 16){
                    programname = acc.Program_Name__c.subString(0,16);
                    gen.writeObjectField('attribute4',programname);
                }
                else{
                    gen.writeObjectField('attribute4',programname);
                }
                
                //gen.writeEndObject();
                
               
                gen.writeEndObject();
                
                
                    
            //gen.writeEndArray();
            gen.writeEndObject();
           
            return gen.getAsString();
        }
        
        public static string formatDate(Date input){
             return DateTime.newInstance(input.year(), input.month(), input.day()).format('yyyy-MM-dd');
        }
    
    //TSYS Response Wrapper Begin
    public class ResponseTSYSWrapper{
        public String transactionId;
        public String virtualCardNumber;
        
        public ResponseTSYSWrapper(){}
    }
    
    //AccountProcess/Redeem Response Wrapper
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
    }
    
    public class catCreditstoApply{
        public String catCreditsAccountNumber;
        public String expirationDate;
        public String amount;
    }
    
    //realtime Cat Card TSYS wrapper
    //TSYS Response Wrapper Begin
    public class formattedResponseTSYSWrapper{
        public String transactionId;
        public List<CatCardsRewardBalRsp> catCardsRewardBalRsp;
        
        public formattedResponseTSYSWrapper(){}
    }
    //Cat Card Wrapper
        public class CatCardsRewardBalRsp{
            public String transactionId;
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
        public class availableAmount{
                public String value;
            }
    public class RequestWrapper{
        public String transactionId;
        public List<String> CatCardsRewardBalReq;
        public List<String> CatCreditsRewardBalReq;
        public RequestWrapper(){}
    }
    
}