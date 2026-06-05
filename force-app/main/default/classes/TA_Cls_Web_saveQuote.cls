/*****************************************************************
* Created Date : Nov 13, 2014 
* Created By : Infosys Limited
* Class Name : TA_Cls_REST_QuoteManage
* Version : v1.0
* Description : This class is used to handle the rest API Requests from
*               Transactional Mobile App to create/edit the opportunity 
and quote
******************************************************************/
public with sharing class TA_Cls_Web_saveQuote{
    public static String prntDlrId = CP_Utility.isDealerPortalUser() ? TA_Cls_GenericUtility.getDealerParentAccount(): null; 
    public static Boolean  isNew = false;
    //Wrapper to handle Requests for quote creation
    public inherited sharing class Request{
        public String accountId;
        public String oppId;
        public String partnershipLevel;
        public String startDate;
        public String expirationDate;
        public String quoteName;
        public String customerIntent;//US11254
        public String RegulatedNonRegulatedOptions;//US13879
        public String quoteDescription;
        public String dealerNotes;
        public String quoteCurrency;
        public String downPayment;
        public String paymentFrequency;
        public string paymentTiming;
        public String termInMonths;
        public String SkipMonthsPayment;
        public String SkipMonthsInterest;
        public String gracePeriod;
        public String dealerDiscount;
        public String tradeIn;
        public String tradeInPayoff;
        public String EPP_ESC;
        public String physicalDamageInsurance;
        public String tax1;
        public String tax2;
        public String tax3;
        public String additionalCosts; 
        public String additionalFees;
        public String NonFinancedFee2;
        public String NonFinancedTax1;
        public String NonFinancedTax2;
        public String nonFinanceableCosts;
        public String nonFinanceableFees;
        //ALM 1856 included all dealer tax
        public String dealerSpecificTax1;
        public String dealerSpecificTax2;
        public String dealerSpecificTax3;
        public String dealerSpecificAdditionalFees; 
        public String dealerSpecificAdditionalCosts;
        public String dealerSpecificNonFinanceableFees;
        public String dealerSpecificNonFinanceableCosts ;
        
        public String netfinancedLoan;
        public String netfinancedLease ;
        
        public TA_Products__c[]  products;
        public TA_QuoteDetails__c[] quotes;
        public TA_merchandisePrograms__c[] merchandisePrograms;
        
        //Added by DP
        public string DealerId;
        //Added by DK 
        public string ContactName;
        public string ContactEmail;
        public string siren;
        
    }
    
    //WRAPPER CLASS FOR RESPONSE
    public inherited sharing class Response{    
        public Boolean success;
        public String message; 
        public String oppId;
        public String[] quoteIds;  
        public String finalQuoteId;
        
    }
    /************************************************************
* Name             : createQuote
* Description      : REST METHOD
*                    Creates the opportunity and pricing quotes
*                    records in the system.            
* Input Parameters : TA_ctrlSuperTrumpHandler.RequestDetails 
* Return           : QuoteResponse 
************************************************************/ 
    
    public static List<Response> createQuote(List<Request> req){
        Request usrRequest = req[0];  
        Response resp= new Response();
        List<Response> res = new List<Response>();  
        List<Id> quoteidsTemp = new List<Id>();                     
        Opportunity oppor= new Opportunity(); 
        String accId;  
        Boolean existingAcc = false;  
        String oppId;
        List<TA_QuoteDetails__c> listQuoteDtls = new List<TA_QuoteDetails__c>();
        Map<String,String> mapSuperTrumpTemplates = new Map<String,String>();
        TA_Cls_Web_saveQuote.searchUtility su = new TA_Cls_Web_saveQuote.searchUtility();
        try{  
            for(IST__SuperTRUMP_Template__c tmplt : [SELECT Id,Name FROM IST__SuperTRUMP_Template__c WHERE IsActive__c = true with system_mode]){
                mapSuperTrumpTemplates.put(tmplt.Name,tmplt.id);
            }
            if(usrRequest <> null){  
                //UPDATE EXISTING OPPORTUNITY
                if(!String.isBlank(usrRequest.oppId)){
                    String opprId = String.escapeSingleQuotes(usrRequest.oppId);
                    list<sObject> accessCheck = AccessControllUtil.AccessCheck(opprId);
                    if(accessCheck.size() == 0) {
                        throw new AuraHandledException('Unable to access Opportunity ');
                    }
                    //DELETE OPPORTUNITY PRODUCTS AND PRICING QUOTES 
                    //Remove unwanted check
                    if(deleteSuperTrumpPrcngQuotes(opprId) && deleteOpportunityProducts(opprId)){
                        
                        oppor.id = opprId;  
                        oppor.AccountId = usrRequest.accountId;   
                        if(prntDlrId <> null)
                            oppor.Dealer__c= prntDlrId ;
                        else
                            oppor.Dealer__c = usrRequest.DealerId;              
                        oppor.Name= usrRequest.quoteName;
                        oppor.Customer_Intent__c = usrRequest.customerIntent;//US11254
                        oppor.RegulatedQuoteUK__c = usrRequest.RegulatedNonRegulatedOptions; //US13879
                        oppor.StageName = 'Mobile Quote App';
                        oppor.LeadSource = 'Mobile Quote App';
                        oppor.ForecastCategoryName = 'Omitted';
                        oppor.Description= usrRequest.quoteDescription;
                        oppor.NextStep = 'Follow up with Dealer'; 
                        oppor.Dealer_Notes__c = usrRequest.dealerNotes;
                        String[] exprtnDate = usrRequest.expirationDate.split('-');
                        oppor.CloseDate = Date.newInstance(integer.valueof(exprtnDate[0]),
                                                           Integer.valueof(exprtnDate[1]),Integer.valueof(exprtnDate[2]));
                        oppor.End_Date__c = Date.newInstance(integer.valueof(exprtnDate[0]),
                                                             Integer.valueof(exprtnDate[1]),Integer.valueof(exprtnDate[2]));  
                        oppor.start_Date__c = Date.today();                          
                        oppor.EPP_ESC__c = usrRequest.EPP_ESC;
                        
                        if(!String.isBlank(usrRequest.gracePeriod))
                            oppor.Grace_Period__c= usrRequest.gracePeriod;
                        else
                            oppor.Grace_Period__c= '0';
                        
                        if(!String.isBlank(usrRequest.downPayment))
                            oppor.Down_Payment__c= usrRequest.downPayment;
                        oppor.Payment_Frequency__c =usrRequest.paymentFrequency;
                        if(!String.isBlank(usrRequest.physicalDamageInsurance))
                            oppor.Physical_Damage_Insurance__c  = usrRequest.physicalDamageInsurance;
                        if(!String.isBlank(usrRequest.SkipMonthsPayment))
                            oppor.Skip_Months_Payment__c = usrRequest.SkipMonthsPayment.replaceAll(',',';');
                        if(!String.isBlank(usrRequest.SkipMonthsInterest))
                            oppor.Skip_Months_Payment_Interest_Only__c = usrRequest.SkipMonthsInterest.replaceAll(',',';');
                        if(!String.isBlank(usrRequest.tax1))
                            oppor.Tax_1__c= usrRequest.tax1;
                        if(!String.isBlank(usrRequest.tax2))
                            oppor.Tax_2__c= usrRequest.tax2;
                        if(!String.isBlank(usrRequest.tax3))
                            oppor.Tax_3__c= usrRequest.tax3;
                        if(!String.isBlank(usrRequest.additionalCosts))
                            oppor.Additional_Costs__c = usrRequest.additionalCosts;
                        if(!String.isBlank(usrRequest.additionalFees))
                            oppor.Additional_Fee__c = usrRequest.additionalFees;
                        if(!String.isBlank(usrRequest.nonFinanceableFees))
                            oppor.Non_Financeable_Fees__c = usrRequest.nonFinanceableFees;
                        if(!String.isBlank(usrRequest.nonFinanceableCosts))
                            oppor.Non_Financeable_Costs__c = usrRequest.nonFinanceableCosts;
                        if(!String.isBlank(usrRequest.NonFinancedFee2))
                            oppor.NonFinancedFee2__c= usrRequest.NonFinancedFee2;
                        if(!String.isBlank(usrRequest.NonFinancedTax1))
                            oppor.NonFinancedTax1__c= usrRequest.NonFinancedTax1;
                        if(!String.isBlank(usrRequest.NonFinancedTax2))
                            oppor.NonFinancedTax2__c= usrRequest.NonFinancedTax2;
                        if(!String.isBlank(usrRequest.dealerSpecificTax1))
                            oppor.Dealer_Specific_Tax1__c = usrRequest.dealerSpecificTax1;
                        if(!String.isBlank(usrRequest.dealerSpecificTax2))
                            oppor.Dealer_Specific_Tax2__c = usrRequest.dealerSpecificTax2;
                        if(!String.isBlank(usrRequest.dealerSpecificTax3))
                            oppor.Dealer_Specific_Tax3__c = usrRequest.dealerSpecificTax3;
                        if(!String.isBlank(usrRequest.dealerSpecificAdditionalFees))
                            oppor.Dealer_specific_Additional_Fees__c = usrRequest.dealerSpecificAdditionalFees;
                        if(!String.isBlank(usrRequest.dealerSpecificAdditionalCosts))
                            oppor.Dealer_specific_Additional_Costs__c = usrRequest.dealerSpecificAdditionalCosts;
                        if(!String.isBlank(usrRequest.dealerSpecificNonFinanceableFees))
                            oppor.Dealer_specific_NonFinanceable_fees__c= usrRequest.dealerSpecificNonFinanceableFees;
                        if(!String.isBlank(usrRequest.dealerSpecificNonFinanceableCosts))
                            oppor.Dealer_specific_NonFinanceable_Costs__c = usrRequest.dealerSpecificNonFinanceableCosts;
                        oppor.CurrencyIsoCode = usrRequest.quoteCurrency;
                        oppor.Risk_Rating__c =  usrRequest.partnershipLevel;
                        oppor.Trade_In_Payoff__c =  usrRequest.tradeInPayoff;
                        oppor.Trade_In__c =  usrRequest.tradeIn;
                        
                        Decimal NFLoan =0, NFlease = 0;
                        if(usrRequest.quotes<> null && usrRequest.quotes.size() <> 0){
                            
                            for(Integer i= 0; i<usrRequest.quotes.size();i++)
                            {
                                if(usrRequest.quotes[i].QuoteNetFinancedAmountLoan__c != null && usrRequest.quotes[i].QuoteNetFinancedAmountLoan__c !='')
                                {
                                    NFLoan =   Decimal.valueof(usrRequest.quotes[i].QuoteNetFinancedAmountLoan__c);
                                }
                                if(usrRequest.quotes[i].QuoteNetFinancedAmountLease__c != null && usrRequest.quotes[i].QuoteNetFinancedAmountLease__c !='')
                                {
                                    NFlease =   Decimal.valueof(usrRequest.quotes[i].QuoteNetFinancedAmountLease__c);
                                }    
                            }
                        } 
                        oppor.Net_Financed_Amount__c =NFLoan;
                        oppor.Net_Financed_Amount_Lease__c = NFlease;
                        if(usrRequest.products!=null){
                            for(TA_Products__c prdcts : usrRequest.products){
                                oppor.quote_type__c  = prdcts.Quote_Type__c;
                                break;
                            }
                        } 
                        Database.SaveResult dsr = Database.update(oppor,false,AccessLevel.USER_MODE);
                        List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesList = new List<IST__SuperTRUMP_Pricing_Quote__c>();        
                        for(TA_QuoteDetails__c qts: usrRequest.quotes){
                            if(qts.quoteSendEmail__c == true){ 
                                IST__SuperTRUMP_Pricing_Quote__c prcingQuote = new IST__SuperTRUMP_Pricing_Quote__c ();
                                if(qts.finalQuote__c == 'Final')               
                                    prcingQuote.quote_type__c ='Final';
                                
                                prcingQuote.Opportunity__c = opprId;
                                prcingQuote.IST__Description__c = usrRequest.quoteName;
                                prcingQuote.CurrencyISOCode = usrRequest.quoteCurrency;
                                prcingQuote.IST__Periodicity__c = usrRequest.paymentfrequency;
                                if(qts.QuoteMerchandisingDiscount__c <> null)
                                    prcingQuote.Merchandising_Discount__c = Double.valueof(qts.QuoteMerchandisingDiscount__c);
                                if(qts.QuoteNetFinancedAmount__c <> null)
                                    prcingQuote.Net_Financed_Amount__c = Double.valueof(qts.QuoteNetFinancedAmount__c);
                                if(mapSuperTrumpTemplates.get(qts.quoteType__c)<> null) 
                                    prcingQuote.IST__Template__c = mapSuperTrumpTemplates.get(qts.quoteType__c); 
                                if(!String.isBlank(qts.quoteTerm__c))
                                    prcingQuote.IST__Term__c = Decimal.valueof(qts.quoteTerm__c);
                                if(!String.isBlank(qts.quoteAPRUK__c))
                                    prcingQuote.IST_APR__c = Decimal.valueof(qts.quoteAPRUK__c.remove('%'));
                                if(!String.isBlank(qts.quoteCISOvrPymntRate__c))
                                    prcingQuote.CIS_Overpayment_Rate__c =Decimal.valueof(qts.quoteCISOvrPymntRate__c.remove('%'));
                                if(!String.isBlank(qts.quotecustRate__c))
                                    prcingQuote.IST_Customer_Rate__c = Decimal.valueof(qts.quotecustRate__c.remove('%'));
                                if(!String.isBlank(qts.quoteMiddleEastRate__c))
                                    prcingQuote.Middle_East_Flat_Rate__c = Decimal.valueof(qts.quoteMiddleEastRate__c.remove('%'));
                                if(!String.isBlank(qts.quoteMiddleEastRedRate__c))
                                    prcingQuote.Middle_East_Reducing_Rate__c = Decimal.valueof(qts.quoteMiddleEastRedRate__c.remove('%'));
                                prcingQuote.IST_Option__c = qts.quoteOptions__c;
                                if(!String.isBlank(qts.quotePayment__c) && TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry) != 'JP')
                                {
                                    prcingQuote.IST__Payment__c = Decimal.valueof(qts.quotePayment__c);
                                }
                                else if(!String.isBlank(qts.quotePayment__c))
                                {
                                    prcingQuote.IST__Payment__c = Decimal.valueof(qts.quotePayment__c);
                                    prcingQuote.paymentwithoutCtax__c = Decimal.valueof(qts.quotePayment__c);
                                }
                                
                                if(!String.isBlank(qts.paywithCtax__c))
                                    prcingQuote.paymentwithCtax__c = Decimal.valueof(qts.paywithCtax__c);
                                if(!String.isBlank(qts.quoteBalloonPymnt__c))
                                    prcingQuote.IST__Balloon__c = Decimal.valueof(qts.quoteBalloonPymnt__c);
                                if(!String.isBlank(qts.quoteResidualVal__c))
                                    prcingQuote.IST__Residual__c= Decimal.valueof(qts.quoteResidualVal__c);
                                if(!String.isBlank(qts.quoteStdRate__c))
                                    prcingQuote.IST_Standard_Rate__c = Decimal.valueof(qts.quoteStdRate__c.remove('%'));
                                prcingQuote.RecordTypeid = Schema.SObjectType.IST__SuperTRUMP_Pricing_Quote__c.getRecordTypeInfosByName().get(qts.quoteType__c).getRecordTypeId();
                                if(!String.isBlank(qts.quoteHrlyPymnt__c))   
                                    prcingQuote.Hourly_Equivalent__c = Decimal.valueof(qts.quoteHrlyPymnt__c);
                                if(!String.isBlank(qts.quoteWeeklyPymnt__c))
                                    prcingQuote.Weekly_Equivalant__c = Decimal.valueof(qts.quoteWeeklyPymnt__c);
                                if(!String.isBlank(qts.quoteTotalinterestPaid__c))
                                    prcingQuote.Total_Interest_Paid__c = Decimal.valueof(qts.quoteTotalinterestPaid__c);
                                if(!String.isBlank(qts.quoteAnnualFlatRate__c))
                                    prcingQuote.Annual_Flat_Interest_Rate__c = Decimal.valueof(qts.quoteAnnualFlatRate__c.remove('%'));
                               
                                prcingQuote.IST__Payment_Timing__c = qts.quotePymntTimeFrame__c;
                                if(!String.isBlank(qts.quoteDealerDiscount__c))
                                    prcingQuote.Discount_Amount__c = Decimal.valueof(qts.quoteDealerDiscount__c);      
                                prcingQuote.Send_Email__c =qts.quoteSendEmail__c;
                                prcingQuote.IST__FinanceType__c = qts.quoteType__c;
                                TA_QuoteDetails__c ta = new TA_QuoteDetails__c();
                                ta.quoteTerm__c = qts.quoteTerm__c;
                                ta.quotePayment__c = qts.quotePayment__c;
                                ta.NewTransactionState__c = qts.NewTransactionState__c;
                                listQuoteDtls.add(ta);
                                pricingQuotesList.add(prcingQuote);
                            }
                        }
                        Database.SaveResult[] svr = su.insertPricingQuotes(pricingQuotesList);
                        if(svr.size()<>0){
                            resp.quoteIds = new List<String>(); 
                            for(Database.SaveResult rec: svr){
                                resp.quoteIds.add(rec.getId());
                                quoteidsTemp.add(rec.getId()); 
                            }
                            List<IST__SuperTRUMP_Pricing_Quote__c > quoteList = su.retrievePriceQuotes(resp.quoteIds);
                            if(!quoteList.IsEmpty()){
                                Opportunity opp = new Opportunity();
                                opp.Id = quoteList[0].Opportunity__c;
                                opp.Quote_number__c = quoteList[0].Quote_number__c;
                                Database.Update(opp, false, AccessLevel.USER_MODE);                 
                            }
                            TA_Cls_superTrumpPQHandler.insertPrmAtchmntWeb(listQuoteDtls,quoteidsTemp);
                            TA_Cls_superTrumpPQHandler.updateQuotes(opprId);
                        }
                        
                        //insert Opportunity Products
                        SET<String> prdctModels = new SET<String>();
                        SET<String> prdctFamilies = new SET<String>();
                        SET<String> merchPrgrms = new SET<String>();
                        
                        for(TA_Products__c prdcts : usrRequest.products){
                            if(prdcts.family__c <>'NCE'){
                                prdctFamilies.add(prdcts.family__c); // Fixed by adding the family to the set
                                prdctModels.add(prdcts.model__c);  
                            }         
                        }
                        
                        if(usrRequest.merchandisePrograms <> null){
                            for(TA_merchandisePrograms__c m: usrRequest.merchandisePrograms){
                                merchPrgrms.add(m.gcssProgramCode__c);  
                            }
                        } 
                        
                        
                        Map<string,String> mapPrdcts = new Map<string,String>();
                        for(Product2 p: su.retrieveProducts(prdctModels, prdctFamilies)) {
                            mapPrdcts.put(p.Name,p.Id);   
                        }
                        
                        
                        Map<String,String> mapMerchPrgrms = new Map<String,String>();
                        for(TA_MerchandiseProgram__c prgrm : su.retrievePrograms(merchPrgrms)){
                            mapMerchPrgrms.put(prgrm.GCSS_Program_Code__c,prgrm.Id);
                        }
                        
                        List<OpportunityLineItem> oppPrdctsList = new List<OpportunityLineItem>();        
                        List<PriceBookEntry> priceBookList = su.retrievePricebook(mapPrdcts, usrRequest.quoteCurrency);
                        Map<String,String> mpPrcbkEntry = new Map<String,String>();
                        for(PriceBookEntry pbkEntry :priceBookList){
                            mpPrcbkEntry.put(pbkEntry.Product2.Name,pbkEntry.Id);  
                        } 
                        //Use pricebookentry as Product2Id = mapPrdcts.get(prdcts.model) is not writeable
                        for(TA_Products__c prdcts : usrRequest.products){
                            OpportunityLineItem oppPrdcts = new OpportunityLineItem();
                            oppPrdcts.OpportunityId = opprId;
                            oppPrdcts.Quantity = prdcts.quantity__c;
                            //US 11062 - Add new Field Quote Type
                            oppPrdcts.Quote_Type__c = prdcts.Quote_Type__c;
                            if(prdcts.family__c <> 'NCE'){
                                oppPrdcts.PricebookEntryId = mpPrcbkEntry.get(prdcts.model__c);
                            }
                            else{
                                oppPrdcts.PricebookEntryId = mpPrcbkEntry.get('Other Product');
                            }
                            System.debug(oppPrdcts.PricebookEntryId+'```````` prdcts:' + prdcts);   
                            oppPrdcts.model__c = prdcts.model__c;
                            oppPrdcts.Manufacturer__c = prdcts.Manufacturer__c; //ALM 2337
                            oppPrdcts.UnitPrice = Double.valueof(prdcts.salePrice__c);
                            oppPrdcts.Equipment_Status__c = prdcts.status__c;
                            oppPrdcts.Year__c = String.valueof(prdcts.year__c);
                            oppPrdcts.VMT_Application__c = prdcts.VMT_Application__c;
                            oppPrdcts.VMT_AssetSerialNumber__c= prdcts.VMT_AssetSerialNumber__c;
                            oppPrdcts.VMT_AssetTool__c=prdcts.VMT_AssetTool__c ;
                            oppPrdcts.VMT_AssetVinNumber__c= prdcts.VMT_AssetVinNumber__c;
                            oppPrdcts.VMT_Config__c= prdcts.VMT_Config__c;
                            oppPrdcts.VMT_CurrentUsage__c= prdcts.VMT_CurrentUsage__c;
                            oppPrdcts.VMT_ResidualAmt_Terms__c= prdcts.VMT_ResidualAmt_Terms__c;
                            oppPrdcts.VMT_UsageAmount__c= prdcts.VMT_UsageAmount__c;
                            if(usrRequest.merchandisePrograms <> null){
                                for(integer i=0;i<usrRequest.merchandisePrograms.size();i++){
                                    if(usrRequest.merchandisePrograms[i].productid__c == prdcts.model__c)
                                        oppPrdcts.Merchandise_Program1__c = mapMerchPrgrms.get(usrRequest.merchandisePrograms[i].gcssProgramCode__c);
                                }
                            } 
                            oppPrdctsList.add(oppPrdcts);
                        } 
                         Database.saveResult[] dsv = Database.insert(oppPrdctsList,false,AccessLevel.USER_MODE);
                        for(Database.saveResult dss : dsv){
                            if (dss.isSuccess()) {
                                //Calling Capital Stream 
                                List<IST__SuperTRUMP_Pricing_Quote__c> pqFinal = su.retrievePriceQuotes(quoteidsTemp);
                                Id pqFinalId=null;
                                if(pqFinal != null && pqFinal.size()>0)        
                                {
                                    for(IST__SuperTRUMP_Pricing_Quote__c pq:pqFinal)
                                    {
                                        if(pq.quote_type__c == 'Final') {
                                            pqFinalId = pq.id;
                                        }
                                    }
                                }
                                system.debug('I am final PQID'+pqFinalId);
                                if(pqFinalId != null){
                                    resp.finalQuoteId = pqFinalId;
                                    
                                    
                                }
                            }
                            else{
                                for(Database.error er:dss.getErrors()){
                                    System.debug('some error while saving products=='+er.getMessage());           
                                }
                            }
                        }
                        resp.success = true;
                        resp.oppid = opprId;
                        //  TA_Cls_superTrumpPQHandler.updateQuotes(opprId);
                        system.debug('-----Save quote class final Response  -->'+resp);
                        res.add(resp);
                        return res;
                    }
                    else{
                        resp.success = false;
                        resp.message = 'Records updation failed';
                        res.add(resp);
                        return res;
                    }    
                } 
                
                //CREATE A NEW OPPORTUNITY 
                else if(usrRequest.accountId <> null && String.isBlank(usrRequest.oppId)){
                    String keyprefix = usrRequest.accountId.substring(0,3);
                    if(keyprefix == '001'){         //reserved in SFDC for Accounts : 001
                        accId = usrRequest.accountId;
                        existingAcc = true;
                    } 
                    else if(keyprefix == '00Q'){     //reserved in SFDC for Lead : 00Q
                        Database.LeadConvert lc = new database.LeadConvert();
                        lc.setLeadId(usrRequest.accountId);
                        lc.setDoNotCreateOpportunity(True);     //DONOT CREATE OPPORTUNITY
                        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true WITH USER_MODE LIMIT 1];
                        lc.setConvertedStatus(convertStatus.MasterLabel);
                        lc.setOwnerId(Userinfo.getUserId()); 
                        Database.LeadConvertResult lcr = Database.convertLead(lc);            
                        Account acc = new Account(Id = lcr.getAccountId());
                        acc.Account_Country__c =  TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry);
                        if(prntDlrId == null)
                        {
                            
                            acc.RecordTypeid = [SELECT Id FROM RecordType WHERE Name = 'Prospect Account Type' AND SobjectType = 'Account' WITH USER_MODE].id;
                            
                        }
                        
                        Contact c = [SELECT Name,Email,Phone FROM Contact WHERE Id = :lcr.getContactId() WITH USER_MODE];
                        acc.Customer_Contact_Name__c = c.Name;
                        acc.Customer_Contact_Phone__c = c.Phone;
                        acc.Contact_Email__c = c.Email;
                        acc.Federation_Id__c = usrRequest.siren;  
                        
                        if(prntDlrId <> null)   
                            acc.parentId = prntDlrId;              
                        
                        Database.SaveResult dsr = Database.update(acc,false);
                        if(dsr.isSuccess()){
                            accId = dsr.getId();
                        }
                        else{
                            resp.success = false;
                            for(Database.error err : dsr.getErrors()){
                                resp.message = 'Record insertion failed.Error : '+ err;     
                            }
                            System.debug('*****quote Resp:'+resp);
                            
                            res.add(resp); 
                            return res;
                        }
                    } 
                    oppor.AccountId = accId;         
                    if(prntDlrId <> null)
                        oppor.Dealer__c= prntDlrId ;
                    else
                        oppor.Dealer__c = usrRequest.DealerId;              
                    oppor.Name= usrRequest.quoteName;
                    oppor.Customer_Intent__c= usrRequest.customerIntent;//US11254
                    oppor.RegulatedQuoteUK__c= usrRequest.RegulatedNonRegulatedOptions;//US13879
                    oppor.Description= usrRequest.quoteDescription; 
                    oppor.Dealer_Notes__c = usrRequest.dealerNotes;
                    //oppor.leadSource = 'Mobile Quote';
                    oppor.NextStep = 'Follow up with Dealer'; 
                    String[] exprtnDate = usrRequest.expirationDate.split('-');
                    system.debug('exprtnDate  conversion: ' + exprtnDate);
                    oppor.start_Date__c = Date.today();
                    oppor.CloseDate = Date.newInstance(integer.valueof(exprtnDate[0]),
                                                       Integer.valueof(exprtnDate[1]),Integer.valueof(exprtnDate[2]));
                    oppor.End_Date__c = Date.newInstance(integer.valueof(exprtnDate[0]),
                                                         Integer.valueof(exprtnDate[1]),Integer.valueof(exprtnDate[2]));         
                    
                    system.debug('users locale is: ' + UserInfo.getLocale());   
                    
                    oppor.StageName = 'Mobile Quote App';
                    oppor.LeadSource = 'Mobile Quote App';
                    oppor.ForecastCategoryName = 'Omitted';
                    
                    
                    oppor.EPP_ESC__c = usrRequest.EPP_ESC;
                    if(!String.isBlank(usrRequest.gracePeriod))
                        oppor.Grace_Period__c= usrRequest.gracePeriod;
                    else
                        oppor.Grace_Period__c= '0';
                    if(!String.isBlank(usrRequest.downPayment))
                        oppor.Down_Payment__c= usrRequest.downPayment;
                    oppor.Payment_Frequency__c =usrRequest.paymentFrequency;
                    if(!String.isBlank(usrRequest.physicalDamageInsurance))
                        oppor.Physical_Damage_Insurance__c  = usrRequest.physicalDamageInsurance;
                    if(!String.isBlank(usrRequest.SkipMonthsPayment))
                        oppor.Skip_Months_Payment__c = usrRequest.SkipMonthsPayment.replaceAll(',',';');
                    if(!String.isBlank(usrRequest.SkipMonthsInterest))
                        oppor.Skip_Months_Payment_Interest_Only__c = usrRequest.SkipMonthsInterest.replaceAll(',',';');
                    if(!String.isBlank(usrRequest.tax1))
                        oppor.Tax_1__c= usrRequest.tax1;
                    if(!String.isBlank(usrRequest.tax2))
                        oppor.Tax_2__c= usrRequest.tax2;
                    if(!String.isBlank(usrRequest.tax3))
                        oppor.Tax_3__c= usrRequest.tax3;
                    if(!String.isBlank(usrRequest.additionalCosts))
                        oppor.Additional_Costs__c = usrRequest.additionalCosts;
                    if(!String.isBlank(usrRequest.additionalFees))
                        oppor.Additional_Fee__c = usrRequest.additionalFees;
                    if(!String.isBlank(usrRequest.nonFinanceableFees))
                        oppor.Non_Financeable_Fees__c = usrRequest.nonFinanceableFees;
                    if(!String.isBlank(usrRequest.nonFinanceableCosts))
                        oppor.Non_Financeable_Costs__c = usrRequest.nonFinanceableCosts;
                    if(!String.isBlank(usrRequest.NonFinancedFee2))
                        oppor.NonFinancedFee2__c= usrRequest.NonFinancedFee2;
                    if(!String.isBlank(usrRequest.NonFinancedTax1))
                        oppor.NonFinancedTax1__c= usrRequest.NonFinancedTax1;
                    if(!String.isBlank(usrRequest.NonFinancedTax2))
                        oppor.NonFinancedTax2__c= usrRequest.NonFinancedTax2;
                    
                    //ALM 1856 included all dealer tax
                    if(!String.isBlank(usrRequest.dealerSpecificTax1))
                        oppor.Dealer_Specific_Tax1__c = usrRequest.dealerSpecificTax1;
                    if(!String.isBlank(usrRequest.dealerSpecificTax2))
                        oppor.Dealer_Specific_Tax2__c = usrRequest.dealerSpecificTax2;
                    if(!String.isBlank(usrRequest.dealerSpecificTax3))
                        oppor.Dealer_Specific_Tax3__c = usrRequest.dealerSpecificTax3;
                    if(!String.isBlank(usrRequest.dealerSpecificAdditionalFees))
                        oppor.Dealer_specific_Additional_Fees__c = usrRequest.dealerSpecificAdditionalFees;
                    if(!String.isBlank(usrRequest.dealerSpecificAdditionalCosts))
                        oppor.Dealer_specific_Additional_Costs__c = usrRequest.dealerSpecificAdditionalCosts;
                    if(!String.isBlank(usrRequest.dealerSpecificNonFinanceableFees))
                        oppor.Dealer_specific_NonFinanceable_fees__c= usrRequest.dealerSpecificNonFinanceableFees;
                    if(!String.isBlank(usrRequest.dealerSpecificNonFinanceableCosts))
                        oppor.Dealer_specific_NonFinanceable_Costs__c = usrRequest.dealerSpecificNonFinanceableCosts;
                    
                    if(prntDlrId == null)
                        oppor.RecordTypeid = [SELECT Id FROM RecordType WHERE Name = 'Standard Opportunity Record Type' AND SobjectType = 'Opportunity' WITH USER_MODE].id;
                    //oppor.RecordTypeid = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Standard Opportunity Record Type').getRecordTypeId(); 
                    oppor.CurrencyIsoCode = usrRequest.quoteCurrency;
                    oppor.Risk_Rating__c =  usrRequest.partnershipLevel;
                    
                    //US10876 - Save Netfinanced Amount for Loan/lease from Quote Result
                    //Find out loan / lease and assign it to corresponding field 
                    Decimal NFLoan =0, NFlease = 0;
                    if(usrRequest.quotes<> null && usrRequest.quotes.size() <> 0){
                        
                        for(Integer i= 0; i<usrRequest.quotes.size();i++)
                        {
                            if(usrRequest.quotes[i].QuoteNetFinancedAmountLoan__c != null && usrRequest.quotes[i].QuoteNetFinancedAmountLoan__c !='')
                            {
                                NFLoan =   Decimal.valueof(usrRequest.quotes[i].QuoteNetFinancedAmountLoan__c);
                            }
                            if(usrRequest.quotes[i].QuoteNetFinancedAmountLease__c != null && usrRequest.quotes[i].QuoteNetFinancedAmountLease__c !='')
                            {
                                NFlease =   Decimal.valueof(usrRequest.quotes[i].QuoteNetFinancedAmountLease__c);
                            }    
                        }
                    } 
                    oppor.Net_Financed_Amount__c =NFLoan;
                    oppor.Net_Financed_Amount_Lease__c = NFlease;
                    if(usrRequest.products!=null){
                        for(TA_Products__c prdcts : usrRequest.products){
                            oppor.quote_type__c  = prdcts.Quote_Type__c;
                            break;
                        }
                    } 
                    
                    
                    oppor.Trade_In_Payoff__c =  usrRequest.tradeInPayoff;
                    oppor.Trade_In__c =  usrRequest.tradeIn;
                    oppor.Quote_Recipient__c=  usrRequest.ContactName;
                    oppor.Contact_Email__c =  usrRequest.ContactEmail;
                       system.debug(isNew);
                           
                    // if(isNew)
                    {
                        contact cont = new contact();
                        cont.lastname = usrRequest.ContactName;
                        cont.Email = usrRequest.ContactEmail;
                        cont.AccountId = accId;
                        Database.SaveResult contDsr;
                        contDsr = su.insertContact(cont); //contact inserted without charing in private method
                        
                        System.debug(cont+'contact insert ********ERROR'+contDsr.getErrors());
                    }
                    
                    Database.SaveResult dsr;
                    dsr = Database.insert(oppor,false,AccessLevel.USER_MODE);
                    
                    System.debug(oppor.ForecastCategoryName + '********ERROR'+dsr.getErrors());
                    if(dsr.isSuccess()){           
                        oppId = dsr.getId();
                        resp.oppId =  dsr.getId();       
                        List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesList = new List<IST__SuperTRUMP_Pricing_Quote__c>();        
                        for(TA_QuoteDetails__c qts: usrRequest.quotes){  
                            if(qts.quoteSendEmail__c == true){    
                                IST__SuperTRUMP_Pricing_Quote__c prcingQuote = new IST__SuperTRUMP_Pricing_Quote__c ();
                                if(qts.finalQuote__c == 'Final')               
                                    prcingQuote.quote_type__c ='Final';
                                prcingQuote.Opportunity__c = oppId;
                                prcingQuote.IST__Periodicity__c = usrRequest.paymentfrequency;
                                prcingQuote.IST__Description__c = usrRequest.quoteName;
                                prcingQuote.CurrencyISOCode = usrRequest.quoteCurrency;
                                if(qts.QuoteMerchandisingDiscount__c <> null)
                                    prcingQuote.Merchandising_Discount__c = Double.valueof(qts.QuoteMerchandisingDiscount__c);
                                if(qts.QuoteNetFinancedAmount__c <> null)
                                    prcingQuote.Net_Financed_Amount__c = Double.valueof(qts.QuoteNetFinancedAmount__c);
                                if(mapSuperTrumpTemplates.get(qts.quoteType__c)<> null) 
                                    prcingQuote.IST__Template__c = mapSuperTrumpTemplates.get(qts.quoteType__c);
                                if(!String.isBlank(qts.quoteTerm__c))
                                    prcingQuote.IST__Term__c = Decimal.valueof(qts.quoteTerm__c);
                                if(!String.isBlank(qts.quoteAPRUK__c))
                                    prcingQuote.IST_APR__c = Decimal.valueof(qts.quoteAPRUK__c.remove('%'));
                                if(!String.isBlank(qts.quoteCISOvrPymntRate__c))
                                    prcingQuote.CIS_Overpayment_Rate__c =Decimal.valueof(qts.quoteCISOvrPymntRate__c.remove('%'));
                                if(!String.isBlank(qts.quotecustRate__c))
                                    prcingQuote.IST_Customer_Rate__c = Decimal.valueof(qts.quotecustRate__c.remove('%'));
                                if(!String.isBlank(qts.quoteMiddleEastRate__c))
                                    prcingQuote.Middle_East_Flat_Rate__c = Decimal.valueof(qts.quoteMiddleEastRate__c.remove('%'));
                                if(!String.isBlank(qts.quoteMiddleEastRedRate__c))
                                    prcingQuote.Middle_East_Reducing_Rate__c = Decimal.valueof(qts.quoteMiddleEastRedRate__c.remove('%'));
                                prcingQuote.IST_Option__c = qts.quoteOptions__c;
                                if(!String.isBlank(qts.quotePayment__c) && TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry) != 'JP')
                                    prcingQuote.IST__Payment__c = Decimal.valueof(qts.quotePayment__c);
                                else if(!String.isBlank(qts.quotePayment__c)){
                                    prcingQuote.paymentwithoutCtax__c = Decimal.valueof(qts.quotePayment__c);
                                    prcingQuote.IST__Payment__c = Decimal.valueof(qts.quotePayment__c);
                                } 
                                if(!String.isBlank(qts.paywithCtax__c))
                                    prcingQuote.paymentwithCtax__c = Decimal.valueof(qts.paywithCtax__c);
                                if(!String.isBlank(qts.quoteBalloonPymnt__c))
                                    prcingQuote.IST__Balloon__c = Decimal.valueof(qts.quoteBalloonPymnt__c);
                                if(!String.isBlank(qts.quoteResidualVal__c))
                                    prcingQuote.IST__Residual__c= Decimal.valueof(qts.quoteResidualVal__c);
                                if(!String.isBlank(qts.quoteStdRate__c))
                                    prcingQuote.IST_Standard_Rate__c = Decimal.valueof(qts.quoteStdRate__c.remove('%'));
                                prcingQuote.IST__FinanceType__c = qts.quoteType__c;
                                prcingQuote.RecordTypeid = Schema.SObjectType.IST__SuperTRUMP_Pricing_Quote__c.getRecordTypeInfosByName().get(qts.quoteType__c).getRecordTypeId();
                                prcingQuote.IST__FinanceType__c = qts.quoteType__c;
                                if(!String.isBlank(qts.quoteHrlyPymnt__c))   
                                    prcingQuote.Hourly_Equivalent__c = Decimal.valueof(qts.quoteHrlyPymnt__c);
                                if(!String.isBlank(qts.quoteWeeklyPymnt__c))
                                    prcingQuote.Weekly_Equivalant__c = Decimal.valueof(qts.quoteWeeklyPymnt__c);
                                if(!String.isBlank(qts.quoteTotalinterestPaid__c))
                                    prcingQuote.Total_Interest_Paid__c = Decimal.valueof(qts.quoteTotalinterestPaid__c);
                                if(!String.isBlank(qts.quoteAnnualFlatRate__c))
                                    prcingQuote.Annual_Flat_Interest_Rate__c = Decimal.valueof(qts.quoteAnnualFlatRate__c.remove('%'));
                                prcingQuote.IST__Payment_Timing__c = qts.quotePymntTimeFrame__c;
                                if(!String.isBlank(qts.quoteDealerDiscount__c))
                                    prcingQuote.Discount_Amount__c = Decimal.valueof(qts.quoteDealerDiscount__c);      
                                prcingQuote.Send_Email__c =qts.quoteSendEmail__c;
                                //S.P
                                if(!String.isBlank(usrRequest.downPayment) && usrRequest.downPayment.containsAny('%')){
                                    Decimal donwPayment = TA_Cls_Web_SuperTrumpUtil.convertPercTOAmt(usrRequest.downPayment, String.valueOf(qts.QuoteNetFinancedAmount__c), '1');
                                    prcingQuote.QuoteAccDownPayment__c = donwPayment;
                                }else{
                                    prcingQuote.QuoteAccDownPayment__c = Decimal.valueof(usrRequest.downPayment);
                                }
                                 
                                TA_QuoteDetails__c ta = new TA_QuoteDetails__c();
                                ta.quoteTerm__c = qts.quoteTerm__c;
                                ta.quotePayment__c = qts.quotePayment__c;
                                ta.NewTransactionState__c = qts.NewTransactionState__c;
                                listQuoteDtls.add(ta);
                                pricingQuotesList.add(prcingQuote);
                                
                            }
                        }            
                        Database.SaveResult[] svr = su.insertPricingQuotes(pricingQuotesList);  
                        if(svr.size()<>0){        //PRICING QUOTES INSERTED SUCCESFULLY            
                            resp.quoteIds = new List<String>(); 
                            //List<Id> quoteidsTemp = new List<Id>();  
                            
                            for(Database.SaveResult rec: svr){
                                resp.quoteIds.add(rec.getId());
                                quoteidsTemp.add(rec.getId());
                            }
                            //SP ALM3288
                            List<IST__SuperTRUMP_Pricing_Quote__c > quoteList = su.retrievePriceQuotes(resp.quoteIds);
                            if(!quoteList.IsEmpty()){
                                Opportunity opp = new Opportunity();
                                opp.Id = quoteList[0].Opportunity__c;
                                opp.Quote_number__c = quoteList[0].Quote_number__c;
                                Database.Update(opp, false, AccessLevel.USER_MODE);                 
                            } //ALm3288 SP changes end.
                            
                            TA_Cls_superTrumpPQHandler.insertPrmAtchmntWeb(listQuoteDtls,quoteidsTemp);
                            TA_Cls_superTrumpPQHandler.updateQuotes(oppId);
                            
                            SET<String> prdctModels = new SET<String>();
                            SET<String> prdctFamilies = new SET<String>();
                            SET<String> merchPrgrms = new SET<String>();
                            for(TA_Products__c prdcts : usrRequest.products){
                                prdctModels.add(prdcts.model__c);
                                prdctFamilies.add(prdcts.Family__c);           
                            }
                            
                            if(usrRequest.merchandisePrograms <> null){
                                for(TA_merchandisePrograms__c m: usrRequest.merchandisePrograms){
                                    merchPrgrms.add(m.gcssProgramCode__c);  
                                }
                            } 
                            
                            Map<string,String> mapPrdcts = new Map<string,String>();
                            System.debug(prdctFamilies);
                            for(Product2 p: su.retrieveProducts(prdctModels, prdctFamilies)) {
                                mapPrdcts.put(p.Name,p.Id);   
                            }
                            Map<String,String> mapMerchPrgrms = new Map<String,String>();
                            for(TA_MerchandiseProgram__c prgrm : su.retrievePrograms(merchPrgrms)){
                                mapMerchPrgrms.put(prgrm.GCSS_Program_Code__c,prgrm.Id);
                            }
                            
                            List<OpportunityLineItem> oppPrdctsList = new List<OpportunityLineItem>();        
                            List<PriceBookEntry> priceBookList = su.retrievePricebook(mapPrdcts, usrRequest.quoteCurrency);                                                                               
                            Map<String,String> mpPrcbkEntry = new Map<String,String>();
                            for(PriceBookEntry pbkEntry :priceBookList){
                               
                                mpPrcbkEntry.put(pbkEntry.Product2.Name,pbkEntry.Id);  
                            }
                            //Use pricebookentry as Product2Id = mapPrdcts.get(prdcts.model) is not writeable
                            for(TA_Products__c prdcts : usrRequest.products){    
                                OpportunityLineItem oppPrdcts = new OpportunityLineItem();
                                oppPrdcts.OpportunityId = oppId;
                                oppPrdcts.Quantity = prdcts.quantity__c;
                                //US 11062 - Add new Field Quote Type
                                oppPrdcts.Quote_Type__c = prdcts.Quote_Type__c;
                                if(prdcts.family__c <> 'NCE'){
                                    oppPrdcts.PricebookEntryId = mpPrcbkEntry.get(prdcts.model__c);
                                }
                                else{
                                    oppPrdcts.PricebookEntryId = mpPrcbkEntry.get('Other Product');
                                }
                                system.debug(prdcts.family__c+'~~~~~~~'+oppPrdcts.PricebookEntryId);
                                oppPrdcts.model__c = prdcts.model__c;
                                oppPrdcts.Manufacturer__c = prdcts.Manufacturer__c;//Alm 2337
                                oppPrdcts.UnitPrice = Double.valueof(prdcts.salePrice__c);
                                oppPrdcts.Equipment_Status__c = prdcts.status__c;
                                oppPrdcts.Year__c = String.valueof(prdcts.year__c);
                                oppPrdcts.VMT_Application__c = prdcts.VMT_Application__c;
                                oppPrdcts.VMT_AssetSerialNumber__c= prdcts.VMT_AssetSerialNumber__c;
                                oppPrdcts.VMT_AssetTool__c=prdcts.VMT_AssetTool__c ;
                                oppPrdcts.VMT_AssetVinNumber__c= prdcts.VMT_AssetVinNumber__c;
                                oppPrdcts.VMT_Config__c= prdcts.VMT_Config__c;
                                oppPrdcts.VMT_CurrentUsage__c= prdcts.VMT_CurrentUsage__c;
                                oppPrdcts.VMT_ResidualAmt_Terms__c= prdcts.VMT_ResidualAmt_Terms__c;
                                oppPrdcts.VMT_UsageAmount__c= prdcts.VMT_UsageAmount__c;
                                if(usrRequest.merchandisePrograms <> null){
                                    for(integer i=0;i<usrRequest.merchandisePrograms.size();i++){
                                        if(usrRequest.merchandisePrograms[i].productid__c == prdcts.model__c)
                                            oppPrdcts.Merchandise_Program1__c = mapMerchPrgrms.get(usrRequest.merchandisePrograms[i].gcssProgramCode__c);
                                    }    
                                    
                                  
                                }
                                oppPrdctsList.add(oppPrdcts);
                            } 
                            
                            Database.saveResult[] dsv = Database.insert(oppPrdctsList,false,AccessLevel.USER_MODE);
                            
                            //Changed by Michael B on 3/1/2021 for #7105
                            for(Database.saveResult dss : dsv){
                                if (dss.isSuccess()) {
                                    system.debug('3 object insert success'+dss.isSuccess()+'||'+quoteidsTemp);
                                    //Calling Capital Stream 
                                    List<IST__SuperTRUMP_Pricing_Quote__c> pqFinal = su.retrievePriceQuotes(quoteidsTemp );
                                    Id pqFinalId=null;
                                    if(pqFinal != null && pqFinal.size()>0)        
                                    {
                                        for(IST__SuperTRUMP_Pricing_Quote__c pq:pqFinal)
                                        {
                                            if(pq.quote_type__c == 'Final') {
                                                pqFinalId = pq.id;
                                            }
                                        }
                                    }
                                    system.debug('I am final PQID'+pqFinalId);
                                    if(pqFinalId != null){
                                        resp.finalQuoteId =pqFinalId;
                                        
                                    }
                                }
                            }
                            
                            
                            for(Database.saveResult ds : dsv){
                                if(ds.isSuccess() ){
                                    resp.success = true;
                                    resp.message = 'Quote Record inserted successfully';
                                }
                                else if(ds.isSuccess()){
                                    resp.success = true;
                                    resp.message = 'Quote Record inserted successfully, Final quote is not pushed';
                                }
                                else{
                                    for(Database.error er : ds.getErrors()){
                                        resp.success = false;
                                        resp.message += 'Product addition failed'+er;
                                    }
                                }
                            }
                        }
                        else{            
                            resp.success = true;
                            resp.message = 'Quote Pricing Record insertion failed ';
                        }
                    }
                    else{                        //PRICING QUOTES NOT INSERTED
                        resp.success = false;
                        resp.message = 'Opportunity Record insertion failed';
                    }   
                } 
            }     
            else{                            
                resp.success = false;
                resp.message = 'Invalid account id or null';
                res.add(resp);
                return res;
            } 
        }
        catch(Exception e){
             System.debug('Save err::::::::::::::'+e);
            System.debug(e.getMessage());
            System.debug(e.getStackTraceString());
            resp.success = false;
            resp.message = 'Exception :'+e.getMessage()+'='+e.getLineNumber()+'=='+e.getCause()+'='+e.getTypeName();   
        }   
        System.debug('*****quote Resp:'+resp);
        res.add(resp);
        System.debug(oppor.ForecastCategoryName + '********ERROR');
        
        return res;
    }
   
    /************************************************************
    * @description Private utility class for searching for products and programs without sharing
    ************************************************************/ 
    private without sharing class searchUtility {
        private List<Product2> retrieveProducts(Set<String> prdctModels, Set<String> prdctFamilies){
            List<Product2> prods = new List<Product2>();
            if(prdctFamilies != null) {
                prods = [
                    SELECT Id, Name, Family FROM Product2
                    WHERE (
                        Name IN :prdctModels AND isActive = true AND Family <> null
                        AND Residual_Forty_Eight__c = NULL AND Residual_Sixty__c = NULL AND Residual_Thirty_Six__c = NULL
                        AND Residual_Twelve__c = NULL AND Residual_Twenty_Four__c = NULL AND VMT_Asset_Id__c <> null
                        AND Family IN :prdctFamilies
                    ) OR ProductCode ='NCE' with system_mode
                ];
            } else {
                prods = [
                    SELECT Id, Name, Family FROM Product2
                    WHERE (
                        Name IN :prdctModels AND isActive = true AND Family <> null
                        AND Residual_Forty_Eight__c = NULL AND Residual_Sixty__c = NULL AND Residual_Thirty_Six__c = NULL
                        AND Residual_Twelve__c = NULL AND Residual_Twenty_Four__c = NULL AND VMT_Asset_Id__c <> null
                    ) OR ProductCode ='NCE' with system_mode
                ];
            }
            return prods;
        }

        private List<TA_MerchandiseProgram__c> retrievePrograms(Set<String> merchPrgrms) {
            List<TA_MerchandiseProgram__c> progs = [SELECT Id, Name, GCSS_Program_Code__c FROM TA_MerchandiseProgram__c WHERE GCSS_Program_Code__c IN :merchPrgrms with system_mode];
            return progs;
        }

        private List<IST__SuperTRUMP_Pricing_Quote__c> retrievePriceQuotes(List<String> quoteIds) {
            List<IST__SuperTRUMP_Pricing_Quote__c> quoteList = [SELECT Id, Quote_number__c, Opportunity__c, quote_type__c FROM IST__SuperTRUMP_Pricing_Quote__c WHERE Id IN :quoteIds with system_mode];
            return quoteList;
        }

        private List<PricebookEntry> retrievePricebook(Map<String, String> mapPrdcts, String quoteCurrency) {
            List<PriceBookEntry> priceBookList = [SELECT Id, Product2Id, Product2.Name FROM PriceBookEntry WHERE PriceBook2.isStandard=true AND Product2Id IN :mapPrdcts.values() AND IsActive = true AND CurrencyIsoCode = :quoteCurrency with system_mode];
            System.debug('PB in search util' + priceBookList);
            System.debug('PB in search util' + priceBookList[0].Product2);
            System.debug('PB in search util' + priceBookList[0].Product2.Name);
            return priceBookList;
        }

        private Database.SaveResult insertContact(Contact cont) {
            Database.SaveResult contDsr;
            contDsr = Database.insert(cont,false,AccessLevel.SYSTEM_MODE);
            return contDsr;
        }

        private List<Database.SaveResult> insertPricingQuotes(List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesList) {
            Database.SaveResult[] dsv;
            dsv = Database.insert(pricingQuotesList,true,AccessLevel.SYSTEM_MODE);
            return dsv;
        }
    }
        
    
    /************************************************************
* Name             : deleteSuperTrumpPrcngQuotes
* Description      : Apex Method
*                    Deletes the pricing quotes records in the system
for associated Opportunity.            
* Input Parameters : String
* Return           : Boolean 
************************************************************/    
    public static Boolean deleteSuperTrumpPrcngQuotes(String opprtntyId){
        try {
            List<IST__SuperTRUMP_Pricing_Quote__c> listTemp= [SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c 
                                                              WHERE Opportunity__c = :opprtntyId WITH USER_MODE];
            if(!listTemp.isEmpty()){
                Database.deleteResult[] drs = Database.delete(listTemp,true);
                String msg;
                for(Database.deleteResult db: drs){
                    if(db.IsSuccess())
                        msg = 'Deleted';
                    else{               
                        for(Database.error err : db.getErrors()){
                            msg +=err;          
                        }            
                    }   
                }
                if(msg == 'Deleted')
                    return true;
                else return false;
            }
            else return true;
        }catch(Exception e){        //EXCEPTION HANDLING
            String msg =  e.getMessage();
            return false;
        }
    } 
    
    
    /************************************************************
* Name             : deleteOpportunityProducts
* Description      : Apex Method
*                    Deletes the opportunity product records in the system
for associated Opportunity.            
* Input Parameters : String
* Return           : Boolean 
************************************************************/    
    public static Boolean deleteOpportunityProducts(String opprtntyId){
        try {
            List<OpportunityLineItem> listTemp= [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :opprtntyId WITH USER_MODE];
            if(!listTemp.isEmpty()){
                Database.deleteResult[] drs = Database.delete(listTemp,true);
                String msg;
                for(Database.deleteResult db: drs){
                    if(db.IsSuccess())
                        msg = 'Deleted';
                    else{               
                        for(Database.error err : db.getErrors()){
                            msg +=err;          
                        }            
                    }   
                }
                if(msg == 'Deleted')
                    return true;
                else return false;
            }
            else return true;
        }catch(Exception e){        //EXCEPTION HANDLING
            String msg =  e.getMessage();
            return false;
        }
    }     
}