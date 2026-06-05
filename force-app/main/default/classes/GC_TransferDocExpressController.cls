public with sharing class GC_TransferDocExpressController {
    public final static String DOC_EXPRESS = 'DocExpress_SMC';
    private final static String CUSTOMER_DOCUMENTS = 'CUSTOMER DOCUMENTS';
    private final static String SFDC = 'SFDC';
    public static final Id smcReplyRecordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('SMC Reply').getRecordTypeId();

    // Depending on the country, we will use different folder names on doc express side.
    // The keys are grouped by region. If the country of the current user is Italy, they will use the MED-SMC fodler.
    // The groupMap is populated from the custom metadata SMC_DocExpress_CountryGroup__mdt
    // and the structure will be like :
    //  'MX-SMC' => new Set<String>{'BS', 'BZ' }
    //  'MED-SMC' => new Set<String>{'IT', 'ES', 'PT'}
    private static Map<String, Set<String>> getGroupMapFromMetadata() {
        Map<String, Set<String>> groupMap = new Map<String, Set<String>>();
        for (SMC_DocExpress_CountryGroup__mdt mdt : [
            SELECT Region_Key__c, Country_Codes__c FROM SMC_DocExpress_CountryGroup__mdt
        ]) {
            Set<String> countries = new Set<String>();
            if (String.isNotBlank(mdt.Country_Codes__c)) {
                for (String code : mdt.Country_Codes__c.split(',')) {
                    countries.add(code.trim());
                }
            }
            groupMap.put(mdt.Region_Key__c, countries);
        }
        return groupMap;
    }

    private static Map<String, String> getKeysForCountry(String countryCode) {
        Map<String, SMC_DocExpress_CountryKeyMapping__mdt> mappingByCountry = new Map<String, SMC_DocExpress_CountryKeyMapping__mdt>();
        // query  for one country code and the default one
        List<SMC_DocExpress_CountryKeyMapping__mdt> mappings = [
            SELECT Country_Code__c, CustomerID_Key__c, Year_Key__c, CustomerName_Key__c, CustomerDocumentType_Key__c
            FROM SMC_DocExpress_CountryKeyMapping__mdt
            WHERE Country_Code__c IN :new Set<String>{countryCode, 'default'}
        ];

        // if getKeysforCountry(countrycode) is empty we should try with getkeysforCountry('default'). 
        // If even the default is empty, we throw an exception.
        if (mappings.isEmpty()) {
            throw new AuraHandledException('No keys found in SMC_DocExpress_CountryKeyMapping__mdt ');
        }

        // Create a map of keys for the specified country code
        for (SMC_DocExpress_CountryKeyMapping__mdt mapping : mappings) {
            mappingByCountry.put(mapping.Country_Code__c, mapping);
        }

        // Get the keys for the specified country code or default if not found
        SMC_DocExpress_CountryKeyMapping__mdt countryMapping = mappingByCountry.get(countryCode);
        if (countryMapping == null) {
            countryMapping = mappingByCountry.get('default');
        }

        // Return the keys as a map
        return new Map<String, String>{
            'CustomerID' => countryMapping.CustomerID_Key__c,
            'Year' => countryMapping.Year_Key__c,
            'CustomerName' => countryMapping.CustomerName_Key__c,
            'CustomerDocumentType' => countryMapping.CustomerDocumentType_Key__c
        };
    }

@AuraEnabled
public static void updateFileTransferStatus(String messageId) {
   
    messageId = String.escapeSingleQuotes(messageId);

    try {
        List<SObject> smcAccess = AccessControllUtil.AccessCheck(messageId);
        if (smcAccess.isEmpty()) {
            throw new AuraHandledException(System.Label.GC_Insufficient_access);
        }

        MCF_Secure_Message_Center__c mSMC = [
            SELECT Id, RecordTypeId
            FROM MCF_Secure_Message_Center__c
            WHERE Id = :messageId
            LIMIT 1
        ];

        if (mSMC.RecordTypeId == smcReplyRecordTypeId) {
            mSMC.Customer_Files_Transferred_to_DocEx__c = true;
           
             update as USER mSMC;
            }
        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }


    @AuraEnabled
    public static List<FileDataWrapper> getFilesToUpload(Id fileId){
        try {
            Set<Id> contentDocIdSet = new Set<Id>();
            List<FileDataWrapper> uploadedFilesList = new List<FileDataWrapper>();
            for(ContentDocumentLink cdLink: [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=: fileId
                                                with USER_MODE
                                            ]) {
                contentDocIdSet.add(cdLink.ContentDocumentId);
            }
            
            if(!contentDocIdSet.isEmpty()) {
                for(ContentVersion cvObj: [SELECT Id, Title, FileExtension, ContentSize FROM ContentVersion WHERE ContentDocumentId IN: contentDocIdSet AND Uploaded_to_DocExpress__c= false with USER_MODE]) {
                    FileDataWrapper fileWrapperObj = new FileDataWrapper();
                    fileWrapperObj.Id = cvObj.Id;
                    fileWrapperObj.title = cvObj.Title;
                    fileWrapperObj.extension = cvObj.FileExtension;
                    fileWrapperObj.size = GC_OCA_Global_FileUploadController.fileSizeToString(cvObj.ContentSize);
                    uploadedFilesList.add(fileWrapperObj);
                }
            }
            return uploadedFilesList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    @AuraEnabled
    public static List<FileDataWrapper> sendFileToDocExpress(String token) {//String secureMessageId, String cvId, String existingFilesList){
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

        //Removed the system debug on decryptedString for security as part of UserStory#52553 
       
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            return null;
        }
        system.debug(payloadMap + 'payloadMap');

        // Extract and cast the values
        String fileId = (String) payloadMap.get('secureMessageId');
        String cvId = (String) payloadMap.get('cvId');
        String existingFilesList = (String) payloadMap.get('existingFilesList');



        try {
            List<FileDataWrapper> fileList = (List<FileDataWrapper>)JSON.deserialize(existingFilesList, List<FileDataWrapper>.class);
            String documentType;
            String documentFolder;
            
            MCF_Secure_Message_Center__c secureMessageObj = [SELECT Id, Name, OwnerId, Account_Country__c,Account__c,Account__r.Name FROM MCF_Secure_Message_Center__c WHERE Id=:fileId ][0];
            String countryName = secureMessageObj.Account_Country__c;
            

            List<SMC_DocExpress__mdt> docExpressConfig = [Select Folder_Name__c,Path__c FROM SMC_DocExpress__mdt WHERE developerName =: DOC_EXPRESS ]; 
                    
            // Map<String,String> mapNameValue = new Map<String,String>();
            if(!docExpressConfig.isEmpty()){
               documentFolder = docExpressConfig[0].Folder_Name__c;
            } else {
                throw new AuraHandledException('DocExpress custom Metadata not found');
            }
            
            ContentVersion cvObj = [SELECT Id, VersionData, PathOnClient FROM ContentVersion WHERE Id=: cvId][0];
            
            String response = uploadFileToDocExpress(cvObj.VersionData, cvObj.PathOnClient, secureMessageObj, documentFolder);
            if(response == 'SUCCESS'){
                System.debug('File uploaded to DocExpress successfully');
                for(FileDataWrapper fileObj: fileList){
                    if(fileObj.Id == cvId){
                        fileObj.sentToDocExpress = true;
                    }
                }
                // The transactions as been completed so we don't need to keep the file in Salesforce
                GC_TransferDocExpressHelper.deleteFile(cvId);

            } else {
                throw new AuraHandledException(response);
            }
           
            return fileList;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void sendAllFilesToDocExpress(String token) {//String secureMessageId, String cvId, String existingFilesList){
        GC_TransferDocExpressQueueable job = new GC_TransferDocExpressQueueable(token);
        System.enqueueJob(job);
    }   
  
    public static String uploadFileToDocExpress(blob ufile, String filename, MCF_Secure_Message_Center__c secureMessageObj, String documentFolder){
        String response;
        string DocCountry = secureMessageObj.Account_Country__c;
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        Http http = new Http();
        
        req.setMethod('POST');
        req.setTimeout(120000);
        String encodedfilename = EncodingUtil.urlEncode(filename, 'UTF-8'); // ALM 2351 - Allow file names with &, <, >, ' - SM    
        String body;
       
        Integer propYear = Integer.valueOf(Date.today().year());
        
         Map<String, String> keys = getKeysForCountry(DocCountry);
       
        body = '<SaveDocument>' +
            '<DocumentBytes>' + EncodingUtil.base64Encode(ufile) + '</DocumentBytes>' +
            '<DocTitle>' + filename + '</DocTitle>' + 
            '<Country>' + getCountryCodeMW(DocCountry) + '</Country>' +
            '<Source>' + SFDC + '</Source>' +
            '<Folder>' + documentFolder + '</Folder>' + 
            '<Properties>' +
                '<Property>' +
                    '<Key>' + keys.get('CustomerID') + '</Key>' +
                    '<Value>' + secureMessageObj.Name + '</Value>' +
                '</Property>' +
                '<Property>' +
                    '<Key>' + keys.get('Year') + '</Key>' +
                    '<Value>' + propYear + '</Value>' +
                '</Property>' +
                '<Property>' +
                    '<Key>' + keys.get('CustomerName') + '</Key>' +
                    '<Value>' + secureMessageObj.Account__r.Name + '</Value>' +
                '</Property>' +
                '<Property>' +
                    '<Key>' + keys.get('CustomerDocumentType') + '</Key>' +
                    '<Value>' + CUSTOMER_DOCUMENTS + '</Value>' +
                '</Property>' +
            '</Properties>' +
        '</SaveDocument>';
     
        
        req.setBody(body); 
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_SaveDocument');
        res = http.send(req);
        system.debug('Response ~~~:' +res.getStatusCode());
        // Doc Express responds with 200 even if there is an error so we need to check the RESPONSE_MESSAGE
        // if everything goes as expected we will get a SUCCESS message, otherwise we will get an error message
        if(res.getStatusCode() == 200){
            XmlDom responseDoc = new XmlDom(res.getBody());
            XmlDom.Element[] ResponseElements = responseDoc.getElementsByTagName('SaveDocumentResponse');
            string responseMessage = ResponseElements[0].getvalue('RESPONSE_MESSAGE');
    
            system.debug('response element Id' + responseMessage); 
            if(responseMessage == 'SUCCESS'){
                response = 'SUCCESS';
            } else {
                response = responseMessage;
                System.debug('Failed with error : ' + responseMessage);
            } 
        }
        
        return response;
    }
 
    public static String getCountryCodeMW(String countryCode) {
        Map<String, Set<String>> groupMap = getGroupMapFromMetadata();
        for(String key : groupMap.keySet()) {
            if(groupMap.get(key).contains(countryCode)) {
                return key;
            }
        }
        return countryCode + '-SMC';
    }

    @AuraEnabled
    public static String getTimeOutDurationForDocExpress() {
        // get the timeout duration from custom metadata or return a default value
        List<SMC_DocExpress__mdt> docExpressConfig = [Select TimeOutDuration__c FROM SMC_DocExpress__mdt WHERE developerName =: DOC_EXPRESS ];
        if(!docExpressConfig.isEmpty() && docExpressConfig[0].TimeOutDuration__c != null) {
            return String.valueOf(docExpressConfig[0].TimeOutDuration__c);
        } else {
            return '5000';
        }
    }

    public class FileDataWrapper{
        @AuraEnabled public String Id;
        @AuraEnabled public String title;
        @AuraEnabled public String extension;
        @AuraEnabled public String size;
        @AuraEnabled public Boolean sentToDocExpress;
        @AuraEnabled public String documentFolder;
        @AuraEnabled public String documentType;
        
        public FileDataWrapper() {
            sentToDocExpress = false;
        }
    }

    public class FileWrapper {
        @AuraEnabled
        public String documentId { get; set; }
        @AuraEnabled
        public String contentVersionId { get; set; }
        @AuraEnabled
        public String name { get; set; }
        @AuraEnabled
        public String type { get; set; }
        @AuraEnabled
        public String status { get; set; }
        
        public FileWrapper(String documentId, String contentVersionId, String name, String type, String status) {
            this.documentId = documentId;
            this.contentVersionId = contentVersionId;
            this.name = name;
            this.type = type;
            this.status = status;
        }
    }
    
    public Class FileUploadWrapper{
        public List<File> files;
        public Id fileId;
        public List<Id> documentIds;     
    }
    
    public Class File{
        public  String name;
        public  Id documentId;
        public Id contentVersionId;
        public  Id contentBodyId;
        public  String mimeType;
    }
    

}