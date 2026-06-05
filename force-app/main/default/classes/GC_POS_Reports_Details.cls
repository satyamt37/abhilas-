/*
created by Shankar.V 9/30/24
Fetch data from API callout and show the details on the reports tab in POS reports tab
*/
public with sharing class GC_POS_Reports_Details {
    @AuraEnabled
    public static ReportsDetails getReportsData(){
         try {
            // API callout to fetch data
            list<user> lstUsr = [select Id,contactId, Portal_Country__c from user where Id =: userinfo.getUserId() WITH USER_MODE];
            //61674 - Calling Fiserv Account Summary API for Account Funding, Fee Summary Details.
            if(!lstUsr.isEmpty() && String.isNotBlank(lstUsr[0].Portal_Country__c)) {
                GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(lstUsr[0].Portal_Country__c);
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE) {
                    return getFiservAccountSummaries();
                }            
            }
            set<string> setAssocId = new set<string>();
            set<Id> setDealerLocId = new set<Id>();
            system.debug('***lstUsr***'+lstUsr);
            TA_Country__c countryRec = GC_Utility.getCountrySettings();
            string transactionId = 'POSReports-'+system.now();
            GC_POS_Reports_Details.ReportsDetails RD = new GC_POS_Reports_Details.ReportsDetails();
            if(!lstUsr.isEmpty()){
                string contactId = lstUsr[0].contactId;
                for(POS_Dealer_Locations__c lstPOSAccess: [select Id,Dealer_Location__c from POS_Dealer_Locations__c where Contact__c =:contactId with user_mode]){
                    setDealerLocId.add(lstPOSAccess.Dealer_Location__c);
                }
                system.debug('***setDealerLocId**'+setDealerLocId);
                getDealerLocation gdl = new getDealerLocation();
                setAssocId = gdl.getAssociationId(setDealerLocId);
                system.debug('***setAssocId**'+setAssocId);
                List<String> lstAssocId = new List<String>(setAssocId);
                
                if(!setAssocId.isEmpty()){
                    String node = GP_Properties__c.getInstance('GC_CA_POS_Daily_Fee_Summary').Value__c;

                    // get Daily Funding Summary
                    RD.currencyCode = countryRec.GP_Currency_Code__c;
                    GC_POS_Reports_GenerateJSON.WebResponse webResponseDaily = new GC_POS_Reports_GenerateJSON.WebResponse();
                    GC_POS_Reports_GenerateJSON.webRequest reqParams = new GC_POS_Reports_GenerateJSON.webRequest();
                    string todaysDate = system.now().formatGMT('YYYY-MM-dd');
                    Datetime previous15 = system.today().addDays(-15);
                    string strPrevious15 = previous15.formatGMT('YYYY-MM-dd');
                    
                    reqParams = prepareReq(reqParams, lstAssocId, strPrevious15, todaysDate, null, null, node, transactionId);
                    
                    webResponseDaily = GC_POS_Reports_FeeSummaryAPI.POSFeeSummary(reqParams,true);
                    //system.debug('***webResponseAuth status***'+webResponseDaily.status.message);
                    system.debug('***webResponseAuth 80***'+webResponseDaily);
                   // system.debug('***webResponseAuth ***'+webResponseDaily.monthlyFeeSummary);
                   // system.debug('***webResponseAuth ***'+webResponseDaily.monthlyFeeSummary[0].incomeAmount);
                   // system.debug('***webResponseAuth ***'+webResponseDaily.monthlyFeeSummary[0].processingDate);
                    
                    if(webResponseDaily.status.message == 'SUCCESS'){
                        Decimal dailyFundingAmtDec = Decimal.valueOf(webResponseDaily.dailyFundingSummary[0].NetDesposit);
                        Integer dailyFundingAmt = Integer.valueOf(dailyFundingAmtDec) * -1;
                        RD.fundingTotalAmount = string.valueOf(dailyFundingAmt);
                        system.debug('**postingDate**'+webResponseDaily.dailyFundingSummary[0].achPostingDate);
                        date dailyDate = date.valueOf(webResponseDaily.dailyFundingSummary[0].achPostingDate);
                        string formattedDailyDate = dailyDate.format();
                        system.debug('***dailyDate***'+dailyDate);
                        RD.fundingTotalDate = formattedDailyDate;
                    }else if(webResponseDaily.status.message != ''){
                        RD.fundingTotalAmount = '--';
                        RD.fundingTotalDate = '--';
                        RD.dailyFundingCallError = true;
                    }else{
                        RD.dailyFundingCallFail = true;
                    }
                    
                    //if we receive error from web response
                    
                    // get Financing fee offer Summary
                    GC_POS_Reports_GenerateJSON.WebResponse webResponseFinancing = new GC_POS_Reports_GenerateJSON.WebResponse();
                    GC_POS_Reports_GenerateJSON.webRequest reqParamsFinancing = new GC_POS_Reports_GenerateJSON.webRequest();
                    
                    DateTime firstDayOfLastMonth = System.today().addMonths(-1).toStartOfMonth();
                    DateTime lastDayOfLastMonth = System.today().toStartOfMonth().addDays(-1);
                    
                    string strFirstDayOfLastMonth = firstDayOfLastMonth.formatGMT('YYYY-MM-dd');
                    string strLastDayOfLastMonth = lastDayOfLastMonth.formatGMT('YYYY-MM-dd');
                    System.debug('strFirstDayOfLastMonth: ' + strFirstDayOfLastMonth);
                    System.debug('strLastDayOfLastMonth: ' + strLastDayOfLastMonth);
                    
                    reqParamsFinancing = prepareReq(reqParams, lstAssocId, strFirstDayOfLastMonth, strLastDayOfLastMonth, 'Retail Pricing', countryRec.Bank_Id_Number__c, node, transactionId);
                    webResponseFinancing = GC_POS_Reports_FeeSummaryAPI.POSFeeSummary(reqParams,false);
                    system.debug('***webResponseFinancing***'+webResponseFinancing);
                    if(webResponseFinancing.status.message == 'SUCCESS'){
                        RD.financingOfferTotalAmount = webResponseFinancing.monthlyFeeSummary[0].incomeAmount;
                        dateTime financingDate = date.valueOf(webResponseFinancing.monthlyFeeSummary[0].processingDate);
                        string formattedFinancingDate = financingDate.format('MM/yyyy','GMT');
                        system.debug('***formattedFinancingDate***'+formattedFinancingDate);
                        RD.financingOfferDate = formattedFinancingDate;
                    }else if(webResponseFinancing.status.message != 'SUCCESS'){
                        RD.financingOfferTotalAmount = '--';
                        RD.financingOfferDate = '--';
                        RD.financingOfferCallError = true;
                        
                    }else{
                        RD.financingOfferCallFail = true;
                    }
                    
                    // get Transaction fee offer Summary
                    GC_POS_Reports_GenerateJSON.WebResponse webResponseTransaction = new GC_POS_Reports_GenerateJSON.WebResponse();
                    GC_POS_Reports_GenerateJSON.webRequest reqParamsTransaction = new GC_POS_Reports_GenerateJSON.webRequest();
                    reqParamsTransaction = prepareReq(reqParams, lstAssocId, strFirstDayOfLastMonth, strLastDayOfLastMonth, 'Dealer Tran Fee', countryRec.Bank_Id_Number__c, node, transactionId);
                    webResponseTransaction = GC_POS_Reports_FeeSummaryAPI.POSFeeSummary(reqParams,false);
                     system.debug('***webResponseTransaction***'+webResponseTransaction);
                    if(webResponseTransaction.status.message == 'SUCCESS'){
                        RD.transactionFeeTotalAmount = webResponseTransaction.monthlyFeeSummary[0].incomeAmount;
                        dateTime transactionDate = date.valueOf(webResponseTransaction.monthlyFeeSummary[0].processingDate);
                        string formattedTransDate = transactionDate.format('MM/yyyy','GMT');
                        system.debug('***formattedTransDate***'+formattedTransDate);
                        RD.transactionFeeDate = formattedTransDate; 
                    }else if(webResponseTransaction.status.message != 'SUCCESS'){
                        RD.transactionFeeTotalAmount = '--';
                        RD.transactionFeeDate = '--';
                        RD.transactionFeeCallError = true;
                    }else{
                        RD.transactionFeeCallFail = true;
                    }
                    
                }
            }
            system.debug('**RD***'+RD);
             return RD;
            
         } catch (Exception e) {
             throw new AuraHandledException('Error occured');
            // return null;
        }
        
    }

    @AuraEnabled
    public static TA_Country__c getCountryDetails(String countryName){
        String escapedCountry = String.escapeSingleQuotes(countryName);
        try{
            list<TA_Country__c> lstCountry;
            if(escapedCountry != null){
                lstCountry= [Select Id, GC_POS_Reports_Available__c From TA_Country__c Where Country_Code__c = :escapedCountry WITH USER_MODE];
            }
            if(lstCountry != null && lstCountry.size() > 0){
                return lstCountry[0];
            } else{
                return null;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    private static GC_POS_Reports_GenerateJSON.webRequest prepareReq(GC_POS_Reports_GenerateJSON.webRequest reqParams,List<String> lstAssocId,string startDate, string endDate,string feeItemName,string bankId,string dwhInstance,string transactionId){
        reqParams.associationIds = lstAssocId;
        reqParams.startDate = startDate;//system.now().format('YYYY-MM-dd');
        reqParams.endDate = endDate;//system.now().format('YYYY-MM-dd');
        reqParams.feeItemName = feeItemName;
        reqParams.bankId = bankId;
        reqParams.dwhInstance = dwhInstance;
        reqParams.transactionId = transactionId;
        return reqParams;
    }

    private without sharing class getDealerLocation{
        private set<string> getAssociationId(set<Id> dealerLocId){
            set<string> setAssocId = new set<string>();
            for(Dealer_Location__c dealLoc : [select Id,Association_Id__c from Dealer_Location__c where Id IN :dealerLocId AND Association_Id__c != null WITH SYSTEM_MODE]){
                setAssocId.add(dealLoc.Association_Id__c);
            }
            return setAssocId;
        }
    }

    //61674 - Fiserv Account Summary API for Account Funding, Fee Summary Details.
    @TestVisible
    private static ReportsDetails getFiservAccountSummaries() {
        ReportsDetails accountSummaries = new ReportsDetails();
        // Get merchant IDs for current user
        Set<String> merchantIds = getCurrentUserMerchantIds();
        if(merchantIds.isEmpty()) {
            return accountSummaries;
        }
        
        accountSummaries.currencyCode = GC_Utility.getCountrySettings().GP_Currency_Code__c;
        
        // Get Fiserv account funding summary
        getFiservFundingSummaryDetails(accountSummaries, merchantIds);
        
        // Get Fiserv account fee summary
        getFeeSummaryDetails(accountSummaries, merchantIds);
        
        return accountSummaries;
    }
    
    private static Set<String> getCurrentUserMerchantIds() {
        List<User> lstUsr = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
        
        Set<String> merchantIds = new Set<String>();
        for (POS_Dealer_Locations__c access : [SELECT Id, Dealer_Location__c, Merchant_ID__c FROM POS_Dealer_Locations__c 
                                              WHERE Contact__c = :lstUsr[0].ContactId WITH USER_MODE]) {
            if(String.isNotBlank(access.Merchant_ID__c)) {
                merchantIds.add(access.Merchant_ID__c);
            }
        }
        return merchantIds;
    }
    
    private static void getFiservFundingSummaryDetails(ReportsDetails accountSummaries, Set<String> merchantIds) {
        GC_POS_Reports_GenerateJSON.WebResponse resp = getFiservAccountSummaryDetails('1', merchantIds);// Use 1 for Funding summary
        processFiservAccountSummaryResponse(resp, accountSummaries, true);
    }
    
    private static void getFeeSummaryDetails(ReportsDetails accountSummaries, Set<String> merchantIds) {
        GC_POS_Reports_GenerateJSON.WebResponse resp = getFiservAccountSummaryDetails('2', merchantIds);// Use 2 for Fee summary
        processFiservAccountSummaryResponse(resp, accountSummaries, false);
    }
    
    private static GC_POS_Reports_GenerateJSON.WebResponse getFiservAccountSummaryDetails(String settlementAccountType, Set<String> merchantIds) {

        // Build transaction ID and date ranges
        String transactionId = 'POSReports-' + System.now();
        String dwhInstance = GC_Utility.isSandbox ? GP_Properties__c.getInstance('GC_CA_POS_Reports_DWH_Fiserv_Non_Prod').Value__c : GP_Properties__c.getInstance('GC_CA_POS_Reports_DWH_Fiserv_Prod').Value__c;
        String todaysDate = System.now().formatGMT('YYYY-MM-dd');
        DateTime previous15 = System.today().addDays(-15);
        String strPrevious15 = previous15.formatGMT('YYYY-MM-dd');
        
        GC_POS_Reports_GenerateJSON.webRequest req = new GC_POS_Reports_GenerateJSON.webRequest();
        req.transactionId = transactionId;
        req.merchantNumbers = new List<String>(merchantIds);
        //req.achEffectiveDate = todaysDate;
        req.startDate = strPrevious15;
        req.endDate = todaysDate;
        req.settlementAccountType = settlementAccountType;
        req.dwhInstance = dwhInstance;
        
        return GC_POS_Reports_FeeSummaryAPI.getFiservAccountSummary(req);
    }
    
    private static void processFiservAccountSummaryResponse(GC_POS_Reports_GenerateJSON.WebResponse resp, 
                                                     ReportsDetails accountSummaries, Boolean isFundingSummary) {
        if(resp.status.message == 'SUCCESS' 
           && resp.accountSummary != null 
           && !resp.accountSummary.isEmpty() 
           && String.isNotBlank(resp.accountSummary[0].settlementAmount)) {
               
            if(isFundingSummary) {
                accountSummaries.fundingTotalAmount = resp.accountSummary[0].settlementAmount;
                date dailyDate = date.valueOf(resp.accountSummary[0].achEffectiveDate);
                accountSummaries.fundingTotalDate = dailyDate.format();
            } else {
                accountSummaries.transactionFeeTotalAmount = resp.accountSummary[0].settlementAmount;
                dateTime transactionDate = date.valueOf(resp.accountSummary[0].achEffectiveDate);
                accountSummaries.transactionFeeDate = transactionDate.format('MM/yyyy','GMT');
            }
        } else if(String.isNotBlank(resp.status.message)) {
            if(isFundingSummary) {
                accountSummaries.fundingTotalAmount = '--';
                accountSummaries.fundingTotalDate = '--';
                accountSummaries.dailyFundingCallError = true;
            } else {
                accountSummaries.transactionFeeTotalAmount = '--';
                accountSummaries.transactionFeeDate = '--';
                accountSummaries.transactionFeeCallError = true;
            }
        } else {
            if(isFundingSummary) {
                accountSummaries.dailyFundingCallFail = true;
            } else {
                accountSummaries.transactionFeeCallFail = true;
            }
        }
    }

    public class ReportsDetails{
        @AuraEnabled public string fundingTotalAmount;
        @AuraEnabled public string fundingTotalDate;
        @AuraEnabled public string financingOfferTotalAmount;
        @AuraEnabled public string financingOfferDate;
        @AuraEnabled public string transactionFeeTotalAmount;
        @AuraEnabled public string transactionFeeDate;
        @AuraEnabled public string currencyCode;
        @AuraEnabled public boolean dailyFundingCallFail = false;
        @AuraEnabled public boolean financingOfferCallFail = false;
        @AuraEnabled public boolean transactionFeeCallFail = false;
        @AuraEnabled public boolean dailyFundingCallError = false;
        @AuraEnabled public boolean financingOfferCallError = false;
        @AuraEnabled public boolean transactionFeeCallError = false;
    }
}