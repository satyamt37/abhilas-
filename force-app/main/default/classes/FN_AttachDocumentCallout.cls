public class FN_AttachDocumentCallout implements Queueable, Database.AllowsCallouts {

    private Id contentVersionId;
    private String filename;
    private Boolean isPII;
    private String docType;
    private String docCountry;
    private Id uploadedByUserId;
    private String cwsId;
    private Id parentRecordId;
    private String sobjectTypeName;

    public FN_AttachDocumentCallout(Id contentVersionId, String filename, Boolean isPII, String docType, String docCountry, Id uploadedByUserId, String cwsId, Id parentRecordId, String sobjectTypeName) {
        this.contentVersionId = contentVersionId;
        this.filename = filename;
        this.isPII = isPII;
        this.docType = docType;
        this.docCountry = docCountry;
        this.uploadedByUserId = uploadedByUserId;
        this.cwsId = cwsId;
        this.parentRecordId = parentRecordId;
        this.sobjectTypeName = sobjectTypeName;
    }

    public void execute(QueueableContext context) {
        ContentVersion cv = [SELECT VersionData FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        String base64Content = EncodingUtil.base64Encode(cv.VersionData);
        cv = null; // free blob from heap

        String encodedfilename = EncodingUtil.urlEncode(filename, 'UTF-8');
        String body = '<SaveDocument><DocumentBytes>'+base64Content+'</DocumentBytes><DocTitle>'+encodedfilename+'</DocTitle><IsPII>'+isPII+'</IsPII><Country>'+docCountry+'</Country><Source>SFDC</Source><Properties><Property><Key>country</Key><Value>'+docCountry+'</Value></Property><Property><Key>SFID</Key><Value>'+parentRecordId+'</Value></Property><property><key>SFDCObject</key><value>'+sobjectTypeName+'</value></property><property><key>UploadedBy</key><value>'+cwsId+'</value></property></Properties></SaveDocument>';
        base64Content = null; // free from heap

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setTimeout(120000);
        req.setBody(body);
        body = null; // free from heap
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_SaveDocument');

        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
            req = null; // free from heap
            if (res.getStatusCode() != 200) {
                System.debug('FileNet callout failed with status: ' + res.getStatusCode());
                cleanupContentVersion();
                return;
            }
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e.getMessage());
            cleanupContentVersion();
            return;
        }

        Dom.Document doc = res.getBodyDocument();
        Dom.XMLNode SaveResponse = doc.getRootElement();
        String responseID;
        String responseMessage = '';

        for (Dom.XMLNode child : SaveResponse.getChildElements()) {
            if (child.getName() == 'Id') {
                responseID = child.getText().trim();
            }
            if (child.getName() == 'RESPONSE_MESSAGE') {
                responseMessage = child.getText().trim();
            }
        }

        if (responseID != null && responseID != '') {
            FN_Document_setting__mdt DocConfig = [SELECT FN_Related_Obj_field_Mappings__c FROM FN_Document_setting__mdt WHERE DeveloperName = 'FN_Doc_Configs'];
            String lookupFieldName;
            Map<String,String> ObjectFieldMapping = new Map<String,String>();
            for (String ObjectFieldMap : DocConfig.FN_Related_Obj_field_Mappings__c.split(';')) {
                ObjectFieldMapping.put(ObjectFieldMap.substringBefore('=>'), ObjectFieldMap.substringAfter('=>'));
            }
            String objectName = sobjectTypeName.toLowerCase();
            if (ObjectFieldMapping.containsKey(objectName)) {
                lookupFieldName = ObjectFieldMapping.get(objectName);
            }

            Attachment__c att = new Attachment__c(
                Name = filename,
                FileNet_Document_Id__c = responseID,
                Document_Type__c = docType,
                Document_UploadedBy__c = uploadedByUserId,
                Document_Country__c = docCountry
            );
            att.put(lookupFieldName, parentRecordId);
            insert att;
        } else {
            System.debug('FileNet upload failed. Response message: ' + responseMessage);
        }

        // Clean up the temporary ContentVersion
        cleanupContentVersion();
    }

    private void cleanupContentVersion() {
        List<ContentVersion> cvList = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        if (!cvList.isEmpty()) {
            delete [SELECT Id FROM ContentDocument WHERE Id = :cvList[0].ContentDocumentId];
        }
    }
}