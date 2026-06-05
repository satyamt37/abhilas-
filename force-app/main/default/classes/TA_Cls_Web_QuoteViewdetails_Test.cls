@IsTest//(SeeAllData=true)
public class TA_Cls_Web_QuoteViewdetails_Test{    
    static Opportunity opp;
    static{
        insertData();
    }
    
    
    static void insertData(){
        
        //insert Account record
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Account_Country__c = 'US';            
        acc.CurrencyIsoCode='USD';    
        acc.Contact_Email__c='test@abc.com';    
        acc.phone='9999966666'; 
        acc.RecordTypeId = TA_Cls_GenericUtility.getRTypesBySobjName('Account').get('Prospect_Account_Type');
        insert acc; 
        
        //insert opportunity record 
        opp = new Opportunity();
        opp.AccountId = acc.id;
        opp.Name ='Test opp';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.Today()+60;
        opp.Description ='mobile Quote';
        opp.Dealer_Notes__c = 'Dealer notes';
        opp.Amount=10000;
        //opp.CurrencyIsoCode='USD';
        opp.NonFinancedTax1__c='0';
        opp.NonFinancedTax2__c='0';
        opp.NonFinancedFee2__c='0';
        opp.Dealer_specific_Additional_Fees__c='0';
        opp.Dealer_specific_Additional_Costs__c='0';
        opp.Dealer_specific_NonFinanceable_fees__c='0';
        opp.Dealer_specific_NonFinanceable_Costs__c='0';
        opp.Tax_1__c = '10';
        opp.Tax_2__c = '10';
        opp.Tax_3__c = '10';
        opp.EPP_ESC__c = '100';
        opp.Additional_Costs__c =  '10';
        opp.Down_Payment__c = '10%';
        opp.Additional_Fee__c = '10';
        opp.Payment_Frequency__c = 'Monthly';
        opp.Grace_Period__c = '20';
        opp.Risk_Rating__c = 'Gold';
        opp.Trade_In__c = '123';
        opp.Trade_In_Payoff__c = '343';
        opp.Physical_Damage_Insurance__c = '123';
        opp.Non_Financeable_Fees__c = '123';
        opp.Skip_Months_Payment__c = 'January';
        opp.Skip_Months_Payment_Interest_Only__c = 'January';
        opp.Non_Financeable_Costs__c = '45';
        opp.Dealer_Specific_Tax1__c = '45';
        opp.Dealer_Specific_Tax2__c = '45';
        opp.Dealer_Specific_Tax3__c = '45';
        opp.Quote_Letter_Language__c = 'en_US';
        opp.Pricebook2Id = Test.getStandardPricebookId(); 
        opp.CurrencyISOCode ='USD';  
        insert opp;
        
         //Insert Product
        Product2 prod= new Product2();                 
        prod.Name = '320E';                  
        prod.ProductCode='424D';                 
        prod.Family='BACKHOE LOADERS'; 
        prod.Description = 'test';
        prod.Product_Division_Code__c = '4342';  
        prod.IsActive = true;
        prod.Residual_Forty_Eight__c=Null;
        prod.Residual_Sixty__c=Null;
        prod.Residual_Thirty_Six__c=null;
        prod.Residual_Twelve__c=null;
        prod.Residual_Twenty_Four__c=null;
        prod.PRODUCT_EXT_ID__c = '1234';
        insert prod; 
        PriceBook2  priceB= new PriceBook2();
        priceB.Name='testPrice';
        priceB.isActive = true; 
        insert priceB;
        PriceBookEntry priceBE= new PricebookEntry(Pricebook2Id = Test.getStandardPricebookId(), 
                                                   Product2Id = prod.Id, UnitPrice = 10000, 
                                IsActive = true, UseStandardPrice = false,CurrencyISOCode='USD');
        insert priceBE; 
        //Insert OPP line Item
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =opp.ID;
        System.debug('Opp Id for Unit Test 1 '+   opl.OpportunityId);
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        
        opl.UnitPrice=1000;
        System.debug('OPL for unit test 1 '+ opl);
        Insert opl;
        
        
        IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        pq.put(opportunityField, opp.Id);
        //pq.Opportunity__c = opp.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c=3.032;
        pq.IST__Payment_Timing__c='20';
        //pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c=20;
        pq.Total_Interest_Paid__c=100;
        pq.IST_Option__c='50';
        pq.IST__Residual__c=100;
        pq.Selected_Email_Quote__c=True;
        pq.CurrencyISOCode = 'USD';
        
        
        //pq.IST__Payment_Timing__c='Arrears';
        insert pq;
        
        //Insert country record  
        TA_Country__c country = new TA_Country__c();
        country.Name = 'US';
        country.Country_Terms_Conditions__c='Test Terms and Conditions';
        country.Country_code__c = 'US';
        country.No_of_decimals__c='0';
        insert country; 
        // Creating TA_LanguageCode__c
        TA_LanguageCode__c lCode = new TA_LanguageCode__c();
        lCode.Name='en_US';
        lCode.Language__c='English';
        Insert lCode;
        
        //Insert Currency Symbol
        TA_CurrencyISOandSymbol__c CurCode = new TA_CurrencyISOandSymbol__c();
        CurCode.Name='USD';
        CurCode.Symbol__c='$';
        Insert CurCode;
        
        
        TA_CurrencyISOandSymbol__c CurCode1 = new TA_CurrencyISOandSymbol__c();
        CurCode1.Name='JPY';
        CurCode1.Symbol__c='¥';
        Insert CurCode1;
        
        //Insert language
        TA_LanguageCode__c langCode = new TA_LanguageCode__c();
        langCode.Name = 'en';
        langCode.language__c = 'English';
        //insert langCode;
        
       
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');  
        List<TA_QuoteSetting__c> listQtS = new List<TA_QuoteSetting__c>(); 
        
        //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
        TA_QuoteSetting__c DownPaymentSetting = new TA_QuoteSetting__c();
        DownPaymentSetting.RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type');
        DownPaymentSetting.Database_Field__c = 'DownPayment';
        DownPaymentSetting.English_field_Name__c = 'Down Payment';
        DownPaymentSetting.Field_Type__c = 'Free Form-Amount';
        DownPaymentSetting.Default_value__c = '12';
        DownPaymentSetting.Country_Field__c = country.id;
        DownPaymentSetting.Show_in_Quote_Letter__c = true; 
        listQtS.add(DownPaymentSetting);
        //Rounding type settings
        TA_QuoteSetting__c roundingSetting = new TA_QuoteSetting__c();
        roundingSetting.Database_Field__c='CurrencyFormat';
        roundingSetting.TA_Rounding_Type__c='Round Up';
        roundingSetting.TA_Round_To__c='1000';
        roundingSetting.Country_Field__c = country.id;
        roundingSetting.Show_in_Quote_Letter__c = true; 
        roundingSetting.Choices__c = '{0, number, ¥ ###,###}'; 
        listQtS.add(roundingSetting);
        TA_QuoteSetting__c DateFormatSetting = new TA_QuoteSetting__c();
        DateFormatSetting.Database_Field__c='DateFormat';
        DateFormatSetting.English_field_Name__c ='Date Format';
        DateFormatSetting.Field_Type__c='Other';
        DateFormatSetting.Choices__c='MM/dd/yyyy';
        DateFormatSetting.Country_Field__c = country.id;
        DateFormatSetting.Show_in_Quote_Letter__c = true;  
        listQtS.add(DateFormatSetting);
        
        TA_QuoteSetting__c HeaderDescriptionSetting = new TA_QuoteSetting__c();
        HeaderDescriptionSetting .Database_Field__c='HeaderDescription ';
        HeaderDescriptionSetting .English_field_Name__c ='HeaderDescription';
        HeaderDescriptionSetting .Field_Type__c='Other';
        HeaderDescriptionSetting .Country_Field__c = country.id;
        HeaderDescriptionSetting .Show_in_Quote_Letter__c = true;  
        listQtS.add(HeaderDescriptionSetting );
        
        TA_QuoteSetting__c TermsAndConditionSetting = new TA_QuoteSetting__c();
        TermsAndConditionSetting .Database_Field__c='TermsAndCondition';
        TermsAndConditionSetting .English_field_Name__c ='TermsAndConditionSetting';
        TermsAndConditionSetting .Field_Type__c='Other';
        TermsAndConditionSetting .Country_Field__c = country.id;
        TermsAndConditionSetting .Show_in_Quote_Letter__c = true;  
        listQtS.add(TermsAndConditionSetting );
        
        TA_QuoteSetting__c FinanceAmountSectionSetting = new TA_QuoteSetting__c();
        FinanceAmountSectionSetting.Database_Field__c='FinanceAmountSection';
        FinanceAmountSectionSetting.English_field_Name__c ='FinanceAmountSection';
        FinanceAmountSectionSetting.Country_Field__c = country.id;
        FinanceAmountSectionSetting.Show_in_Quote_Letter__c = true;  
        listQtS.add(FinanceAmountSectionSetting);
        
        TA_QuoteSetting__c CatLogoSetting = new TA_QuoteSetting__c();
        CatLogoSetting.Database_Field__c='CatLogo';
        CatLogoSetting.English_field_Name__c ='CatLogo';
        CatLogoSetting.Country_Field__c = country.id;
        CatLogoSetting.Show_in_Quote_Letter__c = true;  
        listQtS.add(CatLogoSetting);
        
        TA_QuoteSetting__c fld1 = new TA_QuoteSetting__c();
        fld1.Database_Field__c='DateFormat';
        fld1.English_field_Name__c ='Date Format';
        fld1.Show_in_Quote_Letter__c = true;
        fld1.Country_Field__c = country.id;
        listQtS.add(fld1);
        
        ///
        TA_QuoteSetting__c fld2 = new TA_QuoteSetting__c();
        fld2.Database_Field__c='QuotePayment';
        fld2.English_field_Name__c ='Quote Payment';
        fld2.Show_in_Quote_Letter__c = true;
        fld2.Country_Field__c = country.id;
        listQtS.add(fld2);
        ///////
        TA_QuoteSetting__c fld3 = new TA_QuoteSetting__c();
        fld3.Database_Field__c='QuoteNetFinancedAmount';
        fld3.English_field_Name__c ='QuoteNetFinancedAmount';
        fld3.Show_in_Quote_Letter__c = true;
        fld3.Country_Field__c = country.id;
        listQtS.add(fld3);
        /////
        TA_QuoteSetting__c fld4 = new TA_QuoteSetting__c();
        fld4.Database_Field__c='QuoteCustomerRate';
        fld4.English_field_Name__c ='QuoteCustomerRate';
        fld4.Show_in_Quote_Letter__c = true; 
        fld4.Country_Field__c = country.id;
        listQtS.add(fld4);
        ////
        TA_QuoteSetting__c fld5 = new TA_QuoteSetting__c();
        fld5.Database_Field__c='MonthlyPaymentResult';
        fld5.English_field_Name__c ='MonthlyPaymentResult';
        fld5.Show_in_Quote_Letter__c = true;
        fld5.Country_Field__c = country.id;
        listQtS.add(fld5);
        /////
        TA_QuoteSetting__c fld6 = new TA_QuoteSetting__c();
        fld6.Database_Field__c='QuoteName';
        fld6.English_field_Name__c ='QuoteName';
        fld6.Show_in_Quote_Letter__c = true;
        fld6.Country_Field__c = country.id;
        listQtS.add(fld6);
        ////
        TA_QuoteSetting__c fld7 = new TA_QuoteSetting__c();
        fld7.Database_Field__c='QuoteMerchandisingDiscount';
        fld7.English_field_Name__c ='QuoteMerchandisingDiscount';
        fld7.Show_in_Quote_Letter__c = true; 
        fld7.Country_Field__c = country.id;
        listQtS.add(fld7);
        /////
        TA_QuoteSetting__c fld8 = new TA_QuoteSetting__c();
        fld8.Database_Field__c='QuoteTotalInterestPaid';
        fld8.English_field_Name__c ='QuoteTotalInterestPaid';
        fld8.Show_in_Quote_Letter__c = true; 
        fld8.Country_Field__c = country.id;
        listQtS.add(fld8);
        ////
        TA_QuoteSetting__c fld9 = new TA_QuoteSetting__c();
        fld9.Database_Field__c='QuoteWeeklyPayment';
        fld9.English_field_Name__c ='QuoteWeeklyPayment';
        fld9.Show_in_Quote_Letter__c = true; 
        fld9.Country_Field__c = country.id;
        listQtS.add(fld9);
        /////
        TA_QuoteSetting__c fld10 = new TA_QuoteSetting__c();
        fld10.Database_Field__c='QuoteHourlyPayment';
        fld10.English_field_Name__c ='QuoteHourlyPayment';
        fld10.Show_in_Quote_Letter__c = true; 
        fld10.Country_Field__c = country.id;
        listQtS.add(fld10);
        ////
        TA_QuoteSetting__c fld11 = new TA_QuoteSetting__c();
        fld11.Database_Field__c='QuoteDealerDiscount';
        fld11.English_field_Name__c ='QuoteDealerDiscount';
        fld11.Show_in_Quote_Letter__c = true; 
        fld11.Country_Field__c = country.id;
        listQtS.add(fld11);
        ////
        TA_QuoteSetting__c fld12 = new TA_QuoteSetting__c();
        fld12.Database_Field__c='QuoteStandardRate';
        fld12.English_field_Name__c ='QuoteStandardRate';
        fld12.Show_in_Quote_Letter__c = true; 
        fld12.Country_Field__c = country.id;
        listQtS.add(fld12);
        ///
        TA_QuoteSetting__c fld13 = new TA_QuoteSetting__c();
        fld13.Database_Field__c='QuoteCISOverPaymentRate';
        fld13.English_field_Name__c ='QuoteCISOverPaymentRate';
        fld13.Show_in_Quote_Letter__c = true; 
        fld13.Country_Field__c = country.id;
        listQtS.add(fld13);
        ///
        TA_QuoteSetting__c fld14 = new TA_QuoteSetting__c();
        fld14.Database_Field__c='QuoteMiddleEastRate';
        fld14.English_field_Name__c ='QuoteMiddleEastRate';
        fld14.Show_in_Quote_Letter__c = true; 
        fld14.Country_Field__c = country.id;
        listQtS.add(fld14);
        ///
        TA_QuoteSetting__c fld15 = new TA_QuoteSetting__c();
        fld15.Database_Field__c='QuoteMiddleEastReducingRate';
        fld15.English_field_Name__c ='QuoteMiddleEastReducingRate';
        fld15.Show_in_Quote_Letter__c = true; 
        fld15.Country_Field__c = country.id;
        listQtS.add(fld15);
        ///
        TA_QuoteSetting__c fld16 = new TA_QuoteSetting__c();
        fld16.Database_Field__c='QuoteAnnualFlatRate';
        fld16.English_field_Name__c ='QuoteAnnualFlatRate';
        fld16.Show_in_Quote_Letter__c = true; 
        fld16.Country_Field__c = country.id;
        listQtS.add(fld16);
        TA_QuoteSetting__c fld17 = new TA_QuoteSetting__c();
        fld17.Database_Field__c='AdditionalFees';
        fld17.English_field_Name__c ='Miscellaneous Fees';
        fld17.Show_in_Quote_Letter__c = true; 
        fld17.Country_Field__c = country.id;
        listQtS.add(fld17);
        TA_QuoteSetting__c fld18 = new TA_QuoteSetting__c();
        fld18.Database_Field__c='EPP_ECS';
        fld18.English_field_Name__c ='EPP_ECS';
        fld18.Show_in_Quote_Letter__c = true; 
        fld18.Country_Field__c = country.id;
        listQtS.add(fld18);
        TA_QuoteSetting__c fld19 = new TA_QuoteSetting__c();
        fld19.Database_Field__c='NonFinanceableCosts';
        fld19.English_field_Name__c ='NonFinanceableCosts';
        fld19.Show_in_Quote_Letter__c = true; 
        fld19.Country_Field__c = country.id;
        listQtS.add(fld19);
        
        TA_QuoteSetting__c fld20 = new TA_QuoteSetting__c();
        fld20.Database_Field__c='EmailNote';
        fld20.English_field_Name__c ='EmailNote';
        fld20.Show_in_Quote_Letter__c = true; 
        fld20.EMailDescription__c='Test Email Description';
        fld20.Country_Field__c = country.id;
        listQtS.add(fld20);
        
        TA_QuoteSetting__c fld21 = new TA_QuoteSetting__c();
        fld21.Database_Field__c='EmailHeader';
        fld21.English_field_Name__c ='EmailHeader';
        fld21.Show_in_Quote_Letter__c = true; 
        fld21.EMailDescription__c='Test EmailHeader ';
        fld21.Country_Field__c = country.id;
        listQtS.add(fld21);
        
        TA_QuoteSetting__c fld22 = new TA_QuoteSetting__c();
        fld22.Database_Field__c='AddressInEmail';
        fld22.English_field_Name__c ='AddressInEmail';
        fld22.Show_in_Quote_Letter__c = true; 
        fld22.EMailDescription__c='Test Address In Email';
        fld22.Show_Signature_Block__c=true;
        fld22.Country_Field__c = country.id;
        listQtS.add(fld22);
        
        TA_QuoteSetting__c fld23 = new TA_QuoteSetting__c();
        fld23.Database_Field__c='AdditionalCosts';
        fld23.English_field_Name__c ='AdditionalCosts';
        fld23.Show_in_Quote_Letter__c = true; 
        fld23.Country_Field__c = country.id;
        listQtS.add(fld23);
        
        TA_QuoteSetting__c fld24 = new TA_QuoteSetting__c();
        fld24.Database_Field__c='NonFinanceableFees';
        fld24.English_field_Name__c ='NonFinanceableFees';
        fld24.Show_in_Quote_Letter__c = true; 
        fld24.Country_Field__c = country.id;
        listQtS.add(fld24);
        
        TA_QuoteSetting__c fld25 = new TA_QuoteSetting__c();
        fld25.Database_Field__c='Tax1';
        fld25.English_field_Name__c ='Taxes';
        fld25.Show_in_Quote_Letter__c = true; 
        fld25.Country_Field__c = country.id;
        listQtS.add(fld25);
        TA_QuoteSetting__c fld26 = new TA_QuoteSetting__c();
        fld26.Database_Field__c='Tax2';
        fld26.English_field_Name__c ='Tax2';
        fld26.Show_in_Quote_Letter__c = true; 
        fld26.Country_Field__c = country.id;
        listQtS.add(fld26);
        TA_QuoteSetting__c fld27 = new TA_QuoteSetting__c();
        fld27.Database_Field__c='TradeIn';
        fld27.English_field_Name__c ='TradeIn';
        fld27.Show_in_Quote_Letter__c = true; 
        fld27.Country_Field__c = country.id;
        listQtS.add(fld27);
        TA_QuoteSetting__c fld28 = new TA_QuoteSetting__c();
        fld28.Database_Field__c='TradeInPayoff';
        fld28.English_field_Name__c ='TradeInPayoff';
        fld28.Show_in_Quote_Letter__c = true; 
        fld28.Country_Field__c = country.id;
        listQtS.add(fld28);
         TA_QuoteSetting__c fld29 = new TA_QuoteSetting__c();
        fld29.Database_Field__c='PhysicalDamageInsurance';
        fld29.English_field_Name__c ='Physical Damage Insurance';
        fld29.Show_in_Quote_Letter__c = true; 
        fld29.Field_Type__c='Free Form - Amount or Percent';
        fld29.Country_Field__c = country.id;
        listQtS.add(fld29);
         TA_QuoteSetting__c fld30 = new TA_QuoteSetting__c();
        fld30.Database_Field__c='Tax3';
        fld30.English_field_Name__c ='Tax3';
        fld30.Show_in_Quote_Letter__c = true; 
        fld30.Country_Field__c = country.id;
        listQtS.add(fld30);
         TA_QuoteSetting__c fld40 = new TA_QuoteSetting__c();
        fld40.Database_Field__c='QuoteType';
        fld40.English_field_Name__c ='QuoteType';
        fld40.Show_in_Quote_Letter__c = true;
        fld40.Country_Field__c = country.id;
        listQtS.add(fld40);
        
                 TA_QuoteSetting__c fld31 = new TA_QuoteSetting__c();
        fld31.Database_Field__c='DealerSpecificTax1';
        fld31.English_field_Name__c ='Dealer Specific Tax2';
        fld31.Show_in_Quote_Letter__c = true; 
        fld31.Field_Type__c='Free Form - Amount';
        fld31.Default_Value__c='234';
        fld31.Country_Field__c = country.id;
        listQtS.add(fld31);
                 TA_QuoteSetting__c fld32 = new TA_QuoteSetting__c();
        fld32.Database_Field__c='DealerSpecificTax2';
        fld32.English_field_Name__c ='Tax 2';
        fld32.Show_in_Quote_Letter__c =true; 
        fld32.Choices__c='10';
        fld32.Field_Type__c='Free Form - Amount';
        fld32.Default_Value__c='1717';
        fld32.Country_Field__c = country.id;
        listQtS.add(fld32);
                 TA_QuoteSetting__c fld33 = new TA_QuoteSetting__c();
        fld33.Database_Field__c='DealerSpecificTax3';
        fld33.English_field_Name__c ='Dealer Specific Tax 3';
        fld33.Show_in_Quote_Letter__c = true; 
        fld33.Field_Type__c='Free Form - Amount';
        fld33.Default_Value__c='12';
        fld33.Country_Field__c = country.id;
        listQtS.add(fld33);
             TA_QuoteSetting__c fld34 = new TA_QuoteSetting__c();
        fld34.Database_Field__c='DealerSpecificAdditionalFees';
        fld34.English_field_Name__c ='Additional Dealer Fees';
        fld34.Show_in_Quote_Letter__c = true; 
        fld34.Field_Type__c='Free Form - Amount';
        fld34.Default_Value__c='999';
        fld34.Country_Field__c = country.id;
        listQtS.add(fld34);
             TA_QuoteSetting__c fld35 = new TA_QuoteSetting__c();
        fld35.Database_Field__c='DealerSpecificAdditionalCosts';
        fld35.English_field_Name__c ='Dealer Additional Costs';
        fld35.Show_in_Quote_Letter__c = true; 
        fld35.Field_Type__c='Free Form - Amount';
        fld35.Default_Value__c='12345';
        fld35.Country_Field__c = country.id;
        listQtS.add(fld35);
         TA_QuoteSetting__c fld36 = new TA_QuoteSetting__c();
        fld36.Database_Field__c='DealerSpecificNonFinanceableCosts';
        fld36.English_field_Name__c ='Dealer Non Financeable Costs';
        fld36.Show_in_Quote_Letter__c = true; 
        fld36.Field_Type__c='Free Form - Amount or Percent';
        fld36.Default_Value__c='700';
        fld36.Country_Field__c = country.id;
        listQtS.add(fld36);
        TA_QuoteSetting__c fld37 = new TA_QuoteSetting__c();
        fld37.Database_Field__c='DealerSpecificNonFinanceableFees';
        fld37.English_field_Name__c ='Dealer NonFinanceableFees';
        fld37.Show_in_Quote_Letter__c = true; 
        fld37.Field_Type__c='Free Form - Percent';
        fld37.Default_Value__c='123';
        fld37.Country_Field__c = country.id;
        listQtS.add(fld37);
         TA_QuoteSetting__c fld38 = new TA_QuoteSetting__c();
        fld38.Database_Field__c='QuoteBalloonPayment';
        fld38.English_field_Name__c ='QuoteBalloonPayment';
        fld38.Show_in_Quote_Letter__c = true; 
        fld38.Country_Field__c = country.id;
        listQtS.add(fld38);
         TA_QuoteSetting__c fld39 = new TA_QuoteSetting__c();
        fld39.Database_Field__c='QuoteResidualValue';
        fld39.English_field_Name__c ='QuoteResidualValue';
        fld39.Show_in_Quote_Letter__c = true; 
        fld39.Country_Field__c = country.id;
        listQtS.add(fld39);
         
        
        Insert listQtS; 
        //Creating quote translations
        //
        List<TA_QuoteTranslation__c> qtList = new List<TA_QuoteTranslation__c>();
        for(TA_QuoteSetting__c t: listQtS ){
            TA_QuoteTranslation__c qt1 = new TA_QuoteTranslation__c();
            qt1.Language__c='English';
            qt1.Translated_Value__c= t.Database_Field__c+'(Translated)';
            qt1.English_Field_Name__c=t.Database_Field__c;
            qt1.QuoteSetting__c=t.id; 
            qtList.add(qt1); 
        }
                
        Insert qtList;
        
    }
    
