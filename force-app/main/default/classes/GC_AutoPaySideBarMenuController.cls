/*
* Author:Sanfiya Begum (Perficient)
* Year: 2023
* Description : Used in Enroll/Manage Auto pay - Cat card page
* 
*/
public with sharing class GC_AutoPaySideBarMenuController extends GC_CA_DomainLayer  {
    @AuraEnabled
    public static List < MenuListWrapper1 > getSummarySideBarMenu() {
        boolean isCatCardEnable;
        List < Account > linkAccount = new List < Account > ();
        try {
            
            List < MenuListWrapper1 > finalMenuList = new List < MenuListWrapper1 > ();
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            linkAccount = GC_CA_List_CatCardController.executeAccountQuery();
            Integer linkedAccountSize = 0;
            linkedAccountSize = linkAccount.size();
            String countryCode = GC_Utility.getCountryCode(currentLocale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            MenuListWrapper1 menu_one = new MenuListWrapper1('', 'gc-manage-auto-pay', 'GC_Manage_Auto_Pay');
            MenuListWrapper1 menu_two = new MenuListWrapper1('', 'gc-autopay-ccasummary', 'GC_AutoPay_CCASummary');
            if(settings.GC_Enroll_Direct_Debit_Pay_Enabled__c){
                finalMenuList.add(menu_one);
            }
             if (settings.GC_Enable_CatCard_Enroll_Direct_DebitPay__c && linkedAccountSize > 0) {
                finalMenuList.add(menu_two);
            }
            return finalMenuList;
        } catch (Exception e) {
            logError(e, 'getAutoPaySummarySideBarMenu', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Wrapper Class to Create menu List
    public class MenuListWrapper1 {
        @AuraEnabled
        public String menuLabel; //menu label name
        @AuraEnabled
        public String pageRedirect; //Page redirect, page name
        @AuraEnabled
        public String menuApiName; //custom Label Api Name
        
        public MenuListWrapper1(String menuLabel, String pageRedirect, String menuApiName) {
            this.menuLabel = menuLabel;
            this.pageRedirect = pageRedirect;
            this.menuApiName = menuApiName;
        }
    }

    @AuraEnabled
    public static AccountSummaryCatCarWrapper1 getCatCardAccounts1(){
        AccountSummaryCatCarWrapper1 accountSummaryCatCarWrapperObj;
        AccountSummaryCatCarWrapper1 response = new AccountSummaryCatCarWrapper1();
        try{  
            // Account query is in  with User_Mode SV: 52859
            List<Account> accountData=GC_CA_List_CatCardController.executeAccountQuery();
            List<EnrollWrapper> enrollList = new List<EnrollWrapper>();
	        List<EnrollWrapper> denrollList = new List<EnrollWrapper>();
            for(Account a:accountData)
            {
                if(a.Closed_TSYS__c == false || a.Credit_Revoked_TSYS__c == false)
                {
                   if((a.Product_Type_TSYS__c=='Statement Bill' && a.Account_Classification_TSYS__c=='Corporate') || (a.Product_Type_TSYS__c=='Statement Bill' && a.Account_Classification_TSYS__c=='Sub Account'))
                   {
                        if(a.Direct_Debit__c == false)
                        {
                            EnrollWrapper e = new EnrollWrapper(a);	                       
                            enrollList.add(e);
                        }
                         if(a.Direct_Debit__c == true)
                        {    
                            EnrollWrapper e = new EnrollWrapper(a);
                            denrollList.add(e);	               
                        }
                   }
                }

            }
            response.enrollList = enrollList;
            response.denrollList = denrollList;
            return response;
        }
        catch(Exception e){
            logError(e,'getCatCardAccounts','');
            throw new AuraHandledException(e.getMessage());
        }
    } 
    public class AccountSummaryCatCarWrapper1 {
        @Auraenabled
		public List<EnrollWrapper> enrollList {get;set;}
        @Auraenabled
		public List<EnrollWrapper> denrollList {get;set;}
        
		public AccountSummaryCatCarWrapper1(){
			enrollList = new List<EnrollWrapper>();
			denrollList = new List<EnrollWrapper>();
		}
    }
    public class EnrollWrapper implements GC_Aattributeable
    {
        @Auraenabled
        public Account account {get;set;}
        @Auraenabled
        public Id accountId {get;set;}
        @Auraenabled
        public string accNumber {get;set;}
        @Auraenabled
        public string accNumber1 {get;set;}
        @Auraenabled
        public string accName {get;set;}
        @Auraenabled
        public string accfinalName {get;set;}
        @Auraenabled
        public Date paymentDueDate {get;set;}
        @Auraenabled
        public decimal statementBalance {get;set;}
        @Auraenabled
        public decimal minimumDue {get;set;}    
        @Auraenabled
        public decimal InterestMinimiser {get;set;} //US:65404   
        @Auraenabled
        public decimal accountPastDue {get;set;}   
        @Auraenabled
        public  boolean directdebit {get;set;}   

        public EnrollWrapper(Account account )
        { 
            this.accountId=account.id;
            this.accNumber=account.AccountNumber;
            this.accNumber1=accNumber.right(4);
        	this.accName = account.Name;
            this.accfinalName=String.valueOf(this.accName) +' '+String.valueOf(this.accNumber1);
            this.paymentDueDate=account.Minimum_Payment_Date__c;
            this.statementBalance=account.Previous_Balance__c;
            this.minimumDue=account.Minimum_Payment_Due__c;
            this.InterestMinimiser=account.Interest_Minimiser_Amount__c;//US:65404  
            this.accountPastDue=account.Actual_Days_Past_Due_TSYS__c;
            this.directdebit=account.Direct_Debit__c;
        }

    }
    @TestVisible
    private static List<EnrollWrapper> deserializeWrapperList(String returnacctlist) {
        List<EnrollWrapper> acList = new List<EnrollWrapper>();
        acList = (List<EnrollWrapper>)System.JSON.deserialize(returnacctlist, List<EnrollWrapper>.class);
        for (EnrollWrapper wrapper : acList) {
            //System.debug('acc Name 169 : ' + wrapper.accName);
        }
        return acList;
    }
    @AuraEnabled
    public static Boolean UpdateForCancelAutoPay(String returnacctlist){
        List<String> accountNamelist= New List<String>();
        List<String> accountNumberlist= New List<String>();
        List<String> accountIdslist= New List<String>();
        String descfldname ='';
        List<String> resultdesc = New List<String>();
        Id accountidvalue;
       List<EnrollWrapper> acList = deserializeWrapperList(returnacctlist);
       List<Group> Queuelist = New List<Group>();
       Id CaseOwner;
       List<GC_AutoPay__mdt> AutoPayMetadata = New List<GC_AutoPay__mdt>();
       Case caseRec =New Case();
       //15702 - Cancel Auto Pay for CA
       List<User> usrlst = New List<User>();
       list<case> lstCase = new list<Case>();
       Id usrid=UserInfo.getUserId() ;
       String QueueName='';
        usrlst=[SELECT Id, Name,Portal_Country__c,Country__c FROM User WHERE id =:usrid with user_mode]; // Added user_mode SV: 52859
        String locale=usrlst[0].Portal_Country__c;
        String usrcountry =usrlst[0].Country__c;
       for (EnrollWrapper wrapper : acList) {
        accountNamelist.add(wrapper.accName);
        accountNumberlist.add(wrapper.accNumber);
        accountIdslist.add(wrapper.accountId);
        }
        // Added AccountCheck user_mode SV: 52859
        list<Account> lstAccChk = [select Id from account where Id IN:accountIdslist with User_mode];
        if(lstAccChk.isEmpty()){
            return false;
        }
         // US 22336: Prevent Duplicate Case Creation
         Boolean foundDuplicateCase = new CaseUtil().hasDuplicateCase(accountIdslist);
         if (foundDuplicateCase) {
             return false;
         }
 
         // [SeanBegna] From here below, it should be the legacy behavior
         // Added  user_mode SV: 52859
        AutoPayMetadata =[SELECT GC_AutoPay_Source__c, GC_AutoPay_Status__c, GC_AutoPay_Subject__c, GC_AutoPay_SubType__c, GC_AutoPay_SubType1__c,GC_AutoPay_Type__c,
             GC_Autopay_Header_US__c,GC_Autopay_Header_CA__c,GC_AutoPay_Source_CA__c,GC_Autopay_Subject_CA__c
             FROM GC_AutoPay__mdt with User_Mode];
        List<TA_Country__c> countrySettings=[Select Id,Name,GC_CA_CustRelationsQueue__c,GC_CatCard_AutoPay_Enroll_Queue__c,Country_Code__c from TA_Country__c where Country_Code__c =: locale with User_Mode] ;
        if(countrySettings.size()>0)
        {
       QueueName= countrySettings[0].GC_CatCard_AutoPay_Enroll_Queue__c;
        }
       Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
       // Queues are excluded in with user_Mode SV: 52859
       Queuelist = [select Id,Name,DeveloperName from Group where Type = 'Queue' AND DeveloperName=:QueueName with SYSTEM_MODE];
       if(Queuelist.size()>0)
       {
       CaseOwner=Queuelist[0].Id;
       }
       caseRec.RecordTypeId=caseRecordTypeId;//Portfolio Management
       if (Test.isRunningTest()){
        caseRec.OwnerId='00GF0000006icpkMAA';
       }
       else{
       caseRec.OwnerId=CaseOwner;//NABC - CFCA Cash
       }
       if(AutoPayMetadata.size()>0)
       {
        caseRec.Status=AutoPayMetadata[0].GC_AutoPay_Status__c; //Open
        caseRec.Type=AutoPayMetadata[0].GC_AutoPay_Type__c;//Cash Apps Instructions
        caseRec.Sub_Type__c=AutoPayMetadata[0].GC_AutoPay_SubType__c; //Direct Debit
        caseRec.Sub_Type_1__c=AutoPayMetadata[0].GC_AutoPay_SubType1__c; //DD Cancellation Form
       }  
       for(Integer i = 0; i < accountNamelist.size(); i++){
            accountidvalue=accountIdslist[i];
            descfldname = accountNumberlist[i]+' - '+accountNamelist[i]+'\n';
            resultdesc.add(descfldname);     
        }
        String allstring='';
        allstring= String.join(resultdesc, ',');
        String returnString = allstring.replaceAll('\\(.*\\)', '');
        String finalStringDesc = returnString.replaceAll(',','');
         caseRec.AccountId=accountidvalue;
         //different fields between us and ca
         if(locale =='US')
         {
         caseRec.Source__c=AutoPayMetadata[0].GC_AutoPay_Source__c; //TSYS_US
         caseRec.Subject=AutoPayMetadata[0].GC_AutoPay_Subject__c; //Auto Pay Cancellation
         caseRec.Description = AutoPayMetadata[0].GC_Autopay_Header_US__c+'\n'+finalStringDesc;
         }
         else if(locale =='CA'){
            caseRec.Source__c=AutoPayMetadata[0].GC_AutoPay_Source_CA__c; //TSYS_CA
            caseRec.Subject=AutoPayMetadata[0].GC_Autopay_Subject_CA__c; //Auto Pay Cancellation
            caseRec.Description = AutoPayMetadata[0].GC_Autopay_Header_CA__c+'\n'+finalStringDesc;
         } else if (locale == 'AU') {
            caseRec.Source__c=AutoPayMetadata[0].GC_AutoPay_Source_CA__c; //TSYS_CA
            String description = UserInfo.getFirstName()+'\n';
            description += UserInfo.getLastName() + '\n';
            description += UserInfo.getUserEmail() + '\n';
            description += finalStringDesc + '\n';
            description += 'Cancel direct debit' + '\n';
            caseRec.Description = description + '\n';
            caseRec.Subject = 'Direct Debit Cancellation';
         }
         lstCase.add(caseRec);
        //Insert caseRec;
        // updated secure Insert  user_mode SV: 52859
        SObjectAccessDecision newCreatexaction = Security.stripInaccessible( AccessType.CREATABLE,lstCase);
        insert newCreatexaction.getRecords();
        // System.debug('case rec id for cancel '+caseRec.Id);
        return true;
   }
   //CHANGE BANK ACCOUNT CODE HERE
   public class ResponseWrapper implements GC_Aattributeable {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public User user { get; set; }
        @AuraEnabled public string firstNameValue { get; set; }
        @AuraEnabled public string lastNameValue { get; set; }
        @AuraEnabled public string confirmEmail { get; set; }
        @AuraEnabled public string mobilePhone { get; set; }
        @AuraEnabled public string mobileCountryCode { get; set; }
    }
    @AuraEnabled
    public static ResponseWrapper getUserInfo() {
        ResponseWrapper response = new ResponseWrapper();
        try {
            // Added  user_mode SV: 52859
            User u = [
                    select id, firstname, lastname, username, email,
                            contactId, Portal_Locale__c,Contact.MobilePhone,Contact.Mobile_Country_Code__c,
                            Contact.Contact_Type__c from User  where id = :UserInfo.getUserId() with User_Mode];
            response.user = u;
            response.firstNameValue = u.firstname;
            response.lastNameValue = u.lastname;
            response.confirmEmail = u.email;
            response.mobilePhone = u.Contact.MobilePhone;
            response.mobileCountryCode = u.Contact.Mobile_Country_Code__c;
            response.isSuccess = true;
        }
        catch (Exception ex) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }

        return response;
    }
/** The below method is used for enroll and change bank accoutn case creation for CANADA country */
   @AuraEnabled
   public static Boolean UpdateForEnroll(
        String returnacctlist,
        String Enrollfname,
        String EnrollLname,
        String Enrollemail,
        String Enrollmob
    ) {
        List<String> accountNamelist = new List<String>();
        List<String> accountNumberlist = new List<String>();
        List<Id> accountIdslist = new List<Id>();

        List<EnrollWrapper> acList = deserializeWrapperList(returnacctlist);
        for (EnrollWrapper wrapper : acList) {
            accountNamelist.add(wrapper.accName);
            accountNumberlist.add(wrapper.accNumber);
            accountIdslist.add(wrapper.accountId);
        }
        // Added Account check with user_mode SV: 52859
        list<account> lstAcc = [select Id from Account where Id IN:accountIdslist with User_Mode ];
        if(lstAcc.isEmpty()){
            return false;
        }
        // US 22336: Prevent Duplicate Case Creation
        Boolean foundDuplicateCase = new CaseUtil().hasDuplicateCase(accountIdslist);
        if (foundDuplicateCase) {
            return false;
        }

        // [SeanBegna] From here below, it should be the legacy behavior
        // Added  user_mode SV: 52859
        List<GC_AutoPay__mdt> AutoPayMetadata = [
            SELECT GC_AutoPay_Source__c, GC_AutoPay_Status__c, GC_AutoPay_Subject__c, GC_AutoPay_SubType__c, GC_AutoPay_SubType1__c, GC_AutoPay_Type__c,
                GC_AutoPay_CBA_Subject__c, GC_AutoPay_CBA_SubType1__c, GC_AutoPay_Email__c, GC_AutoPay_FirstName__c, GC_AutoPay_LastName__c,
                GC_AutoPay_MobileNumber__c, GC_AutoPay_Enroll_header__c, GC_AutoPay_Enroll_Subject__c, GC_AutoPay_Enroll_header_CA__c, GC_AutoPay_Source_CA__c
            FROM GC_AutoPay__mdt With USER_MODE
        ];

        String descfldname = '';
        List<String> resultdesc = new List<String>();
        Id accountidvalue;
        List<Group> Queuelist = new List<Group>();
        Id CaseOwner;
        Case caseRec = new Case();
        list<case> lstCase = new list<case>();
        // Enroll for CA
        List<User> usrlst = new List<User>();
        String QueueName = '';
        Id usrid = UserInfo.getUserId() ;
        // Added  user_mode SV: 52859
        usrlst = [SELECT Id, Name,Portal_Country__c,Country__c FROM User WHERE id =:usrid with user_mode];
        String locale = usrlst[0].Portal_Country__c;
        String usrcountry = usrlst[0].Portal_Country__c;

        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
        // Added  user_mode SV: 52859
        List<TA_Country__c> countrySettings = [
            SELECT Id,Name,GC_CA_CustRelationsQueue__c,GC_CatCard_AutoPay_Enroll_Queue__c,Country_Code__c
            FROM TA_Country__c
            WHERE Country_Code__c = :usrcountry with user_mode
        ];

        if (countrySettings.size() > 0) {
            QueueName = countrySettings[0].GC_CatCard_AutoPay_Enroll_Queue__c;
            // QueueName='CFCA_Customer_Relations';
        }
        // Queues are excluded in with user_Mode SV: 52859
        Queuelist = [
            SELECT Id,Name,DeveloperName
            FROM Group
            WHERE Type = 'Queue'
            AND DeveloperName = :QueueName with SYSTEM_MODE
        ];

        if (Queuelist.size() > 0) {
            CaseOwner = Queuelist[0].Id;
        }

        caseRec.RecordTypeId = caseRecordTypeId;//Portfolio Management
        caseRec.OwnerId = CaseOwner;//NABC - CFCA Customer Relations

        if (AutoPayMetadata.size() > 0) {
            caseRec.Status = AutoPayMetadata[0].GC_AutoPay_Status__c; //Open(same)
            caseRec.Type = AutoPayMetadata[0].GC_AutoPay_Type__c; //Cash Apps Instructions(same)
            caseRec.Sub_Type__c = AutoPayMetadata[0].GC_AutoPay_SubType__c; //Direct Debit(same)
            caseRec.Sub_Type_1__c = AutoPayMetadata[0].GC_AutoPay_CBA_SubType1__c; //DD Autorization Form
            caseRec.Subject = AutoPayMetadata[0].GC_AutoPay_Enroll_Subject__c; //Auto Pay Set Up
        }

        for (Integer i = 0; i < accountNamelist.size(); i++){
            accountidvalue = accountIdslist[i];
            descfldname = accountNumberlist[i] + ' - ' + accountNamelist[i] + '\n';
            resultdesc.add(descfldname);     
        }

        String allstring = '';
        allstring = String.join(resultdesc, ',');
        String returnString = allstring.replaceAll('\\(.*\\)', '');
        String finalStringDesc = returnString.replaceAll(',','');
        caseRec.AccountId = accountidvalue;
            caseRec.Source__c = AutoPayMetadata[0].GC_AutoPay_Source_CA__c; //TSYS_CA
            caseRec.Description = AutoPayMetadata[0].GC_AutoPay_Enroll_header_CA__c + '\n' + finalStringDesc +
                AutoPayMetadata[0].GC_AutoPay_FirstName__c + ' ' + Enrollfname + '\n' + AutoPayMetadata[0].GC_AutoPay_LastName__c + ' ' + EnrollLname + '\n' +
                AutoPayMetadata[0].GC_AutoPay_Email__c + ' ' + Enrollemail + '\n' + AutoPayMetadata[0].GC_AutoPay_MobileNumber__c + ' ' + Enrollmob + '\n';
        // }
        lstCase.add(caseRec);
       // insert caseRec;
       // updated secure Insert  user_mode SV: 52859
       SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
        AccessType.CREATABLE,
        lstCase
        );
        insert newCreatexaction.getRecords();
        // System.debug('case record Id ' + caseRec.Id);
        return true;
    }
     //User story 22104 - add Bank Info Modal
  @AuraEnabled
/*  public static boolean CheckLoginUserCountry()
   {
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        boolean currentUserResult=false;
        // List<TA_Country__c> countrySettings = [
        //     SELECT Id,Name,GC_CA_CustRelationsQueue__c,GC_CatCard_AutoPay_Enroll_Queue__c,Country_Code__c
        //     FROM TA_Country__c
        //     WHERE Country_Code__c = :currentusercountry
        // ];
        if(currentusercountry=='US')
        {
           currentUserResult=false;
        }
        else if(currentusercountry=='CA'){
            currentUserResult=true;
        }
        return currentUserResult;
    }*/
    public static string CheckLoginUserCountry()
   {
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        string currentUserResult;
       /* if(currentusercountry=='US')
        {
           currentUserResult= 'USCountry';
        }
        else if(currentusercountry=='CA'){
            currentUserResult='CACountry';
        }else if(currentusercountry=='AU'){
            currentUserResult='AUCountry';
        }*/
        return currentusercountry;
    }
    
    @AuraEnabled
    public static string MaskingAcctNumber(String AcctNumber){
        String MaskedAcctNumber =GC_Utility.mask(AcctNumber);
        // System.debug('Masked number '+MaskedAcctNumber);
        return MaskedAcctNumber;
    }
    @AuraEnabled
    public static string EncryptAcctNumber(String AcctNumber){
    String EncryptedAcctNumber =GC_Utility.encryptParameters(AcctNumber);
        // System.debug('Encrypted number '+EncryptedAcctNumber);
        return EncryptedAcctNumber;
    }
/** the below method is used for both Change Bank account and Enroll for US country */
    @AuraEnabled
    public static Boolean USUpdateForChangeBankAccount(
        String returnacctlist,
        String AcName,
        Boolean checkacctCheckBox,
        String BName,
        String TransitNumber,
        String Acnumber,
        String confirmAcNumber,
        String SI,
        Boolean catcheckBox,
        String DescriptionTitle
    ) {
        List<String> accountNamelist = new List<String>();
        List<String> accountNumberlist = new List<String>();
        List<Id> accountIdslist = new List<String>();

        List<EnrollWrapper> acList = deserializeWrapperList(returnacctlist);
        for (EnrollWrapper wrapper : acList) {
            accountNamelist.add(wrapper.accName);
            accountNumberlist.add(wrapper.accNumber);
            accountIdslist.add(wrapper.accountId);
        }
        // Account query is in  with User_Mode SV: 52859
        list<Account> lstAcc = [select Id from account where Id IN:accountIdslist with User_Mode ];
        if(lstAcc.isEmpty()){
            return false;
        }
        // US 22336: Prevent Duplicate Case Creation
        Boolean foundDuplicateCase = new CaseUtil().hasDuplicateCase(accountIdslist);
        if (foundDuplicateCase) {
            return false;
        }

        // [SeanBegna] From here below, it should be the legacy behavior

        try {
        // System.debug('inside method '+AcName+checkacctCheckBox);
        String descfldname ='';
        List<String> resultdesc = New List<String>();
        Id accountidvalue;
       List<Group> Queuelist = New List<Group>();
       Id CaseOwner;
       List<GC_AutoPay__mdt> AutoPayMetadata = New List<GC_AutoPay__mdt>();
       list<case> lstCase = new list<Case>();
       Case caseRec =New Case();
       string DecryptedAccountNumber =  GC_Utility.decryptParameters(Acnumber);
        string DecryptedConfirmAccountNumber =  GC_Utility.decryptParameters(confirmAcNumber);
        List<User> usrlst = New List<User>();
        Id usrid=UserInfo.getUserId() ;
         usrlst=[SELECT Id, Name,Portal_Locale__c,Country__c,email,MobilePhone FROM User WHERE id =:usrid with user_mode] ;
         String locale=usrlst[0].Portal_Locale__c;
         String usrcountry =usrlst[0].Country__c;
         String QueueName='';
       //  added  with User_Mode SV: 52859
        AutoPayMetadata =[SELECT GC_AutoPay_Source__c, GC_AutoPay_Status__c, GC_AutoPay_Subject__c, GC_AutoPay_SubType__c, GC_AutoPay_SubType1__c,GC_AutoPay_Type__c,
            GC_AutoPay_CBA_Subject__c,GC_AutoPay_CBA_SubType1__c,GC_AutoPay_Email__c,GC_AutoPay_FirstName__c,GC_AutoPay_LastName__c,
            GC_AutoPay_MobileNumber__c,GC_AutoPay_Source_CA__c,GC_AutoPay_SpecialInstructions__c,GC_AutoPay_Case_Origin__c,
            GC_AutoPay_ACTNumber__c,GC_AutoPay_ACTName__c,GC_AutoPay_BankName__c,GC_AutoPay_RoutingNumber__c FROM GC_AutoPay__mdt with user_mode];
       Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
       List<TA_Country__c> countrySettings=[Select Id,Name,GC_CA_CustRelationsQueue__c,GC_CatCard_AutoPay_Enroll_Queue__c,Country_Code__c from TA_Country__c where Country_Code__c =: usrcountry with User_Mode];
       if(countrySettings.size()>0)
       {
      QueueName= countrySettings[0].GC_CatCard_AutoPay_Enroll_Queue__c;
       }
       // Queues are excluded in with user_Mode SV: 52859
       Queuelist = [select Id,Name,DeveloperName from Group where Type = 'Queue' AND DeveloperName =:QueueName WITH SYSTEM_MODE];
       if(Queuelist.size()>0)
       {
       CaseOwner=Queuelist[0].Id;
       }
       caseRec.RecordTypeId=caseRecordTypeId;//Portfolio Management
       if (Test.isRunningTest()){
        caseRec.OwnerId='00GF0000006icpkMAA';
       }
       else{
       caseRec.OwnerId=CaseOwner;//NABC - CFCA Cash
       }
       if(AutoPayMetadata.size()>0)
       {
        caseRec.Source__c=AutoPayMetadata[0].GC_AutoPay_Source__c; //TSYS_US(same)
        caseRec.Status=AutoPayMetadata[0].GC_AutoPay_Status__c; //Open(same)
        caseRec.Type=AutoPayMetadata[0].GC_AutoPay_Type__c;//Cash Apps Instructions(same)
        caseRec.Sub_Type__c=AutoPayMetadata[0].GC_AutoPay_SubType__c; //Direct Debit(same)
        caseRec.Sub_Type_1__c=AutoPayMetadata[0].GC_AutoPay_CBA_SubType1__c; //DD Autorization Form
        caseRec.Subject=DescriptionTitle;
        caseRec.Origin=	AutoPayMetadata[0].GC_AutoPay_Case_Origin__c;
        caseRec.ACH_Details__c=AutoPayMetadata[0].GC_AutoPay_ACTName__c+' '+AcName+'\r\n'+
                               AutoPayMetadata[0].GC_AutoPay_BankName__c+' '+BName+'\r\n'+
                               AutoPayMetadata[0].GC_AutoPay_RoutingNumber__c+' '+TransitNumber+'\r\n'+
                               AutoPayMetadata[0].GC_AutoPay_ACTNumber__c+' '+DecryptedAccountNumber;
        caseRec.Transit_Routing_Number__c =TransitNumber;
        caseRec.Bank_Account_Number__c = DecryptedAccountNumber;
       }  
       for(Integer i = 0; i < accountNamelist.size(); i++){
            accountidvalue=accountIdslist[i];
            descfldname = accountNumberlist[i]+' - '+accountNamelist[i]+'\n';
            resultdesc.add(descfldname);     
        }
        String allstring='';
        allstring= String.join(resultdesc, ',');
        String returnString = allstring.replaceAll('\\(.*\\)', '');
        String finalStringDesc = returnString.replaceAll(',','');
        String des ='';
         caseRec.AccountId=accountidvalue;
         caseRec.Description =usrlst[0].Name+'\n'+
         usrlst[0].email+'\n'+finalStringDesc+DescriptionTitle;
         lstCase.add(caseRec);
       // Insert caseRec;
       // Added secure Insert  with User_Mode SV: 52859
       SObjectAccessDecision newCreatexaction = Security.stripInaccessible(
        AccessType.CREATABLE,
        lstCase
        );
        insert newCreatexaction.getRecords();
        // System.debug('case rec '+caseRec);
        // System.debug('case rec id for cba '+caseRec.Id);
        }
        catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.INFO, e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        } 
        return true;
   }
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class CaseUtil {

        // Helper method to check duplicate case
        private Boolean hasDuplicateCase(List<Id> accountIds) {
            if (accountIds.size() > 0) {
                // [SeanBegna] Get the last ID here since we seem to use the last account to create the case below
                Id accID = accountIds[accountIds.size() - 1];
                List<Case> caseList = new List<Case>();
                try {
                    caseList = [
                        SELECT Id
                        FROM Case
                        WHERE AccountId = :accID
                        AND Status = 'Open'
                        AND Type = 'Cash Apps Instructions'
                        AND Sub_Type__c LIKE 'Direct Debit%'
                        AND Subject IN ('CHANGE BANK ACCOUNT', 'Auto Pay Set Up', 'DIRECT DEBIT CANCELLATION', 'Auto Pay Cancellation', 'ENROLL AUTO PAY', 'Manage Direct Debit', 'Direct Debit Set Up', 'Enrol Direct Debit')
                        WITH SECURITY_ENFORCED
                        LIMIT 1
                    ];
                    System.debug('Query caseList: ' + caseList);
                } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                }
                if (caseList != null && caseList.size() > 0) {
                    return true;
                }
            }
            return false;
        }
        //User Story - 24299 - Update Label to custom object for Legal Verbiage
        private string getLegalVerbiageMethod() {
            Id usrid = UserInfo.getUserId() ;
            List <User> LoginUserDetail = New List <User>();
            String agreementBody ='';
            try{
            LoginUserDetail= [SELECT Id, Name,Portal_Language__c,LanguageLocaleKey,Portal_Locale__c FROM User WHERE id =:usrid with User_Mode];
            // System.debug('Agreement content 556 '+LoginUserDetail[0].Portal_Locale__c);
            if(LoginUserDetail.size()>0)
            {
              /*List<Terms_and_Agreement__c> TermsList=[SELECT Id,Agreement_Body__c,Country__c,Language_Locale__c from Terms_and_Agreement__c WHERE Language_Locale__c=:LoginUserDetail[0].LanguageLocaleKey
                AND IsEnrollAutoPay__c= true];*/
                //75158 Removed ununsed fields in soql and added user mode
                List<Terms_and_Agreement__c> TermsList=[SELECT Id,Agreement_Body__c from Terms_and_Agreement__c WHERE Language_Locale__c=:LoginUserDetail[0].LanguageLocaleKey AND IsEnrollAutoPay__c= true WITH SECURITY_ENFORCED];
                agreementBody = TermsList[0].Agreement_Body__c;
            }
            //   System.debug('Agreement content '+agreementBody);
            }
            catch(Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            } 
            return agreementBody;
        }
    }
    
    
//User Story - 24299 - Update Label to custom object for Legal Verbiage
    @AuraEnabled
    public static string getLegalVerbiage() {
        String resultAgreementBody='';
        try{
             resultAgreementBody = new CaseUtil().getLegalVerbiageMethod();
            }
        // System.debug('Agreement content '+agreementBody);
        catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.INFO, e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        } 
        return resultAgreementBody;
    }
}