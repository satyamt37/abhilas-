public with sharing class GC_DS_DocumentsController {
    @AuraEnabled 
    public static initWrapper getInitWrapper(Id recordId) {
        if(recordId == null) {
            throw new AuraHandledException('Record Id is required');
        }else{
            Contract_Document__c contractDocument = [SELECT Id, Contract__r.Name, Contract__r.Source__c FROM Contract_Document__c WHERE Id =: recordId WITH USER_MODE LIMIT 1];
            if (contractDocument == null) {
                throw new AuraHandledException('No Contract Document found for the given Record Id');
            }

            //User currentUser = [select country__c, Portal_Country__c, CWS_ID__c from user where id=:userInfo.getUserId() WITH USER_MODE];
            TA_Country__c countryConfig = [SELECT Name FROM TA_Country__c WHERE Country_Code__c =: contractDocument.Contract__r.Source__c.substring(0, 2) WITH USER_MODE LIMIT 1];
            return new initWrapper(countryConfig.Name, contractDocument.Contract__r.Name);
        }
        
    }
    @AuraEnabled
    public static SearchDocumentResponse searchContractDocuments(string contractName, string country) {
        SearchDocumentResponse result = new SearchDocumentResponse();
        contract_c__c contract = [SELECT Id, Name FROM Contract_c__c WHERE Name = :contractName WITH USER_MODE LIMIT 1];
        if (contract == null) {
            return result; // Return empty result if no contract found
        }
        try {
            DocumentAttribute contractAttribute1 = new DocumentAttribute('Contract Number', contractName);
            DocumentAttribute contractAttribute2 = new DocumentAttribute('Esig', 'Yes');
            list<DocumentAttribute> documentAttributes = new List<DocumentAttribute>{contractAttribute1, contractAttribute2};
            result = searchDocumentsCallout(country, 'Contract', documentAttributes);
            if (result != null && result.data != null && result.data.documents != null) { 
                for (DocumentWrapper doc : result.data.documents) {
                    if(doc.fileType == null) {
                        doc.fileType = doc.fileName.substringAfterLast('.');
                    }
                    if (doc.fileType.startswith('image')){
                        doc.fileType = 'image';
                        doc.dynamicIcon = 'doctype:' + doc.fileType;
                    } else {
                        doc.dynamicIcon = 'doctype:' + doc.fileType;
                    }
                    doc.createdDateString = doc.createdDate.date().format();
                    doc.updatedDateString = doc.updatedDate.date().format();
                }
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());   
            throw new AuraHandledException(e.getMessage());
        }
        return result;
    }
    public static SearchDocumentResponse searchDocumentsCallout(string country, string DocumentClass, List<DocumentAttribute> documentAttributes) {
        SearchDocumentResponse result = new SearchDocumentResponse();
        try {
            SearchDocumentRequest request = new SearchDocumentRequest(country, DocumentClass, documentAttributes);
            String jsonRequest = JSON.serialize(request);
            system.debug('SearchDocuments Request: ' + jsonRequest);
            String endpoint = 'callout:GISDataPower_FPDMiddleware_DS_SearchDocuments';
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);  
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(jsonRequest);
            Http http = new Http();
            HTTPResponse res = http.send(req);
            result = (SearchDocumentResponse) JSON.deserialize(res.getBody(), SearchDocumentResponse.class);
            String allowedDocuments = [SELECT Allowed_document_names__c FROM GC_FN_Document_Country__mdt WHERE DeveloperName=:country WITH USER_MODE].Allowed_document_names__c;
            system.debug('allowedDocuments: ' + allowedDocuments);
            if (allowedDocuments == null || allowedDocuments == '') {
                result.data.documents = new List<DocumentWrapper>();
                return result;
            }
            List<DocumentWrapper> documentsList = new List<DocumentWrapper>();
            for (DocumentWrapper doc : result.data.documents) {
                doc.documentId = CP_Utility.encryptParameters(doc.documentId);
                if (allowedDocuments.contains(doc.fileName)) {
                    documentsList.add(doc);
                }
            }
            result.data.documents = documentsList;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());   
            throw new AuraHandledException(e.getMessage());
        }
        return result;
    }

    @AuraEnabled
    public static String getContractDocument(string fileName, string documentId, string country, string contractNumber) {
        String result = '';
        try {
            string decryptedDocumentId = CP_Utility.decryptParameters(documentId);
            result = getDocumentsCallout(fileName, decryptedDocumentId, country, new List<DocumentAttribute>{new DocumentAttribute('Contract Number', contractNumber)});
            system.debug('heap size after getting response: ' + Limits.getHeapSize());
            /*if (calloutResponse != null) {
                result = calloutResponse.pdfBytes;
            }*/
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return result;
    }

    
    public static string getDocumentsCallout(string fileName, string documentId, string country, List<DocumentAttribute> documentAttributes) {
        Transient string result = '';
        try {
            Transient GetDocumentRequest request = new GetDocumentRequest(fileName, documentId, country, documentAttributes);
            String jsonRequest = JSON.serialize(request);
            String endpoint = 'callout:GISDataPower_FPDMiddleware_DS_GetDocument';
            transient HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);  
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(jsonRequest);
            transient Http http = new Http();
            transient HTTPResponse res = http.send(req);
            system.debug('heap size after callout: ' + Limits.getHeapSize());
            return res.getBody();
            
            //result = (GetDocumentResponse) JSON.deserialize(res.getBody(), GetDocumentResponse.class);
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());   
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class DocumentAttribute {
        @AuraEnabled public string key;
        @AuraEnabled public string value;
        public DocumentAttribute(string key, string value) {
            this.key = key;
            this.value = value;
        }

    }
    public class SearchDocumentRequest{
        @AuraEnabled public string country;
        @AuraEnabled public string documentClass;
        @AuraEnabled public list<DocumentAttribute> documentAttributes;
        public SearchDocumentRequest(string country, string documentClass, list<DocumentAttribute> documentAttributes) {
            this.country = country;
            this.documentClass = documentClass;
            this.documentAttributes = documentAttributes;
        }

    }
    public class SearchDocumentResponse{
        @AuraEnabled public string status;
        @AuraEnabled public metadata metadata;
        @AuraEnabled public data data;
    }
    public class metadata{
        @AuraEnabled public integer total;
        @AuraEnabled public integer pageSize;
    }
    public class data{
        @AuraEnabled public List<DocumentWrapper> documents;
    }
    public class DocumentWrapper{
        @AuraEnabled public string fileName;
        @AuraEnabled public string fileType;
        @AuraEnabled public String title;
        @AuraEnabled public string documentId;
        @AuraEnabled public integer nativeFileSize;
        @AuraEnabled public datetime createdDate;
        @AuraEnabled public datetime updatedDate;
        @AuraEnabled public string dynamicIcon;
        @AuraEnabled public string createdDateString;
        @AuraEnabled public string updatedDateString;
        public DocumentWrapper(string fileName, string fileType, String title, string documentId, integer nativeFileSize, datetime createdDate, datetime updatedDate) {
            this.fileName = fileName;
            this.fileType = fileType;
            this.title = title;
            this.documentId = documentId;
            this.createdDate = createdDate;
            this.updatedDate = updatedDate;
            this.nativeFileSize = nativeFileSize;
            if (this.fileType.startswith('image')){
                this.fileType = 'image';
            }
            this.dynamicIcon = 'doctype:' +  this.fileType;
        }
    }
    public class GetDocumentRequest{
        @AuraEnabled public string fileName;
        @AuraEnabled public string documentId;
        @AuraEnabled public string country;
        @AuraEnabled public list<DocumentAttribute> documentAttributes;
        public GetDocumentRequest(string fileName, string documentId, string country, list<DocumentAttribute> documentAttributes) {
            this.fileName = fileName;
            this.documentId = documentId;
            this.country = country;
            this.documentAttributes = documentAttributes;
        }
    }
    public class GetDocumentResponse{
        @AuraEnabled public string fileName;
        @AuraEnabled public string pdfBytes;
    }
    public class initWrapper {
        @AuraEnabled public string countryName;
        @AuraEnabled public string contractName;
        public initWrapper(string countryName, string contractName) {
            this.countryName = countryName;
            this.contractName = contractName;
        }
    }
}