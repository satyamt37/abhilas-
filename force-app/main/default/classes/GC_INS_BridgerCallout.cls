public with sharing class GC_INS_BridgerCallout implements Database.AllowsCallouts {
    public static Final String SCREENING_CALLOUT_FAILED = 'Failed';
    public static Final Integer TIMEOUT = Integer.valueOf(GC_INS_Setting__mdt.getInstance('bridger_callout_timeout').Value__c);
    public static Final String NO_RESULTS = GC_INS_Setting__mdt.getInstance('bridger_no_results').Value__c;
   
    @AuraEnabled
    public static void invokeBridger(Id requestId) {
        Id reqId = String.escapeSingleQuotes(requestId);
            list<sobject> reqRec = AccessControllUtil.AccessCheck(reqId);
            if (reqRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }  
     GC_OCA_Callout_Mapping__mdt bridgerSettings = [SELECT Id FROM GC_OCA_Callout_Mapping__mdt WHERE Inactive__c = false AND Label = 'US_INS_Bridger_Callout' WITH USER_MODE LIMIT 1]; //Added inactive field by navaneeth for configuring metadata 64482
    String failed = SCREENING_CALLOUT_FAILED;
    String request = '';
    String response = '';
    System.debug('Request ID: ' + reqRec[0].id);
    GC_INS_BridgerCallout.GetData fetcher = new GC_INS_BridgerCallout.GetData();
    Request__c insReq = fetcher.getRequestDetails(reqRec[0].id);
    Contact insCont = fetcher.getContactDetails(insReq.Account__r.Id);
    String contactName = insCont.FirstName + ' ' + insCont.LastName;
    GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(System.AccessLevel.USER_MODE); 
    
    try {
        // Perform the Bridger callout using a separate method
        bridgerinsightLexisnexisComWebservice.BISearchResponse apiResult = performBridgerCallout(insReq, insCont, bridgerSettings);
        response = String.valueOf(apiResult);
        
        OFAC_Result__c ofac = new OFAC_Result__c();
        if (apiResult.Error != null && apiResult.Error.Code != 200) {
            ofac.Name__c = insReq.name + ' - ' + insReq.Account__r.Name + ' : ' + contactName.trim();
            ofac.Status__c = 'Bridger callout failed. ' + apiResult.Error.Code + ': ' + apiResult.Error.Message;
            ofac.OFAC_Fail__c = true;
            ofac.Date__c = Date.today();
            ofac.Request__c = reqRec[0].id;
            try {
                ssv.doUpsert(ofac);
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        } else {
            Boolean ofacFailed = false;
            String accountStatus;
            String contactStatus;
            for (integer i = 0; i < apiResult.RecordList.Record.size(); i++) {
                if (apiResult.RecordList.Record[i].RecordDetailInfo != null 
                && apiResult.RecordList.Record[i].RecordDetailInfo.IDList != null 
                && apiResult.RecordList.Record[i].RecordDetailInfo.IDList.ID != null 
                && !apiResult.RecordList.Record[i].RecordDetailInfo.IDList.ID.isEmpty()) {
                    String statusRetrieved = apiResult.RecordList.Record[i]?.WatchList?.Status;
                    System.debug('statusRetrieved ' + statusRetrieved);
                    if (statusRetrieved != NO_RESULTS) {
                        ofacFailed = true;
                    }
                    for (bridgerinsightLexisnexisComWebservice.BIID idRec : apiResult.RecordList.Record[i].RecordDetailInfo.IDList.ID) {
                        if (idRec.Label == 'SF_ID' && idRec.Number_x == insReq.Account__r.Id) {
                            ofac.Request__c = reqRec[0].id;
                            ofac.Date__c = Date.today();
                            accountStatus = statusRetrieved;
                            System.debug('business applicant status ' + statusRetrieved);
                        }
                        if (idRec.Label == 'SF_ID' && idRec.Number_x == insCont.Id) {
                            ofac.Request__c = reqRec[0].id;
                            ofac.Date__c = Date.today();
                            contactStatus = statusRetrieved;
                            System.debug('individual applicant status  ' + statusRetrieved);
                        }
                    }
                }
            }
            String statusText = insReq.Account__r.Name + ': ' + accountStatus + ' / ' + contactName.trim() + ': ' + contactStatus;
            ofac.Name__c = insReq.name + ' - ' + insReq.Account__r.Name + ' : ' + contactName.trim();
            ofac.Status__c = statusText;
            ofac.OFAC_Fail__c = ofacFailed;
            try {
                ssv.doUpsert(ofac);
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
            System.debug('response===> ' + response);
        }
    } catch (Exception e) {
        GC_INS_Utility.SecureSave ssvEx = new GC_INS_Utility.SecureSave(System.AccessLevel.USER_MODE); 
        System.debug('Exception ' + e.getMessage());
        OFAC_Result__c ofac = new OFAC_Result__c();
        ofac.Name__c = insReq.name + ' - ' + insReq.Account__r.Name + ' : ' + contactName.trim();
        ofac.Status__c = 'Bridger callout failed: ' + e.getMessage();
        ofac.OFAC_Fail__c = true;
        ofac.Date__c = Date.today();
        ofac.Request__c = reqRec[0].id;
        try {
            ssvEx.doUpsert(ofac);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
}
private static bridgerinsightLexisnexisComWebservice.BISearchResponse performBridgerCallout(Request__c insReq, Contact insCont, GC_OCA_Callout_Mapping__mdt bridgerSettings) {
    // Initialize API, session, and request parameters
    bridgerinsightLexisnexisComWebservice.SearchAPI1 api = new bridgerinsightLexisnexisComWebservice.SearchAPI1();
    bridgerinsightLexisnexisComWebservice.SearchRequest searchRequest = new bridgerinsightLexisnexisComWebservice.SearchRequest();
    bridgerinsightLexisnexisComWebservice.Session session = new bridgerinsightLexisnexisComWebservice.Session();

    api.timeout_x = (TIMEOUT != null) ? TIMEOUT : 120000;
    searchRequest.Session = session;
    searchRequest.requests = new bridgerinsightLexisnexisComWebservice.ArrayOfRequest();

    // Build individual and business requests
    bridgerinsightLexisnexisComWebservice.Request req1 = getRequest(insReq, insCont, 'Individual');
    bridgerinsightLexisnexisComWebservice.Request req2 = getRequest(insReq, insCont, 'Business');
    searchRequest.requests.Request = new List<bridgerinsightLexisnexisComWebservice.Request>();
    searchRequest.requests.Request.add(req2);
    searchRequest.requests.Request.add(req1);

    // Fetch static values and search name
    Map<String, GC_OCA_Callout_Static_Value__mdt> childSettingMap = getStaticValuesChildSettingsMap(bridgerSettings.Id); 
    String sPredefineSearchName; 
    bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = getStaticValuesRequest(bridgerSettings.Id, childSettingMap);
    
    for (String StaticSettings : childSettingMap.keySet()) {
        if (childSettingMap.get(StaticSettings).Attribute_Name__c.contains('sPredefineSearchName')) {
            sPredefineSearchName = childSettingMap.get(StaticSettings).Attribute_Value__c;
        }
    }

    // Send the request
    bridgerinsightLexisnexisComWebservice.BISearchResponse apiResult = api.Search_x(searchRequest, sPredefineSearchName, clAssignResultsTo);
    System.debug('apiResult ' + JSON.serializePretty(apiResult));
    
    return apiResult; // Return the result
}
    public static bridgerinsightLexisnexisComWebservice.Request getRequest(Request__c insReq, Contact insCont, String type) {
        bridgerinsightLexisnexisComWebservice.Request req = new bridgerinsightLexisnexisComWebservice.Request();
        if(type == 'Individual') {
            req.Entity = 'Individual';

            // bridgerinsightLexisnexisComWebservice.Name 
            bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
            req.Name = name;
            req.name.First = sanitize(insCont.FirstName);
            req.name.Last = sanitize(insCont.LastName);

            // bridgerinsightLexisnexisComWebservice.Address
            bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
            address.Type_x = 'Unknown';

            // bridgerinsightLexisnexisComWebservice.ArrayOfAddress 
            bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
            addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req.Addresses = addresses;

            bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
            identification.Type_x = 'OtherID';
            identification.Label = 'SF_ID';
            identification.Number_x = insCont.Id;
            bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification1.Type_x = 'MemberID';
            identification1.Label = 'MemberID';
            identification1.Number_x = insReq.Name;
            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
 
            identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification, identification1};
            req.Identifications = identifications;
        } else if(type == 'Business') {
            req.Entity = 'Business';
            
            // bridgerinsightLexisnexisComWebservice.Name 
            bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
            req.Name = name;
            name.Business = sanitize(insReq.Account__r.Name);

            // bridgerinsightLexisnexisComWebservice.Address
            bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
            address.Type_x = 'Unknown';

            address.State = insReq.Account__r.Account_Ship_To_State_Province__c;
            address.Country = insReq.Account__r.Account_Ship_To_Country__c;
            address.Street1 = insReq.Account__r.Account_Ship_To_Address1__c;
            address.City = insReq.Account__r.Account_Ship_To_City__c;

            // bridgerinsightLexisnexisComWebservice.ArrayOfAddress 
            bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
            addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req.Addresses = addresses;

            bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
            identification.Type_x = 'OtherID';
            identification.Label = 'SF_ID';
            identification.Number_x = insReq.Account__r.Id;
            bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification1.Type_x = 'MemberID';
            identification1.Label = 'MemberID';
            identification1.Number_x = insReq.Name;
            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
 
            identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification, identification1};
            req.Identifications = identifications;
        }
        return req;
    }

    public static bridgerinsightLexisnexisComWebservice.AssignResultsTo getStaticValuesRequest(String bridgerSettingId,  Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap){
        bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = new bridgerinsightLexisnexisComWebservice.AssignResultsTo();
        clAssignResultsTo.Roles = new bridgerinsightLexisnexisComWebservice.ArrayOfString();

        try {
            for(String StaticSettings: childSettingMap.keySet()){
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('RecordAssignmentType')) {
                clAssignResultsTo.RecordAssignmentType=childSettingMap.get(StaticSettings).Attribute_Value__c;
                }

                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('EmailNotification')) {
                    clAssignResultsTo.EmailNotification=false;
                }
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('Division')) {
                    clAssignResultsTo.Division=childSettingMap.get(StaticSettings).Attribute_Value__c;
                }
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('Role')) {
                    clAssignResultsTo.Roles.Role = new List<String>();
                    clAssignResultsTo.Roles.Role.add(childSettingMap.get(StaticSettings).Attribute_Value__c);
                }
            }
        } catch (Exception e) {
            System.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        return clAssignResultsTo;   
    }

    public static Map<String,GC_OCA_Callout_Static_Value__mdt> getStaticValuesChildSettingsMap(String bridgerSettingId) {
        List<GC_OCA_Callout_Mapping__mdt> parentData = getStaticValuesParentSettings(bridgerSettingId);
        Map<String, GC_OCA_Callout_Static_Value__mdt> ChildSettingsMap = new Map<String, GC_OCA_Callout_Static_Value__mdt>(
            [SELECT Id, Attribute_Name__c, Attribute_Value__c, GC_OCA_Callout_Mapping__c 
            FROM GC_OCA_Callout_Static_Value__mdt 
            WHERE GC_OCA_Callout_Mapping__c = :parentData[0].Id WITH USER_MODE]);
       return ChildSettingsMap;
    }

    public static List <GC_OCA_Callout_Mapping__mdt> getStaticValuesParentSettings(String bridgerSettingId) {
        GC_OCA_Callout_Mapping__mdt BridgerSetting = GC_OCA_Utils.getCalloutSettingById(bridgerSettingId);
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        List<GC_OCA_Callout_Mapping__mdt> ParentSettings = new List<GC_OCA_Callout_Mapping__mdt>();
        List<GC_OCA_Callout_Static_Value__mdt> ChildSettings = new List<GC_OCA_Callout_Static_Value__mdt>(); 
        try {
            ParentSettings = [SELECT Id, CallOut__c FROM GC_OCA_Callout_Mapping__mdt WHERE Inactive__c = false AND Id =: BridgerSetting.Id WITH USER_MODE]; //Added inactive field by navaneeth for configuring metadata 64482
        } catch (Exception e) {
            System.debug('ParentSettings failed ' + e);
            System.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        return ParentSettings;
    }

    private static String sanitize(String input){
        List<String> sanitizedOutput = new List<String>();
        for(String str : input.split(' ')){
            if(str.toLowerCase()=='and'){
                sanitizedOutput.add('&');
            } else if(str.toLowerCase()=='or'){
                // leave 'or' out
            } else {
                sanitizedOutput.add(str);
            }
        }
        return String.join(sanitizedOutput, ' ');
    }

    private without sharing class GetData {
        private Request__c getRequestDetails(Id reqId) {
            try {
                Request__c req = [
                    SELECT Id, Name, Account__c, Account__r.Id, Account__r.Name, Account__r.Business_Type__c, Account__r.Cust_DBA__c, Account__r.Account_Ship_To_Address1__c, Account__r.Account_Ship_To_City__c,
                    Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_Zip_Postal_Code__c, Account__r.Account_Ship_To_Country__c
                    FROM Request__c WHERE Id = :reqId with SYSTEM_MODE LIMIT 1
                ];
                return req;
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private Contact getContactDetails(Id contId) {
            try {
                Contact cont = [SELECT Id, FirstName, LastName FROM Contact WHERE AccountId = :contId with SYSTEM_MODE LIMIT 1 ];
                return cont;
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
      }
}