public with sharing class TA_Cls_Web_SuperTrumpUtil {
    public static String usrCntry = TA_Cls_GenericUtility.getCountry(GC_Utility.currentUserCountry);
    private static final Map<String, String> residualRespMap = new Map<String, String>();
    private static final Set<String> productMap = new Set<String>();
    private static final List<String> errorList = new List<String>();
    private static Decimal totalPrice = 0;
    private static Boolean cstmrRateEdted = false;
    private static Boolean dealerDiscountEdted = false;
    private static Boolean exchngDiscnts = false;
    private static TA_Cls_Web_calculateQuote.Request reqInternal;
    private static List<String> termsInMnths;
    private static Map<String, String> termRates = new Map<String, String>();
    public static Map<Id, TA_QuoteSetting__c> nonFinanceFeeMap;
    private static Map<String, String> trnsctStateMap = new Map<String, String>();
    private static final Map<String, String> financialProdTmp = new Map<String, String>();
    private static final Boolean intrnlUser = TA_Cls_GenericUtility.isCATInternalUser();
    private static final Map<String, TA_QuoteSetting__c> nonFinanceValueMap = new Map<String, TA_QuoteSetting__c>();
    private static Map<String, TA_MerchandiseProgram__c> merchPrgrmsMap = new Map<String, TA_MerchandiseProgram__c>();
    private static Map<Id, TA_QuoteSetting__c> countrySettingsMap;

    /************************************************************
    * Name             : getxmlRes
    * Description      : static utility method.
    *                    Creates an XML String based on the inputs.
    * Input Parameters : TA_ctrlSuperTrumpHandler.RequestDetails
    * Return           : String
    ************************************************************/
    public static Map<String,String> getxmlRes(TA_Cls_Web_calculateQuote.Request rqDtls) {
        String residualModifier = '100', optionModifier = '100';
        system.debug('rqDtls=>'+rqDtls);
        Map<String,String> returnString = new Map<String,String>();
        Integer i = 0;
        List<String> paymentTimingLst = new List<String> {'Advance', 'Arrears' };
        Set<String> termsSet = new Set<String>();
        List<TA_Country__c> Countrysettings = new List<TA_Country__c>();
        XmlStreamWriter xmlW = new XmlStreamWriter();

        Countrysettings = [SELECT MQA_Accelerated_Down_Payment_Products__c FROM TA_Country__c WHERE Name=:usrCntry with user_mode Limit 1];
        countrySettingsMap= getQuoteSetting(usrCntry);//>>>>
        nonFinanceFeeMap = nonFinanceFeeMap(usrCntry); //>>>>
        for (TA_QuoteSetting__c qt : nonFinanceFeeMap.values()) {
            TA_QuoteSetting__c qsobj = new TA_QuoteSetting__c();
            if (qt.Database_Field__c == 'NonFinanceableFees' || qt.Database_Field__c == 'NonFinanceableCosts' || qt.Database_Field__c == 'NonFinancedTax1' ||qt.Database_Field__c == 'NonFinancedTax2' ||
                qt.Database_Field__c == 'NonFinancedFee2' || qt.Database_Field__c == 'TermSpecificCharges' ||qt.Database_Field__c == 'JPCTaxAmount') {
                    qsobj.id = qt.id;
                    qsobj.Default_Value__c = qt.Default_Value__c;
                    qsobj.IncludeinAPRcalculation__c = qt.IncludeinAPRcalculation__c;
                    qsobj.Include_in_Payment__c = qt.Include_in_Payment__c;
                    nonFinanceValueMap.put(qt.Database_Field__c, qsobj);
                }
            if (qt.Database_Field__c == 'QuoteResidualValue' && qt.modifier__c != null && qt.modifier__c.remove('%') != '0') { //Operating Lease
                    residualModifier = qt.modifier__c.remove('%');
                }
            if (qt.Database_Field__c == 'QuoteOptions' && qt.modifier__c != null && qt.modifier__c.remove('%') != '0') { // Finance Lease
                    optionModifier = qt.modifier__c.remove('%');
                }
        }
        if (rqDtls.TermInMonths != null && rqDtls.TermInMonths != 'DEFAULT') {
            if (rqDtls.TermInMonths.contains(',')) {//MULTIPLE TERMS
                termsSet.addAll(rqDtls.TermInMonths.split(','));
            } else {//SINGLE TERM
                termsSet.add(rqDtls.TermInMonths);
            }
        }
        if (rqDtls.isEdited == false || rqDtls.isEdited == null) {
            for (TA_QuoteSetting__c qts : countrySettingsMap.values()) {
                if (qts.database_field__c != null && qts.database_field__c == 'Term') {
                    if (qts.default_value__c != null && qts.default_value__c.contains(',')) {
                        termsSet.addAll(qts.default_value__c.split(','));
                        break;
                    } else if (qts.default_value__c != null) {
                        termsSet.add(qts.default_value__c);
                        break;
                    }
                }
            }
        }
        termsInMnths = new List<String> (termsSet);
        TA_Cls_Web_SuperTrumpUtil.UtilClassRecord privateObj = new TA_Cls_Web_SuperTrumpUtil.UtilClassRecord();
        if (trnsctStateMap.size() == 0) {
            if (rqDtls.isEdited == true) {
                trnsctStateMap = privateObj.getTransactionStateMap(rqDtls.quoteType);
            } else {
                trnsctStateMap = privateObj.getTransactionStateMap('All');
            }
            getMerchProgramsDetails(rqDtls);
            getTermStdRates(rqDtls);
            if(termRates.size() == 0)
            {
                returnString.put('Error',System.Label.MQA_Error_TermRate);
                return returnString; 
            }
        }
        Set<String> merchPrgrmsId1 = new Set<String>();
        if (reqInternal != null && reqInternal.merchandisePrograms != null) {
            for (TA_MerchandisePrograms__c m : reqInternal.merchandisePrograms) {
                merchPrgrmsId1.add(m.gcssProgramCode__c);
            }
        }
        TA_MerchandiseProgram__c fmp = new TA_MerchandiseProgram__c();
        if (merchPrgrmsId1 != null && merchPrgrmsId1.size() != 0) {
            fmp= MerchandisePrgRec(merchPrgrmsId1);
        }
        if (rqDtls.iseditedBalloonPayment == null) 
            rqDtls.iseditedBalloonPayment = false;
        if (rqDtls.iseditedOption == null ) 
            rqDtls.iseditedOption = false;
        
        if (rqDtls.isedited == true && rqDtls.iseditedDiscount) {
            dealerDiscountEdted = true;
            returnString.put('Success',getxmlResOnEditDiscount(rqDtls, fmp));
            return returnString;
        } else if (rqDtls.isedited == true && rqDtls.iseditedCustomerRate) {
            cstmrRateEdted = true;
            returnString.put('Success',getxmlResOnEditCustomerRate(rqDtls, fmp));
            return returnString;
        } else if (rqDtls.isedited == true && rqDtls.iseditedstandardRate) {
            returnString.put('Success',getxmlResOnEditStdRate(rqDtls, fmp));
            return returnString;
        } 
        String paymentFreq = PaymentFreqCalculation(rqDtls.paymentFrequency);//>>>
        Map<String,String> skipPaymentTranslateMap  = skipPayment();//>>>
        xmlW = TA_Cls_GenericUtility.startTag(xmlW);
        for (String tmp : trnsctStateMap.keyset()) {
            for (String term : termsInMnths) {
                for (String pymntTmng : paymentTimingLst) {
                    Boolean feesinXML = true;
                    xmlW.writeStartElement(null, 'TRANSACTIONSTATE', null); //START A TRANSACTIONSTATE OR A QUOTE
                    i = 0;
                    xmlW.writeCharacters(trnsctStateMap.get(tmp));
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'PassThruData', null);
                    xmlW.writeStartElement(null, 'QuoteTypes', null);
                    xmlW.writeCharacters(tmp);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'PaymentTimings', null);
                    xmlW.writeCharacters(pymntTmng);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'StandardRate', null);
                    if (rqDtls.QuoteStandardRate != null && !rqDtls.QuoteStandardRate.contains('%')) {
                        xmlW.writeCharacters(rqDtls.QuoteStandardRate + '%');
                    } else if (rqDtls.QuoteStandardRate != null && rqDtls.QuoteStandardRate.contains('%')) {
                        xmlW.writeCharacters(rqDtls.QuoteStandardRate);
                    } else if (rqDtls.QuoteStandardRate == null) {
                        xmlW.writeCharacters(getTermRate(term, tmp) + '%');
                    }
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'TRANSACTIONSTARTDATE', null);
                    xmlW.writeCharacters(rqDtls.startDate);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'TermInMonths', null);
                    xmlW.writeCharacters(term);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Periodicity', null);
                    xmlW.writeCharacters(paymentFreq);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'PaymentTiming', null);
                    xmlW.writeCharacters(pymntTmng);  
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'CommencementDate', null);
                    xmlW.writeCharacters(rqDtls.startDate);
                    xmlW.writeEndElement();	
                    xmlW.writeStartElement(null, 'QuoteDate', null);
                    xmlW.writeCharacters(rqDtls.startDate);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'TransactionAmount', null);
                    xmlW.writeCharacters(String.valueOf(totalPrice));
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'CqsData', null); 
                    xmlW.writeStartElement(null, 'CountryKey', null);
                    xmlW.writeCharacters('US');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'DaysToDelayBasePeriod', null);
                    if (String.isBlank(rqDtls.gracePeriod)) {
                        xmlW.writeCharacters('0');
                    } else {
                        xmlW.writeCharacters(rqDtls.gracePeriod);
                    }
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'FinanceType', null);
                    xmlW.writeCharacters('none');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END CqsData
                    xmlW.writeStartElement(null, 'PeriodicIncomes', null);
                    xmlW.writeStartElement(null, 'Delete', null);
                    xmlW.writeAttribute(null, null, 'index', '*');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'PeriodicExpenses', null);
                    xmlW.writeStartElement(null, 'Delete', null);
                    xmlW.writeAttribute(null, null, 'index', '*');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Fees', null);
                    xmlW.writeStartElement(null, 'Delete', null);
                    xmlW.writeAttribute(null, null, 'index', '*');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();                    
                    Boolean isMultiAsset = rqDtls.products.size()>1 ? true: false;
                    for (TA_Products__c eq : rqDtls.products) {
                        Map<String, String> residualMap = new Map<String, String>();
                        productMap.add(eq.model__c);
                        Decimal residualAmt = 0; 
                        String skipMonths = '0';
                        xmlW.writeStartElement(null, 'Assets', null); //START ASSETS
                        xmlW.writeStartElement(null, 'Asset', null);
                        xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                        xmlW.writeStartElement(null, 'Model', null);
                        xmlW.writeCharacters(eq.model__c);
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Description', null);
                        if (!String.isBlank(eq.family__c)) {
                            xmlW.writeCharacters(eq.family__c);
                        } else {
                            xmlW.writeCharacters('NCE');
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'AdjustOnTarget', null);
                        xmlW.writeCharacters('true');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'ResidualKeptAsAPercent', null);
                        xmlW.writeCharacters('false');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Residual', null);
                        Decimal optionDefaultValue = 0;
                        for (TA_QuoteSetting__c qtOption : countrySettingsMap.values()) {
                            if (qtOption.database_field__c != null && qtOption.database_field__c == 'QuoteOptions' && qtOption.default_value__c != null) {
                                    optionDefaultValue = Decimal.valueOf(qtOption.default_value__c.split('%')[0]);
                                } 
                        }
                        if (rqDtls.isEdited == true) {
                            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                            Decimal prcnt = (assetPrice / totalPrice);
                            if (!String.isBlank(rqDtls.BalloonPayment)) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.BalloonPayment) * prcnt));
                            } else  if (!String.isBlank(rqDtls.Option)) {
                                if (usrCntry == 'FRANCE') {
                                    prcnt = (optionDefaultValue / 100);
                                    xmlW.writeCharacters(String.valueOf(assetPrice * prcnt));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.Option) * prcnt)); //Userstory13730
                                }
                            } else if (!String.isBlank(rqDtls.ResidualValue)) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.ResidualValue) * prcnt));
                            } else {
                                xmlW.writeCharacters('0');
                            }
                        } else {
                            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                            String residual = eq.ResidualAmount__c;
                            residualAmt = 0;  
                            if((residual == '' || residual == null) && tmp == 'FinanceLease' && usrCntry == 'FRANCE' ){
                                residualAmt = assetPrice * optionDefaultValue / 100;
                                xmlW.writeCharacters(residualAmt + '');
                            } else if (residual != null && residual != '') {
                                List<String> lstResidual = residual.split(',');
                                for (String s : lstResidual) {
                                    List<String> residualArr = s.split('-');
                                    if (residualArr.size() > 0) {
                                        residualMap.put(residualArr.get(0), residualArr.get(1));
                                    }
                                }
                                if (tmp == 'OperatingLease') {
                                    if(residualMap.get(term) != null)
                                        residualAmt = (Decimal.valueOf(residualMap.get(term)) * Decimal.valueOf(residualModifier)) / 100;
                                } else if (tmp == 'FinanceLease') {
                                    if (usrCntry == 'FRANCE') {
                                        residualAmt = assetPrice * optionDefaultValue / 100; //Userstory13730
                                    } else {
                                        if(residualMap.get(term) != null)
                                            residualAmt = (Decimal.valueOf(residualMap.get(term)) * Decimal.valueOf(optionModifier)) / 100;
                                    }
                                }
                                residualRespMap.put(eq.model__c + '#' + tmp + '#' + term, residualAmt + '');
                                xmlW.writeCharacters(residualAmt + '');
                            } else {
                                xmlW.writeCharacters('0');
                            }
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LesseePurchaseOptionMethod', null);
                        xmlW.writeCharacters('Fixed');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LesseePurchaseOptionAmount', null);
                        xmlW.writeCharacters(residualAmt.toPlainString()); 
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'CQSAssetData', null); //START CQS ASSET DATA
                        xmlW.writeStartElement(null, 'PricePerUnit', null);
                        xmlW.writeCharacters(String.valueOf(eq.salePrice__c));
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Quantity', null);
                        xmlW.writeCharacters(String.valueOf(Integer.valueOf(eq.quantity__c))); //Lightning Migration Fix
                        xmlW.writeEndElement();
                        if (usrCntry.equalsIgnoreCase('JAPAN') && tmp != 'Loan') { //JAPAN PROPERTY TAX CALCULATION
                            xmlW.writeStartElement(null, 'PropertyTaxAmount', null);
                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(TA_Cls_calc_SuperTrump.calcPropertyTax(totalPrice, String.valueOf(term)))));
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'PropertyTaxIsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                        }
                        xmlW.writeStartElement(null, 'StandardRate', null);
                        if (rqDtls.isEdited == true) {
                            if (rqDtls.iseditedstandardRate) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.QuoteStandardRate) / 100));
                            } else if (rqDtls.iseditedCustomerRate) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.CustomerRate) / 100));
                            } else if (!String.isBlank(rqDtls.QuoteStandardRate)) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.QuoteStandardRate) / 100));
                            } else {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(getTermRate(term, tmp)) / 100));
                            }
                        } else {
                            if (getTermRate(term, tmp) != null) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(getTermRate(term, tmp)) / 100));
                            }
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'TradeInInfoList', null); //START TRADE INFOLIST
                        xmlW.writeStartElement(null, 'TradeInInfo', null); //START TRADE INFO
                        xmlW.writeStartElement(null, 'TradeIn', null);
                        if (rqDtls.tradeIn != null) {
                            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                            if (rqDtls.tradeIn.contains('%')) {
                                xmlW.writeCharacters(String.valueOf(Integer.valueOf((Decimal.valueOf(rqDtls.tradeIn.remove('%')) / 100) * assetPrice)));
                            } else if (!rqDtls.tradeIn.contains('%') && Decimal.valueOf(rqDtls.tradeIn) > assetPrice) {
                                xmlW.writeCharacters(String.valueOf(Integer.valueOf(assetPrice)));
                            } else if (!rqDtls.tradeIn.contains('%') && Decimal.valueOf(rqDtls.tradeIn) <= assetPrice) {
                                Decimal prcnt = (assetPrice / totalPrice);
                                Decimal tradeIn = Decimal.valueOf(rqDtls.tradeIn) * prcnt;
                                xmlW.writeCharacters(String.valueOf(tradeIn));
                            }
                        } else {
                            xmlW.writeCharacters('0');
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LienOnTradeIn', null);
                        if (rqDtls.tradeInPayoff != '' && rqDtls.tradeInPayoff != null) {
                            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                            Decimal prcnt = (assetPrice / totalPrice);
                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tradeInPayoff) * prcnt));
                        } else
                            xmlW.writeCharacters('0');
                        xmlW.writeEndElement();
                        xmlW.writeEndElement(); //END TRADE INFO
                        xmlW.writeEndElement(); //END TRADE INFOLIST
                        xmlW.writeStartElement(null, 'Downpayment', null);
                        String dwnPymnt = null;
                        Decimal assetCost = eq.salePrice__c * eq.quantity__c;
                        Set<String> acceleratedDownpaymentAllowedProducts = new Set<String>();
                        if(Countrysettings.size() > 0 && Countrysettings[0].MQA_Accelerated_Down_Payment_Products__c != null){
                            acceleratedDownpaymentAllowedProducts.addAll(Countrysettings[0].MQA_Accelerated_Down_Payment_Products__c.split(';'));
                        }
                        if(acceleratedDownpaymentAllowedProducts.contains(tmp) ){ 
                            xmlW.writeCharacters('0');
                        } else { //OTHER COUNTRIES
                            if (String.isBlank(rqDtls.downPayment)) {
                                xmlW.writeCharacters('0');
                            } else if (nonFinanceValueMap.get('JPCtaxAmount') != null && tmp == 'FinanceLease') {
                                String cTaxperc = nonFinanceValueMap.get('JPCtaxAmount').Default_Value__c;
                                if (cTaxperc.contains('%')) {
                                    cTaxperc = cTaxperc.remove('%');
                                }
                                Decimal cTaxDownPay;
                                if (String.valueOf(rqDtls.downPayment).contains('%')) {
                                    cTaxDownPay = (Decimal.valueOf(rqDtls.downPayment.remove('%')) / 100 * assetCost) / ((100 + Decimal.valueOf(cTaxperc)) / 100);
                                    xmlW.writeCharacters(TA_Cls_GenericUtility.convertTwoDecimalPt(cTaxDownPay + ''));
                                } else {
                                    Decimal prcnt = (assetCost / totalPrice);
                                    cTaxDownPay = (Decimal.valueOf(rqDtls.downPayment)) / ((100 + Decimal.valueOf(cTaxperc)) / 100) * prcnt;
                                    xmlW.writeCharacters(TA_Cls_GenericUtility.convertTwoDecimalPt(cTaxDownPay + ''));
                                }
                            } else { //NON ZERO DOWNPAYMENT
                                if (String.valueOf(rqDtls.downPayment).contains('%')) {
                                    decimal assetCostwithoutTax = assetCost;
                                    if(String.isNotBlank(rqDtls.quoteCurrency) && rqDtls.quoteCurrency == 'AUD'){
                                        if(String.isNotBlank(rqDtls.tax1)){
                                            decimal assetTaxAmount = convertPercTOAmt(rqDtls.tax1, String.valueOf((assetCost/(100+decimal.valueOf(rqDtls.tax1.remove('%'))))*100),'1');
                                            assetCostwithoutTax = assetCost - assetTaxAmount;
                                        }
                                    }
                                    xmlW.writeCharacters(String.valueOf((Decimal.valueOf(rqDtls.downPayment.remove('%')) / 100 * assetCostwithoutTax)));
                                } else {
                                    Decimal prcnt = (assetCost / totalPrice);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.downPayment) * prcnt));
                                }
                            }
                        } 
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'CqsResidual', null); //START CQS RESIDUAL
                        xmlW.writeStartElement(null, 'BalloonAmt', null);
                        if (!String.isBlank(rqDtls.BalloonPayment)) {
                            xmlW.writeCharacters(rqDtls.BalloonPayment);
                        }else{
                            xmlW.writeCharacters('0');
                        }
                        xmlW.writeEndElement(); 
                        xmlW.writeStartElement(null, 'FEResidualType', null);
                        if (rqDtls.isEdited == true) {
                            if (!String.isBlank(rqDtls.BalloonPayment)) {
                                xmlW.writeCharacters('Balloon');
                            } 
                            else if (!String.isBlank(rqDtls.Option)) {
                                xmlW.writeCharacters('Option');
                            } else if (!String.isBlank(rqDtls.ResidualValue)) {
                                xmlW.writeCharacters('Residual');
                                
                            }  else {
                                xmlW.writeCharacters('Residual');
                            }
                        } else {
                            xmlW.writeCharacters('Residual');
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LookUpResidual', null);
                        xmlW.writeCharacters('0');
                        xmlW.writeEndElement();
                        xmlW.writeEndElement(); //END CQS RESIDUAL
                        xmlW.writeEndElement(); //END CQS ASSET DATA
                        xmlW.writeEndElement(); //END ASSET INDEX
                        xmlW.writeEndElement(); //END ASSETS
                        if (!String.isBlank(rqDtls.SkipMonthsPayment)) {
                            xmlW.writeStartElement(null, 'SkipMonths', null); //START SKIP IN MONTHS
                            if (rqDtls.SkipMonthsPayment.contains(',')) { //MULTIPLE MONTHS SELECTED
                                skipmonths = String.valueOf(rqDtls.SkipMonthsPayment.split(',').size());
                                for (String mnth : rqDtls.SkipMonthsPayment.split(',')) {
                                    if(skipPaymentTranslateMap.containsKey(mnth) ){
                                        mnth = skipPaymentTranslateMap.get(mnth);
                                    }
                                    xmlW.writeStartElement(null, mnth, null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                            } else { 
                                skipmonths = '1';
                                xmlW.writeStartElement(null, rqDtls.SkipMonthsPayment, null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeEndElement(); //END SKIP IN MONTHS
                        }
                        if (!String.isBlank(rqDtls.SkipMonthsInterest)) {
                            xmlW.writeStartElement(null, 'SkipMonths', null); //START SKIP IN MONTHS PAYMENT INTEREST ONLY
                            if (rqDtls.SkipMonthsInterest.contains(',')) { //MULTIPLE MONTHS SELECTED
                                for (String mnth : rqDtls.SkipMonthsInterest.split(',')) {
                                    xmlW.writeStartElement(null, mnth, null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                            } else { //JUST ONE MONTH SELECTED
                                xmlW.writeStartElement(null, rqDtls.SkipMonthsInterest, null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeEndElement(); //END SKIP IN MONTHS PAYMENT INTEREST ONLY
                        }
                        xmlW.writeStartElement(null, 'EnableAsset', null);
                        xmlW.writeAttribute(null, null, 'asset', String.valueOf(i));
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Calculate', null);
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Fees', null); //START FEES
                        if(feesinXML){
                            feesinXML= false;
                        TA_QuoteSetting__c qs1 = nonFinanceValueMap.get('TermSpecificCharges');
                        if (qs1 != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('TermSpecificCharges');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Amount', null);
                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(TA_Cls_calc_SuperTrump.calcFinanceConfig(totalPrice, String.valueOf(term), qs1.id))));
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsAnExpense', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.startDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement();
                        }
                        TA_QuoteSetting__c ctaxInput = nonFinanceValueMap.get('JPCtaxAmount');
                        if (ctaxInput != null && tmp == 'Loan') {
                            String cTaxperc = ctaxInput.Default_Value__c;
                            if (cTaxperc.contains('%')) {
                                cTaxperc = cTaxperc.remove('%');
                            }
                            xmlW.writeStartElement(null, 'Fee', null);
                            xmlW.writeAttribute(null, null, 'AssociationIndex', String.valueOf(i)); //ALM 3072
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('Asset'); //ALM 3072
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('CTAX');
                            xmlW.writeEndElement();
                            Decimal CTaxActual = ((eq.salePrice__c * eq.quantity__c) - convertPercTOAmt(rqDtls.tradeIn, eq.salePrice__c + '', eq.quantity__c + '') +
                                                  convertPercTOAmt(rqDtls.EPP_ESC, eq.salePrice__c + '', eq.quantity__c + '') +
                                                  convertPercTOAmt(rqDtls.additionalFees, eq.salePrice__c + '', eq.quantity__c + '') +
                                                  convertPercTOAmt(rqDtls.additionalCosts, eq.salePrice__c + '', eq.quantity__c + '')) * (Decimal.valueOf(cTaxperc) / 100);
                            
                            xmlW.writeStartElement(null, 'Amount', null);
                            xmlW.writeCharacters(String.valueOf(CTaxActual));
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsAnExpense', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.startDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement();
                        }
                        if (!String.isBlank(rqDtls.EPP_ESC)) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'EPP-ESC');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('EPP/ESC');
                            xmlW.writeEndElement();
                            if (rqDtls.EPP_ESC.contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.EPP_ESC.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.EPP_ESC) / rqDtls.products.size()));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.startDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (usrCntry.equalsIgnoreCase('JAPAN') || usrCntry.equalsIgnoreCase('JP')) { //JAPAN PHYSICAL DAMAGE INSURANCE CALCULATION
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'INSURANCE');
                            xmlW.writeAttribute(null, null, 'AssociationIndex', String.valueOf(i)); //ALM 3072
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('Asset'); //ALM 3072
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                            xmlW.writeCharacters('false');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Physical Damage Insurance');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Amount', null);
                            Integer gracePeriod = Integer.valueOf(rqDtls.gracePeriod) / 30;
                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(TA_Cls_calc_SuperTrump.calcInsuranceCost(totalPrice, String.valueOf(term), rqDtls.Option, gracePeriod + ''))));
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.startDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement();
                        } else {
                            if (!String.isBlank(rqDtls.physicalDamageInsurance)) {
                                xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                                xmlW.writeAttribute(null, null, 'FeeCode', 'INSURANCE');
                                xmlW.writeStartElement(null, 'AssociationMethod', null);
                                xmlW.writeCharacters('All');
                                xmlW.writeEndElement();
                                if (!String.valueOf(rqDtls.physicalDamageInsurance).contains('%')) {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('false');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeStartElement(null, 'Description', null);
                                xmlW.writeCharacters('Physical Damage Insurance');
                                xmlW.writeEndElement();
                                if (String.valueOf(rqDtls.physicalDamageInsurance).contains('%')) {
                                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.physicalDamageInsurance.remove('%')) / 100));
                                } else {
                                    xmlW.writeStartElement(null, 'Amount', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.physicalDamageInsurance) / rqDtls.products.size()));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsFinanced', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'FeeDate', null);
                                xmlW.writeCharacters(rqDtls.startDate);
                                xmlW.writeEndElement();
                                xmlW.writeEndElement(); //END A SINGLE FEE
                            }
                        }
                        if (!String.isBlank(rqDtls.tax1)) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'TAX1');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.tax1).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Tax 1');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.tax1).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tax1.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tax1) / rqDtls.products.size()));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (!String.isBlank(rqDtls.tax2)) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'TAX2');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.tax2).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Tax 2');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.tax2).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tax2.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tax2) / rqDtls.products.size()));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.startDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (!String.isBlank(rqDtls.tax3)) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'TAX3');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.tax3).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('TAX 3');
                            xmlW.writeEndElement();
                            
                            if (String.valueOf(rqDtls.tax3).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tax3.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.tax3) / rqDtls.products.size()));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (!String.isBlank(rqDtls.additionalFees)) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'ADDITIONALFEES');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.additionalFees).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Additional Fees');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.additionalFees).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.additionalFees.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.additionalFees) / rqDtls.products.size()));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.additionalCosts != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'ADDITIONALCOSTS');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.additionalCosts).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Additional Costs');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.additionalCosts).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.additionalCosts.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.additionalCosts));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.nonFinanceableFees != null) {
                            TA_QuoteSetting__c qs = nonFinanceValueMap.get('NonFinanceableFees');
                            if (qs != null && qs.IncludeinAPRcalculation__c == true) {
                                xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                                xmlW.writeAttribute(null, null, 'FeeCode', 'NONFINANCEDFEES');
                                xmlW.writeStartElement(null, 'AssociationMethod', null);
                                xmlW.writeCharacters('Asset');//Replaced All with Asset
                                xmlW.writeEndElement();
                                if (!String.valueOf(rqDtls.nonFinanceableFees).contains('%')) {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('false');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeStartElement(null, 'Description', null);
                                xmlW.writeCharacters('Non-Financed Fees');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsIDC', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsAnExpense', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoCashEffect', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoTaxEffect', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'AdjustOnTarget', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'UserOverride', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                if (String.valueOf(rqDtls.nonFinanceableFees).contains('%')) {
                                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.nonFinanceableFees.remove('%')) / 100));
                                } else {
                                    xmlW.writeStartElement(null, 'Amount', null);
                                    xmlW.writeCharacters(String.valueOf(rqDtls.nonFinanceableFees));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsFinanced', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'CQSFeeData', null);
                                xmlW.writeStartElement(null, 'TotalFeeAmtWithGST', null);
                                if (String.valueOf(rqDtls.nonFinanceableFees).contains('%')) {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.nonFinanceableFees.remove('%')) / 100));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(rqDtls.nonFinanceableFees));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'PaidToDealerAmt', null);
                                xmlW.writeEndElement();
                                xmlW.writeEndElement();
                                if (qs.Include_in_Payment__c == 'Last') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat(term,rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                } 
                                else if (qs.Include_in_Payment__c == 'First') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat('1',rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    xmlW.writeCharacters(rqDtls.StartDate);
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeEndElement();
                            }
                        } //END A SINGLE FEE
                        if (rqDtls.nonFinanceableCosts != null) {
                            TA_QuoteSetting__c qs = nonFinanceValueMap.get('NonFinanceableCosts');
                            if (qs != null && qs.IncludeinAPRcalculation__c == true) {
                                xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                                xmlW.writeAttribute(null, null, 'FeeCode', 'NONFINANCEDCOSTS');
                                xmlW.writeStartElement(null, 'AssociationMethod', null);
                                xmlW.writeCharacters('All');
                                xmlW.writeEndElement();
                                if (!String.valueOf(rqDtls.nonFinanceableCosts).contains('%')) {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('false');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeStartElement(null, 'Description', null);
                                xmlW.writeCharacters('Non-Financed Costs');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsIDC', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsAnExpense', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoCashEffect', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoTaxEffect', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'AdjustOnTarget', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'UserOverride', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                if (String.valueOf(rqDtls.nonFinanceableCosts).contains('%')) {
                                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.nonFinanceableCosts.remove('%')) / 100));
                                } else {
                                    xmlW.writeStartElement(null, 'Amount', null);
                                    xmlW.writeCharacters(String.valueOf(rqDtls.nonFinanceableCosts));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsFinanced', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'CQSFeeData', null);
                                xmlW.writeStartElement(null, 'TotalFeeAmtWithGST', null);
                                if (String.valueOf(rqDtls.nonFinanceableCosts).contains('%')) {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.nonFinanceableCosts.remove('%')) / 100));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(rqDtls.nonFinanceableCosts));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'PaidToDealerAmt', null);
                                xmlW.writeEndElement();
                                xmlW.writeEndElement();
                                if (qs.Include_in_Payment__c == 'Last') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat(term,rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                } else if (qs.Include_in_Payment__c == 'First') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat('1',rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                }else {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    xmlW.writeCharacters(rqDtls.StartDate);
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeEndElement(); //END A SINGLE FEE
                            }
                        }
                        if (rqDtls.dealerSpecificTax1 != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERTAX1');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificTax1).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Dealer Specific Tax 1');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificTax1).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificTax1.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificTax1));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.NonFinancedTax1 != null) {
                            TA_QuoteSetting__c qs = nonFinanceValueMap.get('NonFinancedTax1');
                            if (qs != null && qs.IncludeinAPRcalculation__c == true) {
                                xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                                xmlW.writeAttribute(null, null, 'FeeCode', 'NONFINANCEDTAX1');
                                xmlW.writeStartElement(null, 'AssociationMethod', null);
                                xmlW.writeCharacters('All');
                                xmlW.writeEndElement();
                                if (!String.valueOf(rqDtls.NonFinancedTax1).contains('%')) {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('false');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeStartElement(null, 'Description', null);
                                xmlW.writeCharacters('Non-Financed Fees');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsIDC', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsAnExpense', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoCashEffect', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoTaxEffect', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'AdjustOnTarget', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'UserOverride', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                if (String.valueOf(rqDtls.NonFinancedTax1).contains('%')) {
                                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.NonFinancedTax1.remove('%')) / 100));
                                } else {
                                    xmlW.writeStartElement(null, 'Amount', null);
                                    xmlW.writeCharacters(String.valueOf(rqDtls.NonFinancedTax1));
                                }
                                xmlW.writeEndElement();
								xmlW.writeStartElement(null, 'IsFinanced', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'CQSFeeData', null);
                                xmlW.writeStartElement(null, 'TotalFeeAmtWithGST', null);
                                if (String.valueOf(rqDtls.NonFinancedTax1).contains('%')) {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.NonFinancedTax1.remove('%')) / 100));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(rqDtls.NonFinancedTax1));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'PaidToDealerAmt', null);
                                xmlW.writeEndElement();
                                xmlW.writeEndElement();
                                if (qs.Include_in_Payment__c == 'Last') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat(term,rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                } else if (qs.Include_in_Payment__c == 'First') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat('1',rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                }else {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    xmlW.writeCharacters(rqDtls.StartDate);
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeEndElement();
                            }
                        }
                        if (rqDtls.NonFinancedTax2 != null) {
                            TA_QuoteSetting__c qs = nonFinanceValueMap.get('NonFinancedTax2');
                            if (qs != null && qs.IncludeinAPRcalculation__c == true) {
                                xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                                xmlW.writeAttribute(null, null, 'FeeCode', 'NonFinancedTax2');
                                xmlW.writeStartElement(null, 'AssociationMethod', null);
                                xmlW.writeCharacters('All');
                                xmlW.writeEndElement();
                                if (!String.valueOf(rqDtls.NonFinancedTax2).contains('%')) {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('false');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeStartElement(null, 'Description', null);
                                xmlW.writeCharacters('Non-Financed Fees');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsIDC', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsAnExpense', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoCashEffect', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoTaxEffect', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'AdjustOnTarget', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'UserOverride', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                if (String.valueOf(rqDtls.NonFinancedTax2).contains('%')) {
                                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.NonFinancedTax2.remove('%')) / 100));
                                } else {
                                    xmlW.writeStartElement(null, 'Amount', null);
                                    xmlW.writeCharacters(String.valueOf(rqDtls.NonFinancedTax2));
                                }
                                xmlW.writeEndElement();
                                
                                xmlW.writeStartElement(null, 'IsFinanced', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'CQSFeeData', null);
                                xmlW.writeStartElement(null, 'TotalFeeAmtWithGST', null);
                                if (String.valueOf(rqDtls.NonFinancedTax2).contains('%')) {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.NonFinancedTax2.remove('%')) / 100));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(rqDtls.NonFinancedTax2));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'PaidToDealerAmt', null);
                                xmlW.writeEndElement();
                                xmlW.writeEndElement();
                                if (qs.Include_in_Payment__c == 'Last') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat(term,rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                }else if (qs.Include_in_Payment__c == 'First') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat('1',rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    xmlW.writeCharacters(rqDtls.StartDate);
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeEndElement();
                            }
                        }
                        if (rqDtls.NonFinancedFee2 != null) {
                            TA_QuoteSetting__c qs = nonFinanceValueMap.get('NonFinancedFee2');
                            if (qs != null && qs.IncludeinAPRcalculation__c == true) {
                                xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                                xmlW.writeAttribute(null, null, 'FeeCode', 'NonFinancedFee2');
                                xmlW.writeStartElement(null, 'AssociationMethod', null);
                                xmlW.writeCharacters('Asset');
                                xmlW.writeEndElement();
                                if (!String.valueOf(rqDtls.NonFinancedFee2).contains('%')) {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('false');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                    xmlW.writeCharacters('true');
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeStartElement(null, 'Description', null);
                                xmlW.writeCharacters('Non-Financed Fees');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsIDC', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsAnExpense', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoCashEffect', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'NoTaxEffect', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'AdjustOnTarget', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'UserOverride', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                                if (String.valueOf(rqDtls.NonFinancedFee2).contains('%')) {
                                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.NonFinancedFee2.remove('%')) / 100));
                                } else {
                                    xmlW.writeStartElement(null, 'Amount', null);
                                    xmlW.writeCharacters(String.valueOf(rqDtls.NonFinancedFee2));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'IsFinanced', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'CQSFeeData', null);
                                xmlW.writeStartElement(null, 'TotalFeeAmtWithGST', null);
                                if (String.valueOf(rqDtls.NonFinancedFee2).contains('%')) {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.NonFinancedFee2.remove('%')) / 100));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(rqDtls.NonFinancedFee2));
                                }
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'PaidToDealerAmt', null);
                                xmlW.writeEndElement();
                                xmlW.writeEndElement();
                                if (qs.Include_in_Payment__c == 'Last') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat(term,rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                }else if (qs.Include_in_Payment__c == 'First') {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    String s=TA_Cls_GenericUtility.customDateFormat('1',rqDtls.StartDate);
                                    xmlW.writeCharacters(s + '');
                                    xmlW.writeEndElement();
                                } else {
                                    xmlW.writeStartElement(null, 'FeeDate', null);
                                    xmlW.writeCharacters(rqDtls.StartDate);
                                    xmlW.writeEndElement();
                                }
                                xmlW.writeEndElement();
                            }
                        }
                        if (rqDtls.dealerSpecificTax2 != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERTAX2');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificTax2).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Dealer Specific Tax 2');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificTax2).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificTax2.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificTax2));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.dealerSpecificTax3 != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERTAX3');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificTax3).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Dealer Specific Tax 3');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificTax3).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificTax3.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificTax3));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.dealerSpecificAdditionalFees != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERADDFEES');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificAdditionalFees).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Dealer Specific Additional Fees');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificAdditionalFees).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificAdditionalFees.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificAdditionalFees));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.dealerSpecificAdditionalCosts != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERADDCOSTS');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificAdditionalCosts).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Dealer Specific Additional Costs');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificAdditionalCosts).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificAdditionalCosts.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificAdditionalCosts));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('true');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.dealerSpecificNonFinanceableFees != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERNONFINFEES');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificNonFinanceableFees).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Dealer Specific Non-Financed Fees');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificNonFinanceableFees).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificNonFinanceableFees.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificNonFinanceableFees));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('false');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                        if (rqDtls.dealerSpecificNonFinanceableCosts != null) {
                            xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                            xmlW.writeAttribute(null, null, 'FeeCode', 'DEALERNONFINCOSTS');
                            xmlW.writeStartElement(null, 'AssociationMethod', null);
                            xmlW.writeCharacters('All');
                            xmlW.writeEndElement();
                            if (!String.valueOf(rqDtls.dealerSpecificNonFinanceableCosts).contains('%')) {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();
                            } else {
                                xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'Description', null);
                            xmlW.writeCharacters('Non-Financed Costs');
                            xmlW.writeEndElement();
                            if (String.valueOf(rqDtls.dealerSpecificNonFinanceableCosts).contains('%')) {
                                xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerSpecificNonFinanceableCosts.remove('%')) / 100));
                            } else {
                                xmlW.writeStartElement(null, 'Amount', null);
                                xmlW.writeCharacters(String.valueOf(rqDtls.dealerSpecificNonFinanceableCosts));
                            }
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'IsFinanced', null);
                            xmlW.writeCharacters('false');
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'FeeDate', null);
                            xmlW.writeCharacters(rqDtls.StartDate);
                            xmlW.writeEndElement();
                            xmlW.writeEndElement(); //END A SINGLE FEE
                        }
                    }
                        xmlW.writeEndElement(); //END FEES
                        xmlW.writeStartElement(null, 'EnableAsset', null);
                        xmlW.writeAttribute(null, null, 'asset', String.valueOf(i));
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Subsidies', null); //START SUBSIDIES
                        xmlW.writeStartElement(null, 'Subsidy', null); //START A DEALER SUBSIDY FOR EACH ASSET
                        xmlW.writeStartElement(null, 'Method', null);
                        xmlW.writeCharacters('Dollar');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'AssociationMethod', null);
                        xmlW.writeCharacters('Asset');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'AssociationIndex', null);
                        xmlW.writeCharacters(String.valueOf(i));
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'CQSSubsidyData', null); //START CQS SUBSIDY DATA
                        xmlW.writeStartElement(null, 'ProgramName', null);
                        xmlW.writeCharacters('Dealer Subsidy');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'DealerAmt', null);
                        if (rqDtls.dealerDiscount != null) {
                            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                            Decimal prcnt = (assetPrice / totalPrice);
                            if (!rqDtls.dealerDiscount.contains('%')) {
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerDiscount) / rqDtls.products.size()));
                            } else {
                                xmlW.writeCharacters(String.valueOf((Decimal.valueOf(rqDtls.dealerDiscount.remove('%')) / 100) * assetPrice));
                            }
                        } else {
                            xmlW.writeCharacters('0');
                        }
                        xmlW.writeEndElement();
                        xmlW.writeEndElement(); //END CQS SUBSIDY DATA
                        xmlW.writeEndElement(); //END THE DEALER SUBSIDY FOR EACH ASSET
                        TA_Cls_calc_SuperTrump.merchVarianceWrpr variance = new TA_Cls_calc_SuperTrump.merchVarianceWrpr();
                        if (rqDtls.merchandisePrograms != null) {
                            TA_MerchandisePrograms__c merchPrgrm= TA_Cls_GenericUtility.getOptMP(rqDtls.merchandisePrograms,eq.model__c,rqDtls.partnershipLevel);
                            if(merchPrgrm!=null){ //check for no FMP
                                    xmlW.writeStartElement(null, 'Subsidy', null); //START A SUBSIDY FOR A MERCH PRGRM OF AN ASSET
                                    xmlW.writeStartElement(null, 'Method', null);
                                    xmlW.writeCharacters('Dollar');
                                    xmlW.writeEndElement();
                                    xmlW.writeStartElement(null, 'AssociationMethod', null);
                                    xmlW.writeCharacters('Asset');
                                    xmlW.writeEndElement();
                                    xmlW.writeStartElement(null, 'AssociationIndex', null);
                                    xmlW.writeCharacters(String.valueOf(i));
                                    xmlW.writeEndElement();
                                    xmlW.writeStartElement(null, 'CQSSubsidyData', null); //START CQS SUBSIDY DATA
                                    xmlW.writeStartElement(null, 'ProgramName', null);
                                    if (merchPrgrmsMap.get(merchPrgrm.gcssProgramCode__c) != null) {
                                        xmlW.writeCharacters(merchPrgrmsMap.get(merchPrgrm.gcssProgramCode__c).Name);
                                    }
                                    xmlW.writeEndElement();
                                    if (rqDtls.exchngDisc != null && !rqDtls.exchngDisc.isEmpty()) {
                                        xmlW.writeStartElement(null, 'CFSCAmt', null);
                                        xmlW.writeCharacters('');
                                        xmlW.writeEndElement();
                                        break;
                                    } else {
                                        variance = calcMerchVariance(rqDtls, merchPrgrm.gcssProgramCode__c, term, tmp);
                                        if (variance == null || variance.vrnceType == 'Target Rate') {
                                            if (rqDtls.currMerchandisingvalue != null && rqDtls.isEdited == true) { // Added this for ALM 2268
                                                xmlW.writeStartElement(null, 'CFSCAmt', null);
                                                xmlW.writeCharacters(rqDtls.currMerchandisingvalue);
                                                xmlW.writeEndElement();
                                            } else {
                                                xmlW.writeStartElement(null, 'CFSCAmt', null);
                                                xmlW.writeCharacters('0');
                                                xmlW.writeEndElement();
                                            }
                                        } else if (variance != null && !variance.vrncVal.contains('%')) {
                                            xmlW.writeStartElement(null, 'CFSCAmt', null);
                                            xmlW.writeCharacters(variance.vrncVal);
                                            xmlW.writeEndElement();
                                        } else if (variance != null && variance.vrncVal.contains('%')) {
                                            xmlW.writeStartElement(null, 'CFSCPct', null);
                                            
                                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(variance.vrncVal.remove('%')) / 100));
                                            xmlW.writeEndElement();
                                        }
                                    }
                                    xmlW.writeStartElement(null, 'ManufAmt', null);
                                    xmlW.writeCharacters('0');
                                    xmlW.writeEndElement();
                                    xmlW.writeEndElement(); //END CQS SUBSIDY DATA
                                    xmlW.writeEndElement(); //END SUBSIDY
                                }
                        }
                        xmlW.writeEndElement(); //END SUBSIDIES
                        xmlW.writeStartElement(null, 'Rents', null); //START RENTS
                        xmlW.writeStartElement(null, 'Rent', null); //START A RENT INDEX
                        xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                        if (!String.isBlank(rqdtls.SkipMonthsPayment)) {
                            xmlW.writeStartElement(null, 'SkipMethod', null);
                            xmlW.writeCharacters('Zero');
                            xmlW.writeEndElement();
                        } else if (!String.isBlank(rqdtls.SkipMonthsInterest)) {
                            xmlW.writeStartElement(null, 'SkipMethod', null);
                            xmlW.writeCharacters('Interest');
                            xmlW.writeEndElement();
                        }
                        xmlW.writeStartElement(null, 'CashflowSteps', null);//CashflowSteps Start Tag
                        xmlW.writeStartElement(null, 'Delete', null);
                        xmlW.writeAttribute(null, null, 'index', '*');
                        xmlW.writeEndElement();
                        string downPayWithoutPercentage;
                        if(rqDtls.downPayment.contains('%')){
                            downPayWithoutPercentage = rqDtls.downPayment.remove('%');
                        }
                        else{
                            downPayWithoutPercentage =  rqDtls.downPayment;
                        }
                        if(acceleratedDownpaymentAllowedProducts.contains(tmp) && !downPayWithoutPercentage.equalsIgnoreCase('0')){//tmp is QuoteTypes
                            integer termForCA;
                            if(paymentFreq == 'Quarterly'){
                                termForCA = ((integer.valueOf(term) / 12) * 4)-1;//ALM3356 Changed Semiannually and anually to Semiannual and Annual
                            }else if(paymentFreq =='Semiannual'){
                                termForCA = ((integer.valueOf(term) / 12) * 2)-1;
                            }else if(paymentFreq == 'Annual'){
                                termForCA = ((integer.valueOf(term) / 12) * 1)-1;
                            }else{
                                termForCA = integer.valueOf(term) - 1;
                            }
                            if ((usrCntry.equalsIgnoreCase('FRANCE') ) ) { 
                                xmlW.writeStartElement(null, 'CashflowStep', null);//CashflowStep Start Tag
                                xmlW.writeStartElement(null, 'Type', null);//Type Start Tag
                                xmlW.writeCharacters('Accelerated');
                                xmlW.writeEndElement();//Type end Tag
                                xmlW.writeStartElement(null, 'NumberOfPayments', null);//NumberOfPayments Start Tag
                                xmlW.writeCharacters('1');
                                xmlW.writeEndElement();//NumberOfPayments end Tag
                                xmlW.writeStartElement(null, 'Amount', null);//Amount Start Tag
                                if(rqDtls.downPayment.contains('%')){
                                    xmlW.writeCharacters(String.valueOf(Integer.valueOf(Decimal.valueOf(rqDtls.downPayment.remove('%')) / 100 * assetCost)));
                                }else{
                                    xmlW.writeCharacters(rqDtls.downPayment);
                                }
                                xmlW.writeEndElement();//Amount end Tag
                                xmlW.writeStartElement(null, 'IsTax', null);//IsTax Start Tag
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();//IsTax end Tag
                                xmlW.writeStartElement(null, 'AmountLocked', null);//AmountLocked Start Tag
                                xmlW.writeCharacters('true');
                                xmlW.writeEndElement();//AmountLocked end Tag
                                xmlW.writeStartElement(null, 'Rate', null);//Rate Start Tag
                                xmlW.writeCharacters(String.valueOf(Decimal.valueOf(getTermRate(term, tmp)) / 100));
                                xmlW.writeEndElement();//Rate end Tag
                                xmlW.writeStartElement(null, 'RateLocked', null);//RateLocked Start Tag
                                xmlW.writeCharacters('false');
                                xmlW.writeEndElement();//RateLocked end Tag
                                xmlW.writeStartElement(null, 'Periodicity', null);//Periodicity Start Tag
                                xmlW.writeCharacters(paymentFreq); //ALM3356 changes end
                                xmlW.writeEndElement();//Periodicity end Tag
                                xmlW.writeStartElement(null, 'PaymentTiming', null);//PaymentTiming Start Tag
                                xmlW.writeCharacters(pymntTmng);
                                xmlW.writeEndElement();//PaymentTiming end Tag
                                xmlW.writeEndElement();//CashflowStep End Tag
                            }
                            xmlW.writeStartElement(null, 'CashflowStep', null);//CashflowStep Start Tag
                            xmlW.writeStartElement(null, 'Type', null);//Type Start Tag
                            xmlW.writeCharacters('Payment');
                            xmlW.writeEndElement();//Type end Tag
                            xmlW.writeStartElement(null, 'NumberOfPayments', null);//NumberOfPayments Start Tag
                            //remaining payment terms for after first month payment (accelerated down payment).
                           if ((usrCntry.equalsIgnoreCase('FRANCE') ) ) { 
                                   xmlW.writeCharacters(String.valueOf(termForCA));
                            }
                            else
                            {
                                xmlW.writeCharacters(String.valueOf(termForCA+1));
                            }
                            xmlW.writeEndElement();//NumberOfPayments end Tag
                            xmlW.writeStartElement(null, 'Amount', null);//Amount Start Tag
                            //As per Supertrump Team Payment Amount for last N(No of terms)-1 terms should be 1 to return correct payment amount in XML response.
                            xmlW.writeCharacters('1');
                            xmlW.writeEndElement();//Amount end Tag
                            xmlW.writeStartElement(null, 'IsTax', null);//IsTax Start Tag
                            xmlW.writeCharacters('false');
                            xmlW.writeEndElement();//IsTax end Tag
                            xmlW.writeStartElement(null, 'AmountLocked', null);//AmountLocked Start Tag
                            xmlW.writeCharacters('false');
                            xmlW.writeEndElement();//AmountLocked end Tag
                            xmlW.writeStartElement(null, 'Rate', null);//Rate Start Tag
                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(getTermRate(term, tmp)) / 100));
                            xmlW.writeEndElement();//Rate end Tag
                            xmlW.writeStartElement(null, 'RateLocked', null);//RateLocked Start Tag
                            xmlW.writeCharacters('false');
                            xmlW.writeEndElement();//RateLocked end Tag 
                            xmlW.writeStartElement(null, 'Periodicity', null);//Periodicity Start Tag
                            xmlW.writeCharacters(paymentFreq);
                            xmlW.writeEndElement();//Periodicity end Tag
                            xmlW.writeStartElement(null, 'PaymentTiming', null);//PaymentTiming Start Tag
                            xmlW.writeCharacters(pymntTmng);
                            xmlW.writeEndElement();//PaymentTiming end Tag
                            xmlW.writeEndElement();//CashflowStep End Tag
                        }
                        xmlW.writeEndElement();//CashflowSteps End Tag
                        if(acceleratedDownpaymentAllowedProducts.contains(tmp) ){//tmp is QuoteTypes{
                            xmlW.writeStartElement(null, 'YearWhen', null);//YearWhen Start Tag
                            xmlW.writeCharacters('Y');
                            xmlW.writeEndElement();//YearWhen end Tag
                            xmlW.writeStartElement(null, 'YearApplied', null);//YearApplied Start Tag
                            xmlW.writeCharacters('360');
                            xmlW.writeEndElement();//YearApplied end Tag
                            xmlW.writeStartElement(null, 'YearCalculated', null);//YearCalculated Start Tag
                            xmlW.writeCharacters('360');
                            xmlW.writeEndElement();//YearCalculated end Tag
                        }
                        xmlW.writeStartElement(null, 'BalancePayments', null);
                        xmlW.writeEndElement();
                        xmlW.writeEndElement(); //END RENT INDEX
                        xmlW.writeEndElement(); //END RENTS
                        xmlW.writeStartElement(null, 'Assets', null);
                        xmlW.writeStartElement(null, 'Asset', null);
                        xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                        xmlW.writeStartElement(null, 'CQSAssetData', null);
                        xmlW.writeStartElement(null, 'AdjustPaymentsforStandardRate', null);
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Totalfinancedamount', null);
                        xmlW.writeAttribute(null, null, 'query', 'true');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'GetZeroRateAmounts', null);
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'ZeroInterestPaymentAmount', null);
                        xmlW.writeAttribute(null, null, 'query', 'true');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'ZeroInterestSubsidyAmount', null);
                        xmlW.writeAttribute(null, null, 'query', 'true');
                        xmlW.writeEndElement();
                        xmlW.writeEndElement();
                        xmlW.writeEndElement();
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Calculate', null);
                        xmlW.writeEndElement();
                        if ((variance != null && variance.vrnceType == 'Target Rate') || rqdtls.isNegative == true) {
                            if (i == 0) { //ENABLE ALL ASSETS JUST ONE PER TRANSACTION
                                xmlW.writeStartElement(null, 'EnableAsset', null);
                                xmlW.writeAttribute(null, null, 'asset', 'all');
                                xmlW.writeEndElement();
                                xmlW.writeStartElement(null, 'Calculate', null);
                                xmlW.writeEndElement();
                            }
                            xmlW.writeStartElement(null, 'EnableAsset', null); //ENABLE ASSET
                            xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Assets', null);
                            xmlW.writeStartElement(null, 'Asset', null);
                            xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                            xmlW.writeStartElement(null, 'CQSAssetData', null);
                            xmlW.writeStartElement(null, 'StandardRate', null); //ENTER STANDARD RATE
                            xmlW.writeCharacters(String.valueOf(Decimal.valueOf(getTermRate(term, tmp)) / 100));
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'CustomerRate', null); //ENTER CUSTOMER RATE
                            if (rqdtls.isNegative == true) {
                                xmlW.writeCharacters('0');
                            } else {
                                if (variance.vrncVal.contains('%')) {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(variance.vrncVal.remove('%')) / 100));
                                } else {
                                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(variance.vrncVal) / 100));
                                }
                                exchngDiscnts = true;
                            }
                            xmlW.writeEndElement();
                            xmlW.writeEndElement();
                            xmlW.writeEndElement();
                            xmlW.writeEndElement();
                            xmlW.writeStartElement(null, 'Calculate', null);
                            xmlW.writeEndElement();
                        }
                        i++;
                    }
                    xmlW.writeStartElement(null, 'EnableAsset', null);
                    xmlW.writeAttribute(null, null, 'asset', 'all');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Calculate', null);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'CqsData', null); //START CQS DATA
                    xmlW.writeStartElement(null, 'BasePayment', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'WeeklyEquiv', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'HourlyEquiv', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'MiddleEastFlatRate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'MiddleEastFlatCustomerRate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'MiddleEastReducingRate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'AnnualFlatRate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'TotalInterestRate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'TotalInterestPaid', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'CISOverPayment', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'BlendedCustomerRate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'FENumPmts', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END CQS DATA
                    xmlW.writeStartElement(null, 'TermInMonths', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Fees', null); //START FEES
                    xmlW.writeStartElement(null, 'Fee', null); //START FEE INDEX
                    xmlW.writeAttribute(null, null, 'index', '*');
                    xmlW.writeStartElement(null, 'Description', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Amount', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'FeeDate', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'IsAnExpense', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'IsLesseeObligation', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'PercentOfTotalCost', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END FEE INDEX
                    xmlW.writeEndElement(); //END FEES
                    xmlW.writeStartElement(null, 'Yields', null); //START YIELDS
                    xmlW.writeAttribute(null, null, 'index', '*');
                    xmlW.writeStartElement(null, 'Yield', null); //START YIELD
                    xmlW.writeAttribute(null, null, 'Name', 'UK APR');
                    xmlW.writeStartElement(null, 'NPT', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END YIELD
                    xmlW.writeEndElement(); //END YIELDS
                    xmlW.writeStartElement(null, 'Results', null); //START YIELDS
                    xmlW.writeStartElement(null, 'FullTermRateAllIn', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END YIELDS
                    xmlW.writeStartElement(null, 'Subsidies', null); //START SUBSIDIES
                    xmlW.writeStartElement(null, 'Subsidy', null); //START SUBSIDY
                    xmlW.writeAttribute(null, null, 'index', '*');
                    xmlW.writeStartElement(null, 'AssociationIndex', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'CQSSubsidyData', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END SUBSIDY
                    xmlW.writeEndElement(); //END SUBSIDIES
                    xmlW.writeStartElement(null, 'TransactionState', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Rents', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Results', null);
                    xmlW.writeStartElement(null, 'Stream', null);
                    xmlW.writeAttribute(null, null, 'name', 'Rent');
                    xmlW.writeAttribute(null, null, 'query', 'yes');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Stream', null);
                    xmlW.writeAttribute(null, null, 'name', 'RoundedRentWithResidual');
                    xmlW.writeAttribute(null, null, 'query', 'yes');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Stream', null);
                    xmlW.writeAttribute(null, null, 'admin', 'foo');
                    xmlW.writeAttribute(null, null, 'query', 'yes');
                    xmlW.writeAttribute(null, null, 'name', 'Rent');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                } //END FOR PAYMENT TIMING
            } //END FOR TERM
        } 
		xmlW = TA_Cls_GenericUtility.endTag(xmlW);
        String xmlStringxmlRes = xmlW.getXmlString();
        xmlW.close();
        returnString.put('Success',xmlStringxmlRes);
        return returnString; 
    }
  
    /************************************************************
    * Name             : getTermStdRates
    * Description      : static utility method.
    *                    Queries terms and rates from country settings.
    * Input Parameters : TA_Cls_REST_superTrumpHandler.RequestDetails
    * Return           : Map<String,String>
    ************************************************************/
    private static Map<String, String> getTermStdRates(TA_Cls_Web_calculateQuote.Request rq) {
        Map<String, String> mapTmpRates = new Map<String, String>();
        Map<Integer, Integer> rangeofTerm = new Map<Integer, Integer>();
        Set<Integer> mapTmpRatesSet = new Set<Integer>();
        Integer minTerm, maxTerm;
        Decimal downPayAmt, downPayPerct;
        Decimal assetPrice = 0;
        String defRate, cusRate, tmpProd, deftmpProd, cusRate1, tmpProd1,quoteType;
        reqInternal = rq;
        for (TA_QuoteSetting__c qt : countrySettingsMap.values()) {
            if (rq.partnershipLevel == null &&qt.Database_Field__c == 'PartnershipLevel' && qt.Default_Value__c != null) {
                rq.partnershipLevel = qt.Default_Value__c;
                break;
            }
        }
        for (TA_Products__c eq : reqInternal.products) {
            assetPrice = assetPrice + (eq.salePrice__c * eq.quantity__c);
            quoteType = eq.quote_Type__c;
        }
        if ((reqInternal.downPayment).contains('%')) {
            downPayPerct = Decimal.valueOf((reqInternal.downPayment).remove('%'));
            downPayAmt = (assetPrice * downPayPerct) / 100;
        } else {
            downPayAmt = Decimal.valueOf((reqInternal.downPayment));
            downPayPerct = (downPayAmt / assetPrice) * 100;
        }
        for (TA_QuoteSetting__c qt : countrySettingsMap.values()) {
            List<String> selections = new List<String>();
            if(qt.Equipment_Quote_Type__c != null)
                selections = qt.Equipment_Quote_Type__c.split(';');
            if (qt.recordType.DeveloperName == 'TA_RT_Term_Rate_Record_Type' && rq.partnershipLevel != null && 
                qt.Partnership_Level__c == rq.partnershipLevel &&(selections.contains('All') || selections.contains(quoteType))) {
                    minTerm = Integer.valueOf(qt.Min_Term__c);
                    maxTerm = Integer.valueOf(qt.Max_Term__c);
                    List<TA_Quotesetting_Config__c> conf =getQSConfig(qt.id);//>>>>
                    if (conf.size() > 0) {
                        for (TA_Quotesetting_Config__c c : conf) {
                            if (c.DefaultSetting__c == true) {
                                if (c.Min_Downpay__c.contains('%') && c.Min_Downpay__c.contains('%')) {
                                    downPayAmt = downPayPerct;
                                }
                                if (c.quotecurrency__c.contains(reqInternal.quoteCurrency) && (Decimal.valueOf(c.Min_Downpay__c.remove('%')) == downPayAmt ||
                                     (Decimal.valueOf(c.Min_Downpay__c.remove('%')) < downPayAmt && Decimal.valueOf(c.Max_Downpay__c.remove('%')) >= downPayAmt))) {
                                    defRate = c.Rate__c;
                                    deftmpProd = c.Financial_Products__c;
                                }
                            }
                        }
                        for (TA_Quotesetting_Config__c c : conf) {
                            if (c.DefaultSetting__c == false) {
                                if ((c.quotecurrency__c != null && c.quotecurrency__c.contains(reqInternal.quoteCurrency)) &&(
                                    (Decimal.valueOf(c.Min_Downpay__c.remove('%')) < downPayAmt && Decimal.valueOf(c.Max_Downpay__c.remove('%')) >= downPayAmt))) {
                                    if (cusRate == null) {
                                        cusRate = c.Rate__c;
                                        tmpProd = c.Financial_Products__c;
                                    } else {
                                        cusRate1 = c.Rate__c;
                                        tmpProd1 = c.Financial_Products__c;
                                    }
                                }
                            }
                        }
                    }
                    if (cusRate == null && defRate == null) {
                        errorList.add(' Rate is not properly defined for' + maxTerm + ' in the Quote setting');
                    } else if (cusRate != null && defRate != null) {
                        rangeofTerm.put(Integer.valueOf(maxTerm),Integer.valueOf(minTerm));
                        mapTmpRatesSet.add(Integer.valueOf(maxTerm));
                        String[] stemp = deftmpProd.split(';');
                        for (String s : stemp) {
                            mapTmpRates.put(Integer.valueOf(maxTerm) + '#' + s, String.valueOf(defRate).remove('%'));
                        }
                        String[] stemp1 = tmpProd.split(';');
                        for (String s : stemp1) {
                            mapTmpRates.put(Integer.valueOf(maxTerm) + '#' + s, String.valueOf(cusRate).remove('%'));
                        }
                        if (cusRate1 != null) {
                            String[] stemp2 = tmpProd1.split(';');
                            for (String s : stemp2) {
                                mapTmpRates.put(Integer.valueOf(maxTerm) + '#' + s, String.valueOf(cusRate1).remove('%'));
                            }
                        }
                    } else if (defRate != null) {
                        rangeofTerm.put(Integer.valueOf(maxTerm),Integer.valueOf(minTerm));
                        mapTmpRatesSet.add(Integer.valueOf(maxTerm));
                        String[] stemp = deftmpProd.split(';');
                        for (String s : stemp) {
                            mapTmpRates.put(Integer.valueOf(maxTerm) + '#' + s, String.valueOf(defRate).remove('%'));
                        }
                    } else if (cusRate != null) {
                        mapTmpRatesSet.add(Integer.valueOf(maxTerm));
                        rangeofTerm.put(Integer.valueOf(maxTerm),Integer.valueOf(minTerm));
                        String[] stemp = tmpProd.split(';');
                        for (String s : stemp) {
                            mapTmpRates.put(Integer.valueOf(maxTerm) + '#' + s, String.valueOf(cusRate).remove('%'));
                        }
                    }
                    if (cusRate1 != null) {
                        rangeofTerm.put(Integer.valueOf(maxTerm),Integer.valueOf(minTerm));
                        String[] stemp2 = tmpProd1.split(';');
                        for (String s : stemp2) {
                            mapTmpRates.put(Integer.valueOf(maxTerm) + '#' + s, String.valueOf(cusRate1).remove('%'));
                        }
                    }
                    cusRate = null;
                    defRate = null;
                    cusRate1 = null;
                }
            else
            {
                //system.debug(' quote type not defined  ');
            }
        }
        for (TA_QuoteSetting__c qt : countrySettingsMap.values()) {
            if (qt.recordType.DeveloperName == 'TA_RT_Financial_Product_Record_Type') {
                financialProdTmp.put(qt.English_Field_Name__c, qt.Database_Field__c);
            }
        }
        System.debug(mapTmpRatesSet+'Quote setting calculation Rates & finance Type ############' + mapTmpRates + '##' + financialProdTmp);
        termsInMnths.sort();
        Boolean valueSet = false;
        List<Integer> mapTmpRatesList = new List<Integer>(); // Adding sort() by converting set into list ALM 2438
        mapTmpRatesList.addAll(mapTmpRatesSet);
        for (String trm : termsInMnths) {
            mapTmpRatesList.sort();
            for (Integer i : mapTmpRatesList) {
                minTerm = rangeofTerm.get(i);
                if ((Integer.valueOf(trm) >= minTerm)   &&  (i >= Integer.valueOf(trm))) {
                    for (String fType : financialProdTmp.keyset()) {
                        String rates = mapTmpRates.get(i + '#' + fType);
                        termRates.put(trm + '#' + financialProdTmp.get(fType), rates);
                    }
                    valueSet = true;
                    break;
                }
                else
                {
                    for (String fType : financialProdTmp.keyset()) {
                        termRates.put(trm + '#' + financialProdTmp.get(fType), '0');
                    }
                }
            }
            if (!valueSet) {
                errorList.add(trm + ' term is not included in the Quote setting');
            }
        }
        return termRates;
    }
    
    
    /************************************************************
    * Name             : getxmlResOnEditDiscount
    * Description      : static utility method.
    *                    Converts input to xml.
    * Input Parameters : TA_ctrlSuperTrumpHandler.RequestDetails
    * Return           : String
    ************************************************************/
    @TestVisible private static String getxmlResOnEditDiscount(TA_Cls_Web_calculateQuote.Request rqDtls,TA_MerchandiseProgram__c merchandisePrg) {
        List<String> paymentTimingLst = TA_Cls_GenericUtility.getPaymentTiming(rqDtls);
        Integer i = 0;
        XmlStreamWriter xmlW = new XmlStreamWriter();
        xmlW = TA_Cls_GenericUtility.startTag(xmlW);
        for (String term : termsInMnths) {
            for (String pymntTmng : paymentTimingLst) {
                i = 0;
                xmlW.writeStartElement(null, 'TRANSACTIONSTATE', null); //START a TRANSACTIONSTATE OR A QUOTE
                xmlW.writeCharacters(rqDtls.NewTransactionState);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'PassThruData', null); //START PASS THRU DATA
                xmlW.writeStartElement(null, 'QuoteTypes', null);
                xmlW.writeCharacters(rqDtls.quoteType);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'PaymentTimings', null);
                xmlW.writeCharacters(pymntTmng);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'StandardRate', null);
                if (rqDtls.QuoteStandardRate != null && !rqDtls.QuoteStandardRate.contains('%')) {
                    xmlW.writeCharacters(rqDtls.QuoteStandardRate + '%');
                } else if (rqDtls.QuoteStandardRate != null && rqDtls.QuoteStandardRate.contains('%')) {
                    xmlW.writeCharacters(rqDtls.QuoteStandardRate);
                } else if (rqDtls.QuoteStandardRate == null) {
                    xmlW.writeCharacters(getTermRate(term, rqDtls.quoteType) + '%');
                }
                xmlW.writeEndElement();
                xmlW.writeEndElement(); //END PASS THRU DATA
                for (TA_Products__c eq : rqDtls.products) {
                    xmlW.writeStartElement(null, 'EnableAsset', null);
                    xmlW.writeAttribute(null, null, 'asset', String.valueOf(i));
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Calculate', null);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Subsidies', null); //START SUBSIDIES
                    xmlW.writeStartElement(null, 'Subsidy', null); //START SUBSIDY
                    xmlW.writeAttribute(null, null, 'ProgramName', 'Dealer Subsidy');
                    xmlW.writeAttribute(null, null, 'AssociationIndex', String.valueOf(i));
                    xmlW.writeStartElement(null, 'CQSSubsidyData', null); //START CQSSUBSIDYDATA
                    xmlW.writeStartElement(null, 'DealerAmt', null);
                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.dealerDiscount) / rqDtls.products.size()));
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END CQSSUBSIDYDATA
                    xmlW.writeEndElement(); //END SUBSIDY
                    xmlW.writeEndElement(); //END SUBSIDIES
                    if (merchandisePrg.Variance_Type__c == 'Target Rate') {
                        xmlW.writeStartElement(null, 'Subsidies', null);
                        TA_Cls_GenericUtility.addSubsidiesTagstoXML(xmlW, eq, rqDtls, 1, merchandisePrg);
                        xmlW.writeEndElement();
                    }
                    xmlW.writeStartElement(null, 'Rents', null); //START RENTS
                    xmlW.writeStartElement(null, 'Rent', null); //START RENT XML NODE
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'BalancePayments', null);
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END RENT
                    xmlW.writeEndElement(); //END RENTS
                    xmlW.writeStartElement(null, 'Assets', null); //START ASSETS
                    xmlW.writeStartElement(null, 'Asset', null); //START RENT XML NODE
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'CQSAssetData', null); //START CQSASSETDATA
                    if (String.isBlank(rqDtls.downPayment)) {
                        xmlW.writeStartElement(null, 'SubsTabAdjRatesPmtsStd', null);
                        xmlW.writeEndElement();
                    }
                    xmlW.writeStartElement(null, 'AdjustPaymentsforStandardRate', null);
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END CQSASSETDATA
                    xmlW.writeEndElement(); //END ASSET
                    xmlW.writeEndElement(); //END ASSETS
                    xmlW.writeStartElement(null, 'Calculate', null);
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Assets', null);
                    xmlW.writeStartElement(null, 'Asset', null);
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'CQSAssetData', null);
                    xmlW.writeStartElement(null, 'Totalfinancedamount', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Calculate', null);
                    xmlW.writeEndElement();
                    i++;
                }
                TA_Cls_GenericUtility.addGenericTagstoXML(xmlW);
            } //END FOR PAYMENT TIMEFRAME
        }
		xmlW = TA_Cls_GenericUtility.endTag(xmlW);
        String xmlStringxmlRes = xmlW.getXmlString();
        xmlW.close();
        // System.debug(' XML Request EditDiscount@@' +xmlStringxmlRes);
        return xmlStringxmlRes;
    }
    
    /************************************************************
    * Name             : getxmlResOnEditStdRate
    * Description      : static utility method.
    *                    Converts input to xml.
    * Input Parameters : TA_ctrlSuperTrumpHandler.RequestDetails
    * Return           : String
    ************************************************************/
    @TestVisible private static String getxmlResOnEditStdRate(TA_Cls_Web_calculateQuote.Request rqDtls,TA_MerchandiseProgram__c merchandisePrg) {
        List<String> paymentTimingLst = TA_Cls_GenericUtility.getPaymentTiming(rqDtls);
        Integer i = 0;
        XmlStreamWriter xmlW = new XmlStreamWriter();
        xmlW = TA_Cls_GenericUtility.startTag(xmlW);
        for (String term : termsInMnths) {
            for (String pymntTmng : paymentTimingLst) {
                i = 0;
                xmlW.writeStartElement(null, 'TRANSACTIONSTATE', null); //START a TRANSACTIONSTATE OR A QUOTE
                xmlW.writeCharacters(rqDtls.NewTransactionState);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'PassThruData', null); //START PASS THRU DATA
                xmlW.writeStartElement(null, 'QuoteTypes', null);
                xmlW.writeCharacters(rqDtls.quoteType);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'PaymentTimings', null);
                xmlW.writeCharacters(pymntTmng);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'StandardRate', null);
                if (rqDtls.QuoteStandardRate != null && !rqDtls.QuoteStandardRate.contains('%')) {
                    xmlW.writeCharacters(rqDtls.QuoteStandardRate + '%');
                } else if (rqDtls.QuoteStandardRate != null && rqDtls.QuoteStandardRate.contains('%')) {
                    xmlW.writeCharacters(rqDtls.QuoteStandardRate);
                } else if (rqDtls.QuoteStandardRate == null) {
                    xmlW.writeCharacters(getTermRate(term, rqDtls.quoteType) + '%');
                }
                xmlW.writeEndElement();
                xmlW.writeEndElement(); //END PASS THRU DATA
                xmlW.writeStartElement(null, 'Assets', null); //START ASSETS TAG
                for (TA_Products__c eq : rqDtls.products) {
                    xmlW.writeStartElement(null, 'Asset', null); //START Asset
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'CQSAssetData', null); //START CQSAssetData
                    xmlW.writeStartElement(null, 'StandardRate', null);
                    xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.QuoteStandardRate) / 100));
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'AdjustPaymentsforStandardRate', null);
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //END CQSAssetData
                    xmlW.writeEndElement(); //END Asset
                    if (merchandisePrg.Variance_Type__c == 'Target Rate') {
                        xmlW.writeStartElement(null, 'Subsidies', null);
                        TA_Cls_GenericUtility.addSubsidiesTagstoXML(xmlW, eq, rqDtls, 0, merchandisePrg);
                        TA_Cls_GenericUtility.addSubsidiesTagstoXML(xmlW, eq, rqDtls, 1, merchandisePrg);
                        xmlW.writeEndElement();
                    }
                    xmlW.writeStartElement(null, 'Asset', null);
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'CQSAssetData', null);
                    xmlW.writeStartElement(null, 'Totalfinancedamount', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Calculate', null);
                    xmlW.writeEndElement();
                    i++;
                }
                xmlW.writeEndElement(); //END ASSETS TAG
                TA_Cls_GenericUtility.addGenericTagstoXML(xmlW);
            } //END FOR PAYMENT TIMING
        }
		xmlW = TA_Cls_GenericUtility.endTag(xmlW);
        String xmlStringxmlRes = xmlW.getXmlString();
        xmlW.close();
        return xmlStringxmlRes;
    }
    
    /************************************************************
    * Name             : getxmlResOnEditCustomerRate
    * Description      : static utility method.
    *                    Converts input to xml.
    * Input Parameters : TA_ctrlSuperTrumpHandler.RequestDetails
    * Return           : String
    ************************************************************/
    @TestVisible public static String getxmlResOnEditCustomerRate(TA_Cls_Web_calculateQuote.Request rqDtls,TA_MerchandiseProgram__c merchandisePrg) {
        List<String> paymentTimingLst = TA_Cls_GenericUtility.getPaymentTiming(rqDtls);
        Integer i = 0;
        XmlStreamWriter xmlW = new XmlStreamWriter();
        xmlW = TA_Cls_GenericUtility.startTag(xmlW);
        for (String term : termsInMnths) {
            for (String pymntTmng : paymentTimingLst) {
                i = 0;
                xmlW.writeStartElement(null, 'TRANSACTIONSTATE', null); //START a TRANSACTIONSTATE OR A QUOTE
                xmlW.writeCharacters(rqDtls.NewTransactionState);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'PassThruData', null); //START PASS THRU DATA
                xmlW.writeStartElement(null, 'QuoteTypes', null);
                xmlW.writeCharacters(rqDtls.quoteType);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'PaymentTimings', null);
                xmlW.writeCharacters(pymntTmng);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'StandardRate', null);
                if (rqDtls.QuoteStandardRate != null && !rqDtls.QuoteStandardRate.contains('%')) {
                    xmlW.writeCharacters(rqDtls.QuoteStandardRate + '%');
                } else if (rqDtls.QuoteStandardRate != null && rqDtls.QuoteStandardRate.contains('%')) {
                    xmlW.writeCharacters(rqDtls.QuoteStandardRate);
                } else if (rqDtls.QuoteStandardRate == null) {
                    xmlW.writeCharacters(getTermRate(term, rqDtls.quoteType) + '%');
                }
                xmlW.writeEndElement();
                xmlW.writeEndElement(); //END PASS THRU DATA
                xmlW.writeStartElement(null, 'PaymentTiming', null);
                xmlW.writeCharacters(pymntTmng);
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'EnableAsset', null);
                xmlW.writeAttribute(null, null, 'asset', 'all');
                xmlW.writeEndElement();
                xmlW.writeStartElement(null, 'Calculate', null);
                xmlW.writeEndElement();
                for (TA_Products__c eq : rqDtls.products) {
                    xmlW.writeStartElement(null, 'EnableAsset', null);
                    xmlW.writeAttribute(null, null, 'asset', String.valueOf(i));
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Assets', null);
                    xmlW.writeStartElement(null, 'Asset', null); //START RENT XML NODE
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'AdjustOnTarget', null); //START 8245 ASSET CHANGE
                    xmlW.writeCharacters('true');
                    xmlW.writeEndElement();
                    if (rqDtls.iseditedBalloonPayment || rqDtls.iseditedOption) { //Check if balloon or options adjusted, otherwise keep empty since we can't adjust residuals here
                        xmlW.writeStartElement(null, 'ResidualKeptAsAPercent', null);
                        xmlW.writeCharacters('false');
                        xmlW.writeEndElement();     
                        xmlW.writeStartElement(null, 'Residual', null);
                        String residualValue = '0';
                        if (rqDtls.isEdited == true) {
                            Decimal assetPrice = eq.salePrice__c * eq.quantity__c;
                            Decimal prcnt = (assetPrice / totalPrice);
                            if (!String.isBlank(rqDtls.BalloonPayment)) {
                                residualValue = String.valueOf(Decimal.valueOf(rqDtls.BalloonPayment) * prcnt);
                            }
                            else if (!String.isBlank(rqDtls.Option)) {
                                residualValue =  String.valueOf(Decimal.valueOf(rqDtls.Option) * prcnt);
                            } else if (!String.isBlank(rqDtls.ResidualValue)) {
                                residualValue =  String.valueOf(Decimal.valueOf(rqDtls.ResidualValue) * prcnt);
                            }  
                            xmlW.writeCharacters(residualValue);
                        } 
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LesseePurchaseOptionMethod', null);
                        xmlW.writeCharacters('Fixed');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LesseePurchaseOptionAmount', null);
                        if (rqDtls.isEdited == true) {
                            xmlW.writeCharacters(residualValue);//ALM3287 SP
                        } 
                        xmlW.writeEndElement(); 
                    } //END IF
                    xmlW.writeStartElement(null, 'CQSAssetData', null); //START CQSAssetData
                    xmlW.writeStartElement(null, 'CustomerRate', null);
                    if (!String.isBlank(rqDtls.CustomerRate)) {
                        xmlW.writeCharacters(String.valueOf(Decimal.valueOf(rqDtls.CustomerRate) / 100));
                    } else {
                        xmlW.writeCharacters('0');
                    }
                    xmlW.writeEndElement();
                    if (rqDtls.iseditedBalloonPayment || rqDtls.iseditedOption) { //Check if balloon or options adjusted, otherwise keep empty since we can't adjust residuals here
                        xmlW.writeStartElement(null, 'CqsResidual', null); 
                        xmlW.writeStartElement(null, 'BalloonAmt', null);
                        if (!String.isBlank(rqDtls.BalloonPayment)) {
                            xmlW.writeCharacters(rqDtls.BalloonPayment);
                        }else{
                            xmlW.writeCharacters('0');
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'FEResidualType', null);
                        if (rqDtls.isEdited == true) {
                            if (!String.isBlank(rqDtls.BalloonPayment)) {
                                xmlW.writeCharacters('Balloon');
                            }else if (!String.isBlank(rqDtls.Option)) {
                                xmlW.writeCharacters('Option');
                            } else if (!String.isBlank(rqDtls.ResidualValue)) {
                                xmlW.writeCharacters('Residual');
                            } else {
                                xmlW.writeCharacters('Residual');
                            }
                        } else {
                            xmlW.writeCharacters('Residual');
                        }
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'LookUpResidual', null);
                        xmlW.writeCharacters('0');
                        xmlW.writeEndElement();
                        xmlW.writeEndElement(); //END 8245 CQS RESIDUAL
                    } // END IF
                    xmlW.writeEndElement(); //END CQSAssetData
                    xmlW.writeEndElement(); //END Asset
                    xmlW.writeEndElement(); //END Assets
                    if (usrCntry.equalsIgnoreCase('JAPAN') || usrCntry.equalsIgnoreCase('JP') ) { //JAPAN PHYSICAL DAMAGE INSURANCE CALCULATION 8251
                        xmlW.writeStartElement(null, 'Fees', null); //START FEES
                        xmlW.writeStartElement(null, 'Fee', null); //START A SINGLE FEE
                        xmlW.writeAttribute(null, null, 'FeeCode', 'INSURANCE');
                        xmlW.writeStartElement(null, 'AssociationMethod', null);
                        xmlW.writeCharacters('All');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'KeptAsAPercent', null);
                        xmlW.writeCharacters('false');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Description', null);
                        xmlW.writeCharacters('Physical Damage Insurance');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'Amount', null);
                        Integer gracePeriod = Integer.valueOf(rqDtls.gracePeriod) / 30;
                        xmlW.writeCharacters(String.valueOf(Decimal.valueOf(TA_Cls_calc_SuperTrump.calcInsuranceCost(totalPrice, String.valueOf(term), rqDtls.Option, gracePeriod + ''))));
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'IsFinanced', null);
                        xmlW.writeCharacters('true');
                        xmlW.writeEndElement();
                        xmlW.writeStartElement(null, 'FeeDate', null);
                        xmlW.writeCharacters(rqDtls.startDate);
                        xmlW.writeEndElement();
                        xmlW.writeEndElement(); //END FEE
                        xmlW.writeEndElement(); //END FEES
                    } 
                    if (merchandisePrg.Variance_Type__c == 'Target Rate') {
                        xmlW.writeStartElement(null, 'Subsidies', null);
                        TA_Cls_GenericUtility.addSubsidiesTagstoXML(xmlW, eq, rqDtls, 1, merchandisePrg);
                        xmlW.writeEndElement();
                    }
                    xmlW.writeStartElement(null, 'Assets', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');	
                    xmlW.writeStartElement(null, 'Asset', null);
                    xmlW.writeAttribute(null, null, 'index', String.valueOf(i));
                    xmlW.writeStartElement(null, 'Residual', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'CQSAssetData', null); //8211 Dealer Discount Fix
                    xmlW.writeStartElement(null, 'AdjustPaymentsforStandardRate', null); 
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Totalfinancedamount', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement(); 
                    xmlW.writeStartElement(null, 'GetZeroRateAmounts', null); 
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'ZeroInterestPaymentAmount', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement(); 
                    xmlW.writeStartElement(null, 'ZeroInterestSubsidyAmount', null);
                    xmlW.writeAttribute(null, null, 'query', 'true');
                    xmlW.writeEndElement(); 
                    xmlW.writeEndElement();
                    xmlW.writeEndElement(); //8211 Dealer Discount Fix
                    xmlW.writeEndElement();
                    xmlW.writeStartElement(null, 'Calculate', null);
                    xmlW.writeEndElement();
                    i++;
                }
                TA_Cls_GenericUtility.addGenericTagstoXML(xmlW);
            } //END FOR PAYMENT TIMING
        } 
        xmlW = TA_Cls_GenericUtility.endTag(xmlW);
        String xmlStringxmlRes = xmlW.getXmlString();
        xmlW.close();
        return xmlStringxmlRes;
    }
   
    /************************************************************
    * Name             : calcMerchVariance
    * Description      : static utility method.
    *                    Calculates variance amount applicable for
    *                    the merchandise program selected by the user.
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
    public static TA_Cls_calc_SuperTrump.merchVarianceWrpr calcMerchVariance(TA_Cls_Web_calculateQuote.Request rq,String merchPrgrmCode,String trm,String quoteTyp) {
        TA_MerchandiseProgram__c mrchPrgrm = merchPrgrmsMap.get(merchPrgrmCode);
        Map<String, String> mpFnclPrdcts = new Map<String, String>();
        Decimal downPymntAmt = 0;
        Decimal downPymtPrcnt = 0;
        Decimal term = Decimal.valueOf(trm);
        TA_Cls_calc_SuperTrump.merchVarianceWrpr mrchVariance;
        if (mrchPrgrm != null && mrchPrgrm.Merchandise_Settings__r != null && !String.isBlank(rq.downPayment) && !String.isBlank(rq.partnershipLevel) && mrchPrgrm.User__c != null && (
                (mrchPrgrm.User__c == 'Cat Financial' && intrnlUser == true) ||(mrchPrgrm.User__c == 'Dealers' && intrnlUser == false) ||mrchPrgrm.User__c == 'Both')) {
                    for (TA_QuoteSetting__c qtStngs : countrySettingsMap.values()) {
                        if (qtStngs.RecordType.DeveloperName == 'TA_RT_Financial_Product_Record_Type') {
                            mpFnclPrdcts.put(qtStngs.Database_Field__c, qtStngs.English_Field_Name__c);
                        }
                    }
                    if (!String.isBlank(rq.downPayment)) {
                        if (String.valueOf(rq.downPayment).contains('%')) {
                            downPymtPrcnt = Decimal.valueOf(rq.downPayment.remove('%'));
                            downPymntAmt = Decimal.valueOf(rq.downPayment.remove('%')) / 100 * totalPrice;
                        } else {
                            downPymntAmt = Decimal.valueOf(rq.downPayment);
                            downPymtPrcnt = (Decimal.valueOf(rq.downPayment) / totalPrice) * 100;
                        }
                        for (TA_Merchandise_Settings__c mrchSet : mrchPrgrm.Merchandise_Settings__r) {
                            if (mrchSet.Risk_Rating__c != null &&mrchSet.Currency__c != null && mrchSet.Financial_Products__c != null &&mrchSet.Max_Term__c != null && 
                                mrchSet.Min_Term__c != null &&mrchSet.Variance_Amount_or_Rate__c != null &&mrchSet.Min_Down_Payment__c != null &&mrchSet.Max_Down_Payment__c != null) {
                                    if (term >= Integer.valueOf(mrchSet.Min_Term__c) &&term <= Integer.valueOf(mrchSet.Max_Term__c)) {
                                        if (mpFnclPrdcts.get(quoteTyp) != null) {
                                            if (mrchSet.Risk_Rating__c.contains(rq.partnershipLevel) && mrchSet.Currency__c.contains(rq.quoteCurrency) &&
                                                mrchSet.Financial_Products__c.contains(mpFnclPrdcts.get(quoteTyp))) {
                                                   if (mrchSet.Min_Down_Payment__c.contains('%') && mrchSet.Max_Down_Payment__c.contains('%')) {
                                                       if (downPymtPrcnt >= Decimal.valueOf(mrchSet.Min_Down_Payment__c.remove('%')) && downPymtPrcnt <= Decimal.valueOf(mrchSet.Max_Down_Payment__c.remove('%'))) {
                                                              mrchVariance = new TA_Cls_calc_SuperTrump.merchVarianceWrpr(mrchSet.Variance_Amount_or_Rate__c, mrchSet.Merchandise_Program__r.Variance_Type__c);
                                                              break;
                                                          }
                                                   } else if (!mrchSet.Min_Down_Payment__c.contains('%') && !mrchSet.Max_Down_Payment__c.contains('%')) {
                                                       if (downPymntAmt >= Decimal.valueOf(mrchSet.Min_Down_Payment__c) && downPymntAmt <= Decimal.valueOf(mrchSet.Max_Down_Payment__c)) {
                                                              mrchVariance = new TA_Cls_calc_SuperTrump.merchVarianceWrpr(mrchSet.Variance_Amount_or_Rate__c, mrchSet.Merchandise_Program__r.Variance_Type__c);
                                                              break;
                                                          }
                                                   }
                                               }
                                        }
                                    }
                                }
                        } //END FOR LOOP
                    }
                }
        return mrchVariance;
    }
    
	public static List <TA_QuoteDetails__c> parseSuperTrumpXMLResponse(String xmlresp,TA_Cls_Web_calculateQuote.Request rqDtls) {
       Dom.Document doc = new Dom.Document();
       Dom.XMLNode superTrump;
       String qtType, pymntTimFrame, trnsctnStateMp, stndrdRate, zeroPaymentAmt, zeroSubsidyAmt;
       Decimal payRoundoff, defaultNetFinancedAmtLoan, defaultNetFinancedAmtLease, netFinancedAmt;
       qtType = pymntTimFrame = trnsctnStateMp = stndrdRate = zeroPaymentAmt = zeroSubsidyAmt = '';
       payRoundoff = defaultNetFinancedAmtLoan = defaultNetFinancedAmtLease = netFinancedAmt = 0;
       String quoteTerm = '1';
    
       doc.load(xmlresp);
       TA_QuoteDetails__c[] qtResults = new List < TA_QuoteDetails__c > ();
		 
        if (doc.getRootElement().getChildren().size() > 2) {
         superTrump = doc.getRootElement().getChildren()[2];
       }
       if (supertrump != null) {
         List < TA_QuoteSetting__c > ctaxQS = getCTaxQS(usrCntry);//>>>>
         List < TA_Country__c > Countrysettings = new List < TA_Country__c > ();
         Countrysettings = [SELECT MQA_Accelerated_Down_Payment_Products__c FROM TA_Country__c WHERE Name =: usrCntry with user_mode Limit 1];
         if (('Transaction' == superTrump.getChildren()[0].getName())) {
           List < Dom.XMLNode > Transactionchilds = superTrump.getChildren()[0].getChildren();
           for (Dom.XMLNode ch: Transactionchilds) {
             if (ch.getName() == 'PassThruData') { //PassThruData found,for each Quote there is one PassThruData
               netFinancedAmt = 0;
               TA_QuoteDetails__c quoteRslt = new TA_QuoteDetails__c();
               qtResults.add(quoteRslt);
               qtType = ch.getChildElement('QuoteTypes', null).getText();
               pymntTimFrame = ch.getChildElement('PaymentTimings', null).getText();
               stndrdRate = String.valueOf(Decimal.valueOf(ch.getChildElement('StandardRate', null).getText().remove('%')).stripTrailingZeros().toPlainString());
             }
             if (errorList.size() >= 1) {
               String error = '';
               for (String err: errorList) {
                 error = error + err;
               }
               qtResults[qtResults.size() - 1].quoteErrorMessage__c = error;
               errorList.clear();
             }
             if (ch.getName() == 'Assets') {
               for (Dom.XMLNode netFinancedChilds: ch.getChildElement('Asset', null).getChildElement('CQSAssetData', null).getChildren()) {
                 if (netFinancedChilds.getName() == 'Totalfinancedamount') {
                   netFinancedAmt += Decimal.valueOf(netFinancedChilds.getText());
                   if (Countrysettings.size() > 0 && Countrysettings[0].MQA_Accelerated_Down_Payment_Products__c != null) {
                     Set < String > acceleratedDownpaymentAllowedProducts = new Set < String > (Countrysettings[0].MQA_Accelerated_Down_Payment_Products__c.split(';'));
                     if (acceleratedDownpaymentAllowedProducts.contains(qtType) && !rqDtls.downpayment.contains('%')) {
                       qtResults[qtResults.size() - 1].QuoteAccDownPayment__c = rqDtls.downPayment;
                     } else if (acceleratedDownpaymentAllowedProducts.contains(qtType) && rqDtls.downpayment.contains('%')) {
                       Decimal downPay = convertPercTOAmt(rqDtls.downPayment, String.valueOf(totalPrice), '1');
                       qtResults[qtResults.size() - 1].QuoteAccDownPayment__c = String.valueOf(downPay);
                     }
                   }
                 }
                 if (netFinancedChilds.getName() == 'ZeroInterestPaymentAmount') {
                   zeroPaymentAmt = TA_Cls_GenericUtility.convertTwoDecimalPt(netFinancedChilds.getText());
                 }
                 if (netFinancedChilds.getName() == 'ZeroInterestSubsidyAmount') {
                   zeroSubsidyAmt = TA_Cls_GenericUtility.convertTwoDecimalPt(netFinancedChilds.getText());
                 }
               }
               qtResults[qtResults.size() - 1].QuoteNetFinancedAmount__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(netFinancedAmt));
               qtResults[qtResults.size() - 1].exchngDiscnt__c = exchngDiscnts;
             }
             if (ch.getName() == 'TransactionState') {
               trnsctnStateMp = String.valueOf(ch.getText());
               qtResults[qtResults.size() - 1].NewTransactionState__c = trnsctnStateMp;
             }
             if (ch.getName() == 'CqsData') { //CqsData found,for each Quote there is one CqsData
               qtResults[qtResults.size() - 1].quoteType__c = qtType;
               qtResults[qtResults.size() - 1].quotePymntTimeFrame__c = pymntTimFrame;
               qtResults[qtResults.size() - 1].quoteStdRate__c = stndrdRate + '%';
               for (Dom.XMLNode child: ch.getChildElements()) {
                 if (child.getname() == 'BasePayment') {
                   qtResults[qtResults.size() - 1].quotePayment__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(child.getText()));
                 }
                 if (child.getname() == 'WeeklyEquiv') {
                   qtResults[qtResults.size() - 1].quoteWeeklyPymnt__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(child.getText()));
                 }
                 if (child.getName() == 'HourlyEquiv') {
                   qtResults[qtResults.size() - 1].quoteHrlyPymnt__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(child.getText()));
                 }
                 if (child.getName() == 'MiddleEastFlatCustomerRate') {
                   qtResults[qtResults.size() - 1].quoteMiddleEastRate__c = TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(child.getText()) * 100).toPlainString(), 3) + '%';
                 }
                 if (child.getName() == 'MiddleEastReducingRate') {
                   qtResults[qtResults.size() - 1].quoteMiddleEastRedRate__c = TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(child.getText()) * 100).toPlainString(), 3) + '%';
                 }
                 if (child.getName() == 'AnnualFlatRate') {
                   qtResults[qtResults.size() - 1].quoteAnnualFlatRate__c = ((Decimal.valueOf(child.getText()) * 100).setScale(2, RoundingMode.HALF_UP)) + '%';
                 }
                 if (child.getName() == 'TotalInterestRate') {
                   qtResults[qtResults.size() - 1].quoteTotalinterestRate__c = TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(child.getText()) * 100).toPlainString(), 3) + '%';
                 }
                 if (child.getName() == 'TotalInterestPaid') {
                   qtResults[qtResults.size() - 1].quoteTotalinterestPaid__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(child.getText()));
                 }
                 if (child.getName() == 'CISOverPayment') {
                   qtResults[qtResults.size() - 1].quoteCISOvrPymntRate__c = String.valueOf(TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(child.getText()) * 100).toPlainString(), 3) + '%');
                 }
                 if (child.getName() == 'BlendedCustomerRate') {
                   qtResults[qtResults.size() - 1].quotecustRate__c = TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(child.getText()) * 100).setscale(2).toPlainString(), 3) + '%';
                   qtResults[qtResults.size() - 1].realQuotecustRate__c = TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(child.getText()) * 100).setscale(10).toPlainString(), 10) + '%';
                 }
               }
             } //END FOR LOOP FOR CqsData
             qtResults[qtResults.size() - 1].isVisible__c = (termRates.get(quoteTerm + '#' + qtType) != null && termRates.get(quoteTerm + '#' + qtType) != '0') ? true : false;
             if (ch.getName() == 'TermInMonths') {
               quoteTerm = String.valueOf(Integer.valueOf(ch.getText()));
               qtResults[qtResults.size() - 1].quoteTerm__c = quoteTerm;
             }
             if (ch.getName() == 'Fees') {
               qtResults[qtResults.size() - 1].nonFinanceableFees__c = String.valueOf(rqDtls.nonFinanceableFees);
               qtResults[qtResults.size() - 1].NonFinancedFee2__c = String.valueOf(rqDtls.NonFinancedFee2);
               qtResults[qtResults.size() - 1].NonFinancedTax1__c = String.valueOf(rqDtls.NonFinancedTax1);
               qtResults[qtResults.size() - 1].NonFinancedTax2__c = String.valueOf(rqDtls.NonFinancedTax2);
               qtResults[qtResults.size() - 1].nonFinanceableCosts__c = String.valueOf(rqDtls.nonFinanceableCosts);
               qtResults[qtResults.size() - 1].nonFinanceableFees__c = String.valueOf(rqDtls.nonFinanceableFees);
             }
             if (ch.getName() == 'Yields') { //INSIDE YIELDS NODE
               for (Dom.XMLNode yld: ch.getChildren()) {
                 if (yld.getAttributeValue('Name', null) == 'UK APR') { //CHECK IF UK APR
                   if (!String.isBlank(yld.getChildElement('NPT', null).getText()) && !yld.getChildElement('NPT', null).getText().startsWith('-')) {
                     Decimal ukApr = (Decimal.valueOf(yld.getChildElement('NPT', null).getText()) * 100).setScale(2, RoundingMode.HALF_UP);
                     if (usrCntry == 'FRANCE') {
                       if (qtType != 'Loan') {
                         qtResults[qtResults.size() - 1].quoteAPRUK__c = null;
                       } else {
                         qtResults[qtResults.size() - 1].quoteAPRUK__c = ukApr + '%';
                       }
                     } else {
                       qtResults[qtResults.size() - 1].quoteAPRUK__c = ukApr.setScale(1, RoundingMode.HALF_UP) + '%';
                     }
                   } else {
                     qtResults[qtResults.size() - 1].quoteAPRUK__c = '0%';
                   }
                 }
               }
             }
             if (ch.getName() == 'Results') { //INSIDE YIELDS NODE
               for (Dom.XMLNode child: ch.getChildElements()) {
                 if (child.getname() == 'FullTermRateAllIn') {
                   Decimal nar = (Decimal.valueOf(child.getText()) * 100).setScale(3, RoundingMode.HALF_UP);
                   qtResults[qtResults.size() - 1].quoteNominalAnnualRate__c = nar.setScale(2, RoundingMode.HALF_UP) + '%';
                 }
               }
             }
             if (ch.getName() == 'Subsidies') {
               Set <String> merchPrgrmsId1 = new Set <String> ();
               if (reqInternal != null && reqInternal.merchandisePrograms != null) {
                 for (TA_MerchandisePrograms__c m: reqInternal.merchandisePrograms) {
                   merchPrgrmsId1.add(m.gcssProgramCode__c);
                 }
               }
               TA_MerchandiseProgram__c t2 = new TA_MerchandiseProgram__c();
               if (merchPrgrmsId1.size() != 0) {
                 t2 = MerchandisePrgRec(merchPrgrmsId1);
               }
               Decimal totalFMPSbsdy = 0;
               Decimal dscnt = 0;
               for (Dom.XMLNode sbsdy: ch.getChildren()) {
                 if (sbsdy.getChildElement('CQSSubsidyData', null).getChildElement('ProgramName', null) == null || sbsdy.getChildElement('CQSSubsidyData', null).getChildElement('ProgramName', null).getText() == 'Dealer Subsidy') {
                   if (cstmrRateEdted == true) {
                     dscnt += Decimal.valueOf(sbsdy.getChildElement('CQSSubsidyData', null).getChildElement('DealerAmt', null).getText()).setScale(0, RoundingMode.HALF_UP);
                   } else {
                     dscnt += Decimal.valueOf(sbsdy.getChildElement('CQSSubsidyData', null).getChildElement('DealerAmt', null).getText()).setScale(0, RoundingMode.HALF_DOWN);
                   }
                   if (dealerDiscountEdted == true || cstmrRateEdted == true) //US15617 SP
                     qtResults[qtResults.size() - 1].QuoteDealerDiscount__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(dscnt));
                 } else {
                   totalFMPSbsdy += Decimal.valueOf(sbsdy.getChildElement('CQSSubsidyData', null).getChildElement('CFSCAmt', null).getText());
                 }
               }
               qtResults[qtResults.size() - 1].QuoteMerchandisingDiscount__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(totalFMPSbsdy));
               if ((reqInternal.isedited == null && t2.Variance_Type__c == 'Target Rate')) {
                 qtResults[qtResults.size() - 1].QuoteMerchandisingDiscount__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(dscnt));
                 qtResults[qtResults.size() - 1].QuoteDealerDiscount__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(totalFMPSbsdy));
               }
             }
             Decimal cTaxperc = 0;
             Decimal ttlValue = 0;
             Decimal pymnt = 0;
             if (ch.getName() == 'Rents') {
               for (Dom.XMLNode r: ch.getChildren()) {
                 for (Dom.XMLNode cs: r.getChildren()) {
                   if (cs.getName() == 'CashFlowSteps') {
                     for (Dom.XMLNode cp: cs.getChildren()) {
                       String tp = cp.getChildElement('FEType', null).getText();
                       String tpAmt = cp.getChildElement('Amount', null).getText();
                       if (tp == 'Balloon') {
                         ttlValue += Decimal.valueOf(tpAmt);
                         qtResults[qtResults.size() - 1].quoteBalloonPymnt__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(ttlValue.round(System.roundingMode.HALF_UP)));
                       } else if (tp == 'Residual') {
                         ttlValue += Decimal.valueOf(tpAmt);
                         qtResults[qtResults.size() - 1].quoteResidualVal__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(ttlValue.round(System.roundingMode.HALF_UP)));
                         qtResults[qtResults.size() - 1].quoteOptions__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(ttlValue.round(System.roundingMode.HALF_UP))); //Bug15063 by SP
                       } else if (tp == 'Option') {
                         ttlValue += Decimal.valueOf(tpAmt);
                         qtResults[qtResults.size() - 1].quoteOptions__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(ttlValue.round(System.roundingMode.HALF_UP)));
                       }
                     }
                   }
                   if (cs.getName() == 'StatisticalModePayment') {
                     pymnt += (Decimal.valueOf(cs.getText()));
                     pymnt = Decimal.valueOf(TA_Cls_GenericUtility.convertTwoDecimalPt(pymnt + ''));
                     qtResults[qtResults.size() - 1].quotePayment__c = pymnt + '';
                     if (qtResults[qtResults.size() - 1].quotePayment__c != null && Decimal.valueOf(qtResults[qtResults.size() - 1].quotePayment__c) < 0) {
                       qtResults[qtResults.size() - 1].quotePayment__c = '0';
                     }
                     if (ctaxQS.size() == 1 && ctaxQS[0].Default_Value__c != null) {
                       cTaxperc = Decimal.valueOf(ctaxQS[0].Default_Value__c.remove('%')) / 100;
                       Decimal downPay = convertPercTOAmt(rqDtls.downPayment, String.valueOf(totalPrice), '1');
                       Decimal cTaxCustomer = (totalPrice - convertPercTOAmt(rqDtls.tradeIn, String.valueOf(totalPrice), '1')) * cTaxperc;
                       if (qtType == 'Loan') {
                         qtResults[qtResults.size() - 1].payWithCtax__c = TA_Cls_GenericUtility.convertToHundred(TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(pymnt)));
                         if (downPay < cTaxCustomer) {
                           qtResults[qtResults.size() - 1].quotePayment__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(Decimal.valueOf(TA_Cls_GenericUtility.convertToHundred(String.valueOf(pymnt))) - (cTaxCustomer / Decimal.valueOf(quoteTerm))));
                         } else {
                           qtResults[qtResults.size() - 1].quotePayment__c = TA_Cls_GenericUtility.convertToHundred(TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(pymnt))); //TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf( Decimal.valueOf(TA_Cls_GenericUtility.convertToHundred(String.valueOf(pymnt)))- (cTaxCustomer/ Decimal.valueOf(quoteTerm)))) ;
                         }
                       }
                       if (qtType == 'FinanceLease') {
                         pymnt = Decimal.valueOf(TA_Cls_GenericUtility.convertToHundred(String.valueOf(pymnt)));
                         Decimal leaseCTax = pymnt + Decimal.valueOf(TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(pymnt * cTaxperc)));
                         qtResults[qtResults.size() - 1].payWithCtax__c = leaseCTax + '';
                         qtResults[qtResults.size() - 1].quotePayment__c = TA_Cls_GenericUtility.convertToHundred(pymnt + '');
                       }
                     }
                   }
                   if ((qtResults[qtResults.size() - 1].quotePayment__c != null && Decimal.valueOf(qtResults[qtResults.size() - 1].quotePayment__c) < 0) || stndrdRate == '0') {
                     qtResults[qtResults.size() - 1].quotePayment__c = '0';
                   }
                 }
               }
             }
             if (rqDtls.isEdited != true && residualRespMap.size() > 1) {
               Decimal value = 0;
               for (String prd: productMap) {
                 if (residualRespMap.get(prd + '#' + qtType + '#' + quoteTerm) != null) {
                   value = value + Decimal.valueOf(residualRespMap.get(prd + '#' + qtType + '#' + quoteTerm));
                 }
               }
               if (qtType == 'FinanceLease') {
                 qtResults[qtResults.size() - 1].quoteResidualVal__c = value + '';
                 qtResults[qtResults.size() - 1].quoteOptions__c = value + '';
               } else {
                 qtResults[qtResults.size() - 1].quoteResidualVal__c = value + '';
               }
             }
             if (rqDtls.isEdited == true && rqDtls.Option != '' &&rqDtls.Option != null) {
                 qtResults[qtResults.size() - 1].quoteOptions__c = rqDtls.Option;
             } else if (rqDtls.isEdited == true && rqDtls.ResidualValue != '' && rqDtls.ResidualValue != null) {
               qtResults[qtResults.size() - 1].quoteResidualVal__c = rqDtls.ResidualValue;
             }
             if ((qtResults[qtResults.size() - 1].quotePayment__c != null &&Decimal.valueOf(qtResults[qtResults.size() - 1].quotePayment__c) < 0) || stndrdRate == '0') {
               qtResults[qtResults.size() - 1].quotePayment__c = '0';
             }
             List < Integer > termList = new List < Integer > ();
             for (String term: termsInMnths) {
               termList.add(Integer.valueOf(term));
             }
             termList.sort();
             Integer maxterm = termList.get(termList.size() - 1);
             if (qtType == 'FinanceLease' && quoteTerm == maxterm + '') {
               defaultNetFinancedAmtLease = netFinancedAmt;
             }
             if (qtType == 'Loan' && quoteTerm == maxterm + '') {
               defaultNetFinancedAmtLoan = netFinancedAmt;
             }
           } //END OF FOR LOOP FOR TRANSACTION CHILDREN
         } //END FOR TRANSACTION
       }
       for (Integer i = 0; i < qtResults.size(); i++) {
         qtResults[i].QuoteNetFinancedAmountLoan__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(defaultNetFinancedAmtLoan));
         qtResults[i].QuoteNetFinancedAmountLease__c = TA_Cls_GenericUtility.convertTwoDecimalPt(String.valueOf(defaultNetFinancedAmtLease));
       }
       System.debug('##@@@@@@@##' + qtResults);
       return qtResults;
     }
     
    private static void getMerchProgramsDetails(TA_Cls_Web_calculateQuote.Request reqst) {
        Set<String> merchPrgrmsId = new Set<String>();
        for (TA_Products__c eq : reqst.products) {
            totalPrice += eq.quantity__c * eq.salePrice__c;
            if (reqst.merchandisePrograms != null) {
                for (TA_MerchandisePrograms__c m : reqst.merchandisePrograms) {
                    merchPrgrmsId.add(m.gcssProgramCode__c);
                }
            }
        }
        merchPrgrmsMap= MerchandisePrg(merchPrgrmsId);
    }
    
    private static String getTermRate(String term, String type) {
        return termRates.get(term + '#' + type) != null ? termRates.get(term + '#' + type) : '0';
    }
    
    public static Decimal convertPercTOAmt(String rawAmount, String salePrice, String quantity) {
        Decimal returnValue = 0;
        if (rawAmount != null) {
            Decimal assetPrice = Decimal.valueOf(salePrice) * Decimal.valueOf(quantity);
            if (rawAmount.contains('%')) {
                returnValue = ((Decimal.valueOf(rawAmount.remove('%')) / 100) * assetPrice);
            } else if (!rawAmount.contains('%') && Decimal.valueOf(rawAmount) > assetPrice) {
                returnValue = (assetPrice);
            } else if (!rawAmount.contains('%') && Decimal.valueOf(rawAmount) <= assetPrice) {
                Decimal prcnt = (assetPrice / totalPrice);
                returnValue = Decimal.valueOf(rawAmount) * prcnt;
            }
        }
        return returnValue.setScale(2);
    }
    
    public static  List<TA_QuoteSetting__c> getCTaxQS(String usrCntry)
    {
        return [ SELECT id,Default_Value__c FROM TA_QuoteSetting__c WHERE Country_Field__r.Name=:usrCntry AND Database_Field__c='JPCTaxAmount' LIMIT 1 ];
    }
    
    public static List<TA_Quotesetting_Config__c> getQSConfig(Id qsid)
    {
        List<TA_Quotesetting_Config__c> conf=[ SELECT id,Max_Downpay__c,Financial_Products__c,quotecurrency__c,DefaultSetting__c,Rate__c,Min_Downpay__c,MaxTerm__c FROM TA_Quotesetting_Config__c WHERE Quotesetting__c=:qsid ];  
        return conf;
    }   	 
    public static  Map<Id, TA_QuoteSetting__c> getQuoteSetting(String usrCntry){
        return new Map<Id,TA_QuoteSetting__c>([SELECT id,term__c,rate__c,Min_Term__c,Max_Term__c,Partnership_Level__c,RecordType.DeveloperName,Database_Field__c,Default_Value__c,Equipment_Quote_Type__c,English_Field_Name__c FROM TA_QuoteSetting__c WHERE Country_Field__r.Name=:usrCntry AND (RecordType.DeveloperName='TA_RT_Term_Rate_Record_Type' OR Database_Field__c='Term' OR Database_Field__c='PartnershipLevel' OR RecordType.DeveloperName='TA_RT_Quote_Result_Record_Type' OR RecordType.DeveloperName='TA_RT_Financial_Product_Record_Type')]);
    }
    public static Map<Id, TA_QuoteSetting__c> nonFinanceFeeMap(String usrCntry){
        return new Map<Id,TA_QuoteSetting__c>([ SELECT id,Default_Value__c,modifier__c,Database_Field__c,IncludeinAPRcalculation__c,Include_in_Payment__c FROM TA_QuoteSetting__c WHERE Country_Field__r.Name=:usrCntry AND(Database_Field__c IN('QuoteOptions','QuoteResidualValue','JPCTaxAmount','NonFinanceableFees','NonFinanceableCosts','NonFinancedTax1','NonFinancedTax2','NonFinancedFee2','TermSpecificCharges'))]); 
    }
    
    public static String PaymentFreqCalculation(String paymentFrequencyInput){
        String paymentFreq = paymentFrequencyInput, queryPeriod = '%' + paymentFreq + '%';
        TA_QuoteTranslation__c[] finQuoteTranslationList=[ SELECT id,QuoteSetting__c,Translated_Choices__c FROM TA_QuoteTranslation__c WHERE English_Field_Name__c='Payment Frequency' AND Translated_Choices__c LIKE :queryPeriod ];            
        if (finQuoteTranslationList.size() > 0) {
            Integer listIndex = 0;
            List<String> translatedList = finQuoteTranslationList[0].Translated_Choices__c.split(',');
            for (Integer ind = 0; ind < translatedList.size(); ind++) {
                if (paymentFreq == translatedList.get(ind)) {
                    listIndex = ind;
                }
            }
            TA_QuoteSetting__c TA_QuoteSetting=[ SELECT id,Choices__c FROM TA_QuoteSetting__c WHERE id=:finQuoteTranslationList[0].QuoteSetting__c LIMIT 1 ];
            List<String> orginalArr = TA_QuoteSetting.Choices__c.split(',');
            paymentFreq = orginalArr.get(listIndex);
        }
        return paymentFreq;
    }
    
    public static Map<String, String> skipPayment(){
        Map<String,String> skipPaymentTranslateMap = new Map<String,String>();
        TA_QuoteTranslation__c[] SkipPaymentTranslationList=[ SELECT id,QuoteSetting__c,Translated_Choices__c FROM TA_QuoteTranslation__c WHERE English_Field_Name__c=:System.label.MQA_SkipPaymentTranslation];
        if (SkipPaymentTranslationList.size() > 0) {
            TA_QuoteSetting__c TA_QuoteSetting=[ SELECT id,Choices__c FROM TA_QuoteSetting__c WHERE id=:SkipPaymentTranslationList[0].QuoteSetting__c LIMIT 1 ];
            List<String> orginalArr = TA_QuoteSetting.Choices__c.split(',');
            for(TA_QuoteTranslation__c SkipPaymentTranslation : SkipPaymentTranslationList){
                List<String> translatedList = SkipPaymentTranslation.Translated_Choices__c.split(',');
                for (Integer ind = 0; ind < translatedList.size(); ind++) {
                    skipPaymentTranslateMap.put(translatedList.get(ind),orginalArr.get(ind));
                }
            }
        }
        return skipPaymentTranslateMap;
    }
    
    public static TA_MerchandiseProgram__c MerchandisePrgRec(Set<String> merchPrgrmsId1){
    TA_MerchandiseProgram__c mprg = new TA_MerchandiseProgram__c();
    List<TA_MerchandiseProgram__c> mp = [SELECT id,Name,Variance_Type__c,GCS_Program_Code__c,GCSS_Program_Code__c FROM TA_MerchandiseProgram__c WHERE Id IN :merchPrgrmsId1 OR GCSS_Program_Code__c IN :merchPrgrmsId1 LIMIT 1];
	if (mp.size() > 0) {
    	mprg = mp[0];
	}
        return mprg;
    } 
    
    public static Map<String, TA_MerchandiseProgram__c> MerchandisePrg(Set<String> merchPrgrmsId){
        Map<String, TA_MerchandiseProgram__c> merchPrgrmsMap = new Map<String, TA_MerchandiseProgram__c>();
        for (TA_MerchandiseProgram__c mprgrm : [SELECT Id,Name,GCSS_Program_Code__c,Description__c,User__c,VarianceAmount__c,VariancePercent__c,Variance_Type__c,Rounding_Type__c,Round_To__c,(SELECT Id,Merchandise_Program__r.name,Merchandise_Program__r.Variance_Type__c,Merchandise_Program__r.User__c,Max_Term__c,Min_Term__c,Currency__c,Max_Down_Payment__c,Merchandise_Program__c,Min_Down_Payment__c,Risk_Rating__c,Variance_Amount_or_Rate__c,Financial_Products__c FROM Merchandise_Settings__r)FROM TA_MerchandiseProgram__c WHERE GCSS_Program_Code__c IN :merchPrgrmsId]) {
            merchPrgrmsMap.put(mprgrm.GCSS_Program_Code__c, mprgrm);
        }
        return merchPrgrmsMap;      
    }
    
    private without sharing class UtilClassRecord
    {
       private Map<String, String> getTransactionStateMap(String Qtype) {
            Map<String, String> trnsctStateMapRec = new Map<String, String>();
            Map<Id, IST__SuperTRUMP_Template__c> mapSuperTrmpTemplate;
            if(Qtype == 'All')
            {
                mapSuperTrmpTemplate=new Map<Id,IST__SuperTRUMP_Template__c>([ SELECT Id,Name FROM IST__SuperTRUMP_Template__c WHERE isActive__c=TRUE ]);
            }
            else
            {
               mapSuperTrmpTemplate=new Map<Id,IST__SuperTRUMP_Template__c>([ SELECT Id,Name FROM IST__SuperTRUMP_Template__c WHERE isActive__c=TRUE AND Name=:Qtype ]);
            }
            Boolean qqCV =true;
            GC_CVA_Feature_Active__c qqCVs = GC_CVA_Feature_Active__c.getValues('QQ_ContentVersion');
			qqCV = qqCVs.Active__c;
            if(qqCV){
                 try{
                    /* replacing Attachment object with ContentVersion */
                    List<ContentDocumentLink> conDocID =[SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE 
                                                         LinkedEntityId IN :mapSuperTrmpTemplate.keyset() ];
                    Set<Id> conIDSet  = new Set<Id>();
                    for(ContentDocumentLink cdID:conDocID)
                    {
                        conIDSet.add(cdID.ContentDocumentId);
                    } 
                    List<ContentVersion> cv=[select id,title,ContentDocumentId,versiondata from Contentversion where 
                                             ContentDocumentId in :conIDSet];
                    for(ContentVersion cvRec:cv)
                    {
                        trnsctStateMapRec.put(cvRec.title, EncodingUtil.base64Encode(cvRec.VersionData));
                    } 
                }
                catch(Exception e)
                {
                    system.debug('Check the files uploaded in the template'+e);
                }
            }
            else
            { 
                Map<Id,Attachment> attchmentMap=new Map<Id,Attachment>([ SELECT Id,Name,Body,ParentId FROM Attachment WHERE ParentId IN :mapSuperTrmpTemplate.keyset()]);
                for (Attachment a : attchmentMap.values()) {
                     trnsctStateMapRec.put(mapSuperTrmpTemplate.get(a.ParentId).Name, EncodingUtil.base64Encode(a.Body));
                }
            }
            return trnsctStateMapRec;
        } 
    }    
}