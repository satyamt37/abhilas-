global class gc_CPC_OrderBridgerCallBatch implements Database.Batchable<sObject>, Database.AllowsCallouts {
    public static Final String SCREENING_CALLOUT_FAILED = 'Call Failed';
    public static Final String SCREENING_PASSED = 'Passed';
    public static Final String SCREENING_PENDED = 'Pending Review';
    public static Final String NO_RESULTS = 'NoResults';
    public static final string SUBMITTED = 'Submitted';
    public static final string APPROVED = 'Approved';
    public static final string PASSED = 'Passed';
    public static final string NOT_APPLICABLE = 'Not Applicable';
    public static final string PENDING_REVIEW = 'Pending Review';
    private  set<Id> setCPCId;
    private Boolean rerunScreening = false;
    private String orderQuery;
    public static list<cpc_Order_Temp__c> lstCPCTemp = new list<cpc_Order_Temp__c>();
    public static list<cpc_Order_Temp__c> lstCPCPending = new list<cpc_Order_Temp__c>();
    public static Map<String,GC_CPC_Parameter__mdt> countryToMetadata = new Map<String,GC_CPC_Parameter__mdt>();
    public static List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
    global Database.QueryLocator start(Database.BatchableContext BC){
        if(rerunScreening){
            List<String> bridgerEnabledCountries= new List<String>(); // DO NOT REMOVE :: dynamic binding --- it will used in  orderQuery from gc_CPC_OrderBridgerCallController
            for( GC_CPC_Parameter__mdt countryConfig :[SELECT Id, Country__c, DoBridgerCheck__c FROM GC_CPC_Parameter__mdt
                                                           WHERE DoBridgerCheck__c = true]){
                bridgerEnabledCountries.add(countryConfig.Country__c);
            }
            // system.debug('**query orderQuery**'+orderQuery);
            return Database.getQueryLocator([SELECT Id,Name,Company_Name__c,Street_Address__c,City__c,State_Province__c,Zip_Postal_Code__c,Country__c,First_Name__c,Last_Name__c, Program_Country__c
                                      FROM cpc_Order_Temp__c
                                      WHERE (Order_Status__c =: SUBMITTED OR Order_Status__c =: APPROVED )
                                      AND Screening_Status__c !=: PASSED AND Screening_Status__c !=: PENDING_REVIEW AND Screening_Status__c !=: NOT_APPLICABLE
                                      AND van__c = null AND Program_Country__c IN :bridgerEnabledCountries
                                      AND Master_Order_Number__c != null AND Bundled_Certificates__r.Name = null
                                      WITH USER_MODE ORDER BY CreatedDate DESC ]);
        } else {
            return Database.getQueryLocator([select Id,Name,Program_Country__c,Company_Name__c,Street_Address__c,City__c,State_Province__c,Zip_Postal_Code__c,Country__c,First_Name__c,Last_Name__c from cpc_Order_Temp__c where Order_Status__c = 'Submitted' and Id IN:setCPCId]);
        }
        
    }
    global gc_CPC_OrderBridgerCallBatch(){
        
    }
    global gc_CPC_OrderBridgerCallBatch(Boolean rerunScreening){
        this.rerunScreening = rerunScreening;
        // this.orderQuery = orderQuery;
        this.setCPCId = new set<Id>(); //prevent null reference
    }
    global gc_CPC_OrderBridgerCallBatch(set<Id> setCPCOrdId){
        // system.debug('**query constructor**'+setCPCOrdId);
        this.setCPCId = new set<Id>();
        this.setCPCId.addAll(setCPCOrdId);
    }
    global void execute(Database.BatchableContext BC,list<cpc_Order_Temp__c> scope){
        // GC_OCA_Callout_Mapping__mdt bridgerSettings = [SELECT Id FROM GC_OCA_Callout_Mapping__mdt WHERE Label = 'Bridger_Callout_CPC' WITH USER_MODE LIMIT 1];
        // for(cpc_Order_Temp__c CPC:scope){
        //     invokeBridger(CPC,bridgerSettings,'');
        // }

        Set<String> countrySet = new Set<String>();
        for (cpc_Order_Temp__c CPC : scope) {
            if (CPC.Program_Country__c != null) {
                countrySet.add(CPC.Program_Country__c);
            }
        }
        Set<String> bridgerEnabledCountries= new Set<String>();
        
        for( GC_CPC_Parameter__mdt paramMDT :[SELECT BridgerPendingEmail__c,DoBridgerCheck__c, Country__c FROM GC_CPC_Parameter__mdt
                                              WHERE Country__c IN : countrySet WITH USER_MODE]){
            countryToMetadata.put(paramMDT.Country__c,paramMDT);

            if(paramMDT.DoBridgerCheck__c == true){
                bridgerEnabledCountries.add(paramMDT.Country__c);
            }
        }

//Fetch Bridger callout settings for the countries involved in this batch.
        Map<String, GC_OCA_Callout_Mapping__mdt> countryToSettingsMap = new Map<String, GC_OCA_Callout_Mapping__mdt>();
        for (GC_OCA_Callout_Mapping__mdt setting : [
            SELECT Id, Country_Name__c 
            FROM GC_OCA_Callout_Mapping__mdt 
            WHERE Label = 'Bridger_Callout_CPC' 
            AND Country_Name__c IN :countrySet
            WITH USER_MODE
        ]) {
            countryToSettingsMap.put(setting.Country_Name__c, setting);
        }
       

// For each CPC order in the batch, invoke the Bridger callout using the corresponding settings.
        for (cpc_Order_Temp__c CPC : scope) {
            if(!bridgerEnabledCountries.contains(CPC.Program_Country__c)){
                CPC.Screening_Status__c = NOT_APPLICABLE;
                lstCPCTemp.add(CPC);
            }else if(!String.isEmpty(CPC.Program_Country__c) && countryToSettingsMap.containsKey(CPC.Program_Country__c)) {
                GC_OCA_Callout_Mapping__mdt bridgerSettings = countryToSettingsMap.get(CPC.Program_Country__c);
                if(bridgerSettings != null){
                    invokeBridger(CPC, bridgerSettings, '');
                }
            }
        }


        if(!lstCPCTemp.isEmpty()){
            update lstCPCTemp;
        }
        if(!mails.isEmpty()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
            if(results[0].success){
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: ' +  results[0].errors[0].message);
            }
        }
        
    }
    
    global void finish(Database.BatchableContext BC){
        
    }
    @TestVisible
    private static void invokeBridger(cpc_Order_Temp__c newData, 
                                     GC_OCA_Callout_Mapping__mdt bridgerSettings,
                                     String currentComponent) {
                                         
                                         String request = '';
                                         
                                         try {
                                             
                                             // web service instantiation...
                                             bridgerinsightLexisnexisComWebservice.SearchAPI1 api = new bridgerinsightLexisnexisComWebservice.SearchAPI1();
                                             bridgerinsightLexisnexisComWebservice.SearchRequest SearchRequest = new bridgerinsightLexisnexisComWebservice.SearchRequest();
                                             bridgerinsightLexisnexisComWebservice.Session session = new bridgerinsightLexisnexisComWebservice.Session();
                                             
                                             api.timeout_x = 120000;
                                             
                                             SearchRequest.Session = session;
                                             SearchRequest.requests = new bridgerinsightLexisnexisComWebservice.ArrayOfRequest();
                                             
                                             system.debug('CPC Order Data ::  '+newData);
                                             bridgerinsightLexisnexisComWebservice.Request req1 = getBusinessRequest(newData);
                                             System.debug('req1 '+req1);
                                             
                                             /* 
                                            For Test Coverage
                                            */
                                             if(Test.isRunningTest() && currentComponent == 'test error'){
                                                 req1.Entity = 'test error';
                                             }
                                             
                                             SearchRequest.requests.Request = new list<bridgerinsightLexisnexisComWebservice.Request>();
                                             SearchRequest.requests.Request.add(req1);
                                             system.debug('CPC Order v 2 ::  '+String.valueOf(SearchRequest.requests));
                                             request = String.valueOf(SearchRequest.requests);
                                             
                                             System.debug('SearchRequest '+SearchRequest);
                                             /* commented by Shankar, as we dont want to send Individual details 
                                             bridgerinsightLexisnexisComWebservice.Request req2 = getIndividualRequest(newData);
                                             System.debug('req2 '+req2);
                                             SearchRequest.requests.Request.add(req2); */
                                             System.debug('Inside new individual request..'+newData.Id);
                                             Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= getStaticValuesChildSettingsMap(bridgerSettings.Id); 
                                             String sPredefineSearchName; 
                                             bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = getStaticValuesRequest(bridgerSettings.Id, childSettingMap);
                                             System.debug('clAssignResultsTo===>' + clAssignResultsTo);
                                             
                                             for(String StaticSettings: childSettingMap.keySet()){
                                                 System.debug('ChildSettingsMap=========' + childSettingMap.get(StaticSettings));
                                                 if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('sPredefineSearchName')) {
                                                     sPredefineSearchName = childSettingMap.get(StaticSettings).Attribute_Value__c;
                                                     System.debug('sPredefineSearchName====' + sPredefineSearchName);
                                                 }
                                             }
                                             //send the request
                                             bridgerinsightLexisnexisComWebservice.BISearchResponse apiresult = api.Search_x(SearchRequest, sPredefineSearchName, clAssignResultsTo);
                                             System.debug('apiresult ' + apiresult);
                                             String response = String.valueOf(apiresult);
                                             if(apiresult.Error != null && apiresult.Error.Code != 200){
                                                 newData.Screening_Status__c = SCREENING_CALLOUT_FAILED;
                                             } else {
                                                 /*  if(apiresult.RecordList.Record[0]?.WatchList?.Status == 'NoResults'){
                                                        String parentStatus = apiresult.RecordList.Record[0]?.WatchList?.Status;
                                                        ocaData.Screening__c  = parentStatus == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;
                                                        
                                                        
                                                        } else {
                                                        ocaData.Screening__c = SCREENING_PENDED;*/
                                                 if(apiresult != null && apiresult.RecordList != null &&apiresult.RecordList.Record != null && !apiresult.RecordList.Record.isEmpty() )
                                                     
                                                     
                                                     for(integer i=0; i< apiresult.RecordList.Record.size(); i++) {//bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord.BIRecord singleRecord :apiresult.RecordList.Record ){
                                                         //Boolean idExists = apiresult.RecordList.Record[i]?.RecordDetailInfo?.IDList?.ID;
                                                         if(apiresult.RecordList.Record[i].RecordDetailInfo != null 
                                                            && apiresult.RecordList.Record[i].RecordDetailInfo.IDList != null 
                                                            && apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID != null &&
                                                            !apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID.isEmpty()) {
                                                                String statusRetrieved = apiresult.RecordList.Record[i]?.WatchList?.Status;
                                                                
                                                                System.debug('check inside i-555--'+ statusRetrieved+'--'+i + apiresult.RecordList.Record[i].RecordDetailInfo.toString());
                                                                
                                                                for(bridgerinsightLexisnexisComWebservice.BIID idRec : apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID ){
                                                                    if(idRec.Label == 'SF_ID' && idRec.Number_x == newData.Id){
                                                                        newData.Screening_Status__c = statusRetrieved == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;
                                                                        system.debug('business applicant status 11 '+statusRetrieved);
                                                                        system.debug('screening field on owner 11' +newData.Screening_Status__c);
                                                                    }
                                                                    
                                                                    if(idRec.Label == 'SF_ID' && idRec.Number_x == newData.Id){
                                                                        
                                                                        newData.Screening_Status__c  = statusRetrieved == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;
                                                                        system.debug('business applicant status  '+statusRetrieved);
                                                                        system.debug('screening field on owner 11' +newData.Screening_Status__c);
                                                                        
                                                                    }
                                                                }
                                                            }
                                                     }
                                                 //}
                                             }
                                             if(newData.Screening_Status__c == SCREENING_PENDED){
                                                 sendEmail(newData);
                                                 lstCPCPending.add(newData);
                                             }

                                            // GC_CPC_Countries_Config__mdt countryConfig =[SELECT Id, Label, Is_Active__c FROM GC_CPC_Countries_Config__mdt WHERE Label =: newData.Country__c WITH USER_MODE];
                                            // if(!countryConfig.Is_Active__c) {
                                            //     newData.Screening_Status__c = NOT_APPLICABLE;
                                            // }


                                             lstCPCTemp.add(newData);
                                             system.debug('Bridger Call Error  ::  '+apiresult.Error);
                                             system.debug('Bridger Call Result  ::  '+apiresult.RecordList);
                                             
                                             
                                         } catch (Exception ex) {
                                             system.debug('***In Exception****'+ex);
                                             newData.Screening_Status__c = SCREENING_CALLOUT_FAILED ;
                                             if(ex.getMessage().length() > 32767){
                                                 newData.BridgerErrorMessage__c = ex.getMessage().substring(0, 32767);
                                             }else{
                                                 newData.BridgerErrorMessage__c = ex.getMessage();
                                             }
                                             
                                              lstCPCTemp.add(newData);
                                         }
                                     }
    @TestVisible
    private static void sendEmail(cpc_Order_Temp__c newData){
        list<string> setEmail = new list<string>();
        // List<GC_CPC_Parameter__mdt> bridgerEmail = GC_CPC_Parameter__mdt.getall().values();
        // if(!bridgerEmail.isEmpty()){
        //     setEmail.addAll(bridgerEmail[0].BridgerPendingEmail__c.split(','));
        // }
        String src = newData.Program_Country__c;
        if(!String.isEmpty(src) && countryToMetadata.containsKey(src)){
            GC_CPC_Parameter__mdt mdt = countryToMetadata.get(src);                    
            setEmail.addAll(mdt.BridgerPendingEmail__c.split(','));
            Messaging.SingleEmailMessage approvalMail = new Messaging.SingleEmailMessage();
            String baseURL = URL.getSalesforceBaseUrl().toExternalForm();
            string programName = newData.Company_Name__c;
            String recordUrl = baseURL + '/lightning/r/cpc_Order_Temp__c/'+newData.Id+'/view';
            // String mailSubject =  String.format(System.Label.GC_CPC_BridgerPendingSubject, new List<String>{programName});
            String mailSubject =  String.format(System.Label.GC_CPC_BridgerPendingSubject, new List<String>{src,programName});

            String mailBody = String.format(System.Label.GC_CPC_BridgerPendingEmail, new List<String>{recordUrl, programName});
            System.debug(mailBody);
            approvalMail.setToAddresses(setEmail);
            approvalMail.setSubject(mailSubject);
            approvalMail.setHtmlBody(mailBody);
            mails.add(approvalMail);
        }
        
    }
    public static  bridgerinsightLexisnexisComWebservice.AssignResultsTo getStaticValuesRequest(String bridgerSettingId,  Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap){
        bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = new bridgerinsightLexisnexisComWebservice.AssignResultsTo();
        clAssignResultsTo.Roles = new bridgerinsightLexisnexisComWebservice.ArrayOfString();
        
        try {
            for(String StaticSettings: childSettingMap.keySet()){
                system.debug('ChildSettingsMap=========' + childSettingMap.get(StaticSettings));
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('RecordAssignmentType')) {
                    clAssignResultsTo.RecordAssignmentType=childSettingMap.get(StaticSettings).Attribute_Value__c;
                    system.debug('RecordAssignmentType========' +clAssignResultsTo.RecordAssignmentType);
                }
                
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('EmailNotification')) {
                    // clAssignResultsTo.EmailNotification=childSettingMap.get(StaticSettings).Attribute_Value__c;
                    clAssignResultsTo.EmailNotification=false;
                    system.debug('EmailNotification=====' +clAssignResultsTo.EmailNotification);
                }
                
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('Division')) {
                    clAssignResultsTo.Division=childSettingMap.get(StaticSettings).Attribute_Value__c;
                    system.debug('Division=====' +clAssignResultsTo.Division);
                }
                
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('Role')) {
                    system.debug('Role321====' +childSettingMap.get(StaticSettings).Attribute_Value__c);
                    clAssignResultsTo.Roles.Role = new List<String>();
                    clAssignResultsTo.Roles.Role.add(childSettingMap.get(StaticSettings).Attribute_Value__c);
                    //      clAssignResultsTo.Roles.Role= new String[]{childSettingMap.get(StaticSettings).Attribute_Value__c};
                    //    system.debug('Role===' +clAssignResultsTo.Roles.Role);
                    
                }
            }
            
        } catch (Exception e) {
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        return clAssignResultsTo;   
    }
    
   /* public static bridgerinsightLexisnexisComWebservice.Request getIndividualRequest( cpc_Order_Temp__c cpcOrder ){
        // Online_Credit_Application_Owner__c owner = ownerList[0];
        bridgerinsightLexisnexisComWebservice.Request req2 = new bridgerinsightLexisnexisComWebservice.Request();
        req2.Entity = 'Individual';
        
        // bridgerinsightLexisnexisComWebservice.Name 
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification1.Type_x = 'Proprietary_UID';
        identification1.Label = 'Proprietary_UID';
        req2.Name = name;
        
        system.debug('Name2 ::  '+name);
        // req2.Name = name;
        
        // bridgerinsightLexisnexisComWebservice.Address 
        
        
        bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
        address.Type_x = 'Unknown';
        address.Street1 = cpcOrder.Street_Address__c;
        address.City = cpcOrder.City__c;
        address.State = cpcOrder.State_Province__c;
        address.PostalCode = cpcOrder.Zip_Postal_Code__c;
        address.Country = cpcOrder.Country__c;
        req2.name.First = cpcOrder.First_Name__c;
        req2.name.Last = cpcOrder.Last_Name__c;
        system.debug('Address2 ::  '+address);
        
        // bridgerinsightLexisnexisComWebservice.ArrayOfAddress 
        bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req2.Addresses = addresses;
        identification1.Number_x = 'RelType-Primary';
        
        bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        identification.Number_x = cpcOrder.id;
        
        bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification2.Type_x = 'MemberID';
        identification2.Label = 'MemberID';
        identification2.Number_x = 'CPC-'+cpcOrder.Name;
        
         bridgerinsightLexisnexisComWebservice.Identification identification3 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification3.Type_x = 'AccountID';
        //identification3.Label = 'AccountId';
        identification3.Number_x = 'CAT CREDITS';
        
        bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
        
        identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2,identification3};
            req2.Identifications = identifications;
        system.debug('req1.Identifications ::  '+req2.Identifications);
        return req2;  
    }
    */
    @TestVisible
    private static bridgerinsightLexisnexisComWebservice.Request getBusinessRequest(cpc_Order_Temp__c cpcOrder){
        
        bridgerinsightLexisnexisComWebservice.Request req1 = new bridgerinsightLexisnexisComWebservice.Request();
        req1.Entity = 'unknown';
        
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        req1.Name = name;
        
        name.Business = cpcOrder.Company_Name__c;     
        system.debug('Name ::  '+name);
        
        
        bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
        address.Type_x = 'Unknown';
        address.Street1 = 		cpcOrder.Street_Address__c;
        address.City = 			cpcOrder.City__c;
        address.State = 		cpcOrder.State_Province__c;
        address.PostalCode = 	cpcOrder.Zip_Postal_Code__c;
        address.Country = 		cpcOrder.Country__c;
        system.debug('Address ::  '+address);
        
        bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req1.Addresses = addresses;
        
        bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        identification.Number_x = cpcOrder.id;
        
        bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification1.Type_x = 'Proprietary_UID';
        identification1.Label = 'Proprietary_UID';
        identification1.Number_x = 'RelType-Business';
        
        bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification2.Type_x = 	'MemberID';
        identification2.Label = 	'MemberID';
        identification2.Number_x = 	'CPC - '+cpcOrder.Company_Name__c;
        
        bridgerinsightLexisnexisComWebservice.Identification identification3 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification3.Type_x = 	'AccountID';
        //identification3.Label = 	'MemberID';
        identification3.Number_x = 	'CAT CREDITS';
        
        bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
        
        identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2,identification3};
            req1.Identifications = identifications;
        system.debug('req1.Identifications ::  '+req1.Identifications);
        
        return req1;
    }
    
    
    public static List <GC_OCA_Callout_Mapping__mdt > getStaticValuesParentSettings(String bridgerSettingId) {
        GC_OCA_Callout_Mapping__mdt BridgerSetting =GC_OCA_Utils.getCalloutSettingById(bridgerSettingId);
        System.debug('BridgerSetting ' + BridgerSetting);
        List<GC_OCA_Callout_Mapping__mdt> ParentSettings= new List <GC_OCA_Callout_Mapping__mdt>();
        List < GC_OCA_Callout_Static_Value__mdt > ChildSettings = new List < GC_OCA_Callout_Static_Value__mdt > ();
        try {
            ParentSettings =[ Select Id,CallOut__c from GC_OCA_Callout_Mapping__mdt where Id =: BridgerSetting.Id WITH USER_MODE]; 
            //DeveloperName ='US_Bridger_Callout'];
            system.debug('Callout Static Values' + ParentSettings);
        } catch (Exception e) {
            System.debug('ParentSettings failed ' + e);
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        return ParentSettings;
        
        
    }
    
    public static Map<String,GC_OCA_Callout_Static_Value__mdt>  getStaticValuesChildSettingsMap(String bridgerSettingId) {
        List < GC_OCA_Callout_Mapping__mdt > parentData = getStaticValuesParentSettings(bridgerSettingId);
        system.debug('Parent=========' + parentData);
        Map<String,GC_OCA_Callout_Static_Value__mdt> ChildSettingsMap = new Map<String,GC_OCA_Callout_Static_Value__mdt>([select id,Attribute_Name__c,Attribute_Value__c,GC_OCA_Callout_Mapping__c from GC_OCA_Callout_Static_Value__mdt 
                                                                                                                          where GC_OCA_Callout_Mapping__c=:parentData[0].Id WITH USER_MODE]);
        return ChildSettingsMap;
    }
    
}