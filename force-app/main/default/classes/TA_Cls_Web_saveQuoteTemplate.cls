/*****************************************************************
* Created Date : Nov 13, 2014 
* Created By : Infosys Limited
* Class Name : TA_Cls_REST_QuoteManage
* Version : v1.0
* Description : This class is used to handle the rest API Requests from
*               Transactional Mobile App to create/edit the opportunity 
and quote
******************************************************************/
public with sharing class TA_Cls_Web_saveQuoteTemplate{
    public static String prntDlrId = CP_Utility.isDealerPortalUser() ? TA_Cls_GenericUtility.getDealerParentAccount(): null; 
    
    // Call /services/data/v33.0/actions/custom/apex/TA_Cls_Web_saveQuoteTemplate
    
    //Wrapper to handle Requests for quote creation
    public class Request{
        public String partnershipLevel;
        public String startDate;
        public String enddate;
        public String templateName;
        public String description;
        public String dealerNote;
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
        public String nonFinanceableFees;
        public String nonFinanceableCosts;
        public String dealerSpecificTax1;
        public String dealerSpecificTax2;
        public String dealerSpecificTax3;
        public String dealerSpecificAdditionalFees; 
        public String dealerSpecificAdditionalCosts;
        public String dealerSpecificNonFinanceableFees;
        public String dealerSpecificNonFinanceableCosts ;
        public TA_Products__c[]  products;
        public TA_QuoteDetails__c[] quotes;
        public TA_merchandisePrograms__c[] merchandisePrograms;
        public String quoteTemplateIdFromRequest;
    }
    
    //WRAPPER CLASS FOR RESPONSE
    public class Response{     
        public Boolean success;
        public String message; 
        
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
        System.debug('**usrRequest:***'+usrRequest);
        Response resp= new Response();
        List<Response> res = new List<Response>();  
        List<TA_TemplateProduct__c> newTemplateProductList = new List<TA_TemplateProduct__c>();
        List<TA_TemplateProduct__c> newTemplateProductListForEdit = new List<TA_TemplateProduct__c>();
        List<TA_TemplateProduct__c> existingTemplateProductList = new List<TA_TemplateProduct__c>();
        List<String> gcssCodeList;    
        Account parentDealerAccount = new Account();          
        Id parentDealerAccountId; 
        String model='';
        Decimal totalPrice=0;
        TA_Cls_Web_saveQuoteTemplate.SavingUtility su = new TA_Cls_Web_saveQuoteTemplate.SavingUtility();
        try{            
            if(String.isBlank(usrRequest.quoteTemplateIdFromRequest)){    //NEW QUOTE TEMPLATE BEING CREATED BY A DEALER
                If(CP_Utility.isDealerPortalUser()){     
                    parentDealerAccountId = TA_Cls_GenericUtility.getDealerParentAccount();      
                }
                system.debug('usrRequest.startDate'+usrRequest.startDate);
                system.debug('usrRequest.endDate'+usrRequest.endDate);
                String[] stDate = usrRequest.startDate.split('-');
                String[] expDate = usrRequest.endDate.split('-');
                
                //Insert template
                TA_QuoteTemplate__c newQuoteTemplate = new TA_QuoteTemplate__c(); 
                newQuoteTemplate.Name = usrRequest.templateName;  
             
                newQuoteTemplate.Start_Date__c = Date.newInstance(integer.valueof(stDate[0]),
                                                                  Integer.valueof(stDate[1]),Integer.valueof(stDate[2]));                           
                newQuoteTemplate.Expiration_Date__c = Date.newInstance(integer.valueof(expDate[0]),
                                                                       Integer.valueof(expDate[1]),Integer.valueof(expDate[2]));                                     
                
                newQuoteTemplate.Dealer_Account__c = parentDealerAccountId; 
                newQuoteTemplate.Description__c = usrRequest.description;
                newQuoteTemplate.Dealer_Notes__c = usrRequest.dealerNote;  
                newQuoteTemplate.Down_Payment__c = usrRequest.downPayment;
                newQuoteTemplate.Additional_Costs__c = usrRequest.additionalCosts;
                newQuoteTemplate.Additional_Fees__c = usrRequest.additionalFees;        
                newQuoteTemplate.Tax_1__c = usrRequest.tax1;
                newQuoteTemplate.Tax_2__c = usrRequest.tax2;
                newQuoteTemplate.Tax_3__c = usrRequest.tax3;          
                newQuoteTemplate.Non_Financeable_Fees__c = usrRequest.nonFinanceableFees;
                newQuoteTemplate.trade_In__c = usrRequest.tradeIn != null && usrRequest.tradeIn != '' ? Integer.valueOf(usrRequest.tradeIn) : null ; //SP ALM3184
                newQuoteTemplate.Non_Financeable_Costs__c = usrRequest.nonFinanceableCosts;
                newQuoteTemplate.Dealer_Specific_Tax_1__c = usrRequest.dealerSpecificTax1;
                newQuoteTemplate.Dealer_Specific_Tax_2__c = usrRequest.dealerSpecificTax2;
                newQuoteTemplate.Dealer_Specific_Tax_3__c = usrRequest.dealerSpecificTax3;
                newQuoteTemplate.Dealer_Specific_Additional_Fees__c = usrRequest.dealerSpecificAdditionalFees;
                newQuoteTemplate.Dealer_Specific_Additional_Costs__c = usrRequest.dealerSpecificAdditionalCosts;
                newQuoteTemplate.Dealer_Specific_Non_Financeable_Fees__c = usrRequest.dealerSpecificNonFinanceableFees;
                newQuoteTemplate.Dealer_Specific_Non_Financeable_Costs__c = usrRequest.dealerSpecificNonFinanceableCosts;
                newQuoteTemplate.Grace_Period__c = usrRequest.gracePeriod;
                newQuoteTemplate.Payment_Frequency__c = usrRequest.paymentFrequency;
                newQuoteTemplate.Partnership_Level__c = usrRequest.partnershipLevel;
                newQuoteTemplate.Dealer_Specific_Additional_Fees__c = usrRequest.dealerSpecificAdditionalFees;
                newQuoteTemplate.EPP_ESC__c = usrRequest.EPP_ESC;        
                newQuoteTemplate.Physical_Damage_Insurance__c = usrRequest.physicalDamageInsurance;        
                newQuoteTemplate.Dealer_Discount__c = usrRequest.dealerDiscount;
                if(!String.isBlank(usrRequest.SkipMonthsPayment))
                    newQuoteTemplate.Seasonal_Skips_No_Payments__c = usrRequest.SkipMonthsPayment.replaceAll(',',';');
                if(!String.isBlank(usrRequest.SkipMonthsInterest))
                    newQuoteTemplate.Seasonal_Skips_Interest_Only_Payments__c = usrRequest.SkipMonthsInterest.replaceAll(',',';');
                
                Database.UpsertResult dqt = su.saveTemplate(newQuoteTemplate);
                if(dqt.isSuccess()){             //record successfully inserted
                    if(usrRequest.products != null) {   
                        SET<String> prodFamilyList = new SET<String>();  
                        SET<String> prodModelList = new SET<String>();  
                        List<TA_MerchandiseProgram__c> merchandiseProgramList; 
                        Map<String,String> prodFamilyModelMap = new Map<String,String>();
                        Map<String,String> mapPrdtcs = new Map<String,String>();
                        SET<String> gcssCodes = new SET<String>();
                        Map<String,String> mrchndsPrgrms = new Map<String,String>();
                        
                        for(TA_Products__c p: usrRequest.Products){
                            prodFamilyList.add(p.family__c);  
                            prodModelList.add(p.model__c);
                            prodFamilyModelMap.put(p.family__c,p.model__c);              
                        }
                        
                        if(usrRequest.merchandisePrograms <> null){
                            for(TA_merchandisePrograms__c m : usrRequest.merchandisePrograms) {
                                gcssCodes.add(m.gcssProgramCode__c);
                            }         
                        } 
                        
                        if(!gcssCodes.isEmpty()){   
                            for(TA_MerchandiseProgram__c m : [Select Id,Name,GCSS_Program_Code__c from TA_MerchandiseProgram__c 
                                                              WHERE GCSS_Program_Code__c = : gcssCodes]){
                                                                  mrchndsPrgrms.put(m.GCSS_Program_Code__c,m.id);                             
                                                              }   
                        }
                        
                        for(Product2 pr : [SELECT Id,Name,Family,ProductCode from Product2 WHERE (Family IN : prodFamilyList AND 
                                                                                                  Name IN: prodModelList AND IsActive = true and Residual_Twelve__c = NULL AND 
                                                                                                  Residual_Forty_Eight__c =NULL AND VMT_Asset_Id__c <> NULL) OR (ProductCode = 'NCE') WITH USER_MODE]){
                                                                                                      if(pr.productCode == 'NCE')
                                                                                                          mapPrdtcs.put('NCE',pr.id);               
                                                                                                      else
                                                                                                          mapPrdtcs.put(pr.name,pr.id); //mapPrdtcs.put(pr.family+'-'+pr.name,pr.id); //Removed family from MAP to save the template for INDIA
                                                                                                  }    
                        List<TA_QuoteDetails__c> listQuoteDtls = new List<TA_QuoteDetails__c>();
                        
                        
                        List<Product2> productsList = new List<Product2>();
                        Product2 productToAdd;
                        for(integer i =0;i<(usrRequest.products).size();i++) {
                            gcssCodeList = new List<String>();                      
                            TA_TemplateProduct__c newTemplateProduct = new TA_TemplateProduct__c();
                            newTemplateProduct.QuoteTemplate__c =  newQuoteTemplate.Id; 
                            if(usrRequest.products[i].Family__c == 'NCE')  {                
                                newTemplateProduct.Product__c = mapPrdtcs.get('NCE');
                                newTemplateProduct.Description__c = usrRequest.products[i].model__c;
                            }
                            else{
                                model = model + ' ' + usrRequest.products[i].model__c +' ,';
                                if(usrRequest.products[i].salePrice__c != null)
                                    totalPrice = totalPrice + Decimal.valueOf(usrRequest.products[i].salePrice__c+'');
                                newTemplateProduct.Product__c = mapPrdtcs.get(usrRequest.products[i].model__c);
                            }
                            newTemplateProduct.Quote_Type__c = usrRequest.products[i].Quote_Type__c; //US 11062
                            newTemplateProduct.Quantity__c = usrRequest.products[i].quantity__c;
                            newTemplateProduct.Sale_Price__c = usrRequest.products[i].salePrice__c;
                            if(usrRequest.products[i].year__c <> null)
                                newTemplateProduct.Year__c = Decimal.valueof(usrRequest.products[i].year__c);
                            if(usrRequest.merchandisePrograms != null){  
                                Integer k=0;                
                                for(TA_merchandisePrograms__c m : usrRequest.merchandisePrograms) {
                                    if(k==0 && m.productid__c == usrRequest.products[i].model__c)  
                                        newTemplateProduct.Merchandise_Program_1__c = mrchndsPrgrms.get(m.gcssProgramCode__C);
                                    if(k==1 && m.productid__c == usrRequest.products[i].model__c)
                                        newTemplateProduct.Merchandise_Program_2__c = mrchndsPrgrms.get(m.gcssProgramCode__c);
                                    if(k==2 && m.productid__c == usrRequest.products[i].model__c)
                                        newTemplateProduct.Merchandise_Program_3__c = mrchndsPrgrms.get(m.gcssProgramCode__c);
                                    k++;
                                }                            
                            }    // END OF MERCHANDISE PROGRAMS INSERTION 
                            
                            newTemplateProduct.Equipment_Status__c = usrRequest.Products[i].status__c;          
                            // VMT Template 
                            newTemplateProduct.VMT_AssetTool__c = usrRequest.Products[i].VMT_AssetTool__c;
                            newTemplateProduct.VMT_ResidualAmt_Terms__c = usrRequest.Products[i].VMT_ResidualAmt_Terms__c;
                            newTemplateProduct.VMT_Application__c = usrRequest.Products[i].VMT_Application__c;
                            newTemplateProduct.VMT_AssetSerialNumber__c = usrRequest.Products[i].VMT_AssetSerialNumber__c;
                            newTemplateProduct.VMT_AssetVinNumber__c = usrRequest.Products[i].VMT_AssetVinNumber__c;
                            newTemplateProduct.VMT_Config__c = usrRequest.Products[i].VMT_Config__c;
                            newTemplateProduct.VMT_CurrentUsage__c = usrRequest.Products[i].VMT_CurrentUsage__c;
                            newTemplateProduct.VMT_UsageAmount__c = usrRequest.Products[i].VMT_UsageAmount__c;
                            //End VMT template additions
                            newTemplateProductList.add(newTemplateProduct);       
                        }
                        Database.UpsertResult[] dtp = su.saveTemplateProduct(newTemplateProductList);      
                        for(Database.UpsertResult sr : dtp) {  
                            if(!sr.isSuccess()) {  
                                String msg;
                                for(Database.Error err : sr.getErrors()) {  
                                    msg +=  err.getMessage();                               
                                }
                                System.debug('**Error:*'+msg);
                                resp.success = false;
                                resp.message = 'Template Record insertion failed'; 
                                res.add(resp);                                        
                                return res;                            
                            }
                        }  
                    }        //FINISH INSERTING TEMPLATE PRODUCTS                                    
                    if(model !=null && totalPrice != 0){
                        newQuoteTemplate.ModelName__c = model.removeEnd(',');
                        newQuoteTemplate.Total_Price__c =totalPrice;
                        su.saveTemplate(newQuoteTemplate);
                    }
                    Map<String,String> mapSuperTrumpTemplates = new Map<String,String>();
                    
                    for(IST__SuperTRUMP_Template__c tmplt : [SELECT Id,Name from IST__SuperTRUMP_Template__c WHERE IsActive__c = true]){
                        mapSuperTrumpTemplates.put(tmplt.Name,tmplt.id);
                    }
                    
                    List<QQ_Pricing_Quotes__c> pricingQuotesList = new List<QQ_Pricing_Quotes__c>();        
                    system.debug('##############'+usrRequest.quotes);
                    for(TA_QuoteDetails__c qts: usrRequest.quotes){
                        QQ_Pricing_Quotes__c prcingQuote = new QQ_Pricing_Quotes__c ();
                        prcingQuote.Quote_Template__c = newQuoteTemplate.Id;
                        prcingQuote.CurrencyIsoCode = usrRequest.quoteCurrency;
                        if(!String.isBlank(qts.quoteAPRUK__c))
                            prcingQuote.APR__c = Decimal.valueof(qts.quoteAPRUK__c.remove('%'));
                        
                        if(!String.isBlank(qts.quoteBalloonPymnt__c))
                            prcingQuote.Balloon__c = Decimal.valueof(qts.quoteBalloonPymnt__c);
                        
                        if(!String.isBlank(qts.quoteDealerDiscount__c))
                            prcingQuote.Discount_Amount__c = Decimal.valueof(qts.quoteDealerDiscount__c);      
                        
                        if(qts.QuoteMerchandisingDiscount__c <> null)
                            prcingQuote.Merchandise_Discount__c = Double.valueof(qts.QuoteMerchandisingDiscount__c);
                        
                        
                        prcingQuote.Quote_Type__c = (qts.quoteType__c); 
                        
                        if(!String.isBlank(qts.quoteTerm__c))
                            prcingQuote.Term__c = Decimal.valueof(qts.quoteTerm__c);
                        
                        if(!String.isBlank(qts.quotecustRate__c))
                            prcingQuote.Customer_Rate__c = Decimal.valueof(qts.quotecustRate__c.remove('%'));
                        
                        if(!String.isBlank(qts.quotePayment__c) && TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry) != 'JP')
                        {
                            prcingQuote.Payment__c = Decimal.valueof(qts.quotePayment__c);
                        }
                        else if(!String.isBlank(qts.quotePayment__c))
                        {
                            prcingQuote.Payment__c = Decimal.valueof(qts.quotePayment__c);
                            prcingQuote.Payment_Without_CTax__c = Decimal.valueof(qts.quotePayment__c);
                        }
                        if(!String.isBlank(qts.quoteResidualVal__c))
                            prcingQuote.Residual__c= Decimal.valueof(qts.quoteResidualVal__c);
                        if(!String.isBlank(qts.quoteStdRate__c))
                            prcingQuote.Standard_Rate__c = Decimal.valueof(qts.quoteStdRate__c.remove('%'));
                        if(!String.isBlank(qts.quoteHrlyPymnt__c))   
                            prcingQuote.Hourly_Equivalent__c = Decimal.valueof(qts.quoteHrlyPymnt__c);
                        if(!String.isBlank(qts.quoteWeeklyPymnt__c))
                            prcingQuote.Weekly_Equivalent__c = Decimal.valueof(qts.quoteWeeklyPymnt__c);
                        if(!String.isBlank(qts.quoteTotalinterestPaid__c))
                            prcingQuote.Total_Interest_Paid__c = Decimal.valueof(qts.quoteTotalinterestPaid__c);
                        if(!String.isBlank(qts.quoteDealerDiscount__c)){
                            if(qts.quoteAnnualFlatRate__c.contains('%'))
                                prcingQuote.Annual_Flat_Interest_Rate__c = Decimal.valueof(qts.quoteAnnualFlatRate__c.remove('%'));
                        }
                        if(!String.isBlank(qts.quoteNominalAnnualRate__c))
                            prcingQuote.Nominal_Annual_Rate__c = Decimal.valueof(qts.quoteNominalAnnualRate__c.remove('%'));
                        
                        prcingQuote.Finance_Type__c = qts.quoteType__c;
                        prcingQuote.Option__c = qts.quoteOptions__c;
                        if(!String.isBlank(qts.quoteDealerDiscount__c))
                            prcingQuote.Discount_Amount__c = Decimal.valueof(qts.quoteDealerDiscount__c);      
                        prcingQuote.Payment_Timing__c = qts.quotePymntTimeFrame__c;
                        /*                            
prcingQuote.Merchandise_Discount__c = (qts.  );
prcingQuote.Annual_Flat_Interest_Rate__c = (qts.  );
prcingQuote.Discount_Rate__c = (qts.  );
prcingQuote.Payment_Timing__c = (qts.  );
*/
                        pricingQuotesList.add(prcingQuote);
                    }    
                    system.debug('##########--------##########'+pricingQuotesList);
                    Database.UpsertResult[] svr = su.savePricingQuotes(pricingQuotesList);
                    if(svr.size()<>0){        //PRICING QUOTES INSERTED SUCCESFULLY            
                        for(Database.UpsertResult sr: svr){
                            
                            if(!sr.isSuccess()) {  
                                String msg;
                                for(Database.Error err : sr.getErrors()) {  
                                    msg +=  err.getMessage();                               
                                }
                                System.debug('**Error:*'+msg);
                                resp.success = false;
                                
                                resp.message = 'Template Record insertion failed'; 
                                res.add(resp);                                        
                                return res;                            
                            }
                            
                        }
                    } 
                    
                    resp.success = true;
                    resp.message = 'Record saved successfully';
                    res.add(resp);
                    return res;
                }   
                // if Quote Template Record insertion is failed then send the response as false
                else {            
                    resp.success = false;
                    resp.message = 'Quote template Record insertion failed';
                    String msg;
                    for(Database.Error err : dqt.getErrors()) {                                
                        msg += err.getMessage();            
                    }
                    System.debug('**Error:*'+msg);
                    //  System.debug('**affected field:'+err.get);
                    res.add(resp);
                    return res;                                   
                }
            }        // END OF NEW QUOTE TEMPLATE CREATION 
            
            if(!String.isBlank(usrRequest.quoteTemplateIdFromRequest)) {      //EDITING AN EXISTING QUOTE TEMPLATE
                TA_QuoteTemplate__c editQuoteTemplate = new TA_QuoteTemplate__c(Id = usrRequest.quoteTemplateIdFromRequest);           
                editQuoteTemplate.Name = usrRequest.templateName;  
                system.debug('######################### usrRequest.startDate@@@@@@@@@@@@@@@@@@@@@@@@'+ usrRequest.startDate);
                system.debug('######################### usrRequest.startDate@@@@@@@@@@@@@@@@@@@@@@@@'+ usrRequest.startDate);
                String[] stDate = usrRequest.startDate.split('-');
                editQuoteTemplate.Start_Date__c = Date.newInstance(integer.valueof(stDate[0]),
                                                                   Integer.valueof(stDate[1]),Integer.valueof(stDate[2]));                        
                String[] expDate = usrRequest.endDate.split('-');
                editQuoteTemplate.Expiration_Date__c = Date.newInstance(integer.valueof(expDate[0]),
                                                                        Integer.valueof(expDate[1]),Integer.valueof(expDate[2]));
                
                //editQuoteTemplate.Quote_Currency__c =  usrRequest.quoteCurrency;
                editQuoteTemplate.Grace_Period__c = usrRequest.gracePeriod;
                editQuoteTemplate.Payment_Frequency__c = usrRequest.paymentFrequency;
                editQuoteTemplate.Partnership_Level__c = usrRequest.partnershipLevel;
                //editQuoteTemplate.Total_Price__c = usrRequest.totalPrice;         
                editQuoteTemplate.Description__c = usrRequest.description;
                editQuoteTemplate.Dealer_Notes__c = usrRequest.dealerNote;  
                editQuoteTemplate.Down_Payment__c = usrRequest.downPayment;
                editQuoteTemplate.Additional_Costs__c = usrRequest.additionalCosts;
                editQuoteTemplate.Additional_Fees__c = usrRequest.additionalFees;
                editQuoteTemplate.Tax_1__c = usrRequest.tax1;
                editQuoteTemplate.Tax_2__c = usrRequest.tax2;
                editQuoteTemplate.Tax_3__c = usrRequest.tax3;          
                editQuoteTemplate.Non_Financeable_Fees__c = usrRequest.nonFinanceableFees;
                editQuoteTemplate.Non_Financeable_Costs__c = usrRequest.nonFinanceableCosts;
                editQuoteTemplate.Dealer_Specific_Tax_1__c = usrRequest.dealerSpecificTax1;
                editQuoteTemplate.Dealer_Specific_Tax_2__c = usrRequest.dealerSpecificTax2;
                editQuoteTemplate.Dealer_Specific_Tax_3__c = usrRequest.dealerSpecificTax3;
                editQuoteTemplate.Dealer_Specific_Additional_Fees__c = usrRequest.dealerSpecificAdditionalFees;
                editQuoteTemplate.EPP_ESC__c = usrRequest.EPP_ESC;
                editQuoteTemplate.Physical_Damage_Insurance__c = usrRequest.physicalDamageInsurance;
                editQuoteTemplate.Dealer_Discount__c = usrRequest.dealerDiscount;
                if(!String.isBlank(usrRequest.SkipMonthsPayment))
                    editQuoteTemplate.Seasonal_Skips_No_Payments__c = usrRequest.SkipMonthsPayment.replaceAll(',',';');
                if(!String.isBlank(usrRequest.SkipMonthsInterest))
                    editQuoteTemplate.Seasonal_Skips_Interest_Only_Payments__c = usrRequest.SkipMonthsInterest.replaceAll(',',';');
                 
                su.saveTemplate(editQuoteTemplate);
                
                //updating the template products list by deleting existing records and adding the records that are in request.
                existingTemplateProductList = [SELECT Id from TA_TemplateProduct__c WHERE 
                                               QuoteTemplate__c =: String.escapeSingleQuotes(usrRequest.quoteTemplateIdFromRequest)];     
                
                if(!existingTemplateProductList.isEmpty()) { 
                    Database.DeleteResult[] drList = su.deleteTemplateProduct(existingTemplateProductList);
                    for(Database.DeleteResult dr : drList) {
                        if (dr.isSuccess()) {
                            // Operation was successful, so get the ID of the record that was processed
                            System.debug('Successfully deleted products with ID:' + dr.getId());
                        }
                        else {
                            // Operation failed, so get all errors 
                            String msg;                      
                            for(Database.Error err : dr.getErrors()) {
                                msg +=err.getMessage();
                            }
                        }
                    }  
                } // end of condition to check whether already there is a proudcts associated with the template                         
                
                
                //inserting the Template Product Record      
                if(usrRequest.products != null){ 
                    SET<String> prodFamilyListForEdit = new SET<String>();  
                    SET<String> prodModelListForEdit = new SET<String>();  
                    List<TA_MerchandiseProgram__c> merchandiseProgramListForEdit; 
                    Map<String,String> prodFamilyModelMapForEdit = new Map<String,String>();
                    
                    SET<String> gcssCodes = new SET<String>();
                    Map<String,String> mrchndsPrgrms = new Map<String,String>();
                    Map<String,String> mapPrdtcs = new Map<String,String>(); 
                    for(TA_Products__c p: usrRequest.Products){
                        prodFamilyListForEdit.add(p.family__c);  
                        prodModelListForEdit.add(p.model__c);
                        prodFamilyModelMapForEdit.put(p.family__c,p.model__c);
                    }
                    
                    if(usrRequest.merchandisePrograms <> null){
                        for(TA_merchandisePrograms__c m : usrRequest.merchandisePrograms) {
                            gcssCodes.add(m.gcssProgramCode__c);
                        }                  
                    }             
                    
                    if(!gcssCodes.isEmpty()){   
                        for(TA_MerchandiseProgram__c m : [Select Id,Name,GCSS_Program_Code__c from TA_MerchandiseProgram__c 
                                                          WHERE GCSS_Program_Code__c = : gcssCodes]){
                                                              mrchndsPrgrms.put(m.GCSS_Program_Code__c,m.id);                             
                                                          }   
                    }
                    
                    for(Product2 pr : [SELECT Id,Name,Family,ProductCode from Product2 WHERE (Family IN : prodFamilyListForEdit AND 
                                                                                              Name IN: prodModelListForEdit AND IsActive = true and VMT_Asset_Id__c <> NULL AND Family <> NULL) OR (ProductCode = 'NCE') WITH USER_MODE]){
                                                                                                  if(pr.productCode == 'NCE')
                                                                                                      mapPrdtcs.put('NCE',pr.id);               
                                                                                                  else
                                                                                                      mapPrdtcs.put(pr.name,pr.id);               
                                                                                              }
                    
                    List<Product2> productsListForEdit = new List<Product2>();
                    Product2 productToAddForEdit;
                    
                    for(integer i =0;i<(usrRequest.products).size();i++) {
                        gcssCodeList = new List<String>();                      
                        TA_TemplateProduct__c newTemplateProductForEdit = new TA_TemplateProduct__c();
                        newTemplateProductForEdit.QuoteTemplate__c =  usrRequest.quoteTemplateIdFromRequest;
                        if(usrRequest.products[i].Family__c == 'NCE')  {                
                            newTemplateProductForEdit.Product__c = mapPrdtcs.get('NCE');
                            newTemplateProductForEdit.Description__c = usrRequest.products[i].model__c;
                        }
                        else{
                            
                            model = model + ' ' + usrRequest.products[i].model__c +' ,';
                            if(usrRequest.products[i].salePrice__c != null)
                                totalPrice = totalPrice + Decimal.valueOf(usrRequest.products[i].salePrice__c+'');
                            
                            newTemplateProductForEdit.Product__c = mapPrdtcs.get(usrRequest.products[i].model__c);
                        }
                        newTemplateProductForEdit.Quote_Type__c = usrRequest.products[i].Quote_Type__c; //US 11062
                        newTemplateProductForEdit.Quantity__c = usrRequest.products[i].quantity__c;
                        newTemplateProductForEdit.Sale_Price__c = usrRequest.products[i].salePrice__c;
                        if(usrRequest.products[i].year__c <> null)
                            newTemplateProductForEdit.Year__c = Decimal.valueof(usrRequest.products[i].year__c);
                        
                        if(usrRequest.merchandisePrograms != null){  
                            Integer k=0;     
                            for(TA_merchandisePrograms__c m : usrRequest.merchandisePrograms) {
                                //system.debug(usrRequest.products[i].model__c + '@@@@@@@@@@@@@'+usrRequest.merchandisePrograms[i].productid__c);
                                if(k==0 && usrRequest.products[i].model__c== m.productid__c)  
                                    newTemplateProductForEdit.Merchandise_Program_1__c = mrchndsPrgrms.get(m.gcssProgramCode__c);
                                if(k==1 && usrRequest.products[i].model__c== m.productid__c)
                                    newTemplateProductForEdit.Merchandise_Program_2__c = mrchndsPrgrms.get(m.gcssProgramCode__c);
                                if(k==2 && usrRequest.products[i].model__c== m.productid__c)
                                    newTemplateProductForEdit.Merchandise_Program_3__c = mrchndsPrgrms.get(m.gcssProgramCode__c);
                                k++;
                            }                       
                        }  // end of condition to check whether the merchandise programs are null in the request
                        
                        newTemplateProductForEdit.Equipment_Status__c = usrRequest.Products[i].status__c;    
                        
                        // VMT Template 
                        newTemplateProductForEdit.VMT_AssetTool__c = usrRequest.Products[i].VMT_AssetTool__c;
                        newTemplateProductForEdit.VMT_ResidualAmt_Terms__c = usrRequest.Products[i].VMT_ResidualAmt_Terms__c;
                        newTemplateProductForEdit.VMT_Application__c = usrRequest.Products[i].VMT_Application__c;
                        newTemplateProductForEdit.VMT_AssetSerialNumber__c = usrRequest.Products[i].VMT_AssetSerialNumber__c;
                        newTemplateProductForEdit.VMT_AssetVinNumber__c = usrRequest.Products[i].VMT_AssetVinNumber__c;
                        newTemplateProductForEdit.VMT_Config__c = usrRequest.Products[i].VMT_Config__c;
                        newTemplateProductForEdit.VMT_CurrentUsage__c = usrRequest.Products[i].VMT_CurrentUsage__c;
                        newTemplateProductForEdit.VMT_UsageAmount__c = usrRequest.Products[i].VMT_UsageAmount__c;
                        //End VMT template additions
                        
                        newTemplateProductListForEdit.add(newTemplateProductForEdit);       
                    }
                    Database.UpsertResult[] dtp = su.saveTemplateProduct(newTemplateProductListForEdit);        
                    
                    for(Database.UpsertResult sr : dtp) {             
                        if(!sr.isSuccess()) {  
                            for(Database.Error err : sr.getErrors()) {
                                System.debug('The following error has occurred while inserting Template Products.');                    
                                System.debug(err.getStatusCode() + ': ' + err.getMessage());
                                System.debug('Template Product fields that affected this error: ' + err.getFields());
                            }
                            resp.success = false;
                            resp.message = 'Template product Record insertion failed';
                            res.add(resp);
                            return res;
                        }
                    }    
                } // end of condition to check whether products is null in the request
                if(model !=null && totalPrice != 0){
                    editQuoteTemplate.ModelName__c = model.removeEnd(',');
                    editQuoteTemplate.Total_Price__c =totalPrice;
                    su.saveTemplate(editQuoteTemplate);
                }
                
                Map<String,String> mapSuperTrumpTemplates = new Map<String,String>();
                
                for(IST__SuperTRUMP_Template__c tmplt : [SELECT Id,Name from IST__SuperTRUMP_Template__c WHERE IsActive__c = true]){
                    mapSuperTrumpTemplates.put(tmplt.Name,tmplt.id);
                }
                
                
                //Delete the Pricing Quote
                String qqmsg;
                List<QQ_Pricing_Quotes__c> listTemp= [SELECT Id from QQ_Pricing_Quotes__c 
                                                      WHERE Quote_Template__c = :editQuoteTemplate.Id];
                if(!listTemp.isEmpty()){
                    Database.deleteResult[] drs = su.deletePricingQuotes(listTemp);
                    
                    for(Database.deleteResult db: drs){
                        if(db.IsSuccess())
                            qqmsg = 'Deleted';
                        else{               
                            for(Database.error err : db.getErrors()){
                                qqmsg +=err;          
                            }            
                        }   
                    }
                }
                    
                    
                    if(qqmsg == 'Deleted' || Test.IsRunningTest()){
                        List<QQ_Pricing_Quotes__c> pricingQuotesList = new List<QQ_Pricing_Quotes__c>();        
                        system.debug('##############'+usrRequest.quotes);
                        for(TA_QuoteDetails__c qts: usrRequest.quotes){
                            QQ_Pricing_Quotes__c prcingQuote = new QQ_Pricing_Quotes__c ();
                            prcingQuote.Quote_Template__c = editQuoteTemplate.Id;
                            prcingQuote.CurrencyIsoCode = usrRequest.quoteCurrency;
                            if(!String.isBlank(qts.quoteAPRUK__c))
                                prcingQuote.APR__c = Decimal.valueof(qts.quoteAPRUK__c.remove('%'));
                            
                            if(!String.isBlank(qts.quoteBalloonPymnt__c))
                                prcingQuote.Balloon__c = Decimal.valueof(qts.quoteBalloonPymnt__c);
                            
                            if(!String.isBlank(qts.quoteDealerDiscount__c))
                                prcingQuote.Discount_Amount__c = Decimal.valueof(qts.quoteDealerDiscount__c);      
                            
                            if(qts.QuoteMerchandisingDiscount__c <> null)
                                prcingQuote.Merchandise_Discount__c = Double.valueof(qts.QuoteMerchandisingDiscount__c);
                            
                            prcingQuote.Quote_Type__c =(qts.quoteType__c); 
                            
                            if(!String.isBlank(qts.quoteTerm__c))
                                prcingQuote.Term__c = Decimal.valueof(qts.quoteTerm__c);
                            
                            if(!String.isBlank(qts.quotecustRate__c))
                                prcingQuote.Customer_Rate__c = Decimal.valueof(qts.quotecustRate__c.remove('%'));
                            
                            if(!String.isBlank(qts.quotePayment__c) && TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry) != 'JP')
                            {
                                prcingQuote.Payment__c = Decimal.valueof(qts.quotePayment__c);
                            }
                            else if(!String.isBlank(qts.quotePayment__c))
                            {
                                prcingQuote.Payment__c = Decimal.valueof(qts.quotePayment__c);
                                prcingQuote.Payment_Without_CTax__c = Decimal.valueof(qts.quotePayment__c);
                            }
                            if(!String.isBlank(qts.quoteResidualVal__c))
                                prcingQuote.Residual__c= Decimal.valueof(qts.quoteResidualVal__c);
                            if(!String.isBlank(qts.quoteStdRate__c))
                                prcingQuote.Standard_Rate__c = Decimal.valueof(qts.quoteStdRate__c.remove('%'));
                            if(!String.isBlank(qts.quoteHrlyPymnt__c))   
                                prcingQuote.Hourly_Equivalent__c = Decimal.valueof(qts.quoteHrlyPymnt__c);
                            if(!String.isBlank(qts.quoteWeeklyPymnt__c))
                                prcingQuote.Weekly_Equivalent__c = Decimal.valueof(qts.quoteWeeklyPymnt__c);
                            if(!String.isBlank(qts.quoteTotalinterestPaid__c))
                                prcingQuote.Total_Interest_Paid__c = Decimal.valueof(qts.quoteTotalinterestPaid__c);
                            if(!String.isBlank(qts.quoteNominalAnnualRate__c))
                                prcingQuote.Nominal_Annual_Rate__c = Decimal.valueof(qts.quoteNominalAnnualRate__c.remove('%'));
                            if(!String.isBlank(qts.quoteDealerDiscount__c)){
                                if(qts.quoteAnnualFlatRate__c.contains('%'))
                                    prcingQuote.Annual_Flat_Interest_Rate__c = Decimal.valueof(qts.quoteAnnualFlatRate__c.remove('%'));
                            }
                            prcingQuote.Finance_Type__c = qts.quoteType__c;
                            prcingQuote.Option__c = qts.quoteOptions__c;
                            if(!String.isBlank(qts.quoteDealerDiscount__c))
                                prcingQuote.Discount_Amount__c = Decimal.valueof(qts.quoteDealerDiscount__c);      
                            prcingQuote.Payment_Timing__c = qts.quotePymntTimeFrame__c;
                            
                            pricingQuotesList.add(prcingQuote);
                        }    
                        system.debug('##########--------##########'+pricingQuotesList);
                        Database.UpsertResult[] svr = su.savePricingQuotes(pricingQuotesList);
                        if(svr.size()<>0){        //PRICING QUOTES INSERTED SUCCESFULLY            
                            for(Database.UpsertResult sr: svr){
                                if(!sr.isSuccess()) {  
                                    String msg;
                                    for(Database.Error err : sr.getErrors()) {  
                                        msg +=  err.getMessage();                               
                                    }
                                    System.debug('**Error:*'+msg);
                                    resp.success = false;
                                    
                                    resp.message = 'Template Record insertion failed'; 
                                    res.add(resp);                                        
                                    return res;                            
                                }
                            }
                        } 
                    } 
                    
                    
                    resp.success = true;
                    resp.message = 'Record saved successfully';
                    res.add(resp);   
                    return res;
                }      
            }    //END OF TRY BLOCK  
            catch(Exception e){
                System.debug('***Exception occured'+e);
                System.debug('***Exception occured'+e.getMessage());
                System.debug('***Exception occured'+e.getStackTraceString());
                resp.success = false;
                resp.message = 'Exception Occured:'+e.getMessage(); 
                res.add(resp);
            }
            
            return res;
        }
        
        /************************************************************
        * Description: A private utility class to aid with saving items that are not shared. Otherwise the insert will fail due to lack of access to the dealer's account
        ************************************************************/ 
    @TestVisible 
        private without sharing class SavingUtility {
            private Database.UpsertResult saveTemplate(TA_QuoteTemplate__c temp) {
                Database.UpsertResult dqt = Database.upsert(temp, false);
                return dqt;
            }

            private List<Database.UpsertResult> saveTemplateProduct(List<TA_TemplateProduct__c> prods) {
                List<Database.UpsertResult> dtp = Database.upsert(prods, false);
                return dtp;
            }
            @TestVisible 
            private List<Database.DeleteResult> deleteTemplateProduct(List<TA_TemplateProduct__c> prods) {
                List<Database.DeleteResult> dtp = Database.delete(prods, false);
                return dtp;
            }

            private List<Database.UpsertResult> savePricingQuotes(List<QQ_Pricing_Quotes__c> pqs) {
                List<Database.UpsertResult> svr = Database.upsert(pqs, false);
                return svr;
            }
            
            @TestVisible 
            private List<Database.DeleteResult> deletePricingQuotes(List<QQ_Pricing_Quotes__c> pqs) {
                List<Database.DeleteResult> svr = Database.delete(pqs, false);
                return svr;
            }
        }
    }