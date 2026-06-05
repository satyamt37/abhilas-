/* Apex Class to call Fiserv Integration
 * Developer by Shailendra Soni
 * */
public with sharing class CORE_OCA_FiServFirstCallOut {
    public static String PayerId;
    public static Map<Id, Online_Credit_Application_Owner__c> relPartyMap;
    public static Online_Credit_Application__c ocaApp;
    public static Account acct;
    private static CORE_OCA_FiServCallOut_Setting__mdt setting = CORE_OCA_FiServCallOut_Setting__mdt.getInstance('FirstCalloutRequest');    
    public static Boolean bypass = false;
    public static String message = null;
    
    public class FlowOutputVariable {
        @InvocableVariable
        public String outputResult;
    }
    
    // @future(callout=true)
    @InvocableMethod
    public static List<FlowOutputVariable> FiServFirstCallOut(List<OCA_Decision__c> ocaDecision){   
        String json = buildRequestPayload(ocaDecision[0]);
        /*        
        String json = 
        '{  "transactionId": "a2bPi0000006S6TIAU",  "common"' +
        ': {    "clientNumber": "08116-atrc",    "org": "281"  }' +
        ',  "customerRecordAction": "A",  "accountRecordAction": "A",  "relRecordAction": "A",  "custOrg": "281",  "custNbr": "",  "ownerCoownerInd": "1",  "foreignInd": "0",  "vipStatus": "0",  "uniqueId": "100000002",  "makerComakerTable"' +
        ': [    {      "title": "TEST",      "nameType1Ind": "0",      "nameType2Ind": "0",      "nameType3Ind": "0",      "nameLine1": "TESTFirstName1",      "nameLine2": "TESTMiddleName1",      "nameLine3": "TESTLastName1",      "addrLine1": "123 Sydney St",      "addrLine2": " ",      "city": "Sydney",      "stateProvince": "AUN",      "naPostalCode": "3170",      "countryCode": "AUS",      "homePhoneNumber": "212345678",      "workPhoneNumber": "212345678",      "dateOfBirth": "19920815",      "mobilePhone": "212345678",      "empPhoneExtn": " ",      "emailAddr": "opham3173@example.net",      "homePhoneFlag": "0",      "mobilePhoneFlag": "0",      "empPhoneFlag": "0",      "emailFlag": "0",      "genderCode": " ",      "firstName": "TESTFirstName1",      "middleName": "TESTMiddleName1",      "lastName": "TESTLastName1",      "suffix": " ",      "houseNumber": "123 Sydney St",      "houseName": "123 Sydney St",      "addressLine3": " ",      "addressLine4": " ",      "county": "DAV",      "nationality": "IN",      "stmtNotify": "1",      "stmtNotifyMod": "1",      "employer": "Schroeder PLC",      "employerAddress1": "51 Roberson Road",      "employerAddress2": " ",      "user14": " ",      "user15": "12345",      "employerAddr3": " ",      "employerCity": "Davidsonland",      "employerCounty": " ",      "employerPstlCd": "3170",      "employerCntryCd": "AUS",      "employerState": "AUN"    }' +
        '],' +
        '"rmRelName": "Schroeder PLC",  "rmRelCrlim": "60000",  "rmRelCrlimModify": "2",  "rmbillingCycle": "05",  "rmBillModFlag": "1",  "rmPosAuthInd": "0",  "rmEcomAuthInd": "0",  "rmMotoSIAuthInd": "0",  "rmAuthTextMsgSw": "0",  "rmAtmAuthInd": "0",  "rmCtlsAuthInd": "0",  "commrclFlag": "4",  "rmContactName": "Anna Snyder",  "rmContactPhone": "4187647250",  "rmFiscalYearEnd": "6",  "rmMemoBalInd": "0",  "stmtType": "1",  "accountOrganization": "281",  "accountLogo": "001",  "accountType": "1",  "primary": "P",  "billingLevel": "1",  "due": "0",  "residenceId": "001",  "defaultCashPlan": "10001",  "defaultRetailPlan": "10002",  "owningBranch": "999999998",  "source": "OCA Details",  "blockCode1": " ",  "blockCode2": " ",  "applicationDate": "20241105",  "statementFlag": "0",  "sweepIndicator": "0",  "sweepAccount": " ",  "annStmtFlg": "0",  "sdpProcessType": "0",  "waiveMembership": "1"}';
        */
        if(json != null) {
           // System.debug('~~~ '+ocaApp);
            FirstCallResponse parseResp = makeFirstCallout(json, ocaDecision[0]);
            
            if(parseResp != null){
                processFirstCallResponse(parseResp, ocaDecision[0]);
            }
        }
        
        FlowOutputVariable wrapper = new FlowOutputVariable();
        wrapper.outputResult = message != null ? message.left(250) : null;
        return new List<FlowOutputVariable>{ wrapper };
    }
    
    private static FirstCallResponse makeFirstCallout(String jsonBody, OCA_Decision__c ocaDecision) {
        FirstCallResponse parseResp = null;
        try {            
            String namedCred = 'callout:OCA_FiServ';
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(namedCred);
            req.setTimeout(120000); //max time   
            req.setBody(jsonBody);
            
            Http http = new Http();
            HttpResponse response = new HttpResponse();
            response = http.send(req);
			
            parseResp = parseResponse(response.getBody());
            if(parseResp.responseCode != null && parseResp.responseCode != '200' ){
                for(integer i = 0; i<5;i++){
                    if(parseResp.message != null && parseResp.message != ''){
                        system.debug('Callout failed for Primary Account: '+ parseResp.message);
                        response = http.send(req);
                        parseResp = parseResponse(response.getBody());                        
                    } else {
                        break;
                    }
                }
                if(parseResp.message != null && parseResp.message != ''){
                    message = parseResp.message;
                }
            }
        } catch (System.CalloutException e) {
            message = e.getMessage();
        }        
        return parseResp;
    }
    
    public static String buildRequestPayload(OCA_Decision__c ocaDecision) {
        try {
            Online_Credit_Application_Owner__c primaryOwner = getDataSet(ocaDecision);
           // System.debug('~~~ 83'+ocaApp);
            if(message != null) return null;
            // Build Payload
            JSON2Apex payload = new JSON2Apex();
            payload.transactionId = ocaApp.Id != null ? ocaApp.Id : '';
            payload.uniqueId = PayerId;
            
            // Populate maker/co-maker data only if primaryOwner is not null            
            CLS_makerComakerTable_Item item = new CLS_makerComakerTable_Item();    
            if (primaryOwner != null) {
                item.title = primaryOwner.Title__c != null ? primaryOwner.Title__c : null;
                if(primaryOwner.Contact__c != null){
                    item.firstName = primaryOwner.Contact__r.FirstName != null ? primaryOwner.Contact__r.FirstName : null;
                    item.lastName = primaryOwner.Contact__r.LastName != null ? primaryOwner.Contact__r.LastName : null;           
                    
                } else {
                    item.firstName = primaryOwner.First_Name__c != null ? primaryOwner.First_Name__c : null;
                    item.middleName = primaryOwner.Middle_Name__c != null ? primaryOwner.Middle_Name__c : null;
                    item.lastName = primaryOwner.Last_Name__c != null ? primaryOwner.Last_Name__c : null;    
                }
                item.dateOfBirth = primaryOwner.Date_of_Birth__c != null ? primaryOwner.Date_of_Birth__c.replaceAll('-', '') : null;
            }
            List<String> parts = new List<String>();
            if(acct.Name != null){
                parts = splitSmart(acct.Name);
            }
            if(item.firstName == null){
                item.firstName = acct.Name != null ? parts[0] : null;
                item.middleName = acct.Name != null && acct.Name.length() > 40 ? parts[1] : null;
                item.lastName = acct.Name != null && acct.Name.length() > 80 ? parts[2] : null;            
            }
            item.nameLine1 = acct.Name != null ? parts[0] : null;
            item.nameLine2 = acct.Name != null && acct.Name.length() > 40 ? parts[1] : null;
            item.nameLine3 = acct.Name != null && acct.Name.length() > 80 ? parts[2] : null;           
            item.addrLine1 = acct.BillingStreet != null ? acct.BillingStreet : null;
            item.city = acct.BillingCity != null ? acct.BillingCity : null;
            item.stateProvince = acct.BillingState != null ? acct.BillingState.substring(2) : null;
            item.naPostalCode = acct.BillingPostalCode != null ? acct.BillingPostalCode : null;
            item.countryCode = acct.Country__c != null ? getFiservCountryCode(acct.Country__c) : null;
            item.homePhoneNumber = acct.Phone_Number__c != null ? acct.Phone_Number__c : null;
            item.workPhoneNumber = acct.Phone != null ? acct.Phone : null;
            item.mobilePhone = acct.Phone_Number__c != null ? acct.Phone_Number__c : null;
            item.empPhoneExtn = ' ';
            item.county = acct.County__c != null ? acct.County__c : null;
            item.employer = acct.Name != null ? acct.Name.left(40) : null;
            item.employerAddress1 = acct.Account_AR_Address__c != null ? acct.Account_AR_Address__c : null;
            item.employerCity = acct.Account_AR_City__c != null ? acct.Account_AR_City__c : null;
            item.employerPstlCd = acct.Account_AR_Zip__c != null ? acct.Account_AR_Zip__c : null;
            item.employerCntryCd = acct.Account_AR_Country__c != null ? getFiservCountryCode(acct.Account_AR_Country__c) : null;
            item.employerState = acct.Account_AR_State__c != null ? acct.Account_AR_State__c.substring(2) : null;
            item.emailAddr = ocaApp.Primary_Applicant_Email__c != null ? ocaApp.Primary_Applicant_Email__c : null;
            item.user15 = ocaApp.Federal_Tax_ID_Number__c != null ? ocaApp.Federal_Tax_ID_Number__c : null;
            
            payload.makerComakerTable = new List<CLS_makerComakerTable_Item>{ item };
                
            payload.rmRelName = acct.Name != null ? acct.Name.left(26) : null;
            payload.rmRelCrlim = ocaDecision.Credit_Limit__c != null ? processCreditLimt(ocaDecision.Credit_Limit__c) : null;
            payload.rmbillingCycle = acct.Billing_Cycle_Day_TSYS__c != null ? acct.Billing_Cycle_Day_TSYS__c : system.today().addDays(27).day().toString();
            
            Date submittedDate = ocaApp.OCA_Submitted_Date__c;
            
            if (submittedDate != null) {
                String yearStr = String.valueOf(submittedDate.year());
                String monthStr = submittedDate.month() < 10 ? '0' + submittedDate.month() : String.valueOf(submittedDate.month());
                String dayStr = submittedDate.day() < 10 ? '0' + submittedDate.day() : String.valueOf(submittedDate.day());
                
                payload.applicationDate = yearStr + monthStr + dayStr;
            } else {
                payload.applicationDate = null;
            }            
            // Step 5: Return serialized JSON
            return JSON.serialize(payload);
        } catch(Exception ex) {
            message = ex.getMessage();
            System.debug('~~~ stack trace :'+ex.getStackTraceString());
            return null;
        }
    }
    
    private static String processCreditLimt(Decimal creditLimit){
        // Split the value into integer and fractional parts
        String[] parts = String.valueOf(creditLimit.setScale(2)).split('\\.');

        // Pad the decimal part to ensure 2 digits
        String integerPart = parts[0];
        String fractionalPart = parts.size() > 1 ? parts[1].rightPad(2, '0') : '00';

        // Concatenate both parts
        return integerPart + fractionalPart;
    }
    
    public static Online_Credit_Application_Owner__c getDataSet(OCA_Decision__c ocaDecision){
        if (setting != null && setting.Profile_Name__c != null) {
            List<String> profileList = setting.Profile_Name__c.split(',');
            system.debug('profileList--'+profileList);
            Profile p = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
            String currentProfileName = p != null ? p.Name : null;
            system.debug('currentProfileName--'+currentProfileName);
            bypass = profileList.contains(currentProfileName);
        }
        
        Online_Credit_Application_Owner__c primaryOwner = null;
        // get related OCA
        if(ocaDecision != null && ocaDecision.OCA__c != null){
            system.debug(' ocaDecision.OCA__c --'+ ocaDecision.OCA__c);
            if(bypass){
                String query = 'SELECT Id, Primary_Applicant_Email__c, Federal_Tax_ID_Number__c, OCA_Submitted_Date__c, Dealer_Name__c, Dealer_Name__r.Dealer_Code_del__c, Dealer_Name__r.Name, Status__c,'+
                'Account__c, Account__r.RecordTypeId, Account__r.AccountNumber, Account__r.Fiserv_Related_Number__c,'+
                'Account__r.Id, Account__r.Payer_ID__c, Account__r.Name, Account__r.Phone, Account__r.RecordType.DeveloperName,'+
                'Account__r.BillingAddress, Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingCountry,'+
                'Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Account_AR_Address__c,'+
                'Account__r.Account_AR_City__c, Account__r.Account_AR_Zip__c, Account__r.Account_AR_Country__c,'+
                'Account__r.Account_AR_State__c, Account__r.ShippingStreet, Account__r.ShippingState, Account__r.ShippingCity,'+
                'Account__r.ShippingPostalCode, Account__r.ShippingCountry, Account__r.Billing_Cycle_Day_TSYS__c,Additional_Authorized_User_Name_2__c,'+
                'Account__r.Credit_Limit_CAFI_TSYS__c, Account__r.Country__c, Account__r.Phone_Number__c,Additional_Authorized_User_Name__c,'+
                'Account__r.County__c, Account__r.Credit_Limit__c, Account__r.Dealer_Name__c, Account__r.Dealer_Code_del__c'+
                'FROM Online_Credit_Application__c'+
                'WHERE Id = :filterId ';
            //List<Online_Credit_Application__c> listocaApp = GC_OCA_ApplicantInformation_SytemContext.executeDynamicQuery(query, ocaDecision.OCA__c);
                ocaApp = GC_OCA_ApplicantInformation_SytemContext.executeDMLQuery(ocaDecision.OCA__c);
               // System.debug('~~~ 203'+ocaApp);
            } else {
            ocaApp = [
                SELECT Id, Primary_Applicant_Email__c, Federal_Tax_ID_Number__c, OCA_Submitted_Date__c, Dealer_Name__c, Dealer_Name__r.Dealer_Code_del__c, Dealer_Name__r.Name, Status__c,
                Account__c, Account__r.RecordTypeId, Account__r.AccountNumber, Account__r.Fiserv_Related_Number__c,
                Account__r.Id, Account__r.Payer_ID__c, Account__r.Name, Account__r.Phone, Account__r.RecordType.DeveloperName,
                Account__r.BillingAddress, Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingCountry,
                Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Account_AR_Address__c,
                Account__r.Account_AR_City__c, Account__r.Account_AR_Zip__c, Account__r.Account_AR_Country__c,
                Account__r.Account_AR_State__c, Account__r.ShippingStreet, Account__r.ShippingState, Account__r.ShippingCity,
                Account__r.ShippingPostalCode, Account__r.ShippingCountry, Account__r.Billing_Cycle_Day_TSYS__c,Additional_Authorized_User_Name__c,
                Account__r.Credit_Limit_CAFI_TSYS__c, Account__r.Country__c, Account__r.Phone_Number__c,Additional_Authorized_User_Name_2__c,
                Account__r.County__c, Account__r.Credit_Limit__c, Account__r.Dealer_Name__c, Account__r.Dealer_Code_del__c
                FROM Online_Credit_Application__c
                WHERE Id = :ocaDecision.OCA__c
                WITH USER_MODE
            ];
            }
           // System.debug('~~~ 220: '+ocaApp);
            if(ocaApp.Account__c != null){
                // Primary Account 
        		acct = ocaApp.Account__r;
                // Update AR Address fields with Shipping Address values
                acct.Account_AR_Address__c = acct.ShippingStreet;
                acct.Account_AR_City__c = acct.ShippingCity;
                acct.Account_AR_Zip__c = acct.ShippingPostalCode;
                acct.Account_AR_State__c = acct.ShippingState;
                acct.Account_AR_Country__c = acct.ShippingCountry;
                acct.Billing_Cycle_Day_TSYS__c = system.today().addDays(27).day().toString();
            }
            if(ocaApp.Dealer_Name__c != null){
                acct.Dealer_Name__c = ocaApp.Dealer_Name__r.Name;
                acct.Dealer_Code_del__c = ocaApp.Dealer_Name__r.Dealer_Code_del__c;
            }
            if(acct != null){
                //Payer Id
                PayerId = acct.Payer_ID__c != null ? acct.Payer_ID__c : getOrGeneratePayerId();
            }
            
            if(ocaApp != null){
                // owner records query                
                relPartyMap = new Map<Id, Online_Credit_Application_Owner__c>();
                
                //list<Online_Credit_Application_Owner__c> ownerList = new list<Online_Credit_Application_Owner__c>();
                //ownerList = GC_OCA_ApplicantInformation_SytemContext(ocaApp.Id );
                for (Online_Credit_Application_Owner__c owner : GC_OCA_ApplicantInformation_SytemContext.getRelatedParty(ocaApp.Id)) {
                    if (owner.Is_Primary__c) {
                        primaryOwner = owner; // Should be only one
                    }
                    relPartyMap.put(owner.Id, owner);
                }                    
            }
          //  System.debug('~~~ 254 '+ocaApp);
            //check edit access of user on Account record
            if((!checkRecordAccess(acct.Id) || !checkRecordAccess(ocaApp.Id)) && !(byPass)){
                message = 'Approving user do not have edit access on related Account/OCA record';
                return null;
            }            
        }
        
        return primaryOwner;
    }
    
    private static boolean checkRecordAccess(Id recordId){
        UserRecordAccess access = [SELECT HasEditAccess, RecordId FROM UserRecordAccess WHERE UserId = :UserInfo.getUserId() AND RecordId = :recordId];
        return access.HasEditAccess;
    }
    
    
    private static List<String> splitSmart(String input) {
        List<String> result = new List<String>();
        Integer maxLength = 40;
        Integer start = 0;

        while (start < input.length() && result.size() < 3) {
            Integer endS = Math.min(start + maxLength, input.length());
            String segment = input.substring(start, endS);
            // If we're not at the end and the last character isn't a space
            if (endS < input.length() && input.charAt(endS).toString() != ' ') {
                Integer lastSpace = segment.lastIndexOf(' ');
                if (lastSpace > -1) {
                    segment = segment.substring(0, lastSpace);
                    endS = start + lastSpace + 1; // Skip space
                }
            }

            result.add(segment.trim());
            start = endS;
        }
        return result;
    }

    
    public static void processFirstCallResponse(FirstCallResponse res, OCA_Decision__c ocaDecision) {
      //  System.debug('~~~ '+ocaApp);
        try {            
            // Defensive check
            if (String.isBlank(res.transactionId) || String.isBlank(res.accountNumber)) {
            //    System.debug('Missing critical data in the response');
                return;
            }            
            
            String myNumber = res.accountNumber;
            if (myNumber.startsWith('999')) {
                acct.AccountNumber = myNumber.substring(3); 
            }else {
                acct.AccountNumber = myNumber;
            }
            acct.Fiserv_Account_Number__c = myNumber; // store the 19 digit account number.
            acct.ACCOUNT_EXT_ID__c = 'PORTAL_CA_'+res.accountNumber;// ref country specific logic Datawarehouse
            acct.Fiserv_Related_Number__c = res.relNbr;
            acct.Credit_Limit__c = ocaDecision.Credit_Limit__c;
            acct.Credit_Limit_CAFI_TSYS__c = ocaDecision.Credit_Limit__c;
            acct.Company_Number_TSYS__c = res.relNbr;
            acct.SOURCE__c = 'FISV_JP';
            acct.CurrencyIsoCode = 'JPY';
            acct.Dealer_Account_Type__c = 'Commerical';
            acct.Product_Type_TSYS__c = 'Statement Bill';
            acct.Account_Classification_TSYS__c = 'Corporate';
            acct.Payer_ID__c = acct.Payer_ID__c??PayerId;
            if(ocaDecision.Probability_of_Default__c!=null){
			acct.GC_CA_ProbabilityDefault__c=ocaDecision.Probability_of_Default__c;
            }
            acct.AML_Risk_Rating__c=ocaDecision.AML_Risk_Rating__c;
            if (acct.RecordType.DeveloperName == 'Prospect_Account_Type') {                
                acct.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
            }
            // Perform the update
            //update OCA Status 
            ocaApp.Status__c = ocaDecision.Status__c;
            
            if (bypass) {
                GC_OCA_ApplicantInformation_SytemContext.updateOCA(ocaApp);
                GC_OCA_ApplicantInformation_SytemContext.updateAccount(acct);
                //update ocaApp;                
                //update acct;
            } else {
                update as user ocaApp;
                //update Account
                update as user acct;
            }            
            
            // After Successful Account update Call cloneAccountForRelatedParties
            cloneAccountForRelatedParties(ocaDecision.Id);
            
        } catch (Exception ex) {
         //   System.debug('Error processing response: ' + ex.getMessage() + 'stack trace ~~ '+ex.getStackTraceString());
            message = ex.getMessage();
        }
    }
    
    //Secondary Sub Account creatio part
    public static void cloneAccountForRelatedParties( Id ocaDecisionId) {
        try {
            if (relPartyMap.isEmpty()) {
            //    System.debug('No related owners found. Skipping sub-account creation.');
                return;
            }
            
            Map<Id, Account> subAccountMap = new Map<Id, Account>();
            
            // Prepare sub-accounts and keep owner Id list in order
            List<Account> subAccounts = new List<Account>();
            Map<Id, Id> existingSubAccoutMap = new Map<Id, Id>();
            
            List<Account> existingSubs;
            if (bypass) {
                existingSubs = [SELECT Id, OCA_External_Id__c FROM ACCOUNT WHERE ParentId =: acct.Id AND OCA_External_Id__c IN :relPartyMap.keySet() WITH SYSTEM_MODE];
            } else {
                existingSubs = [SELECT Id, OCA_External_Id__c FROM ACCOUNT WHERE ParentId =: acct.Id AND OCA_External_Id__c IN :relPartyMap.keySet() WITH USER_MODE];
            }
            
            for(Account acc: existingSubs){
                existingSubAccoutMap.put(acc.OCA_External_Id__c, acc.Id);
            }
          //  System.debug('~~~ authorized users ');
            List<String> authorizedUserFields = new List<String>{'Additional_Authorized_User_Name__c','Additional_Authorized_User_Name_2__c'};
                for(String authUser : authorizedUserFields ){
                    if(!String.isBlank(String.valueOf(ocaApp.get(authUser)))){
                        Account subAccAuthorized = new Account();
                        subAccAuthorized.ParentId = acct.Id;
                      //  System.debug('~~~ ocaApp: '+ocaApp);
                        subAccAuthorized.Name = String.valueOf(ocaApp.get(authUser));
                     //   System.debug('~~~ autorized user name: '+subAccAuthorized.Name);
                        subAccAuthorized.CurrencyIsoCode = 'AUD'; //Added ISO Code
                        subAccAuthorized.RecordTypeId = acct.RecordTypeId;
                        System.enqueueJob(new CORE_OCA_FiServSubAccountCallOut(subAccAuthorized, acct, null, ocaApp, ocaDecisionId, byPass));
                    }
                }
			
            
            for (Online_Credit_Application_Owner__c owner : relPartyMap.values()) {
                Account subAcc = new Account();
                if(existingSubAccoutMap.containsKey(owner.Id)){
                    subAcc.Id = existingSubAccoutMap.get(owner.Id);
                }else {
                    subAcc.Id = null;
                }                
                // Relationship
                subAcc.ParentId = acct.Id;              
                // Naming Convention
                if(owner.Contact__c != null){
                    subAcc.Name = owner.Contact__r.FirstName + ' ' + owner.Contact__r.LastName;
                }else{
                    subAcc.Name = owner.First_Name__c + ' ' + owner.Last_Name__c;  
                }
                subAcc.CurrencyIsoCode = 'AUD'; //Added ISO Code
                // Core Info
                subAcc.RecordTypeId = acct.RecordTypeId;
                subAcc.Phone = acct.Phone;
                subAcc.Phone_Number__c = acct.Phone_Number__c;
                subAcc.County__c = acct.County__c;
                subAcc.Country__c = acct.Country__c;
                subAcc.Billing_Cycle_Day_TSYS__c = acct.Billing_Cycle_Day_TSYS__c;
                
                // Billing Address
                subAcc.BillingStreet = acct.BillingStreet;
                subAcc.BillingCity = acct.BillingCity;
                subAcc.BillingState = acct.BillingState;
                subAcc.BillingPostalCode = acct.BillingPostalCode;
                subAcc.BillingCountry = acct.BillingCountry;
                
                // AR Address - Shipping Address  
          		subAcc.Account_AR_Address__c = acct.Account_AR_Address__c;
                subAcc.Account_AR_City__c = acct.Account_AR_City__c;
                subAcc.Account_AR_Zip__c = acct.Account_AR_Zip__c;
                subAcc.Account_AR_Country__c = acct.Account_AR_Country__c;
                subAcc.Account_AR_State__c = acct.Account_AR_State__c;
                
                subAcc.Dealer_Name__c = acct.Dealer_Name__c;
                subAcc.Dealer_Code_del__c = acct.Dealer_Code_del__c;
         		
                // Mapping Related Account Info
                subAcc.Fiserv_Related_Number__c = acct.Fiserv_Related_Number__c;
                subAcc.Company_Number_TSYS__c = acct.Fiserv_Related_Number__c;
                subAcc.Credit_Limit__c = acct.Credit_Limit__c;
            	subAcc.Credit_Limit_CAFI_TSYS__c = acct.Credit_Limit__c;
                subAcc.OCA_External_Id__c = owner.Id;
                subAcc.SOURCE__c = 'FISV_AU';
                subAcc.Dealer_Account_Type__c = 'Commerical';
                subAcc.Product_Type_TSYS__c = 'Statement Bill';
                subAcc.Account_Classification_TSYS__c = 'Individual';
                subAccountMap.put(owner.Id, subAcc);
            }
            
            // Step 4: Insert Sub-Accounts
            if (!subAccountMap.isEmpty()) {
                // Now enqueue jobs matching owner with inserted sub-accounts by index
                for (Id key : subAccountMap.keySet()) {
                   System.enqueueJob(new CORE_OCA_FiServSubAccountCallOut(subAccountMap.get(key), acct, relPartyMap.get(key), ocaApp, ocaDecisionId, byPass));
                }
            }
            
        } catch (Exception e) {
         //   System.debug('Error in creating sub-accounts: ' + e.getMessage() +'~'+e.getStackTraceString());
            message = e.getMessage();
        }
    }    
    
    private static String getFiservCountryCode(String inputCountryCode) {
        // Query all records once into a map (for better scalability)
        Map<String, CountryCode__mdt> mcs = CountryCode__mdt.getAll();        
        if (mcs.containskey(inputCountryCode.toUpperCase())) {
            return mcs.get(inputCountryCode.toUpperCase()).Fiserv_Country_Code__c;
        } else {
            return inputCountryCode.left(3); // fallback
        }
    }
    
    public static String getOrGeneratePayerId() {
        try {
            String nextPayerId;
            if(isSandbox()){
                // Fetch highest payerId__c from existing Accounts
                List<Account> latestAccount = [SELECT Payer_ID__c FROM Account WHERE Payer_ID__c != null AND Payer_ID__c < '100001000' WITH SYSTEM_MODE ORDER BY Payer_ID__c DESC LIMIT 1];
                if (!latestAccount.isEmpty() && latestAccount[0].Payer_ID__c != null) {    
					Integer payerIdNum = Integer.valueOf(latestAccount[0].Payer_ID__c);
					payerIdNum++ ;
                    nextPayerId = String.valueOf(payerIdNum);               
                } else {
                    nextPayerId = '100000001';
                } 
            } else {
                // Fetch highest payerId__c from existing Accounts
                List<Account> latestAccount = [SELECT Payer_ID__c FROM Account WHERE Payer_ID__c != null WITH SYSTEM_MODE ORDER BY Payer_ID__c DESC LIMIT 1];
                if (!latestAccount.isEmpty() && latestAccount[0].Payer_ID__c != null) {                    
                    Integer payerIdNum = Integer.valueOf(latestAccount[0].Payer_ID__c);
					payerIdNum++ ;
                    nextPayerId = String.valueOf(payerIdNum);               
                } else {
                    nextPayerId = '100001001';
                }
            }            
            // Return as 9-digit string
            return nextPayerId;
            
        } catch (Exception e) {
            if (e.getMessage().contains('UNABLE_TO_LOCK_ROW')) {
                getOrGeneratePayerId();
            }
          //  System.debug('Error in getOrGeneratePayerId: ' + e.getMessage());
            return null;
        }
    }
    
    private static boolean isSandbox() {
        Organization org = [SELECT IsSandbox FROM Organization WITH SYSTEM_MODE LIMIT 1];

        if (org.IsSandbox) {
            return true;
        } else {
            return false;
        }
    }
        
    //Generated by JSON to Apex Converter    
    public class JSON2Apex {
        public String transactionId;
        public CLS_common common;
        public String customerRecordAction;
        public String accountRecordAction;
        public String relRecordAction;
        public String custOrg;
        public String custNbr;
        public String ownerCoownerInd;
        public String foreignInd;
        public String vipStatus;
        public String uniqueId;
        public List<CLS_makerComakerTable_Item> makerComakerTable;
        public String rmRelName;
        public String rmRelCrlim;
        public String rmRelCrlimModify;
        public String rmbillingCycle;
        public String rmBillModFlag;
        public String rmPosAuthInd;
        public String rmEcomAuthInd;
        public String rmMotoSIAuthInd;
        public String rmAuthTextMsgSw;
        public String rmAtmAuthInd;
        public String rmCtlsAuthInd;
        public String commrclFlag;
        public String rmContactName;
        public String rmContactPhone;
        public String rmFiscalYearEnd;
        public String rmMemoBalInd;
        public String rmDefPurAuth;
        public String stmtType;
        public String accountOrganization;
        public String accountLogo;
        public String accountType;
        public String primary;
        public String billingLevel;
        public String due;
        public String residenceId;
        public String defaultCashPlan;
        public String defaultRetailPlan;
        public String owningBranch;
        public String source;
        public String blockCode1;
        public String blockCode2;
        public String applicationDate;
        public String statementFlag;
        public String sweepIndicator;
        public String sweepAccount;
        public String annStmtFlg;
        public String sdpProcessType;
        public String waiveMembership;
        
        JSON2Apex(){         
            this.common = new CLS_common();
            this.rmContactName = '';
            this.rmContactPhone = '';
            this.source = '';
            this.customerRecordAction = setting.customerRecordAction__c;
            this.accountRecordAction = setting.accountRecordAction__c;
            this.relRecordAction = setting.relRecordAction__c;
            this.custOrg = setting.custOrg__c;
            this.custNbr = ' ';
            this.ownerCoownerInd = setting.ownerCoownerInd__c; //
            this.foreignInd = setting.foreignInd__c;
            this.vipStatus = setting.vipStatus__c;
            this.rmRelCrlimModify = setting.rmRelCrlimModify__c;
            this.rmBillModFlag = setting.rmBillModFlag__c;
            this.rmPosAuthInd = setting.rmPosAuthInd__c;
            this.rmEcomAuthInd = setting.rmEcomAuthInd__c;
            this.rmMotoSIAuthInd = setting.rmMotoSIAuthInd__c;
            this.rmAuthTextMsgSw = setting.rmAuthTextMsgSw__c;
            this.rmAtmAuthInd = setting.rmAtmAuthInd__c;
            this.rmCtlsAuthInd = setting.rmCtlsAuthInd__c;
            this.commrclFlag = setting.commrclFlag__c;
            this.rmFiscalYearEnd = setting.rmFiscalYearEnd__c;
            this.rmMemoBalInd = setting.rmMemoBalInd__c;
            this.rmDefPurAuth = setting.rmDefPurAuth__c;
            this.stmtType = setting.stmtType__c;
            this.accountOrganization = setting.accountOrganization__c;
            this.accountLogo = setting.accountLogo__c;
            this.accountType = setting.accountType__c;
            this.primary = setting.primary__c;
            this.billingLevel = setting.billingLevel__c;
            this.due = setting.due__c;
            this.residenceId = setting.residenceId__c;
            this.defaultCashPlan = setting.defaultCashPlan__c;
            this.defaultRetailPlan = setting.defaultRetailPlan__c;
            this.owningBranch = setting.owningBranch__c;
            this.blockCode1 = ' ';
            this.blockCode2 = ' ';
            this.statementFlag = ' ';
            this.sweepIndicator = setting.sweepIndicator__c;
            this.sweepAccount = ' ';
            this.annStmtFlg = setting.annStmtFlg__c;
            this.sdpProcessType = setting.sdpProcessType__c;
            this.waiveMembership = setting.waiveMembership__c;
        }
    }
    
    public class CLS_common {
        public String clientNumber;
        public String org;
        
        CLS_common(){
            this.clientNumber = setting.clientNumber__c;
            this.org = setting.org__c;
        }
    }
    
    public class CLS_makerComakerTable_Item {
        public String title;
        public String nameType1Ind;
        public String nameType2Ind;
        public String nameType3Ind;
        public String nameLine1;
        public String nameLine2;
        public String nameLine3;
        public String addrLine1;
        public String addrLine2;
        public String city;
        public String stateProvince;
        public String naPostalCode;
        public String countryCode;
        public String homePhoneNumber;
        public String workPhoneNumber;
        public String dateOfBirth;
        public String mobilePhone;
        public String empPhoneExtn;
        public String emailAddr;
        public String homePhoneFlag;
        public String mobilePhoneFlag;
        public String empPhoneFlag;
        public String emailFlag;
        public String genderCode;
        public String firstName;
        public String middleName;
        public String lastName;
        public String suffix;
        public String houseNumber;
        public String houseName;
        public String addressLine3;
        public String addressLine4;
        public String county;
        public String nationality;
        public String stmtNotify;
        public String stmtNotifyMod;
        public String employer;
        public  String employerAddress1;
        public String employerAddress2;
        public String user14;
        public String user15;
        public String employerAddr3;
        public String employerCity;
        public String employerCounty;
        public String employerPstlCd;
        public String employerCntryCd;
        public String employerState;
        
        CLS_makerComakerTable_Item(){
           
            this.nameType1Ind = setting.nameType1Ind__c;
            this.nameType2Ind = setting.nameType2Ind__c;
            this.nameType3Ind = setting.nameType3Ind__c;
            this.homePhoneFlag = setting.homePhoneFlag__c;
            this.mobilePhoneFlag = setting.mobilePhoneFlag__c;
            this.empPhoneFlag = setting.empPhoneFlag__c;
            this.emailFlag = setting.emailFlag__c;
            this.genderCode = ' ';
            this.stmtNotify = setting.stmtNotify__c;
            this.stmtNotifyMod = setting.stmtNotifyMod__c;
            this.homePhoneFlag = setting.homePhoneFlag__c;
        }
    }
        
    public class FirstCallResponse {
        public String transactionId;
        public String responseCode;
        public String message;
        public String customerOrganisation;
        public String customerForeignOrganisation;
        public String customerNumber;
        public String accountOrganisation;
        public String acctForeignOrg;
        public String logo;
        public String accountNumber;
        public String status;
        public String relNbr;
        public String relStatus;
    }

    
    public static FirstCallResponse parseResponse(String json) {
        return (FirstCallResponse) System.JSON.deserialize(json, FirstCallResponse.class);
    }
}