public with sharing class GC_FN_DocumentsController {
    
    @AuraEnabled
    public static Contract_c__c getContract(String contractId) {
        System.debug('get contract entered');
        Contract_c__c contract = [SELECT Name, Last_Payment_Received_Amount__c, Last_Payment_Date__c, Contract_AR_Address__c, Contract_AR_City__c, Contract_AR_State_Province__c, Contract_AR_Zip_Postal_Code__c, Account__r.Name, Account__r.Account_Country__c FROM Contract_c__c where Id = :contractId WITH USER_MODE LIMIT 1];
        return contract;
    }
    @AuraEnabled
    public static string getCountry(){
        User currentUser = [select country__c, Portal_Country__c, CWS_ID__c from user where id=:userInfo.getUserId() WITH USER_MODE];
        String userCountry = currentUser.Portal_Country__c;
        return userCountry;
    }
    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(Id contractId){
        contractId = String.escapeSingleQuotes(contractId);
        Id acctId = [SELECT Account__c FROM Contract_c__c WHERE id =: contractId WITH USER_MODE].Account__c;
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        if (acctId != null){
            result = GC_Utility.getAccountInfo(acctId);
        }
        return result;
    }
   @AuraEnabled
    public static List<DocumentWrapper> getDocumentsList(string contractId){
        System.debug('get documents list entered');
        List<Contract_c__c> Cont = [SELECT Id, Name from Contract_c__c where Id=:contractId WITH USER_MODE LIMIT 1];
        List<DocumentWrapper> documentsList = new List<DocumentWrapper>();
        if(Cont.isEmpty()){
            return documentsList;
        }
        //Country picklist at user record level is used for mapping with country field in FN system. So we can't use portal locale field.
        User currentUser = [select country__c, Portal_Country__c, CWS_ID__c from user where id=:userInfo.getUserId() WITH USER_MODE];
        String userCountry = currentUser.Portal_Country__c;
        //adding per prod base code for rundownload on client side controller (helper class)
        System.debug('userCountry'+userCountry);
      /*  if (userCountry.length()<3)
        {
        TA_Country__c countryname = [SELECT Name FROM TA_Country__c WHERE Country_Code__c=:userCountry WITH USER_MODE];
                        String countrynameconversion = countryname.Name;
                        System.debug('countryname conversion'+countrynameconversion);
            userCountry=countrynameconversion;
        }      */
        //Parameter Changes for Brazil
        String calloutReqBody;
        if(userCountry == 'BR'){
         calloutReqBody = '<SearchRequest><UserId>CRMSupport</UserId><IsPII>true</IsPII><Country>'+userCountry+'</Country><Source>Manual</Source><Properties><Property><Key>Nmerodocontrato</Key><Value>'+Cont[0].Name+'</Value></Property></Properties></SearchRequest>';
        }
        else if(userCountry == 'IN'){
         calloutReqBody = '<SearchRequest><UserId>CRMSupport</UserId><IsPII>true</IsPII><Country>'+userCountry+'</Country><Source>DocuSign</Source><Properties><Property><Key>ContractNumber</Key><Value>'+Cont[0].Name+'</Value></Property></Properties></SearchRequest>';
        }
       else if(userCountry == 'JP'|| userCountry == 'JAPAN'|| userCountry == 'ID'|| userCountry == 'INDONESIA'){
         calloutReqBody = '<SearchRequest><UserId>CRMSupport</UserId><IsPII>true</IsPII><Country>'+userCountry+'</Country><Source>Manual</Source><Properties><Property><Key>ContractNumber</Key><Value>'+Cont[0].Name+'</Value></Property></Properties></SearchRequest>';    
        }
        else{
         calloutReqBody = '<SearchRequest><UserId>CRMSupport</UserId><IsPII>true</IsPII><Country>'+userCountry+'</Country><Source>DocuSign</Source><Properties><Property><Key>Esig</Key><Value>true</Value></Property><Property><Key>ContractNumber</Key><Value>'+Cont[0].Name+'</Value></Property></Properties></SearchRequest>';    
        }
        
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        Http http = new Http();
        
        req.setMethod('POST');
        req.setBody(calloutReqBody);
        req.setTimeout(120000);
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_SearchDocuments');
        try {
            res = http.send(req);
            System.debug('response status codes res.toString()'+res.toString());
        } catch(System.CalloutException e) {
            System.debug('Callout error: '+ e);
            System.debug(res.toString());
            
        }
        
        
        dom.Document doc = res.getBodyDocument();
        
        dom.XMLNode rootElement = doc.getRootElement();
        
       // List<DocumentWrapper> documentsList = new List<DocumentWrapper>();
        
        
        try{
            
            dom.XMLNode respStatusElement = rootElement.getChildElement('RESPONSE_STATUS', null);
            string responseMessage = respStatusElement.getChildElement('RESPONSE_MESSAGE',null).getText();
            string responseSeverity = respStatusElement.getChildElement('RESPONSE_SEVERITY',null).getText();
            
            if(responseMessage == 'SUCCESS' && responseSeverity == 'INFO'){
                dom.XMLNode documentsElement = rootElement.getChildElement('Documents', null);
                
                for(dom.XMLNode document: documentsElement.getChildElements()){
                    DocumentWrapper docWrapper = new DocumentWrapper();
                    
                    docWrapper.Name = document.getChildElement('Name', null).getText();
                    docWrapper.DateLastModified = document.getChildElement('DateLastModified', null).getText();
                    docWrapper.DateCreated = document.getChildElement('DateCreated', null).getText();
                    docWrapper.docId = document.getChildElement('Id', null).getText();
                    docWrapper.Description = document.getChildElement('Description',null).getText();
                    docWrapper.ContentSize = document.getChildElement('ContentSize',null).getText();
                    Integer a = Integer.valueOf(docWrapper.ContentSize);
                    
                    if(userCountry != null){
                        System.debug('user Country is:'+userCountry);
                        String allowedDocuments = [SELECT Allowed_document_names__c FROM GC_FN_Document_Country__mdt WHERE DeveloperName=:userCountry WITH USER_MODE].Allowed_document_names__c;
                        System.debug('Allowed Documents is:'+allowedDocuments);
                        
                        if(allowedDocuments != null){
                            List<String> allowedDocumentsLst = allowedDocuments.split(';');
                            if(allowedDocumentsLst.contains(docWrapper.Description) && a < 2000000){  // Restricting documents more than 5MB - SM
                                documentsList.add(docWrapper);
                            }else{
                                System.debug('Error Document Name received in FN SearchDocuments web service is not listed in GC FN Document Country Custom Metadata allowed documents names.');
                            }
                        }else{
                            System.debug('allowedDocuments in GC FN Document Country Custom Metadata for '+userCountry+' is null.');
                        }
                        
                    }else{
                        System.debug('User Portal Locale is null.');
                    } 
                }
                system.debug('documents list size is:'+documentsList.size());
                for(DocumentWrapper doctest:documentsList){
                    system.debug('documenst list is:'+doctest);
                }
            }
            // else if(responseSeverity == 'ERROR')
            //{
            //     throw new GC_Exception('Error processing request');
            //}
        }catch(GC_Exception e){
            
            throw new AuraHandledException(e.getMessage());
            // system.debug('error in parsing search document XML:'+e.getMessage() +' at line number: '+e.getLineNumber()+' stack trace is:'+e.getStackTraceString());
        }
        return documentsList;
        
    }
    

    // This method is excecuted When is a Desktop User
    @AuraEnabled
    Public Static String rundownloadDocument(String DocId, string DocName, string contractId){
        
        //This code checks if the filenet document properties is available in content documents before making callout to getdocument from filenet. 
       // List<ContentDocumentLink> cdLinks = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=:contractId];
        /* List<Id> ContentDocIds = new List<Id>();
        List<ContentDocument> documents;
        datetime lastOneHour = system.now().addHours(-1);
        
        if(cdLinks != null && cdLinks.size()>0){
            for(ContentDocumentLink cdl:cdLinks){
                System.debug('Content document ids associated with contract '+contractId+ ' is:'+cdl.ContentDocumentId);
                ContentDocIds.add(cdl.ContentDocumentId);
            }
            //this will fetch the document from last 1 hour files cache without making webservice call.
            documents = [SELECT Id, Title FROM ContentDocument WHERE Id IN:ContentDocIds and Title =: DocName and createddate >: lastOneHour];
            system.debug('Filenet document properties found in Files related list:'+documents.Size());
        }

        downloadedDocWrapper docWrap = new downloadedDocWrapper ();
        if(documents != null && documents.size()>0 ){
            docWrap.docPublicUrl = [SELECT Id, DistributionPublicUrl from ContentDistribution where ContentDocumentId =:documents[0].id].DistributionPublicUrl;
            system.debug('docWrap.docPublicUrl' + docWrap.docPublicUrl+'&type=pdf');
            docWrap.isSuccess = true;
        }else{ */
            //Country picklist at user record level is used for mapping with country field in FN system. So we can't use portal locale field.
            List<DocumentWrapper> docList =  getDocumentsList(contractId);
            list<string> docIdList = new list<string>();
            HttpResponse res = new HttpResponse();
            if(docList.size()>0){
                for (DocumentWrapper d:docList){
                    docIdList.add(d.DocId);
                }
            }
            if (docIdList.contains(DocId)){
                user currentUser = [select country__c, Portal_Country__c, CWS_ID__c from user where id=:userInfo.getUserId() WITH USER_MODE];
                string userCountry = currentUser.Portal_Country__c;
                string calloutReqBody;
                if(userCountry == 'BR' || userCountry == 'ID'){
                    calloutReqBody = '<GetDocument><Id>'+docId+'</Id><UserId>CRMSupport</UserId><Source>Manual</Source><Country>'+userCountry+'</Country></GetDocument>';
                }
                else {
                    calloutReqBody = '<GetDocument><Id>'+docId+'</Id><UserId>CRMSupport</UserId><Source>DocuSign</Source><Country>'+userCountry+'</Country></GetDocument>';
                
                }
                
                HttpRequest req = new HttpRequest();
                req.setEndPoint('callout:GISDataPower_FPDMiddleware_FN_GetDocument');
                req.setMethod('POST');
                req.setTimeout(120000);
                req.setBody(calloutReqBody);
                
                
                Http http = new Http();
                
                try {
                    res = http.send(req);
                    System.debug('response status codes res.toString()'+res.toString());
                } catch(System.CalloutException e) {
                    System.debug('Callout error: '+ e);
                    System.debug(res.toString());
                }
                
                dom.Document doc = res.getBodyDocument();
                
                dom.XMLNode rootElement = doc.getRootElement();
                
            //   string docPublicUrl;
                
                try{
                    
                    dom.XMLNode respStatusElement = rootElement.getChildElement('RESPONSE_STATUS', null);
                    string responseMessage = respStatusElement.getChildElement('RESPONSE_MESSAGE',null).getText();
                    string responseSeverity = respStatusElement.getChildElement('RESPONSE_SEVERITY',null).getText();
                    
                    if(responseMessage == 'SUCCESS' && responseSeverity == 'INFO'){
                        string documentBytes = rootElement.getChildElement('DocumentBytes', null).getText();
                    // docPublicUrl = saveAttachment(documentBytes, DocName, contractId);
                    return documentBytes;
                    }
                }catch(exception e){
                    system.debug('error in parsing search document XML:'+e.getMessage() +' at line number: '+e.getLineNumber()+' stack trace is:'+e.getStackTraceString());
                }
            
          /*  docWrap.docPublicUrl = docPublicUrl;
            if(docPublicUrl != null || docPublicUrl !=''){
                docWrap.isSuccess = true; 
            }
        }
        //this will delete the cached documents which are created more than 1 hour ago.
        documents = [SELECT Id, Title FROM ContentDocument WHERE Id IN:ContentDocIds and createddate <: system.now().addHours(-1)];
        if(documents.size()>0){
            delete documents;
        }*/
                
            return res.getBody();
            }
            else{
                throw new AuraHandledException('You dont have access to this document');
            }
    } 
    

    // This method is excecuted When is a Mobile User 
    @AuraEnabled
    Public Static downloadedDocWrapper downloadDocument(String DocId, string DocName, string contractId){
  
        //This code checks if the filenet document properties is available in content documents before making callout to getdocument from filenet. 
        List<ContentDocumentLink> cdLinks = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=:contractId WITH USER_MODE];
        List<Id> ContentDocIds = new List<Id>();
        List<ContentDocument> documents;
        datetime lastOneHour = system.now().addHours(-1);
        
        if(cdLinks != null && cdLinks.size()>0){
            for(ContentDocumentLink cdl:cdLinks){
                System.debug('Content document ids associated with contract '+contractId+ ' is:'+cdl.ContentDocumentId);
                ContentDocIds.add(cdl.ContentDocumentId);
            }
            //this will fetch the document from last 1 hour files cache without making webservice call.
            documents = [SELECT Id, Title FROM ContentDocument WHERE Id IN:ContentDocIds and Title =: DocName and createddate >: lastOneHour WITH USER_MODE];
            system.debug('Filenet document properties found in Files related list:'+documents.Size());
        }
        
        downloadedDocWrapper docWrap = new downloadedDocWrapper ();
        if(documents != null && documents.size()>0 ){
            docWrap.docPublicUrl = [SELECT Id, DistributionPublicUrl from ContentDistribution where ContentDocumentId =:documents[0].id WITH USER_MODE].DistributionPublicUrl;
            docWrap.isSuccess = true;
        }else{
            //Country picklist at user record level is used for mapping with country field in FN system. So we can't use portal locale field.
            List<DocumentWrapper> docList =  getDocumentsList(contractId);
            list<string> docIdList = new list<string>();
            //HttpResponse res = new HttpResponse();
            if(docList.size()>0){
                for (DocumentWrapper d:docList){
                    docIdList.add(d.DocId);
                }
            }
            if (docIdList.contains(DocId)){
                user currentUser = [select country__c,CWS_ID__c,Portal_country__c from user where id=:userInfo.getUserId() WITH USER_MODE];
                string userCountry = currentUser.Portal_country__c;
               //string calloutReqBody = '<GetDocument><Id>'+docId+'</Id><UserId>CRMSupport</UserId><Source>Manual</Source><Country>'+userCountry+'</Country></GetDocument>';
                string calloutReqBody;
                
                 if(userCountry == 'BR'){
                    calloutReqBody = '<GetDocument><Id>'+docId+'</Id><UserId>CRMSupport</UserId><Source>Manual</Source><Country>'+userCountry+'</Country></GetDocument>';
                }
                else {
                    calloutReqBody = '<GetDocument><Id>'+docId+'</Id><UserId>CRMSupport</UserId><Source>DocuSign</Source><Country>'+userCountry+'</Country></GetDocument>';
                }

                
                HttpRequest req = new HttpRequest();
                req.setEndPoint('callout:GISDataPower_FPDMiddleware_FN_GetDocument');
                req.setMethod('POST');
                req.setTimeout(120000);
                req.setBody(calloutReqBody);
                
                HttpResponse res = new HttpResponse();
                Http http = new Http();
                
                system.debug('callout body = ' + req.getBody());
                try {
                    res = http.send(req);
                    System.debug('response status codes res.toString()'+res.toString());
                } catch(System.CalloutException e) {
                    System.debug('Callout error: '+ e);
                    System.debug(res.toString());
                }
                
                dom.Document doc = res.getBodyDocument();
                
                dom.XMLNode rootElement = doc.getRootElement();
                
                string docPublicUrl;
                
                try{
                    
                    dom.XMLNode respStatusElement = rootElement.getChildElement('RESPONSE_STATUS', null);
                    string responseMessage = respStatusElement.getChildElement('RESPONSE_MESSAGE',null).getText();
                    string responseSeverity = respStatusElement.getChildElement('RESPONSE_SEVERITY',null).getText();
                    
                    if(responseMessage == 'SUCCESS' && responseSeverity == 'INFO'){
                        string documentBytes = rootElement.getChildElement('DocumentBytes', null).getText();
                        docPublicUrl = saveAttachment(documentBytes, DocName, contractId);
                    }
                }catch(exception e){
                    system.debug('error in parsing search document XML:'+e.getMessage() +' at line number: '+e.getLineNumber()+' stack trace is:'+e.getStackTraceString());
                }
                
                docWrap.docPublicUrl = docPublicUrl;
                if(docPublicUrl != null || docPublicUrl !=''){
                    docWrap.isSuccess = true;
                }
                }
                //this will delete the cached documents which are created more than 1 hour ago.
                documents = [SELECT Id, Title FROM ContentDocument WHERE Id IN:ContentDocIds and createddate <: system.now().addHours(-1) WITH USER_MODE];
                if(documents.size()>0){
                    
                    if (ContentDocument.sObjectType.getDescribe().isDeletable()) {
                        Database.delete(documents, false);
                    }
                }
                
                return docWrap;
        }
        return docWrap;
    }
    
    
    public static string saveAttachment(string doc, string DocName,string contractId){
        Blob data = EncodingUtil.base64Decode(doc);// converting your binary string to Blog
        system.debug ('the respond blob size is: ' + data.size()); 
        
        //This will insert your files but it will still not be visible under Attachment/Files related list untill content document link is created.
        ContentVersion conVer = new ContentVersion();
        // The files name, extension is very important here which will help the file in preview.
        conVer.PathOnClient = DocName;//'ionicLogo.png';
        
        conVer.Title = DocName; // Display name of the files
        
        //body of the file. When a document is uploaded or downloaded via the API, it  should be base64 encoded (for upload) or decoded (for download)
        conVer.VersionData = data; 
        insert conVer;   // The insert part was commented out for some reason, uncomment it if you want to insert the file directly. RT 
        
        
        
        
        System.debug('Content Version Id is:'+conVer.Id);
        
        // First get the content document Id from ContentVersion
        Id contentDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id WITH USER_MODE].ContentDocumentId;
        
        //Create ContentDocumentLink
        ContentDocumentLink contentDocLink = new ContentDocumentLink();
        contentDocLink.ContentDocumentId = contentDocId;
        contentDocLink.LinkedEntityId = contractId; // you can use objectId,GroupId etc
        contentDocLink.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
        contentDocLink.Visibility = 'AllUsers';
        
        insert contentDocLink;
        
        
        
        System.debug('Content Document Link Id is:'+contentDocLink.Id);
        
        ContentDistribution cd = new ContentDistribution();
        cd.name = docname;
        cd.ContentVersionId = conVer.Id;
        cd.PreferencesAllowOriginalDownload = true;
        cd.PreferencesAllowPDFDownload = true;
        cd.PreferencesAllowViewInBrowser = true;
        cd.PreferencesNotifyOnVisit=false; // Added to prevent email deliverability when the document is viewed - SM
        insert cd;
           
        System.debug('Content Distribution Id is:'+cd.Id);
        
        ContentDistribution cdFetched = [SELECT Id, DistributionPublicUrl from ContentDistribution where Id =:cd.Id WITH USER_MODE];
        System.debug('Document Public URL:'+cdFetched.DistributionPublicUrl);
        
        return cdFetched.DistributionPublicUrl;        
    }
    
    
    // wrapper or Inner class with @AuraEnabled {get;set;} properties to access wrapper class properties in Lightning Component*    
    public class DocumentWrapper{
        @AuraEnabled public String Name{get;set;}
        @AuraEnabled public String DateLastModified {get;set;}
        @AuraEnabled public String DateCreated {get;set;}
        @AuraEnabled public String DocId {get;set;}
        @AuraEnabled public String Description{get;set;}
        @AuraEnabled public String ContentSize{get;set;}
    }
    
    public class downloadedDocWrapper{
        @AuraEnabled public String docPublicUrl {get;set;}
        @AuraEnabled public Boolean isSuccess {get;set;}
    }
}