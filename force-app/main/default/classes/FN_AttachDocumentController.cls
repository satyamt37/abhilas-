public class FN_AttachDocumentController {
    public string selectedOption{get; set;}
    public boolean grayout {get;set;}
    public string DocType {get; set;}
    public boolean isPII;
    public string fileName {get;set;}
    public transient blob ufile {get;set;}
    public Id parentRecordId{get;set;}
    public string DocCountry {get;set;}
    public user DocUser {get;set;}
    public Schema.sobjectType DocSobjectType;
    public boolean isIPaddressValid {get;set;}
    public FN_Document_setting__mdt DocConfig;
    
    public FN_AttachDocumentController(apexPages.StandardSetController setCont){
        grayout = true;
        parentRecordId = Id.valueof(ApexPages.CurrentPage().getParameters().get('id'));
        DocSobjectType = parentRecordId.getsobjecttype();
        system.debug('Document Uploaded from '+DocSobjectType +' Object.');
        DocUser= [select CWS_ID__c,Country__c from user where id=:userInfo.getUserId()];
        DocCountry = DocUser.country__c;
        system.debug('DocCountry:'+DocCountry);

        DocConfig = [select FN_Service_Account__c, FN_Related_Obj_field_Mappings__c, FN_Admin_PII_Access__c, FN_Doc_Content_Type__c, FN_IP_Address_Allowed__c from FN_Document_setting__mdt where DeveloperName = 'FN_Doc_Configs'];

        
        isIPaddressValid = validateIPAddress();
        if(!isIPaddressValid){
            this.addMessage(ApexPages.Severity.WARNING, system.Label.FN_IP_Address_Warning);
        }
        system.debug('gray out in constructor:'+grayout);
    }
    
    public void verifyUserSelection(){
        system.debug('selectedOption:'+selectedOption);
        if (selectedOption != null){
            grayout = false;
        }
        if(selectedOption == 'YES'){
            DocType = 'PII';
            isPII = true;
        }else{
            DocType = 'No PII';
            isPII = false;
        }
    }
    
    
    
    public PageReference uploadfile(){
    
        string query;
        sObject sobj;
       
        PageReference result = ApexPages.currentPage();
        system.debug('file size:'+ufile.size());
        if (ufile.size()>5242880){
            this.addMessage(ApexPages.Severity.ERROR, system.Label.FN_File_Too_Large);
            return result;
        }
        if (DocUser.CWS_ID__c == '' || DocUser.CWS_ID__c == null){
            this.addMessage(ApexPages.Severity.ERROR, system.Label.FN_CWS_ID_Required);
            return result;
        }
        if (filename.length()>=79){
            this.addMessage(ApexPages.Severity.ERROR, system.label.FN_File_Name_Large);
            return result; 
        }
        
        
        //This code verifies the attached file Extension is in the list of allowed file types and gets it's MIME/Content type from custom settings based on attached file type.
        
        Map<string,string> DocContentTypeMapping = new Map<string,string>();
        list<string> docContentTypeSplit = DocConfig.FN_Doc_Content_Type__c.split(';');
        for(string str:docContentTypeSplit){
            DocContentTypeMapping.put(str.substringBefore('=>'),str.substringAfter('=>'));
            system.debug('Document content type based on its type mapping:'+DocContentTypeMapping);
        }
        
        string fileExtension = filename.substringAfterLast('.');
        fileExtension = fileExtension.toLowerCase();//map<string> is case sensitive.
        if(!DocContentTypeMapping.containsKey(fileExtension)){
            this.addMessage(ApexPages.Severity.ERROR, system.label.FN_File_Type_Not_Supported);
            return result;
        }
                
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        Http http = new Http();
        
        req.setMethod('POST');
        req.setTimeout(120000);
        system.debug('before callout:'+Limits.getHeapSize());
        String encodedfilename = EncodingUtil.urlEncode(filename, 'UTF-8'); // ALM 2351 - Allow file names with &, <, >, ' - SM     
        // Base64 encode first, then free the blob before building the full XML body
        String base64Content = '<SaveDocument><DocumentBytes>'+EncodingUtil.base64Encode(ufile);
        ufile = null; // free blob from heap before body string allocation
        system.debug('heap after base64:'+limits.getHeapSize());
        
        
        string body = '</DocumentBytes><DocTitle>'+encodedfilename+'</DocTitle><IsPII>'+isPII+'</IsPII><Country>'+DocCountry+'</Country><Source>'+'SFDC'+'</Source><Properties><Property><Key>'+'country'+'</Key><Value>'+DocCountry+'</Value></Property><Property><Key>'+'SFID'+'</Key><Value>'+parentRecordID+'</Value></Property><property><key>'+'SFDCObject'+'</key><value>'+DocSobjectType+'</value></property><property><key>'+'UploadedBy'+'</key><value>'+DocUser.CWS_ID__c+'</value></property></Properties></SaveDocument>';
        
        system.debug('heap after body:'+limits.getHeapSize());
        req.setBody(base64Content+body);
        body= null;base64Content = null; // free intermediate string
        system.debug('after callout:'+Limits.getHeapSize());
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_SaveDocument');
        system.debug('Doc Country upload file :'+DocCountry);
        //system.debug('request = ' + req.getBody());
        
        try {
            res = http.send(req);
            if(res.getStatusCode() != 200){
                this.addMessage(ApexPages.Severity.Error, 'Service is Temporarily Unavailable' );
                return null;
        }
            System.debug(res.toString());
        } catch(System.CalloutException e) {
            System.debug('Callout error: '+ e.getMessage());
            System.debug(res.toString());
            this.addMessage(ApexPages.Severity.Error, e.getMessage() );
            return null;
        }

        /*XmlDom responseDoc = new XmlDom(res.getBody());
        system.debug('response body' + res.getBody());
        XmlDom.Element[] ResponseElements = responseDoc.getElementsByTagName('SaveDocumentResponse');
        system.debug('response elements' + ResponseElements[0]);
        string responseElementID = ResponseElements[0].getvalue('Id');
        system.debug('response element Id' + responseElementID);  */      
        
        Dom.Document doc = res.getBodyDocument();
        Dom.XMLNode SaveResponse = doc.getRootElement();
        string responseID;
        string responseMessage = '';
        string responseSeverity;
        
        for (Dom.XMLNode child : SaveResponse.getChildElements()) {
            if (child.getName() == 'Id'){
                responseID = child.getText().trim();
            }
            if (child.getName() == 'RESPONSE_MESSAGE'){
                responseMessage = child.getText().trim();
            }
            if(child.getName() == 'RESPONSE_SEVERITY'){
                responseSeverity = child.getText().trim();
            }
        }
        system.debug ('reponse id = ' + responseID);
        system.debug ('reponse message = ' + responseMessage);
        system.debug ('reponse severity = ' + responseSeverity);
        if(responseID != null || responseID !=''){//responseMessage == 'SUCCESS' && responseSeverity == 'INFO'          
            //saving the uploaded document metada as a related record.
            
            //This code is to get the attachment object lookup field name and lookup field related object name dynamically from custom metadata type.
            string lookupfiledName;
            Map<string,string> ObjectFieldMapping = new Map<string,string>();
            
            list<string> ObjectFieldMapping_Lst = DocConfig.FN_Related_Obj_field_Mappings__c.split(';');
            
            for(string ObjectFieldMap:ObjectFieldMapping_Lst){
                ObjectFieldMapping.put(ObjectFieldMap.substringBefore('=>'),ObjectFieldMap.substringAfter('=>'));
                system.debug('Related Object and its lookup Field mapping:'+ObjectFieldMapping);
            }
            
            //This code is to assign the attachment object lookup field with its parent record id to display attachment record as related list for that specific parent record only.
            string ObjectName = String.valueOf(DocSobjectType);
            ObjectName = ObjectName.toLowerCase();//map<string> is case sensitive.
            if(ObjectFieldMapping.containsKey(ObjectName)){
                lookupfiledName = ObjectFieldMapping.get(ObjectName);
                system.debug('Lookup field name:'+lookupfiledName);
            }
            
            Attachment__c att = new Attachment__c (name = filename, FileNet_Document_Id__c = responseId, Document_Type__c = DocType, Document_UploadedBy__c = DocUser.id, Document_Country__c = DocCountry);
            att.put(lookupfiledName,parentrecordId);
            insert att;
            
            PageReference pg = new PageReference('/'+parentRecordId);
            pg.setRedirect(true);
            return pg; 
        }else{
            this.addMessage(ApexPages.Severity.Error, 'Error Occured: ' + responseMessage );
        }
        return result;
    }    
    
    private void addMessage(ApexPages.Severity severity,String message)
    {
        ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
        ApexPages.addMessage(myMsg);
    }
    
    public boolean validateIPAddress() {
        string ipAddress = '';
        // True-Client-IP has the value when the request is coming via the caching integration
        ipAddress = ApexPages.currentPage().getHeaders().get('True-Client-IP');
        if(ipAddress == '' || ipAddress == null){
            ipAddress = ApexPages.currentPage().getHeaders().get('X-Salesforce-SIP');
        } // Get IP Address when there is no caching - sandbox, Dev, Secure URL's
         if (ipAddress == '' || ipAddress == null) {
             ipAddress = ApexPages.currentPage().getHeaders().get('X-Forwarded-For');
         } // get IP address from standard header if proxy in use
        System.debug('User IP Address: ' + ipAddress);
        
        list<string> allowedIPaddresses_lst = DocConfig.FN_IP_Address_Allowed__c.split(';');
        
        for(string allowedIP:allowedIPaddresses_lst){
            if(allowedIP == ipAddress){
                return true;
            }
        }
        
        return false;
        
    }  
    
}