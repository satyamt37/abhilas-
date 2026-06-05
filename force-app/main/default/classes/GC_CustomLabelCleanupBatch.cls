global with sharing class GC_CustomLabelCleanupBatch implements Database.Batchable<GC_CustomLabelCleanupBatch.BatchIteration>, Database.AllowsCallouts, Database.Stateful {
    private Set<String> allLabels = new Set<String>();
    private Set<String> foundLabels = new Set<String>();
    private List<String> missingMetadata = new List<String>();
    private Id bulkApiResultId;
    private Boolean reinitializeBatch = false; // sets to true if batch size is greater than 1
    private Integer queryLimit = 20000; // only needed for tests so set this high
    private Integer splitSize = 100000; // for splitting text -- need to set lower for tests to avoid heap size limit
    private List<String> validContexts = getValidContexts();
    private Map<String, String> exceptions = new Map<String, String>();
    private String passedInContext;
    private String passedInMetaName;

    @TestVisible private static String toolingApiEndpoint = GC_CustomLabelCleanupSetting__mdt.getInstance('ToolingApiEndpoint').Value__c;
    @TestVisible private static String bulkApiEndpoint = GC_CustomLabelCleanupSetting__mdt.getInstance('BulkApiEndpoint').Value__c;
    private static String baseURL = 'callout:GC_CustomLabelCleanupToolingAndBulkAPI/';
    
    // used for handling Custom Metadata and avoiding queries inside a loop
    private Map<String, List<GC_CustomLabelCleanupBatch.CustomMetadataField>> customMetadataTypeMap = new Map<String, List<GC_CustomLabelCleanupBatch.CustomMetadataField>>();
    private List<String> customMetaDataTypes = new List<String>();

    // regular expressions for searching the codebase
    private static List<GC_CustomLabelCleanupBatch.RegExPattern> regExpPatterns = generatePatterns();
    private static String getLabelTranslationRegExp = '\'c\\.getLabelTranslation\''; // use this to find aura components calling this method
    private static String getLabelTranslationValuesRegExp = 'allLabels[ \\t]{0,}=[ \\t]{0,}\\[([^\\]]+)\\]'; // then use this to find the lists of custom labels passed in
    
    global GC_CustomLabelCleanupBatch() {
        this.allLabels = new Set<String>();
        this.foundLabels = new Set<String>();
        this.exceptions = new Map<String, String>();
        this.missingMetadata = new List<String>();
        String baseQuery = 'SELECT Name FROM ExternalString WHERE NamespacePrefix=null';
        this.makeToolingApiCallout(toolingApiEndpoint + '?q=' + EncodingUtil.urlEncode(baseQuery, 'UTF-8'), 'ExternalString');
        // System.debug('****all labels****' + this.allLabels.size());
        this.initCustomMetadataTypes();
        this.makeBulkApiCallout(); // make the initial callout right away so we can process the results when we're finished
        // System.debug('****bulkApiResultId****' + this.bulkApiResultId);
        this.validContexts = getValidContexts();
        if(Test.isRunningTest()){
            this.queryLimit = 5; // limit our results for test classes
            this.splitSize = 10000; // to avoid heap size limit
        }
    }

    global GC_CustomLabelCleanupBatch(String context){
        this();
        if(String.isNotBlank(context) && this.validContexts.contains(context)){
            this.passedInContext = context;
            this.validContexts = new List<String>{context};
        }
    }

    global GC_CustomLabelCleanupBatch(String context, String metadataType){
        this(context);
        if(String.isNotBlank(context) && context == 'CustomMetadataValues' && String.isNotBlank(metadataType) && this.customMetaDataTypes.contains(metadataType)){
            this.passedInMetaName = metadataType;
            this.customMetadataTypes = new List<String>{metadataType};
        }
    }

    global Iterable<GC_CustomLabelCleanupBatch.BatchIteration> start(Database.BatchableContext bc){
        return new GC_CustomLabelCleanupBatch.BatchIterable(this.validContexts, this.customMetadataTypes);
    }

    global void execute(Database.BatchableContext BC, List<Object> scope){
        if(scope.size() <= getMaxBatchSize() && ! this.reinitializeBatch){
            GC_CustomLabelCleanupBatch.BatchIteration itn = (GC_CustomLabelCleanupBatch.BatchIteration) scope[0];
            if(validContexts.contains(itn.currentContext)){
                // System.debug('currentContext=' + itn.currentContext);
                switch on itn.currentContext {
                    when 'MetadataComponentDependencyFlow' {
                        String baseQuery = 'SELECT RefMetadataComponentName FROM MetadataComponentDependency ' + 
                                        'WHERE RefMetadataComponentType=\'CustomLabel\' AND MetadataComponentType=\'Flow\'';
                        this.makeToolingApiCallout(toolingApiEndpoint + '?q=' + EncodingUtil.urlEncode(baseQuery, 'UTF-8'), itn.currentContext);
                    }
                    when 'LightningComponentResource' {
                        String baseQuery =  'SELECT Id, Source FROM LightningComponentResource ' + 
                                            'WHERE LightningComponentBundle.NamespacePrefix=null AND Format=\'js\'';
                        this.makeToolingApiCallout(toolingApiEndpoint + '?q=' + EncodingUtil.urlEncode(baseQuery, 'UTF-8'), itn.currentContext);
                    }
                    when 'ApexClass' {
                        for(ApexClass c : [SELECT Name, Body FROM ApexClass WHERE NamespacePrefix = null WITH USER_MODE LIMIT :queryLimit]){
                            this.processSoqlResult(c.Body);
                        }
                    }
                    when 'ApexComponent' {
                        for(ApexComponent c : [SELECT Name, Markup FROM ApexComponent WHERE NamespacePrefix = null WITH USER_MODE LIMIT :queryLimit]){
                            this.processSoqlResult(c.Markup);
                        }
                    }
                    when 'ApexPage' {
                        for(ApexPage p : [SELECT Name, Markup FROM ApexPage WHERE NamespacePrefix = null WITH USER_MODE LIMIT :queryLimit]){
                            this.processSoqlResult(p.Markup);
                        }
                    }
                    when 'ApexTrigger' {
                        for(ApexTrigger t : [SELECT Name, Body FROM ApexTrigger WHERE NamespacePrefix = null WITH USER_MODE LIMIT :queryLimit]){
                            this.processSoqlResult(t.Body);
                        }
                    }
                    when 'AuraDefinition' {
                        for(AuraDefinition d : [
                            SELECT Source FROM AuraDefinition 
                            WHERE AuraDefinitionBundle.NamespacePrefix = null AND Format IN ('XML', 'JS') WITH USER_MODE LIMIT :queryLimit
                        ]){
                            this.processSoqlResult(d.Source);
                        }
                    }
                    when 'EmailTemplate' {
                        for(EmailTemplate t : [
                            SELECT Name, Markup FROM EmailTemplate 
                            WHERE NamespacePrefix = null AND TemplateType = 'visualforce' WITH USER_MODE LIMIT :queryLimit
                        ]){
                            this.processSoqlResult(t.Markup);
                        }
                    }
                    when 'CustomMetadataValues' {
                        this.processCustomMetadata(itn.currentMetadataType);
                    }
                }
            }
        } else {
            this.reinitializeBatch = true;
            GC_CustomLabelCleanupBatchTest.reinitializeBatch = true;
        }
    }

    global void finish(Database.BatchableContext bc){
        if(this.reinitializeBatch){
            GC_CustomLabelCleanupBatch myBatch = new GC_CustomLabelCleanupBatch();
            if(! Test.isRunningTest()) Database.executeBatch(myBatch, getMaxBatchSize()); // batch size has to be 1
            return;
        }
        if(String.isNotBlank(this.bulkApiResultId)){
            this.queryBulkApiStatus(this.bulkApiResultId);
        }
        this.compileUsedAndUnusedLabelLists();
    }

    private Integer getMaxBatchSize(){
        GC_CustomLabelCleanupSetting__mdt setting = GC_CustomLabelCleanupSetting__mdt.getInstance('BatchSize');
        return Integer.valueOf(setting.Value__c);
    }

    private void makeToolingApiCallout(String endpoint, String currentContext){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(baseURL + endpoint);
        request.setMethod('GET');
        // request.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        try{
            HttpResponse response = http.send(request);
            if(response.getStatus() != 'OK'){
                throw new CalloutException(response.getStatus());
            }
            GC_CustomLabelCleanupBatch.ToolingResponse result = (GC_CustomLabelCleanupBatch.ToolingResponse) System.JSON.deserialize(response.getBody(), GC_CustomLabelCleanupBatch.ToolingResponse.class);
            for(GC_CustomLabelCleanupBatch.ToolingRecord record : result.records){
                if(currentContext == 'ExternalString'){
                    this.allLabels.add(record.Name);
                } else if(currentContext == 'MetadataComponentDependencyFlow'){
                    this.foundLabels.add(record.RefMetadataComponentName.toLowerCase()); // set/map key matching is case-sensitive, so we normalize everything to LC
                } else if(currentContext == 'LightningComponentResource'){
                    this.processSoqlResult(record.Source);
                }
            }
            if(result.done == false && String.isNotBlank(result.nextRecordsUrl)){
                this.makeToolingApiCallout(result.nextRecordsUrl, currentContext);
            }
        } catch(CalloutException e){
            this.exceptions.put(currentContext, 'callout failed : ' + e.getMessage());
        }
    }
    
    private void makeBulkApiCallout(){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String queryString = 'SELECT RefMetadataComponentName FROM MetadataComponentDependency WHERE RefMetadataComponentType = \'CustomLabel\'';
        Map<String,String> data = new Map<String, String>{
            'operation' => 'query',
            'query' => queryString
        };
        request.setEndpoint(baseURL + bulkApiEndpoint);
        request.setMethod('POST');
        //request.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        request.setHeader('Content-Type', 'application/json');
        request.setBody(JSON.serialize(data));
        try{
            HttpResponse response = http.send(request);
            if(response.getStatus() != 'OK'){
                throw new CalloutException(response.getStatus());
            }
            GC_CustomLabelCleanupBatch.BulkApiResponse apidata = (GC_CustomLabelCleanupBatch.BulkApiResponse) JSON.deserialize(response.getBody(), GC_CustomLabelCleanupBatch.BulkApiResponse.class);
            if(apidata.state == 'JobComplete'){
                this.processBulkApiResult(apiData);
            } else {
                this.bulkApiResultId = apidata.id; // pass this value in so later it gets picked up for processing
            }
        } catch(CalloutException e){
            this.exceptions.put('BulkApiCallout', 'callout failed : ' + e.getMessage());
        }
    }

    private void queryBulkApiStatus(Id bulkApiResultId){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(baseURL + bulkApiEndpoint + '/' + bulkApiResultId);
        request.setMethod('GET');
        //request.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        request.setHeader('Content-Type', 'application/json');
        try{
            HttpResponse response = http.send(request);
            if(response.getStatus() != 'OK'){
                throw new CalloutException(response.getStatus());
            }
            GC_CustomLabelCleanupBatch.BulkApiResponse apidata = (GC_CustomLabelCleanupBatch.BulkApiResponse) JSON.deserialize(response.getBody(), GC_CustomLabelCleanupBatch.BulkApiResponse.class);
            this.processBulkApiResult(apiData);
        } catch(CalloutException e){
            this.exceptions.put('BulkApiStatusCheck', 'callout failed : ' + e.getMessage());
        }
    }

    private void processBulkApiResult(GC_CustomLabelCleanupBatch.BulkApiResponse apidata){
        Http http = new Http();
        HttpRequest request;
        HttpResponse response;
        if(apidata.state == 'JobComplete'){
            request = new HttpRequest();
            request.setEndpoint(baseURL + bulkApiEndpoint + '/' + apidata.id + '/results');
            request.setMethod('GET');
            //request.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
            try{
                response = http.send(request);
                if(response.getStatus() != 'OK'){
                    throw new CalloutException(response.getStatus());
                }
                List<String> csvLines = response.getBody().split('\n');
                Integer i = 0;
                for(String value : csvLines){
                    if(i > 0){
                        this.foundLabels.add(value.replaceAll('"', '').toLowerCase()); // normalize to LC for proper matching
                    }
                    i++;
                }
            } catch(CalloutException e){
                this.exceptions.put('BulkApiResult', 'Callout failed : ' + e.getMessage());
            }
        } else {
            this.exceptions.put('BulkApiResult', 'Job did not complete in time');
        }
    }
    
    private void processSoqlResult(String bodyText){
        bodyText = bodyText.toLowerCase();  // makes it easier for matching patterns and saving values as LC for checking against labels
        Integer len = bodyText.length();
        if(len > this.splitSize){ // need to split larger text blocks down to avoid LimitException: Regex too complicated
            Integer firstChar = 0;
            Integer lastChar = this.splitSize;
            while(lastChar < len){
                String substr = bodyText.substring(firstChar, lastChar);
                this.processSoqlResult(substr);
                firstChar = lastChar - 1000; // overlap our strings so we don't miss anything
                lastChar = firstChar + this.splitSize;
                if(lastChar > len) lastChar = len;
            }
        } else {
            for(GC_CustomLabelCleanupBatch.RegExPattern p : regExpPatterns){
                Matcher m = p.ptn.matcher(bodyText);
                while(m.find()){
                    this.foundLabels.add(m.group(p.ix));
                }
            }
            Pattern p1 = Pattern.compile(getLabelTranslationRegExp.toLowerCase());
            Pattern p2 = Pattern.compile(getLabelTranslationValuesRegExp.toLowerCase());
            if(p1.matcher(bodyText).find()){
                Matcher m2 = p2.matcher(bodyText);
                while(m2.find()){
                    String allLabels = m2.group(1).replaceAll('\'', '');
                    for(String lab : allLabels.split(',')){
                        this.foundLabels.add(lab.trim());
                    }
                }
            }
        }
    }

    private void processCustomMetadata(String currentMetadataType){
        if(String.isNotBlank(currentMetadataType) && customMetadataTypeMap.containsKey(currentMetadataType)){
            List<GC_CustomLabelCleanupBatch.CustomMetadataField> mFields = customMetadataTypeMap.get(currentMetadataType);
            List<String> fieldsToQuery = new List<String>{'Id'};
            String metadataType = currentMetadataType.replaceAll('[^a-zA-Z_0-9]', '');
            if(metadataType.endsWithIgnoreCase('__mdt') && System.Type.forName(metadataType)!=null){
                System.Type myType = System.Type.forName(metadataType);
                sObject myInstance = (sObject) myType.newInstance();
                String customMetadataType = myInstance.getSObjectType().getDescribe().getName();
                Map<String,Schema.SObjectField> fields = myInstance.getSObjectType().getDescribe().fields.getMap();
                for(GC_CustomLabelCleanupBatch.CustomMetadataField field : mFields){
                    if(fields.containsKey(field.ApiName) && ! fieldsToQuery.contains(field.ApiName)){
                        fieldsToQuery.add(field.ApiName);
                    }
                }
                String q = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + customMetadataType + ' WITH USER_MODE';
                for(sObject result : Database.query(q)){
                    for(GC_CustomLabelCleanupBatch.CustomMetadataField record : mFields){
                        if(fields.containsKey(record.ApiName)){
                            String value = (String) result.get(record.ApiName);
                            if(String.isNotBlank(value)){
                                if(record.ValueType == 'Single'){
                                    value = value.replaceAll('[^a-zA-Z_0-9]', '');
                                    this.foundLabels.add(value.toLowerCase());
                                } else if(record.ValueType == 'List'){
                                    for(String val : value.split(record.Delimiter)){
                                        val = val.replaceAll('[^a-zA-Z_0-9]', '');
                                        if(String.isNotBlank(val)) this.foundLabels.add(val.toLowerCase());
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private void compileUsedAndUnusedLabelLists(){
        List<String> usedLabels = new List<String>();
        List<String> unusedLabels = new List<String>();
        for(String label : this.allLabels){
            if(this.foundLabels.contains(label.toLowerCase())){
                usedLabels.add(label);
            } else {
                unusedLabels.add(label);
            }
        }

        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

        Integer allLabelSize = this.allLabels.size();
        Integer usedLabelSize = usedLabels.size();
        Integer unusedLabelSize = unusedLabels.size();
        Integer exceptionSize = this.exceptions.size();
        Integer missingMetadataSize = this.missingMetadata.size();

        String msg = 'Attached are the results of the GC_CustomLabelCleanupBatch process run which just completed.\n\n';
        msg += 'Total custom labels processed: ' + allLabelSize + '\n';
        msg += 'Used custom labels: ' + usedLabelSize + '\n';
        msg += 'Unused custom labels: ' + unusedLabelSize + '\n';
        msg += 'Exceptions thrown: ' + exceptionSize + '\n';
        msg += 'Missing metadata types and fields: ' + missingMetadataSize + '\n\n';
        msg += 'Details are available in the attached CSVs.';
        
        List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();

        if(! usedLabels.isEmpty()){
            Blob usedLabelBlob = Blob.valueOf('"' + String.join(usedLabels, '"\n"') + '"');
            Messaging.EmailFileAttachment usedLabelAttachment = new Messaging.EmailFileAttachment();
            usedLabelAttachment.setFileName('UsedCustomLabels.csv');
            usedLabelAttachment.setContentType('text/csv');
            usedLabelAttachment.setBody(usedLabelBlob);
            attachments.add(usedLabelAttachment);
        }

        if(! unusedLabels.isEmpty()){
            Blob unusedLabelBlob = Blob.valueOf('"' + String.join(unusedLabels, '"\n"') + '"');
            Messaging.EmailFileAttachment unusedLabelAttachment = new Messaging.EmailFileAttachment();
            unusedLabelAttachment.setFileName('UnusedCustomLabels.csv');
            unusedLabelAttachment.setContentType('text/csv');
            unusedLabelAttachment.setBody(unusedLabelBlob);
            attachments.add(unusedLabelAttachment);
        }

        if(! this.exceptions.isEmpty()){
            List<String> csvExceptions = new List<String>();
            for(String except : this.exceptions.keySet()){
                String exceptn = except + ' - ' + this.exceptions.get(except);
                csvExceptions.add('"' + exceptn.escapeCsv() + '"');
            }
            Blob exceptionBlob = Blob.valueOf(String.join(csvExceptions, '\n'));
            Messaging.EmailFileAttachment exceptionAttachment = new Messaging.EmailFileAttachment();
            exceptionAttachment.setFileName('ExceptionsThrown.csv');
            exceptionAttachment.setContentType('text/csv');
            exceptionAttachment.setBody(exceptionBlob);
            attachments.add(exceptionAttachment);
        }

        if(! this.missingMetadata.isEmpty()){
            Blob missingMetadataBlob = Blob.valueOf('"' + String.join(this.missingMetadata, '"\n"') + '"');
            Messaging.EmailFileAttachment missingMetadataAttachment = new Messaging.EmailFileAttachment();
            missingMetadataAttachment.setFileName('MissingMetadataTypesAndFields.csv');
            missingMetadataAttachment.setContentType('text/csv');
            missingMetadataAttachment.setBody(missingMetadataBlob);
            attachments.add(missingMetadataAttachment);
        }
        List<Id> userIds = new List<Id>();
        List<String> recipients = new List<String>();
        try{
            GC_CustomLabelCleanupSetting__mdt queueRecord = GC_CustomLabelCleanupSetting__mdt.getInstance('CustomLabelCleanupQueue');
            Group queueGroup = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = :queueRecord.Value__c WITH USER_MODE LIMIT 1];
            for( GroupMember gm : [SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :queueGroup.Id WITH USER_MODE]){
                if(gm.UserOrGroupId.getSObjectType().getDescribe().getName() == 'User'){
                    userIds.add(gm.UserOrGroupId);
                }
            }
            if(! userIds.isEmpty()){
                for(User u : [SELECT Email FROM User WHERE Id IN :userIds AND IsActive = true WITH USER_MODE]){
                    recipients.add(u.Email);
                }
            }
        } catch(Exception e){ /* no queueRecord or Group found */ }
        
        if(! recipients.isEmpty()){
            mail.setToAddresses(recipients);
            mail.setSubject('Unused Custom Label Batch Report');
            mail.setPlainTextBody(msg);
            mail.setFileAttachments(attachments);
            mails.add(mail);
        }

        Boolean emailActiveInOrg;
        Integer sentEmailCount;
        try{
            Messaging.reserveMassEmailCapacity(1);
            emailActiveInOrg = true;
        } catch(System.NoAccessException e){
            emailActiveInOrg = false;
        }

        if(emailActiveInOrg && ! recipients.isEmpty()){
            Messaging.sendEmail(mails);
            sentEmailCount = Limits.getEmailInvocations();
        } else {
            sentEmailCount = 1;
        }

        if(Test.isRunningTest()){
            GC_CustomLabelCleanupBatchTest.unusedLabels = unusedLabels;
            GC_CustomLabelCleanupBatchTest.usedLabels = usedLabels;
            GC_CustomLabelCleanupBatchTest.exceptions = this.exceptions;
            GC_CustomLabelCleanupBatchTest.missingMetadata = this.missingMetadata;
            GC_CustomLabelCleanupBatchTest.emailInvocations = sentEmailCount;
        }
    }

    private static List<String> getValidContexts(){
        List<String> contexts = new List<String>();
        for(GC_CustomLabelCleanupContext__mdt context : [
            SELECT Id, DeveloperName, Sort__c
            FROM GC_CUstomLabelCleanupContext__mdt
            WHERE Handler__c IN ('Single Iteration', 'Multiple Iterations')
            ORDER BY Sort__c
        ]){
            contexts.add(context.DeveloperName);
        }
        return contexts;
    }
    
    private void initCustomMetadataTypes(){
        List<String> regExceptions = new List<String>();
        this.customMetadataTypes = new List<String>();
        this.customMetadataTypeMap = new Map<String, List<GC_CustomLabelCleanupBatch.CustomMetadataField>>();
        Map<String, List<GC_CustomLabelCleanupReference__mdt>> metadataTypes = new Map<String, List<GC_CustomLabelCleanupReference__mdt>>();
        for(GC_CustomLabelCleanupReference__mdt record : GC_CustomLabelCleanupReference__mdt.getAll().values()){
            if(record.Source__c == 'Standalone Value'){
                this.foundLabels.add(record.Standalone_Value__c.toLowerCase());
            } else if(record.Source__c == 'RegEx Pattern'){
                regExceptions.add(record.Regex_Pattern__c.toLowerCase());
            } else if(record.Source__c == 'Custom Metadata'){
                List<GC_CustomLabelCleanupReference__mdt> records = metadataTypes.get(record.Custom_Metadata_Type__c);
                if(records==null) records = new List<GC_CustomLabelCleanupReference__mdt>();
                records.add(record);
                metadataTypes.put(record.Custom_Metadata_Type__c, records);
            }
        }
        for(String metadataType : metadataTypes.keySet()){
            List<GC_CustomLabelCleanupReference__mdt> records = metadataTypes.get(metadataType);
            List<GC_CustomLabelCleanupBatch.CustomMetadataField> recordsFinal = new List<GC_CustomLabelCleanupBatch.CustomMetadataField>();
            metadataType = metadataType.replaceAll('[^a-zA-Z_0-9]', '');
            if(metadataType.endsWithIgnoreCase('__mdt') && System.Type.forName(metadataType)!=null){
                System.Type myType = System.Type.forName(metadataType);
                sObject myInstance = (sObject) myType.newInstance();
                String customMetadataType = myInstance.getSObjectType().getDescribe().getName();
                Map<String,Schema.SObjectField> fields = myInstance.getSObjectType().getDescribe().fields.getMap();
                Map<String, String> lcFieldMap = new Map<String, String>();
                for(String fn : fields.keySet()){
                    lcFieldMap.put(fn.toLowerCase(), fn);
                }
                for(GC_CustomLabelCleanupReference__mdt record : records){
                    String fieldName = record.Metadata_Field__c.replaceAll('[^a-zA-Z_0-9]', '');
                    if(lcFieldMap.containsKey(fieldName.toLowerCase())){
                        fieldName = lcFieldMap.get(fieldName.toLowerCase());
                        GC_CustomLabelCleanupBatch.CustomMetadataField metadataField = new GC_CustomLabelCleanupBatch.CustomMetadataField();
                        metadataField.ApiName = fieldName;
                        metadataField.ValueType = record.Value_Type__c;
                        metadataField.Delimiter = record.Delimiter__c;
                        recordsFinal.add(metadataField);
                    } else {
                        this.missingMetadata.add(metadataType + '.' + fieldName);
                    }
                }
                this.customMetaDataTypes.add(customMetadataType);
                this.customMetadataTypeMap.put(customMetadataType, recordsFinal);
            } else {
                this.missingMetadata.add(metadataType);
            }
        }
        for(String ptn : regExceptions){
            Pattern p = Pattern.compile(ptn);
            for(String label : allLabels){
                Matcher m = p.matcher(label.toLowerCase());
                if(m.find()){
                    this.foundLabels.add(label.toLowerCase());
                }
            }
        }
    }
    
    private static List<GC_CustomLabelCleanupBatch.RegExPattern> generatePatterns(){
        List<GC_CustomLabelCleanupBatch.RegExPattern> ptns = new List<GC_CustomLabelCleanupBatch.RegExPattern>();
        Map<String, Integer> patterns = new Map<String, Integer>{
            '(system\\.)?label(\\.c)?\\.([a-zA-Z0-9_]\\w*)' => 3, // covers most variations in everything but LWCs
            '@salesforce\\/label\\/(c\\.([a-zA-Z0-9_]+))' => 2, // lwc @salesforce/label/c.Label_name
            '\\{!$label\\.([a-zA-Z0-9_]+)\\}' => 1, // vf pages  {$!Label.Label_name}
            '(system\\.label\\.get\\([^,]+,[ \\t]{0,}\'([a-zA-Z0-9_]+)\'.*)' => 2, // apex  System.Label.get(null, 'label_name')
            'GC_Utility\\.getLabelTranslated\\(\'([a-zA-Z0-9_]+)\'' => 1, // apex  references to GC_Utility.getLabelTranslated method
            'LabelTranslator\\.translate\\(\'([a-zA-Z0-9_]+)\'' => 1 // apex  references to LabelTranslator.translate method
        };
        for(String pattern : patterns.keySet()){
            ptns.add(new GC_CustomLabelCleanupBatch.RegExPattern(pattern, patterns.get(pattern)));
        }
        return ptns;
    }

    @TestVisible
    private inherited sharing class ToolingResponse{
        public Integer size;
        public Integer totalSize;
        public Boolean done;
        public String nextRecordsUrl;
        public String queryLocator;
        public String entityTypeName;
        public List<ToolingRecord> records;
    }

    @TestVisible
    private inherited sharing class ToolingRecord{
        public ToolingAttribute attributes;
        public String Name;
        public String RefMetadataComponentName;
        public String Source;
    }

    @TestVisible
    private inherited sharing class ToolingAttribute{
        public String type;
        public String url;
    }

    @TestVisible
    private inherited sharing class BulkApiResponse{
        public Id id;
        public String state;
    }

    private inherited sharing class RegExPattern{
        Integer ix;
        Pattern ptn;
        public RegExPattern(String regex, Integer ix){
            this.ix = ix;
            this.ptn = Pattern.compile(regex.toLowerCase());
        }
    }

    private inherited sharing class CustomMetadataField{
        String ApiName;
        String ValueType;
        String Delimiter;
    }

    public inherited sharing class BatchIterator implements Iterator<GC_CustomLabelCleanupBatch.BatchIteration>{
        private List<GC_CustomLabelCleanupBatch.BatchIteration> iterations;
        private Integer currentIndex;

        public BatchIterator(List<GC_CustomLabelCleanupBatch.BatchIteration> iterations){
            this.iterations = iterations;
            this.currentIndex = 0;
        }

        public Boolean hasNext(){ 
            return currentIndex < iterations.size();
        }    

        public GC_CustomLabelCleanupBatch.BatchIteration next(){
            if(hasNext()) {
                return iterations[currentIndex++];
            } else {
                throw new NoSuchElementException('Iterator has no more elements.');
            }
        } 
    }

    public inherited sharing class BatchIterable implements Iterable<GC_CustomLabelCleanupBatch.BatchIteration>{
        private List<String> customMetadataTypes;
        private List<String> validContexts;
        public BatchIterable(List<String> validContexts, List<String> customMetadataTypes){
            this.customMetadataTypes = customMetadataTypes;
            this.validContexts = validContexts;
        }
        public Iterator<GC_CustomLabelCleanupBatch.BatchIteration> iterator(){
            List<GC_CustomLabelCleanupBatch.BatchIteration> iterations = new List<GC_CustomLabelCleanupBatch.BatchIteration>();
            for(String context : validContexts){
                if(context == 'CustomMetadataValues'){
                    for(String metadataType : this.customMetaDataTypes){
                        GC_CustomLabelCleanupBatch.BatchIteration itn = new GC_CustomLabelCleanupBatch.BatchIteration();
                        itn.currentContext = context;
                        itn.currentMetadataType = metadataType;
                        iterations.add(itn);
                    }
                } else {
                    GC_CustomLabelCleanupBatch.BatchIteration itn = new GC_CustomLabelCleanupBatch.BatchIteration();
                    itn.currentContext = context;
                    itn.currentMetadataType = null;
                    iterations.add(itn);
                }
            }
            return new GC_CustomLabelCleanupBatch.BatchIterator(iterations);
        }
    }

    private inherited sharing class BatchIteration{
        private String currentContext;
        private String currentMetadataType;
    }
}