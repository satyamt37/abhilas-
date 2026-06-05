/**
 * class to build a request and make a callout to Bridger before generating CVA contract documents
 * 
 * @author Perficient
 * @date 10/20/2022
 */
public with sharing class GC_CVA_OFAC_Callout {
    public static Final String SCREENING_CALLOUT_FAILED = 'Failed';
    public static Final String UNISON_CUSTOMER_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController');
    public static Final String AFTERMARKET_PROSPECT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');    
    public static Final String NO_RESULTS = GC_CVA_Utilities.getSetting('Setting', 'OFAC_No_Results', null);
    public static Final String BRIDGER_REVIEW_NEEDED = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Bridger Review Needed', null);
    public static Final String BRIDGER_INTEGRATION_FAILURE = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Bridger Integration Failure', null);
    /**
     * method used to create the Bridge API search request and call the API
     * 
     * @param oppId - the Id of Opportunity object related to the CVA
     * @return result - return Passed or Failed as a string
     */
    @AuraEnabled
    public static OFAC_Result__c invokeBridger(Id oppId) {
        Opportunity opp = new Opportunity();
        String failed = SCREENING_CALLOUT_FAILED;
        String request = '';
        String response = '';
        Boolean featureIsActive = false;
        Boolean bypassBridger = false;
        GC_OCA_Callout_Mapping__mdt bridgerSettings = new GC_OCA_Callout_Mapping__mdt();
        try {
            featureIsActive = GC_CVA_Utilities.isFeatureActive('Send_Bridger_Callout');
            bypassBridger = GC_CVA_Utilities.isFeatureActive('Bypass_Bridger');
            bridgerSettings = [SELECT Id FROM GC_OCA_Callout_Mapping__mdt WHERE Inactive__c = false AND Label = 'US_CVA_Bridger_Callout' WITH USER_MODE LIMIT 1];  //Added inactive field by navaneeth for configuring metadata 64482
            opp = [
                SELECT Id, CVA_Contact_First_Name__c, CVA_Contact_Last_Name__c, AccountId, Account.Name, Account.BillingState, 
                        Account.BillingCity, Account.BillingStreet, Account.BillingCountry, Account.Account_Ship_To_State_Province__c, 
                        Account.Account_Ship_To_Country__c, Account.Account_Ship_To_Address1__c, Account.Account_Ship_To_City__c,
                        Account.RecordType.DeveloperName, Dealer__c, CVA_Reference_Number_Auto__c, Name
                FROM Opportunity WHERE Id = :String.escapeSingleQuotes(oppId) WITH USER_MODE LIMIT 1
            ];
        } catch(Exception e) { //unable to access bridger setting or the Opportunity
            System.debug(e.getMessage());
            return null;
        }
        String contactName = opp.CVA_Contact_First_Name__c + ' ' + opp.CVA_Contact_Last_Name__c;
        OFAC_Result__c ofac;
        Boolean previousOfacExists = false;
        Boolean previousTryFailed = false;
        Boolean isResolved = false;
        Opportunity oppToUpdate = new Opportunity(Id=opp.Id);
        oppToUpdate.OFAC_Callout_Failed__c = false;
        try{
            ofac = GC_CVA_ContractDocumentsController.getOFACResult(opp.Id);
            if(ofac!=null){
                previousOfacExists = true;
                previousTryFailed = ofac.OFAC_Fail__c;
                isResolved = ofac.Resolved__c && ofac.Status__c.startsWithIgnoreCase(opp.Account.Name) && ofac.Status__c.contains(contactName.trim());
            }
        } catch(Exception e){
            ofac = new OFAC_Result__c();
        }
        if(ofac==null){
            ofac = new OFAC_Result__c();
        }
        // return the existing OFAC Result record if it's marked Resolved and contains the same account name and contact as the opportunity
        if(previousOfacExists && isResolved){
            return ofac;
        }

        try {
            // build the search request
            bridgerinsightLexisnexisComWebservice.SearchAPI1 api = new bridgerinsightLexisnexisComWebservice.SearchAPI1();
            bridgerinsightLexisnexisComWebservice.SearchRequest SearchRequest = new bridgerinsightLexisnexisComWebservice.SearchRequest();
            bridgerinsightLexisnexisComWebservice.Session session = new bridgerinsightLexisnexisComWebservice.Session();

            api.timeout_x = 120000;

            SearchRequest.Session = session;
            SearchRequest.requests = new bridgerinsightLexisnexisComWebservice.ArrayOfRequest();
            // call getRequest to add contact info from Opp into the request
            bridgerinsightLexisnexisComWebservice.Request req1 = getRequest(opp, 'Individual');
            bridgerinsightLexisnexisComWebservice.Request req2 = getRequest(opp, 'Business');

            SearchRequest.requests.Request = new list<bridgerinsightLexisnexisComWebservice.Request>();
            SearchRequest.requests.Request.add(req2);
            SearchRequest.requests.Request.add(req1);
            request = String.valueOf(SearchRequest.requests);

            Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= getStaticValuesChildSettingsMap(bridgerSettings.Id); 
            String sPredefineSearchName; 
            bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = getStaticValuesRequest(bridgerSettings.Id, childSettingMap);
            System.debug('clAssignResultsTo===>' + JSON.serializePretty(clAssignResultsTo));
          
            for(String StaticSettings: childSettingMap.keySet()){
                System.debug('ChildSettingsMap=========' + childSettingMap.get(StaticSettings));
                if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('sPredefineSearchName')) {
                    sPredefineSearchName = childSettingMap.get(StaticSettings).Attribute_Value__c;
                    System.debug('sPredefineSearchName====' + sPredefineSearchName);
                }
            }

            //do not send the request if the callout is disabled in GC_CVA_Feature_Active custom setting
            if(!featureIsActive) {
                oppToUpdate.OFAC_Callout_Failed__c = true;
                Database.update(oppToUpdate, AccessLevel.USER_MODE);
                createCaseForFailedBridgerScreening(opp, BRIDGER_INTEGRATION_FAILURE);
                return null;
            }
            //bypass Bridger if the bypass flag is true in the CVA_Feature_Active custom setting 
            if(bypassBridger && GC_Utility.isSandbox){
                if(!previousOfacExists){
                    ofac.Aftermarkt_Opprtunity__c = opp.Id;
                }
                String statusText = opp.Account.Name + ': ' + NO_RESULTS + ' / ' + contactName.trim() + ': ' + NO_RESULTS;
                ofac.Name__c = opp.Account.Name + ' : ' + contactName.trim();
                ofac.Status__c = statusText;
                ofac.OFAC_Fail__c = false;
                ofac.Date__c = Date.today();
                GC_CVA_ContractDocumentsController.upsertOFAC(ofac);
                Database.update(oppToUpdate, AccessLevel.USER_MODE);
                return ofac;
            }
            //Otherwise,send the request
            bridgerinsightLexisnexisComWebservice.BISearchResponse apiresult = api.Search_x(SearchRequest, sPredefineSearchName, clAssignResultsTo);
            System.debug('apiresult ' + JSON.serializePretty(apiresult));
            response = String.valueOf(apiresult);
            
            if(apiresult.Error != null && apiresult.Error.Code != 200){
                oppToUpdate.OFAC_Callout_Failed__c = true;
                Database.update(oppToUpdate, AccessLevel.USER_MODE);
                createCaseForFailedBridgerScreening(opp, BRIDGER_INTEGRATION_FAILURE);
                return null;
            } else {
                //if(apiresult != null && apiresult.RecordList != null &&apiresult.RecordList.Record != null && !apiresult.RecordList.Record.isEmpty() )
                
                Boolean ofacFailed = false;
                String accountStatus;
                String contactStatus;
                for(integer i=0; i< apiresult.RecordList.Record.size(); i++) {
                    if(apiresult.RecordList.Record[i].RecordDetailInfo != null 
                    && apiresult.RecordList.Record[i].RecordDetailInfo.IDList != null 
                    && apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID != null &&
                    !apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID.isEmpty()) {
                        String statusRetrieved = apiresult.RecordList.Record[i]?.WatchList?.Status;
                        System.debug('statusRetrieved ' + statusRetrieved);
                        if(statusRetrieved != NO_RESULTS) {
                            ofacFailed = true;
                        }
                        for(bridgerinsightLexisnexisComWebservice.BIID idRec : apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID ){
                            if(idRec.Label == 'SF_ID' && idRec.Number_x == opp.AccountId) {
                                if(!previousOfacExists){
                                    ofac.Aftermarkt_Opprtunity__c = opp.Id;
                                }
                                ofac.Date__c = Date.today();
                                accountStatus = statusRetrieved;
                                system.debug('business applicant status 11 ' + statusRetrieved);
                            }
                            if(idRec.Label == 'SF_ID' && idRec.Number_x == opp.Id) {
                                if(!previousOfacExists){
                                    ofac.Aftermarkt_Opprtunity__c = opp.Id;
                                }
                                ofac.Date__c = Date.today();
                                contactStatus = statusRetrieved;
                                system.debug('individual applicant status  ' + statusRetrieved);
                            }
                        }
                    }
                }
                String statusText = opp.Account.Name + ': ' + accountStatus + ' / ' + contactName.trim() + ': ' + contactStatus;
                ofac.Name__c = opp.Account.Name + ' : ' + contactName.trim();
                ofac.Status__c = statusText;
                ofac.OFAC_Fail__c = ofacFailed;
                if(ofacFailed && !previousTryFailed){ // create a case if one hasn't already been created
                    createCaseForFailedBridgerScreening(opp, BRIDGER_REVIEW_NEEDED);
                }
                GC_CVA_ContractDocumentsController.upsertOFAC(ofac);
                Database.update(oppToUpdate, AccessLevel.USER_MODE);
                System.debug('response===> '+response);
                return ofac;
            }
        }catch(Exception e) {
            System.debug('Exception ' + e.getMessage());
            oppToUpdate.OFAC_Callout_Failed__c = true;
            Database.update(oppToUpdate, AccessLevel.USER_MODE);
            createCaseForFailedBridgerScreening(opp, BRIDGER_INTEGRATION_FAILURE);
            return null;
        }
    }
    
    //US 55141

    /**
     * method used to build the Bridger Request for the business and the individual
     * 
     * @param opp - the Opportunity object related to the CVA
     * @param type - what type of request to build, Business or Individual
     * @return req - bridgerinsightLexisnexisComWebservice.Request objects to be added to the Bridger Search array of requests
    */
    private static bridgerinsightLexisnexisComWebservice.Request getRequest(Opportunity opp, String type) {
        bridgerinsightLexisnexisComWebservice.Request req = new bridgerinsightLexisnexisComWebservice.Request();
        if(type == 'Individual') {
            req.Entity = 'Individual';

            // bridgerinsightLexisnexisComWebservice.Name 
            bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
            req.Name = name;
            req.name.First = sanitize(opp.CVA_Contact_First_Name__c);
            req.name.Last = sanitize(opp.CVA_Contact_Last_Name__c);

            // bridgerinsightLexisnexisComWebservice.Address
            bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
            address.Type_x = 'Unknown';

            if(opp.Account.RecordType.DeveloperName == UNISON_CUSTOMER_RECORD_TYPE) {
                address.State = opp.Account.Account_Ship_To_State_Province__c;
                address.Country = opp.Account.Account_Ship_To_Country__c;
                address.Street1 = opp.Account.Account_Ship_To_Address1__c;
                address.City = opp.Account.Account_Ship_To_City__c;
            }else if(opp.Account.RecordType.DeveloperName == AFTERMARKET_PROSPECT_RECORD_TYPE) {
                address.Street1 = opp.Account.BillingStreet;
                address.City = opp.Account.BillingCity;
                address.State = opp.Account.BillingState;
                address.Country = opp.Account.BillingCountry;
            }

            // bridgerinsightLexisnexisComWebservice.ArrayOfAddress 
            bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
            addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req.Addresses = addresses;

            bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
            identification.Type_x = 'OtherID';
            identification.Label = 'SF_ID';
            identification.Number_x = opp.Id;
            bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification1.Type_x = 'MemberID';
            identification1.Label = 'MemberID';
            identification1.Number_x = opp.CVA_Reference_Number_Auto__c;
            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
 
            identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification, identification1};
            req.Identifications = identifications;
        } else if(type == 'Business') {
            req.Entity = 'Business';
            
            // bridgerinsightLexisnexisComWebservice.Name 
            bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
            req.Name = name;
            name.Business = sanitize(opp.Account.Name);

            // bridgerinsightLexisnexisComWebservice.Address
            bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
            address.Type_x = 'Unknown';

            if(opp.Account.RecordType.DeveloperName == UNISON_CUSTOMER_RECORD_TYPE) {
                address.State = opp.Account.Account_Ship_To_State_Province__c;
                address.Country = opp.Account.Account_Ship_To_Country__c;
                address.Street1 = opp.Account.Account_Ship_To_Address1__c;
                address.City = opp.Account.Account_Ship_To_City__c;
            }else if(opp.Account.RecordType.DeveloperName == AFTERMARKET_PROSPECT_RECORD_TYPE) {
                address.Street1 = opp.Account.BillingStreet;
                address.City = opp.Account.BillingCity;
                address.State = opp.Account.BillingState;
                address.Country = opp.Account.BillingCountry;
            }

            // bridgerinsightLexisnexisComWebservice.ArrayOfAddress 
            bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
            addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req.Addresses = addresses;

            bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
            identification.Type_x = 'OtherID';
            identification.Label = 'SF_ID';
            identification.Number_x = opp.AccountId;
            bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification1.Type_x = 'MemberID';
            identification1.Label = 'MemberID';
            identification1.Number_x = opp.CVA_Reference_Number_Auto__c;
            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
 
            identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification, identification1};
            req.Identifications = identifications;
        }
        return req;
    }

    private static bridgerinsightLexisnexisComWebservice.AssignResultsTo getStaticValuesRequest(String bridgerSettingId,  Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap){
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

    private static Map<String,GC_OCA_Callout_Static_Value__mdt> getStaticValuesChildSettingsMap(String bridgerSettingId) {
        List<GC_OCA_Callout_Mapping__mdt> parentData = getStaticValuesParentSettings(bridgerSettingId);
        System.debug('Parent=========' + parentData);
        Map<String, GC_OCA_Callout_Static_Value__mdt> ChildSettingsMap = new Map<String, GC_OCA_Callout_Static_Value__mdt>(
            [SELECT Id, Attribute_Name__c, Attribute_Value__c, GC_OCA_Callout_Mapping__c 
            FROM GC_OCA_Callout_Static_Value__mdt 
            WHERE GC_OCA_Callout_Mapping__c = :parentData[0].Id WITH USER_MODE]);
       return ChildSettingsMap;
    }

    private static List <GC_OCA_Callout_Mapping__mdt> getStaticValuesParentSettings(String bridgerSettingId) {
        GC_OCA_Callout_Mapping__mdt BridgerSetting = GC_OCA_Utils.getCalloutSettingById(bridgerSettingId);
        System.debug('BridgerSetting ' + BridgerSetting);
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        List<GC_OCA_Callout_Mapping__mdt> ParentSettings = new List<GC_OCA_Callout_Mapping__mdt>();
        List<GC_OCA_Callout_Static_Value__mdt> ChildSettings = new List<GC_OCA_Callout_Static_Value__mdt>();
        try {
            ParentSettings = [SELECT Id, CallOut__c FROM GC_OCA_Callout_Mapping__mdt WHERE Inactive__c = false AND Id =: BridgerSetting.Id WITH USER_MODE];//Added inactive field by navaneeth for configuring metadata 64482
            system.debug('Callout Static Values' + ParentSettings);
        } catch (Exception e) {
            System.debug('ParentSettings failed ' + e);
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        return ParentSettings;
    }

    private static void createCaseForFailedBridgerScreening(Opportunity opp, String subject) {
        String CUSTOMER_SCREENING_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Screening', null);
        String OPEN_STATUS = GC_CVA_Utilities.getSetting('Field', 'Case Status - Open', null);
        User currentUser = [SELECT Id, FPD_Office__c, FPD_Division__c, Portal_Country__c, Country FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE];
        String userCountry = (currentUser.Portal_Country__c!=null) ? currentUser.Portal_Country__c : currentUser.Country;
        if(Test.isRunningTest()){
            userCountry = GC_CVA_OFAC_CalloutTest.testCountry;
        } else {
            if(userCountry!=null){
                if(userCountry.length()==2){
                    userCountry = GC_CVA_Utilities.getCountryName(userCountry);
                }
            }
        }
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Origination').getRecordTypeId();
        Id queueId = [SELECT Id FROM Group WHERE DeveloperName = 'CFAS_CatCVA_Origination' AND Type = 'Queue' LIMIT 1].Id;
        Case objCase = new Case();
        objCase.OwnerId = queueId;
        objCase.RecordTypeId = recordTypeId;
        objCase.Type = CUSTOMER_SCREENING_CASETYPE;
        objCase.FPD_Office__c = currentUser.FPD_Office__c;
        objCase.FPD_Division__c = currentUser.FPD_Division__c;
        objCase.Origin = 'Portal';
        objCase.Status = OPEN_STATUS;
        objCase.Dealer_Name__c = opp.Dealer__c;
        objCase.Country__c = 'US';
        objCase.Subject = subject;
        objCase.Priority = 'Medium';
        objCase.Reason = 'New';
        objCase.AccountId = opp.AccountId;
        objCase.CurrencyIsoCode = 'USD';
        objCase.Opportunity__c = opp.Id;
        Database.insert(objCase, false, AccessLevel.USER_MODE);
        System.debug('objCase Id '+objCase.Id);
    }
    private static String sanitize(String input){
        List<String> sanitizedOutput = new List<String>();
        for(String str : input.split(' ')){
            if(str.toLowerCase()=='and'){
                sanitizedOutput.add('&');
            } else if(str.toLowerCase()=='or'){
                continue;
                // leave 'or' out
            } else {
                sanitizedOutput.add(str);
            }
        }
        return String.join(sanitizedOutput, ' ');
    }
}