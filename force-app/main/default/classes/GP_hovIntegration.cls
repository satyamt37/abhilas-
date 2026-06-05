public with sharing class GP_hovIntegration {
    public string user_locale {get; set;}
    public string date_format {get; set;}
    
    public class hovDocument {
        @AuraEnabled Public string CA_GIN {get; set;}
        @AuraEnabled Public string CA_GCNN {get;set;}
        @AuraEnabled Public string CA_GCNUM {get;set;}
        @AuraEnabled Public string CA_GNM {get;set;}
        @AuraEnabled Public string CA_GMC{get;set;}
        @AuraEnabled Public date CA_GDT{get;set;}
        @AuraEnabled Public string CA_HOVPLID{get;set;} 
        @AuraEnabled Public decimal CA_GAMT{get;set;}
        @AuraEnabled Public string CA_GPRDT{get;set;}
        @AuraEnabled Public string CA_GPST{get;set;}
        @AuraEnabled Public string CA_GPDT{get;set;}
        @AuraEnabled Public string CA_GEID{get;set;}
        @AuraEnabled Public string CA_GEVI{get;set;}
        @AuraEnabled Public string CA_GELST{get;set;}
        @AuraEnabled Public string CA_GVDT{get;set;}
        @AuraEnabled Public string CA_BADEID{get;set;}
        @AuraEnabled Public string CA_GDDF{get;set;}
        @AuraEnabled Public string CA_GINVF{get;set;}
        @AuraEnabled Public string CA_IBLOC{get;set;}
        @AuraEnabled Public string CA_IBTIME{get;set;}
        @AuraEnabled Public string CA_OBLOC{get;set;}
        @AuraEnabled Public string CA_OBTIME{get;set;}
        @AuraEnabled Public string CA_BADIDY{get;set;}
        @AuraEnabled Public string CA_RPTS{get;set;}
        @AuraEnabled Public string PAGES{get;set;}
        @AuraEnabled Public String COMMUNITY_URL {get;set;}
        
        //FIXME - complete custom retval function for sorting - ljo
        public String getValString(String label){
            if (label == 'invoiceNum') {
                return CA_GIN;
            } else{
                return CA_GNM;
            }
        }
        public Decimal getValDecimal(String label){
                return CA_GAMT;
        }   
        public Date getValDate(String label){
                return CA_GDT;
        }           
    }

    public hovDocument[] getInvoices(String CA_GCNN,String CA_GCNUM, string country, string profitcentercode, String SourceDatabase) {
        system.debug('Getting invoices for: ' + CA_GCNN);
        system.debug('current profitcentercode at Hov level = ' + profitcentercode);
        system.debug('country = ' + country);
        system.debug('SourceDatabase = ' + SourceDatabase);

        Boolean isFCC;
        if (profitcentercode == '006 US - Direct'){
             isFCC = true;
            
        } else{
             isFCC = false;

            
        }
            
                   system.debug('isFCC isFCC = ' + isFCC);
 
        GP_CountrySettings__c countrySetting = GP_CountrySettings__c.getInstance(country.toUpperCase());
        date_format = GP_Utility.getCountrySettings().GP_Date_Format__c;
        
        //Some countries (CA) need the contract prefix passed. Others (US/FCC) do not
        system.debug('country setting = ' + countrySetting);
        if (countrySetting.HOV_Use_Prefix__c == false){
						String delimiter = '-';            
						CA_GCNN = CA_GCNN.substringAfter(delimiter);  
                        system.debug('Splits CA_GCNN' + CA_GCNN);           
                   }

        hovDocument[] hovDocs = new hovDocument[0];

        GP_HOV_Service.SalesForceToHOV_SalesForceToHOV_InterfaceHttpPort service = new GP_HOV_Service.SalesForceToHOV_SalesForceToHOV_InterfaceHttpPort();
        GP_HOV_Service.DOCDNAExtract_element extract = new GP_HOV_Service.DOCDNAExtract_element();
        service.timeout_x = 120000;

        
         
        GP_HOV.Query qry = new GP_HOV.Query();
        
        /* if (isFCC == true){
        qry.RptID = 'CAT5';
        } else{
        qry.RptID = countrySetting.HOVReportID__c;  
        }*/
        
        qry.RptID = countrySetting.HOVReportID__c;
        qry.isFCC = isFCC;
        qry.ProfitCode = profitcentercode;
        qry.Database = SourceDatabase;


        system.debug('qry.isFCC isFCC = ' + isFCC);

        qry.QueryXML =
            '<BATCHEXTRACT INDEXONLY="YES" IDXFORMAT="XML">' +
                '<MATCH>' +
                    '<FIELD>' +
                        '<NAME>CA_GCNN</NAME>' +
                        '<VALUE>' + CA_GCNN + '</VALUE>' +
                    '</FIELD>' +
                    '<FIELD>' +
                        '<NAME>CA_GCNUM</NAME>' +
                        '<VALUE>' + CA_GCNUM + '</VALUE>' +
                    '</FIELD>' +
                '</MATCH>' +
            '</BATCHEXTRACT>';
            
        GP_HOV.UserInfo hovInfo = new GP_HOV.UserInfo();
        hovInfo.pass = 'dna300';
        hovInfo.user_x = 'cat3wsextract';
        
        GP_HOV.Results results = new GP_HOV.Results();
        results = service.DOCDNAExtract(hovInfo, qry);
        system.debug('results: ' + results);
        
        GP_HOV.DocumentListType docListType = new GP_HOV.DocumentListType();
        docListtype = results.DocumentList;
        
        system.debug('docListtype: ' + docListtype);
        
        if (docListtype != null){
            GP_HOV.MASSEXTRACT mExtract = new GP_HOV.MASSEXTRACT();
            mExtract = docListType.MASSEXTRACT;
            
            list<GP_HOV.DOCUMENT> docList = new list<GP_HOV.DOCUMENT>(); 
            docList = mExtract.DOCUMENT;
    

            for (GP_HOV.DOCUMENT doc : docList){
                system.debug('New doc!');
                list<GP_HOV.FieldType> fieldList = new list<GP_HOV.FieldType>();
                fieldList = doc.FIELD;
                system.debug('#@Field List is: ' + fieldList);
                hovDocument curDoc = new hovDocument();
                for (GP_HOV.FieldType field : fieldList){   
                    
                    if (field.NAME == 'CA_GIN' && field.VALUE != NULL && curDoc.CA_GIN == null) {
                        curDoc.CA_GIN = field.value;
                    }
                    if (field.NAME == 'CA_GNM' && field.VALUE != NULL) {
                        curDoc.CA_GNM = field.value;
                    }
                    if (field.NAME == 'CA_GDT' && field.VALUE != NULL && curDoc.CA_GDT == null) {
                        user_locale = UserInfo.getLocale();
                        system.debug('user locale is this: ' + user_locale);
                        if(field.value != '' && field.value != null){
                            if(user_locale.equalsIgnoreCase('en_ca') || user_locale.equalsIgnoreCase('fr_ca') ||
                               user_locale.equalsIgnoreCase('es_mx')){
                                String sDate = GP_Utility.getDateFormat_HOV(field.value, date_format);
                                curDoc.CA_GDT = (field.value == '' ? null : date.parse(sDate));
                            }
                            else{
                                curDoc.CA_GDT = (field.value == '' ? null : date.parse(field.value));
                            }
                        }
                    }
                    if (field.NAME == 'CA_GAMT' && field.VALUE != NULL) {
                        curDoc.CA_GAMT = (field.value == '' ? null : decimal.valueOf(field.value.replace(',','')));
                    }
                }
                hovDocs.add(curDoc);

            }
        }
        
        return hovDocs;
    }
    
    public PageReference getPDF(String CA_GIN, String country, String isFCC, String ProfitCode, String Database) {
        system.debug('Getting invoice for : ' + CA_GIN + ' country: ' + country);
        PageReference docURL;
        system.debug('isFCC' + isFCC);
        system.debug('ProfitCode' + ProfitCode);
        system.debug('Database' + Database);
        //Check to see if this invoice exists - if it's less than 30 minutes old, do not call out again
        Document fileDoc = new Document();
        list<Document> docs = new list<Document>();
        string fileName = 'LLportalPDF-' + CA_GIN + '-' + country + '.pdf';
        dateTime cacheTime = datetime.now().addMinutes(-30);
        
        docs = [select id, Body from Document where name = :fileName and folderId = :UserInfo.getUserId() and lastModifiedDate > :cacheTime limit 1];
        
        //If a previous invoice didn't exist
        if (docs.size() == 0){
            Http h = new http();
            HttpRequest req = new HttpRequest();
            ///kjhb alm 1431 removing req.setEndpoint('callout:Http_Post_DataPower/SalesForceToHOVWeb/sca/SalesForceToHOV');//kjhb ALM 653 GIS datapower integration Nov 2015 -- Using Salesforce Named Credential
            //req.setEndpoint('callout:GISDataPower_FPDMiddleware_HOV/SalesForceToHOVWeb/sca/SalesForceToHOV');//kjhb ALM 1431
            
            req.setEndpoint('callout:GISDataPower_FPDMiddleware_HOV_ContractInvoices');//kjhb ALM_1814 May 2017 - iib migration
            
            system.debug('kjhb ************** http named credential HOV = '+ req.getEndpoint());
            //req.setEndpoint(GP_Properties__c.getInstance('WPS Environment-InfoLease').value__c + '/SalesForceToHOVWeb/sca/SalesForceToHOV');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'text/xml;charset=utf-8'); 
            req.setHeader('SOAPAction', '""');
            req.setTimeout(120000);
            
            //Get report ID based on contract database
            TA_Country__c TA_Country = [select name from TA_Country__c where Source_DB__c includes (:country)];
             system.debug('country = ' + country);
            GP_CountrySettings__c countrySetting = GP_CountrySettings__c.getInstance(TA_Country.Name);
             system.debug('countrySetting = ' + countrySetting );
            GP_HOV.Query qry = new GP_HOV.Query();
            
      
     /*  string RptID;
       if (isFCC == 'true'){
        RptID = 'CAT5';
            
        } else{
        RptID = countrySetting.HOVReportID__c;
        }

         system.debug('RptID = ' + RptID );*/
            
            string b = '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:sal="http://SalesForceToHOV/SalesForceToHOV_Interface">' +
            '<soapenv:Header/><soapenv:Body><sal:DOCDNAExtract><Security><user>cat3wsextract</user><pass>dna300</pass></Security><QueryXML>' +
            '<RptID>' + 
            countrySetting.HOVReportID__c + 
            '</RptID> <isFCC>' + 
            isFCC + 
            '</isFCC>  <ProfitCode>' + 
            ProfitCode + 
            '</ProfitCode>  <Database>' + 
            Database + 
            '</Database>  <isPDF>' + 
            'true' + 
            '</isPDF><QueryXML><![CDATA[<BATCHEXTRACT INDEXONLY=\'NO\' IDXFORMAT=\'XML\' DOCFORMAT=\'ALL_PDF_COMBINED\'><MATCH><FIELD><NAME>CA_GIN</NAME>' + 
            '<VALUE>' + 
                CA_GIN + 
            '</VALUE></FIELD></MATCH></BATCHEXTRACT>]]></QueryXML></QueryXML></sal:DOCDNAExtract></soapenv:Body></soapenv:Envelope>';
            
            
            req.setbody(b);
            system.debug('Heap size pre-req is: ' + Limits.getHeapSize());
            HttpResponse res = h.send(req);
            system.debug('Heap size is: ' + Limits.getHeapSize());
            
            //Put response into blob; If you do the std getbody(), bigger PDF's will exceed the heap size limit
            
            blob myblob = res.getbodyAsblob();
            system.debug('Heap size with blob is: ' + Limits.getHeapSize());
            
            res = null; //Clear out previous variables along the way to keep heap size down
            
            string body = myblob.toString();
            system.debug('Heap size with blob string: ' + Limits.getHeapSize());
            
            myblob = null;
            
            //Do a quick parse to just grab the PDF binary. If you try anything more fancy than this, expect to run into heap size issues with PDF's > 1MB
            system.debug('Heap size before trimming: ' + Limits.getHeapSize());
            integer startTag = body.indexOf('<PDFData>');
            integer endTag = body.indexOf('</PDFData>');
            system.debug('StartTag: ' + startTag + ' EndTag: ' + endTag);
            if (startTag != -1 && endTag != -1){
                body = body.substring(startTag+9, endTag-1);
                system.debug('Heap size after trimming: ' + Limits.getHeapSize());
                blob pdfBlob = EncodingUtil.base64Decode(body);
                body = '';  //Drastically lower heap size by clearing this back out
                system.debug('Heap size is: ' + Limits.getHeapSize());
            
                if (pdfBlob != null){
                    fileDoc.name = fileName;
                    fileDoc.body = pdfBlob;
                    fileDoc.folderId = UserInfo.getUserId();
                    upsert fileDoc;
                }
            }
        }
        //If the invoice already exists
        else{
            fileDoc = docs[0];
        }
        
        //If a file was successfully created or already existed, redirect to the URL
        if (fileDoc.Body != null){
            docURL =  new PageReference('/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=invoice_pdf');
        }
        
        return docUrl;
    }
    //New Method to return a PDFData to CatCentral API
    public class RetailHOVInvoiceResponse {
        public String docName;
        public String docPdf;
        public String errorMessage;
    }  
        public static RetailHOVInvoiceResponse getPDFdataForCatCentral(Id contractID, String invoiceNumber, String countryCode) {
            RetailHOVInvoiceResponse resp = new RetailHOVInvoiceResponse();
            Contract_c__c contract = [SELECT Id, source__c,  Profit_Center_Code__c FROM Contract_c__c WHERE Id = :contractID Limit 1];
            String CA_GIN = invoiceNumber;
            string ProfitCode = contract.Profit_Center_Code__c;
            system.debug('current ProfitCode = ' + ProfitCode);
            string profitcentercode = String.isNotBlank(contract.Profit_Center_Code__c) ? contract.Profit_Center_Code__c.substring(0,4) : contract.Profit_Center_Code__c;
		    string SourceDatabase = contract.source__c;
            system.debug('SourceDatabase SourceDatabase = ' + SourceDatabase);        
            Boolean isFCC;
            if (profitcentercode == '006 US - Direct'){
             isFCC = true;
            } else{
             isFCC = false;    
            }
            system.debug('Getting invoice for : ' + CA_GIN + ' country: ' + countryCode);
            String fileName = 'LLportalPDF-' + invoiceNumber + '-' + countryCode + '.pdf';

            Http h = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:GISDataPower_FPDMiddleware_HOV_ContractInvoices');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'text/xml;charset=utf-8'); 
            req.setHeader('SOAPAction', '""');
            req.setTimeout(120000);

            TA_Country__c TA_Country = [SELECT Name FROM TA_Country__c WHERE Source_DB__c INCLUDES (:countryCode)];
            GP_CountrySettings__c countrySetting = GP_CountrySettings__c.getInstance(TA_Country.Name);

            String b = '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:sal="http://SalesForceToHOV/SalesForceToHOV_Interface">' +
                    '<soapenv:Header/><soapenv:Body><sal:DOCDNAExtract><Security><user>cat3wsextract</user><pass>dna300</pass></Security><QueryXML>' +
                    '<RptID>' + countrySetting.HOVReportID__c + '</RptID>' +
                    '<isFCC>' + isFCC + '</isFCC>' +
                    '<ProfitCode>' + ProfitCode + '</ProfitCode>' +
                    '<Database>' + SourceDatabase + '</Database>' +
                    '<isPDF>true</isPDF>' +
                    '<QueryXML><![CDATA[<BATCHEXTRACT INDEXONLY=\'NO\' IDXFORMAT=\'XML\' DOCFORMAT=\'ALL_PDF_COMBINED\'><MATCH><FIELD><NAME>CA_GIN</NAME>' +
                    '<VALUE>' + CA_GIN + '</VALUE></FIELD></MATCH></BATCHEXTRACT>]]></QueryXML></QueryXML></sal:DOCDNAExtract></soapenv:Body></soapenv:Envelope>';

            req.setBody(b);
        try{
            HttpResponse res = h.send(req);

            Blob myBlob = res.getBodyAsBlob();
            String body = myBlob.toString();

            Integer startTag = body.indexOf('<PDFData>');
            Integer endTag = body.indexOf('</PDFData>');

            if (startTag != -1 && endTag != -1) {
                body = body.substring(startTag + 9, endTag);
                Blob pdfBlob = EncodingUtil.base64Decode(body);

                if (pdfBlob == null) {
                    resp.errorMessage = 'No PDF found in response'; 
                }else {
                    resp.docName = fileName;
                    resp.docPdf = EncodingUtil.base64Encode(pdfBlob); // convert Blob to base64 string 
                }
                return resp; 
            }
            // If no PDF found, return error
            resp.errorMessage = 'No <PDFData> section found in response'; 
            return resp;
        }catch (Exception e) { 
            resp.errorMessage = 'Error retrieving PDF: ' + e.getMessage(); 
            return resp; 
        }     
    }
}