    static testMethod void quoteDetails_UT(){  
   
        TA_Cls_Web_QuoteViewdetails vquotehandler = new TA_Cls_Web_QuoteViewdetails();
        
        List<TA_Cls_Web_QuoteViewdetails.request> quoterequest = new List<TA_Cls_Web_QuoteViewdetails.Request>();
        
        Opportunity quoterequest1 = [SELECT id FROM Opportunity LIMIT 1];
        System.debug('quoterequest' + quoterequest1);         
        
        TA_Cls_Web_QuoteViewdetails.Request request = new TA_Cls_Web_QuoteViewdetails.Request();
        request.oppId = quoterequest1.id; 
        
        quoterequest.add(request);
        
       // quoterequest.oppId = opp.id;
        List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesdetails = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        TA_Cls_Web_QuoteViewdetails.updateTransactionId(quoterequest);
    } 
    
     static testMethod void quoteDetails_withno_Opp_UT(){  
   
        TA_Cls_Web_QuoteViewdetails vquotehandler = new TA_Cls_Web_QuoteViewdetails();
        
        List<TA_Cls_Web_QuoteViewdetails.request> quoterequest = new List<TA_Cls_Web_QuoteViewdetails.Request>();
        
        Opportunity quoterequest1 = [SELECT id FROM Opportunity LIMIT 1];
        System.debug('quoterequest' + quoterequest1);         
        
        TA_Cls_Web_QuoteViewdetails.Request request = new TA_Cls_Web_QuoteViewdetails.Request();
        request.oppId = ''; 
        
        quoterequest.add(request);
        
       // quoterequest.oppId = opp.id;
        List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesdetails = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        TA_Cls_Web_QuoteViewdetails.updateTransactionId(quoterequest);
    }
    
     static testMethod void quoteDetails_withno_Opp_UT1(){  
   
        TA_Cls_Web_QuoteViewdetails vquotehandler = new TA_Cls_Web_QuoteViewdetails();
        
        List<TA_Cls_Web_QuoteViewdetails.request> quoterequest = new List<TA_Cls_Web_QuoteViewdetails.Request>();
        
        Opportunity quoterequest1 = [SELECT id FROM Opportunity LIMIT 1];
        System.debug('quoterequest' + quoterequest1);         
        
        TA_Cls_Web_QuoteViewdetails.Request request = new TA_Cls_Web_QuoteViewdetails.Request();
                
        quoterequest.add(request);
        
       // quoterequest.oppId = opp.id;
        List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesdetails = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        TA_Cls_Web_QuoteViewdetails.updateTransactionId(quoterequest);
    }
    
}