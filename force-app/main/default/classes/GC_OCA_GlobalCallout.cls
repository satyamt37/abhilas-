public with sharing class GC_OCA_GlobalCallout  {
    public Online_Credit_Application__c ocaData {get; private set;}
    public static final string PAY_HISTORY = 'Pay History';
    public static final string PASSED = 'Passed';
    public static final string NOT_PASSED = 'Not Passed';
    public static final string CALLOUT_FAILED = 'Callout Failed';
    public static final string NULL_RESPONSE = 'Response is null';
    public static final List<String> totalOwner = new List<String>{
        'Owner1','Owner2','Owner3','Owner4'
    };
        


    public static void invokeBridger(Online_Credit_Application__c newData, 
                                     GC_OCA_Callout_Mapping__mdt bridgerSettings,
                                     String currentComponent,
                                     List<Online_Credit_Application_Owner__c> ownerList){
        Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= getStaticValuesChildSettingsMap(bridgerSettings.Id); 
        String SCREENING_CALLOUT_FAILED,SCREENING_PASSED,NO_RESULTS,SCREENING_PENDED;
        for(String StaticSettings: childSettingMap.keySet()){
            system.debug('Briger screening' + childSettingMap.get(StaticSettings));
           if(childSettingMap.get(StaticSettings).Attribute_Name__c.equalsIgnoreCase('SCREENING_CALLOUT_FAILED')) {
            SCREENING_CALLOUT_FAILED =childSettingMap.get(StaticSettings).Attribute_Value__c;
            system.debug('SCREENING_CALLOUT_FAILED' +SCREENING_CALLOUT_FAILED);
           }
           if(childSettingMap.get(StaticSettings).Attribute_Name__c.equalsIgnoreCase('SCREENING_PASSED')) {
            SCREENING_PASSED =childSettingMap.get(StaticSettings).Attribute_Value__c;
            system.debug('SCREENING_PASSED' +SCREENING_PASSED);
           }
           if(childSettingMap.get(StaticSettings).Attribute_Name__c.equalsIgnoreCase('NO_RESULTS')) {
            NO_RESULTS =childSettingMap.get(StaticSettings).Attribute_Value__c;
            system.debug('NO_RESULTS' +NO_RESULTS);
           }
           if(childSettingMap.get(StaticSettings).Attribute_Name__c.equalsIgnoreCase('SCREENING_PENDED')) {
                SCREENING_PENDED=childSettingMap.get(StaticSettings).Attribute_Value__c;
                system.debug('SCREENING_PENDED' +SCREENING_PENDED);
             }
            }
        String result = SCREENING_PASSED;
        String failed = SCREENING_CALLOUT_FAILED;
        String request = '';
        String response = '';

        Online_Credit_Application__c ocaData = new Online_Credit_Application__c(id = newData.Id);
        List<Online_Credit_Application_Owner__c> newOwnerList  = new List<Online_Credit_Application_Owner__c>();
        List<Director__c> newDirectorList  = new List<Director__c>();
        List<Director__c> directorList = new List<Director__c>();
        
        try {
            bridgerinsightLexisnexisComWebservice.SearchAPI1 api = new bridgerinsightLexisnexisComWebservice.SearchAPI1();
            bridgerinsightLexisnexisComWebservice.SearchRequest SearchRequest = new bridgerinsightLexisnexisComWebservice.SearchRequest();
            bridgerinsightLexisnexisComWebservice.Session session = new bridgerinsightLexisnexisComWebservice.Session();
            api.timeout_x = 120000;
            SearchRequest.Session = session;
            SearchRequest.requests = new bridgerinsightLexisnexisComWebservice.ArrayOfRequest();
            bridgerinsightLexisnexisComWebservice.Request req1 = getBusinessRequest(newData);
            if(Test.isRunningTest() && currentComponent == 'test error'){
                req1.Entity = 'test error';
            }
            SearchRequest.requests.Request = new list<bridgerinsightLexisnexisComWebservice.Request>();
            SearchRequest.requests.Request.add(req1);
            request = String.valueOf(SearchRequest.requests);
            bridgerinsightLexisnexisComWebservice.Request req2;
            bridgerinsightLexisnexisComWebservice.Request req4;
            bridgerinsightLexisnexisComWebservice.Request req5;
            bridgerinsightLexisnexisComWebservice.Request req6;
            System.debug('owner list 64'+ownerList);
               if(!ownerList.isEmpty()){
               

                for( Online_Credit_Application_Owner__c owner  : ownerList){
                    System.debug('owner list '+owner);
                    System.debug('Mexico_Business_type__c '+newData.Mexico_Business_type__c);
                    if(newData.Mexico_Business_type__c == true){  //added by ankita country condition for MX
                    if(totalOwner.contains(owner.Related_Party_Type__c) && !owner.Is_Primary__c ){
                        
                   req4 = getOwner1Request(owner,newData);
                        System.debug('req4 '+req4);
                        SearchRequest.requests.Request.add(req4); 
                    }else if(owner.Related_Party_Type__c =='Real Propreitator'){
                        
                      req5 = getRealProprietorRequest(owner,newData);
                        System.debug('req5 '+req5);
                        SearchRequest.requests.Request.add(req5); 
                    }else if(owner.Related_Party_Type__c == 'Resource Provider'){
                        
                        req6 = getResourceProviderRequest(owner,newData);
                        System.debug('req6 '+req6);
                        SearchRequest.requests.Request.add(req6); 
                    }else{
                        req2 = getIndividualRequest(owner,newData);
                        SearchRequest.requests.Request.add(req2);
                        System.debug('req2 '+req2);
                  
                    }
                    }
                    else{
                        req2 = getIndividualRequest(owner,newData);
                        SearchRequest.requests.Request.add(req2);
                    }
                  //  System.debug('owner list 1 '+owner);
                    //System.debug('req2 '+req2);
                  
                    //System.debug('req5 '+req5);
                  
                }
              
                    // SearchRequest.requests.Request.add(req2);
                    // SearchRequest.requests.Request.add(req4); 
                    // SearchRequest.requests.Request.add(req5); 
                    // SearchRequest.requests.Request.add(req6); 
                   
            }

            // Director Logic
            User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
            if(currentUserInfo.Portal_Country__c == 'CA' && newData.Business_Type__c != 'Sole Proprietor') {
                directorList = [select id, FirstName__c, lastName__c, Online_Credit_Application__c 
                                from Director__c where Online_Credit_Application__c =: newData.Id and Trigger_Bridger_Callout__c = true];
                if(!directorList.isEmpty()) {
                    createBridgerDirectorRequests(SearchRequest.requests.Request,directorList, newData);
                }
            }
            
          

            // Added by ashwini to pass contact fname & lname to bridger - Paper App
            // Commented for US: 29948
        //   if ((GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(newData.recordTypeID))){
        //    bridgerinsightLexisnexisComWebservice.Request req3 = getBusinessContactRequest(newData);
        //    SearchRequest.requests.Request.add(req3);
        //    }

           System.debug('SearchRequest '+SearchRequest);
        //added by ashwini
        // Updated by Santoshi
        Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMaps= getStaticValuesChildSettingsMap(bridgerSettings.Id); 
        String sPredefineSearchName; 
              bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = getStaticValuesRequest(bridgerSettings.Id,childSettingMap);
           for(String StaticSetting: childSettingMaps.keySet()){
           if(childSettingMaps.get(StaticSetting).Attribute_Name__c.equalsIgnoreCase('sPredefineSearchName')) {
               sPredefineSearchName=childSettingMaps.get(StaticSetting).Attribute_Value__c;
               system.debug('sPredefineSearchName' +sPredefineSearchName);
            }
        }
          bridgerinsightLexisnexisComWebservice.BISearchResponse apiresult = api.Search_x(SearchRequest, sPredefineSearchName,clAssignResultsTo);
            System.debug('apiresult '+apiresult);
            system.debug(LoggingLevel.INFO,'in apiresult'+ apiresult);
            response = String.valueOf(apiresult);
            system.debug(LoggingLevel.INFO,'in response'+ response);
            newOwnerList.clear();
            newDirectorList.clear();
            if(apiresult.Error != null && apiresult.Error.Code != 200){
                ocaData.Screening__c = SCREENING_CALLOUT_FAILED; 
                if((GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(newData.recordTypeID))){
                    ocaData.Screening_Primary_Contact__c = SCREENING_CALLOUT_FAILED;
                }
                for(Online_Credit_Application_Owner__c owners : ownerList){
                                            Online_Credit_Application_Owner__c  tempOwner = new Online_Credit_Application_Owner__c(id=owners.Id,Screening__c = SCREENING_CALLOUT_FAILED);
                                            newOwnerList.add(tempOwner);
                                        }
                for(Director__c d : directorList){
                                            Director__c  tempDirector = new Director__c(id=d.Id,Screening__c = SCREENING_CALLOUT_FAILED);
                                            newDirectorList.add(tempDirector);
                                        }
                if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                 update newOwnerList;
                }
                if(Schema.sObjectType.Director__c.isUpdateable() && newDirectorList.size() > 0){
                 update newDirectorList;
                }
            } else {
                 newOwnerList.clear();
                 newDirectorList.clear();
                  if(apiresult != null && apiresult.RecordList != null &&apiresult.RecordList.Record != null && !apiresult.RecordList.Record.isEmpty() )
                        for(integer i=0; i< apiresult.RecordList.Record.size(); i++) {//bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord.BIRecord singleRecord :apiresult.RecordList.Record ){
                            //Boolean idExists = apiresult.RecordList.Record[i]?.RecordDetailInfo?.IDList?.ID;
                            // System.debug('check inside 112'+ apiresult.RecordList.Record.size());
                            if(apiresult.RecordList.Record[i].RecordDetailInfo != null 
                            && apiresult.RecordList.Record[i].RecordDetailInfo.IDList != null 
                            && apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID != null &&
                            !apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID.isEmpty()) {
                                String statusRetrieved = apiresult.RecordList.Record[i]?.WatchList?.Status;
                                String screeningVal ='';
                             
                                for(bridgerinsightLexisnexisComWebservice.BIID idRec : apiresult.RecordList.Record[i].RecordDetailInfo.IDList.ID ){
                                    for(Online_Credit_Application_Owner__c owner : ownerList){  
                                        
                                        if(idRec.Label == 'SF_ID' && idRec.Number_x == owner.Id){
                                            screeningVal = statusRetrieved == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;
                                            Online_Credit_Application_Owner__c  tempOwner = new Online_Credit_Application_Owner__c(id=owner.Id,Screening__c = screeningVal);
                                            newOwnerList.add(tempOwner);
                                        }
                                    }
                                    for(Director__c director : directorList){  
                                        
                                        if(idRec.Label == 'SF_ID' && idRec.Number_x == director.Id){
                                            screeningVal = statusRetrieved == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;
                                            Director__c  tempDirector = new Director__c(id=director.Id,Screening__c = screeningVal);
                                            tempDirector.Trigger_Bridger_Callout__c = false;
                                            newDirectorList.add(tempDirector);
                                        }
                                    }
                                    if(idRec.Label == 'SF_ID' && idRec.Number_x == ocaData.Id){
                                        ocaData.Screening__c  = statusRetrieved == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;
                                    }
                                    if(idRec.Label == 'SF_ID' && idRec.Number_x == newData.Business_contact__r.Id){
                                        if((GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(newData.recordTypeID))){
                                            ocaData.Screening_Primary_Contact__c = statusRetrieved == NO_RESULTS ? SCREENING_PASSED: SCREENING_PENDED;  
                                        }
                                    }
                                    
                                }
                        
                        }
                    }
            }
            // system.debug('Bridger Call Error    '+apiresult.Error);
            // system.debug('Bridger Call Result    '+apiresult.RecordList);
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Account_fields_Changed__c.isUpdateable()) {
                 ocaData.Is_Account_fields_Changed__c = false;
            }
            if (Schema.sObjectType.Online_Credit_Application__c.fields.is_RelatedPartyFieldsChanged__c.isUpdateable()) {
                 ocaData.is_RelatedPartyFieldsChanged__c = false;
            }
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Contact_fields_Changed__c.isUpdateable()) {
                 ocaData.Is_Contact_fields_Changed__c = false;
            }
           
            
              GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.BRIDGER, ocaData.Id);
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                update ocaData;
            }
            if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                // Checkmarx changes for US22141 -- START
                //Remove inaccesible fields
                if( newOwnerList != null && ! newOwnerList.isEmpty()) {
                    SObjectAccessDecision securityDecisionUpdatedOwnerList = Security.stripInaccessible(AccessType.UPDATABLE, newOwnerList);
                    update securityDecisionUpdatedOwnerList.getRecords();
                }
            }
            if(Schema.sObjectType.Director__c.isUpdateable() && newDirectorList.size() > 0){
                System.debug('Check for Update 244 - new Director List'+newDirectorList);
                update newDirectorList;
            }
            //Confirm Before and After results are the same
            // System.debug('Before Security Strip');
            // System.debug(ownerList);
            // System.debug('After Security Strip');
            // System.debug(securityDecisionUpdatedOwnerList.getRecords());
            // update ownerList;
            // Checkmarx changes for US22141 -- END
           
            
        } catch (Exception e){
            newOwnerList.clear();
            newDirectorList.clear();
            System.debug('Bridger Exception '+e.getMessage());
            system.debug(LoggingLevel.INFO,'in exception'+ e.getMessage()+'at line'+e.getStackTraceString());
           if (Schema.sObjectType.Online_Credit_Application__c.fields.Screening__c.isUpdateable()) {
                 ocaData.Screening__c = failed;
            }
            if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(newData.recordTypeID)){
           
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Screening__c.isUpdateable()) {
                ocaData.Screening_Primary_Contact__c = failed;
           }
        }
            
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.BRIDGER, ocaData.Id);
        
            for(Online_Credit_Application_Owner__c owners : ownerList){
                                            Online_Credit_Application_Owner__c  tempOwner = new Online_Credit_Application_Owner__c(id=owners.Id,Screening__c = SCREENING_CALLOUT_FAILED);
                                            newOwnerList.add(tempOwner);
                                        }
            for(Director__c d : directorList){
                                            Director__c  tempDirector = new Director__c(id=d.Id,Screening__c = SCREENING_CALLOUT_FAILED);
                                            newDirectorList.add(tempDirector); 
                                        }
            if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
            update newOwnerList; 
            }
            if(Schema.sObjectType.Director__c.isUpdateable() && newDirectorList.size() > 0){
                update newDirectorList;
            }
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
            update ocaData;
            }
           system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            GC_OCA_Utils.logCalloutException ('callout:GISDataPower_FPDMiddleware_SearchAPI',request, e.getMessage(),
                                              response,bridgerSettings.callout__c, ocaData, bridgerSettings) ; // this should alos be added if response is not 200
        }
    }

    public static bridgerinsightLexisnexisComWebservice.Request getBusinessRequest(Online_Credit_Application__c ocaData){
        bridgerinsightLexisnexisComWebservice.Request req1 = new bridgerinsightLexisnexisComWebservice.Request();
        req1.Entity = 'Business';
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        req1.Name = name;
        name.Business = ocaData.Account__r.Name;     
        //system.debug('Name  '+name);
        //system.debug('Name2 in business '+ocaData.Mexico_Business_type__c);
        //system.debug('OCA Locale: ' + ocaData.OCA_Locale__c);
        bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
        address.Type_x = 'Unknown';
       if(ocaData.Mexico_Business_type__c == true){
        address.Street1 = ocaData.Account__r.ShippingStreet;
        address.City = ocaData.Account__r.ShippingCity;
        address.State = ocaData.Account__r.ShippingState;
        address.PostalCode = ocaData.Account__r.ShippingPostalCode;
        address.Country = ocaData.Account__r.ShippingCountry;
       }else{
        address.Street1 = ocaData.Account__r.BillingStreet;
        address.City = ocaData.Account__r.BillingCity;
        address.State = ocaData.Account__r.BillingState;
        address.PostalCode = ocaData.Account__r.BillingPostalCode;
        address.Country = ocaData.Account__r.Billing_Country_OCA__c;
        //system.debug('Address  '+address);
       }
        bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req1.Addresses = addresses;
            bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
            identification.Type_x = 'OtherID';
            identification.Label = 'SF_ID';
            identification.Number_x = ocaData.id;
            bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification1.Type_x = 'Proprietary_UID';
            identification1.Label = 'Proprietary_UID';
            identification1.Number_x = 'RelType-Business';
            bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
        if(ocaData.OCA_Locale__c != null && ocaData.OCA_Locale__c == 'en_AU') { // Added for AU - 79436 story
            identification2.Type_x = 'AccountID';
            identification2.Label = 'AccountID';
        }else{
            identification2.Type_x = 'MemberID';
            identification2.Label = 'MemberID';
        }
               
            identification2.Number_x = ocaData.Name;
            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
            identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2};
            req1.Identifications = identifications;
            //system.debug('req1.Identifications for Business   '+req1.Identifications);
        return req1;
    }

    public static void createBridgerDirectorRequests(list<bridgerinsightLexisnexisComWebservice.Request> requests, List<Director__c> directors, Online_Credit_Application__c ocaData) {
        if (requests == null) {
            requests = new List<bridgerinsightLexisnexisComWebservice.Request>();
        }
        if (directors == null || directors.isEmpty()) {
            return;
        }
        for(Director__c dir : directors) {
            if (dir == null) continue;
            bridgerinsightLexisnexisComWebservice.Request newRequest = new bridgerinsightLexisnexisComWebservice.Request();
            // Mapping
            newRequest.Entity = 'Individual';
            bridgerinsightLexisnexisComWebservice.Name nm =
                new bridgerinsightLexisnexisComWebservice.Name();
            newRequest.Name = nm;
            nm.First = dir.FirstName__c;
            nm.Last  = dir.LastName__c;
            
            bridgerinsightLexisnexisComWebservice.Identification identSfId =
                new bridgerinsightLexisnexisComWebservice.Identification();
            identSfId.Type_x  = 'OtherID';
            identSfId.Label   = 'SF_ID';
            identSfId.Number_x = String.valueOf(dir.Id);

            bridgerinsightLexisnexisComWebservice.Identification identProp =
                new bridgerinsightLexisnexisComWebservice.Identification();
            identProp.Type_x  = 'Proprietary_UID';
            identProp.Label   = 'Proprietary_UID';
            identProp.Number_x = 'RelType-Director';

            bridgerinsightLexisnexisComWebservice.Identification identMemberOrAcct =
                new bridgerinsightLexisnexisComWebservice.Identification();
            if (ocaData != null && ocaData.OCA_Locale__c == 'en_AU') {
                identMemberOrAcct.Type_x = 'AccountID';
                identMemberOrAcct.Label  = 'AccountID';
            } else {
                identMemberOrAcct.Type_x = 'MemberID';
                identMemberOrAcct.Label  = 'MemberID';
            }
            if (ocaData != null) {
                identMemberOrAcct.Number_x = ocaData.Name;
            }

            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification idArray =
                new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
            idArray.Identification = new bridgerinsightLexisnexisComWebservice.Identification[] {
                identSfId, identProp, identMemberOrAcct
            };
            newRequest.Identifications = idArray;

            requests.add(newRequest);
        }
    }

    public static bridgerinsightLexisnexisComWebservice.Request getIndividualRequest( Online_Credit_Application_Owner__c owner, Online_Credit_Application__c ocaData ){
         system.debug('in individual request');
        bridgerinsightLexisnexisComWebservice.Request req2 = new bridgerinsightLexisnexisComWebservice.Request();
        if(owner.Co_Applicant_Type__c != null && owner.Is_Primary__c == false){
          req2.Entity = owner.Co_Applicant_Type__c; 
        } else {
        req2.Entity = 'Individual';   
        }
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification1.Type_x = 'Proprietary_UID';
        identification1.Label = 'Proprietary_UID';
        req2.Name = name;
        //system.debug('Name2 '+ocaData.Mexico_Business_type__c);
        bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
        if(owner.Is_Primary__c || (ocaData.Mexico_Business_type__c == true && (owner.Is_Primary__c== true || owner.Related_Party_Type__c =='Primary'))){
            //bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
            address.Type_x = 'Unknown';
            address.Street1 = owner.Contact__r.MailingStreet;
            address.City = owner.Contact__r.MailingCity;
            address.State = owner.Contact__r.MailingState;
            address.PostalCode = owner.Contact__r.MailingPostalCode;
            address.Country = owner.Contact__r.MailingCountry;
            req2.name.First = owner.Contact__r.firstName;
            req2.name.Last = owner.Contact__r.lastName;
            if(ocaData.Mexico_Business_type__c == true){
                req2.name.SecondSurname = owner.Second_Last_Name__c;
            }
        //system.debug('Address2 '+address);
        bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
            req2.Addresses = addresses;
            identification1.Number_x = 'RelType-Primary';
        }else {

        if(owner.Co_Applicant_Type__c == 'Business') {
            req2.name.Business = owner.Business_Name__c ;

        } else {
                req2.name.First = owner.First_Name__c;
                req2.name.Last = owner.Last_Name__c;
            }
            
            if(ocaData.Mexico_Business_type__c == true){
                req2.name.SecondSurname = owner.Second_Last_Name__c;
                }
            identification1.Number_x = 'RelType-Coapp';
            // Added to pass the address of coapp 
            String Unknown = GC_OCA_Callout_Static_Value__mdt.getInstance('Bridger_Call_Unknown').Attribute_Value__c;
            address.Type_x = Unknown;
            address.Country =  ocaData.Business_Contact__r.MailingCountry;
           // system.debug('Address269 '+address);
            bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
            addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
                req2.Addresses = addresses;
        } 

        bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        identification.Number_x = owner.id;
            bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
        if(ocaData.OCA_Locale__c != null && ocaData.OCA_Locale__c == 'en_AU') { // Added for AU - 79436 story
            identification2.Type_x = 'AccountID';
            identification2.Label = 'AccountID';
        } else{
            identification2.Type_x = 'MemberID';
            identification2.Label = 'MemberID';
        }
            identification2.Number_x = ocaData.Name;
        bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
        identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2};
        req2.Identifications = identifications;
        //system.debug('req1.Identifications for getIndividualRequest  '+req2.Identifications);
        return req2;  
    } 
    //added by ankita to pass owner info to bridger call
    public static bridgerinsightLexisnexisComWebservice.Request getOwner1Request( Online_Credit_Application_Owner__c owner, Online_Credit_Application__c ocaData ){
        system.debug('in owner request');
        bridgerinsightLexisnexisComWebservice.Request req4 = new bridgerinsightLexisnexisComWebservice.Request();
     //   req2.Entity = 'Individual';
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification1.Type_x = 'Proprietary_UID';
        identification1.Label = 'Proprietary_UID';
        identification1.Number_x = 'RelType-Owner';
        req4.Entity = 'Individual';
        req4.Name = name;
        system.debug('Name2 '+name);
        //bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
      
        req4.name.First = owner.Contact__r.firstName;
        req4.name.Last = owner.Contact__r.lastName;
        req4.name.SecondSurname = owner.Second_Last_Name__c;
        //system.debug('Address2 '+address);
        // bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        // addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
        //     req4.Addresses = addresses;
           
            String Unknown = GC_OCA_Callout_Static_Value__mdt.getInstance('Bridger_Call_Unknown').Attribute_Value__c;
           // address.Type_x = Unknown;
        //     address.Country =  ocaData.Business_Contact__r.MailingCountry;
        //    // system.debug('Address269 '+address);
        //     bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        //     addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
        //         req4.Addresses = addresses;
    
        bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        identification.Number_x = owner.id;
            bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification2.Type_x = 'MemberID';
            identification2.Label = 'MemberID';
            identification2.Number_x = ocaData.Name;
        bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
        identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2};
        req4.Identifications = identifications;
        system.debug('req1.Identifications getOwner1Request  '+req4.Identifications);
        return req4;  
    } 
    public static bridgerinsightLexisnexisComWebservice.Request getRealProprietorRequest( Online_Credit_Application_Owner__c owner, Online_Credit_Application__c ocaData ){
        system.debug('in real request');
        bridgerinsightLexisnexisComWebservice.Request req5 = new bridgerinsightLexisnexisComWebservice.Request();
     //   req2.Entity = 'Individual';
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification1.Type_x = 'Proprietary_UID';
        identification1.Label = 'Proprietary_UID';
        req5.Entity = 'Individual';
        req5.Name = name;
        system.debug('Name2 '+name);
        bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
        address.Type_x = 'Unknown';
        address.Street1 = owner.Contact__r.MailingStreet;
        address.City = owner.Contact__r.MailingCity;
        address.State = owner.Contact__r.MailingState;
        address.PostalCode = owner.Contact__r.MailingPostalCode;
        address.Country = owner.Contact__r.MailingCountry;
        req5.name.First = owner.Contact__r.firstName;
        req5.name.Last = owner.Contact__r.lastName;
        req5.name.SecondSurname = owner.Second_Last_Name__c;
        //system.debug('Address2 '+address);
        bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
        req5.Addresses = addresses;
            identification1.Number_x = 'RelType-Proprietor';
            String Unknown = GC_OCA_Callout_Static_Value__mdt.getInstance('Bridger_Call_Unknown').Attribute_Value__c;
            address.Type_x = Unknown;
         //   address.Country =  ocaData.Business_Contact__r.MailingCountry;
           // system.debug('Address269 '+address);
            // bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
            // addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
           // req5.Addresses = addresses;
         

        bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        identification.Number_x = owner.id;
            bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification2.Type_x = 'MemberID';
            identification2.Label = 'MemberID';
            identification2.Number_x = ocaData.Name;
        bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
        identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2};
        req5.Identifications = identifications;
        //system.debug('req1.Identifications getRealProprietorRequest  '+req5.Identifications);
        return req5;  
    }
    public static bridgerinsightLexisnexisComWebservice.Request getResourceProviderRequest( Online_Credit_Application_Owner__c owner, Online_Credit_Application__c ocaData ){
        bridgerinsightLexisnexisComWebservice.Request req6 = new bridgerinsightLexisnexisComWebservice.Request();
     //   req2.Entity = 'Individual';
        bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
        bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
        identification1.Type_x = 'Proprietary_UID';
        identification1.Label = 'Proprietary_UID';
        req6.Entity = 'Individual';
        req6.Name = name;
        system.debug('Name2 '+name);
        bridgerinsightLexisnexisComWebservice.Address address = new bridgerinsightLexisnexisComWebservice.Address();
        address.Type_x = 'Unknown';
        address.Street1 = owner.Contact__r.MailingStreet;
        address.City = owner.Contact__r.MailingCity;
        address.State = owner.Contact__r.MailingState;
        address.PostalCode = owner.Contact__r.MailingPostalCode;
        address.Country = owner.Contact__r.MailingCountry;
        req6.name.First = owner.Contact__r.firstName;
        req6.name.Last = owner.Contact__r.lastName;
        req6.name.SecondSurname = owner.Second_Last_Name__c;
        //system.debug('Address2 '+address);
        bridgerinsightLexisnexisComWebservice.ArrayOfAddress addresses = new bridgerinsightLexisnexisComWebservice.ArrayOfAddress();
        addresses.Address = new bridgerinsightLexisnexisComWebservice.Address[]{address};
        req6.Addresses = addresses;
            identification1.Number_x = 'RelType-Resource';
            String Unknown = GC_OCA_Callout_Static_Value__mdt.getInstance('Bridger_Call_Unknown').Attribute_Value__c;
            address.Type_x = Unknown;
          //  address.Country =  ocaData.Business_Contact__r.MailingCountry;
         
        bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        identification.Number_x = owner.id;
            bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification2.Type_x = 'MemberID';
            identification2.Label = 'MemberID';
            identification2.Number_x = ocaData.Name;
        bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
        identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2};
        req6.Identifications = identifications;
        //system.debug('req1.Identifications getResourceProviderRequest  '+req6.Identifications);
        return req6;  
    }
   // Added by ashwini to pass contact fname & lname to bridger - Paper App
   public static bridgerinsightLexisnexisComWebservice.Request getBusinessContactRequest(Online_Credit_Application__c ocaRec){
    bridgerinsightLexisnexisComWebservice.Request req3 = new bridgerinsightLexisnexisComWebservice.Request();
    bridgerinsightLexisnexisComWebservice.Name name = new bridgerinsightLexisnexisComWebservice.Name();
    req3.Name = name;
    req3.Entity = 'Individual';
    req3.name.First = ocaRec.Business_Contact__r.firstName;
    req3.name.Last = ocaRec.Business_Contact__r.lastName; 

    bridgerinsightLexisnexisComWebservice.Identification identification1 = new bridgerinsightLexisnexisComWebservice.Identification();
    identification1.Type_x = 'Proprietary_UID';
    identification1.Label = 'Proprietary_UID';
    identification1.Number_x = 'RelType-Contact';
       bridgerinsightLexisnexisComWebservice.Identification identification = new bridgerinsightLexisnexisComWebservice.Identification();
        identification.Type_x = 'OtherID';
        identification.Label = 'SF_ID';
        // identification.Number_x = ocaRec.id;
        identification.Number_x = ocaRec.Business_Contact__r.id;
            bridgerinsightLexisnexisComWebservice.Identification identification2 = new bridgerinsightLexisnexisComWebservice.Identification();
            identification2.Type_x = 'MemberID';
            identification2.Label = 'MemberID';
            identification2.Number_x = ocaRec.Name;
            bridgerinsightLexisnexisComWebservice.ArrayOfIdentification identifications = new bridgerinsightLexisnexisComWebservice.ArrayOfIdentification();
            identifications.Identification = new bridgerinsightLexisnexisComWebservice.Identification[]{identification,identification1,identification2};
            req3.Identifications = identifications;
            //system.debug('req1.Identifications for getBusinessContactRequest  '+req3.Identifications);
    return req3; 
    }


         
     public static  bridgerinsightLexisnexisComWebservice.AssignResultsTo getStaticValuesRequest(String bridgerSettingId,  Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap){
        bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = new bridgerinsightLexisnexisComWebservice.AssignResultsTo();
        clAssignResultsTo.Roles = new bridgerinsightLexisnexisComWebservice.ArrayOfString();
        try {
            for(String StaticSettings: childSettingMap.keySet()){
            system.debug('ChildSettingsMap' + childSettingMap.get(StaticSettings));
            if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('RecordAssignmentType')) {
               clAssignResultsTo.RecordAssignmentType=childSettingMap.get(StaticSettings).Attribute_Value__c;
               system.debug('RecordAssignmentType' +clAssignResultsTo.RecordAssignmentType);
            }
            if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('EmailNotification')) {
              // clAssignResultsTo.EmailNotification=childSettingMap.get(StaticSettings).Attribute_Value__c;
                clAssignResultsTo.EmailNotification=false;
               system.debug('EmailNotification' +clAssignResultsTo.EmailNotification);
            }
             if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('Division')) {
               clAssignResultsTo.Division=childSettingMap.get(StaticSettings).Attribute_Value__c;
               system.debug('Division' +clAssignResultsTo.Division);
            }
             if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('Role')) {
                 system.debug('Role321' +childSettingMap.get(StaticSettings).Attribute_Value__c);
                clAssignResultsTo.Roles.Role = new List<String>();
                clAssignResultsTo.Roles.Role.add(childSettingMap.get(StaticSettings).Attribute_Value__c);
            }
            }
        } catch (Exception e) {
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
         return clAssignResultsTo;   
     } 
      public static List < GC_OCA_Callout_Mapping__mdt > getStaticValuesParentSettings(String bridgerSettingId) {
        GC_OCA_Callout_Mapping__mdt BridgerSetting =GC_OCA_Utils.getCalloutSettingById(bridgerSettingId);
                    System.debug('BridgerSetting ' + BridgerSetting);
        User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
        List<GC_OCA_Callout_Mapping__mdt> ParentSettings= new List <GC_OCA_Callout_Mapping__mdt>();
        List < GC_OCA_Callout_Static_Value__mdt > ChildSettings = new List < GC_OCA_Callout_Static_Value__mdt > ();
        try {
            ParentSettings =[ Select Id,CallOut__c from GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND Id =: BridgerSetting.Id WITH SECURITY_ENFORCED]; //Added inactive field by navaneeth for configuring metadata 64482
            //DeveloperName ='US_Bridger_Callout'];
            system.debug('Callout Static Values' + ParentSettings);
        } catch (Exception e) {
            System.debug('ParentSettings failed ' + e);
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
        }
        return ParentSettings;
    }
   /*public static Map<String,GC_OCA_Callout_Static_Value__mdt>  getStaticValuesChildSettingsMap(String bridgerSettingId) {
       List < GC_OCA_Callout_Mapping__mdt > parentData = getStaticValuesParentSettings(bridgerSettingId);
         system.debug('Parent' + parentData);
        Map<String,GC_OCA_Callout_Static_Value__mdt> ChildSettingsMap = new Map<String,GC_OCA_Callout_Static_Value__mdt>([select id,Attribute_Name__c,Attribute_Value__c,GC_OCA_Callout_Mapping__c from GC_OCA_Callout_Static_Value__mdt 
        where GC_OCA_Callout_Mapping__c=:parentData[0].Id WITH SECURITY_ENFORCED]);
        system.debug('ChildSettingsMap 379' + ChildSettingsMap);
        return ChildSettingsMap;
    } */
      public static Map<String,GC_OCA_Callout_Static_Value__mdt> getStaticValuesChildSettingsMap(String bridgerSettingId) {
            List<GC_OCA_Callout_Mapping__mdt> parentData = getStaticValuesParentSettings(bridgerSettingId);
            system.debug('Parent' + parentData);
            
            // Added null check and size validation before accessing list elements
            if (parentData == null || parentData.isEmpty()) {
                system.debug('ParentData is null or empty, returning empty map');
                return new Map<String,GC_OCA_Callout_Static_Value__mdt>();
            }           
            Map<String,GC_OCA_Callout_Static_Value__mdt> ChildSettingsMap = new Map<String,GC_OCA_Callout_Static_Value__mdt>([
                select id,Attribute_Name__c,Attribute_Value__c,GC_OCA_Callout_Mapping__c 
                from GC_OCA_Callout_Static_Value__mdt 
                where GC_OCA_Callout_Mapping__c=:parentData[0].Id WITH SECURITY_ENFORCED
            ]);
            system.debug('ChildSettingsMap 379' + ChildSettingsMap);
            return ChildSettingsMap;
        }
    public static void invokegetPayHistory(Online_Credit_Application__c newData, 
    GC_OCA_Callout_Mapping__mdt DWSettings,
    String currentComponent,
    List<Online_Credit_Application_Owner__c> ownerList){
        integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType res;
        system.debug('resp pay hostory'+res);
    String resp;    
    Online_Credit_Application__c ocaData = new Online_Credit_Application__c(id = newData.Id );
        try{
            String dwhInstance;
          //  List < EBS_Instance__mdt > setting = new List < EBS_Instance__mdt > ();
           // GC_CA_DomainLayer.QueryEditor settingsQuery = new GC_CA_DomainLayer.QueryEditor('EBS_Instance__mdt');
          //  setting = (List < EBS_Instance__mdt > ) settingsQuery.ResultSet;
            list < EBS_Instance__mdt > ebsList = [Select  MasterLabel,DWH_Instance__c From EBS_Instance__mdt Where MasterLabel =: PAY_HISTORY WITH SECURITY_ENFORCED];
            system.debug('ebsList '+ebsList);
            if(!ebsList.isEmpty()){
            if(ebsList[0].MasterLabel==PAY_HISTORY){
                dwhInstance = ebsList[0].DWH_Instance__c;
                system.debug('dwhInstance '+dwhInstance);
            }
        }
            system.debug('newData newData'+newData.Account__r.Registry_ID__c);
system.debug('newData newData ShippingStreet'+newData.Account__r.ShippingStreet);
            system.debug('newData newData ShippingCountry'+newData.Account__r.ShippingCountry);
            system.debug('newData newData ShippingPostalCode'+newData.Account__r.ShippingPostalCode);


          //  integrationsFpdCatComGetpayhistory.iib_APP_DWH_getPayHistoryByTaxIdSFSOAP api = new integrationsFpdCatComGetpayhistory.iib_APP_DWH_getPayHistoryByTaxIdSFSOAP();
            integrationsFpdCatComGetpayhistory.iib_APP_DWH_getPayHistoryByCustomerInfoSOAP api = new integrationsFpdCatComGetpayhistory.iib_APP_DWH_getPayHistoryByCustomerInfoSOAP();
            api.timeout_x = 120000;
         //   res = api.getPayHistoryByTaxIdSF(newData.Id,newData.Federal_Tax_ID_Number__c);
         /*   res = api.getPayHistoryByCustomerInfo(newData.Id,newData.Federal_Tax_ID_Number__c,newData.Account__r.Registry_ID__c,
           newData.Account__r.Name,newData.Account__r.ShippingStreet,newData.Account__r.ShippingCountry,
            newData.Account__r.ShippingCity,newData.Account__r.ShippingState,newData.Account__r.ShippingPostalCode);*/
            res = api.getPayHistoryByCustomerInfo(newData.Name,newData.Account__r.Registry_ID__c,newData.Federal_Tax_ID_Number__c,
           newData.Account__r.Name,newData.Account__r.ShippingStreet,newData.Account__r.ShippingCountry,
        newData.Account__r.ShippingPostalCode,dwhInstance);
            resp = String.ValueOf(res);
              system.debug('33333resp'+res);
              if(res != null){
                  // Added by Rohit for static value US
                   Map<String,GC_OCA_Callout_Static_Value__mdt> dwSettingMap= getStaticValuesChildSettingsMap(DWSettings.Id);  
                   system.debug('DWSettings.Id' +DWSettings.Id);
                   String dwErrorUS, mwErrorUS,dwNoRecordsUS,dwErrorCA,mwErrorCA,dwNoRecordsCA;
                   for(String StaticSettings: dwSettingMap.keySet()){
                    system.debug('dwSettingMap' + dwSettingMap.get(StaticSettings));
                   if(dwSettingMap.get(StaticSettings).Attribute_Name__c.contains('DW_error')) {
                       dwErrorUS=dwSettingMap.get(StaticSettings).Attribute_Value__c;
                       system.debug('DW_error_US' +dwErrorUS);
                    }
                   else if(dwSettingMap.get(StaticSettings).Attribute_Name__c.contains('MW_error')) {
                       mwErrorUS=dwSettingMap.get(StaticSettings).Attribute_Value__c;
                       system.debug('MW_error_US' +mwErrorUs);
                    }
                   else if(dwSettingMap.get(StaticSettings).Attribute_Name__c.contains('NO_RECORDS')) {
                       dwNoRecordsUs=dwSettingMap.get(StaticSettings).Attribute_Value__c;
                       system.debug('NO_RECORDS_US' +dwNoRecordsUS);
                    }
        }
                // if(res.RESPONSE_STATUS != null && Integer.valueOf(res.RESPONSE_STATUS.RESPONSE_CODE )!= 200){
                    if(res.PayHistoryResponse.RESPONSE_STATUS != null && ( 
                       res.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE.containsIgnoreCase(dwErrorUS)
                    || res.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE.containsIgnoreCase(mwErrorUS))){                    
                    ocaData = resetPayHistoryToFailed(ocaData,DWSettings);
                } else {
                integrationsFpdCatComGetpayhistory.PartyType payHistories = res.PayHistoryResponse.Party; // Added by Santoshi to process the response
                if(payHistories != null){
                    ocaData = processPayHistory(payHistories,ocaData,DWSettings);
                    system.debug('in no record 1 '+res.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE);
                    if(res.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE.containsIgnoreCase(dwNoRecordsUS)){
                       system.debug('in no record '+res.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE);
                        ocaData = resetPayHistoryToNone(ocaData,DWSettings);
                    }
                } else {
                    ocaData = resetPayHistoryToNone(ocaData,DWSettings);
                }
            }
            } else {
                ocaData = resetPayHistoryToNone(ocaData,DWSettings);
            }
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Account_fields_Changed__c.isUpdateable()) {
                 ocaData.Is_Account_fields_Changed__c = false;
            }
             if (Schema.sObjectType.Online_Credit_Application__c.fields.is_RelatedPartyFieldsChanged__c.isUpdateable()) {
                 ocaData.is_RelatedPartyFieldsChanged__c = false;
            }
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Contact_fields_Changed__c.isUpdateable()) {
                 ocaData.Is_Contact_fields_Changed__c = false;
            }
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_OCA_fields_Changed__c.isUpdateable()) {
                 ocaData.Is_OCA_fields_Changed__c = false;
            }
            
            //  if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
                //  ocaData.Callouts_Completed__c =   GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.DATA_WAREHOUSE,ocaData.Id);
                 GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DATA_WAREHOUSE, ocaData.Id);
            // }  
            //getResponsePayHistory(ocaData,DWSettings,currentComponent,ownerList,res);
            //} 
        }catch (Exception e){
            System.debug('Exception '+e.getMessage());
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            system.debug(' In invokePayHistory111 ');
            ocaData = resetPayHistoryToFailed(ocaData,DWSettings);
              
            //  if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
                //  ocaData.Callouts_Completed__c =   GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.DATA_WAREHOUSE,ocaData.Id);
                 GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DATA_WAREHOUSE, ocaData.Id);
            // }
            GC_OCA_Utils.logCalloutException ('callout:GISDataPower_FPDMiddleware_PayHistory',ocaData.Federal_Tax_ID_Number__c, e.getMessage(),
            ocaData.Federal_Tax_ID_Number__c,DWSettings.callout__c,newData,DWSettings) ; // this should alos be added if response is not 200
        }
         if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Account_fields_Changed__c.isUpdateable()) {
                 ocaData.Is_Account_fields_Changed__c = false;
         }
       // ocaData.Is_OCA_fields_Changed__c = false;
        if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
        update ocaData;
        }
    }
        public static void invokegetPayHistoryCA(Online_Credit_Application__c newData, 
        GC_OCA_Callout_Mapping__mdt DWSettings,
        String currentComponent,
        List<Online_Credit_Application_Owner__c> ownerList){ 
            Online_Credit_Application__c ocaData = new Online_Credit_Application__c(id = newData.Id );
            // Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingRec= getStaticValuesChildSettingsMap(DWSettings.Id); 
            // String CURRENT_STATUS,NONE_FOUND_CURRENT_STATUS,NOT_CURRENT_STATUS;
            // for(String StaticSettingObj: childSettingRec.keySet()){
            //    system.debug('Briger screening' + childSettingRec.get(StaticSettingObj));
            //    }
            try{
                String dwhInstance;
            list < EBS_Instance__mdt > ebsList = [Select  MasterLabel,DWH_Instance__c From EBS_Instance__mdt Where MasterLabel =: PAY_HISTORY WITH SECURITY_ENFORCED];
            system.debug('ebsList '+ebsList);
            if(!ebsList.isEmpty()){
            if(ebsList[0].MasterLabel==PAY_HISTORY){
                dwhInstance = ebsList[0].DWH_Instance__c;
            }
        }
            integrationsFpdCatGetpayhistoryCA.iib_APP_DWH_getPayHistoryByCustomerInfoSOAP api = new integrationsFpdCatGetpayhistoryCA.iib_APP_DWH_getPayHistoryByCustomerInfoSOAP();
            api.timeout_x = 120000;
            integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType response = api.getPayHistoryByCustomerInfo(
                newData.Name,newData.Account__r.Registry_ID__c,newData.Federal_Tax_ID_Number__c, newData.Account__r.Name, newData.Account__r.ShippingStreet, 
                newData.Account__r.ShippingCountry, newData.Account__r.ShippingPostalCode,dwhInstance
            );
            system.debug('444444resp'+response);
            if(response != null){
            // Added by Rohit for static value for CA   
           Map<String,GC_OCA_Callout_Static_Value__mdt> dwSettingMap= getStaticValuesChildSettingsMap(DWSettings.Id);  
                   String dwErrorCA,mwErrorCA,dwNoRecordsCA;
                   for(String StaticSettings: dwSettingMap.keySet()){
                    system.debug('dwSettingMap' + dwSettingMap.get(StaticSettings));
                   if(dwSettingMap.get(StaticSettings).Attribute_Name__c.contains('DW_error_CA')) {
                       dwErrorCA=dwSettingMap.get(StaticSettings).Attribute_Value__c;
                       system.debug('DW_error_CA' +dwErrorCA);
                    }
                   else if(dwSettingMap.get(StaticSettings).Attribute_Name__c.contains('MW_error_CA')) {
                       mwErrorCA=dwSettingMap.get(StaticSettings).Attribute_Value__c;
                       system.debug('MW_error_CA' +mwErrorCA);
                    }
                   else if(dwSettingMap.get(StaticSettings).Attribute_Name__c.contains('NO_RECORDS_CA')) {
                       dwNoRecordsCA=dwSettingMap.get(StaticSettings).Attribute_Value__c;
                       system.debug('NO_RECORDS_CA' +dwNoRecordsCA);
                    }
        }
                    if(response.PayHistoryResponse.RESPONSE_STATUS != null && (
                       response.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE.containsIgnoreCase(dwErrorCA)
                    || response.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE.containsIgnoreCase(mwErrorCA))){
                    ocaData = resetPayHistoryToFailed(ocaData,DWSettings);
                        // System.debug('dwErrorCA '+dwErrorCA);
                        // System.debug('mwErrorCA '+mwErrorCA);
                    // system.debug('resposestatus12344' + res.RESPONSE_STATUS);
                    // system.debug('resposestatus12344' + Integer.valueOf(res.RESPONSE_STATUS.RESPONSE_CODE));
                } else {
                    integrationsFpdCatComGetpayhistory.PartyType payHistories = response.PayHistoryResponse.Party; // Added by Santoshi to process the response
                if(payHistories != null){
                    ocaData = processPayHistory(payHistories,ocaData,DWSettings);
                    if(response.PayHistoryResponse.RESPONSE_STATUS.RESPONSE_CODE.containsIgnoreCase(dwNoRecordsCA)){
                        System.debug('dwNoRecordsCA '+dwNoRecordsCA);
                        ocaData = resetPayHistoryToNone(ocaData,DWSettings);
                    }
                } else {
                    ocaData = resetPayHistoryToNone(ocaData,DWSettings);
                }
            }
            } else{
                    ocaData = resetPayHistoryToNone(ocaData,DWSettings);
            }
                if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Account_fields_Changed__c.isUpdateable()) {
                    ocaData.Is_Account_fields_Changed__c = false;
                }
                if (Schema.sObjectType.Online_Credit_Application__c.fields.is_RelatedPartyFieldsChanged__c.isUpdateable()) {
                    ocaData.is_RelatedPartyFieldsChanged__c = false;
                }
                if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Contact_fields_Changed__c.isUpdateable()) {
                    ocaData.Is_Contact_fields_Changed__c = false;
                }
                if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_OCA_fields_Changed__c.isUpdateable()) {
                    ocaData.Is_OCA_fields_Changed__c = false;
                }
             
                // if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
                 //  ocaData.Callouts_Completed__c =  GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.DATA_WAREHOUSE,ocaData.Id);
                   GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DATA_WAREHOUSE, ocaData.Id);
                // }
        } catch (Exception e){
            System.debug('Exception '+e.getMessage());
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            system.debug('In invokePayHistory111 ');
            ocaData = resetPayHistoryToFailed(ocaData,DWSettings);
              
                // if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
                  // ocaData.Callouts_Completed__c =  GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.DATA_WAREHOUSE,ocaData.Id);
                    GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DATA_WAREHOUSE, ocaData.Id);
                // }
            GC_OCA_Utils.logCalloutException ('callout:GISDataPower_FPDMiddleware_PayHistoryCA',ocaData.Federal_Tax_ID_Number__c, e.getMessage(),
            ocaData.Federal_Tax_ID_Number__c,DWSettings.callout__c,newData,DWSettings) ; // this should alos be added if response is not 200
        }
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Is_Account_fields_Changed__c.isUpdateable()) {
                ocaData.Is_Account_fields_Changed__c = false;
            }   
      //  ocaData.Is_OCA_fields_Changed__c = false; 
        if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
        update ocaData;
        }    
        system.debug('payhsitory passed due1111'+ocaData.Pay_History_Passed_Due__c);
        system.debug('accountnumber22222'+ocaData.Retail_Account_Number__c);
    }

    // Added By Santoshi to process payment due dates.
    public static String initializePayHistoriesFromBridger(integrationsFpdCatComGetpayhistory.PartyType payHistories){
        String payHistoryData = '';
         payHistoryData  += payHistories.PastDueInvcP31Past24Months!=null ? 'PastDueInvcP31Past24Months -'+payHistories.PastDueInvcP31Past24Months+';':'';
         payHistoryData += payHistories.PastDueInvcP61Past24Months!=null ? 'PastDueInvcP61Past24Months -'+payHistories.PastDueInvcP61Past24Months+';':'';
         payHistoryData += payHistories.PastDueInvcP91Past24Months!=null ? 'PastDueInvcP91Past24Months -'+payHistories.PastDueInvcP91Past24Months+';':'';
         payHistoryData += payHistories.TotalCtrctInvcPast24Months!=null ? 'TotalCtrctInvcPast24Months -'+payHistories.TotalCtrctInvcPast24Months+';':'';
         payHistoryData += payHistories.LastPastDueDate30!=null ? 'LastPastDueDate30 -'+payHistories.LastPastDueDate30+';':'';
         payHistoryData += payHistories.LastPastDueDate60!=null ? 'LastPastDueDate60 -'+payHistories.LastPastDueDate60+';':'';
         payHistoryData += payHistories.LastPastDueDate90!=null ? 'LastPastDueDate90 -'+payHistories.LastPastDueDate90+';':'';
       //  payHistoryData += payHistories.PastDueInvcP61Past24Months!=null ? 'PastDueInvcP61Past24Months -'+payHistories.PastDueInvcP61Past24Months+';':'';
         return payHistoryData;
    }

    // US: 45746   MX Retail pay history call updates
    public static String initializePayHistoriesFromBridgerMX(integrationsFpdCatComGetpayhistory.PartyType payHistories){
        String payHistoryData = '';
         payHistoryData += payHistories.PastDueInvcP61Past36Months!=null ? 'P61_INVC_CT_36_MO -'+payHistories.PastDueInvcP61Past36Months+';':'';
         payHistoryData += payHistories.TotalCtrctInvcPast36Months!=null ? 'INVC_CT_36_MO -'+payHistories.TotalCtrctInvcPast36Months+';':'';
         payHistoryData += payHistories.PastDueInvcP61Past12Months!=null ? 'P61_INVC_CT_12_MO -'+payHistories.PastDueInvcP61Past12Months+';':'';
         payHistoryData += payHistories.LastPastDueDate30!=null ? ' P31_LAST_DUE_DT -'+payHistories.LastPastDueDate30+';':'';
         payHistoryData += payHistories.ActivePayMonthsPast36Months!=null ? ' ACTV_PAY_MO_CT_36_MO -'+payHistories.ActivePayMonthsPast36Months+';':'';
         payHistoryData += payHistories.PastDueInvcP61Past24Months!=null ? 'P61_INVC_CT_24_MO -'+payHistories.PastDueInvcP61Past24Months+';':'';
         payHistoryData += payHistories.PastDueInvcP91Past12Months!=null ? 'P91_INVC_CT_12_MO -'+payHistories.PastDueInvcP91Past12Months+';':'';  
         payHistoryData += payHistories.PastDueInvcP91Past24Months!=null ? 'P91_INVC_CT_24_MO -'+payHistories.PastDueInvcP91Past24Months+';':'';  
         payHistoryData += payHistories.PastDueInvcP91Past36Months!=null ? 'P91_INVC_CT_36_MO -'+payHistories.PastDueInvcP91Past36Months+';':'';  
         payHistoryData += payHistories.CustomerSinceDate!=null ? 'CUST_SINCE_DT -'+payHistories.CustomerSinceDate+';':'';  

         return payHistoryData;
    }

        // US: 51715 AU - Updating Pay History passed due based on response
        public static String initializePayHistoriesFromBridgerAU(integrationsFpdCatComGetpayhistory.PartyType payHistories){
            String payHistoryData = '';
            payHistoryData += payHistories.PastDueInvcP31Past36Months!=null ? 'P31_INVC_CT_36_MO -'+payHistories.PastDueInvcP31Past36Months+';':'';  
            payHistoryData += payHistories.PastDueInvcP61Past36Months!=null ? 'P61_INVC_CT_36_MO -'+payHistories.PastDueInvcP61Past36Months+';':'';
            payHistoryData += payHistories.PastDueInvcP91Past36Months!=null ? 'P91_INVC_CT_36_MO -'+payHistories.PastDueInvcP91Past36Months+';':'';
            payHistoryData += payHistories.TotalCtrctInvcPast36Months!=null ? 'INVC_CT_36_MO -'+payHistories.TotalCtrctInvcPast36Months+';':''; // Added for AU - 72147
            return payHistoryData;
        }

    public static Online_Credit_Application__c processPayHistory(integrationsFpdCatComGetpayhistory.PartyType payHistories,Online_Credit_Application__c ocaData,GC_OCA_Callout_Mapping__mdt DWSettings){ 
        //System.debug('in 11t'+payHistories.ActiveContracts);
        Online_Credit_Application__c newdata = GC_OCA_Utils.getOcaApplicationWithRelations(ocaData.Id);
       // system.debug('ocaData.Mexico_Business_type__c' + newdata.Mexico_Business_type__c);
         Map<String,GC_OCA_Callout_Static_Value__mdt> childSetting= getStaticValuesChildSettingsMap(DWSettings.Id); 
         String CURRENT_STATUS,NONE_FOUND_CURRENT_STATUS,NOT_CURRENT_STATUS;
         for(String StaticSettingsRec: childSetting.keySet()){
            system.debug('Briger screening' + childSetting.get(StaticSettingsRec));
           if(childSetting.get(StaticSettingsRec).Attribute_Name__c.equalsIgnoreCase('CURRENT_STATUS')) {
             CURRENT_STATUS =childSetting.get(StaticSettingsRec).Attribute_Value__c;
            system.debug('CURRENT_STATUS' +CURRENT_STATUS);
            }
            if(childSetting.get(StaticSettingsRec).Attribute_Name__c.equalsIgnoreCase('NONE_FOUND_CURRENT_STATUS')) {
            NONE_FOUND_CURRENT_STATUS =childSetting.get(StaticSettingsRec).Attribute_Value__c;
        //     system.debug('NONE_FOUND_CURRENT_STATUS' +NONE_FOUND_CURRENT_STATUS);
            }
            if(childSetting.get(StaticSettingsRec).Attribute_Name__c.equalsIgnoreCase('NOT_CURRENT_STATUS')) {
            NOT_CURRENT_STATUS =childSetting.get(StaticSettingsRec).Attribute_Value__c;
        //     system.debug('NOT_CURRENT_STATUS' +NOT_CURRENT_STATUS);
             }
            }
        if(payHistories.ActiveContracts == null || payHistories.ActiveContracts =='' ) {
            payHistories.ActiveContracts ='0';
            System.debug('in 11'+payHistories.ActiveContracts);
        }
        if(payHistories.CurrentDelinquentContracts == null || payHistories.CurrentDelinquentContracts =='') {
            payHistories.CurrentDelinquentContracts ='0';
            System.debug('in 21'+payHistories.CurrentDelinquentContracts);
        }
        if(Integer.valueof(payHistories.ActiveContracts) >= 1 && Integer.valueof(payHistories.CurrentDelinquentContracts) == 0){
           if (Schema.sObjectType.Online_Credit_Application__c.fields.Active_Retail_Contract_Status__c.isUpdateable()) {
            ocaData.Active_Retail_Contract_Status__c = CURRENT_STATUS;
        }
        }else if(Integer.valueof(payHistories.ActiveContracts) == 0){ 
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Active_Retail_Contract_Status__c.isUpdateable()) {
            ocaData.Active_Retail_Contract_Status__c = NONE_FOUND_CURRENT_STATUS; 
        }
                system.debug('ocaData.Active_Retail_Contract_Status__c'+ocaData.Active_Retail_Contract_Status__c);
        } 
        else  if(Integer.valueof(payHistories.CurrentDelinquentContracts) > 0){
    if (Schema.sObjectType.Online_Credit_Application__c.fields.Active_Retail_Contract_Status__c.isUpdateable()) {
    ocaData.Active_Retail_Contract_Status__c = NOT_CURRENT_STATUS;  
}
    } 
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Pay_History__c.isUpdateable()) {
            ocaData.Retail_Pay_History__c = '';
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Pay_History_Passed_Due__c.isUpdateable() && newdata.Mexico_Business_type__c == true && newdata.OCA_Locale__c !='en_AU') {
            ocaData.Pay_History_Passed_Due__c = initializePayHistoriesFromBridgerMX(payHistories);
        }
        else if(Schema.sObjectType.Online_Credit_Application__c.fields.Pay_History_Passed_Due__c.isUpdateable() && newdata.Mexico_Business_type__c == false &&newdata.OCA_Locale__c !='en_AU')
        {
            ocaData.Pay_History_Passed_Due__c = initializePayHistoriesFromBridger(payHistories);   
        }
        // US: 51715 AU - Updating Pay History passed due based on response        
        else if (Schema.sObjectType.Online_Credit_Application__c.fields.Pay_History_Passed_Due__c.isUpdateable() && newdata.Mexico_Business_type__c == false && newdata.OCA_Locale__c =='en_AU') {
            ocaData.Pay_History_Passed_Due__c = initializePayHistoriesFromBridgerAU(payHistories);
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Account_Number__c.isUpdateable()) {
            ocaData.Retail_Account_Number__c = payHistories.AccountNumber;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Registry_ID__c.isUpdateable()) {
            ocaData.Retail_Registry_ID__c = payHistories.RegistryId;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP31Past24Months__c.isUpdateable()) {
            ocaData.PastDueInvcP31Past24Months__c = payHistories.PastDueInvcP31Past24Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP61Past24Months__c.isUpdateable()) {
            ocaData.PastDueInvcP61Past24Months__c = payHistories.PastDueInvcP61Past24Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP91Past24Months__c.isUpdateable()) {
            ocaData.PastDueInvcP91Past24Months__c = payHistories.PastDueInvcP91Past24Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP91Past12Months__c.isUpdateable()) {
            ocaData.PastDueInvcP91Past12Months__c = payHistories.PastDueInvcP91Past12Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP91Past36Months__c.isUpdateable()) {
            ocaData.PastDueInvcP91Past36Months__c = payHistories.PastDueInvcP91Past36Months;
        }
         if (Schema.sObjectType.Online_Credit_Application__c.fields.TotalCtrctInvcPast24Months__c.isUpdateable()) {
             ocaData.TotalCtrctInvcPast24Months__c = payHistories.TotalCtrctInvcPast24Months;
        }   
        if (Schema.sObjectType.Online_Credit_Application__c.fields.LastPastDueDate30__c.isUpdateable()) {
            ocaData.LastPastDueDate30__c = payHistories.LastPastDueDate30;
        }   
        if (Schema.sObjectType.Online_Credit_Application__c.fields.LastPastDueDate60__c.isUpdateable()) {
            ocaData.LastPastDueDate60__c = payHistories.LastPastDueDate60;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.LastPastDueDate90__c.isUpdateable()) {
           ocaData.LastPastDueDate90__c = payHistories.LastPastDueDate90;
        }
        // US: 45746 MX Retail pay history call updates
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP61Past36Months__c.isUpdateable() && payHistories.PastDueInvcP61Past36Months!= null) {
            ocaData.PastDueInvcP61Past36Months__c = payHistories.PastDueInvcP61Past36Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.TotalCtrctInvcPast36Months__c.isUpdateable() && payHistories.TotalCtrctInvcPast36Months!= null) {
            ocaData.TotalCtrctInvcPast36Months__c = payHistories.TotalCtrctInvcPast36Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.PastDueInvcP61Past12Months__c.isUpdateable() && payHistories.PastDueInvcP61Past12Months!= null) {
            ocaData.PastDueInvcP61Past12Months__c = payHistories.PastDueInvcP61Past12Months;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.LastPastDueDate60__c.isUpdateable() && payHistories.ActivePayMonthsPast36Months!= null) {
            ocaData.LastPastDueDate60__c = payHistories.ActivePayMonthsPast36Months;
        } 
        if (Schema.sObjectType.Online_Credit_Application__c.fields.LastPastDueDate90__c.isUpdateable()  && payHistories.CustomerSinceDate!= null) {
            ocaData.LastPastDueDate90__c = payHistories.CustomerSinceDate;
        }
        return ocaData;
    }
    public static Online_Credit_Application__c resetPayHistoryToNone(Online_Credit_Application__c ocaData,GC_OCA_Callout_Mapping__mdt DWSettings ){
       system.debug('in reset method');
        Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingList = getStaticValuesChildSettingsMap(DWSettings.Id); 
        String CURRENT_STATUS,NONE_FOUND_CURRENT_STATUS,NOT_CURRENT_STATUS;
        for(String StaticSettingsList: childSettingList.keySet()){
           system.debug('Briger screening' + childSettingList.get(StaticSettingsList));
          if(childSettingList.get(StaticSettingsList).Attribute_Name__c.equalsIgnoreCase('CURRENT_STATUS')) {
            CURRENT_STATUS =childSettingList.get(StaticSettingsList).Attribute_Value__c;
           system.debug('CURRENT_STATUS' +CURRENT_STATUS);
           }
           if(childSettingList.get(StaticSettingsList).Attribute_Name__c.equalsIgnoreCase('NONE_FOUND_CURRENT_STATUS')) {
           NONE_FOUND_CURRENT_STATUS =childSettingList.get(StaticSettingsList).Attribute_Value__c;
            system.debug('NONE_FOUND_CURRENT_STATUS' +NONE_FOUND_CURRENT_STATUS);
           }
           if(childSettingList.get(StaticSettingsList).Attribute_Name__c.equalsIgnoreCase('NOT_CURRENT_STATUS')) {
           NOT_CURRENT_STATUS =childSettingList.get(StaticSettingsList).Attribute_Value__c;
       //     system.debug('NOT_CURRENT_STATUS' +NOT_CURRENT_STATUS);
            }
            /* if(childSettingList.get(StaticSettingsList).Attribute_Name__c.contains('CA_CURRENT_STATUS')) {
                CURRENT_STATUS =childSettingList.get(StaticSettingsList).Attribute_Value__c;
               system.debug('CURRENT_STATUS CA' +CURRENT_STATUS);
               }
               if(childSettingList.get(StaticSettingsList).Attribute_Name__c.contains('CA_NONE_FOUND_CURRENT_STATUS')) {
               NONE_FOUND_CURRENT_STATUS =childSettingList.get(StaticSettingsList).Attribute_Value__c;
               system.debug('NONE_FOUND_CURRENT_STATUS CA' +NONE_FOUND_CURRENT_STATUS);
               }
               if(childSettingList.get(StaticSettingsList).Attribute_Name__c.contains('CA_NOT_CURRENT_STATUS')) {
               NOT_CURRENT_STATUS =childSettingList.get(StaticSettingsList).Attribute_Value__c;
               system.debug('NOT_CURRENT_STATUS CA' +NOT_CURRENT_STATUS);
                }*/
           }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Active_Retail_Contract_Status__c.isUpdateable()) {
           ocaData.Active_Retail_Contract_Status__c = NONE_FOUND_CURRENT_STATUS;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Pay_History__c.isUpdateable()) {
           ocaData.Retail_Pay_History__c = NONE_FOUND_CURRENT_STATUS;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Account_Number__c.isUpdateable()) {
          ocaData.Retail_Account_Number__c = NONE_FOUND_CURRENT_STATUS;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Registry_ID__c.isUpdateable()) {
           ocaData.Retail_Registry_ID__c = NONE_FOUND_CURRENT_STATUS;
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Pay_History_Passed_Due__c.isUpdateable()) {
           ocaData.Pay_History_Passed_Due__c = ''; 
        }
        // system.debug('oca 737' +ocaData.Active_Retail_Contract_Status__c + ocaData.Retail_Pay_History__c + ocaData.Retail_Account_Number__c +  ocaData.Retail_Registry_ID__c);
        return ocaData;
    }
    public static Online_Credit_Application__c resetPayHistoryToFailed(Online_Credit_Application__c ocaData,GC_OCA_Callout_Mapping__mdt DWSettings ){
        Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingRecord = getStaticValuesChildSettingsMap(DWSettings.Id); 
        String SCREENING_CALLOUT_FAILED;
        for(String StaticSettingsObject: childSettingRecord.keySet()){
           system.debug('Briger screening' + childSettingRecord.get(StaticSettingsObject));
           if(childSettingRecord.get(StaticSettingsObject).Attribute_Name__c.equalsIgnoreCase('SCREENING_CALLOUT_FAILED')) {
            SCREENING_CALLOUT_FAILED =childSettingRecord.get(StaticSettingsObject).Attribute_Value__c;
            system.debug('SCREENING_CALLOUT_FAILED' +SCREENING_CALLOUT_FAILED);
           }
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Pay_History__c.isUpdateable()) {
           ocaData.Retail_Pay_History__c = SCREENING_CALLOUT_FAILED; 
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Active_Retail_Contract_Status__c.isUpdateable()) {
           ocaData.Active_Retail_Contract_Status__c = SCREENING_CALLOUT_FAILED; 
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Account_Number__c.isUpdateable()) {
           ocaData.Retail_Account_Number__c = SCREENING_CALLOUT_FAILED; 
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Retail_Registry_ID__c.isUpdateable()) {
           ocaData.Retail_Registry_ID__c = SCREENING_CALLOUT_FAILED; 
        }
        if (Schema.sObjectType.Online_Credit_Application__c.fields.Pay_History_Passed_Due__c.isUpdateable()) {
           ocaData.Pay_History_Passed_Due__c = ''; 
        }
        return ocaData;
    }
    
    public static void invokePrimaryApplicantIdVerification(Online_Credit_Application__c ocaData, 
                                GC_OCA_Callout_Mapping__mdt idCheckSettings,
                                String currentComponent,
                                List<Online_Credit_Application_Owner__c> ownerList){ 
        List<Online_Credit_Application_Owner__c> newOwnerList  = new List<Online_Credit_Application_Owner__c>();    
        string idCheck,clearId;
                                    try {
                                        GC_OCA_ClearIDCallout.responseWrapper respWrap = null;
                                        respWrap =GC_CA_OCA_ClearIDReqWrapper.IDCheckCallout(ocaData,ownerList,idCheckSettings.id);
                                        Map<String,String> stsCode = checkStatusCode(respWrap); 
                                        system.debug('stsCode'+stsCode);
                                                                //  string idCheck,clearId;
                                                                    if(stsCode.containsKey('idCheckResp')){ 
                                                                     idCheck = stsCode.get('idCheckResp');
                                                                        system.debug('check'+idCheck);
                                                                    }
                                                                    if(stsCode.containsKey('clearID')){
                                                                     clearId = stsCode.get('clearID');
                                                                     system.debug('clear'+clearId);
                                                                 }
                                        system.debug('respWrap '+respWrap);
                                        system.debug('call exception ');
                                     newOwnerList.clear();
                                     String Riskinformval;
                                        for(Online_Credit_Application_Owner__c owners : ownerList){
                                        if(owners.Is_Primary__c == True){   
                                                // system.debug('is primary '+owners.Is_Primary__c);
                                                if(respWrap.personRiskScore < 70){
                                                    Riskinformval = PASSED;
                                                }
                                                else if(respwrap.personRiskScore >= 70){
                                                    Riskinformval = NOT_PASSED;
                                                }
                                                else{
                                                    Riskinformval = CALLOUT_FAILED;
                                                }
                                            Online_Credit_Application_Owner__c  tempOwner = new Online_Credit_Application_Owner__c(id=owners.Id,Clear_ID_eID_Number__c =clearId,ID_Check_Complete__c=idCheck,Risk_Inform_Search__c=Riskinformval);
                                            system.debug('tempOwner'+tempOwner);
                                            newOwnerList.add(tempOwner);
                                            }
                                            }
                                            if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                                            update newOwnerList; 
                                        } 
                                         
                                        // if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
                                          //  ocaData.Callouts_Completed__c =  GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.ID_Check_Complete,ocaData.Id);
                                           GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.ID_Check_Complete, ocaData.Id);
                                        // }
                                        Online_Credit_Application__c newOcaData = new Online_Credit_Application__c(id = ocaData.Id,Is_Contact_fields_Changed__c = false, Is_RelatedPartyFieldsChanged__c =false);
                                           if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                                            update newOcaData; 
                                        } 
                                       }
                                    catch (Exception e){
                                        String request =''; 
                                        String response ='';
                                        system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
                                        GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.ID_Check_Complete, ocaData.Id);
                                        GC_OCA_Utils.logCalloutException ('',request,e.getMessage(),response,idCheckSettings.callout__c, ocaData, idCheckSettings);
                                        newOwnerList.clear();
                                        for(Online_Credit_Application_Owner__c owners : ownerList){
                                            Online_Credit_Application_Owner__c  tempOwner = new Online_Credit_Application_Owner__c(id=owners.Id,ID_Check_Complete__c= idCheck);
                                            newOwnerList.add(tempOwner);
                                        }
                                        if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                                            update newOwnerList; 
                                        } 
                                        if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                                            update new Online_Credit_Application__c(id = ocaData.Id,Is_Contact_fields_Changed__c = false, Is_RelatedPartyFieldsChanged__c =false);
                                            }
                                    }
        }
    //Added by navaneeth for dit
     	public static void invokeDITKountVerificationCallout(Online_Credit_Application__c ocaData, GC_OCA_Callout_Mapping__mdt idCheckSettings,String currentComponent,List<Online_Credit_Application_Owner__c> ownerList, String sessionId, Boolean skipCallhistorytracker, String ownerDob, String ownerSsn, String ownerFirstname, String ownerLastname, String ownermailingCountry, String ownermailingStreet, String ownermailingCity, String ownermailingState, String ownermailingPostal){  
        	try {
                GC_OCA_DITKountResponseWrapper respWrap = GC_OCA_DitKountCallout.ditKountCallout(ocaData,ownerList,idCheckSettings.id,currentComponent, sessionId, ownerDob, ownerSsn, ownerFirstname, ownerLastname, ownermailingCountry, ownermailingStreet, ownermailingCity, ownermailingState, ownermailingPostal);
                Map<String,String> stsCode = GC_OCA_DitKountCallout.checkStatusCode(respWrap);
            
            if(!stsCode.isEmpty()) {
                String statusCode = stsCode.containsKey('status_code') ? stsCode.get('status_code'): null;
                String dit_decision = stsCode.containsKey('dit_decision') ? stsCode.get('dit_decision'): null;
                String kount_decision= stsCode.containsKey('kount_decision') ? stsCode.get('kount_decision'): null;
                
                     
                    for( Online_Credit_Application_Owner__c ocaOwnerObj: ownerList) {
                       ocaOwnerObj.Identity_Verification_Decision__c = dit_decision ;
                       ocaOwnerObj.Identity_Verification_Decision_Code__c = kount_decision;
                       if(statusCode == '200' && dit_decision == 'Approve' && (kount_decision == 'ALLOW' || kount_decision == 'CHALLENGE')) {
                            ocaOwnerObj.ID_Check_Complete__c = 'Yes';
                        } else if(statusCode == '200' && (kount_decision == 'BLOCK' || (dit_decision == 'Review' || dit_decision == 'Deny'))) {
                             ocaOwnerObj.ID_Check_Complete__c = 'No';
                        } else {
                        ocaOwnerObj.ID_Check_Complete__c = 'Callout Failed';
                        }
                    }
                
                if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                    GC_OCA_CoApplicantController.updateOCAOwner(ownerList);
                } else if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()) {
                    update ownerList;
                } 
            }
            if(!skipCallhistorytracker)
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DIT_Kount_User_Verification_Complete, ocaData.Id);  
        } catch (Exception e){
             String request =''; 
             String response ='';
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            if(!skipCallhistorytracker)
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DIT_Kount_User_Verification_Complete , ocaData.Id);
            GC_OCA_Utils.logCalloutException('',request,e.getMessage(),response,idCheckSettings.callout__c, ocaData, idCheckSettings);
        	}
   		 }


    // added for Business Verification api call story of financing page US:72716 Start
    public static void invokeBusinessVerification(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ownerList,GC_OCA_Callout_Mapping__mdt idCheckSettings,String currentComponent){  
        try {
            GC_OCA_BusinessVerifyResponseWrapper respWrap =GC_OCA_BusinessVerificationCallout.businessVerificationCallout(ocaData,ownerList,idCheckSettings.id,currentComponent);
            Map<String,String> stsCode = GC_OCA_BusinessVerificationCallout.checkStatusCode(respWrap);
            String currentStatus = ocaData.ID_Check_Complete__c;
            if(!stsCode.isEmpty()) {      
                String verificationCode = stsCode.containsKey('verification_status') ? stsCode.get('verification_status'): null;
                String statusCode = stsCode.containsKey('status_code') ? stsCode.get('status_code'): null;
                String businesslegalname = stsCode.containsKey('legal_businessname') ? stsCode.get('legal_businessname'): null;
                //Added as part of User Story#79860
               // String registrationnumber = respWrap.commercialBusinessVerificationReport.businessRegistration.registrationNumber ? respWrap.commercialBusinessVerificationReport.businessRegistration.registrationNumber: null;
                String registrationnumber = (respWrap.commercialBusinessVerificationReport != null && respWrap.commercialBusinessVerificationReport.businessRegistration != null) ? respWrap.commercialBusinessVerificationReport.businessRegistration.registrationNumber : null;
                String incorporationstate = (respWrap.commercialBusinessVerificationReport != null && respWrap.commercialBusinessVerificationReport.businessRegistration != null) ? respWrap.commercialBusinessVerificationReport.businessRegistration.incorporationState : null;                
                
                if ('Yes'.equalsIgnoreCase(currentStatus) || String.isblank(currentStatus)) {
                        if(statusCode == '200' && verificationCode == 'Verified') {
                            ocaData.ID_Check_Complete__c = 'Yes';
                            system.debug('in here yes');

                        } else if(statusCode == '200' && verificationCode == 'Needs Review') {
                            system.debug('in here no');
                            ocaData.ID_Check_Complete__c = 'No';
                        } else {
                            system.debug('in here callout fail');
                            ocaData.ID_Check_Complete__c = 'Failed';
                        }                                       
                }
                else if ('Failed'.equalsIgnoreCase(currentStatus)) {
                    ocaData.ID_Check_Complete__c = 'Failed';
                } else if ('No'.equalsIgnoreCase(currentStatus)) {
                   System.debug('No on 1320:@@ ' + currentStatus);
                    ocaData.ID_Check_Complete__c = 'No';
                } else {
                    System.debug('No on 1323: @@' + currentStatus);
                    ocaData.ID_Check_Complete__c = 'Failed';                  
                }
                ocaData.SoS_Status__c = stsCode.get('sos_status'); 
                ocaData.Business_Legal_Name__c = businesslegalname;
                //Added as part of User Story#79860
                ocaData.Registration_Number__c = registrationnumber;
                ocaData.Incorporation_State__c = incorporationstate;
            }
                if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                         System.debug('coming inside @@@@@2222updated oca:' + ocaData);
                     GC_OCA_CoApplicantController.updateocadata(ocaData);
                 //    }
                } else {
                     System.debug('updated oca:coming into else @@@@@' + ocaData);
                     Database.update(ocaData, false, System.AccessLevel.SYSTEM_MODE);
                } 
                if(currentComponent != 'GC_OCA_EQF_CoappBusiness_Verification')
                {
                    GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.Business_KYB_Verification_Complete, ocaData.Id);  
                }
        } catch (Exception e){
             String request =''; 
             String response ='';
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            if(currentComponent != 'GC_OCA_EQF_CoappBusiness_Verification')
            {
               GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.Business_KYB_Verification_Complete, ocaData.Id);

            }
            GC_OCA_Utils.logCalloutException ('',request,e.getMessage(),response,idCheckSettings.callout__c, ocaData, idCheckSettings);
        }
    }
        // added for Business Verification api call story of financing page US:72716 End
        
    // Aishwarya: added for document Verification api call story of financing page US:65046 START
    public static Boolean invokeDocVerification(Online_Credit_Application__c ocaData,
    											GC_OCA_Callout_Mapping__mdt idCheckSettings,
    											Online_Credit_Application_Owner__c owner,
    											string referenceTransactionId,Boolean isPrimary) {
        Boolean isCalloutSuccessful = false;
        try {
            GC_OCA_DocVerifySMSResponseWrapper respWrap = GC_OCA_DocVerifySMSCallout.docVerificationCallout(
                ocaData, owner, idCheckSettings.Id,referenceTransactionId
            );
    
            Map<String, String> stsCode = GC_OCA_DocVerifySMSCallout.checkStatusCode(respWrap);
             String statusCode = stsCode.get('status_code');
            // System.debug('owner before updation:' + owner);
            //System.debug('updated statusCode:' + statusCode);
            if('200'.equals(statusCode))
            {
                isCalloutSuccessful = true;
             }             
            if (!stsCode.isEmpty()) {
                Database.update(ocaData, false, System.AccessLevel.SYSTEM_MODE);
                //System.debug('updated oca:' + ocaData);
                Database.update(owner, false, System.AccessLevel.SYSTEM_MODE);
               // System.debug('updated owner:' + owner);
            }
            if(isPrimary){
            GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.Doc_Verification_Complete, ocaData.Id,false);
              GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.Doc_Verification_Complete, ocaData.Id);  
           }
             
        } catch (Exception e) {
            String request = '';
            String response = '';
           // System.debug('Error at ' + e.getMessage() + ' at line ' + e.getStackTraceString());
            if(isPrimary){
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.Doc_Verification_Complete, ocaData.Id);
            }
            GC_OCA_Utils.logCalloutException(
                '', request, e.getMessage(), response,
                 idCheckSettings.callout__c, ocaData, idCheckSettings
            	);   
                isCalloutSuccessful = false;        
        }
      //  System.debug('isCalloutSuccessful:' + isCalloutSuccessful);
        return isCalloutSuccessful;
    }  
        
    public static  Map<String, String> invokeDocVerificationStatus( Online_Credit_Application__c ocaData, GC_OCA_Callout_Mapping__mdt idCheckSettings,
        											Online_Credit_Application_Owner__c ocaOwner,String referenceTransactionId,
        											Boolean isPrimary ) {
    	Map<String, String> stsCode = new Map<String, String>();
       try {
          // Invoke the status callout
           GC_OCA_DocVerifyStatusResponseWrapper respWrap = GC_OCA_DocVerifyStatusCallout.docVerificationStatusCallout(
                ocaData, idCheckSettings.Id, referenceTransactionId);
  
            //Map<String, String> stsCode = GC_OCA_DocVerifyStatusCallout.checkStatusCode(respWrap);
    		stsCode = GC_OCA_DocVerifyStatusCallout.checkStatusCode(respWrap);
           
            if (!stsCode.isEmpty()) {
                String statusCode = stsCode.get('status_code');
                String verificationTrust = stsCode.get('documentVerificationTrust');
                String verificationTrustReasons = stsCode.get('documentVerificationTrustReasons');
                //system.debug('verificationTrust before IF>>>>>>>>: ' + verificationTrust);
                if (!String.isBlank(verificationTrust)) {	//Aishwarya: added this check as part of Task-76621
                  //  system.debug('verificationTrust>>>>>>>>: ' + verificationTrust);
                    String currentStatus = ocaOwner.ID_Check_Complete__c;
                    //system.debug('currentStatus>>>>>>>>: ' + currentStatus);
        
                    // Map response fields to owner record
                    ocaOwner.Document_Verification_Trust_Status__c = verificationTrust;
                    ocaOwner.Document_Trust_Reasons__c = verificationTrustReasons;
                    ocaOwner.Driver_s_License_First_Name__c = stsCode.get('firstname');
                    ocaOwner.Driver_s_License_Last_Name__c = stsCode.get('lastname');
                    ocaOwner.Document_State_of_issuance__c = stsCode.get('issuer');
                   // ocaOwner.Date_of_Birth__c = stsCode.get('dateOfBirth');
                   String inputDate = stsCode.get('dateOfBirth'); // "10/04/1982"
                   // system.debug('inputDate>>>>>>>>: ' + inputDate);
                    Date parsedDate = Date.valueOf(inputDate.split('/')[2] + '-' + inputDate.split('/')[0] + '-' + inputDate.split('/')[1]);
                    String formattteddate =  parsedDate.format();
                   // system.debug('formattteddate11>>>>>>>>: ' + formattteddate);
                   
                    //system.debug('parsedDate>>>>>>>>: 1988-05-24 00:00:00' + parsedDate); 
                    String year = String.valueOf(parsedDate.year());
                   // system.debug('year>>>>>>>>: ' + year);
                    String month = String.valueOf(parsedDate.month());
                   // system.debug('month>>>>>>>>: ' + month);
                    String day = String.valueOf(parsedDate.day());
                    //system.debug('day>>>>>>>>: ' + day);
                    if (month.length() == 1) {
                            month = '0' + month;
                        }
                        if (day.length() == 1) {
                            day = '0' + day;
                        }
                        
                        String formattedDate = parsedDate.year() + '-' + month + '-' + day;
                        //System.debug('formattedDate >>>>>>>>: ' + formattedDate);
                    
                     ocaOwner.Date_of_Birth__c = formattedDate; // "1982-10-04"
    
                    ocaOwner.Document_number__c = stsCode.get('docNumber');
        
                    ocaOwner.Document_Address__c =
                        (stsCode.get('addressLine1') != null ? stsCode.get('addressLine1') + ', ' : '') +
                        (stsCode.get('city') != null ? stsCode.get('city') + ', ' : '') +
                        (stsCode.get('state') != null ? stsCode.get('state') + ' ' : '') +
                        (stsCode.get('zip') != null ? stsCode.get('zip') : '');
        
                    ocaOwner.Legal_Name__c =
                        (stsCode.get('firstname') != null ? stsCode.get('firstname') + ' ' : '') +
                        (stsCode.get('middleName') != null ? stsCode.get('middleName') + ' ' : '') +
                        (stsCode.get('lastname') != null ? stsCode.get('lastname') : '');
        
                    // Format issue/expiration dates
                    String issuedDateStr = stsCode.get('issueDate');
                    String expirationDateStr = stsCode.get('expirationDate');
        
                    if (!String.isBlank(issuedDateStr)) {
                        List<String> issuedParts = issuedDateStr.split('/');
                        if (issuedParts.size() == 3) {
                            String formattedIssuedDate = issuedParts[2] + '-' + issuedParts[0] + '-' + issuedParts[1];
                            ocaOwner.Document_Issuance_Date__c = Date.valueOf(formattedIssuedDate);
                        }
                    }
        
                    if (!String.isBlank(expirationDateStr)) {
                        List<String> expParts = expirationDateStr.split('/');
                        if (expParts.size() == 3) {
                            String formattedExpDate = expParts[2] + '-' + expParts[0] + '-' + expParts[1];
                            ocaOwner.Document_Expiration_Date__c = Date.valueOf(formattedExpDate);
                        }
                    }
                    String docTypeValue = (String)stsCode.get('docType');
                  // system.debug('docTypeValue>>>>>>>>: ' + docTypeValue);
    
                 Map<String, String> docTypeMap = new Map<String, String>{
                    '0' => 'Passport',
                    '1' => 'Drivers License',
                    '2' => 'Drivers Permit',  
                    '3' => 'ID Card'           
                };
    
               // Setting the picklist field only if docTypeValue is not blank and exists in the docTypeMap US:76485
                    if (!String.isBlank(docTypeValue) && docTypeMap.containsKey(docTypeValue)) {
                        ocaOwner.Document_type__c = docTypeMap.get(docTypeValue);
                       // system.debug('Document_type__c>>>>>>>>: ' +  ocaOwner.Document_type__c );
                    } else {
                        ocaOwner.Document_type__c = null;
                   }
                    
                    // ID Check Completion Status
                  //  if (!String.isBlank(verificationTrust)) {			
                        if ('Yes'.equalsIgnoreCase(currentStatus)) {
                            if ('200'.equals(statusCode) && 'N'.equalsIgnoreCase(verificationTrust)) {
                                ocaOwner.ID_Check_Complete__c = 'No';
                            } else if ('200'.equals(statusCode) && 'Y'.equalsIgnoreCase(verificationTrust)) {
                                ocaOwner.ID_Check_Complete__c = 'Yes';
                            } else if(ocaOwner.Track_Maximum_Number_of_Attempts__c > 3 && verificationTrust == null){
                                ocaOwner.ID_Check_Complete__c = 'No';
                            }
                        } else if ('Failed'.equalsIgnoreCase(currentStatus)) {
                            ocaOwner.ID_Check_Complete__c = 'Failed';
                        } else if ('No'.equalsIgnoreCase(currentStatus)) {
                            ocaOwner.ID_Check_Complete__c = 'No';
                        } else {
                            ocaOwner.ID_Check_Complete__c = 'Failed';
                           
                        }
                   // }else{
                        // verificationTrust is null, blank
                       // System.debug('verificationTrust is blank or null; ID_Check_Complete__c remains unchanged.');
                    //}
                     // System.debug(' ocaOwner.ID_Check_Complete__c: ' + ocaOwner.ID_Check_Complete__c);
        
                    // Final updates
                    Database.update(ocaData, false, System.AccessLevel.SYSTEM_MODE);
                    //System.debug('updated oca:' + ocaData);
    
                    if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                        // System.debug('updated ocaOwner: is coming here into guest' + ocaOwner);
                        GC_OCA_CoApplicantController.updateOCAOwners(ocaOwner);
                    } else  {
                         //System.debug('updated ocaOwner: is coming here into nonguest' + ocaOwner);
                        Database.update(ocaOwner, false, System.AccessLevel.SYSTEM_MODE);
                    } //START - Aishwarya added as part of story : 79945
                }else if('200'.equals(statusCode)){
                     ocaOwner.Document_Trust_Reasons__c = stsCode.get('status_msg');
                   // System.debug('it should go here ***' +  ocaOwner.Document_Trust_Reasons__c);
                    if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                        // System.debug('updated ocaOwner: is coming here into guest' + ocaOwner);
                        GC_OCA_CoApplicantController.updateOCAOwners(ocaOwner);
                    } else  {
                         //System.debug('updated ocaOwner: is coming here into nonguest' + ocaOwner);
                        Database.update(ocaOwner, false, System.AccessLevel.SYSTEM_MODE);
                    } 
                }else{
                    ocaOwner.Document_Trust_Reasons__c = stsCode.get('errorType');
                   //System.debug('it should go here 400***' +  ocaOwner.Document_Trust_Reasons__c);
                    if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                        // System.debug('updated ocaOwner: is coming here into guest' + ocaOwner);
                        GC_OCA_CoApplicantController.updateOCAOwners(ocaOwner);
                    } else  {
                         //System.debug('updated ocaOwner: is coming here into nonguest' + ocaOwner);
                        Database.update(ocaOwner, false, System.AccessLevel.SYSTEM_MODE);
                    } //END - Aishwarya added as part of story : 79945
                }
                if(isPrimary){
                    GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.Doc_Verification_Status_Complete, ocaData.id,false);
                    GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.Doc_Verification_Status_Complete, ocaData.Id);
                }
            }
            return stsCode;
        } catch (Exception e) {
            String request = '';
            String response = '';
          //if status code is 400  
            ocaOwner.ID_Check_Complete__c = 'Failed';
            if (stsCode != null && stsCode.containsKey('errorType')) {
               ocaOwner.Document_Trust_Reasons__c = stsCode.get('errorType'); //Aishwarya added as part of story : 79945
            }           
            if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
                GC_OCA_CoApplicantController.updateOCAOwners(ocaOwner);
            } else {
                Database.update(ocaOwner, false, System.AccessLevel.SYSTEM_MODE);
            }
        
           // System.debug('Error at ' + e.getMessage() + ' at line ' + e.getStackTraceString());
    		if(isPrimary){
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.Doc_Verification_Status_Complete, ocaData.Id);
            }
            GC_OCA_Utils.logCalloutException(
                '', request, e.getMessage(), response,
                idCheckSettings.callout__c, ocaData, idCheckSettings
            );
        }
        return null;
    }
     //Aishwarya: added for document Verification api call story of financing page US:65046 END 
    public static void invokeClearIdBusinessVerification(Online_Credit_Application__c ocaData, 
                                       GC_OCA_Callout_Mapping__mdt clearIdSettings,
                                       String currentComponent,
                                       List<Online_Credit_Application_Owner__c> ownerList)
    {
        Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingRcd = getStaticValuesChildSettingsMap(clearIdSettings.Id); 
        String SCREENING_CALLOUT_FAILED;
        for(String StaticSettingsObjt: childSettingRcd.keySet()){
           system.debug('Briger screening' + childSettingRcd.get(StaticSettingsObjt));
           if(childSettingRcd.get(StaticSettingsObjt).Attribute_Name__c.contains('SCREENING_CALLOUT_FAILED')) {
            SCREENING_CALLOUT_FAILED =childSettingRcd.get(StaticSettingsObjt).Attribute_Value__c;
            system.debug('SCREENING_CALLOUT_FAILED' +SCREENING_CALLOUT_FAILED);
           }
        }
        try {
            system.debug('A time 841'+datetime.Now().getTime());
            // AdminUtility.wait(60000);
            // system.debug('time 1332'+datetime.Now().getTime());
      
      
            Online_Credit_Application__c ocaDataToUpdate = GC_OCA_ClearIDCallout.ClearIDCallout(ocaData,clearIdSettings.id);
            System.debug('Id'+ocaDataToUpdate.Clear_ID_eID_Number__c);
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                update ocaDataToUpdate; 
            }
         
        }
        catch (Exception e){
            String request =''; 
            String response ='';
            System.debug('clear id check time stampt after =='+ System.now());
            system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
              
            //  if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
           //  ocaData.Callouts_Completed__c =  GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.CLEARID,ocaData.Id);
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.CLEARID, ocaData.Id);
        // }
            GC_OCA_Utils.logCalloutException ('',request,e.getMessage(),
                                              response,clearIdSettings.callout__c, ocaData, clearIdSettings);
            if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
            update new Online_Credit_Application__c(Id=ocaData.Id,ID_Check_Complete__c=SCREENING_CALLOUT_FAILED);
            }
        }
    }
     public static Map<String,String>  checkStatusCode( GC_OCA_ClearIDCallout.responseWrapper response){
        System.debug(''+response);
        Map<String,String> statusCodeList = new  Map<String,String>();
              String clearIDResp = '';
              String idCheckResp = '' ; 
         if (response != null && response.status != null){ 
             idCheckResp = response.status.statusCode != '200' ? 'Failed' : response.entityCount >= 1 ? 'Yes' : 'No';
             clearIDResp = response.entityCount >= 1 ? response.entitiesWithMaxScore[0].entityIdentifier : '';
             statusCodeList.put('idCheckResp',idCheckResp);
            statusCodeList.put('clearID',clearIDResp);
         }
        return statusCodeList; 
     }

   
     public static void invokeCAESCBusinessSearch(Online_Credit_Application__c ocaData, 
                                       GC_OCA_Callout_Mapping__mdt ESCSettings,
                                       String currentComponent,
                                       List<Online_Credit_Application_Owner__c> ownerList)
    {
     
        GC_OCA_CA_ESC_CalloutWrapper.GC_OCA_CA_ESCResponseWrapper respWrap = null;

        String YES = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_YES') != null ? GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_YES').Attribute_Value__c: 'Yes';
        String NO = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_NO') != null ? GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_NO').Attribute_Value__c: 'No';
        String ACTIVE =  GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_ACTIVE') != null ? GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_ACTIVE').Attribute_Value__c:'Active';
        String INACTIVE = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_INACTIVE') != null ?GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_INACTIVE').Attribute_Value__c:'Inactive';


        try {
            
            respWrap= GC_OCA_CA_ESC_CalloutWrapper.caESCCallout(ocaData);

            String request =''; 
            String response ='';

            System.debug('respWrap ESC'+respWrap);
            // System.debug('respWrap.Results ESC'+respWrap.Results);


            if(respWrap.Results != null && respWrap.Results.size()>  0){
                if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                     Online_Credit_Application__c oca = new Online_Credit_Application__c(Id=ocaData.Id);
                        if(respWrap.Results[0].NameScore == 1 && respWrap.Results[0].JurisdictionScore == 1){
                            oca.ID_Check_Complete__c = YES;
                        }else if(respWrap.Results[0].NameScore < 1 || respWrap.Results[0].JurisdictionScore < 1){
                            oca.ID_Check_Complete__c = NO;
                        }else if((respWrap.Results[0].NameScore == null) || (respWrap.Results[0].JurisdictionScore == null)){
                            oca.ID_Check_Complete__c = NO;
                        }else{
                            oca.ID_Check_Complete__c = NO;
                        }
                         oca.SoS_Status__c = respWrap.Results[0].CorpStatus == ACTIVE ? ACTIVE : INACTIVE;
                         oca.Clear_ID_eID_Number__c = respWrap.Results[0].CorpNumber == null ? '' : respWrap.Results[0].CorpNumber;
                    
                    update oca;
                    
                }
            
            } else {
//System.debug('in else respWrap ESC size');
               // System.debug('in else respWrap '+ocaData);
               //System.debug('in else '+ocaData.Id);

                if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                    update new Online_Credit_Application__c(Id=ocaData.Id,ID_Check_Complete__c=NO,SoS_Status__c = INACTIVE);
                    GC_OCA_Utils.logCalloutException ('',request,NULL_RESPONSE,
                    response,ESCSettings.callout__c, ocaData, ESCSettings);
                }
                // GC_OCA_Utils.logCalloutException ('',request,'Webservice return null','',ESCSettings.callout__c, ocaData, ESCSettings);
            }
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.ESC, ocaData.Id);


        } catch (Exception e){
            String request =''; 
            String response ='';
            system.debug('ESC Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.ESC, ocaData.Id);
                // System.debug('in catch else');
                GC_OCA_Utils.logCalloutException ('',request,e.getMessage(),
                response,ESCSettings.callout__c, ocaData, ESCSettings);
                if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                update new Online_Credit_Application__c(Id=ocaData.Id,ID_Check_Complete__c=CALLOUT_FAILED,SoS_Status__c = CALLOUT_FAILED);
        }
        
        
    }
 
}
}