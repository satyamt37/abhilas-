public class CP_hovIntegration {
    /*
 	public string user_locale {get; set;}
	public string date_format {get; set;}
	
	public class hovDocument {
		Public string CA_GIN {get; set;}
		Public string CA_GCNN {get;set;}
		Public string CA_GCNUM {get;set;}
		Public string CA_GNM {get;set;}
		Public string CA_GMC{get;set;}
		Public date CA_GDT{get;set;}
		Public string CA_HOVPLID{get;set;} 
		Public decimal CA_GAMT{get;set;}
		Public string CA_GPRDT{get;set;}
		Public string CA_GPST{get;set;}
		Public string CA_GPDT{get;set;}
		Public string CA_GEID{get;set;}
		Public string CA_GEVI{get;set;}
		Public string CA_GELST{get;set;}
		Public string CA_GVDT{get;set;}
		Public string CA_BADEID{get;set;}
		Public string CA_GDDF{get;set;}
		Public string CA_GINVF{get;set;}
		Public string CA_IBLOC{get;set;}
		Public string CA_IBTIME{get;set;}
		Public string CA_OBLOC{get;set;}
		Public string CA_OBTIME{get;set;}
		Public string CA_BADIDY{get;set;}
		Public string CA_RPTS{get;set;}
		Public string PAGES{get;set;}
		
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

	public hovDocument[] getInvoices(String CA_GCNN, string country) {
        system.debug('Getting invoices for: ' + CA_GCNN);
        
        CP_CountrySettings__c countrySetting = CP_CountrySettings__c.getInstance(country);
        
        //Some countries (CA) need the contract prefix passed. Others (US/FCC) do not
        if (countrySetting.HOV_Use_Prefix__c == false){
        	list<string> parsed = CA_GCNN.split('-');
        	CA_GCNN = parsed[1] + '-' + parsed[2];
        }

        hovDocument[] hovDocs = new hovDocument[0];

		CP_HOV_Service.SalesForceToHOV_SalesForceToHOV_InterfaceHttpPort service = new CP_HOV_Service.SalesForceToHOV_SalesForceToHOV_InterfaceHttpPort();
		CP_HOV_Service.DOCDNAExtract_element extract = new CP_HOV_Service.DOCDNAExtract_element();
        service.timeout_x = 120000;

		
        
        CP_HOV.Query qry = new CP_HOV.Query();
		qry.RptID = countrySetting.HOVReportID__c;
		qry.QueryXML ='<BATCHEXTRACT INDEXONLY=\'YES\' IDXFORMAT=\'XML\'><MATCH><FIELD><NAME>CA_GCNN</NAME><VALUE>' + CA_GCNN + '</VALUE></FIELD></MATCH></BATCHEXTRACT>';

		CP_HOV.UserInfo hovInfo = new CP_HOV.UserInfo();
		hovInfo.pass = 'dna300';
		hovInfo.user_x = 'cat3wsextract';
		
		CP_HOV.Results results = new CP_HOV.Results();
		results = service.DOCDNAExtract(hovInfo, qry);
		system.debug('results: ' + results);
		
        CP_HOV.DocumentListType docListType = new CP_HOV.DocumentListType();
		docListtype = results.DocumentList;
        
        system.debug('docListtype: ' + docListtype);
		
        if (docListtype != null){
        	CP_HOV.MASSEXTRACT mExtract = new CP_HOV.MASSEXTRACT();
            mExtract = docListType.MASSEXTRACT;
            
            list<CP_HOV.DOCUMENT> docList = new list<CP_HOV.DOCUMENT>(); 
            docList = mExtract.DOCUMENT;
    

            for (CP_HOV.DOCUMENT doc : docList){
                system.debug('New doc!');
                list<CP_HOV.FieldType> fieldList = new list<CP_HOV.FieldType>();
                fieldList = doc.FIELD;
                system.debug('#@Field List is: ' + fieldList);
                hovDocument curDoc = new hovDocument();
                for (CP_HOV.FieldType field : fieldList){	
                    
                    if (field.NAME == 'CA_GIN' && field.VALUE != NULL && curDoc.CA_GIN == null) {
                        curDoc.CA_GIN = field.value;
                    }
                    if (field.NAME == 'CA_GNM' && field.VALUE != NULL) {
                        curDoc.CA_GNM = field.value;
                    }
                    if (field.NAME == 'CA_GDT' && field.VALUE != NULL && curDoc.CA_GDT == null) {
                    	user_locale = CP_Utility.getLocale();

                    	if(field.value != '' && field.value != null){
                    		if(user_locale.equalsIgnoreCase('en_ca') || user_locale.equalsIgnoreCase('fr_ca') ||
                    		   user_locale.equalsIgnoreCase('es_mx')){
                    		   	String sDate = CP_Utility.getDateFormat(field.value, user_locale);
                    			curDoc.CA_GDT = (field.value == '' ? null : date.parse(sDate));
                    		}
                    		else{
                        		curDoc.CA_GDT = (field.value == '' ? null : date.parse(field.value));
                    		}
                    	}
                    }
                    if (field.NAME == 'CA_GAMT' && field.VALUE != NULL && curDoc.CA_GAMT == null) {//rmeda INC0818915 added && curDoc.CA_GAMT == null to the condition. This will avoid over writing initial invoice amount with following invoice amounts in the same document.
                        curDoc.CA_GAMT = (field.value == '' ? null : decimal.valueOf(field.value.replace(',','')));
                    }
                }
                hovDocs.add(curDoc);

            }
        }
        
		return hovDocs;
	}
	
	public PageReference getPDF(String CA_GIN, String country) {
        system.debug('Getting invoice for : ' + CA_GIN + ' country: ' + country);
        PageReference docURL;
        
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
            //req.setEndpoint(CP_Properties__c.getInstance('WPS Environment-InfoLease').value__c + '/SalesForceToHOVWeb/sca/SalesForceToHOV');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'text/xml;charset=utf-8'); 
            req.setHeader('SOAPAction', '""');
            req.setTimeout(120000);
            
            //Get report ID based on contract database
            CP_CountrySettings__c countrySetting = CP_CountrySettings__c.getInstance(country);
            CP_HOV.Query qry = new CP_HOV.Query();
            
            
            string b = '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:sal="http://SalesForceToHOV/SalesForceToHOV_Interface">' +
            '<soapenv:Header/><soapenv:Body><sal:DOCDNAExtract><Security><user>cat3wsextract</user><pass>dna300</pass></Security><QueryXML>' +
            '<RptID>' + 
            countrySetting.HOVReportID__c + 
            '</RptID><QueryXML><![CDATA[<BATCHEXTRACT INDEXONLY=\'NO\' IDXFORMAT=\'XML\' DOCFORMAT=\'ALL_PDF_COMBINED\'><MATCH><FIELD><NAME>CA_GIN</NAME>' + 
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
            system.debug('Blob to string: ' + body);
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
	            body = '';	//Drastically lower heap size by clearing this back out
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
			docURL =  new PageReference('/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=pdf');
        }
        
        return docUrl;
    }*/
}