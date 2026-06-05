public class FN_ViewDocumentController {
    public attachment__c Document;
    public string SFdocId {get;set;}
    public boolean FNdocReceived {get;set;}
    public string SFdocName;
    public FN_Document_setting__mdt DocConfig;
    
    public FN_ViewDocumentController(apexPages.StandardController controller){
        FNdocReceived = false;
        Document = (attachment__c)controller.getRecord();
        Document = [select Name,FileNet_Document_Id__c,Document_Type__c from attachment__c where id=:document.id];
        SFdocName = document.Name;
        DocConfig = [select FN_Service_Account__c, FN_Admin_PII_Access__c, FN_Doc_Content_Type__c from FN_Document_setting__mdt where DeveloperName = 'FN_Doc_Configs'];

    }
     
    public pagereference downloadFileFromServer(){
        string FNfileId = document.FileNet_Document_Id__c;
        system.debug('file unique id is:'+FNfileId);
        
        //This code checks if the filenet document properties is available in SF documents before making callout to getdocument from filenet. 
        Folder SF_FN_DocumentsFolder = [SELECT Id, Name FROM Folder WHERE Name like 'SF_FN_Documents%' LIMIT 1];
        datetime onehourBefore = system.now().addHours(-1);
        list<document> SFdocs = [select Id, name From document Where folderid=:SF_FN_DocumentsFolder.Id and name like: '%'+SFdocName+'%' and createddate <: onehourBefore];

        
        system.debug('Filenet document properties found in SF documents:'+SFDocs.Size());
        if(SFDocs.Size()>0){
            FNdocReceived = true;
            SFdocId = SFDocs[0].id;
        }else{//if Filenet document properties are not available in SF documents then web service callout will be made to get document from filenet.
        
            user currentUser = [select country__c,CWS_ID__c from user where id=:userInfo.getUserId()];
            string userCountry = currentUser.country__c;
            string calloutReqBody;
            
            //This code verifies the user profile is in the list of profile names which has delegated admin access rights to view PII and Non-PII document types in FileNet systems.
            string userProfileName = [select name from profile where id=:userInfo.getProfileId()].name;
            list<string> AdminPIIAcessLst = DocConfig.FN_Admin_PII_Access__c.split(';');
            set<string> AdminPIIAcessSet = new set<string>(AdminPIIAcessLst );
            userProfileName = userProfileName.toLowerCase();
            
            if(document.Document_Type__c == 'PII' && AdminPIIAcessSet.contains(userProfileName)){
                calloutReqBody = '<GetDocument><Id>'+FNfileId+'</Id><UserId>'+DocConfig.FN_Service_Account__c+'</UserId><Source>'+'SFDC'+'</Source><Country>'+userCountry+'</Country></GetDocument>';
            }else if(document.Document_Type__c == 'PII' && !AdminPIIAcessSet.contains(userProfileName)){
                calloutReqBody = '<GetDocument><Id>'+FNfileId+'</Id><UserId>'+currentUser.CWS_ID__c+'</UserId><Source>'+'SFDC'+'</Source><Country>'+userCountry+'</Country></GetDocument>';
            }else if(document.Document_Type__c == 'No PII'){
                calloutReqBody = '<GetDocument><Id>'+FNfileId+'</Id><UserId>'+DocConfig.FN_Service_Account__c+'</UserId><Source>'+'SFDC'+'</Source><Country>'+userCountry+'</Country></GetDocument>';
            }
            
            HttpRequest req = new HttpRequest();
            HttpResponse res = new HttpResponse();
            Http http = new Http();
            
            req.setMethod('POST');
            req.setBody(calloutReqBody);
            req.setTimeout(120000);
            req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_GetDocument');
            system.debug('callout body = ' + req.getBody());
            try {
                res = http.send(req);
                System.debug('response status codes res.toString()'+res.toString());
                system.debug('response body res.getbody();'+res.getBody());
            } catch(System.CalloutException e) {
                System.debug('Callout error: '+ e);
                System.debug(res.toString());
                apexPages.addMessage(new ApexPages.Message(ApexPages.severity.ERROR, System.Label.FN_ViewDocument_Error));
                return null;
            }
            
            
            
            /*XMLDom xmlParser = new XMLDom(res.getBody());
            XMLDom.Element element = xmlParser.getElementByTagName('GetDocumentResponse');
            if(element != null)
            {
                string result = element.getValue('DocumentBytes');
                saveAttachment(result);
            }*/
            XmlDom doc = new XmlDom(res.getBody());
            XmlDom.Element[] elements = doc.getElementsByTagName('GetDocumentResponse');
            
            system.debug('response body' + res.getBody());
            system.debug('response elements' + elements);
            
            string responseMessage = elements[0].getValue('RESPONSE_MESSAGE');
            system.debug('response message' + responseMessage);
            string responseSeverity = elements[0].getValue('RESPONSE_SEVERITY');
            system.debug('response severity' + responseSeverity);
            if(elements.size()>0 && responseMessage == 'SUCCESS' && responseSeverity == 'INFO'){
                string result = elements[0].getValue('DocumentBytes');
                saveAttachment(result);
                FNdocReceived = true;
            }else if(responseMessage == 'Access denied' && responseSeverity == 'ERROR'){
                apexPages.addMessage(new ApexPages.Message(ApexPages.severity.ERROR, system.label.FN_View_Document_Error_Message));
            }
            else{
                apexPages.addMessage(new ApexPages.Message(ApexPages.severity.ERROR, responseMessage));
                
            }
        }//Main else block ends.
        
        return null;
    }
    public void saveAttachment(string doc){
        Blob data = EncodingUtil.base64Decode(doc);
        system.debug ('the respond blob size is: ' + data.size()); 
          
        Folder SF_FN_DocumentsFolder = [SELECT Id, Name FROM Folder WHERE Name like 'SF_FN_Documents%' LIMIT 1];
        system.debug('SF_FN_DocumentsFolder :'+SF_FN_DocumentsFolder);
        
        //This code verifies the attached file Extension is in the list of allowed file types and gets it's MIME/Content type from custom settings based on attached file type.
        
        Map<string,string> DocContentTypeMapping = new Map<string,string>();
        list<string> docContentTypeSplit = DocConfig.FN_Doc_Content_Type__c.split(';');
        for(string str:docContentTypeSplit){
            DocContentTypeMapping.put(str.substringBefore('=>'),str.substringAfter('=>'));
            system.debug('Document content type based on its type mapping:'+DocContentTypeMapping);
        }
        
        string ContentType;
        string fileType = Document.Name.substringAfterLast('.');
        fileType = fileType.toLowerCase();//map<string> is case sensitive.
        if(DocContentTypeMapping.containsKey(fileType)){
            ContentType = DocContentTypeMapping.get(fileType);
            system.debug('Document content type is: '+contentType+ ' Based on document Type : '+fileType);
        }else{
            ContentType = 'application/pdf';
        }
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = SFdocName;
        fileDoc.body = data;
        fileDoc.folderId = SF_FN_DocumentsFolder.Id;
        fileDoc.ContentType = ContentType;        
        upsert fileDoc;
        
        SFdocId = fileDoc.id;
        system.debug('document id is:'+SFdocid);
         
    }
    
    public void DeleteDcoumentCache(){
        //This batch clears all the Filenet document properties stored inside SF documents upto last 1 hour.
        FN_DocumentsBatch b = new FN_DocumentsBatch();
        database.executebatch(b);
        //batch ends. 
        
    }
}