public with sharing class CORE_OCA_FiServSubAccountCallOut implements Queueable, Database.AllowsCallouts {
    
    public Account subAcc;
    public Account acct;
    public Online_Credit_Application_Owner__c ownerRecord;
    public Online_Credit_Application__c oca;
    public String ocaDecisionId;
    public static Boolean bypass = false;
    public static String message;
    
    private static CORE_OCA_FiServCallOut_Setting__mdt setting = CORE_OCA_FiServCallOut_Setting__mdt.getInstance('SecondCalloutRequest');
    
    public CORE_OCA_FiServSubAccountCallOut(Account subAcc, Account acct, Online_Credit_Application_Owner__c ownerRecord, Online_Credit_Application__c oca, String ocaDecisionId, Boolean byPassfirst) {
        this.subAcc = subAcc;
        this.acct = acct;
        this.ownerRecord = ownerRecord;
        this.oca = oca;
        this.ocaDecisionId = ocaDecisionId;
        byPass = byPassfirst;
    }    
    
    public void execute(QueueableContext context) {        
        String jsonBody = buildSubAccountRequest();
        SubAccountResponse responseBody = makeCallout(jsonBody, ocaDecisionId, subAcc);
        postProcessSubAccountResponseAndUpdate(responseBody, subAcc, ocaDecisionId);
    }
    
    private static SubAccountResponse makeCallout(String jsonBody, String ocaDecisionId, Account subAcc) {
        String namedCred = 'callout:OCA_FiServ';
        HttpRequest req = new HttpRequest();
        req.setEndpoint(namedCred);
        req.setMethod('POST');
        req.setTimeout(120000);
        req.setBody(jsonBody);
        req.setHeader('Content-Type', 'application/json');
        
        Http http = new Http();
        SubAccountResponse responseObj;
        try {
            HttpResponse res = http.send(req);
            string message;
            responseObj = (SubAccountResponse) JSON.deserialize(res.getBody(), SubAccountResponse.class);
            if(responseObj.responseCode != null && responseObj.responseCode != '200' ){
                for(integer i = 0; i<5;i++){
                    if(responseObj.message != null && responseObj.message != ''){
                        message = responseObj.message;
                        System.debug('Callout failed for SubAccount Id: '+ responseObj.message);
                        res = http.send(req);
                        responseObj = (SubAccountResponse) JSON.deserialize(res.getBody(), SubAccountResponse.class);                        
                    } else {
                        message = null;
                        break;
                    }
                }
                if(message != null) {
                    logException(ocaDecisionId, 'Callout exception: Related Party ' + message, subAcc);
                }
            }
        }
        catch (System.CalloutException e) {
            //call log exception method
            logException(ocaDecisionId, 'Callout exception: ' + e.getMessage(), subAcc);
        }
        
        return responseObj;  
    }
    
    public static void postProcessSubAccountResponseAndUpdate(SubAccountResponse responseObj, Account subAccount, String ocaDecisionId) {
        try {
            if (responseObj != null && responseObj.accountNumber != null) {
                Account accToUpd = new Account();
                accToUpd = subAccount;
                accToUpd.ACCOUNT_EXT_ID__c = 'PORTAL_CA_'+responseObj.accountNumber;
                String myNumber = responseObj.accountNumber;
                if (myNumber.startsWith('000')) {
                    accToUpd.AccountNumber = myNumber.substring(3); 
                }else {
                    accToUpd.AccountNumber = myNumber;
                }
                accToUpd.Fiserv_Account_Number__c = myNumber; // store the 19 digit account number.
                if(byPass){
                    GC_OCA_ApplicantInformation_SytemContext.updateAccount(accToUpd);
                    //Upsert accToUpd;
                } else{
                    GC_OCA_ApplicantInformation_SytemContext.updateAccount(accToUpd); 
                }
            }
        } catch (Exception ex) {
           // System.debug('~~~ exception: '+ex.getStackTraceString());
            logException(ocaDecisionId, ex.getMessage()+'~'+ex.getStackTraceString(), subAccount); 
        }
    }
    
    public string buildSubAccountRequest() {        
        SubAccountRequestWrapper req = new SubAccountRequestWrapper();      
        req.transactionId= subAcc.OCA_External_Id__c;
        MakerComaker maker = new MakerComaker();
        if(ownerRecord != null){
            if(ownerRecord.Contact__c != null){
                maker.firstName = ownerRecord.Contact__r.FirstName ?? null; 
                maker.lastName = ownerRecord.Contact__r.LastName ?? null;
            } else {
                maker.firstName = ownerRecord.First_Name__c ?? null; 
                maker.middleName = ownerRecord.Middle_Name__c ?? null; 
                maker.lastName = ownerRecord.Last_Name__c ?? null;             
            }
        }
        List<String> parts = new List<String>();
            if(acct.Name != null){
                parts = splitSmart(acct.Name);
            }
            
        if(maker.firstName == null){
            maker.firstName = acct.Name != null ? parts[0] : null;
        	maker.middleName = acct.Name != null && acct.Name.length() > 40 ? parts[1] : null;
	        maker.lastName = acct.Name != null && acct.Name.length() > 80 ? parts[2] : null;           
        }
        maker.dateOfBirth = ownerRecord != null && ownerRecord.Date_of_Birth__c != null ? ownerRecord.Date_of_Birth__c.replaceAll('-', '') : null;
        maker.nameLine1 = acct.Name != null ? parts[0] : null;
        maker.nameLine2 = acct.Name != null && acct.Name.length() > 40 ? parts[1] : null;
        maker.nameLine3 = acct.Name != null && acct.Name.length() > 80 ? parts[2] : null;            
        maker.addrLine1 = acct.BillingStreet != null ? acct.BillingStreet : null;
        maker.addrLine2 = acct.BillingPostalCode ?? null;
        maker.city = acct.BillingCity ?? null;
        maker.stateProvince = acct.BillingState != null ? acct.BillingState.substring(2) : null;
        maker.naPostalCode = acct.BillingPostalCode ?? null;
        maker.countryCode = acct.Country__c != null ? getFiservCountryCode(acct.Country__c) : null;
        maker.homePhoneNumber = acct.Phone_Number__c ?? null;
        maker.mobilePhone = acct.Phone_Number__c ?? null;
        maker.emailAddr = oca.Primary_Applicant_Email__c ?? null;
        maker.houseNumber = acct.BillingStreet != null ? acct.BillingStreet.left(20) : null;
        maker.county = acct.County__c ?? null;
        maker.employer = acct.Name != null ? acct.Name.left(40) : null;
        maker.employerAddress1 = acct.Account_AR_Address__c ?? null;
        maker.user15 = oca.Federal_Tax_ID_Number__c ?? null;
        maker.employerCity = acct.Account_AR_City__c ?? null;
        maker.employerPstlCd = acct.Account_AR_Zip__c ?? null;
        maker.employerCntryCd = acct.Account_AR_Country__c != null ? getFiservCountryCode(acct.Account_AR_Country__c) : null;
        maker.employerState = acct.Account_AR_State__c != null ? acct.Account_AR_State__c.substring(2) : null;
        
        req.makerComakerTable = new List<MakerComaker>{ maker };
        req.relationshipNumber = acct.Fiserv_Related_Number__c;
        Date submittedDate = oca.OCA_Submitted_Date__c;
        if (submittedDate != null) {
            String yearStr = String.valueOf(submittedDate.year());
            String monthStr = submittedDate.month() < 10 ? '0' + submittedDate.month() : String.valueOf(submittedDate.month());
            String dayStr = submittedDate.day() < 10 ? '0' + submittedDate.day() : String.valueOf(submittedDate.day());
            
            req.applicationDate = yearStr + monthStr + dayStr;
        } else {
            req.applicationDate = null;
        }
        
        req.sweepAccount = '999'+acct.AccountNumber;
        return JSON.serialize(req);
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

    private static String getFiservCountryCode(String inputCountryCode) {
        // Query all records once into a map (for better scalability)
        Map<String, CountryCode__mdt> mcs = CountryCode__mdt.getAll();        
        if (mcs.containskey(inputCountryCode.toUpperCase())) {
            return mcs.get(inputCountryCode.toUpperCase()).Fiserv_Country_Code__c;
        } else {
            return inputCountryCode.left(3); // fallback
        }
    }
    
    private static void logException(Id OCADecisionId, String message, Account subAcc) {
        if (OCADecisionId == null || String.isBlank(message)) {
            System.debug(LoggingLevel.WARN, 'logException skipped: Missing OCA Decision ID or message.');
            return;
        }
        
        OCA_Processing_Detail__c detailRecord = new OCA_Processing_Detail__c(
            Credit_Decision_ID__c = OCADecisionId,
            Reason_Description__c = message,
            OCA_Related_Party__c = subAcc.OCA_External_Id__c,
            RecordTypeId = Schema.SObjectType.OCA_Processing_Detail__c.getRecordTypeInfosByDeveloperName().get('Integration_Responses').getRecordTypeId(),
            Type__c = 'Callout Exception'
        );
        
        insert detailRecord; //error log to be inserted in sys mode.
    }    
    
    // === Wrapper Classes ===
    
    public class SubAccountRequestWrapper {
        public Common common;
        public String transactionId;
        public String customerRecordAction;
        public String accountRecordAction;
        public String embosserRecordAction;
        public String relRecordAction;
        public String custOrg;
        public String custNbr;
        public String ownerCoownerInd;
        public String foreignInd;
        public String vipStatus;
        public List<MakerComaker> makerComakerTable;
        public String customerSource;
        public String rmRelNbr;
        public String accountOrganization;
        public String accountLogo;
        public String accountType;
        public String primary;
        public String relationshipNumber;
        public String shortName;
        public String creditLmt;
        public String billingLevel;
        public String due;
        public String residenceId;
        public String pricingCtrl;
        public String startDate;
        public String expirationDate;
        public String defaultCashPlan;
        public String defaultRetailPlan;
        public String owningBranch;
        public String source;
        public String blockCode1;
        public String blockCode2;
        public String applicationDate;
        public String officerCode;
        public String payRemitMethod;
        public String statementFlag;
        public String sweepIndicator;
        public String sweepAccount;
        public String annStmtFlg;
        public String empId;
        public String sdpProcessType;
        public String waiveMembership;
        
        public SubAccountRequestWrapper() {            
            this.common = new Common();
            this.customerRecordAction = setting.customerRecordAction__c;
            this.accountRecordAction = setting.accountRecordAction__c;
            this.relRecordAction = ' ';
            this.custOrg = setting.custOrg__c;
            this.custNbr = ' ';
            this.ownerCoownerInd = setting.ownerCoownerInd__c;
            this.foreignInd = setting.foreignInd__c;
            this.vipStatus = setting.vipStatus__c;
            this.customerSource = ' ';
            this.rmRelNbr = null;
            this.accountOrganization = setting.accountOrganization__c;
            this.accountLogo = setting.accountLogo__c;
            this.accountType = setting.accountType__c;
            this.primary = ' ';
            this.shortName = null;
            this.billingLevel = setting.billingLevel__c;
            this.due = setting.due__c;
            this.residenceId = setting.residenceId__c;
            this.defaultCashPlan = setting.defaultCashPlan__c;
            this.defaultRetailPlan = setting.defaultRetailPlan__c;
            this.owningBranch = setting.owningBranch__c;
            this.source = null;
            this.blockCode1 = ' ';
            this.blockCode2 = ' ';
            this.statementFlag = ' ';
            this.sweepIndicator = setting.sweepIndicator__c;
            this.annStmtFlg = setting.annStmtFlg__c;
            this.sdpProcessType = setting.sdpProcessType__c;
            this.waiveMembership = setting.waiveMembership__c;
        }
    }
    
    public class Common {
        public String clientNumber;
        public String org;
        
        Common(){
            this.clientNumber = setting.clientNumber__c;
            this.org = setting.org__c;
        }
    }
    
    public class MakerComaker {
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
        public String employerAddress1;
        public String employerAddress2;
        public String user14;
        public String user15;
        public String employerAddr3;
        public String employerCity;
        public String employerCounty;
        public String employerPstlCd;
        public String employerCntryCd;
        public String employerState;
        
        public MakerComaker() {
            this.title = '';
            this.nameType1Ind = setting.nameType1Ind__c;
            this.nameType2Ind = setting.nameType2Ind__c;
            this.nameType3Ind = setting.nameType3Ind__c;
            this.homePhoneFlag = setting.homePhoneFlag__c;
            this.mobilePhoneFlag = setting.mobilePhoneFlag__c;
            this.empPhoneFlag = setting.empPhoneFlag__c;
            this.emailFlag = setting.emailFlag__c;
            this.genderCode = ' ';
            this.empPhoneExtn = null;
            this.suffix = ' ';
            this.houseName = null;
            this.addressLine3 = null;
            this.addressLine4 = null;
            this.stmtNotify = setting.stmtNotify__c;
            this.stmtNotifyMod = setting.stmtNotifyMod__c;
            this.employerAddress2 = null;
            this.user14 = null;
            this.employerAddr3 = null;
            this.employerCounty = null;
        }
    }
    
    // Wrapper class for the main response
    public class SubAccountResponse {
        public String transactionId;
        public String responseCode;
        public String errorCode;
        public String resultCode;
        public String message;
        public String customerOrganisation;
        public String accountNumber;
        public String customerNumber;
    }
}