/**
* @author  dbacher, salesforce.com
* @date    1/30/19
* @group   
*
* @description
* Summary:      Wrapper class that wraps both an Opportunity and a Quote Template for use by the Create Quote Process
*               Fields derived from TA_Cls_Web_calculateQuote, TA_Cls_Web_saveQuote, TA_Cls_Web_saveQuoteTemplate
* Test Class:   
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 1/30/19      dbacher     
*/

public with sharing class TA_MQA_QuoteWrapper  {
   @AuraEnabled public Date startDate { get; set; }
    @AuraEnabled public Date expirationDate { get; set; }
    @AuraEnabled public String   expirationDateFormat { get; set; }
    @AuraEnabled public Decimal transactionAmount { get; set; }
    @AuraEnabled public Integer FENumPmts { get; set; }
    @AuraEnabled public String accountId { get; set; }
    @AuraEnabled public String accName { get; set; }
    @AuraEnabled public String accBillingAddress { get; set; }
    @AuraEnabled public String accBillingState { get; set; }
    @AuraEnabled public String accBillingstreet { get; set; }
    @AuraEnabled public String accBillingcity { get; set; }
    @AuraEnabled public String accBillingcountry { get; set; }
    @AuraEnabled public String accBillingpostalcode { get; set; }
    @AuraEnabled public String contactName { get; set; }
    @AuraEnabled public String contactEmail { get; set; }
    @AuraEnabled public String siren { get; set; }
    @AuraEnabled public String additionalCosts { get; set; }
    @AuraEnabled public String additionalFees { get; set; }
    @AuraEnabled public String balloonPayment { get; set; }
    @AuraEnabled public String commencementDate { get; set; }
    @AuraEnabled public String currMerchandisingValue { get; set; }
    @AuraEnabled public String customerRate { get; set; }   //not to be used first Time
    @AuraEnabled public String dealerDiscount { get; set; }
    @AuraEnabled public String dealerId { get; set; }
    @AuraEnabled public String dealerNotes { get; set; }
    @AuraEnabled public String dealerSpecificAdditionalCosts { get; set; }
    @AuraEnabled public String dealerSpecificAdditionalFees { get; set; }
    @AuraEnabled public String dealerSpecificNonFinanceableCosts { get; set; }
    @AuraEnabled public String dealerSpecificNonFinanceableFees { get; set; }
    @AuraEnabled public String dealerSpecificTax1 { get; set; }
    @AuraEnabled public String dealerSpecificTax2 { get; set; }
    @AuraEnabled public String dealerSpecificTax3 { get; set; }
    @AuraEnabled public String downPayment { get; set; }
    @AuraEnabled public String EPP_ESC { get; set; }
    @AuraEnabled public String gracePeriod { get; set; }
    @AuraEnabled public String newTransactionState { get; set; }
    @AuraEnabled public String nonFinanceableCosts { get; set; }
    @AuraEnabled public String nonFinanceableFees { get; set; }
    @AuraEnabled public String nonFinancedFee2 { get; set; }
    @AuraEnabled public String nonFinancedTax1 { get; set; }
    @AuraEnabled public String nonFinancedTax2 { get; set; }
    @AuraEnabled public String oppId { get; set; }
    @AuraEnabled public String option { get; set; }
    @AuraEnabled public String partnershipLevel { get; set; }
    @AuraEnabled public String paymentFrequency { get; set; }
    @AuraEnabled public String paymentTiming { get; set; }
    @AuraEnabled public String physicalDamageInsurance { get; set; }
    @AuraEnabled public String quoteCurrency { get; set; }
    @AuraEnabled public String quoteDate { get; set; }
    @AuraEnabled public String quoteDescription { get; set; }
    @AuraEnabled public String quoteName { get; set; }
    @AuraEnabled public String customerIntent { get; set; } //US11254
    @AuraEnabled public String RegulatedNonRegulatedOptions { get; set; } //US11254 
    @AuraEnabled public String quoteNumber { get; set; } //ALM3288 SP
    @AuraEnabled public String quoteStandardRate { get; set; }
    @AuraEnabled public String quoteTemplateId { get; set; }
    @AuraEnabled public String quoteTemplateName { get; set; }
    @AuraEnabled public String quoteTemplateDescription { get; set; }
    @AuraEnabled public Date quoteTemplateStartDate { get; set; }
    @AuraEnabled public Date quoteTemplateExpirationDate { get; set; }
    @AuraEnabled public String quoteType { get; set; }     //not to be used first Time
    @AuraEnabled public String residualValue { get; set; }
    @AuraEnabled public String riskRating { get; set; }
    @AuraEnabled public String skipMonthsInterest { get; set; }
    @AuraEnabled public String skipMonthsPayment { get; set; }
    @AuraEnabled public String tax1 { get; set; }
    @AuraEnabled public String tax2 { get; set; }
    @AuraEnabled public String tax3 { get; set; }
    @AuraEnabled public String templateName { get; set; }
    @AuraEnabled public String termInMonths { get; set; }
    @AuraEnabled public String tradeIn { get; set; }
    @AuraEnabled public String tradeInPayoff { get; set; }
    @AuraEnabled public String transactionStartDate { get; set; }
    @AuraEnabled public Account account{ get; set; }    
    @AuraEnabled public List<TA_merchandisePrograms__c> merchandisePrograms { get; set; }
    @AuraEnabled public List<TA_Products__c> products { get; set; }
    @AuraEnabled public List<TA_QuoteDetails__c> quotes { get; set; }
    @AuraEnabled public String regulatedNonRegulatedValue { get; set; }
    public static Integer thaiDays = 543;
    public TA_MQA_QuoteWrapper() {
        merchandisePrograms = new List<TA_merchandisePrograms__c>();
        products = new List<TA_Products__c>();
        quotes = new List<TA_QuoteDetails__c>();
        
        if(GC_Utility.isDealerPortalUser() && TA_Cls_GenericUtility.currentUserAccount != null){
            dealerId = TA_Cls_GenericUtility.currentUserAccount.Id;
        }
    }
    
    public static TA_MQA_QuoteWrapper getFromOpportunity(String oppId, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings) {
        TA_MQA_QuoteWrapper wrapper = new TA_MQA_QuoteWrapper();
        //ALM3288 SP- added Quote_Number__c in SOQL
        try {
            
            
            Recordwithoutshare recinstance = new Recordwithoutshare();
            Opportunity opp= recinstance.getOpportunityRecord(oppId);
            List<OpportunityLineItem> oppLineItems= recinstance.getOpportunityProdRecord(oppId);
            
            
            
          /*
            
            List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotes = [
                SELECT IST__Term__c 
                FROM IST__SuperTRUMP_Pricing_Quote__c 
                WHERE Opportunity__c = :oppId 
            ];*/
            wrapper.contactName = opp.Quote_Recipient__c;
            
            wrapper.accName = opp.account.Name;
            
            wrapper.accBillingState = opp.account.BillingState;          
            wrapper.accBillingstreet = opp.account.BillingStreet;           
            wrapper.accBillingcity = opp.account.BillingCity;           
            wrapper.accBillingcountry = opp.account.BillingCountry;          
            wrapper.accBillingpostalcode = opp.account.BillingPostalCode;    
            
            if(wrapper.accBillingState == null)
                wrapper.accBillingState ='';
            if(wrapper.accBillingstreet== null)
                wrapper.accBillingState ='';
            if(wrapper.accBillingcity== null)
                wrapper.accBillingcity= '';
            if(wrapper.accBillingcountry== null)
                wrapper.accBillingcountry= '';
            if(wrapper.accBillingpostalcode== null)
                wrapper.accBillingpostalcode= '';
            
            wrapper.accBillingAddress = wrapper.accBillingState+'  '+wrapper.accBillingstreet+'  '+wrapper.accBillingcity+'  '+
                wrapper.accBillingcountry+'  '+wrapper.accBillingpostalcode;
            
            wrapper.accountId = opp.AccountId;   
            
            wrapper.oppId = opp.Id;
            wrapper.dealerId = opp.Dealer__c;
            wrapper.quoteName = opp.Name;
            wrapper.customerIntent = opp.Customer_Intent__c; //US11254 SP
            wrapper.RegulatedNonRegulatedOptions = opp.RegulatedQuoteUK__c;
            wrapper.quoteNumber = opp.Quote_Number__c; //ALM3288 SP
            wrapper.quoteCurrency = opp.CurrencyIsoCode;
            wrapper.quoteDescription = opp.Description;
            wrapper.dealerNotes = opp.Dealer_Notes__c;
            
            
            
            if(quoteInputSettings.get('QuoteDuration') != null){
                //Handling Thai date
                if(UserInfo.getLocale() == 'th_TH'){
                    wrapper.startDate = opp.CreatedDate.date().addYears(thaiDays);
                    wrapper.expirationDate = opp.CreatedDate.date().addDays(Integer.valueOf(quoteInputSettings.get('QuoteDuration').value)).addYears(thaiDays);
                    Date dToday = wrapper.expirationDate;
                    DateTime dt = DateTime.newInstance(dToday.year(), dToday.month(),dToday.day());
                    wrapper.expirationDateFormat = dt.format('dd/MM/yyyy');
                    
                }
                else
                {
                    wrapper.startDate = opp.CreatedDate.date();
                    wrapper.expirationDate = opp.CreatedDate.date().addDays(Integer.valueOf(quoteInputSettings.get('QuoteDuration').value));
                    wrapper.expirationDateFormat = wrapper.expirationDate.format();
                }
                
            }
            else{	
                
                if(UserInfo.getLocale() == 'th_TH'){
                    wrapper.startDate = opp.CreatedDate.date().addYears(thaiDays);
                    wrapper.expirationDate = opp.CloseDate.addYears(thaiDays);
                    
                   
                    Date dToday = wrapper.expirationDate;
                    DateTime dt = DateTime.newInstance(dToday.year(), dToday.month(),dToday.day());
                    wrapper.expirationDateFormat = dt.format('dd/MM/yyyy');
                }
                else
                {
                    wrapper.startDate = System.today();
                    wrapper.expirationDate = opp.CloseDate;
                    wrapper.expirationDateFormat = opp.CloseDate.format();
                }
            }
            
            wrapper.partnershipLevel = wrapper.massageOutputValue(opp.Risk_Rating__c, quoteInputSettings.get('PartnershipLevel'));
            wrapper.downPayment = wrapper.massageOutputValue(opp.Down_Payment__c, quoteInputSettings.get('DownPayment'));
            wrapper.paymentFrequency = wrapper.massageOutputValue(opp.Payment_Frequency__c, quoteInputSettings.get('PaymentFrequency'));
            wrapper.paymentTiming = 'Arrears';
            Wrapper.contactName = wrapper.contactName;
            wrapper.skipMonthsPayment = String.isNotBlank(opp.Skip_Months_Payment__c) ? wrapper.massageOutputValue(opp.Skip_Months_Payment__c.replace(';', ','), quoteInputSettings.get('SkipPayment')) : '';
            wrapper.skipMonthsInterest = String.isNotBlank(opp.Skip_Months_Payment_Interest_Only__c) ? wrapper.massageOutputValue(opp.Skip_Months_Payment_Interest_Only__c.replace(';', ','), quoteInputSettings.get('SkipPaymentInterestOnly')) : '';
            wrapper.gracePeriod = wrapper.massageOutputValue(opp.Grace_Period__c, quoteInputSettings.get('GracePeriod'));
            wrapper.tradeIn = wrapper.massageOutputValue(opp.Trade_In__c, quoteInputSettings.get('TradeIn'));
            wrapper.tradeInPayoff = wrapper.massageOutputValue(opp.Trade_In_Payoff__c, quoteInputSettings.get('TradeInPayoff'));
            wrapper.EPP_ESC = wrapper.massageOutputValue(opp.EPP_ESC__c, quoteInputSettings.get('EPP_ECS'));
            wrapper.physicalDamageInsurance = wrapper.massageOutputValue(opp.Physical_Damage_Insurance__c, quoteInputSettings.get('PhysicalDamageInsurance'));
            wrapper.tax1 = wrapper.massageOutputValue(opp.Tax_1__c, quoteInputSettings.get('Tax1'));
            wrapper.tax2 = wrapper.massageOutputValue(opp.Tax_2__c, quoteInputSettings.get('Tax2'));
            wrapper.tax3 = wrapper.massageOutputValue(opp.Tax_3__c, quoteInputSettings.get('Tax3'));
            wrapper.additionalCosts = wrapper.massageOutputValue(opp.Additional_Costs__c, quoteInputSettings.get('AdditionalCosts'));
            wrapper.additionalFees = wrapper.massageOutputValue(opp.Additional_Fee__c, quoteInputSettings.get('AdditionalFees'));
            wrapper.nonFinancedFee2 = wrapper.massageOutputValue(opp.NonFinancedFee2__c, quoteInputSettings.get('NonFinancedFee2'));
            wrapper.nonFinancedTax1 = wrapper.massageOutputValue(opp.NonFinancedTax1__c, quoteInputSettings.get('NonFinancedTax1'));
            wrapper.nonFinancedTax2 = wrapper.massageOutputValue(opp.NonFinancedTax2__c, quoteInputSettings.get('NonFinancedTax2'));
            wrapper.nonFinanceableCosts = wrapper.massageOutputValue(opp.Non_Financeable_Costs__c, quoteInputSettings.get('NonFinanceableCosts'));
            wrapper.nonFinanceableFees = wrapper.massageOutputValue(opp.Non_Financeable_Fees__c, quoteInputSettings.get('NonFinanceableFees'));
            wrapper.dealerSpecificTax1 = wrapper.massageOutputValue(opp.Dealer_Specific_Tax1__c, quoteInputSettings.get('DealerSpecificTax1'));
            wrapper.dealerSpecificTax2 = wrapper.massageOutputValue(opp.Dealer_Specific_Tax2__c, quoteInputSettings.get('DealerSpecificTax2'));
            wrapper.dealerSpecificTax3 = wrapper.massageOutputValue(opp.Dealer_Specific_Tax3__c, quoteInputSettings.get('DealerSpecificTax3'));
            wrapper.dealerSpecificAdditionalFees = wrapper.massageOutputValue(opp.Dealer_specific_Additional_Fees__c, quoteInputSettings.get('DealerSpecificAdditionalFees'));
            wrapper.dealerSpecificAdditionalCosts = wrapper.massageOutputValue(opp.Dealer_specific_Additional_Costs__c, quoteInputSettings.get('DealerSpecificAdditionalCosts'));
            wrapper.dealerSpecificNonFinanceableFees = wrapper.massageOutputValue(opp.Dealer_specific_NonFinanceable_fees__c, quoteInputSettings.get('DealerSpecificNonFinanceableFees'));
            wrapper.dealerSpecificNonFinanceableCosts = wrapper.massageOutputValue(opp.Dealer_specific_NonFinanceable_Costs__c, quoteInputSettings.get('DealerSpecificNonFinanceableCosts'));
            
            // set dealer variance to the default since it isn't saved
            if(quoteInputSettings.get('DealerVariance')!= null)
                wrapper.dealerDiscount = quoteInputSettings.get('DealerVariance').value;
            
            //set default term from quote settings, overwrite if something different was saved in the pricing quotes
            wrapper.termInMonths = quoteInputSettings.get('Term').value;
           
            
            
            for (OpportunityLineItem o : oppLineItems) {
                TA_Products__c pd = new TA_Products__c();
                
                pd.VMT_Application__c = o.VMT_Application__c;
                pd.VMT_AssetSerialNumber__c = o.VMT_AssetSerialNumber__c;
                pd.VMT_AssetTool__c = o.VMT_AssetTool__c ;
                pd.VMT_AssetVinNumber__c = o.VMT_AssetVinNumber__c;
                pd.VMT_Config__c = o.VMT_Config__c;
                pd.VMT_CurrentUsage__c = o.VMT_CurrentUsage__c;
                pd.VMT_ResidualAmt_Terms__c = o.VMT_ResidualAmt_Terms__c;
                pd.VMT_UsageAmount__c = o.VMT_UsageAmount__c;
                pd.Quote_type__c = o.Quote_type__c; //Added Quote Type US 11062
                pd.productId__c = o.Id;
                pd.status__c = o.Equipment_Status__c;
                pd.quantity__c = o.Quantity;
                pd.salePrice__c = o.UnitPrice;
                if (o.Product2.Name == 'Other Product') {
                    pd.family__c = 'NCE';
                    pd.model__c = o.Model__c;
                }
                else {
                    pd.family__c = o.Product2.Family;
                    pd.model__c = o.Product2.Name;
                }
                pd.year__c = o.Year__c;
                pd.manufacturer__c = o.Manufacturer__c;
                
                // to make VMT call
                //system.debug('o.VMT_Application__c' + o.VMT_Application__c);            
                pd.VMT_Application__c = o.VMT_Application__c;
                //system.debug('o.VMT_CurrentUsage__c' + o.VMT_CurrentUsage__c);            
                pd.VMT_CurrentUSage__c = o.VMT_CurrentUsage__c;
                //system.debug('o.VMT_UsageAmount__c' + o.VMT_UsageAmount__c);            
                pd.VMT_UsageAmount__c = o.VMT_UsageAmount__c;
                
                pd.VMT_AssetTool__c = o.VMT_AssetTool__c;
                pd.VMT_ResidualAmt_Terms__c	 = o.VMT_ResidualAmt_Terms__c	;
                pd.VMT_Application__c = o.VMT_Application__c;
                pd.VMT_AssetSerialNumber__c = o.VMT_AssetSerialNumber__c;
                pd.VMT_AssetVinNumber__c	 = o.VMT_AssetVinNumber__c	;
                pd.VMT_Config__c = o.VMT_Config__c;
                pd.VMT_CurrentUsage__c = o.VMT_CurrentUsage__c;
                pd.VMT_UsageAmount__c = o.VMT_UsageAmount__c;
                
                
                if (o.Merchandise_Program1__r.GCSS_Program_Code__c != null && o.Merchandise_Program1__r.GCSS_Program_Code__c != '') {
                    TA_merchandisePrograms__c merchprog1 = new TA_merchandisePrograms__c();
                    merchprog1.productId__c = o.Id;
                    pd.MerchandiseProgram1__c = o.Id; //ALm3289v1
                    //merchprog1.gcssProgramCode__c = o.Merchandise_Program1__r.GCSS_Program_Code__c;
                    merchprog1.gcssProgramCode__c = o.Merchandise_Program1__r.Id;//ALm3289v1
                    merchprog1.merchandisename__c = o.Merchandise_Program1__r.Name;
                    merchprog1.disclaimer__c = o.Merchandise_Program1__r.Disclaimer__c;
                    merchprog1.variancePercent__c = String.valueOf(o.Merchandise_Program1__r.VariancePercent__c);
                    wrapper.merchandisePrograms.add(merchprog1);
                }
                if (o.Merchandise_Program2__r.GCSS_Program_Code__c != null && o.Merchandise_Program2__r.GCSS_Program_Code__c != '') {
                    TA_merchandisePrograms__c merchprog2 = new TA_merchandisePrograms__c();
                    pd.MerchandiseProgram2__c = o.Id;
                    merchprog2.productId__c = o.Id; //ALm3289v1
                    //merchprog2.gcssProgramCode__c = o.Merchandise_Program2__r.GCSS_Program_Code__c;
                    merchprog2.gcssProgramCode__c = o.Merchandise_Program2__r.Id; //ALm3289v1
                    merchprog2.merchandisename__c = o.Merchandise_Program2__r.Name;
                    merchprog2.disclaimer__c = o.Merchandise_Program2__r.Disclaimer__c;
                    merchprog2.variancePercent__c = String.valueOf(o.Merchandise_Program2__r.VariancePercent__c);
                    wrapper.merchandisePrograms.add(merchprog2);
                }
                if (o.Merchandise_Program3__r.GCSS_Program_Code__c != null && o.Merchandise_Program3__r.GCSS_Program_Code__c != '') {
                    TA_merchandisePrograms__c merchprog3 = new TA_merchandisePrograms__c();
                    merchprog3.productId__c = o.Id;
                    pd.MerchandiseProgram3__c =o.Id; //ALm3289v1
                    merchprog3.gcssProgramCode__c = o.Merchandise_Program3__r.Id; //ALm3289v1
                    merchprog3.merchandisename__c = o.Merchandise_Program3__r.Name;
                    merchprog3.disclaimer__c = o.Merchandise_Program3__r.Disclaimer__c;
                    merchprog3.variancePercent__c = String.valueOf(o.Merchandise_Program3__r.VariancePercent__c);
                    wrapper.merchandisePrograms.add(merchprog3);
                }
                wrapper.products.add(pd);
            }
        }
        catch(Exception e){
            throw new GC_Exception(e.getMessage());
        }
        
        return wrapper;
    }
    
    public static TA_MQA_QuoteWrapper getFromTemplate(String templateId, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings) {
        TA_MQA_QuoteWrapper wrapper = new TA_MQA_QuoteWrapper();
        
        try {
            TA_QuoteTemplate__c quoteTemplate = [
                SELECT Id, Name, Dealer_Account__c, Start_Date__c, Expiration_Date__c, Description__c, Dealer_Notes__c,
                Tax_1__c, Tax_2__c, Tax_3__c, Additional_Costs__c, Additional_Fees__c, Down_Payment__c, Payment_Frequency__c,
                Seasonal_Skips_No_Payments__c, Seasonal_Skips_Interest_Only_Payments__c, Grace_Period__c, Dealer_Discount__c,
                Trade_In__c, Trade_In_Payoff__c, EPP_ESC__c, Physical_Damage_Insurance__c, Non_Financeable_Fees__c,
                Non_Financeable_Costs__c, Dealer_Specific_Tax_1__c, Dealer_Specific_Tax_2__c, Dealer_Specific_Tax_3__c,
                Dealer_Specific_Additional_Fees__c, Dealer_Specific_Additional_Costs__c, Dealer_Specific_Non_Financeable_Fees__c,
                Dealer_Specific_Non_Financeable_Costs__c, Partnership_Level__c, Payment_Timing__c, CurrencyIsoCode
                FROM TA_QuoteTemplate__c
                WHERE Id = :templateId 
                WITH USER_MODE
            ];
            
            List<TA_TemplateProduct__c> templateProducts = [
                SELECT Merchandise_Program_1__r.Id, Merchandise_Program_1__r.Name,
                Merchandise_Program_1__r.VariancePercent__c, Merchandise_Program_2__r.Id,
                Merchandise_Program_2__r.Name, Merchandise_Program_2__r.VariancePercent__c, Description__c,
                Merchandise_Program_3__r.Id, Merchandise_Program_3__r.Name,
                Merchandise_Program_3__r.VariancePercent__c, Merchandise_Program_1__c, Merchandise_Program_2__c,
                Merchandise_Program_3__c, Merchandise_Program_1__r.Active__c, Merchandise_Program_2__r.Active__c,
                Merchandise_Program_3__r.Active__c, Id, Equipment_Status__c, Year__c, Quantity__c, Product__c,
                Product__r.Name, Product__r.Family, Product__r.ProductCode, Sale_Price__c, Merchandise_Program_1__r.Disclaimer__c,
                Merchandise_Program_2__r.Disclaimer__c, Merchandise_Program_3__r.Disclaimer__c,manufacturer__c,
                VMT_Application__c, VMT_AssetSerialNumber__c, VMT_AssetTool__c, VMT_AssetVinNumber__c,
                VMT_Config__c, VMT_CurrentUsage__c, VMT_ResidualAmt_Terms__c, VMT_UsageAmount__c,Quote_Type__c                  
                FROM TA_TemplateProduct__c
                WHERE QuoteTemplate__c = :templateId
                WITH USER_MODE
            ];
            
            //MB changes 5/4/2021
            //set default term from quote settings, overwrite if something different was saved in the pricing quotes
            wrapper.termInMonths = quoteInputSettings.get('Term').value;
            Set<Integer> dfltTerms = new Set<Integer>{
                12, 24, 36, 48, 60, 72
            };
                        
            wrapper.quoteTemplateId = quoteTemplate.Id;
            wrapper.quoteName = quoteTemplate.Name;
            wrapper.quoteTemplateName = quoteTemplate.Name;
            wrapper.quoteCurrency = quoteTemplate.CurrencyIsoCode;
            wrapper.quoteDescription = quoteTemplate.Description__c;
            wrapper.dealerNotes = quoteTemplate.Dealer_Notes__c;
            wrapper.dealerId = quoteTemplate.Dealer_Account__c;
            
            if(quoteInputSettings.get('QuoteDuration') != null){
                //Handling Thai date
                if(UserInfo.getLocale() == 'th_TH'){
                    wrapper.startDate = System.today().addYears(thaiDays);
                    wrapper.expirationDate = System.today().addDays(Integer.valueOf(quoteInputSettings.get('QuoteDuration').value)).addYears(thaiDays);
                    Date dToday = wrapper.expirationDate;
                    DateTime dt = DateTime.newInstance(dToday.year(), dToday.month(),dToday.day());
                    wrapper.expirationDateFormat = dt.format('dd/MM/yyyy');
                    // wrapper.expirationDateFormat = System.today().addDays(Integer.valueOf(quoteInputSettings.get('QuoteDuration').value)).adddays(thaiDays).format();
                    //wrapper.expirationDateFormat = wrapper.expirationDate.format();
                }
                else
                {
                    wrapper.startDate = System.today();
                    wrapper.expirationDate = System.today().addDays(Integer.valueOf(quoteInputSettings.get('QuoteDuration').value));
                    //wrapper.expirationDateFormat = System.today().addDays(Integer.valueOf(quoteInputSettings.get('QuoteDuration').value)).format();
                    wrapper.expirationDateFormat = wrapper.expirationDate.format();
                }
                
            }
            else{
                if(UserInfo.getLocale() == 'th_TH'){
                    wrapper.startDate = System.today().addYears(thaiDays);
                    wrapper.expirationDate = quoteTemplate.Expiration_Date__c.addYears(thaiDays);
                    Date dToday = wrapper.expirationDate;
                    DateTime dt = DateTime.newInstance(dToday.year(), dToday.month(),dToday.day());
                    wrapper.expirationDateFormat = dt.format('dd/MM/yyyy');
                    
                    //wrapper.expirationDateFormat = wrapper.expirationDate.format(');
                }
                else
                {
                    wrapper.startDate = System.today();
                    wrapper.expirationDate = quoteTemplate.Expiration_Date__c;
                    wrapper.expirationDateFormat = quoteTemplate.Expiration_Date__c.format();
                }
                
                
            }
            
            
            
            wrapper.partnershipLevel = wrapper.massageOutputValue(quoteTemplate.Partnership_Level__c, quoteInputSettings.get('PartnershipLevel'));
            wrapper.downPayment = wrapper.massageOutputValue(quoteTemplate.Down_Payment__c, quoteInputSettings.get('DownPayment'));
            wrapper.paymentFrequency = wrapper.massageOutputValue(quoteTemplate.Payment_Frequency__c, quoteInputSettings.get('PaymentFrequency'));
            wrapper.paymentTiming = 'Arrears';
            wrapper.skipMonthsPayment = String.isNotBlank(quoteTemplate.Seasonal_Skips_No_Payments__c) ? wrapper.massageOutputValue(quoteTemplate.Seasonal_Skips_No_Payments__c.replaceAll(';', ','), quoteInputSettings.get('SkipPayment')) : null;
            wrapper.skipMonthsInterest = String.isNotBlank(quoteTemplate.Seasonal_Skips_Interest_Only_Payments__c) ? wrapper.massageOutputValue(quoteTemplate.Seasonal_Skips_Interest_Only_Payments__c.replaceAll(';', ','), quoteInputSettings.get('SkipPaymentInterestOnly')) : null;
            wrapper.gracePeriod = wrapper.massageOutputValue(quoteTemplate.Grace_Period__c, quoteInputSettings.get('GracePeriod'));
            wrapper.dealerDiscount = wrapper.massageOutputValue(quoteTemplate.Dealer_Discount__c, quoteInputSettings.get('DealerVariance'));
            wrapper.tradeIn = wrapper.massageOutputValue(String.valueOf(quoteTemplate.Trade_In__c), quoteInputSettings.get('TradeIn'));
            wrapper.tradeInPayoff = wrapper.massageOutputValue(String.valueOf(quoteTemplate.Trade_In_Payoff__c), quoteInputSettings.get('TradeInPayoff'));
            wrapper.EPP_ESC = wrapper.massageOutputValue(quoteTemplate.EPP_ESC__c, quoteInputSettings.get('EPP_ECS'));
            wrapper.physicalDamageInsurance = wrapper.massageOutputValue(quoteTemplate.Physical_Damage_Insurance__c, quoteInputSettings.get('PhysicalDamageInsurance'));
            wrapper.tax1 = wrapper.massageOutputValue(quoteTemplate.Tax_1__c, quoteInputSettings.get('Tax1'));
            wrapper.tax2 = wrapper.massageOutputValue(quoteTemplate.Tax_2__c, quoteInputSettings.get('Tax2'));
            wrapper.tax3 = wrapper.massageOutputValue(quoteTemplate.Tax_3__c, quoteInputSettings.get('Tax3'));
            wrapper.additionalCosts = wrapper.massageOutputValue(quoteTemplate.Additional_Costs__c, quoteInputSettings.get('AdditionalCosts'));
            wrapper.additionalFees = wrapper.massageOutputValue(quoteTemplate.Additional_Fees__c, quoteInputSettings.get('AdditionalFees'));
            wrapper.nonFinanceableCosts = wrapper.massageOutputValue(quoteTemplate.Non_Financeable_Costs__c, quoteInputSettings.get('NonFinanceableCosts'));
            wrapper.nonFinanceableFees = wrapper.massageOutputValue(quoteTemplate.Non_Financeable_Fees__c, quoteInputSettings.get('NonFinanceableFees'));
            wrapper.dealerSpecificTax1 = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Tax_1__c, quoteInputSettings.get('DealerSpecificTax1'));
            wrapper.dealerSpecificTax2 = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Tax_2__c, quoteInputSettings.get('DealerSpecificTax2'));
            wrapper.dealerSpecificTax3 = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Tax_3__c, quoteInputSettings.get('DealerSpecificTax3'));
            wrapper.dealerSpecificAdditionalFees = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Additional_Fees__c, quoteInputSettings.get('DealerSpecificAdditionalFees'));
            wrapper.dealerSpecificAdditionalCosts = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Additional_Costs__c, quoteInputSettings.get('DealerSpecificAdditionalCosts'));
            wrapper.dealerSpecificNonFinanceableFees = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Non_Financeable_Fees__c, quoteInputSettings.get('DealerSpecificNonFinanceableFees'));
            wrapper.dealerSpecificNonFinanceableCosts = wrapper.massageOutputValue(quoteTemplate.Dealer_Specific_Non_Financeable_Costs__c, quoteInputSettings.get('DealerSpecificNonFinanceableCosts'));
            
            for (TA_TemplateProduct__c tp : templateProducts) {
                List<TA_merchandisePrograms__c> merchprogList = new List<TA_merchandisePrograms__c>();
                TA_Products__c prdct = new TA_Products__c ();
                prdct.productId__c = tp.Product__c;
                prdct.Quote_Type__c = tp.Quote_Type__c;
                
                if (tp.Product__r.ProductCode == 'NCE') {
                    prdct.family__c = 'NCE';
                    prdct.model__c = tp.Description__c;
                }
                else {
                    prdct.family__c = tp.Product__r.Family;
                    prdct.model__c = tp.Product__r.Name;
                }
                prdct.manufacturer__c = tp.manufacturer__c;
                prdct.status__c = tp.Equipment_Status__c;
                prdct.year__c = String.valueOf(tp.Year__c);
                prdct.quantity__c = Integer.valueOf(tp.Quantity__c);
                prdct.salePrice__c = Integer.valueOf(tp.Sale_Price__c);
                
                
                prdct.VMT_Application__c = tp.VMT_Application__c;
                prdct.VMT_AssetSerialNumber__c = tp.VMT_AssetSerialNumber__c;
                prdct.VMT_AssetTool__c = tp.VMT_AssetTool__c ;
                prdct.VMT_AssetVinNumber__c = tp.VMT_AssetVinNumber__c;
                prdct.VMT_Config__c = tp.VMT_Config__c;
                prdct.VMT_CurrentUsage__c = tp.VMT_CurrentUsage__c;
                prdct.VMT_ResidualAmt_Terms__c = tp.VMT_ResidualAmt_Terms__c;
                prdct.VMT_UsageAmount__c = tp.VMT_UsageAmount__c;
                
                
                if (tp.Merchandise_Program_1__c <> null && tp.Merchandise_Program_1__r.Id <> null
                    && tp.Merchandise_Program_1__r.Active__c == true) {
                        TA_merchandisePrograms__c merchprog1 = new TA_merchandisePrograms__c ();
                        merchprog1.productId__c = tp.Product__c;
                        merchprog1.gcssProgramCode__c = tp.Merchandise_Program_1__r.Id;//US12740
                        merchprog1.merchandisename__c = tp.Merchandise_Program_1__r.Name;
                        merchprog1.disclaimer__c = tp.Merchandise_Program_1__r.Disclaimer__c;
                        merchprog1.variancePercent__c = String.valueOf(tp.Merchandise_Program_1__r.VariancePercent__c);
                        if (merchprog1.variancePercent__c <> null) {
                            merchprog1.variancePercent__c = merchprog1.variancePercent__c + '%';
                        }
                        merchprogList.add(merchprog1);
                    }
                
                if (tp.Merchandise_Program_2__c <> null && tp.Merchandise_Program_2__r.Id <> null
                    && tp.Merchandise_Program_2__r.Active__c == true) {
                        TA_merchandisePrograms__c merchprog2 = new TA_merchandisePrograms__c();
                        merchprog2.productId__c = tp.Product__c;
                        merchprog2.gcssProgramCode__c = tp.Merchandise_Program_2__r.Id;//US12740
                        merchprog2.merchandisename__c = tp.Merchandise_Program_2__r.Name;
                        merchprog2.disclaimer__c = tp.Merchandise_Program_2__r.Disclaimer__c;
                        merchprog2.variancePercent__c = String.valueOf(tp.Merchandise_Program_2__r.VariancePercent__c);
                        if (merchprog2.variancePercent__c != null && merchprog2.variancePercent__c != '') {
                            merchprog2.variancePercent__c = merchprog2.variancePercent__c + '%';
                        }
                        merchprogList.add(merchprog2);
                    }
                
                if (tp.Merchandise_Program_3__c <> null && tp.Merchandise_Program_3__r.Id <> null
                    && tp.Merchandise_Program_3__r.Active__c == true) {
                        TA_merchandisePrograms__c merchprog3 = new TA_merchandisePrograms__c();
                        merchprog3.productId__c = tp.Product__c;
                        merchprog3.gcssProgramCode__c = tp.Merchandise_Program_3__r.Id;//US12740
                        merchprog3.merchandisename__c = tp.Merchandise_Program_3__r.Name;
                        merchprog3.disclaimer__c = tp.Merchandise_Program_3__r.Disclaimer__c;
                        merchprog3.variancePercent__c = String.valueOf(tp.Merchandise_Program_3__r.VariancePercent__c);
                        if (merchprog3.variancePercent__c != null && merchprog3.variancePercent__c != '') {
                            merchprog3.variancePercent__c = merchprog3.variancePercent__c + '%';
                        }
                        merchprogList.add(merchprog3);
                    }
                wrapper.merchandisePrograms = merchprogList;
                wrapper.products.add(prdct);
            }
        }
        catch(Exception e){
            throw new GC_Exception(e.getMessage());
        }
        //system.debug('################################$####################################'+wrapper);
        return wrapper;
    }
    
    public TA_Cls_Web_saveQuote.Response writeToOpportunity(Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings,Boolean IsNew) {
        TA_Cls_Web_saveQuote.Response response = new TA_Cls_Web_saveQuote.Response();
        TA_Cls_Web_saveQuote.Request request = new TA_Cls_Web_saveQuote.Request();
        
        request.accountId = accountId;
        request.oppId = oppId;
        request.DealerId = dealerId;
        request.startDate = startDate != null ? Datetime.newInstance(startDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        request.expirationDate = expirationDate != null ? Datetime.newInstance(expirationDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        //request.expirationDateFormat = expirationDate != null ? Datetime.newInstance(expirationDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        request.quoteName = quoteName;
        request.customerIntent = customerIntent; //US11254
        request.RegulatedNonRegulatedOptions = RegulatedNonRegulatedOptions;
        request.quoteCurrency = quoteCurrency;
        request.quoteDescription = quoteDescription;
        request.dealerNotes = dealerNotes;
        request.ContactName = contactName;
        //system.debug('QWERT contactEmail' + contactEmail);
        request.ContactEmail = contactEmail;
        //system.debug('QWERT siren' + siren);
         request.siren = siren;
        request.partnershipLevel = massageInputValue(partnershipLevel, quoteInputSettings.get('PartnershipLevel'));
        request.downPayment = massageInputValue(downPayment, quoteInputSettings.get('DownPayment'));
        request.paymentFrequency = massageInputValue(paymentFrequency, quoteInputSettings.get('PaymentFrequency'));
        request.paymentTiming = paymentTiming;
        request.termInMonths = massageInputValue(termInMonths, quoteInputSettings.get('Term'));
        request.SkipMonthsPayment = massageInputValue(skipMonthsPayment, quoteInputSettings.get('SkipPayment'));
        request.SkipMonthsInterest = massageInputValue(skipMonthsInterest, quoteInputSettings.get('SkipPaymentInterestOnly'));
        request.gracePeriod = massageInputValue(gracePeriod, quoteInputSettings.get('GracePeriod'));
        request.dealerDiscount = massageInputValue(dealerDiscount, quoteInputSettings.get('DealerVariance'));
        request.tradeIn = massageInputValue(tradeIn, quoteInputSettings.get('TradeIn'));
        request.tradeInPayoff = massageInputValue(tradeInPayoff, quoteInputSettings.get('TradeInPayoff'));
        request.EPP_ESC = massageInputValue(EPP_ESC, quoteInputSettings.get('EPP_ECS'));
        request.physicalDamageInsurance = massageInputValue(physicalDamageInsurance, quoteInputSettings.get('PhysicalDamageInsurance'));
        request.tax1 = massageInputValue(tax1, quoteInputSettings.get('Tax1'));
        request.tax2 = massageInputValue(tax2, quoteInputSettings.get('Tax2'));
        request.tax3 = massageInputValue(tax3, quoteInputSettings.get('Tax3'));
        request.additionalCosts = massageInputValue(additionalCosts, quoteInputSettings.get('AdditionalCosts'));
        request.additionalFees = massageInputValue(additionalFees, quoteInputSettings.get('AdditionalFees'));
        request.NonFinancedFee2 = massageInputValue(nonFinancedFee2, quoteInputSettings.get('NonFinancedFee2'));
        request.NonFinancedTax1 = massageInputValue(nonFinancedTax1, quoteInputSettings.get('NonFinancedTax1'));
        request.NonFinancedTax2 = massageInputValue(nonFinancedTax2, quoteInputSettings.get('NonFinancedTax2'));
        request.nonFinanceableCosts = massageInputValue(nonFinanceableCosts, quoteInputSettings.get('NonFinanceableCosts'));
        request.nonFinanceableFees = massageInputValue(nonFinanceableFees, quoteInputSettings.get('NonFinanceableFees'));
        request.dealerSpecificTax1 = massageInputValue(dealerSpecificTax1, quoteInputSettings.get('DealerSpecificTax1'));
        request.dealerSpecificTax2 = massageInputValue(dealerSpecificTax2, quoteInputSettings.get('DealerSpecificTax2'));
        request.dealerSpecificTax3 = massageInputValue(dealerSpecificTax3, quoteInputSettings.get('DealerSpecificTax3'));
        request.dealerSpecificAdditionalFees = massageInputValue(dealerSpecificAdditionalFees, quoteInputSettings.get('DealerSpecificAdditionalFees'));
        request.dealerSpecificAdditionalCosts = massageInputValue(dealerSpecificAdditionalCosts, quoteInputSettings.get('DealerSpecificAdditionalCosts'));
        request.dealerSpecificNonFinanceableFees = massageInputValue(dealerSpecificNonFinanceableFees, quoteInputSettings.get('DealerSpecificNonFinanceableFees'));
        request.dealerSpecificNonFinanceableCosts = massageInputValue(dealerSpecificNonFinanceableCosts, quoteInputSettings.get('DealerSpecificNonFinanceableCosts'));
        
        // set quoteSendEmail__c to true on the TA_QuoteDetails__c so they'll save
        for(TA_QuoteDetails__c qd : quotes){
            qd.quoteSendEmail__c = true;
        }
        
        request.products = products;
        request.quotes = quotes;
        request.merchandisePrograms = merchandisePrograms;
        TA_Cls_Web_saveQuote.isNew = isNew;
        List<TA_Cls_Web_saveQuote.Response> responses = TA_Cls_Web_saveQuote.createQuote(new List<TA_Cls_Web_saveQuote.Request>{request});
        
        if(responses.size() > 0){
            response = responses[0];
        }
        return response;
    }
    
    public TA_Cls_Web_saveQuoteTemplate.Response writeToTemplate(Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings) {
        TA_Cls_Web_saveQuoteTemplate.Response response = new TA_Cls_Web_saveQuoteTemplate.Response();
        TA_Cls_Web_saveQuoteTemplate.Request request = new TA_Cls_Web_saveQuoteTemplate.Request();
        
        request.quoteTemplateIdFromRequest = quoteTemplateId;
        request.startDate = quoteTemplateStartDate != null ? Datetime.newInstance(quoteTemplateStartDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        request.enddate = quoteTemplateExpirationDate != null ? Datetime.newInstance(quoteTemplateExpirationDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        request.templateName = quoteTemplateName;
        request.quoteCurrency = quoteCurrency;
        request.description = quoteTemplateDescription;
        request.dealerNote = dealerNotes;
        
        request.partnershipLevel = massageInputValue(partnershipLevel, quoteInputSettings.get('PartnershipLevel'));
        request.downPayment = massageInputValue(downPayment, quoteInputSettings.get('DownPayment'));
        request.paymentFrequency = massageInputValue(paymentFrequency, quoteInputSettings.get('PaymentFrequency'));
        request.paymentTiming = paymentTiming;
        request.termInMonths = massageInputValue(termInMonths, quoteInputSettings.get('Term'));
        request.SkipMonthsPayment = massageInputValue(skipMonthsPayment, quoteInputSettings.get('SkipPayment'));
        request.SkipMonthsInterest = massageInputValue(skipMonthsInterest, quoteInputSettings.get('SkipPaymentInterestOnly'));
        request.gracePeriod = massageInputValue(gracePeriod, quoteInputSettings.get('GracePeriod'));
        request.dealerDiscount = massageInputValue(dealerDiscount, quoteInputSettings.get('DealerVariance'));
        request.tradeIn = massageInputValue(tradeIn, quoteInputSettings.get('TradeIn'));
        request.tradeInPayoff = massageInputValue(tradeInPayoff, quoteInputSettings.get('TradeInPayoff'));
        request.EPP_ESC = massageInputValue(EPP_ESC, quoteInputSettings.get('EPP_ECS'));
        request.physicalDamageInsurance = massageInputValue(physicalDamageInsurance, quoteInputSettings.get('PhysicalDamageInsurance'));
        request.tax1 = massageInputValue(tax1, quoteInputSettings.get('Tax1'));
        request.tax2 = massageInputValue(tax2, quoteInputSettings.get('Tax2'));
        request.tax3 = massageInputValue(tax3, quoteInputSettings.get('Tax3'));
        request.additionalCosts = massageInputValue(additionalCosts, quoteInputSettings.get('AdditionalCosts'));
        request.additionalFees = massageInputValue(additionalFees, quoteInputSettings.get('AdditionalFees'));
        request.nonFinanceableCosts = massageInputValue(nonFinanceableCosts, quoteInputSettings.get('NonFinanceableCosts'));
        request.nonFinanceableFees = massageInputValue(nonFinanceableFees, quoteInputSettings.get('NonFinanceableFees'));
        request.dealerSpecificTax1 = massageInputValue(dealerSpecificTax1, quoteInputSettings.get('DealerSpecificTax1'));
        request.dealerSpecificTax2 = massageInputValue(dealerSpecificTax2, quoteInputSettings.get('DealerSpecificTax2'));
        request.dealerSpecificTax3 = massageInputValue(dealerSpecificTax3, quoteInputSettings.get('DealerSpecificTax3'));
        request.dealerSpecificAdditionalFees = massageInputValue(dealerSpecificAdditionalFees, quoteInputSettings.get('DealerSpecificAdditionalFees'));
        request.dealerSpecificAdditionalCosts = massageInputValue(dealerSpecificAdditionalCosts, quoteInputSettings.get('DealerSpecificAdditionalCosts'));
        request.dealerSpecificNonFinanceableFees = massageInputValue(dealerSpecificNonFinanceableFees, quoteInputSettings.get('DealerSpecificNonFinanceableFees'));
        request.dealerSpecificNonFinanceableCosts = massageInputValue(dealerSpecificNonFinanceableCosts, quoteInputSettings.get('DealerSpecificNonFinanceableCosts'));
        
        request.products = products;
        request.quotes = quotes;
        request.merchandisePrograms = merchandisePrograms;
        
        List<TA_Cls_Web_saveQuoteTemplate.Response> responses = TA_Cls_Web_saveQuoteTemplate.createQuote(new List<TA_Cls_Web_saveQuoteTemplate.Request>{request});
        
        if(responses.size() > 0){
            response = responses[0];
        }
        return response;
    }
    
    public void setDefaultsFromQuoteSettingInputs(List<TA_MQA_QuoteSettingWrapper> quoteSettingWrapper){
        startDate = System.today();
        paymentTiming = 'Arrears';
        
        for(TA_MQA_QuoteSettingWrapper qs : quoteSettingWrapper){
            switch on qs.databaseField {
                when 'DownPayment'{
                    downPayment = qs.value;
                }
                when 'PartnershipLevel'{
                    partnershipLevel = qs.value;
                }
                when 'Term'{
                    termInMonths = qs.value;
                }
                when 'PaymentFrequency'{
                    paymentFrequency = qs.value;
                }
                when 'DealerVariance'{
                    dealerDiscount = qs.value;
                }
                when 'GracePeriod'{
                    gracePeriod = qs.value;
                }
                when 'TradeIn'{
                    tradeIn = qs.value;
                }
                when 'TradeInPayoff'{
                    tradeInPayoff = qs.value;
                }
                when 'SkipPaymentInterestOnly'{
                    skipMonthsInterest = qs.value;
                }
                when 'SkipPayment'{
                    skipMonthsPayment = qs.value;
                }
                when 'EPP_ECS'{
                    EPP_ESC = qs.value;
                }
                when 'PhysicalDamageInsurance'{
                    physicalDamageInsurance = qs.value;
                }
                when 'Tax1'{
                    tax1 = qs.value;
                }
                when 'Tax2'{
                    tax2 = qs.value;
                }
                when 'Tax3'{
                    tax3 = qs.value;
                }
                when 'AdditionalFees'{
                    additionalFees = qs.value;
                }
                when 'AdditionalCosts'{
                    additionalCosts = qs.value;
                }
                when 'NonFinanceableFees'{
                    nonFinanceableFees = qs.value;
                }
                when 'NonFinanceableCosts'{
                    nonFinanceableCosts = qs.value;
                }
                when 'DealerSpecificTax1'{
                    dealerSpecificTax1 = qs.value;
                }
                when 'DealerSpecificTax2'{
                    dealerSpecificTax2 = qs.value;
                }
                when 'DealerSpecificTax3'{
                    dealerSpecificTax3 = qs.value;
                }
                when 'DealerSpecificAdditionalFees'{
                    dealerSpecificAdditionalFees = qs.value;
                }
                when 'DealerSpecificAdditionalCosts'{
                    dealerSpecificAdditionalCosts = qs.value;
                }
                when 'DealerSpecificNonFinanceableFees'{
                    dealerSpecificNonFinanceableFees = qs.value;
                }
                when 'DealerSpecificNonFinanceableCosts'{
                    dealerSpecificNonFinanceableCosts = qs.value;
                }
                when 'NonFinancedTax1'{
                    nonFinancedTax1 = qs.value;
                }
                when 'NonFinancedTax2'{
                    nonFinancedTax2 = qs.value;
                }
                when 'NonFinancedFee2'{
                    nonFinancedFee2 = qs.value;
                }
                when 'Currency'{
                    quoteCurrency = qs.value;
                }
                when 'QuoteDuration'{
                    //Hanlding thai date
                    if(UserInfo.getLocale() == 'th_TH'){
                        startDate = System.today().addYears(thaiDays);
                        expirationDate = System.today().addDays(Integer.valueOf(qs.value)).addYears(thaiDays);
                        Date dToday = expirationDate;
                        DateTime dt = DateTime.newInstance(dToday.year(), dToday.month(),dToday.day());
                        expirationDateFormat = dt.format('dd/MM/yyyy');
                        //expirationDateFormat = System.today().addDays(Integer.valueOf(qs.value)).adddays(thaiDays).format()+'';
                        // expirationDateFormat = expirationDate.format()+'';
                    }
                    else
                    {
                        startDate = System.today();
                        expirationDate = System.today().addDays(Integer.valueOf(qs.value));
                        expirationDateFormat = System.today().addDays(Integer.valueOf(qs.value)).format()+'';
                    }
                }
            }
        }
    }
    
    public TA_Cls_Web_calculateQuote.Request convertToCalculateRequest(List<TA_MQA_QuoteSettingWrapper> quoteSettingWrappers){
        TA_Cls_Web_calculateQuote.Request request = new TA_Cls_Web_calculateQuote.Request();
        
        request.startDate = startDate != null ? Datetime.newInstance(startDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        request.ExpirationDate = expirationDate != null ? Datetime.newInstance(expirationDate, Time.newInstance(0, 0, 0, 0)).format('YYYY-MM-dd') : null;
        request.quoteCurrency = quoteCurrency;
        request.quoteName = quoteName;
        request.quoteDescription = quoteDescription;
        request.dealerNotes = dealerNotes;
        
        request.products = products;
        request.merchandisePrograms = merchandisePrograms;
        
        request.paymentTiming = paymentTiming;
        
        for(TA_MQA_QuoteSettingWrapper qs : quoteSettingWrappers){
            switch on qs.databaseField {
                when 'DownPayment'{
                    request.downPayment = massageInputValue(downPayment, qs);
                }
                when 'PartnershipLevel'{
                    request.partnershipLevel = massageInputValue(partnershipLevel, qs);
                }
                when 'Term'{
                    request.termInMonths = massageInputValue(termInMonths, qs);
                }
                when 'PaymentFrequency'{
                    request.paymentFrequency = massageInputValue(paymentFrequency, qs);
                }
                when 'DealerVariance'{
                    request.dealerDiscount = massageInputValue(dealerDiscount, qs);
                }
                when 'GracePeriod'{
                    request.gracePeriod = massageInputValue(gracePeriod, qs);
                }
                when 'TradeIn'{
                    request.tradeIn = massageInputValue(tradeIn, qs);
                }
                when 'TradeInPayoff'{
                    request.tradeInPayoff = massageInputValue(tradeInPayoff, qs);
                }
                when 'SkipPaymentInterestOnly'{
                    request.SkipMonthsInterest = massageInputValue(skipMonthsInterest, qs);
                }
                when 'SkipPayment'{
                    request.SkipMonthsPayment = massageInputValue(skipMonthsPayment, qs);
                }
                when 'EPP_ECS'{
                    request.EPP_ESC = massageInputValue(EPP_ESC, qs);
                }
                when 'PhysicalDamageInsurance'{
                    request.PhysicalDamageInsurance = massageInputValue(physicalDamageInsurance, qs);
                }
                when 'Tax1'{
                    request.Tax1 = massageInputValue(tax1, qs);
                }
                when 'Tax2'{
                    request.Tax2 = massageInputValue(tax2, qs);
                }
                when 'Tax3'{
                    request.Tax3 = massageInputValue(tax3, qs);
                }
                when 'AdditionalFees'{
                    request.additionalFees = massageInputValue(additionalFees, qs);
                }
                when 'AdditionalCosts'{
                    request.additionalCosts = massageInputValue(additionalCosts, qs);
                }
                when 'NonFinanceableFees'{
                    request.nonFinanceableFees = massageInputValue(nonFinanceableFees, qs);
                }
                when 'NonFinanceableCosts'{
                    request.nonFinanceableCosts = massageInputValue(nonFinanceableCosts, qs);
                }
                when 'DealerSpecificTax1'{
                    request.dealerSpecificTax1 = massageInputValue(dealerSpecificTax1, qs);
                }
                when 'DealerSpecificTax2'{
                    request.dealerSpecificTax2 = massageInputValue(dealerSpecificTax2, qs);
                }
                when 'DealerSpecificTax3'{
                    request.dealerSpecificTax3 = massageInputValue(dealerSpecificTax3, qs);
                }
                when 'DealerSpecificAdditionalFees'{
                    request.dealerSpecificAdditionalFees = massageInputValue(dealerSpecificAdditionalFees, qs);
                }
                when 'DealerSpecificAdditionalCosts'{
                    request.dealerSpecificAdditionalCosts = massageInputValue(dealerSpecificAdditionalCosts, qs);
                }
                when 'DealerSpecificNonFinanceableFees'{
                    request.dealerSpecificNonFinanceableFees = massageInputValue(dealerSpecificNonFinanceableFees, qs);
                }
                when 'DealerSpecificNonFinanceableCosts'{
                    request.dealerSpecificNonFinanceableCosts = massageInputValue(dealerSpecificNonFinanceableCosts, qs);
                }
                when 'NonFinancedTax1'{
                    request.NonFinancedTax1 = massageInputValue(nonFinancedTax1, qs);
                }
                when 'NonFinancedTax2'{
                    nonFinancedTax2 = qs.value;
                    request.NonFinancedTax2 = massageInputValue(nonFinancedTax2, qs);
                }
                when 'NonFinancedFee2'{
                    nonFinancedFee2 = qs.value;
                    request.NonFinancedFee2 = massageInputValue(nonFinancedFee2, qs);
                }
            }
        }
        
        return request;
    }
    
    // convert value used by UI to value used to save to oppyt/quote template and calculate function
    private String massageInputValue(String value, TA_MQA_QuoteSettingWrapper qs){
        if(qs != null) {
            // if the input is a percentage, append '%' to the end of the string, this is needed for the superTrump calculations
            if (String.isNotBlank(qs.value) && String.isNotBlank(qs.fieldType) &&
                (qs.fieldType.equalsIgnoreCase('Free Form – Percent') || (String.isNotBlank(qs.fieldSubType) && qs.fieldSubType.equalsIgnoreCase(System.Label.MQA_Percent)))) {
                    value = value + '%';
                }
        }
        
        return value;
    }
    
    // convert value saved in oppty/quote template to format used by UI
    private String massageOutputValue(String value, TA_MQA_QuoteSettingWrapper qs){
        if(qs != null) {
            // if the input is a percentage, remove '%' the from end of the string, and set the sub type
            if (String.isNotBlank(value) && String.isNotBlank(qs.fieldType) &&
                (qs.fieldType.equalsIgnoreCase('Free Form – Percent') || String.isNotBlank(qs.fieldSubType))){
                    qs.fieldSubType = value.contains('%') ? System.Label.MQA_Percent : System.Label.MQA_Amount;
                    value = value.remove('%');
                }
        }
        
        return value;
    }
    
    private static Decimal convertToDecimal(String value) {
        if(value == 'undefined' || String.isBlank(value) || value == 'NaN'){
            return null;
        }
        return Decimal.valueOf(value);
    }
    
    //Inner class to get data on without sharing basis.
    private without sharing class Recordwithoutshare{     
        private Opportunity getOpportunityRecord(Id oppId){    
            Id oppRecType = Schema.SObjectType.Opportunity.getrecordtypeinfosbydevelopername().get('Standard_Opportunity_Record_Type').getRecordTypeId();
            Opportunity opp = [
                SELECT Id, Name,Quote_Number__c, AccountId, Dealer__c, Description, Dealer_Notes__c, Start_Date__c, End_Date__c,
                EPP_ESC__c, Down_Payment__c, Grace_Period__c, Payment_Frequency__c, Physical_Damage_Insurance__c,
                Skip_Months_Payment__c, Skip_Months_Payment_Interest_Only__c, Tax_1__c, Tax_2__c, Tax_3__c,
                Additional_Fee__c, Additional_Costs__c, Non_Financeable_Costs__c, Non_Financeable_Fees__c, NonFinancedFee2__c,
                NonFinancedTax1__c, NonFinancedTax2__c, Dealer_Specific_Tax1__c, Dealer_Specific_Tax2__c, Dealer_Specific_Tax3__c,
                Dealer_specific_Additional_Costs__c, Dealer_specific_Additional_Fees__c, Dealer_specific_NonFinanceable_Costs__c,
                Dealer_specific_NonFinanceable_fees__c, CurrencyIsoCode, Risk_Rating__c, Trade_In__c, Trade_In_Payoff__c,
                CreatedDate,Customer_Intent__c, CloseDate,Quote_Recipient__c, Account.Name, Account.BillingStreet, Account.BillingCity, Account.BillingState, 
                Account.BillingPostalCode, Account.BillingCountry, Account.BillingAddress,RegulatedQuoteUK__c FROM Opportunity
                WHERE Id = :oppId AND RecordTypeId = :oppRecType AND LeadSource = 'Mobile Quote App' WITH SYSTEM_MODE LIMIT 1 ]; //US_71339 Added System Mode
            return opp;
        }
        
        
         private List<OpportunityLineItem> getOpportunityProdRecord(Id oppId){ 
            List<OpportunityLineItem> oppLineItems = [
                SELECT Id, Equipment_Status__c,Manufacturer__c, Merchandise_Program1__r.GCSS_Program_Code__c, Merchandise_Program1__r.Name,
                Merchandise_Program1__r.VariancePercent__c, Merchandise_Program1__r.Disclaimer__c, 
                Merchandise_Program2__r.GCSS_Program_Code__c, Merchandise_Program2__r.Disclaimer__c, 
                Merchandise_Program2__r.Name, Merchandise_Program2__r.VariancePercent__c, Merchandise_Program3__r.Disclaimer__c, 
                Merchandise_Program3__r.GCSS_Program_Code__c, Merchandise_Program3__r.Name, 
                Merchandise_Program3__r.VariancePercent__c, UnitPrice, Model__c, Product2.Name, Product2.Family, Quantity, 
                Year__c, VMT_Application__c, VMT_AssetSerialNumber__c, VMT_AssetTool__c, VMT_AssetVinNumber__c, VMT_Config__c, 
                VMT_CurrentUsage__c, VMT_ResidualAmt_Terms__c, VMT_UsageAmount__c, Quote_Type__c 
                FROM OpportunityLineItem
                WHERE OpportunityId = :oppId WITH SYSTEM_MODE LIMIT 10]; //US_71339 Added System Mode
            return oppLineItems;
        }
    } 
}