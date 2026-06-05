public class FN_DeleteDocumentController {
    public Attachment__c attachment{get;set;}
    public string parentRecordId {get;set;}
    
    public FN_DeleteDocumentController(apexPages.StandardController controller){
        attachment = (Attachment__c)Controller.getRecord();
        system.debug('attachment :'+attachment);
        
        
        string delRetURLdecode = EncodingUtil.urlDecode(apexPages.currentPage().getParameters().get('retURL'), 'UTF-8');
        system.debug('FN Dcoument metadata delete return URL: ' + delRetURLdecode);
        parentRecordId = delRetURLdecode.substringAfterLast('/');
		system.debug('parent record id is:'+parentRecordId);        
        
         
         
    }
    
    public PageReference deleteAttachment(){       
        FN_Document_setting__mdt DocConfig = [select FN_Service_Account__c, FN_Admin_PII_Access__c, FN_Doc_Content_Type__c from FN_Document_setting__mdt where DeveloperName = 'FN_Doc_Configs'];
        //This code verifies the user profile is in the list of profile names which has delegated admin access rights to view PII and Non-PII document types in FileNet systems.
        
        attachment = [select FileNet_Document_Id__c from Attachment__c where id=:attachment.Id];
        system.debug('attachment :'+attachment);
        
        string fileId = attachment.FileNet_Document_Id__c;
        System.debug('file unique id is:'+fileid);
        
        string userCountry = [select country__c from user where id=:userInfo.getUserId()].country__c;
        
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        Http http = new Http();
        req.setMethod('POST');
        req.setTimeout(120000);
        req.setBody('<DeleteDocument><Id>'+fileId+'</Id><UserId>'+ DocConfig.FN_Service_Account__c +'</UserId><Source>'+'SFDC'+'</Source><Country>'+userCountry+'</Country></DeleteDocument>');
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_DeleteDocument');
        system.debug('request = ' + req.getBody());
        try {
            res = http.send(req);
            System.debug(res.toString());
            
            
            Dom.Document doc = res.getBodyDocument();
            
            //Retrieve the root element for this document.
            Dom.XMLNode DeleteDocRespElement = doc.getRootElement();
            string deleteDocRespMessage;
            string deleteDocRespSeverity;
            
            list<dom.XmlNode> deleteDocChildElements = deletedocrespelement.getChildElements();
            for(dom.XmlNode childNode:deleteDocChildElements){
                deleteDocRespMessage = childNode.getChildElement('RESPONSE_MESSAGE', null).getText();
                deleteDocRespSeverity = childNode.getChildElement('RESPONSE_SEVERITY', null).getText();
            }
            system.debug('Delete document response message:'+deleteDocRespMessage);
            system.debug('Delete document response Severity:'+deleteDocRespSeverity);
            
            if(deleteDocRespMessage == 'SUCCESS' && deleteDocRespSeverity != 'ERROR'){
                delete attachment;
                database.emptyRecycleBin(attachment);//this will delete the attachment from recycle bin also.
                PageReference pg = new PageReference('/'+parentRecordId);
                pg.setRedirect(true);
                return pg;
            }else{
                apexPages.addMessage(new ApexPages.Message(ApexPages.severity.ERROR, deleteDocRespMessage));
            }
            
        } catch(System.CalloutException e) {
            System.debug('Callout error: '+ e); 
            System.debug(res.toString());
            apexPages.addMessage(new ApexPages.Message(ApexPages.severity.ERROR, e.getMessage()));
            return null;
        }      
        return null;
    }
    
}