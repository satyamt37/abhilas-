/*****************************************************************
* Created Date : Mar 11, 2021
* Created By : Udhay

* Version : v1.0
* Description : This class is used to Send fields to Middleware/EDocs
******************************************************************/
public with sharing class MQA_QApp_QuoteLetter {
  @TestVisible  List<Opportunity> oppRecord{get;set;}
  List<OpportunityLineItem> oppLineItemRecord{get;set;}    
  List<IST__SuperTRUMP_Pricing_Quote__c> pqRecord{get;set;}
  String oppCurrencySymbol{get; set;}
  List<TA_QuoteSetting__c> quoteSettingList = new List<TA_QuoteSetting__c>();
  @TestVisible  String crncyCode{get;set;}
  Map<String,String> fldMapingVisibility = new Map<String,String>();
  Map<String,String> fldMapings = new Map<String,String>();
  Map<String,String> mapDBLabels = new Map<String,String>();  
  List<String> formatDBFld = new List<String>{'AdditionalFees','EPP_ECS','AdditionalCosts','NonFinanceableCosts','NonFinanceableFees'
  ,'Tax1','Tax2','TradeIn','TradeInPayoff','PhysicalDamageInsurance','Tax3','DealerSpecificTax1','DealerSpecificTax2',
  'DealerSpecificTax3','DealerSpecificNonFinanceableCots','NonFinancedTax1','NonFinancedTax2','NonFinancedFee2','DealerSpecificAdditionalFees',
     'DealerSpecificAdditionalCosts','DealerSpecificNonFinanceableFees','DealerSpecificNonFinanceableCosts','DownPayment','QuoteNetFinancedAmount','QuoteAPRUK'};
    public MQA_QApp_QuoteLetter() {

    }

    public TA_MQA_SendQuoteEmailHandler.EmailSendResponse generatePDF(String OpportunityId,String inputquoteLanguage,String email) {
    //system.debug('inputquoteLanguage'+inputquoteLanguage);
    TA_MQA_SendQuoteEmailHandler.EmailSendResponse resp;
    String  headerDesc,WSResponse , eDocsError, pdfResponse='', termspecific_QSID;
    Map<String,String> languagesMap = new Map<String,String>();
     resp = new TA_MQA_SendQuoteEmailHandler.EmailSendResponse(false,'PDF Initializing Error!!');

        fldMapings.put('Dealer_specific_NonFinanceable_fees__c','NonFinancableFees');
        fldMapings.put('Dealer_specific_NonFinanceable_Costs__c','NonFinancableCosts');
        fldMapings.put('NonFinancedFee2__c','NonFinancedFee2');
        fldMapings.put('NonFinancedTax1__c','NonFinancedTax1');
        fldMapings.put('NonFinancedTax2__c','NonFinancedTax2');
        fldMapings.put('Physical_Damage_Insurance__c','PhysicalDamageInsurance');
        fldMapings.put('Dealer_specific_Additional_Fees__c','DealerSpecificAdditionalFees');
        fldMapings.put('Dealer_specific_Additional_Costs__c','DealerSpecificNonFinanceableCosts');
        fldMapings.put('Additional_Costs__c','AdditionalCosts');
        fldMapings.put('Additional_Fee__c','AdditionalFees');
        fldMapings.put('IST__Balloon__c','BalloonPayment');
        fldMapings.put('CurrencyIsoCode','Currency');
        fldMapings.put('Dealer_specific_Additional_Costs__c','DealerSpecificAdditionalCosts');
        fldMapings.put('Dealer_specific_NonFinanceable_Costs__c','DealerSpecificNonfinancableCosts');
        fldMapings.put('Dealer_specific_NonFinanceable_fees__c','DealerSpecificNonFinanceableFees');
        fldMapings.put('Dealer_Specific_Tax1__c','DealerSpecificTax1');
        fldMapings.put('Dealer_Specific_Tax2__c','DealerSpecificTax2');
        fldMapings.put('Dealer_Specific_Tax3__c','DealerSpecificTax3');
        fldMapings.put('IST_Discount_Rate__c','DiscountRate');
        fldMapings.put('IST_Standard_Rate__c','StandardRate');
        fldMapings.put('IST_Customer_Rate__c','QuoteCustomerRate');
        fldMapings.put('Discount_Amount__c','QuoteDealerDiscount');//???Merchandising_Discount__c
        fldMapings.put('Down_Payment__c','DownPayment');
        fldMapings.put('EPP_ESC__c','EPP_ECS');
        fldMapings.put('Grace_Period__c','GracePeriod');
        fldMapings.put('paymentwithCtax__c','PaymentWithCtax');//ALM3142 Uday
        //fldMapings.put('IST__Periodicity__c','MonthlyPaymentResult');//???
        fldMapings.put('IST__Periodicity__c','PaymentFrequency');
        //fldMapings.put('Payment_Frequency__c','PaymentFrequency');
        
        fldMapings.put('Non_Financeable_Costs__c','NonFinanceableCosts');
        fldMapings.put('Non_Financeable_Fees__c','NonFinanceableFees');
        fldMapings.put('IST__Payment__c','QuotePayment');
        
        fldMapings.put('IST__Payment_Timing__c','PaymentTimeFrame');
        fldMapings.put('Physical_Damage_Insurance__c','PhysicalDamageInsurance');
        fldMapings.put('Annual_Flat_Interest_Rate__c','QuoteAnnualFlatRate');
        fldMapings.put('IST_APR__c','QuoteAPRUK');
        fldMapings.put('IST__Balloon__c','QuoteBalloonPayment');
        fldMapings.put('Merchandising_Discount__c','QuoteMerchandisingDiscount');
        fldMapings.put('end_Date__c','QuoteDuration');
        fldMapings.put('Middle_East_Flat_Rate__c','QuoetMiddleEastRate');
        fldMapings.put('Middle_East_Reducing_Rate__c','QuoteMiddleEastReducingRate');
        fldMapings.put('name','QuoteName');
        fldMapings.put('Net_Financed_Amount__c','QuoteNetFinancedAmount');
        //fldMapings.put('Quote_Number__c','QuoteID'); //Userstory10631 SP
        fldMapings.put('QuoteOptions','QuoteOptions');
        fldMapings.put('Weekly_Equivalant__c','QuoteWeeklyPayment');
        fldMapings.put('IST__dual__c','ResidualValue');
        fldMapings.put('Skip_Months_Payment__c','SkipPayment');
        fldMapings.put('Skip_Months_Payment_Interest_Only__c','SkipPaymentInterestOnly');
        fldMapings.put('IST_Standard_Rate__c','StandardRate');
        fldMapings.put('Tax_1__c','Tax1');
        fldMapings.put('Tax_2__c','Tax2');
        fldMapings.put('Tax_3__c','Tax3');
        fldMapings.put('Total_Fees_Taxes__c','TaxFees');
        fldMapings.put('IST__Term__c','Term');
        fldMapings.put('Total_Interest_Paid__c','QuoteTotalInterestPaid');//US13345 by Udhay.
        fldMapings.put('Total_Net_Financed__c','TotalSalesPrice');
        fldMapings.put('Trade_In__c','TradeIn');
        fldMapings.put('Trade_In_Payoff__c','TradeInLessPayoff');
        fldMapings.put('Trade_In_Payoff__c','TradeInPayoff');
        fldMapings.put('Weekly_Equivalant__c','QuoteWeeklyPayment');
        fldMapings.put('Middle_East_Flat_Rate__c','QuoteMiddleEastRate');

        //fldMapings.put('IST__FinanceType__c','QuoteType');
        fldMapings.put('Loan','Loan');
        fldMapings.put('FinanceLease','FinanceLease');
        fldMapings.put('OperatingLease','OperatingLease');
        fldMapings.put('HeaderDescription','HeaderDescription');
        
        
        
        SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP WSDoc = new SFWSSFrequestOppletter.iib_APP_DOC_getOpportunityLetterSFDCSOAP();
        SFWSSFrequestOppletter.Opportunity qlRequest = new SFWSSFrequestOppletter.Opportunity();
        //Userstory10631 SP Added Quote_Number__c to the Query.
        
        oppRecord = [SELECT Id, end_Date__c, name, Grace_Period__c, Skip_Months_Payment__c, Skip_Months_Payment_Interest_Only__c, Total_Net_Financed__c, Tax_1__c,
            Tax_2__c, Tax_3__c, Dealer_Specific_Tax1__c, Dealer_Specific_Tax2__c, Dealer_Specific_Tax3__c, EPP_ESC__c, Physical_Damage_Insurance__c,
            Net_Financed_Amount__c, Additional_Costs__c, Additional_Fee__c, Dealer_specific_Additional_Costs__c,
            Dealer_specific_Additional_Fees__c, Dealer_specific_NonFinanceable_Costs__c, Dealer_specific_NonFinanceable_fees__c, Down_Payment__c,
            Non_Financeable_Costs__c, Non_Financeable_Fees__c, NonFinancedFee2__c, NonFinancedTax1__c, NonFinancedTax2__c, Total_Fees_Taxes__c,
            Trade_In__c,Quote_Number__c,RegulatedQuoteUK__c, Trade_In_Payoff__c, CurrencyISOCode, Quote_Recipient__c, Contact_Primary_Email__c, createdby.name, createdby.email,
            account.name ,Account.Account_Country__c,Quote_Letter_Language__c ,amount,Dealer__r.name,Dealer__r.Dealer_Code_del__c,Net_Financed_Amount_Lease__c FROM Opportunity WHERE Id =: OpportunityId WITH USER_MODE limit 1
        ]; //US_71339 Added User Mode
        //system.debug('Opp id = ' + oppRecord);
        //ALM3142 by Uday
        if (oppRecord != null && oppRecord[0] != null && oppRecord[0].name != null) {
            //ALM3317 SP
            //Map<String, String> paymentTimeFrameMap = new Map<String, String>();
            Map<String,Map<String, String>> quoteSettingTranslationsMap = new Map<String,Map<String, String>>();
            /*paymentTimeFrameMap.put('Advance','Advance');
            paymentTimeFrameMap.put('Arrears','Arrears');*/
            //ALM3142 changes end.
            Set < id > qtStngsId = new Set < Id > ();
            if (inputquoteLanguage == null || inputquoteLanguage == '')
                inputquoteLanguage = 'en_US';
            TA_LanguageCode__c code = TA_LanguageCode__c.getInstance(inputquoteLanguage);
            String lgCode = code.Language__c;
            List<String> dbFieldName = new List<String>{'QuoteNetFinancedAmount','QuoteBalloonPayment','QuoteMerchandisingDiscount','QuoteResidualValue','QuoteTax1','QuoteCustomerRate','QuoteStandardRate','QuoteWeeklyPayment','QuotePayment','QuoteDealerDiscount','QuoteTotalInterestPaid','QuoteAnnualFlatRate','MonthlyPaymentResult','QuoteOptions','QuoteAPRUK'}; //Userstory 12255 by SP
            languagesMap.put(inputquoteLanguage, lgCode);
           String portalCountry = GC_Utility.currentUserCountry;
           //system.debug(portalCountry+' Country #############' + oppRecord[0].account.Account_Country__c+' language==========>' + languagesMap + '' + 'quoteLanguage:' + inputquoteLanguage + 'lgCode:' + lgCode+'languagesMap.get(inputquoteLanguage)----------->'+languagesMap.get(inputquoteLanguage));
           quoteSettingList = TA_Cls_GenericUtility.getQuoteSettingsByCountry(portalCountry);
            if (!quoteSettingList.isEmpty()) {
                for (TA_QuoteSetting__c qtstng: quoteSettingList) {
                    if (qtstng.Show_in_Quote_Letter__c == true) {
                        fldMapingVisibility.put(qtstng.database_field__c, 'Yes');
                        qtStngsId.add(qtstng.id);
                        //mapDBLabels.put(qtstng.database_field__c, qtstng.English_Field_Name__c);
                        
                        String dbFld = qtstng.database_field__c;
                        if (dbFld == 'FinanceLease' || dbFld == 'Loan' || dbFld == 'OperatingLease' || dbFieldName.contains(dbFld)) 
                            {    
                                mapDBLabels.put(dbFld, qtstng.English_Field_Name__c);
                            }
                        if (dbFld == 'HeaderDescription') {
                          headerDesc=   qtstng.EmailDescription__c;
                        }
                        if (dbFld == 'TermSpecificCharges') {
                          termspecific_QSID =   qtstng.Id;
                        }
                    
                    } else {
                        fldMapingVisibility.put(qtstng.database_field__c, 'No');
                    }
                }
            }
            
            
            //system.debug('Visibility==============>'+fldMapingVisibility);
            //ALM3142 by Uday -- Added Translated_Choices__c
            //system.debug('qtStngsId --> ' + qtStngsId);
             MQA_QApp_QuoteLetter.QLClassRecord privateObj = new MQA_QApp_QuoteLetter.QLClassRecord();
            List<TA_QuoteTranslation__c> qlTransl = privateObj.getQL(qtStngsId);
            
            
            
            for (TA_QuoteTranslation__c tr: qlTransl)
            {
                   // system.debug('tr --> ' + tr);
                if (tr.Language__c == languagesMap.get(inputquoteLanguage)) {
                    String dbFld = tr.QuoteSetting__r.database_field__c;
                    if (dbFld == 'FinanceLease' || dbFld == 'Loan' || dbFld == 'OperatingLease' || dbFieldName.contains(dbFld)) {
                        if (tr.Translated_Value__c != null)
                            mapDBLabels.put(dbFld, tr.Translated_Value__c);
                    }
                    if (dbFld == 'HeaderDescription') {
                        headerDesc = tr.EmailTransilation__c;
                        headerDesc = String.isNotBlank(headerDesc) ? headerDesc.stripHtmlTags() : '';
                     }
                    //ALM3142 by Uday 
                    //ALM3317 SP  
                    if (dbFld == 'PaymentTimeFrame' || dbFld == 'PaymentFrequency') {
                        Map<String,String> mapValues = new Map<String,String>();
                        String values =   tr.QuoteSetting__r.Choices__c; // ALM3293 SP   
                        String choices =   tr.Translated_Choices__c;
                        if(choices!=null && choices != ''){
                            String outputAstTool = '';
                            String[] choiceList =choices.split(',');
                            // ALM3293 SP
                            String[] valueList = values.contains(';') ? values.split(';') :values.split(',') ;
                            if(choiceList.size() == valueList.size()){
                                for(integer i= 0 ; i< valueList.size() ;i++){
                                    mapValues.put(valueList[i],choiceList[i]);
                                }
                            }
                            if(quoteSettingTranslationsMap.containsKey(dbFld)){
                                quoteSettingTranslationsMap.get(dbFld).putAll(mapValues); 
                            }else{
                            quoteSettingTranslationsMap.put(dbFld,mapValues); 
                            }//ALM3142 changes end.
                        } //ALM3317 SP Changes end.
                        }
                }
            }
            SFWSSFrequestOppletter.OpportunityLetterRequestType requestdata = new SFWSSFrequestOppletter.OpportunityLetterRequestType();
            /*crncyCode = oppRecord[0].CurrencyISOCode;
            oppCurrencySymbol = TA_CurrencyISOandSymbol__c.getInstance(crncyCode).Symbol__c;
            quoteSettingList = TA_Cls_GenericUtility.getQuoteSettingsByCountry(oppRecord[0].Account.Account_Country__c);
            */
            SFWSSFrequestOppletter.Letter oppRequest = new SFWSSFrequestOppletter.Letter();
            QuoteLetterCode__mdt letterinfo = getLetterSetting(portalCountry,languagesMap.get(inputquoteLanguage));
            oppRequest.RequestId = '' + System.currentTimeMillis();
            oppRequest.CountryCode = letterinfo.SF_CountryCode__c;
            oppRequest.CompanyCode = letterinfo.CompanyCode__c;
            oppRequest.LetterCode = letterinfo.DocumentName__c;
            requestdata.Letter = oppRequest;
            Integer salesPrice = oppRecord[0].Amount == null ? 0 : Integer.valueOf(oppRecord[0].Amount);
            Integer taxFees = Integer.valueOf((oppRecord[0].Tax_1__c == null ? 0 : calcPayment(oppRecord[0].Tax_1__c, oppRecord[0].Amount)) + (oppRecord[0].Tax_2__c == null ? 0 : calcPayment(oppRecord[0].Tax_2__c, oppRecord[0].Amount)) + (oppRecord[0].Tax_3__c == null ? 0 : calcPayment(oppRecord[0].Tax_3__c, oppRecord[0].Amount)) + (oppRecord[0].Additional_Costs__c == null ? 0 : calcPayment(oppRecord[0].Additional_Costs__c, oppRecord[0].Amount)) + (oppRecord[0].Additional_Fee__c == null ? 0 : calcPayment(oppRecord[0].Additional_Fee__c, oppRecord[0].Amount)));
            Integer subTot = Integer.valueOf(salesPrice + taxFees);
            Integer downPayment = oppRecord[0].Down_Payment__c == null ? 0 : calcPayment(oppRecord[0].Down_Payment__c, oppRecord[0].Amount);
            String downPayinPerc = calcDownPaymentinPerc(oppRecord[0].Down_Payment__c); //== null ||   !(String.valueof(oppRecord[0].Down_Payment__c).contains('%')))? '': '('+String.valueof(oppRecord[0].Down_Payment__c) +')';
            Integer tradeInPayOff = Integer.valueOf((oppRecord[0].Trade_In__c == null ? 0 : Integer.valueOf(oppRecord[0].Trade_In__c)) - (oppRecord[0].Trade_In_Payoff__c == null ? 0 : Integer.valueOf(oppRecord[0].Trade_In_Payoff__c)));
            Integer finAmt = Integer.valueOf(subTot - downPayment - tradeInPayOff);

            Integer depositsTradeIns = Integer.valueOf(downPayment + tradeInPayOff);
            Integer UpfrontTaxFees = Integer.valueOf(oppRecord[0].Non_Financeable_Costs__c == null ? 0 : calcPayment(oppRecord[0].Non_Financeable_Costs__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].Non_Financeable_Fees__c == null ? 0 : calcPayment(oppRecord[0].Non_Financeable_Fees__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].NonFinancedFee2__c == null ? 0 : calcPayment(oppRecord[0].NonFinancedFee2__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].NonFinancedTax1__c == null ? 0 : calcPayment(oppRecord[0].NonFinancedTax1__c, oppRecord[0].Net_Financed_Amount__c)) +  //ALM3360 Changed Amount field to new financed amount as per Lauren email
                Integer.valueOf(oppRecord[0].NonFinancedTax2__c == null ? 0 : calcPayment(oppRecord[0].NonFinancedTax2__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].Dealer_specific_NonFinanceable_Costs__c == null ? 0 : calcPayment(oppRecord[0].Dealer_specific_NonFinanceable_Costs__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].Dealer_specific_NonFinanceable_fees__c == null ? 0 : calcPayment(oppRecord[0].Dealer_specific_NonFinanceable_fees__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].Dealer_specific_Additional_Fees__c == null ? 0 : calcPayment(oppRecord[0].Dealer_specific_Additional_Fees__c, oppRecord[0].Amount)) +
                Integer.valueOf(oppRecord[0].Dealer_specific_Additional_Costs__c == null ? 0 : calcPayment(oppRecord[0].Dealer_specific_Additional_Costs__c, oppRecord[0].Amount));
            qlRequest.FinancedAmount = finAmt + '';
            if (oppRecord[0].end_Date__c != null) {
                Datetime dt = (Datetime) oppRecord[0].end_Date__c;
                String d = dt.format('MM/dd/yyyy');
                qlRequest.EndDate = assignOpportunity(d, 'end_Date__c', 0);
            }
            qlRequest.DepositsTradeins = depositsTradeIns + '';
            qlRequest.UpfrontTaxFees = UpfrontTaxFees + '';
            //Updated header Desciption Visibility 12254
            qlRequest.HeaderDesc = assignOpportunity(headerDesc, 'headerDesc', oppRecord[0].Amount);
            qlRequest.QuoteName = assignOpportunity(oppRecord[0].name, 'name', oppRecord[0].Amount);
            qlRequest.OppDealerCode = assignOpportunity(oppRecord[0].Dealer__r.Dealer_Code_del__c, 'Dealer__r.Dealer_Code_del__c', oppRecord[0].Amount);
            qlRequest.GracePeriod = assignOpportunity(oppRecord[0].Grace_Period__c, 'Grace_Period__c', oppRecord[0].Amount);
            qlRequest.SkipPayment = assignOpportunity(oppRecord[0].Skip_Months_Payment__c, 'Skip_Months_Payment__c', oppRecord[0].Amount);
            qlRequest.SkipPaymentInterestOnly = assignOpportunity(oppRecord[0].Skip_Months_Payment_Interest_Only__c, 'Skip_Months_Payment_Interest_Only__c', oppRecord[0].Amount);
            qlRequest.TotalSalesPrice = assignOpportunity(oppRecord[0].Amount + '', 'Total_Net_Financed__c', oppRecord[0].Amount);
            qlRequest.Tax1 = assignOpportunity(oppRecord[0].Tax_1__c, 'Tax_1__c', oppRecord[0].Amount);
            qlRequest.Tax2 = assignOpportunity(oppRecord[0].Tax_2__c, 'Tax_2__c', oppRecord[0].Amount);
            qlRequest.Tax3 = assignOpportunity(oppRecord[0].Tax_3__c, 'Tax_3__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificTax1 = assignOpportunity(oppRecord[0].Dealer_Specific_Tax1__c, 'Dealer_Specific_Tax1__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificTax2 = assignOpportunity(oppRecord[0].Dealer_Specific_Tax2__c, 'Dealer_Specific_Tax2__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificTax3 = assignOpportunity(oppRecord[0].Dealer_Specific_Tax3__c, 'Dealer_Specific_Tax3__c', oppRecord[0].Amount);
            qlRequest.EPPECS = assignOpportunity(oppRecord[0].EPP_ESC__c, 'EPP_ESC__c', oppRecord[0].Amount);
            qlRequest.PhysicalDamageInsurance = assignOpportunity(oppRecord[0].Physical_Damage_Insurance__c, 'Physical_Damage_Insurance__c', oppRecord[0].Amount); //US10876 by Udhay
            qlRequest.QuoteID = assignOpportunity(oppRecord[0].Quote_Number__c, 'Quote_Number__c', oppRecord[0].Amount); //Userstory10631
            if(oppRecord[0].RegulatedQuoteUK__c=='Regulated'){
            qlRequest.RegulatedQuoteUK = assignOpportunity(oppRecord[0].RegulatedQuoteUK__c, 'RegulatedQuoteUK__c', oppRecord[0].Amount); //Userstory13879
            }
            qlRequest.FinancedAmount =  finAmt + '';
            //qlRequest.QuoteNetFinancedAmount = finAmt + '';
            //US10876 not to use any calcualtion, map directly from opportunity
            qlRequest.QuoteNetFinancedAmount =  assignOpportunity(oppRecord[0].Net_Financed_Amount__c + '','Net_Financed_Amount__c',oppRecord[0].Amount);
            qlRequest.QuoteNetFinancedAmountLease =  assignOpportunity(oppRecord[0].Net_Financed_Amount_Lease__c + '','Net_Financed_Amount__c',oppRecord[0].Amount);
            qlRequest.QuoteEquipmentAmount =  assignOpportunity(oppRecord[0].Amount + '','Net_Financed_Amount__c',oppRecord[0].Amount);
            
             //Userstory 12255 by SP
            qlRequest.QuoteNetFinancedAmountLabel = mapDBLabels.containsKey('QuoteNetFinancedAmount')?  mapDBLabels.get('QuoteNetFinancedAmount') : '' ;
            qlRequest.AdditionalCosts = assignOpportunity(oppRecord[0].Additional_Costs__c, 'Additional_Costs__c', oppRecord[0].Amount);
            qlRequest.AdditionalFees = assignOpportunity(oppRecord[0].Additional_Fee__c, 'Additional_Fee__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificAdditionalCosts = assignOpportunity(oppRecord[0].Dealer_specific_Additional_Costs__c, 'Dealer_specific_Additional_Costs__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificAdditionalFees = assignOpportunity(oppRecord[0].Dealer_specific_Additional_Fees__c, 'Dealer_specific_Additional_Fees__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificNonfinancableCosts = assignOpportunity(oppRecord[0].Dealer_specific_NonFinanceable_Costs__c, 'Dealer_specific_NonFinanceable_Costs__c', oppRecord[0].Amount);
            qlRequest.DealerSpecificNonFinanceableFees = assignOpportunity(oppRecord[0].Dealer_specific_NonFinanceable_fees__c, 'Dealer_specific_NonFinanceable_fees__c', oppRecord[0].Amount);
            qlRequest.DownPayment = assignOpportunity(oppRecord[0].Down_Payment__c, 'Down_Payment__c', oppRecord[0].Amount);
            qlRequest.NonFinancableCosts = assignOpportunity(oppRecord[0].Non_Financeable_Costs__c, 'Non_Financeable_Costs__c', oppRecord[0].Amount);
            qlRequest.NonFinancableFees = assignOpportunity(oppRecord[0].Non_Financeable_Fees__c, 'Non_Financeable_Fees__c', oppRecord[0].Amount);
            qlRequest.NonFinancedFee2 = assignOpportunity(oppRecord[0].NonFinancedFee2__c, 'NonFinancedFee2__c', oppRecord[0].Amount);
            qlRequest.NonFinancedTax1 = assignOpportunity(oppRecord[0].NonFinancedTax1__c, 'NonFinancedTax1__c', oppRecord[0].Amount);
            qlRequest.NonFinancedTax2 = assignOpportunity(oppRecord[0].NonFinancedTax2__c, 'NonFinancedTax2__c', oppRecord[0].Amount);
            qlRequest.TaxFees = assignOpportunity(oppRecord[0].Total_Fees_Taxes__c + '', 'Total_Fees_Taxes__c', oppRecord[0].Amount);
            qlRequest.TradeIn = assignOpportunity(oppRecord[0].Trade_In__c, 'Trade_In__c', oppRecord[0].Amount);
            qlRequest.TradeInPayoff = assignOpportunity(oppRecord[0].Trade_In_Payoff__c, 'Trade_In_Payoff__c', oppRecord[0].Amount);
            qlRequest.Currency_x = assignOpportunity(oppRecord[0].CurrencyISOCode, 'CurrencyISOCode', oppRecord[0].Amount);
            qlRequest.SF2SFDealerName = assignOpportunity(oppRecord[0].Dealer__r.name, 'Dealer__r.name', oppRecord[0].Amount);
            qlRequest.CreatedBy = assignOpportunity(oppRecord[0].CreatedBy.name, 'CreatedBy.name', oppRecord[0].Amount);
            qlRequest.DealerEmail = assignOpportunity(oppRecord[0].createdby.email, 'createdby.email', oppRecord[0].Amount);
            qlRequest.CustomerName = assignOpportunity(oppRecord[0].account.name, 'account.name', oppRecord[0].Amount);
            qlRequest.ContactName = assignOpportunity(oppRecord[0].Quote_Recipient__c, email, oppRecord[0].Amount);
            qlRequest.CustomerEmail = assignOpportunity(oppRecord[0].Contact_Primary_Email__c, 'Contact_Primary_Email__c', oppRecord[0].Amount);
            //Term specific insurance for term 60.USerstory 10632 by Udhay
            String defaultTerm='60';
            //system.debug('######'+qlRequest.TotalSalesPrice);
            if(qlRequest.TotalSalesPrice != null &&  qlRequest.TotalSalesPrice != ''){
            qlRequest.TermSpecificCharge =String.valueOf(Decimal.valueOf(TA_Cls_calc_SuperTrump.calcFinanceConfig(Decimal.valueOf(qlRequest.TotalSalesPrice), defaultTerm, String.valueOf(termspecific_QSID))));
            }
            //system.debug('######'+qlRequest.TermSpecificCharge);
            oppLineItemRecord = [select id, Equipment_Status__c, Year__c, Manufacturer__c, Model__c, Quote_Type__c, TotalPrice, Quantity,
                VMT_Application__c,VMT_CurrentUsage__c,VMT_UsageAmount__c, VMT_Config__c, VMT_AssetTool__c from opportunitylineitem where Opportunity.id =: OpportunityId WITH USER_MODE
            ];//US_71339 Added User Mode
            SFWSSFrequestOppletter.OpportunityLineItems oppLineitems = new SFWSSFrequestOppletter.OpportunityLineItems();
            SFWSSFrequestOppletter.OpportunityLineItem[] listofoppLineItem = new List < SFWSSFrequestOppletter.OpportunityLineItem > ();
            for (opportunitylineitem o: oppLineItemRecord) {
                SFWSSFrequestOppletter.OpportunityLineItem oppLineitem = new SFWSSFrequestOppletter.OpportunityLineItem();
                String status = o.Equipment_Status__c;
                //ALM3275 SP
                /*if(status == 'New')
                   status =  system.Label.MQA_New;
                else  if(status == 'Used')
                   status =  system.Label.MQA_Used;*/
                oppLineItem.EquipmentStatus = assignOpportunity(status, 'status', oppRecord[0].Amount);
                //ALM3142
                oppLineItem.Year =  o.Year__c;
                oppLineItem.Manufacturer = assignOpportunity(o.Manufacturer__c, 'Manufacturer__c', oppRecord[0].Amount);
                oppLineItem.Model = assignOpportunity(o.Model__c, 'Model__c', oppRecord[0].Amount);
                //US 11062 Add Quote Type to letter
                oppLineItem.QuoteType = assignOpportunity(o.Quote_Type__c, 'Quote_Type__c', oppRecord[0].Amount);
                oppLineItem.TotalPrice = assignOpportunity(o.TotalPrice + '', 'TotalPrice', oppRecord[0].Amount);
                oppLineItem.Quantity = assignOpportunity(o.Quantity + '', 'Quantity', oppRecord[0].Amount);
                oppLineItem.VMTApplication = assignOpportunity(o.VMT_Application__c, 'VMT_Application__c', oppRecord[0].Amount);
                //ALM3290
                oppLineItem.VMTCurrentUsage = assignOpportunity(o.VMT_CurrentUsage__c, 'VMT_CurrentUsage__c', oppRecord[0].Amount);
                oppLineItem.VMTUsageAmount = assignOpportunity(o.VMT_UsageAmount__c, 'VMT_UsageAmount__c', oppRecord[0].Amount);         
                oppLineItem.VMTAssetTool = assignOpportunity(formatMultipleString(o.VMT_AssetTool__c), 'VMT_AssetTool__c', oppRecord[0].Amount);
                oppLineItem.VMTConfig = assignOpportunity(formatMultipleString(o.VMT_Config__c), 'VMT_Config__c', oppRecord[0].Amount);
                listofoppLineItem.add(oppLineItem);
            }
            oppLineitems.OpportunityLineItem = listofoppLineItem;
            //system.debug('listofoppLineItem= ' + listofoppLineItem);
            pqRecord = [select id, IST__Term__c, IST__FinanceType__c, Net_Financed_Amount__c, IST__Payment__c, IST__Periodicity__c, IST__Payment_Timing__c,Discount_Amount__c,
                paymentwithCtax__c, IST_APR__c, Middle_East_Flat_Rate__c, Middle_East_Reducing_Rate__c, IST_Standard_Rate__c, IST__Balloon__c, IST_Option__c, IST__Residual__c,
                Annual_Flat_Interest_Rate__c, IST_Discount_Rate__c, IST_Customer_Rate__c, Merchandising_Discount__c, Total_Interest_Paid__c, Weekly_Equivalant__c from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: OpportunityId WITH USER_MODE
            ];//US_71339 Added User Mode
            SFWSSFrequestOppletter.PricingQuotes pqs = new SFWSSFrequestOppletter.PricingQuotes();
            SFWSSFrequestOppletter.PricingQuote[] listofoppPQ = new List < SFWSSFrequestOppletter.PricingQuote > ();
            
            //15076 - Flag for finance lease in the quote
           qlRequest.isQQhasLease = 'No';
           qlRequest.isQQhasLoan = 'No';
           for (IST__SuperTRUMP_Pricing_Quote__c o: pqRecord) {
               if(o.IST__FinanceType__c.contains('FinanceLease')){
                        qlRequest.isQQhasLease = 'Yes';
                    }
                if(o.IST__FinanceType__c.contains('Loan')){
                        qlRequest.isQQhasLoan = 'Yes'; //19114 by Udhay
                    }
                	
            }
            
            
            for (IST__SuperTRUMP_Pricing_Quote__c o: pqRecord) {
                if(assignOpportunity(o.IST__FinanceType__c, o.IST__FinanceType__c, oppRecord[0].Amount) != '')
                {
                    SFWSSFrequestOppletter.PricingQuote pq = new SFWSSFrequestOppletter.PricingQuote();
                    //US 16574 - to get label
                    pq.QuoteTypeLabel = (assignOpportunity(o.IST__FinanceType__c, o.IST__FinanceType__c, oppRecord[0].Amount));
                    pq.QuoteType  = o.IST__FinanceType__c;
              		pq.DownPayment = assignOpportunity(oppRecord[0].Down_Payment__c, 'Down_Payment__c', oppRecord[0].Amount);
                    pq.AcceleratedTerm = Integer.valueOf(o.IST__Term__c) -1+'';
                    //system.debug(pq.QuoteType+'###'+pq.QuoteTypeLabel);
                    
                    pq.Term = assignOpportunity(o.IST__Term__c + '', 'IST__Term__c', oppRecord[0].Amount);
                    pq.MonthlyPaymentResult = assignOpportunity(o.Net_Financed_Amount__c + '', 'Net_Financed_Amount__c', oppRecord[0].Amount);
                    pq.PaymentWithCTax = assignOpportunity(o.paymentwithCtax__c + '', 'paymentwithCtax__c', oppRecord[0].Amount);
                    pq.QuotePayment = assignOpportunity(o.IST__Payment__c + '', 'IST__Payment__c', oppRecord[0].Amount);
                    //Userstory 12255 by SP
                    
                          pq.QuoteBalloonPaymentLabel = mapDBLabels.containsKey('QuoteBalloonPayment')?  mapDBLabels.get('QuoteBalloonPayment') : '' ; 
                    pq.QuotePaymentLabel = mapDBLabels.containsKey('QuotePayment')?  mapDBLabels.get('QuotePayment') : '' ; 
                    pq.QuoteResidualValueLabel = mapDBLabels.containsKey('QuoteResidualValue')?  mapDBLabels.get('QuoteResidualValue') : '' ; 
                    pq.TotalInterestPaidLabel = mapDBLabels.containsKey('QuoteTotalInterestPaid')?  mapDBLabels.get('QuoteTotalInterestPaid') : '' ; 
                    pq.QuoteWeeklyPaymentLabel = mapDBLabels.containsKey('QuoteWeeklyPayment')?  mapDBLabels.get('QuoteWeeklyPayment') : '' ; 
                    pq.StandardRateLabel = mapDBLabels.containsKey('QuoteStandardRate')?  mapDBLabels.get('QuoteStandardRate') : '' ; 
                    pq.CustomerRateLabel = mapDBLabels.containsKey('QuoteCustomerRate')?  mapDBLabels.get('QuoteCustomerRate') : '' ; 
                    pq.QuoteTax1Label = mapDBLabels.containsKey('QuoteTax1')?  mapDBLabels.get('QuoteTax1') : '' ; 
                    pq.QuoteDealerDiscountLabel = mapDBLabels.containsKey('QuoteDealerDiscount')?  mapDBLabels.get('QuoteDealerDiscount') : '' ; 
                    pq.QuoteMerchandisingDiscountLabel = mapDBLabels.containsKey('QuoteMerchandisingDiscount')?  mapDBLabels.get('QuoteMerchandisingDiscount') : '' ; 
                    pq.QuoteAnnualFlatRateLabel = mapDBLabels.containsKey('QuoteAnnualFlatRate')?  mapDBLabels.get('QuoteAnnualFlatRate') : '' ; 
                    pq.MonthlyPaymentResultLabel = mapDBLabels.containsKey('MonthlyPaymentResult')?  mapDBLabels.get('MonthlyPaymentResult') : '' ;
                    pq.QuoteOptionsLabel = mapDBLabels.containsKey('QuoteOptions')?  mapDBLabels.get('QuoteOptions') : '' ;
                    pq.QuoteAPRUKLabel = mapDBLabels.containsKey('QuoteAPRUK')?  mapDBLabels.get('QuoteAPRUK') : '' ;
                   
                    //ALM3317 SP
                    if(quoteSettingTranslationsMap.ContainsKey('PaymentFrequency') && quoteSettingTranslationsMap.get('PaymentFrequency').ContainsKey(o.IST__Periodicity__c)){
                        pq.PaymentFrequency = assignOpportunity(quoteSettingTranslationsMap.get('PaymentFrequency').get(o.IST__Periodicity__c), 'IST__Periodicity__c', oppRecord[0].Amount);   
                    }else{
                        pq.PaymentFrequency = assignOpportunity(o.IST__Periodicity__c, 'IST__Periodicity__c', oppRecord[0].Amount);
                    }
                    if(quoteSettingTranslationsMap.ContainsKey('PaymentTimeFrame') && quoteSettingTranslationsMap.get('PaymentTimeFrame').ContainsKey(o.IST__Payment_Timing__c)){
                        pq.PaymentTimeFrame = assignOpportunity(quoteSettingTranslationsMap.get('PaymentTimeFrame').get(o.IST__Payment_Timing__c), 'IST__Payment_Timing__c', oppRecord[0].Amount);   
                    }else{
                        pq.PaymentTimeFrame = assignOpportunity(o.IST__Payment_Timing__c, 'IST__Payment_Timing__c', oppRecord[0].Amount);
                    }
                    // ALM3142 by Uday
                    //pq.PaymentTimeFrame = assignOpportunity(quoteSettingTranslationsMap.get('PaymentTimeFrame').get(o.IST__Payment_Timing__c), 'IST__Payment_Timing__c', oppRecord[0].Amount);
                    pq.JPCtaxAmount = assignOpportunity(o.paymentwithCtax__c + '', 'paymentwithCtax__c', oppRecord[0].Amount);
                    pq.QuoteAnnualFlatRate = assignOpportunity(o.Annual_Flat_Interest_Rate__c + '', 'Annual_Flat_Interest_Rate__c', oppRecord[0].Amount);
                    pq.QuoteAPRUK = assignOpportunity(o.IST_APR__c + '', 'IST_APR__c', oppRecord[0].Amount);
                    pq.QuoteMiddleEastRate = assignOpportunity(o.Middle_East_Flat_Rate__c + '', 'Middle_East_Flat_Rate__c', oppRecord[0].Amount);
                    pq.QuoteMiddleEastReducingRate = assignOpportunity(o.Middle_East_Reducing_Rate__c + '', 'Middle_East_Reducing_Rate__c', oppRecord[0].Amount);
                    pq.QuoteStandardRate = assignOpportunity(o.IST_Standard_Rate__c + '', 'IST_Standard_Rate__c', oppRecord[0].Amount);
                    if(o.IST__Balloon__c == null){
                        pq.QuoteBalloonPayment = assignOpportunity('', 'IST__Balloon__c', oppRecord[0].Amount);
                    }
                    else
                    {
                        pq.QuoteBalloonPayment = assignOpportunity(o.IST__Balloon__c + '', 'IST__Balloon__c', oppRecord[0].Amount);
                    }
                    pq.QuoteOptions = assignOpportunity(o.IST_Option__c, 'IST_Option__c', oppRecord[0].Amount);
                    Decimal residual = o.IST__Residual__c;
                    if(residual == null || residual == 0)
                    {
                        pq.QuoteResidualValue = assignOpportunity( '', 'IST__Residual__c', oppRecord[0].Amount);    
                    }
                    else{
                        pq.QuoteResidualValue = assignOpportunity(residual+ '', 'IST__Residual__c', oppRecord[0].Amount);
                    }
                    pq.TotalInterestPaid = assignOpportunity(o.Total_Interest_Paid__c + '', 'Total_Interest_Paid__c', oppRecord[0].Amount);
                    pq.QuoteWeeklyPayment = assignOpportunity(o.Weekly_Equivalant__c + '', 'Weekly_Equivalant__c', oppRecord[0].Amount);
                    //pq.QuoteTotalInterestPaid = assignOpportunity( o.Total_Interest_Paid__c + '','Total_Interest_Paid__c',oppRecord[0].Amount);
                    pq.CustomerRate = assignOpportunity(o.IST_Customer_Rate__c + '', 'IST_Customer_Rate__c', oppRecord[0].Amount);
                    pq.StandardRate = assignOpportunity(o.IST_Standard_Rate__c + '', 'IST_Standard_Rate__c', oppRecord[0].Amount);
                    pq.DealerDiscount = assignOpportunity(o.Discount_Amount__c + '', 'Discount_Amount__c', oppRecord[0].Amount);
                    pq.SubTotal = subTot + '';
                    pq.DiscountRate = assignOpportunity(o.IST_Discount_Rate__c + '', 'IST_Discount_Rate__c', oppRecord[0].Amount);
                    //pq.MerchandiseDiscount =assignOpportunity(o.Merchandising_Discount__c + '', 'Merchandising_Discount__c', oppRecord[0].Amount);
                    listofoppPQ.add(pq);
                }
            }
            //system.debug('listofoppPQ= ' + listofoppPQ);

            pqs.PricingQuote = listofoppPQ;
            qlRequest.OpportunityLineItems = oppLineitems;
            qlRequest.PricingQuotes = pqs;
            requestdata.Opportunity = qlRequest;
            //system.debug('Webservice request ################# ' + requestdata);
            WSResponse = WSDoc.getOpportunityLetter(requestdata);
            //system.debug('Webservice response ###################### ' + WSResponse);
            if (WSResponse != null) {
                Dom.Document doc = new Dom.Document();
                doc.load(WSResponse);

                for (Dom.XmlNode fluxNode: doc.getRootElement().getChildElements()) {
                    if (fluxNode.getName() == 'pdfRequest') {
                        pdfResponse = fluxNode.getText();
                        eDocsError = 'No';
                       // system.debug('PDF Response ###############' + pdfResponse);
                        resp = new TA_MQA_SendQuoteEmailHandler.EmailSendResponse(true, pdfResponse);
                       // system.debug('Email Response ###############' + resp);
                        return resp;
                    }
                    if (fluxNode.getName() == 'Error') {
                        for (Dom.XmlNode fluxChildNode: fluxNode.getChildElements()) {
                            if (fluxChildNode.getName() == 'DisplayMessage' && fluxChildNode.getText() != '' && pdfResponse == '') {
                                eDocsError = fluxChildNode.getText();
                                resp = new TA_MQA_SendQuoteEmailHandler.EmailSendResponse(false, eDocsError);
                                return resp;
                            }
                        }
                    }
                }
            }
        }
        return resp;
        }
        public String assignOpportunity(String qsValue, String apiName, Decimal totalAmt) {
            String value = '';
            //system.debug('apiName=====>' + apiName+'qsValue=====>' + qsValue);

            if (qsValue != null) {
                if (apiName != null && fldMapings.containskey(apiName)) {
                    String dbFld = fldMapings.get(apiName);
                   // system.debug('dbFld=====>' + dbFld+'fldMapings=====>' + fldMapings.containskey(apiName));
                   // system.debug('mapDBLabels=====>' + mapDBLabels.get(fldMapings.get(apiName)));
                    if (formatDBFld.contains(dbFld)) {
                        qsValue = checkValue(qsValue, totalAmt);
                    }
                    String isVisible = fldMapingVisibility.get(dbFld);
                   // system.debug('isVisible=====>' + isVisible);
                    if (isVisible == 'Yes') {
                        if (mapDBLabels.size() > 0 && mapDBLabels.get(qsValue) != null) {
                            value = mapDBLabels.get(qsValue); //??? need testing
                        } else {
                            value = qsValue;
                        }
                    } else if (isVisible == 'No') {
                        value = '';
                    }
                } else if (apiName != null && !fldMapings.containskey(apiName)) {
                    value = qsValue;
                }
            }
            //system.debug('final value=====>' + value);
            return value;
        }
        public static Integer calcPayment(String downPayment, Decimal astCst) {
            Decimal prcnt = 1; //(astCst/totalPrice);
            Decimal baseDownPymnt = 0;
            if (String.isBlank(downPayment)) {
                baseDownPymnt = 0;
            } else if (String.valueof(downPayment).contains('%')) {
                baseDownPymnt = Decimal.valueof(downPayment.remove('%')) / 100 * astCst;
            } else {
                baseDownPymnt = Decimal.valueof(downPayment) * prcnt;
            }
            return Integer.valueof(baseDownPymnt);
        }
        public static String calcDownPaymentinPerc(String downPayment) {
            String baseDownPymnt = '';
            if (downPayment == null || String.isBlank(downPayment)) {
                baseDownPymnt = '';
            } else if (String.valueof(downPayment).contains('%')) {
                baseDownPymnt = '(' + String.valueof(downPayment) + ')';
            } else {
                baseDownPymnt = '';
            }
            return baseDownPymnt;
        }

        public QuoteLetterCode__mdt getLetterSetting(String country,String  lang) {
            //system.debug('country code---->' + country);
            if(Test.isRunningTest()) //to fix test class
            {
              List<QuoteLetterCode__mdt > ql= (List<QuoteLetterCode__mdt >)Json.deserialize('[{"CompanyCode__c ": "US","countrycode__c": "US","DocumentName__c" : "TEST","SF_CountryCode__c": "US"}]', List<QuoteLetterCode__mdt>.class); 
              return ql.get(0);
                
            }
            else
            {
                return [Select id, SF_CountryCode__c,CompanyCode__c, DocumentName__c from QuoteLetterCode__mdt where countrycode__c =: country and Quote_Language__c =:lang WITH USER_MODE limit 1]; //US_71339 Added User Mode 
            }
        }
        public static string checkValue(String val, Decimal TotalAmount) {
            if (null == val) {
                return '0';
            } else if (val.contains('%')) {
                Decimal prcnt = 1; //(astCst/totalPrice);
                Decimal amount = 0;
                amount = Decimal.valueof(val.remove('%')) / 100 * TotalAmount;
                return amount + '';
            } else {
                return val;
            }
        }
    
      public static String formatMultipleString(String ast)
      {
                String outputAstTool = '';
                if (ast != null && ast!= '') {
                    String[] assetTool =ast.split(';');
                    Boolean firstTime = true;
                    for (String a: assetTool) {
                        if (firstTime) {
                            outputAstTool = outputAstTool + '' + a;
                            firstTime = false;
                        } else if (!firstTime) {
                            outputAstTool = outputAstTool + ', ' + a;
                        }
                    }
                }
             return outputAstTool;
       
      }
    
    

      //For security user story 
    private without sharing class QLClassRecord
    {
        private QLClassRecord(){}
        private  List<TA_QuoteTranslation__c> getQL(Set <id> qtStngsId)
        {
            return  [SELECT id, QuoteSetting__r.Choices__c,EmailTransilation__c,QuoteSetting__r.English_Field_Name__c, QuoteSetting__r.EmailDescription__c, Translated_Value__c, QuoteSetting__c, QuoteSetting__r.Database_Field__c, Language__c,Translated_Choices__c
                    from TA_QuoteTranslation__c WHERE QuoteSetting__c IN: qtStngsId WITH SYSTEM_MODE]; //US_71339 Added System Mode 
            
        }
        
    }
}