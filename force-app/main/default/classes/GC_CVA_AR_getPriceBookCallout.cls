/*****************************************************************
* Created Date : 09/17/2024
* Class Name : GC_CVA_AR_getPriceBookCallout
* Version : v1.0
* Description : This class is to get Price Book value using DWAPI/PRE/getpricebook and create Quote for the opportunity

******************************************************************/

public with sharing class GC_CVA_AR_getPriceBookCallout {
    
    public static CVAResponseStatus getQuoteOffer(Opportunity oppId) {
        CVAResponseStatus response = sendRequest(oppId);
        return response;
    }
    
    private static CVAResponseStatus sendRequest(Opportunity opp) {
        GC_CVA_Utilities.SecureSave ssv2 = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
        system.debug('opp ='+opp);
        pricebookResponseWrapper result = new pricebookResponseWrapper();
        CVAResponseStatus resp = new CVAResponseStatus();
        Http http = new Http();
        Id quoteId;
        HttpRequest request = new HttpRequest();
        //Opportunity opp= [select id,name,Model__c,CurrencyIsoCode,Serial_Number__c,Contract_Number__c, CVA_Contract_Type__c,AccountId, Product_Group__c,CVA_Months__c,CVA_PM_Hours__c,Preventative_Maintenance__c,Remaining_Intervals__c, Renewal_Batch_Status__c, Renewal_Integration_Error__c from Opportunity where id =:oppId with user_mode];
        try {
            RequestWrapper req = new RequestWrapper(opp);
            if(req.model != null && req.serialnumber != null){
            String endpoint = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_callout_url', 'GC_CVA_AR_getPriceBookCallout');
            String sucessCode = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_sucesscode', 'GC_CVA_AR_getPriceBookCallout');
            String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_timeout', 'GC_CVA_AR_getPriceBookCallout');
            Integer timeoutValue = (timeoutString!=null) ? Integer.valueOf(timeoutString) : 30000;
            request.setMethod('POST');
            request.setBody(JSON.serialize(req));
            request.setTimeout(timeoutValue);
            request.setEndpoint('callout:GISDataPower_FPDMiddleware_OEBS' + endpoint);
            System.debug('Request body: ' + JSON.serializePretty(req));
            HttpResponse response = http.send(request);
            Integer resStatusCode = response.getStatusCode();
            if (response.getStatusCode() == 200 && String.isNotBlank(response.getBody())) {
                String jsonStr = response.getBody();
                result = (pricebookResponseWrapper)JSON.deserialize(jsonStr, pricebookResponseWrapper.class);
            }
            if (result != null && result.getPriceBookResponse != null && result.getPriceBookResponse.responseStatus.code == sucessCode) 
            {
                getPriceBookResponse cr = new getPriceBookResponse();
                System.debug('Request getPriceBookResponse: ' + cr);
                CVAprices cvaprices = new CVAprices(); 
                cr.prices = result.getPriceBookResponse.prices;
                if(cr.prices.size() == 1)
                {
                    for(CVAprices p : cr.prices )
                    {
                        cvaprices.PRICEDESCRIPTION = p.PRICEDESCRIPTION;
                        cvaprices.PRODUCTGROUP = p.PRODUCTGROUP;
                        cvaprices.TOTALPRICE = p.TOTALPRICE;
                        cvaprices.PRICEID = p.PRICEID;
                    }
                }
				else{//Handle Error for multiple prices
				resp = updateStatus( resp,opp,'400','There are multiple offers for this combination');
				}

                System.debug('Before insert Quote and CVA Quote: ' + cvaprices+'###'+req+'###'+opp);
                Quote quotes = insertQuote(cvaprices,req,opp);
                try{
                    Database.SaveResult[] srList = ssv2.doInsert(quotes);
                    for (Database.SaveResult sr : srList) {
                        if (sr.isSuccess()) {
                            quoteId = sr.getId();
                        }
                        else
                        {
                            resp = updateStatus( resp,opp,'400','An error was encountered during quote creation');
                        }
                    } 
                }catch(Exception e){
                    resp = updateStatus( resp,opp,'500','The application exception has encountered during the quote creation');
                } 
                system.debug('#######quoteId######'+quoteId);
                if(quoteId!=null)
                {
                    CVA_Quote_Offer__c cvaquotes = insertCVAQuoteOffer(cvaprices,req,quoteId);
                    try{
                        Database.SaveResult[] srList = ssv2.doInsert(cvaquotes);
                        for (Database.SaveResult sr : srList) {
                            if (sr.isSuccess()) {
                                 resp = updateStatus( resp,opp,'200','');
                            }
                            else
                            {
                                resp = updateStatus( resp,opp,'400','An error was encountered during CVA quote offer creation');
                            }
                        }  
                    }catch(Exception e){
                        resp = updateStatus( resp,opp,'500','The application exception has encountered during the cva quote offer creation');
                    }
                }
            }
            else
            {
                resp = updateStatus( resp,opp,'400',result.getPriceBookResponse.responseStatus.message);
            }
           }
        } catch (Exception e) {
            resp = updateStatus( resp,opp,'500','Callout Exception');
            System.debug( e+ 'got result? ' +e.getMessage());
        }
        return resp;
    }
    
    private static CVAResponseStatus updateStatus(CVAResponseStatus resp,Opportunity opp, String code, String value)
    {
        resp.statusCode = code;
        resp.message = value;
        Opportunity opptoUpdate = new Opportunity();
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
        opptoUpdate.id= opp.id;
        if(code== '200')
        {
        opptoUpdate.Renewal_Batch_Status__c = 'Vertex Failed';
        opptoUpdate.Renewal_Integration_Error__c = '';
        }
        else{
        opptoUpdate.Renewal_Batch_Status__c = 'Pricing Failed';
        opptoUpdate.Renewal_Integration_Error__c = value;
        }
        try{
            ssv.doUpdate(opptoUpdate);
        }catch(Exception e){
            System.debug( e+ 'Batch Status update failed on opportunity  ' +opptoUpdate);
        }
        return resp;
        
    }
    
    private static Quote insertQuote( CVAprices cvaprices,RequestWrapper req,Opportunity opp){
        String aftermarketQuoteRecordTypeName = GC_CVA_Utilities.getSetting('Record Type', 'Quote', null);
        String defaultNewUsed = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_newUsed', 'GC_CVA_AR_getPriceBookCallout');
        String statusValue= (defaultNewUsed!=null && defaultNewUsed=='false')? 'Used' :'New';
        Id aftermarketQuoteRecordTypeId = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get(aftermarketQuoteRecordTypeName).getRecordTypeId();
        Quote cvaProduct = new Quote();
        cvaProduct.Name = req.model+ ' - ' + statusValue +' - '+req.serialNumber;
        cvaProduct.OpportunityId = opp.Id;
        cvaProduct.CVA_Equipment_Total_Price__c = cvaprices.TOTALPRICE;
        cvaProduct.RecordTypeId = aftermarketQuoteRecordTypeId;
        cvaProduct.CVA_Quote_Product__c = req.model;
        cvaProduct.Equipment_Status__c = statusValue;
        cvaProduct.CVA_Serial_Number__c= req.serialNumber;
        cvaProduct.Aftermarket_Sale_Identifier__c ='None';
        //system.debug('#######cvaProduct######'+cvaProduct);
        return cvaProduct;
    }
    
    private static CVA_Quote_Offer__c insertCVAQuoteOffer( CVAprices cvaprices,RequestWrapper req,Id quoteId){
        Id devRecordTypeId = Schema.getGlobalDescribe().get('CVA_Quote_Offer__c').getDescribe().getrecordtypeinfosbydevelopername().get('CVA_Quote_Offers').getRecordTypeId();
        CVA_Quote_Offer__c quoteOffer = new CVA_Quote_Offer__c();
        //quoteOffer.Name = cvaprices.PRICEDESCRIPTION;
        quoteOffer.Name = cvaprices.PRICEDESCRIPTION.left(79);//Added this code for US 100490
        quoteOffer.Quote__c = quoteId;
        quoteOffer.Product_Group__c = cvaprices.PRODUCTGROUP;
        quoteOffer.Digital_Service__c = req.digitalServiceType;
        quoteOffer.CVA_Description__c = cvaprices.PRICEDESCRIPTION;
        quoteOffer.PM_Description__c = req.prevMaintDescription;
        quoteOffer.CVA_Hours__c  = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_contractedhours', 'GC_CVA_AR_getPriceBookCallout');
        quoteOffer.Term__c =GC_CVA_Utilities.getSetting('Setting', 'getpricebook_termmonths', 'GC_CVA_AR_getPriceBookCallout');
        quoteOffer.CVA_Value__c = cvaprices.TOTALPRICE;
        quoteOffer.CVA_Price_Id__c   =  cvaprices.PRICEID ;
        quoteOffer.RecordTypeId = devRecordTypeId;
        quoteOffer.CVA_Discounts_Entered__c= null;
        quoteOffer.CVA_Discounts_Applied__c = null;
        quoteOffer.CVA_Offer_Accepted__c = true;  
        //system.debug('#######quoteOffer######'+quoteOffer);
        return quoteOffer;
    }
    
    public with sharing class RequestWrapper {
        public String sourceSystem { get; set; }
        public String model { get; set; }
        public String serialNumber { get; set; }
        public String newUsed { get; set; }
        public String sourceTransaction { get; set; }
        public String transactionCurrency { get; set; }
        public String interval { get; set; }
        public String termMonths { get; set; }
        public String contractedHours { get; set; }
        public String prevMaintDescription { get; set; }
        public String digitalServiceType { get; set; }
        RequestWrapper(Opportunity oppRec) {
            sourceSystem ='SFDC';
            transactionCurrency = oppRec.CurrencyIsoCode;
            model = oppRec.Model__c;
            serialNumber =  oppRec.Serial_Number__c;
            prevMaintDescription = oppRec.Preventative_Maintenance__c;
            List<Asset__c> ast = [select id,Digital_Services__c from Asset__c where Contract_Number__c = :oppRec.Contract_Number__c with user_mode ];
            if(ast.size() == 1)
                digitalServiceType = ast[0].Digital_Services__c;
            else
                digitalServiceType=''; //remove
            
            String defaultNewUsed = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_newUsed', 'GC_CVA_AR_getPriceBookCallout');
            String defaultContractHour = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_contractedhours', 'GC_CVA_AR_getPriceBookCallout');
            String defaultTermmonths = GC_CVA_Utilities.getSetting('Setting', 'getpricebook_termmonths', 'GC_CVA_AR_getPriceBookCallout');
            newUsed= defaultNewUsed;      
            termMonths= defaultTermmonths;
            contractedHours=defaultContractHour;
            sourceTransaction = oppRec.Model__c +''+ oppRec.Serial_Number__c;
            interval='';
        }
    }
    
    public with sharing class pricebookResponseWrapper {
        public getPriceBookResponse getPriceBookResponse;
    }
    
    public with sharing class getPriceBookResponse {
        public List<CVAprices> prices;
        public CVAAPIresponseStatus responseStatus;
        public CVAmetaData metaData;
    }
    
    public with sharing class CVAprices {
        public String PRICEID;
        public String PRICEDESCRIPTION;
        public String MACHINESTATUS;
        public String PRODUCTCATEGERY;
        public String COUNTRY;
        public String MODEL;
        public String TERM;
        public String HOURS;
        public String SRVMAINTINTERVAL;
        public String PREVMAINTDESCRIPTION;
        public String PROTECTIONCOVERAGE; 
        public String DIGITAL;  
        public Integer TOTALPRICE;  
        public String CURRENCYCODE; 
        public String EFFECTIVEFROMDATE; 
        public String EFFECTIVEENDDATE;  
        public String DEFAULTOFFER;  
        public String PRODUCTGROUP;  
        public String PRODUCTFAMILY; 
        public String WITHLABOR; 
        public String WITHTTANDM; 
        public String WITHEPP; 
    }
    public with sharing class CVAAPIresponseStatus {
        public Integer numberOfRecords;  
        public String code;  
        public String severity; 
        public String message; 
    } 
    public with sharing class CVAmetaData {
        public String sourceSystem; 
        public String sourceTransaction;  
    }
    public with sharing class CVAResponseStatus {
        public String statusCode;
        public String message;
    }
}