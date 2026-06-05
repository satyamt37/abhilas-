global with Sharing class TSYS_CreditApp_WebService {
    
    public static final string MEDIUM = 'Medium';
    public static final string OCA_CREDIT_APP_AUTO_APPROVED = 'OCA Credit App is Auto Approved';
    public static final string OPEN = 'Open';
    public static final string CREDIT_APPLICATION = 'Credit Application';
    public static final string ADM = 'ADM';
    public static final string MAINFRAME = 'Mainframe';
    public static final string XMLM = 'XMLM';
    public static final string CREDIT_APP_PENDED_FOR_ANALYST_REVIEW = 'Credit App Pended for Analyst Review';
    public static final string OCA_CREDIT_APP_PENDED_FOR_ANALYST_REVIEW = 'OCA Credit App Pended for Analyst Review';
    public static final string CREATE = 'create';
    public static final string PAPER = 'PAPER';
    public static final string OCA = 'OCA';
    public static final string CREDIT_APP_is_AUTO_APPROVED = 'Credit App is Auto Approved';
    public static final string OCA_CREDIT_APP_IS_CONDITIONALLY_APPROVED = 'OCA Credit App is Conditionally Approved';
    public static final string CREDIT_APP_IS_CONDITIONALLY_APPROVED = 'Credit App is Conditionally Approved';
    
    
    
    global class TSYSCreditApp {
        webservice string customerName;
        webservice string appID;
        webservice string branchCode;
        webservice string dealerName;
        webservice Datetime requestDate;
        webservice string howRcvd;
        webservice string currencyCode;
        webservice Datetime decisionDate;
        webservice string decisionBy;
        webservice string creditDecision;
        webservice double decisionAmount;
        webservice double amountRequested;
        webservice string accountNumber;
        webservice string prospect;
        webservice string action;
        webservice string strategy;
        webservice TSYSApplicant applicant;
        webservice USERInfo userInfo;
        
    }
    global class USERInfo {
        webservice USERFive userFive;
        webservice userOne userOne;
    }
    global class USERFive {
        webservice string code;
        webservice string value;       
    }
    global class userOne {
        webservice string code;
        webservice string value;       
    }
    //US 11273
    global class TSYSApplicant {
        webservice string TSYS;
        webservice string dateExpires;
        webservice string creditLmt;
        webservice string acctNbr;//renamed
        webservice string extractStatus;
        webservice string acctID;//Renamed to match with middleware
    }
    global class Response_Status {
        webservice String Response_Code;
        webservice String Response_Message;
        webservice String Response_Severity;
    }
    
    webservice static Response_Status TSYS_CreditAppCall(TSYSCreditApp creditRequest) {
        system.debug('Incoming Request = ' + creditRequest);
        Response_Status status = new Response_Status();
        Credit_App__c creditapp = new Credit_App__c();
        Credit_Decision__c creditDecision = new Credit_Decision__c();
        //Credit_Decision_Error creditDecError = new Credit_Decision_Error();
        Id appTypeId = Schema.SObjectType.Credit_App__c.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Credit_App').getRecordTypeId();
        Id decTypeId = Schema.SObjectType.Credit_Decision__c.getRecordTypeInfosByDeveloperName().get('CFCA_Credit_Decision').getRecordTypeId();
        Id caseTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('NABC_Origination').getRecordTypeId();
        Id nabcAssignmentRuleId = [SELECT Id FROM AssignmentRule WHERE SObjectType = 'Case' AND Active = True AND Name = 'GC_OCA_NABC_Origination_Country_Asgnmnt' LIMIT 1]?.Id;
        
        Account dealer = new Account();
        TimeZone tz = System.UserInfo.getTimeZone();
        Integer OS = 0;
        DateTime actualDateTime = system.now();
        //string dealerQuery = 'select id from Account where Dealer_code_short__c =: capp.branchcode and dealer_code_del__c like \'%0000\'';
        String errorMessage;
        string dealerCode = creditRequest.branchCode!= null? creditRequest.branchCode.substring(2) : '';
        
        try{
            try{                
                creditapp.RecordTypeId = appTypeId;
                //creditapp.Prospect__c = creditRequest.customerName;
                creditapp.Finance_Type__c = 'Commercial Account';
                creditapp.Industry_Type__c = 'General Construction';
                creditapp.Credit_App_Number__c = creditRequest.AppID;
                if (creditRequest.amountRequested != null){
                    creditapp.Amount_Requested__c = creditRequest.amountRequested;
                }else{
                    creditapp.Amount_Requested__c = 0;
                }
                creditapp.Prospect__c = creditRequest.prospect;
                if (creditRequest.branchCode.contains('P280') || creditRequest.branchCode.contains('P230') || creditRequest.branchCode.contains('P020')) {
                    creditapp.Division__c = 'NRLA - Commercial Account';                    
                    creditapp.CurrencyIsoCode = 'MXN';
                } else {
                    creditapp.Division__c = 'NABC - Commercial Account';                    
                    creditapp.CurrencyIsoCode = creditRequest.currencyCode;  
                }
                
                //system.debug('request recieved date = ' + creditRequest.requestDate);
                //System.debug('Display name: ' + tz.getDisplayName());
                //System.debug('ID: ' + tz.getID());
                //System.debug('Offset: ' + tz.getOffset(creditRequest.requestDate));
                integer isNewApp = [select count() from Credit_App__c where Credit_App_Number__c =: creditRequest.AppID WITH USER_MODE];
                if (isNewApp == 0){
                    OS = tz.getOffset(creditRequest.requestDate)/1000;
                    actualDateTime = creditRequest.requestDate.addSeconds(-1*OS);
                    actualDateTime = actualDateTime.addHours(-1);
                    creditapp.Credit_App_Request_Received__c = actualDateTime;
                    //system.debug('Acutual Decision Date' + actualDateTime);
                    //system.debug('converted request datetime = ' + creditapp.Request_Recieved__c);
                }                
                
                // string theQuery = 'select id, CFCA_Credit_Analyst__c from Account where RecordType.DeveloperName = \'Unison_Dealer_Account_Type\' and Dealer_code_del__c =: dealerCode';
                // Added USER_MODE in the query, US 52764, Oct 23, 2024
                string theQuery = 'select id, CFCA_Credit_Analyst__c,CFCA_OCA_Credit_Analyst__c from Account where RecordType.DeveloperName = \'Unison_Dealer_Account_Type\' and Dealer_code_del__c =\''+ String.escapeSingleQuotes(dealerCode) +'\'';
                if (creditRequest.branchCode != null && creditRequest.branchCode.startswith('00N'))
                {
                    theQuery = theQuery + ' and source__c LIKE \'CA_%\' WITH USER_MODE limit 1';
                } else if (creditRequest.branchCode.contains('P280') || creditRequest.branchCode.contains('P230') || creditRequest.branchCode.contains('P020')) {
                    theQuery += ' and source__c = \'MX_CFMS_OU\' WITH USER_MODE limit 1';
                } else{
                    theQuery = theQuery + ' and source__c = \'US_CFSC_OU\' WITH USER_MODE limit 1';
                }


                //system.debug('Dealer query = ' + theQuery);
                //system.debug('Dealer query = ' + String.escapeSingleQuotes(theQuery));
                
                try{
                    dealer = Database.query((theQuery));
                    // dealer = Database.query(theQuery);
                    if(dealer!=null){
                        creditapp.Dealer_Name__c = dealer.id;
                    }
                    else{
                        System.debug('No Access TSYS_CreditAppCall method');
                    }
                }
                catch (exception e){
                    system.debug('catch on dealer query: ' + e.getCause() + ' ' + e.getMessage());
                    status.Response_Code = 'SfdcDealer';
                    status.Response_Message = 'Dealer code = ' + creditRequest.branchCode + ' dealer code split = ' + dealerCode + ' Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
                    status.Response_Severity = 'Error';
                    return status;
                }
                
                upsert as user creditapp Credit_App_Number__c;
            }
            catch(exception e){
                system.debug('catch on credit app insert: ' + e.getCause() + ' ' + e.getMessage());
                status.Response_Code = 'SfdcAppIns';
                status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
                status.Response_Severity = 'Error';
                return status;
            }
            Online_Credit_Application__c ocaApp;
            if(creditRequest.AppID != '' && creditRequest.AppID != null){
             ocaApp = [select Id,Application_ID__c from Online_Credit_Application__c where Application_ID__c =:creditRequest.AppID WITH SYSTEM_MODE];
                system.debug('ocaApp 169'+ocaApp);
            }
            if (creditRequest.action == 'update'){
                try{
                    //system.debug(' inside update');                    
                    list<User> tsysAgent = new list<User>();
                    Credit_App__c parentApp = [select Id from Credit_App__c where Credit_App_Number__c =: creditRequest.AppID WITH USER_MODE];
                    system.debug('ocaApp 174'+ocaApp);
                    //system.debug('credit app id = ' + parentApp.Id);
                    //system.debug('Decision by = ' + creditRequest.decisionBy);
                    Credit_Decision__c newDecision = new Credit_Decision__c();
                    
                    if (creditRequest.decisionBy != null && creditRequest.decisionBy != ''){      
                        // Added USER_MODE in the query, US 52764, Oct 23, 2024                  
                        tsysAgent = [select Id from User where TSYS_Agent_Number__c =: creditRequest.decisionBy WITH USER_MODE];
                    }
                    //system.debug('credit decision by = ' + creditRequest.decisionBy);
                    //system.debug('credit decision = ' + creditRequest.creditDecision);
                    if (creditRequest.decisionBy == null || creditRequest.decisionBy == ''){
                        if (creditRequest.creditDecision == 'Approved'){
                            //system.debug ('set to auto approved');
                            newDecision.Approval_Level__c = 'Auto Approval';
                        }
                    }
                    newDecision.Credit_App__c = parentApp.id;
                    newDecision.RecordTypeId = decTypeId;
                    newDecision.Decision_Amount__c = creditRequest.decisionAmount;
                    //Updating CardNumber & Exp Date US 11273
                    if(creditRequest.applicant!=null){
                        newDecision.CardNumber__c = creditRequest.applicant.acctNbr;
                        newDecision.CardExpDate__c = creditRequest.applicant.dateExpires;
                    }
                    OS = tz.getOffset(creditRequest.requestDate)/1000;
                    actualDateTime = creditRequest.requestDate.addSeconds(-1*OS);
                    actualDateTime = actualDateTime.addHours(-1);
                    newDecision.Decision_Date__c = actualDateTime;                    
                    
                    if (tsysAgent.size() > 0 && creditRequest.decisionBy != null){
                        newDecision.Decision_By__c = tsysAgent[0].Id;
                    }else{
                        // system.debug('User Id = ' + System.UserInfo.getUserId() +  ' and user name = ' + System.UserInfo.getName());
                        newDecision.Decision_By__c = System.UserInfo.getUserId();
                    }
                    newDecision.Lien_search_Required__c = 'No';
                    newDecision.Finance_Type__c = 'Commercial Account';
                    newDecision.Credit_Decision__c = creditRequest.creditDecision;
                    if (creditRequest.branchCode.contains('P280') || creditRequest.branchCode.contains('P230') || creditRequest.branchCode.contains('P020')) {
                        newDecision.CurrencyIsoCode = 'MXN';
                    } else {                  
                        newDecision.CurrencyIsoCode = creditRequest.currencyCode;  
                    }                    
                    newDecision.Account_Number_TSYS__c = creditRequest.accountNumber;
                    //if(!(creditRequest.creditDecision == 'Approved' && newDecision.CardNumber__c == null))
                    insert as user newDecision;
                    
                    if([select count() from Case where Credit_App__r.Credit_App_Number__c =: creditRequest.AppID] == 0){
                        if(creditRequest.userInfo.userOne.value == 'Y' && creditRequest.userInfo.userOne.value != null && creditRequest.action == 'update'){
                            Case newCase = new Case();
                            newCase.RecordTypeId = caseTypeId;
                            if (creditRequest.branchCode.contains('P280') || creditRequest.branchCode.contains('P230') || creditRequest.branchCode.contains('P020')) {
                                newCase.CurrencyIsoCode = 'MXN';
                            }   
                            newCase.Business_Division__c = creditRequest.strategy != null? creditRequest.strategy : '';
                            newCase.Priority = MEDIUM;
                            newCase.Credit_App__c = parentApp.Id;
                            newCase.Dealer_Name__c = dealer.Id;
                            newCase.Status = OPEN;
                            newCase.Type = CREDIT_APPLICATION;
                            newCase.Source_System__c = ADM;                           
                           // newCase.OCA_Number__c = ocaApp.Id;
                           newCase.OCA_Number__c = ocaApp.Id == null ? '' : String.valueOf(ocaApp.Id) == '' ? '' : ocaApp.Id;
                            if(creditRequest.userInfo.userFive.value == PAPER){                                
                                newCase.Subject = CREDIT_APP_IS_CONDITIONALLY_APPROVED;
                                //newCase.OwnerId = dealer.CFCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule.
                            }else if(creditRequest.userInfo.userFive.value == OCA){                               
                                newCase.Subject = OCA_CREDIT_APP_IS_CONDITIONALLY_APPROVED;
                                //newCase.OwnerId = dealer.CFCA_OCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule.
                            }
							
                            Database.DMLOptions options = new Database.DMLOptions(); 
                            options.assignmentRuleHeader.assignmentRuleId = nabcAssignmentRuleId;     
                            newCase.setOptions(options); 
                            insert as user newCase; 
                        }
                    }   
                }
                catch (exception e){
                    system.debug('catch on decision insert: ' + e.getCause() + ' ' + e.getMessage());
                    status.Response_Code = 'SfdcDecisionUpdate';
                    status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
                    status.Response_Severity = 'Error';
                    return status;
                }
                
            }else if([select count() from Case where Credit_App__r.Credit_App_Number__c =: creditRequest.AppID] == 0){
                try{
                    Case newCase = new Case();
                    newCase.RecordTypeId = caseTypeId;
                    newCase.Business_Division__c = creditRequest.strategy != null? creditRequest.strategy : '';
                    if (creditRequest.branchCode.contains('P280') || creditRequest.branchCode.contains('P230') || creditRequest.branchCode.contains('P020')) {
                        newCase.CurrencyIsoCode = 'MXN';                        
                        //newCase.Business_Division__c = 'MXDEC';
                    }
                    
                    if (dealer!= null && (dealer.CFCA_Credit_Analyst__c!= null || dealer.CFCA_OCA_Credit_Analyst__c!= null)){                        
                        if(creditRequest.howRcvd == MAINFRAME && creditRequest.action == CREATE){
                            //system.debug('inside MAINFRAME');
                            newCase.Subject = CREDIT_APP_PENDED_FOR_ANALYST_REVIEW; 
                            //newCase.OwnerId = dealer.CFCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule.
                        }else if(creditRequest.action == CREATE && creditRequest.userInfo.userFive.value == 'OCA'){                            
                            newCase.Subject = OCA_CREDIT_APP_PENDED_FOR_ANALYST_REVIEW;
                            //newCase.OwnerId = dealer.CFCA_OCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule.
                            //system.debug('value in OCA' +creditRequest.userInfo.userFive.value);
                        }else if(creditRequest.action == CREATE && creditRequest.userInfo.userFive.value == 'PAPER'){                            
                            newCase.Subject = CREDIT_APP_PENDED_FOR_ANALYST_REVIEW;
                            //newCase.OwnerId = dealer.CFCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule.
                            //system.debug('value in PAPER' +creditRequest.userInfo.userFive.value);
                        }else if(creditRequest.action == CREATE && (creditRequest.userInfo.userFive.value == '' || creditRequest.userInfo.userFive.value == null)){                            
                            newCase.Subject = CREDIT_APP_PENDED_FOR_ANALYST_REVIEW;
                            //newCase.OwnerId = dealer.CFCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule.
                            //system.debug('value in PAPER' +creditRequest.userInfo.userFive.value);
                        }                        
                        else{
                            //system.debug('inside else condition');
                            //newCase.OwnerId = dealer.CFCA_OCA_Credit_Analyst__c; // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule. 
                            newCase.Subject = OCA_CREDIT_APP_PENDED_FOR_ANALYST_REVIEW;
                        }
                    }/*else{ // Assigning respective Queue as owner using 'GC_OCA_NABC_Origination_Country_Asgnmnt' Case Assignment Rule. 
                        group qid = [Select Id from group where name = 'NABC - CFCA Credit' and type = 'queue' WITH USER_MODE limit 1 ];
                        newCase.OwnerId = qid.Id;
                    }*/                    
                    newCase.Priority = 'Medium';
                    newCase.Credit_App__c = creditapp.Id;
                    newCase.Dealer_Name__c = dealer.Id;
                    newCase.Status = 'Open';
                    newCase.Type = 'Credit Application';
                    newCase.Source_System__c = 'ADM';
                  //  newCase.OCA_Number__c = ocaApp.Id;
                    newCase.OCA_Number__c = ocaApp.Id == null ? '' : String.valueOf(ocaApp.Id) == '' ? '' : ocaApp.Id;
                    system.debug(' newCase.OCA_Number__c: ' +  newCase.OCA_Number__c);
                    Database.DMLOptions options = new Database.DMLOptions(); 
                    options.assignmentRuleHeader.assignmentRuleId = nabcAssignmentRuleId;    
                    newCase.setOptions(options);
                    insert as user newCase;
                }
                catch(exception e){
                    system.debug('catch on case: ' + e.getCause() + ' ' + e.getMessage());
                    status.Response_Code = 'sfdcCaseIns';
                    status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
                    status.Response_Severity = 'Error';
                    return status;
                }                
            }   
        }catch(DmlException e){
            status.Response_Code = 'SFDC10001';
            status.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
            status.Response_Severity = 'Error';
            return status;
        }
        status.Response_Code = 'SFDC10000';
        status.Response_Message = 'Credit App Successfully Added to Salesforce';
        status.Response_Severity = 'Info';
        return status;
    }
    // Commercial account removal - SM - uncommented San
    
}