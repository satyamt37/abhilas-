/*
<!--
- @author  Perficient
- @date    
- @group 
-
- @description
- This class takes care of creating the request for submitting the application to TYSE API.
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
-->
*/

//User Story:60642 Cannot applicable with Sharing this callout is use for external user. 
// Added without sharing US: 105822
public without sharing class GC_CA_OCA_TYSERequestConstructor {
    
    public static final string OCA_STATUS_SUBMITTED = 'Submitted';
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type'; 
    public static final string OCA_OBJECT_RECORDTYPE_PAPERAPP_CATCARD = 'Paper App Cat Card';
    public static final string BILLING_PREFERENCE_STATEMENT_BILING = 'Statement Billing';
    public static final string BILLING_PREFERENCE_INVOICE_BILLING = 'Invoice Billing';
    public static final string COUNTRY_US = 'US';
    public static final string LOCALE_US = 'en_US';
    public static final string COUNTRY_CANADA = 'CA';
    public static final string SOLE_PROPRIETORSHIP = 'Sole Proprietor';
    public static final string SOLE_PROPRIETOR_SHIP = 'SOLE_PROPRIETORSHIP';
    public static final string INDIVIDUALWITH_BUSINESSACTIVITY = 'Individual with business activity';
    public static final string CANADIANFRENCH = 'CANADIANFRENCH';
    public static final string FR_CA = 'fr_CA';
    public static final string LIMITED_LIABILITY_CORPORATION = 'Limited Liability Company';
    public static final string CORPORATION = 'CORPORATION';
    public static final string APPROVED_WITH_CONDITIONS = 'Approved with Conditions';
    public static final string PENDED_FOR_REVIEW = 'Pended for Review';
    public static final string PEND_FOR_REVIEW = 'Pend for Review';
    public static final string APPROVED = 'Approved';
    public static final string SSN_StaticValue = '999999999';
    public static final string UserAttribute4 = 'UserAttribute4';
    public static final string MUNICIPALITY = 'Municipality';
    public static final string GOVERNMENT_AGENCY = 'GOVERNMENT_AGENCY';
    public static final string TRUST = 'Trust';
    public static final string INDIVIDUAL = 'INDIVIDUAL';
    public static final string LIMITED_PARTNERSHIP = 'Limited Partnership';
    public static final string GENERAL_PARTNERSHIP = 'General Partnership';
    public static final string PARTNERSHIP = 'PARTNERSHIP';
    public static final string PERSONAL_TRUST = 'PERSONAL_TRUST';
    public static final string OTHER = 'OTHER';
    public static final string UNKNOWN = 'UNKNOWN';
    public static final string OCA = 'OCA';
    public static final string PAPER = 'PAPER';
    public static final string OWNER = 'OWNER';
    public static final string SPANISH = 'SPANISH';
    public static final string NA = '#NA';
    
    public static final string PUBLICTRADECOMPANY = 'Publicly Traded Company';
    public static final string ESOP = 'ESOP Corporation (Employee Stock Ownership Plan)';
    public static final string NPO = 'Non-Profit Organization';
    public static final string COOP = 'Cooperative Organization (Co-op)';
    public static final string PRIVATECORPORATION = 'Private Corporation (No owners with 50% or more ownership interest)';
    public static final string PRIVATECORPORATIONOWNERSHIP = 'Privately owned company – no single owner with more than 20% ownership interest';




    
    public GC_CA_Web_SC_OCA_ReqWrapper reqWrapper {get; private set;}
    
    public Online_Credit_Application__c ocaData {get; private set;}
    public List<Online_Credit_Application_Owner__c> owners {get; private set;}
    public List<Online_Credit_Application_Bank_Reference__c> bankReferences {get; private set;}
    public String ocaRecordTypeName {get;private set;}
    
    
    public GC_CA_OCA_TYSERequestConstructor (Online_Credit_Application__c ocaData,List<Online_Credit_Application_Owner__c> owners){
        
        logData('GC_CA_OCA_TYSERequestConstructor>>>>>>','ocaData', ocaData);
        logData('GC_CA_OCA_TYSERequestConstructor>>>>>>','owners', owners);
       // system.debug('Contact Mobilephone 64 '+ owners.Contact__r.MobilePhone);
        // system.debug('@@ '+owners);
        System.debug('in constructor..');
        this.reqWrapper = new GC_CA_Web_SC_OCA_ReqWrapper();
        this.ocaData = ocaData;
        this.owners = owners; // have one more variable saying primary applicant. traverse on the owners and If primary applicant is true then primary app of the class hsould be set to it.
        this.ocaRecordTypeName = Schema.getGlobalDescribe().get('Online_Credit_Application__c').getDescribe().getRecordTypeInfosById().get(ocaData.RecordTypeId).getName();
        
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Bank_Reference__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id)+ '\'');
        this.bankReferences = (List < Online_Credit_Application_Bank_Reference__c > ) ownerQueryResult.ResultSet;
    }
  //Added by navaneeth US59741
    private Integer getRequestedLimit() {
        If(ocaData.OCA_Locale__c == 'en_US') {
            Decimal reqAmount = ocaData.Auto_Decision__c == null ? 0 : ocaData.Auto_Decision__c == APPROVED ? ocaData.Auto_Decision_Approval_Amount__c :
            (ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS && ocaData.Conditional_Approval_accepted__c == 'Yes') ? ocaData.Auto_Decision_Approval_Amount__c :
            (ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS && ocaData.Conditional_Approval_accepted__c == 'No') ? 0 : 0;
            if(reqAmount != null){
                return Integer.valueOf(reqAmount);
            }
        } else {
            if(ocaData.Credit_Amount__c != null){
                return Integer.valueOf(ocaData.Credit_Amount__c);
            }
        }
        return 0;
    }
    
    private void instantiateRequestWrapper(){
        reqWrapper = new GC_CA_Web_SC_OCA_ReqWrapper();
        reqWrapper.application = new GC_CA_Web_SC_OCA_ReqWrapper.application();
        reqWrapper.companyInformation = new GC_CA_Web_SC_OCA_ReqWrapper.companyInformation();
        reqWrapper.applicant =  new List<GC_CA_Web_SC_OCA_ReqWrapper.applicant> ();
        reqWrapper.customerInformation =  new list<GC_CA_Web_SC_OCA_ReqWrapper.customerInformation>();
        reqWrapper.customerInformation.add(new GC_CA_Web_SC_OCA_ReqWrapper.customerInformation());
        reqWrapper.customerInformation[0].account = new GC_CA_Web_SC_OCA_ReqWrapper.account();
        //reqWrapper.balanceTransfer = new list<balanceTransfer>();
    }
    
    public GC_CA_Web_SC_OCA_ReqWrapper constructRequestForCatCardOCASubmission(){
        
        instantiateRequestWrapper();
        
        //====================== Construct Application =====================================================================
        constructApplication();
        logData('constructRequestForCatCardOCASubmission','reqWrapper.application',reqWrapper.application);  
        
        //====================== Construct companyInformation =====================================================================
        constructCompanyInformation();
        logData('constructRequestForCatCardOCASubmission','reqWrapper.companyInformation',reqWrapper.companyInformation);  
        
        
        //====================== Construct Customer Information =============================================================
        constructCustomerInformation();
        logData('constructRequestForCatCardOCASubmission','reqWrapper.customerInformation',reqWrapper.customerInformation);        
        
        //====================== applicant and addresses =====================================================================
        constructApplicants();
        logData('constructRequestForCatCardOCASubmission','reqWrapper.applicant',reqWrapper.applicant);        
        
        //===================== Owner Information
        
        // GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation ownerInformation = 
        //constructOwnerInformation();
        //logData('constructRequestForCatCardOCASubmission','ownerInformation',ownerInformation);
        
        logData('constructRequestForCatCardOCASubmission','reqWrapper',reqWrapper);
        return reqWrapper;
    }
    
    public void constructApplication(){                
        // "dateApplicationReceived": "2021-08-01" // Date the OCA is submitted
        // reqWrapper.application.dateApplicationReceived = DateTime.newInstance(ocaData.OCA_Submitted_Date__c, Time.newInstance(0, 0, 0, 0)).format('yyyy-MM-dd');
        reqWrapper.application.dateApplicationReceived = '';
        String countryRec = GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c);
       // System.debug('check countries --'+countryRec);
        Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= new Map<String,GC_OCA_Callout_Static_Value__mdt>([
            SELECT id,Attribute_Name__c,Attribute_Value__c,GC_OCA_Callout_Mapping__c ,MasterLabel
            FROM GC_OCA_Callout_Static_Value__mdt 
            WHERE GC_OCA_Callout_Mapping__r.DeveloperName = 'TSYS_Callout'
            //WITH SECURITY_ENFORCED // It is also used for myCatFinacialSite Guest user, so can not provide mdt permissions to guest user
            
        ]);  //and GC_OCA_Callout_Mapping__r.country_Name__c = :countryRec
        
        GC_CA_Web_SC_OCA_ReqWrapper.users u1 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER10',''+ocaData.Account__r.Cust_Business_Start_Date__c == '--' ? 'NA' : ocaData.Account__r.Cust_Business_Start_Date__c == null ? 'NA' : ocaData.Account__r.Cust_Business_Start_Date__c,'11');
        // GC_CA_Web_SC_OCA_ReqWrapper.users u2 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER1',ocaData.Prior_Bankruptcy__c == 'No' ? 'N': 'Y','02');
        GC_CA_Web_SC_OCA_ReqWrapper.users u2 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER1',ocaData.Prior_Bankruptcy__c == null ? 'N' : ((ocaData.Prior_Bankruptcy__c == 'No') ? 'N' : 'Y'),'02');
        GC_CA_Web_SC_OCA_ReqWrapper.users u4;
        
        GC_CA_Web_SC_OCA_ReqWrapper.userAttributes usrAttb = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes();
        
        if(ocaData.Mexico_Business_type__c== false)
        {
        usrAttb.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u1,u2};
        }
            for(GC_OCA_Callout_Static_Value__mdt costatic : childSettingMap.values()){
                
                if(costatic.MasterLabel == UserAttribute4){
                    System.debug('inside user attribute 4');
                    System.debug('ocaData.Auto_Decision__c'+ ocaData.Auto_Decision__c);
                    // paper app cat card record type
                    if ((GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)) && (ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS)) {
                        System.debug('inside If');
                        u4 =  new GC_CA_Web_SC_OCA_ReqWrapper.users(costatic.Attribute_Name__c,PEND_FOR_REVIEW,costatic.Attribute_Value__c);
                    }else{
                        System.debug('inside Else');
                        u4 = new GC_CA_Web_SC_OCA_ReqWrapper.users(costatic.Attribute_Name__c,ocaData.Auto_Decision__c == null ? PENDED_FOR_REVIEW : 
                                                                   (ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS && ocaData.Conditional_Approval_accepted__c == 'Yes') ? APPROVED :
                                                                   (ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS && ocaData.Conditional_Approval_accepted__c == 'No') ? PENDED_FOR_REVIEW :
                                                                   string.valueOf(ocaData.Auto_Decision__c),costatic.Attribute_Value__c);
                    //    system.debug('autodecisionvalue' +ocaData.Auto_Decision__c);
                     //   system.debug('Conditional_Approval_accepted__c' +ocaData.Conditional_Approval_accepted__c);
                    }
                    
                    usrAttb.users.add(u4);
                }
            }
        // for sequence 01 
        
        
        //  system.debug('owners 152' +owners);
        //  if (GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
        //  GC_CA_Web_SC_OCA_ReqWrapper.users u14;
        //  GC_CA_Web_SC_OCA_ReqWrapper.users u15;
        //  GC_CA_Web_SC_OCA_ReqWrapper.users u16;
        
        //  for(Online_Credit_Application_Owner__c ocaowner : owners){
        //          if(ocaowner.Is_Primary__c == true){ 
        //             // system.debug('primary net worth ' +ocaowner.Net_Worth__c);
        //             // system.debug('primary id check complete' +ocaowner.ID_Check_Complete__c);
        //             u14 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER10',ocaowner.Net_Worth__c == null ? 'MISSING' : string.valueOf(ocaowner.Net_Worth__c),'07');
        //             u15 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER1',ocaowner.ID_Check_Complete__c == null ? 'MISSING' : ((ocaowner.ID_Check_Complete__c == 'Yes') ? 'Y' : 'N'),'08');
        //              usrAttb.users.add(u14);
        //              usrAttb.users.add(u15);
        
        //          }
        //          else{
        //             // system.debug('coapplicant net worth ' +ocaowner.Net_Worth__c);
        //              u16 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER10',ocaowner.Net_Worth__c == null ? 'MISSING' : string.valueOf(ocaowner.Net_Worth__c),'08');
        //              usrAttb.users.add(u16);
        //          } 
        //      }
        
        //  }
        
        
        
        
        //GC_CA_Web_SC_OCA_ReqWrapper.users u3 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Account__r.Description,'01');
        
        // usrAttb.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u1,u2,u4};
        // usrAttb.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u1,u2};
        // usrAttb2.sequenceNumber = '02'; 
        GC_CA_Web_SC_OCA_ReqWrapper.userAttributes usrAttb2 = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes();
        usrAttb2.sequenceNumber = '02'; 
        
       
        // GC_CA_Web_SC_OCA_ReqWrapper.users user3;
       // system.debug('owners 134' +owners);
        //system.debug('owners 135' +owners[0]+'co-app'+ owners[1]);
        
        String Pend_Reason_2 = stripString(ocaData.Pend_Reason_2__c,50);
        String Pend_Reason_3 = stripString(ocaData.Pend_Reason_3__c,50);
     //   system.debug('Pend_Reason_2' +Pend_Reason_2 + 'Pend_Reason_3'+Pend_Reason_3);
        GC_CA_Web_SC_OCA_ReqWrapper.users u3;
       
        u3 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Account__r.Description == null ? 'MISSING' : stripString(string.valueOf(ocaData.Account__r.Description),20),'01');// GC_CA_Web_SC_OCA_ReqWrapper.users u3 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Auto_Decision__c == null ? '' : string.valueOf(ocaData.Auto_Decision__c),'09');
        
        //added by ashwini 
       // GC_CA_Web_SC_OCA_ReqWrapper.users u5 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER50',Pend_Reason_2 == null ? 'MISSING' : string.valueOf(Pend_Reason_2),'02');
       //         GC_CA_Web_SC_OCA_ReqWrapper.users u5 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER50',Pend_Reason_2 == null ? 'MISSING' : string.valueOf(Pend_Reason_2),'02');
        GC_CA_Web_SC_OCA_ReqWrapper.users u5 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER50',String.isBlank(Pend_Reason_2)? 'MISSING' : string.valueOf(Pend_Reason_2),'02');
        GC_CA_Web_SC_OCA_ReqWrapper.users u6 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER50',Pend_Reason_3 == null ? 'MISSING' : string.valueOf(Pend_Reason_3),'01');
        // GC_CA_Web_SC_OCA_ReqWrapper.users u7 =new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',owners[0].Screening__c == null ? 'MISSING' : string.valueOf(owners[0].Screening__c),'01');
        //                 system.debug('144  u7 '+u7);
        
        List<Online_Credit_Application_Owner__c> ownerList  = new List<Online_Credit_Application_Owner__c>();    
        GC_CA_Web_SC_OCA_ReqWrapper.users u7;
        GC_CA_Web_SC_OCA_ReqWrapper.users u8;
        for(Online_Credit_Application_Owner__c ocao : owners){
            if(ocao.Is_Primary__c == true){    
              //  system.debug('in if is primary '+ocao.Is_Primary__c +' screen '+ocao.Screening__c);
                u7 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocao.Screening__c == null ? 'MISSING' : string.valueOf(ocao.Screening__c),'05');
              //  system.debug('in if u7 '+u7);
            }else {
             //   system.debug('in else is primary '+ocao.Is_Primary__c +' screen '+ocao.Screening__c);
                u8 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocao.Screening__c == null ? 'MISSING' : string.valueOf(ocao.Screening__c),'02');
              //  system.debug('in else u8 '+u8);
                
            }       
        }
        
      //  system.debug('178 u7 '+u7 + 'u8' + u8);
        GC_CA_Web_SC_OCA_ReqWrapper.users u9 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Screening__c == null ? 'MISSING' : string.valueOf(ocaData.Screening__c),'03');
        GC_CA_Web_SC_OCA_ReqWrapper.users u10 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Active_Retail_Contract_Status__c == null ? 'MISSING' : string.valueOf(ocaData.Active_Retail_Contract_Status__c),'04');
        GC_CA_Web_SC_OCA_ReqWrapper.users u11 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Commercial_Evidence_of_Bankruptcy__c == null ? 'MISSING' : string.valueOf(ocaData.Commercial_Evidence_of_Bankruptcy__c),'06');
        GC_CA_Web_SC_OCA_ReqWrapper.users u12 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER20',ocaData.Commercial_Evidence_of_Collection__c == null ? 'MISSING' : string.valueOf(ocaData.Commercial_Evidence_of_Collection__c),'07');
        //  GC_CA_Web_SC_OCA_ReqWrapper.users u13;
        //  GC_CA_Web_SC_OCA_ReqWrapper.users u14;
        //  if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.recordTypeID)){
        //     system.debug(' OCA u13 1');
        // u13 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USERFIVE',OCA,'01');
        //  system.debug(' OCA u13 '+u13);
        //  }
        //  else if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
        //  u14 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USERFIVE',PAPER,'01');
        //  system.debug('178 PAper u7 '+u14);
        // }
        // usrAttb2.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u3,u5,u6,u7,u8,u9,u10,u11,u12};
        
        
        if(ocaData.Mexico_Business_type__c== false)
        {
        usrAttb2.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u3,u5,u6,u9,u10,u11,u12};
        if(u7 != null) usrAttb2.users.add(u7);
        }
        else
        {
            usrAttb2.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u3};
        }
            // usrAttb2.users = new GC_CA_Web_SC_OCA_ReqWrapper.users[]{u3,u5,u6,u7,u9};
            
            
            // for sequence 02
            
            //   if (GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            //     GC_CA_Web_SC_OCA_ReqWrapper.users u13 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER2',ocaData.State_Incorporated__c == null ? 'MISSING' : string.valueOf(ocaData.State_Incorporated__c),'02');
            //     // GC_CA_Web_SC_OCA_ReqWrapper.users u13 = new GC_CA_Web_SC_OCA_ReqWrapper.users('USER2','TN','02');
            
            //     usrAttb2.users.add(u13);
            //   }
           // system.debug('341 usrAttb2 '+usrAttb2);
        
        // added by ashwini for dynamic user attribute 

        GC_CA_Web_SC_OCA_ReqWrapper.userAttributes usrAttb3 = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes();
        usrAttb3.sequenceNumber = '03'; 
        
        
        GC_CA_Web_SC_OCA_ReqWrapper.userAttributes usrAttb4 = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes();
        usrAttb4.sequenceNumber = '04'; 
        
        Map<String,List<GC_CA_OCA_Callout_Dynamic_Value__mdt>> dynamicValue =  callDynamicValue();
        Map<String,Online_Credit_Application_Bank_Reference__c> mapBankRefType = constructMapBankReftype(bankReferences);
        //Map<String,GC_CA_OCA_Callout_Dynamic_Value__mdt> dynamicSettingsMap = new Map<String,GC_CA_OCA_Callout_Dynamic_Value__mdt>();
        
        for(String sequenceNumber: dynamicValue.keySet()){
          //  system.debug('dynamic settings' + dynamicValue.get(sequenceNumber));
            for(GC_CA_OCA_Callout_Dynamic_Value__mdt dv : dynamicValue.get(sequenceNumber)){
                
                // system.debug('In for loop 179 '+mapBankRefType.get(dv.Business_References__c).get(dv.Salesforce_Field__c));
                String sfField = dv.Salesforce_Field__c;
                GC_CA_Web_SC_OCA_ReqWrapper.users user4;
                
                // add OCA Bank ref user attributes here
                if(dv.Object_API__c == 'Online_Credit_Application_Bank_Reference__c' && mapBankRefType.containsKey(dv.Business_References__c) && ocaRecordTypeName == dv.Record_Type__c && dv.Is_MX__c == false){
                    GC_CA_Web_SC_OCA_ReqWrapper.users u = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,mapBankRefType.get(dv.Business_References__c).get(dv.Salesforce_Field__c) == null ? 'MISSING' : string.valueOf(mapBankRefType.get(dv.Business_References__c).get(dv.Salesforce_Field__c)),dv.Code__c);
                    usrAttb.users.add(u);
                   // system.debug('bank ref ==' + u);
                    
                }
                
                //Add OCA user attributes here
              // system.debug('286 ocaRecordTypeName'+ ocaRecordTypeName);
              //  system.debug('287 dv.Record_Type__c'+ dv.Record_Type__c);
            if(ocaData.Mexico_Business_type__c == false){
                if(dv.Object_API__c == 'Online_Credit_Application__c' && (dv.Salesforce_Field__c != null) && ocaRecordTypeName == dv.Record_Type__c && dv.Is_MX__c == false){
                    // Add values here or sequence 01
                    if( dv.Sequence_Number__c == '01'){
                        GC_CA_Web_SC_OCA_ReqWrapper.users user1;
                     
                        // String fieldValue = trinstripSg(String.valueof(ocaData.get(sfField)),10);
                        if(dv.User_Attributes__c =='USER50') {
                            user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaData.get(sfField)),50),dv.Code__c);
                        }else if(dv.User_Attributes__c =='USER4'){
                            
                            user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? 'NA' : stripString(string.valueOf(ocaData.get(sfField)),4),dv.Code__c);
                        
                        }else if(dv.User_Attributes__c =='USER20'){
                            user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaData.get(sfField)),20),dv.Code__c);
                        }
                        else if(dv.User_Attributes__c == 'NUMERIC8'){ 
                            // system.debug('330 at line:::'+ dv.Sequence_Number__c+ 'field:::' + dv.Salesforce_Field__c + 'code:::' +dv.Code__c);
                            user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? '0' : convertIntToNumber(string.valueOf(ocaData.get(sfField))),dv.Code__c);
                            
                        }
                    
                        else{
                            if(dv.Salesforce_Field__c == 'State_Incorporated__c'){ 
                            user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaData.get(sfField) == null ? 'NA' : stripString(string.valueOf(ocaData.get(sfField)),2),dv.Code__c);
                        } else{
                            user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaData.get(sfField) == null ? 'NA' : string.valueOf(ocaData.get(sfField)),dv.Code__c);
                        }
                        }
                        
                        usrAttb.users.add(user1); 
                        // system.debug('ocauserattributes 289 value ==' + user1);
                        // system.debug('get dynamic value check' + dynamicValue.get(dv.Salesforce_Field__c));
                        // Add OCA values here for sequence 02
                        
                    }else if(dv.Sequence_Number__c == '02'){
                      //  system.debug('333 at line'+ dv.Sequence_Number__c+ 'field' + dv.Salesforce_Field__c + 'code=' +dv.Code__c);
                        GC_CA_Web_SC_OCA_ReqWrapper.users user7;
                        if(dv.Salesforce_Field__c == 'State_Incorporated__c'){ 
                            user7 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaData.get(sfField) == null ? 'NA' : stripString(string.valueOf(ocaData.get(sfField)),2),dv.Code__c);
                        }else{
                            user7 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaData.get(sfField)),20),dv.Code__c);
                        }
                        usrAttb2.users.add(user7);
                    }
                    // Add OCA values here for sequence 03
                    else if(dv.Sequence_Number__c == '03'){
                       // system.debug('339 at line'+ dv.Sequence_Number__c+ 'field' + dv.Salesforce_Field__c + 'code=' +dv.Code__c);
                        GC_CA_Web_SC_OCA_ReqWrapper.users user6;
                        user6 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaData.get(sfField)),50),dv.Code__c);
                        usrAttb3.users.add(user6);
                    }
                    
                    // Add OCA values here for sequence 04
                    else if(dv.Sequence_Number__c == '04'){
                        GC_CA_Web_SC_OCA_ReqWrapper.users user5;
                        user5 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaData.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaData.get(sfField)),50),dv.Code__c);
                        usrAttb4.users.add(user5);
                    }}
                
                   
                // pass owner & coapp user attributes here 
                for(Online_Credit_Application_Owner__c ocaowner : owners){
                    GC_CA_Web_SC_OCA_ReqWrapper.users user2;
                    GC_CA_Web_SC_OCA_ReqWrapper.users user5;
                 

                    if(ocaowner.Is_Primary__c == true){
                        
                        if(dv.Object_API__c == 'Online_Credit_Application_Owner__c' && (dv.Salesforce_Field__c != null) && ocaRecordTypeName == dv.Record_Type__c && dv.Is_Primary__c == true && dv.Is_MX__c == false ){
                            // Add OCA Aowner values here for sequence 01
                            if(dv.Sequence_Number__c == '01'){
                                system.debug('360 at line'+ dv.Sequence_Number__c+ 'field' + dv.Salesforce_Field__c + 'code=' +dv.Code__c);
                                // if (dv.Salesforce_Field__c == 'ID_Check_Complete__c'){
                                //     user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaowner.get(sfField) == null ? 'N' : (string.valueOf(ocaowner.get(sfField))== 'Yes' ? 'Y' : 'N'),dv.Code__c);
                                // }
                                 if(dv.User_Attributes__c == 'USER1'){
                                    user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'N' : stripString(string.valueOf(ocaowner.get(sfField)),1),dv.Code__c);
                                }
                                else if (dv.Salesforce_Field__c == 'Net_Worth__c'){
                                    user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaowner.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaowner.get(sfField)),10),dv.Code__c);
                                }
                                else if(dv.User_Attributes__c =='USER4'){
                                    user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'NA' : stripString(string.valueOf(ocaowner.get(sfField)),4),dv.Code__c);
                                    
                                }else if(dv.User_Attributes__c =='USER20'){
                                    user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaowner.get(sfField)),20),dv.Code__c);
                                }
                                else if(dv.User_Attributes__c == 'NUMERIC8'){
                                    
                                    user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? '0' : convertIntToNumber(string.valueOf(ocaowner.get(sfField))),dv.Code__c);
                                }
                                else {
                                    user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
                                }
                                usrAttb.users.add(user2); 
                               // system.debug('ocauserattributes value ==' + user2);
                                //system.debug('394 at line'+ dv.Sequence_Number__c+ 'field' + dv.Salesforce_Field__c + 'code=' +dv.Code__c);

                                
                            } else // Add OCA Aowner values here for sequence 04
                            if(dv.Sequence_Number__c == '04' && ocaData.Mexico_Business_type__c == false){
                                user5 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaowner.get(sfField) == null ? 'MISSING' : stripString(string.valueOf(ocaowner.get(sfField)),50),dv.Code__c);
                                usrAttb4.users.add(user5);
                               // system.debug('field name 404 ='+ string.valueOf(ocaowner.get(sfField)));
                               // system.debug('ocauserattributes value 399 ==' + user5);
                            }
                        }
                    }
                    else{
                        
                        if(dv.Object_API__c == 'Online_Credit_Application_Owner__c' && (dv.Salesforce_Field__c != null) && ocaRecordTypeName == dv.Record_Type__c && dv.Is_Primary__c == false && dv.Is_MX__c == false){
                            
                            // Add OCA Coapp values here for sequence 01
                            if(dv.Sequence_Number__c == '01'){
                                user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c); 
                                usrAttb.users.add(user2);
                               // system.debug('ocauserattributes value ==' + user2);
                                
                            }
                            
                            // Add OCA Coapp values here for sequence 02
                            else if (dv.Sequence_Number__c == '02'){
                                user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);     
                                usrAttb2.users.add(user2);
                              //  system.debug('ocauserattributes value ==' + user2);
                                
                            }
                            
                        }
                        
                    }
                }   
            } // NON Mexico IF
            // Added for MX to pass the OCA user attributes US: 40421
           else if(dv.Object_API__c == 'Online_Credit_Application__c' && (dv.Salesforce_Field__c != null) && ocaRecordTypeName == dv.Record_Type__c && ocaData.Mexico_Business_type__c== true && dv.Is_MX__c == true){
                GC_CA_Web_SC_OCA_ReqWrapper.users user1; 
                GC_CA_Web_SC_OCA_ReqWrapper.users user2;
                GC_CA_Web_SC_OCA_ReqWrapper.users user3; 
 
               //  system.debug('dv.Salesforce_Field__c:' + dv.Salesforce_Field__c+' user'+dv.User_Attributes__c);
               //  system.debug('dv.Is_MX__c:' + dv.Is_MX__c + 'dv.Code__c:' + dv.Code__c);
                 String sffields = string.valueOf(ocaData.get(sfField));
                if(dv.Sequence_Number__c == '01' && dv.Is_MX__c)
                {
                    user1 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,String.isBlank(sffields) ? '0'  : convertIntToNumber(string.valueOf(ocaData.get(sfField))),dv.Code__c);
                   usrAttb.users.add(user1);
                }  else if(dv.Sequence_Number__c == '02' && dv.Is_MX__c)
                {
                user3 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,String.isBlank(sffields)? 'MISSING' : string.valueOf(ocaData.get(sfField)),dv.Code__c);
                usrAttb2.users.add(user3);
                }
                else if(dv.Sequence_Number__c == '03' && dv.Is_MX__c)
                {
                    if((dv.User_Attributes__c == 'USER2')||(dv.User_Attributes__c == 'USER1')){ // Added by AK - US:50286
                        if(string.valueOf(ocaData.get(sfField)) == 'No Rating'){
                            user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,String.isBlank(sffields)? 'M' : stripString(string.valueOf(ocaData.get(sfField)),1),dv.Code__c);
                        }else{
                            user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,String.isBlank(sffields)? 'M' : string.valueOf(ocaData.get(sfField)),dv.Code__c);
                        }
                    }
                    else{
                        user2 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c,String.isBlank(sffields)? 'MISSING' : string.valueOf(ocaData.get(sfField)),dv.Code__c);
                    }
                    usrAttb3.users.add(user2);
                }
            }
            // Added for MX to pass the OCA Related party user attributes US: 40421
           for(Online_Credit_Application_Owner__c ocaowner : owners){
                GC_CA_Web_SC_OCA_ReqWrapper.users user14;
                GC_CA_Web_SC_OCA_ReqWrapper.users user15;
                GC_CA_Web_SC_OCA_ReqWrapper.users user16;
                GC_CA_Web_SC_OCA_ReqWrapper.users user17;

                if(dv.Object_API__c == 'Online_Credit_Application_Owner__c' && (dv.Salesforce_Field__c != null) && ocaRecordTypeName == dv.Record_Type__c && ocaData.Mexico_Business_type__c == true && dv.Is_MX__c == true)
                {     
                 //   system.debug('dv.Salesforce_Field__c:' + dv.Salesforce_Field__c);
                   // system.debug('dv.Is_MX__c:' + dv.Is_MX__c + 'dv.Code__c:' + dv.Code__c);
                    if(dv.Sequence_Number__c == '01'){
                        if(ocaowner.Related_Party_Type__c == 'Owner1'){
                        // system.debug('dv.Sequence_Number:'+ dv.Sequence_Number__c);
                        // system.debug('dv.Code:'+ dv.Code__c);
                        // system.debug('dv.User_Attributes:'+ dv.User_Attributes__c + 'dv.Salesforce_Field:' + dv.Salesforce_Field__c);
                        if(dv.Code__c == '01' && dv.Salesforce_Field__c == 'Screening__c'){
                            user14 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
                            usrAttb.users.add(user14); 
                } 
                system.debug('in 484'+dv.Code__c +' field'+dv.Salesforce_Field__c+' sf ='+dv.User_Attributes__c);
                if(dv.Code__c == '05' && dv.Salesforce_Field__c == 'Social_Security_Number__c'){
                    system.debug('in 486');

                    user15 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
                    usrAttb.users.add(user15); 
                    system.debug('in 484'+user15);

            }   
            if(dv.Code__c == '09' && dv.Salesforce_Field__c == 'Signed__c'){
                user17 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, 
                ocaowner.get(sfField) == null || !(Boolean)ocaowner.get(sfField) ? 'N' : 'Y', 
                dv.Code__c);
                usrAttb.users.add(user17); 
        } 
            }
                else if(ocaowner.Related_Party_Type__c == 'Resource Provider')
                 {     
                if(dv.Code__c == '02' && dv.Salesforce_Field__c == 'Screening__c'){
                    user14 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
                    usrAttb.users.add(user14); 
                }
                else if(dv.Code__c == '06' && dv.Salesforce_Field__c == 'National_ID_Passport__c'){
                    user15 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
                    usrAttb.users.add(user15); 
            } 
                
            }
            else if(ocaowner.Related_Party_Type__c == 'Owner3')
            { 
           if(dv.Code__c == '03' && dv.Salesforce_Field__c == 'Screening__c'){
               user14 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
               usrAttb.users.add(user14); 
           }
       }
       else if(ocaowner.Related_Party_Type__c == 'Owner4')
       {     
      if(dv.Code__c == '04' && dv.Salesforce_Field__c == 'Screening__c'){
          user14 = new GC_CA_Web_SC_OCA_ReqWrapper.users(dv.User_Attributes__c, ocaowner.get(sfField) == null ? 'MISSING' : string.valueOf(ocaowner.get(sfField)),dv.Code__c);
          usrAttb.users.add(user14); 
      }
  } 
    }
    }    
        
        }
          }
        }
       // system.debug(' oca usrAttb2 ' + usrAttb2);
        if (GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            // Pass user atribute for paper app 
            reqWrapper.application.userAttributes = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes[]{usrAttb,usrAttb2};
        }
        // Added for MX as needed only 3 user Attributes US: 40421
        else if(islocales_MX())
        {
            reqWrapper.application.userAttributes = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes[]{usrAttb,usrAttb2,usrAttb3};    
        }
        else {
            // Pass user atribute for cat card app 
             reqWrapper.application.userAttributes = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes[]{usrAttb,usrAttb2,usrAttb3,usrAttb4};
          // reqWrapper.application.userAttributes = new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes[]{usrAttb,usrAttb2};

        }

            
            // reqWrapper.application.applicantSigned = ocaData.Owner_1_Signed__c ? 'Y' : 'N';
            reqWrapper.application.applicantSigned = 'Y';
        
        if (ocaData.OCA_Locale__c == 'en_US') {
            reqWrapper.application.strategyId = 'USDEC';
        } else if (ocaData.OCA_Locale__c == 'en_CA' || ocaData.OCA_Locale__c == 'fr_CA') {
            reqWrapper.application.strategyId = 'CADEC';
        }  else if(ocaData.OCA_Locale__c == 'es_MX')
        {
            reqWrapper.application.strategyId = 'MXDEC';
        }
        //"processingModel": "40002", // 40003 – US OCA and OCA (Finance page) Billing Preference = Invoice Billing 
        // / 40002 – US OCA and OCA (Finance page) Billing Preference = Statement Billing 
        // / 30003 – CA OCA and OCA (Finance page) Billing Preference = Invoice Billing 
        // / 30002 – CA OCA and OCA (Finance page) Billing Preference = Statement Billing
        
        String country = getOCACountry();
        if(islocaleen_US() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_INVOICE_BILLING){
            reqWrapper.application.processingModel = '40003';
            return;
        } 
        if(islocaleen_US() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_STATEMENT_BILING){
            reqWrapper.application.processingModel = '40002';
            return;
        } 
        if(islocalen_CA() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_INVOICE_BILLING){
            reqWrapper.application.processingModel = '30003';
            return;
        } 
        if(islocalen_CA() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_STATEMENT_BILING){
            reqWrapper.application.processingModel = '30002';
            return;
        } 
        if(islocales_MX() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_STATEMENT_BILING){
            reqWrapper.application.processingModel = '50000';
            return;
        } 
    }
    
    private Boolean isPaperAppCatCard(){
        if(ocadata.RecordType.Name == 'Paper App Cat Card'){
            return true;
        }
        // OCA Global record type with Paper method and Submitted status
        Map<Id, Schema.RecordTypeInfo> rtInfosById = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById();
        Schema.RecordTypeInfo rtInfo = rtInfosById.get(ocaData.RecordTypeId);
        String devName = (rtInfo != null) ? rtInfo.getDeveloperName() : '';
        if (devName == 'OCA_Global_Record_Type'
                && ocaData.Application_Method__c == 'Paper'
                && String.valueOf(ocaData.Status__c) == 'Submitted') {
            return true;
        }
        return false;
    } 
    
    private void constructCompanyInformation (){
    String LIMITED_PARTNERSHIP_DUAL = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_LIMITED_PARTNERSHIP').Attribute_Value__c;
    String Joint_Venture = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Joint_Venture').Attribute_Value__c;
    String Limited_Liability_Partnership = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Limited_Liability_Partnership').Attribute_Value__c;
    String Private_Limited_Company = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Private_Limited_Company').Attribute_Value__c;
    String Subchapter_S_Corporation = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Subchapter_S_Corporation').Attribute_Value__c;
    String Trust_or_Foundation = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Trust_or_Foundation').Attribute_Value__c;
    String LIMITED_LIABILITY = GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_LIMITED_LIABILITY').Attribute_Value__c;

    String Business_Type_Corporation= GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Corp_Tsys_BusinessTypes').Attribute_Value_Long__c;

        //// Yes - OCA (Finance) Billing Preference = Invoice Billing  /  No - OCA (Finance) Billing Preference = Statement Billing
        reqWrapper.companyInformation.invoiceBilling = ocaData.Billing_Preference__c == BILLING_PREFERENCE_INVOICE_BILLING ? 'YES': 'NO';
        reqWrapper.companyInformation.authorizedContactInformation = new GC_CA_Web_SC_OCA_ReqWrapper.authorizedContactInformation();
        system.debug('ocaData.Business_Contact__r:  '+ocaData.Business_Contact__r);
        if( !String.isBlank(ocaData.Business_Contact__r.MobilePhone) ){
            reqWrapper.companyInformation.authorizedContactInformation.contactPhone3 = ocaData.Business_Contact__r.MobilePhone.replaceAll( '[^0-9]', '' );
        }
        else if( !String.isBlank(ocaData.Business_Contact__r.Phone) ){
            reqWrapper.companyInformation.authorizedContactInformation.contactPhone3 = ocaData.Business_Contact__r.Phone.replaceAll( '[^0-9]', '' );
        }  
       // system.debug('business type'+ocaData.Business_Type__c);
        //  reqWrapper.companyInformation.authorizedContactInformation.contactPhone3 = String.isBlank(ocaData.Business_Contact__r.MobilePhone) ? ocaData.Business_Contact__r.Phone.replaceAll( '[^0-9]', '' ) : ocaData.Business_Contact__r.MobilePhone.replaceAll( '[^0-9]', '' );   
        // OCA (Preliminary Questions) Business Type – Values Corporation, Partnership, Sole_Proprietorship
        if(ocaData.Business_Type__c == SOLE_PROPRIETORSHIP && ocaData.Mexico_Business_type__c == false){
            reqWrapper.companyInformation.type = SOLE_PROPRIETOR_SHIP;
        }else   if(ocaData.Business_Type__c == INDIVIDUALWITH_BUSINESSACTIVITY){
            reqWrapper.companyInformation.type = SOLE_PROPRIETOR_SHIP;
        } else if(ocaData.Business_Type__c == SOLE_PROPRIETORSHIP && ocaData.Mexico_Business_type__c == true){
            reqWrapper.companyInformation.type = SOLE_PROPRIETOR_SHIP;
        } else if(ocaData.Business_Type__c == LIMITED_LIABILITY_CORPORATION) {
            reqWrapper.companyInformation.type = CORPORATION;
        }  //added by ankita  
        
        //Modifed as part of UserStory#56797 to move the Business types to mtd
        else if (Business_Type_Corporation != null && Business_Type_Corporation.containsIgnoreCase (ocaData.Business_Type__c))
            {
                reqWrapper.companyInformation.type = 'CORPORATION';
            }

        /* else if(ocaData.Business_Type__c == PUBLICTRADECOMPANY) {
          reqWrapper.companyInformation.type = CORPORATION;
        }else if(ocaData.Business_Type__c == ESOP) {
            reqWrapper.companyInformation.type = CORPORATION;
        }else if(ocaData.Business_Type__c == NPO) {
            reqWrapper.companyInformation.type = CORPORATION;
        }else if(ocaData.Business_Type__c == COOP) {
            reqWrapper.companyInformation.type = CORPORATION;
        } else if(ocaData.Business_Type__c == PRIVATECORPORATION) {
            reqWrapper.companyInformation.type = CORPORATION;
        }
        else if(ocaData.Business_Type__c == PRIVATECORPORATIONOWNERSHIP) {
            reqWrapper.companyInformation.type = CORPORATION;
        }  */
        
        else if(isPaperAppCatCard() && ocaData.Business_Type__c == MUNICIPALITY){
            reqWrapper.companyInformation.type = GOVERNMENT_AGENCY;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == TRUST){
            reqWrapper.companyInformation.type = PERSONAL_TRUST;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == LIMITED_PARTNERSHIP){
            reqWrapper.companyInformation.type = PARTNERSHIP;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == GENERAL_PARTNERSHIP){
            reqWrapper.companyInformation.type = PARTNERSHIP;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == OTHER){
            reqWrapper.companyInformation.type = UNKNOWN;
        }else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Joint_Venture){
            reqWrapper.companyInformation.type = UNKNOWN;
        }else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Limited_Liability_Partnership){
            reqWrapper.companyInformation.type = LIMITED_LIABILITY;

        }else if(!isPaperAppCatCard() && ocaData.Business_Type__c == LIMITED_PARTNERSHIP){
            reqWrapper.companyInformation.type = LIMITED_PARTNERSHIP_DUAL;
        }else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Private_Limited_Company){
            reqWrapper.companyInformation.type = CORPORATION;
        }else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Subchapter_S_Corporation){
            reqWrapper.companyInformation.type = CORPORATION;
        }else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Trust_or_Foundation){
            reqWrapper.companyInformation.type = PERSONAL_TRUST;
        } else  {    
            reqWrapper.companyInformation.type = ocaData.Business_Type__c.toUpperCase();
        }
        
        
        // "cycle": "LD", LD – US OCA and OCA (Finance) Billing Preference = Invoice Billing 
        //    / 01-28 – US OCA and OCA (Finance) Billing Preference = Statement Billing and the day of the month the OCA was submitted
        //    / LD – CA OCA and OCA (Finance) Billing Preference = Invoice Billing 
        //    / 01-28 – CA OCA and OCA (Finance) Billing Preference = Statement Billing and the day of the month the OCA was submitted
        if(ocaData.Billing_Preference__c == BILLING_PREFERENCE_INVOICE_BILLING){
            reqWrapper.companyInformation.cycle = 'LD';
        } else {
            Date submittedDate = ocaData.OCA_Submitted_Date__c != null ? ocaData.OCA_Submitted_Date__c : Date.today();
            reqWrapper.companyInformation.cycle = ('0' + submittedDate.day().format()).right(2);
        }
        
        // "currency": "USD" // US OCA = USD and Canada OCA = CAD
        if(isPaperAppCatCard()){ // added by ashwini 
            reqWrapper.companyInformation.currencyV = ocaData.OCA_Locale__c == LOCALE_US ? 'USD' : 'CAD';    
        }else if(ocaData.Mexico_Business_type__c == true){
            reqWrapper.companyInformation.currencyV = 'MXN';    
        }
        else{ 
            reqWrapper.companyInformation.currencyV = getOCACountry()==COUNTRY_US ? 'USD' : 'CAD';    
        }
        // reqWrapper.companyInformation.ownership = ocaData.Business_Type__c.toUpperCase();
        if(ocaData.Business_Type__c == SOLE_PROPRIETORSHIP && ocaData.Mexico_Business_type__c == false){
            reqWrapper.companyInformation.ownership = SOLE_PROPRIETOR_SHIP;
        } else if(ocaData.Business_Type__c == LIMITED_LIABILITY_CORPORATION) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        } else   if(ocaData.Business_Type__c == INDIVIDUALWITH_BUSINESSACTIVITY){
            reqWrapper.companyInformation.ownership = SOLE_PROPRIETOR_SHIP;
        } else if(ocaData.Business_Type__c == SOLE_PROPRIETORSHIP && ocaData.Mexico_Business_type__c == true){
            reqWrapper.companyInformation.ownership = INDIVIDUAL;
        } // added by ankita for DF business type

         //Modifed as part of UserStory#56797 to move the Business types to mtd
         else if (Business_Type_Corporation != null && Business_Type_Corporation.containsIgnoreCase (ocaData.Business_Type__c))
         {
            reqWrapper.companyInformation.ownership = 'CORPORATION';
         }


       /* else if(ocaData.Business_Type__c == PUBLICTRADECOMPANY) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        }else if(ocaData.Business_Type__c == ESOP) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        }else if(ocaData.Business_Type__c == NPO) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        }else if(ocaData.Business_Type__c == COOP) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        } else if(ocaData.Business_Type__c == PRIVATECORPORATION) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        }
        else if(ocaData.Business_Type__c == PRIVATECORPORATIONOWNERSHIP) {
            reqWrapper.companyInformation.ownership = CORPORATION;
        }   */
        else if(isPaperAppCatCard() && ocaData.Business_Type__c == MUNICIPALITY){
            reqWrapper.companyInformation.ownership = GOVERNMENT_AGENCY;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == TRUST){
            reqWrapper.companyInformation.ownership = INDIVIDUAL;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == LIMITED_PARTNERSHIP){
            reqWrapper.companyInformation.ownership = PARTNERSHIP;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == GENERAL_PARTNERSHIP){
            reqWrapper.companyInformation.ownership = PARTNERSHIP;
        } else if(isPaperAppCatCard() && ocaData.Business_Type__c == OTHER){
            reqWrapper.companyInformation.ownership = OTHER;
        } 
        //Added by AK - New business type added for dual tysy callout
      else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Joint_Venture){
            reqWrapper.companyInformation.ownership = OTHER;
        } else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Limited_Liability_Partnership){
            reqWrapper.companyInformation.ownership = PARTNERSHIP;
        } else if(!isPaperAppCatCard() && ocaData.Business_Type__c == LIMITED_PARTNERSHIP){
            reqWrapper.companyInformation.ownership = PARTNERSHIP;
        } else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Subchapter_S_Corporation){
            reqWrapper.companyInformation.ownership = CORPORATION;
        } else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Private_Limited_Company){
            reqWrapper.companyInformation.ownership = CORPORATION;
        } else if(!isPaperAppCatCard() && ocaData.Business_Type__c == Trust_or_Foundation){
            reqWrapper.companyInformation.ownership = INDIVIDUAL;
        }
       else {
            reqWrapper.companyInformation.ownership = ocaData.Business_Type__c.toUpperCase();
        }
        reqWrapper.companyInformation.PD = ocaData.PD__c;

        reqWrapper.companyInformation.CRR = ocaData.CRR__c;
        reqWrapper.companyInformation.Classification = ocaData.Blaze_Classification__c;

        string company_Info = JSON.serialize(reqWrapper.companyInformation);
       // system.debug('Company_Info246' + company_Info);
    }
    
    private void constructCustomerInformation (){   
        //system.debug('Com 645'+owners.size());
        constructAccount(); 
     List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>();
        for(Integer i=0;i<owners.size();i++){
            GC_CA_Web_SC_OCA_ReqWrapper.customerInformation CI = new GC_CA_Web_SC_OCA_ReqWrapper.customerInformation();
            // CI.applicantId = i == 0 ?'PRIMARY':'COAPPLICANT';
            if(ocaData.Mexico_Business_type__c == true){
                if((owners[i].Is_Primary__c)){
                 CI.applicantId = 'PRIMARY';
                }else {
                    ownerList.add(owners[i]);
                }
             }else{
            CI.applicantId = (owners[i].Is_Primary__c) ?'PRIMARY':'COAPPLICANT';
             }
             if(ocaData.Mexico_Business_type__c == true && !ownerList.isEmpty()){
                for(Integer j=0;j<ownerList.size();j++){
           

                   if(j == 0){
                    CI.applicantId = 'COAPPLICANT';
                   }
                   else{
                    CI.applicantId = 'USER0'+j;
                   }
                  
                }
               
            }
            
            CI.account = new GC_CA_Web_SC_OCA_ReqWrapper.account();
            // CI.account.owner =  ocaData.Are_you_oca_owner__c ? 'YES' : 'NO';
           string ownershipValue = owners[i].of_Ownership__c;
            if(ownershipValue != null) {
            OwnershipValue= owners[i].of_Ownership__c.replaceAll('[a-zA-Z%]','');
            }
            CI.account.percentOwnership = OwnershipValue;
            //CI.account.primaryStatus = String.isNotBlank(owners[i].of_Ownership__c) && Integer.valueOf(owners[i].of_Ownership__c) > 0 ? 'OWNER' : null;
            CI.account.primaryStatus = OWNER;
            reqWrapper.customerInformation.add(CI);
          }
          /*  if(ocaData.Mexico_Business_type__c == true && !ownerList.isEmpty()){
                for(Integer i=0;i<ownerList.size();i++){
             GC_CA_Web_SC_OCA_ReqWrapper.customerInformation CI = new GC_CA_Web_SC_OCA_ReqWrapper.customerInformation();

                   if(i == 0){
                    CI.applicantId = 'COAPPLICANT';
                   }
                   else{
                    CI.applicantId = 'USER0'+i;
                   }
                   reqWrapper.customerInformation.add(CI);
                }
               
            }*/
            
    }   
    
    private void constructAccount(){
        logData('constructAccount', 'reqWrapper.customerInformation[0]', reqWrapper.customerInformation);
        
        GC_CA_Web_SC_OCA_ReqWrapper.account theAccount = reqWrapper.customerInformation[0].account;
        List<GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes> theAccountAttrList= new List<GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes>();    
        theAccount.businessName = stripString(ocaData.Account__r.Cust_DBA__c,26);
        theAccount.nameOnCard = stripString(ocaData.Account__r.name,26);
        // added for occupation
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
                    theAccount.occupation =  stripString(ocaData.Business_Contact__r.Title,20);
        }else if(ocaData.Mexico_Business_type__c == true){
            theAccount.occupation = stripString(ocaData.Account__r.OCA_Industry__c,30);
        }
        // add account attributes here for OCA 
         GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
         theAccountAttr.attributeId = '502';
         theAccountAttr.value = ocaData.Retail_Registry_ID__c;
         theAccountAttrList.add(theAccountAttr);
        
         GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr1 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
         theAccountAttr1.attributeId = '503';
         theAccountAttr1.value = ocaData.Retail_Account_Number__c;
         theAccountAttrList.add(theAccountAttr1);
         //if(ocaData.Mexico_Business_type__c == true){
         GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr9 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
         theAccountAttr9.attributeId = '80';
         theAccountAttr9.value = ocaData.Account__r.Cust_Business_Start_Date__c == '--' ? 'MISSING' : formatDate(ocaData.Account__r.Cust_Business_Start_Date__c);
         theAccountAttrList.add(theAccountAttr9);
         //}
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            //Account Attributes for Bank Reference
            for(Online_Credit_Application_Bank_Reference__c br : bankReferences){
                if(br.Reference_Type__c == 'Primary Bank Deposit Information'){
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr2 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr2.attributeId = '200';
                    theAccountAttr2.value = br.Bank_Name__c == null ? 'MISSING' : br.Bank_Name__c;
                    theAccountAttrList.add(theAccountAttr2);
                    
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr3 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr3.attributeId = '300';
                    theAccountAttr3.value = br.Contact_Full_Name__c ==null ? 'MISSING' : br.Contact_Full_Name__c;
                    theAccountAttrList.add(theAccountAttr3);
                    
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr4 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr4.attributeId = '201';
                    theAccountAttr4.value = br.Account_Number__c==null ? 'MISSING' : br.Account_Number__c;
                    theAccountAttrList.add(theAccountAttr4);
                }
                if(br.Reference_Type__c == 'Additional (Cat Dealer/Equipment Rental/Bonding) 1'){
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr5 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr5.attributeId = '400';
                    theAccountAttr5.value = br.Bank_Name__c == null ? 'MISSING' : br.Bank_Name__c;
                    theAccountAttrList.add(theAccountAttr5);
                    
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr6 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr6.attributeId = '161';
                    theAccountAttr6.value = br.Contact_Number__c == null ? 'MISSING' : br.Contact_Number__c;
                    theAccountAttrList.add(theAccountAttr6);
                }
                if(br.Reference_Type__c == 'Additional (Cat Dealer/Equipment Rental/Bonding) 2'){
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr7 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr7.attributeId = '505';
                    theAccountAttr7.value = br.Bank_Name__c== null ? 'MISSING' : br.Bank_Name__c;
                    theAccountAttrList.add(theAccountAttr7);
                    
                    GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes theAccountAttr8 = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes();
                    theAccountAttr8.attributeId = '163';
                    theAccountAttr8.value = br.Contact_Number__c== null ? 'MISSING' : br.Contact_Number__c;
                    theAccountAttrList.add(theAccountAttr8);
                }
            }
        }
         theAccount.accountAttributes = theAccountAttrList;
        
        theAccount.providerInformation = new GC_CA_Web_SC_OCA_ReqWrapper.providerInformation();
        fillProviderInformationId1AndBranchCode(theAccount); 
        
        //       "clientProductCode": "STU", 
        //       / IBU – US OCA and OCA (Finance) Billing Preference = Invoice Billing 
        //       / STU – US OCA and OCA (Finance) Billing Preference = Statement Billing 
        //       / IBC – CA OCA and OCA (Finance) Billing Preference = Invoice Billing 
        //       / STC – CA OCA and OCA (Finance) Billing Preference = Statement Billing
        
        String country = getOCACountry();        
        if(islocaleen_US() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_INVOICE_BILLING){
            theAccount.clientProductCode = 'IBU';
            return;
        } 

        // system.debug('in Billing_Preference__c:::'+ocaData.Billing_Preference__c);
        if(GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID)){
            theAccount.clientProductCode = 'STU';
            return;
        }

        if(islocaleen_US() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_STATEMENT_BILING){
            theAccount.clientProductCode = 'STU';
            return;
        } 
        if(islocalen_CA() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_INVOICE_BILLING){
            theAccount.clientProductCode = 'IBC';
            return;
        } 
        
        if(islocalen_CA() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_STATEMENT_BILING){
            theAccount.clientProductCode = 'STC';
            return;
        } 
        if(islocales_MX() && ocaData.Billing_Preference__c == BILLING_PREFERENCE_STATEMENT_BILING){

            theAccount.clientProductCode = 'STM';

            return;
        } 
       // system.debug('in construct account last');
    }
    
    private Boolean islocaleen_US(){
        if(ocadata.OCA_Locale__c.contains('_US')){
            return true;
        }else{
            return false;
        }
    } 
    
    private Boolean islocalen_CA(){
        if(ocadata.OCA_Locale__c.contains('_CA')){
            return true;
        }else{
            return false;
        }
    }
    private Boolean islocales_MX(){
        if(ocadata.OCA_Locale__c.contains('_MX')){
            return true;
        }else{
            return false;
        }
    } 
    private Boolean islocalen_FR(){
        if(ocadata.OCA_Locale__c.containsignorecase('fr_')){
            return true;
        }else{
            return false;
        }
    }
    
    private Boolean islocalen_EN(){
        if(ocadata.OCA_Locale__c.containsignorecase('en_')){
            return true;
        }else{
            return false;
        }
    }
    
    
    
    // private void constructName(GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant){
    //     theApplicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
    //     theApplicant.name.first = ocaData.Business_Contact__r.FirstName;
    //     if(ocaData.Business_Contact__r.Middle_Name__c != null){
    //         theApplicant.name.middle = ocaData.Business_Contact__r.Middle_Name__c;
    //     }
    //     // else{
    //     // theApplicant.name.middle = 'NA';
    //     // }
    //     theApplicant.name.last = ocaData.Business_Contact__r.LastName;
    //     //theApplicant.name.fullName = ocaData.Business_Contact__r.FirstName + ' ' + ocaData.Business_Contact__r.Middle_Name__c + ' ' + ocaData.Business_Contact__r.LastName;
    //     theApplicant.name.fullName = theApplicant.name.first + ' ' + 
    //         (String.isNotBlank(theApplicant.name.middle) ? theApplicant.name.middle + ' ' : '')  + 
    //         theApplicant.name.last;
    //     theApplicant.name.fullName = theApplicant.name.fullName.Replace('  ',' ');
    //     theApplicant.name.fullName = stripString(theApplicant.name.fullName,36);
    //     logData('constructRequestForCatCardOCASubmission','reqWrapper.applicant.name',theApplicant.name);
    // }
    
    private void constructApplicants(){
        constructCompanyApplicant();
        /* constructPrimaryApplicant();
constructCoApplicant(); */
       List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>();
        for(Online_Credit_Application_Owner__c owner : owners){
            //System.debug('display owners: ' +owners);
            if(ocaData.Mexico_Business_type__c == true){
                if(owner.Is_Primary__c == true){
                    constructPrimaryApplicant(owner);
                }else{
                 ownerList.add(owner);
               // system.debug('afteruserinfo 11 =');
               // system.debug('afteruserinfo 872'+owner);   
                }
            }
           else if(owner.Is_Primary__c){
                constructPrimaryApplicant(owner);
                System.debug('In Primary:' +owner);    
            } else {
                reqWrapper.applicant.add(getCoApplicant(owner));
                //System.debug('In Coapplicant:' +owner);     
            }
        }
        if(ocaData.Mexico_Business_type__c == true){
            constructOwners(ownerList);
        }
        constructAuthorizedApplicant();                
    }
    
    private void constructCompanyApplicant(){
        Online_Credit_Application_Owner__c owner = owners.isEmpty() ? null : owners[0];
        
        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        //updated by navaneeth US59741
        theApplicant.requestedLimit = ''+getRequestedLimit();//.format(); 
        
        theApplicant.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
        // GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.address();
   //     theAddress.yearsAtAddress = ocaData.Years_of_Experience__c;
      //  theApplicant.address.add(theAddress);
        if(owner != null){
            theApplicant.address.add(getShippingAddress(owner));
            theApplicant.address.add(getBusinessAddress(owner,true));
        }
        else if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            theApplicant.address.add(getShippingAddress(null));
            theApplicant.address.add(getBusinessAddress(null,true));
        }
        
        theApplicant.employer = new List<GC_CA_Web_SC_OCA_ReqWrapper.employer>();
        //if (ocaData.Mexico_Business_type__c == false)
        //{
            theApplicant.employer.add(getEmployer());
      //} 
        //else 
        //{ theApplicant.employer = null;
     // } 
        theApplicant.deliveryType = 'NORMAL';
        
        theApplicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();  
        //added by ankita for 49583 story
        if(ocaData.Mexico_Business_type__c == true){
       //  theApplicant.name.fullName = stripString(ocaData.Account__r.name,36) ; // OCA (Business Information) Legal Business Name
         theApplicant.name.nameOnCard = stripString(ocaData.Account__r.name,26); // -"-     
        // theApplicant.type = 'PERSONAL';
  
         theApplicant.name.type = 'PERSONAL';
         theApplicant.name.secondLastName = owner.Contact__r.LastName;
         theApplicant.name.last = owner.Second_Last_Name__c;
         if(owner.Contact__r.Middle_Name__c != null){
        theApplicant.name.middle = owner.Contact__r.Middle_Name__c;
         }
         theApplicant.name.first = owner.Contact__r.firstName;
          theApplicant.name.fullName = (owner.Contact__r.firstName + '*' + 
          ((owner.Contact__r.Middle_name__c != null && owner.Contact__r.Middle_name__c != '') ? owner.Contact__r.Middle_name__c + '*' : '') +
          owner.Contact__r.lastName).replace('  ', ' ');
        }else{
         theApplicant.name.fullName = stripString(ocaData.Account__r.name,36) ; // OCA (Business Information) Legal Business Name
         theApplicant.name.nameOnCard = stripString(ocaData.Account__r.name,26); // -"-       
         theApplicant.name.type = 'BUSINESS';
       //  theApplicant.type = 'BUSINESS';

        }
        theApplicant.type = 'BUSINESS';
        theApplicant.applicantId ='COMPANY';
        theApplicant.relationship = 'BUSINESS';
        theApplicant.emailAddress = ocaData.Business_Contact__r.Email; // OCA (Primary Applicant) Email Address  
        // theApplicant.ssn = '999999999';
        // added by ankita 
        //  if(ocaData.Mexico_Business_type__c ==  false){
        //  if(String.isNotBlank(ocaData.Federal_Tax_ID_Number__c)){
        //     theApplicant.ssn =ocaData.Federal_Tax_ID_Number__c;
        //  } 
        //  }else{
        //     theApplicant.ssn = SSN_StaticValue;
        // } 
        // 
          GC_CA_Web_SC_OCA_ReqWrapper.userinfo userinfo = new GC_CA_Web_SC_OCA_ReqWrapper.userinfo();   
            if(!ocaData.Are_you_oca_owner__c && (GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.recordTypeID) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID))){
                userinfo.userFive = new list<GC_CA_Web_SC_OCA_ReqWrapper.userFive>();   
                
                GC_CA_Web_SC_OCA_ReqWrapper.userFive user5 = new GC_CA_Web_SC_OCA_ReqWrapper.userFive();    
                        user5.code = '01';      
                        user5.value = 'OCA';    
               
                userinfo.userFive.add(user5);   
                theApplicant.userInfo = userinfo;
            }

        if(String.isNotBlank(ocaData.OCA_Locale__c) && ocaData.OCA_Locale__c == 'en_CA' || ocaData.OCA_Locale__c == 'fr_CA' ){
            theApplicant.ssn = SSN_StaticValue;
        }
        else if(ocaData.Mexico_Business_type__c ==  true){
            theApplicant.ssn = SSN_StaticValue;
        }
        else if(ocaData.Business_Type__c == SOLE_PROPRIETORSHIP && owner != null && ocaData.OCA_Locale__c == 'en_US'){
            theApplicant.ssn =stripString(owner.Social_Security_Number__c,9);
        }
        else{
            theApplicant.ssn =stripString(ocaData.Federal_Tax_ID_Number__c,9);
        }
    

        //Fax number
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            
            theApplicant.phoneNumber = new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();
            theApplicant.phoneNumber.fax = ocaData.Business_Fax_Number_PaperApp__c;           
        }
        if(ocaData.Mexico_Business_type__c == true){
        theApplicant.customerAttributes =  new list<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
        List< GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes> cust = new  List<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
        GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust1 =new  GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
        cust1.attributeId = '1';
        cust1.value = String.isBlank(ocaData.Federal_Tax_ID_Number__c) ? 'MISSING' :stripString(ocaData.Federal_Tax_ID_Number__c,9);
        GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust2 = new GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
        cust2.attributeId = '3';
        cust2.value = String.isBlank(ocaData.Fiscal_Code__c) ? 'MISSING' :ocaData.Fiscal_Code__c;
        // OCA MX  US:44476- Passing MX Economic Activity Code (Economic Activity Code is mapped with selected industry value) 
        
        GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust3 = new GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
        cust3.attributeId = '2';
        cust3.value = ocaData.MX_Economic_Activity_Code__c;
        cust.add(cust1);
        cust.add(cust2);
        cust.add(cust3);
        theApplicant.customerAttributes = cust;
        }
        theApplicant.language = getApplicantLanguage();
        reqWrapper.applicant.add(theApplicant); 
        logData('getApplicant','theApplicant',theApplicant);        
    } 
    // private List< GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes> getcustomerAttributes(Online_Credit_Application__c ocaData){
    //   List< GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes> cust = new  List<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
    //   GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust1 = GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
    //   cust1.attributeId = '1';
    //   cust1.value = ocaData.Federal_Tax_ID_Number__c;
    //   GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust2 = GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
    //   cust2.attributeId = '3';
    //   cust2.value = ocaData.Fiscal_Code__c;
    //   cust.add(cust1);
    //   cust.add(cust2);
    //   return cust;
    // }
    private GC_CA_Web_SC_OCA_ReqWrapper.employer getEmployer(){            
        GC_CA_Web_SC_OCA_ReqWrapper.employer theEmployer = new GC_CA_Web_SC_OCA_ReqWrapper.employer();        
        theEmployer.name = stripString(ocaData.Account__r.name,36);
        theEmployer.businessPhone = new GC_CA_Web_SC_OCA_ReqWrapper.businessPhone();
        if(ocaData.Mexico_Business_type__c == true ){
            if( !String.isBlank(ocaData.Business_Contact__r.MobilePhone) ){
                theEmployer.businessPhone.phoneNumber  = ocaData.Business_Contact__r.MobilePhone.replaceAll( '[^0-9]', '' );
            }
            else if( !String.isBlank(ocaData.Business_Contact__r.Phone) ){
                theEmployer.businessPhone.phoneNumber = ocaData.Business_Contact__r.Phone.replaceAll( '[^0-9]', '' );
            }  
        }else{
        theEmployer.businessPhone.phoneNumber =  String.isNotBlank(ocaData.Business_Phone__c) ? ocaData.Business_Phone__c.replaceAll( '[^0-9]', '' ) : '';
        }
         logData('getEmployer','ocaData.Business_Phone__c',ocaData.Business_Phone__c);
        theEmployer.type = 'CURRENT';
        return theEmployer;
    }
    private String addAsterisks(String name){
        List<String> nameList = name.trim().split(' ',3);
        String fullName = nameList.size() == 1 && nameList[0] != '' ? nameList[0] + '*' : String.join(nameList, '*');
        return fullName;
    }
    private void constructPrimaryApplicant(Online_Credit_Application_Owner__c owner){
        
        // Online_Credit_Application_Owner__c owner = owners[0];       
        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        
        theApplicant.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
       if(isPaperAppCatCard()){ 
            theApplicant.address.add(getApplicantAddress(owner));
         }else{ 
              theApplicant.address.add(getHomeAddress());
         }
        
        theApplicant.employer = new List<GC_CA_Web_SC_OCA_ReqWrapper.employer>();
            theApplicant.employer.add(getEmployer());
    
        
        theApplicant.deliveryType = 'NORMAL';
    //    if(owner.Date_of_Birth__c == '--'){
    //     theApplicant.dateOfBirth = null;
    //    }
    //    else{
    //     theApplicant.dateOfBirth = owner.Date_of_Birth__c;
    //    }
    //system.debug('date od birth 837'+owner.Date_of_Birth__c);
    theApplicant.dateOfBirth = owner.Date_of_Birth__c == '--' ? null : owner.Date_of_Birth__c;
    // theApplicant.dateOfBirth = null;
       // theApplicant.dateOfBirth = String.isNotBlank(owner.Date_of_Birth__c) ?owner.Business_Name__c : null;
    //    system.debug('date od birth 833'+theApplicant.dateOfBirth);
    //    theApplicant.dateOfBirth = owner.Date_of_Birth__c; // OCA (Primary Applicant) Date of Birth
        //theApplicant.language = getApplicantLanguage(); // US = English / Canada English = English / Canada French = French
        theApplicant.language = getApplicantLanguage(ocaData.OCA_Locale__c);
        theApplicant.type = 'PRIMARY'; // static
        //theApplicant.ssn = owner.Social_Security_Number__c; // OCA (Primary Applicant) Social Security Number
        if(theApplicant.applicantId == 'COMPANY'|| ocaData.Mexico_Business_type__c == true){
            theApplicant.ssn = SSN_StaticValue;
        }else{
            theApplicant.ssn = stripString(owner.Social_Security_Number__c,9); // OCA (Primary Applicant) Social Security Number
        }
       
        theApplicant.emailAddress = ocaData.Business_Contact__r.Email; // OCA (Primary Applicant) Email Address
        if(String.IsNotBlank(owner.of_Ownership__c) || owner.of_Ownership__c!=null){
            string OwnershipValue= owner.of_Ownership__c.replaceAll('[a-zA-Z%]','');
            theApplicant.ownerPercent = OwnershipValue; // OCA (Primary Applicant) % of Business Ownership
        }else{
            theApplicant.ownerPercent = owner.of_Ownership__c;
        }
        theApplicant.numberOfCards = 1; // static
        //updated by navaneeth US59741
        theApplicant.requestedLimit = ''+getRequestedLimit();//.format();  // OCA (Finance) Credit Amount
        theApplicant.phoneNumber = new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();        
        if(owner.Is_this_a_mobile_phone__c=='Yes'){
            theApplicant.phoneNumber.cell = String.isBlank(ocaData.Business_Contact__r.MobilePhone) ? null :ocaData.Business_Contact__r.MobilePhone.replaceAll( '[^0-9]', '' ); // OCA (Primary Applicant) Phone Number if ‘Is this a Mobile Phone?’ = Yes
        }
        // else if(owner.Is_this_a_mobile_phone__c=='No'){
         theApplicant.phoneNumber.home = String.isBlank(ocaData.Business_Contact__r.Phone) ? null :ocaData.Business_Contact__r.Phone.replaceAll( '[^0-9]', '' );// OCA (Primary Applicant) Phone Number if ‘Is this a Mobile Phone?’ = No
        //theApplicant.phoneNumber.home = '8166654432';
        // }   
        theApplicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
      
            if(ocaData.Mexico_Business_type__c == true ){
           // string middleInitial = getInitial(owner.Contact__r.Middle_name__c);
           //string middleInitial = 'h';
           theApplicant.name.secondLastName = owner.Contact__r.lastName;
              theApplicant.name.last = owner.Second_Last_Name__c;
              if(owner.Contact__r.Middle_name__c != null){
              theApplicant.name.middle =  String.isBlank(owner.Contact__r.Middle_name__c) ? ' ':owner.Contact__r.Middle_name__c;
             }
          }
         else 
          {  
            theApplicant.name.last = owner.Contact__r.lastName;
            if(owner.Contact__r.Middle_name__c != null){
            theApplicant.name.middle = owner.Contact__r.Middle_name__c;
          }
        }
        //else{    
        // theApplicant.name.middle = 'NA';
        // } // OCA (Primary Applicant) Middle Name
       // OCA (Primary Applicant) Last Name
        //theApplicant.name.fullName = (owner.Contact__r.firstName + ' ' + owner.Contact__r.Middle_name__c + ' ' + owner.Contact__r.lastName).replace('  ', ' '); // OCA (Primary Applicant) First Name, Middle Name, Last Name
        if(ocaData.Mexico_Business_type__c == true ){
            //  string middleInitial = getInitial(owner.Contact__r.Middle_name__c);
           //string middleInitial = 'h'; // added for testing need to remove later
  
             theApplicant.name.fullName = (owner.Contact__r.firstName + '*' + 
              ((owner.Contact__r.Middle_name__c != null && owner.Contact__r.Middle_name__c != '') ? owner.Contact__r.Middle_name__c + '*' : '') +
              owner.Contact__r.lastName).replace('  ', ' ');
          

          }else{
        theApplicant.name.fullName = (owner.Contact__r.firstName + '*' + 
                                      (String.isNotBlank(theApplicant.name.middle) ? theApplicant.name.middle + '*' : '')  + 
                                      theApplicant.name.last).replace('  ', ' ');
           } // OCA (Primary Applicant) First Name, Middle Name, Last Name
        theApplicant.name.fullName = stripString(theApplicant.name.fullName,36);
        theApplicant.name.type = 'PERSONAL'; // static
        theApplicant.name.first = owner.Contact__r.firstName; // OCA (Primary Applicant) First Name
        // Added for MX to pass the Intial Values of contact Name
        if(ocaData.Mexico_Business_type__c == true ){
             theApplicant.name.nameOnCard = owner.Contact__r.firstName + ' ' +((owner.Contact__r.Middle_name__c != null && owner.Contact__r.Middle_name__c != '') ? owner.Contact__r.Middle_name__c:'') +' '+ owner.Contact__r.lastName; // OCA (Primary Applicant) First Name and Last Name
             // system.debug('nameOnCard'+theApplicant.name.nameOnCard);
          }else{
        theApplicant.name.nameOnCard = owner.Contact__r.firstName + ' ' + owner.Contact__r.lastName;
           } // OCA (Primary Applicant) First Name and Last Name
        theApplicant.name.nameOnCard = stripString(theApplicant.name.nameOnCard, 26);
        theApplicant.applicantId = 'PRIMARY'; // static
        theApplicant.relationship = 'SELF'; // static
        if(islocales_MX()) 
         {
      //  theApplicant.curf = owner.Social_Security_Number__c;
         theApplicant.numberOfCards = 0;    
         theApplicant.language = SPANISH;
         
         
         

            }
        // Annual Income for primary
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            GC_CA_Web_SC_OCA_ReqWrapper.income theIncome = new GC_CA_Web_SC_OCA_ReqWrapper.Income();
            // theApplicant.income.add(getIncome());
            theIncome.amount = new list<GC_CA_Web_SC_OCA_ReqWrapper.amount>();
            //system.debug('primary am' + getAmountPrimary());  

            theIncome.amount.add(getAmountPrimary());
            theApplicant.income = theIncome;
           // system.debug('primary am' + theApplicant.income); 

            
        }
       // system.debug('userinfo'); 
      GC_CA_Web_SC_OCA_ReqWrapper.userinfo userinfo = new GC_CA_Web_SC_OCA_ReqWrapper.userinfo();   
         if(ocaData.Are_you_oca_owner__c && (GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.recordTypeID) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID))){
            userinfo.userFive = new list<GC_CA_Web_SC_OCA_ReqWrapper.userFive>();   
             
            GC_CA_Web_SC_OCA_ReqWrapper.userFive user5 = new GC_CA_Web_SC_OCA_ReqWrapper.userFive();    
                user5.code = '01';                      
                user5.value = 'OCA';    
            userinfo.userFive.add(user5);   
            if(String.isNotBlank(ocaData.Auto_Decision__c) && String.isNotBlank(ocaData.Conditional_Approval_Accepted__c)){
            userinfo.userOne = new list<GC_CA_Web_SC_OCA_ReqWrapper.userOne>(); 
            GC_CA_Web_SC_OCA_ReqWrapper.userOne user1 = new GC_CA_Web_SC_OCA_ReqWrapper.userOne();  
                user1.code = '01';
                user1.value = ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS && ocaData.Conditional_Approval_Accepted__c == 'Yes'  ? 'Y':'N';
            userinfo.userOne.add(user1);
        }
             theApplicant.userInfo = userinfo;
         }
        
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){  
            
                userinfo.userFive = new list<GC_CA_Web_SC_OCA_ReqWrapper.userFive>();
                GC_CA_Web_SC_OCA_ReqWrapper.userFive user5 = new GC_CA_Web_SC_OCA_ReqWrapper.userFive();
                    user5.value = 'PAPER';  
                    user5.code = '01';  
                userinfo.userFive.add(user5);
             if(String.isNotBlank(ocaData.Auto_Decision__c) && String.isNotBlank(ocaData.Conditional_Approval_Accepted__c)){
                userinfo.userOne = new list<GC_CA_Web_SC_OCA_ReqWrapper.userOne>(); 
                GC_CA_Web_SC_OCA_ReqWrapper.userOne user1 = new GC_CA_Web_SC_OCA_ReqWrapper.userOne();  
                    user1.code = '01';
                    user1.value = ocaData.Auto_Decision__c == APPROVED_WITH_CONDITIONS && ocaData.Conditional_Approval_Accepted__c == 'Yes'  ? 'Y':'N';
                userinfo.userOne.add(user1);
        }
             theApplicant.userInfo = userinfo;
        }
        if(islocales_MX())
        {
            system.debug('1102 at line');
            theApplicant.userInfo = null;   
            theApplicant.customerAttributes =  new list<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
            List< GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes> cust = new  List<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
            GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust1 =new  GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
            cust1.attributeId = '1';
            cust1.value = String.isBlank(ocaData.Federal_Tax_ID_Number__c) ? 'MISSING' :ocaData.Federal_Tax_ID_Number__c;
            cust.add(cust1);
           theApplicant.customerAttributes = cust;
        }
        /*else{
            //system.debug('1105 at line');

        theApplicant.userInfo = userinfo;   
        } **/
        system.debug('1103 at line'+theApplicant.userInfo);

        reqWrapper.applicant.add(theApplicant);     
      //  system.debug('afteruserinfo');
        //reqWrapper.applicant.add(theApplicant);   
        logData('getApplicant','theApplicant',theApplicant);                
    } 
    
    private void constructCoApplicant(){
        //Online_Credit_Application_Owner__c owner: owners
        for(Integer i=1;i<owners.size();i++){
            // if(owners.Co_Applicant_Type__c == 'Individual'){
            reqWrapper.applicant.add(getCoApplicant(owners[i]));
            // }
            
        }
        
    } 
    private void constructOwners(List<Online_Credit_Application_Owner__c> owners){
    //    system.debug('afteruserinfo 1129'+owner);
        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant;
        //Online_Credit_Application_Owner__c owner: owners
        for (Integer i = 0; i < owners.size(); i++) {
            Online_Credit_Application_Owner__c owner = owners[i];
          //  system.debug('getOwners 1142' + owner);
            theApplicant = getOwners(owner, i); // Pass owner object and index i to getOwners method
            reqWrapper.applicant.add(theApplicant);
        }
    
      //system.debug('afteruserinfo 1145'+reqWrapper.applicant);
             }
       // }
    
    
    
    private void constructAuthorizedApplicant(){
        
        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        
        theApplicant.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
        if(!owners.isEmpty()) theApplicant.address.add(getBusinessAddress(owners[0],false));    
        theApplicant.deliveryType= 'NORMAL'; // static
        // theApplicant.language = getApplicantLanguage();
        theApplicant.language = getApplicantLanguage(ocaData.OCA_Locale__c);
        theApplicant.type = 'AUTHORIZEDUSER'; // static
        theApplicant.numberOfCards = 1;  // static
        theApplicant.requestedLimit =  ''+getRequestedLimit();//.format();  // OCA (Finance) Credit Amount //updated by navaneeth US59741
        theApplicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
        theApplicant.name.fullName = String.isBlank(ocaData.Additional_Authorized_User_Name__c) ? ' ':ocaData.Additional_Authorized_User_Name__c; // OCA (Finance) Additional Authorized User Name
        theApplicant.name.fullName = addAsterisks(theApplicant.name.fullName);
        theApplicant.name.fullName = stripString(theApplicant.name.fullName,36);
        theApplicant.name.type = 'PERSONAL'; // static
        theApplicant.name.nameOnCard = String.isBlank(ocaData.Additional_Authorized_User_Name__c) ? ' ':ocaData.Additional_Authorized_User_Name__c; // OCA (Finance) Additional Authorized User Name
        theApplicant.name.nameOnCard = stripString(theApplicant.name.nameOnCard, 26);
        theApplicant.applicantId = 'AUTHORIZEDUSERONE'; // static
        theApplicant.relationship = 'OTHER'; // static
        if(!String.isblank(ocaData.Additional_Authorized_User_Name__c)) // Added by SM 09/13/2021 to not pass value
            reqWrapper.applicant.add(theApplicant); 

    //if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)|| ocaData.Mexico_Business_type__c == true || GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID)){ // commented by AK -  we need Auth user 2 for all rec types

        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant2 = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();

        theApplicant2.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
        if(!owners.isEmpty()) theApplicant2.address.add(getBusinessAddress(owners[0],false));    
        theApplicant2.deliveryType= 'NORMAL'; // static
        // theApplicant.language = getApplicantLanguage();
        theApplicant2.language = getApplicantLanguage(ocaData.OCA_Locale__c);
        theApplicant2.type = 'AUTHORIZEDUSER'; // static
        theApplicant2.numberOfCards = 1;  // static
        theApplicant2.requestedLimit =  ''+getRequestedLimit();//.format();  // OCA (Finance) Credit Amount //updated by navaneeth US59741
        theApplicant2.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
        theApplicant2.name.fullName = String.isBlank(ocaData.Additional_Authorized_User_Name_2__c) ? ' ':ocaData.Additional_Authorized_User_Name_2__c; // OCA (Finance) Additional Authorized User Name
        theApplicant2.name.fullName = addAsterisks(theApplicant2.name.fullName);
        theApplicant2.name.fullName = stripString(theApplicant2.name.fullName,36);
        theApplicant2.name.type = 'PERSONAL'; // static
        theApplicant2.name.nameOnCard = String.isBlank(ocaData.Additional_Authorized_User_Name_2__c) ? ' ':ocaData.Additional_Authorized_User_Name_2__c; // OCA (Finance) Additional Authorized User Name
        theApplicant2.name.nameOnCard = stripString(theApplicant2.name.nameOnCard, 26);
        theApplicant2.applicantId = 'AUTHORIZEDUSERTWO'; // static
        theApplicant2.relationship = 'OTHER'; // static
        if(!String.isblank(ocaData.Additional_Authorized_User_Name_2__c)) // Added by SM 09/13/2021 to not pass value
            reqWrapper.applicant.add(theApplicant2);

            if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)|| ocaData.Mexico_Business_type__c == true){
            GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant3 = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();

            theApplicant3.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
            if(!owners.isEmpty()) theApplicant3.address.add(getBusinessAddress(owners[0],false));    
            theApplicant3.deliveryType= 'NORMAL'; // static
            // theApplicant.language = getApplicantLanguage();
            theApplicant3.language = getApplicantLanguage(ocaData.OCA_Locale__c);
            theApplicant3.type = 'AUTHORIZEDUSER'; // static
            theApplicant3.numberOfCards = 1;  // static
            theApplicant3.requestedLimit = ''+getRequestedLimit();//.format();  // OCA (Finance) Credit Amount //updated by navaneeth US59741
            theApplicant3.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
            theApplicant3.name.fullName = String.isBlank(ocaData.Additional_Authorized_User_Name_3__c) ? ' ':ocaData.Additional_Authorized_User_Name_3__c; // OCA (Finance) Additional Authorized User Name
            theApplicant3.name.fullName = addAsterisks(theApplicant3.name.fullName);
            theApplicant3.name.fullName = stripString(theApplicant3.name.fullName,36);
            theApplicant3.name.type = 'PERSONAL'; // static
            theApplicant3.name.nameOnCard = String.isBlank(ocaData.Additional_Authorized_User_Name_3__c) ? ' ':ocaData.Additional_Authorized_User_Name_3__c; // OCA (Finance) Additional Authorized User Name
            theApplicant3.name.nameOnCard = stripString(theApplicant3.name.nameOnCard, 26);
            theApplicant3.applicantId = 'AUTHORIZEDUSERTHREE'; // static
            theApplicant3.relationship = 'OTHER'; // static
            if(!String.isblank(ocaData.Additional_Authorized_User_Name_3__c)) // Added by SM 09/13/2021 to not pass value
                reqWrapper.applicant.add(theApplicant3);
            }
        //}
    } 

    private static List<Online_Credit_Application_Owner__c> getOwnersByOCAId(String ocaId) {
        List<Online_Credit_Application_Owner__c> allOwners = [
                SELECT Id, Name,Online_Credit_Application__c,Signed_Disclosure__c,Submitter_has_Owner_Information__c, Middle_Name__c, 
                        of_Ownership__c,Second_Last_Name__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,
                        Drivers_Licence_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,
                        Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,National_ID_Passport__c,
                        Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,Related_Party_Type__c,
                        Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,Screening__c,Consumer_Score__c,
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Email,Individual_Tax_Id__c,
                        Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,Consumer_Evidence_of_Bankruptcy__c,Consumer_Total_Revolving_Accounts__c,
                        Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c,Contact__r.MobilePhone, is_Primary__c,Consumer_Suits_Tax_Liens_Judgments__c,Contact__r.MailingAddress,
                       // Encrypted_String__c, 
                        Primary_Applicant_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, User_Locale__c, Contact__r.Mobile_Country_Code__c,
                        Business_Email__c, CS_Relationship_Type__c,Co_Applicant_Type__c,ID_Check_Complete__c,Clear_ID_eID_Number__c,Politically_Exposed__c,First_Name__c,Last_Name__c,Contact__r.Middle_Name__c
                FROM Online_Credit_Application_Owner__c 
                WHERE Online_Credit_Application__c = :ocaId  WITH SYSTEM_MODE
        ];  //60642:Cannot add USER_MODE- RW[2/27/25] 
        return allOwners;
    }
    
    private GC_CA_Web_SC_OCA_ReqWrapper.applicant getCoApplicant(Online_Credit_Application_Owner__c owner){
        
        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        
        theApplicant.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
       
        theApplicant.address.add(getApplicantAddress(owner));
        theApplicant.dateOfBirth = owner.Date_of_Birth__c == '--' ? null : owner.Date_of_Birth__c;
        // theApplicant.language = getApplicantLanguage();
        theApplicant.language = getApplicantLanguage(ocaData.OCA_Locale__c);
        theApplicant.ssn = owner.Social_Security_Number__c;
        theApplicant.emailAddress = owner.Business_Email__c;
        theApplicant.nationality = owner.Nationality__c;
        theApplicant.numberOfCards = 1;  // static
        theApplicant.type = 'COAPPLICANT' ;//owner.Co_Applicant_Type__c.toUpperCase();
      //  system.debug('Coapp SSN 1028 ' +  theApplicant.ssn);
    
        if(theApplicant.phoneNumber == null){
            theApplicant.phoneNumber = new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();
        }  
      
        //system.debug('-->owner mobile=='+owner.Contact__r.MobilePhone);
        if(owner.Is_this_a_mobile_phone__c=='Yes'){            
            String mobilePhone =  owner.Contact__r.MobilePhone;
            if(mobilePhone!=null && String.isNotBlank(mobilePhone)){
                theApplicant.phoneNumber.cell = mobilePhone.replaceAll( '[^0-9]', '' );
            }
        }
        else if(owner.Is_this_a_mobile_phone__c=='No'){
        theApplicant.phoneNumber.home = null;
        }
        if(String.IsNotBlank(owner.of_Ownership__c) || owner.of_Ownership__c!=null){
            string OwnershipValue= owner.of_Ownership__c.replaceAll('[a-zA-Z%]','');
            theApplicant.ownerPercent = OwnershipValue;
        }else{
             theApplicant.ownerPercent = owner.of_Ownership__c;
        }
        theApplicant.requestedLimit = ''+getRequestedLimit();//.format(); //updated by navaneeth US59741
        theApplicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
        if(owner.Co_Applicant_Type__c == 'BUSINESS'){
            theApplicant.name.nameOnCard = (String.isNotBlank(owner.Business_Name__c)) ?owner.Business_Name__c : '';
        }else{
            theApplicant.name.nameOnCard = owner.Contact__r.firstname + ' ' + owner.Contact__r.lastname;
        }
        theApplicant.name.nameOnCard = stripString(theApplicant.name.nameOnCard, 26);
        if(owner.Co_Applicant_Type__c == 'BUSINESS'){
            theApplicant.name.fullName = (String.isNotBlank(owner.Business_Name__c)) ?owner.Business_Name__c : '';
            
        }else{
            theApplicant.name.fullName = (owner.Contact__r.firstname + '*' + 
                                          (String.isNotBlank(owner.Contact__r.Middle_Name__c) ? owner.Contact__r.Middle_Name__c + '*' : '')  + 
                                          owner.Contact__r.lastname).replace('  ', ' ');
            
        }
        theApplicant.name.fullName = stripString(theApplicant.name.fullName,36);
        theApplicant.name.first = owner.Contact__r.firstName;
        theApplicant.name.middle = owner.Contact__r.middle_Name__c;
        theApplicant.name.last = owner.Contact__r.lastName;
        theApplicant.applicantId = 'COAPPLICANT' ;
        theApplicant.relationship='OTHER';
        //constructName(theApplicant);
        logData('getApplicant','theApplicant',theApplicant);
        theApplicant.name.type = 'PERSONAL'; // static
        
        // Annual Income for coapplicant
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            GC_CA_Web_SC_OCA_ReqWrapper.income theIncome = new GC_CA_Web_SC_OCA_ReqWrapper.Income();
            // theApplicant.income.add(getIncome());
            theIncome.amount = new list<GC_CA_Web_SC_OCA_ReqWrapper.amount>();
            //system.debug('coapp am' + getAmountCoapp());  

            theIncome.amount.add(getAmountCoapp());
            theApplicant.income = theIncome;
            //system.debug('coapp income' + theApplicant.income);              
        }

        // Added to send the userfive info to coapp if no primary applicant record is present.
        List<Online_Credit_Application_Owner__c> ocaOwner = getOwnersByOCAId(ocaData.Id);
        //system.debug('ocaowners:' + ocaOwner + 'ocaOwner.size()' + ocaOwner.size());
           
    /*    if (ocaOwner[0].Is_Primary__c == false && ocaOwner.size() > 0) 
        { 
        GC_CA_Web_SC_OCA_ReqWrapper.userinfo userinfo = new GC_CA_Web_SC_OCA_ReqWrapper.userinfo();       
        userinfo.userFive = new list<GC_CA_Web_SC_OCA_ReqWrapper.userFive>();   
        GC_CA_Web_SC_OCA_ReqWrapper.userFive user5 = new GC_CA_Web_SC_OCA_ReqWrapper.userFive();    
        user5.code = '01';  
        if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.recordTypeID) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.recordTypeID)){                    
            user5.value = 'OCA';    
        }   
        userinfo.userFive.add(user5); 
        theApplicant.userInfo = userinfo;
    }          **/
        return theApplicant;
    }

    private GC_CA_Web_SC_OCA_ReqWrapper.applicant getOwners(Online_Credit_Application_Owner__c owner,Integer i){
        GC_CA_Web_SC_OCA_ReqWrapper.applicant theApplicant = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        theApplicant.address = new list<GC_CA_Web_SC_OCA_ReqWrapper.Address>();
        theApplicant.address.add(getApplicantAddress(owner));

        theApplicant.dateOfBirth = owner.Date_of_Birth__c == '--' ? null : owner.Date_of_Birth__c;

        // theApplicant.language = getApplicantLanguage();

        theApplicant.language = getApplicantLanguage(ocaData.OCA_Locale__c);
        theApplicant.ssn = String.isBlank(owner.Social_Security_Number__c) ? null :stripString(owner.Social_Security_Number__c,9);
        theApplicant.emailAddress = owner.Business_Email__c;
        //theApplicant.nationality = owner.Nationality__c;
        theApplicant.nationality = String.isBlank(owner.Nationality__c) ? 'NA':stripString(owner.Nationality__c,2);
       

        theApplicant.type = 'COAPPLICANT';
        if(islocales_MX()){
           // theApplicant.curf = owner.National_ID_Passport__c;
        theApplicant.numberOfCards = 0;  
        theApplicant.customerAttributes =  new list<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
        List< GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes> cust = new  List<GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes>();
        GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes cust1 =new  GC_CA_Web_SC_OCA_ReqWrapper.customerAttributes();
        cust1.attributeId = '1';
        cust1.value = String.isBlank(owner.Individual_Tax_Id__c) ? 'MISSING' :owner.Individual_Tax_Id__c;
        cust.add(cust1);
       theApplicant.customerAttributes = cust;
        }else{
            theApplicant.numberOfCards = 1;  
        }// static
  
            theApplicant.phoneNumber = new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();
            theApplicant.phoneNumber.home = String.isBlank(owner.Contact__r.Phone) ? null :owner.Contact__r.Phone.replaceAll( '[^0-9]', '' );
          //  system.debug('Coapp SSN 1028 ' +  theApplicant.phoneNumber.home);
        
        if(String.IsNotBlank(owner.of_Ownership__c) || owner.of_Ownership__c!=null){
            string OwnershipValue= owner.of_Ownership__c.replaceAll('[a-zA-Z%]','');
            theApplicant.ownerPercent = OwnershipValue;
        }else{
             theApplicant.ownerPercent = owner.of_Ownership__c;
        }
        theApplicant.requestedLimit = ''+getRequestedLimit();//.format(); //updated by navaneeth US59741
        theApplicant.name = new GC_CA_Web_SC_OCA_ReqWrapper.name();
     
       if(ocaData.Mexico_Business_type__c == true ){
        theApplicant.name.secondLastName = owner.Contact__r.lastName;
        theApplicant.name.last = owner.Second_Last_Name__c;
          //  theApplicant.name.middle = middleInitial;
          
            theApplicant.name.nameOnCard = owner.Contact__r.firstname + ' '+((owner.Contact__r.Middle_name__c != null && owner.Contact__r.Middle_name__c != '') ?owner.Contact__r.Middle_name__c + ' ' : '') + owner.Contact__r.lastname;
            system.debug('nameOnCard == '+theApplicant.name.nameOnCard);
        }else{
            theApplicant.name.middle = owner.Contact__r.Middle_name__c;
          if(owner.Co_Applicant_Type__c == 'BUSINESS'){
            theApplicant.name.nameOnCard = (String.isNotBlank(owner.Business_Name__c)) ?owner.Business_Name__c : '';
         }else{
             theApplicant.name.nameOnCard = owner.Contact__r.firstname + ' ' + owner.Contact__r.lastname;
         }
       //  theApplicant.name.secondLastName = owner.Contact__r.lastName;
         theApplicant.name.last = owner.Contact__r.lastName;
      }
        theApplicant.name.nameOnCard = stripString(theApplicant.name.nameOnCard, 26);
        if(ocaData.Mexico_Business_type__c == true ){
            theApplicant.name.fullName = owner.Contact__r.firstname + '*' + 
            ((owner.Contact__r.Middle_name__c != null && owner.Contact__r.Middle_name__c != '') ?owner.Contact__r.Middle_name__c + '*' : '') +
            + owner.Contact__r.lastname;
        }else{
        if(owner.Co_Applicant_Type__c == 'BUSINESS'){
            theApplicant.name.fullName = (String.isNotBlank(owner.Business_Name__c)) ?owner.Business_Name__c : '';
        }else{
            theApplicant.name.fullName = (owner.Contact__r.firstname + '*' + 

                                          (String.isNotBlank(owner.Contact__r.Middle_Name__c) ? owner.Contact__r.Middle_Name__c + '*' : '')  + 

                                          owner.Contact__r.lastname).replace('  ', ' ');
        }
       }
        theApplicant.name.fullName = stripString(theApplicant.name.fullName,36);
        theApplicant.name.first = owner.Contact__r.firstName;
        if(owner.Contact__r.middle_Name__c != null){
            theApplicant.name.middle = owner.Contact__r.middle_Name__c;
        }
       
       // theApplicant.name.last = owner.Contact__r.lastName;
       // system.debug('1404:' + i);
        if(i<1){ 
       //     system.debug('1412:' + i);
              theApplicant.applicantId = 'COAPPLICANT' ;
            //  system.debug('applicantId:' +  theApplicant.applicantId); 
         }else{
           // system.debug('1415:' + i);
        theApplicant.applicantId = 'USER0'+ i;
         }
        theApplicant.relationship='OTHER';
        logData('getApplicant','theApplicant',theApplicant);
        theApplicant.name.type = 'PERSONAL'; // static

        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
            GC_CA_Web_SC_OCA_ReqWrapper.income theIncome = new GC_CA_Web_SC_OCA_ReqWrapper.Income();
            theIncome.amount = new list<GC_CA_Web_SC_OCA_ReqWrapper.amount>();
            theIncome.amount.add(getAmountCoapp());
            theApplicant.income = theIncome;
        }
        return theApplicant;
    }
    private GC_CA_Web_SC_OCA_ReqWrapper.Amount getAmountPrimary(){
        GC_CA_Web_SC_OCA_ReqWrapper.Amount theAmount = new GC_CA_Web_SC_OCA_ReqWrapper.Amount(); 
        for(Online_Credit_Application_Owner__c ocao : owners){
            if(ocao.Is_Primary__c == true){    
                //system.debug('ocao.Annual_Income__c primary' + convertCurrencyToNumber(ocao.Annual_Income__c));
                theAmount.value = ocao.Annual_Income__c == null ? '0' : convertCurrencyToNumber(ocao.Annual_Income__c);
             }
            //  else{     
            //     system.debug('ocao.Annual_Income__c coapp' + ocao.Annual_Income__c);
            //     theAmount.value = ocao.Annual_Income__c == null ? '0' : ocao.Annual_Income__c;
            // }  
            theAmount.frequency = 'ANNUALLY';
        }
        // system.debug('theAmount 982' + theAmount);

        return theAmount;
    }

    private GC_CA_Web_SC_OCA_ReqWrapper.Amount getAmountCoapp(){
        GC_CA_Web_SC_OCA_ReqWrapper.Amount theAmount = new GC_CA_Web_SC_OCA_ReqWrapper.Amount(); 
        for(Online_Credit_Application_Owner__c ocao : owners){
            if(ocao.Is_Primary__c == false){     
                // system.debug('ocao.Annual_Income__c coapp' + ocao.Annual_Income__c);
                theAmount.value = ocao.Annual_Income__c == null ? '0' : ocao.Annual_Income__c;
            }  
            theAmount.frequency = 'ANNUALLY';
        }
        // system.debug('theAmount 996' + theAmount);

        return theAmount;
    }
    
    
    private GC_CA_Web_SC_OCA_ReqWrapper.Address getHomeAddress(){
        
        GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.Address();
        
       
        theAddress.description = 'Home'; // static
       
        
        // theAddress.stateProvince = ocaData.Business_Contact__r.MailingState; // OCA (Primary Applicant) Home Address State        
        theAddress.type = 'PRIMARY'; // static        
        theAddress.overrideAddressValidation = 'true'; // static 
        // Added for MX to split the values of stree address - US: 27143
        if(ocaData.Mexico_Business_type__c == true){
            theAddress.city = String.isBlank(ocaData.Account__r.ShippingCity) ? 'NA': ocaData.Account__r.ShippingCity;
            theAddress.countryCode = String.isBlank(ocaData.Account__r.ShippingCountry) ? 'NA': ocaData.Account__r.ShippingCountry;// OCA (Primary Applicant) Home Address Country
            theAddress.postalCode = String.isBlank(ocaData.Account__r.ShippingPostalCode) ? 'NA': ocaData.Account__r.ShippingPostalCode;// OCA (Primary Applicant) Home Address Postal Code
            theAddress.stateProvince =String.isBlank(ocaData.Account__r.ShippingState) ? 'NA':stripStringStateForMX(ocaData.Account__r.ShippingState,3); 
            if(ocaData.Account__r.ShippingStreet != null && ocaData.Account__r.ShippingStreet !=''){
                List<String> splitValues = ocaData.Account__r.ShippingStreet.split(';');
                //Added by AK US:49243 - Passing external add, internal add along with street add.
                String line1Val =   getLine1Values(ocaData.Account__r.ShippingStreet); //splitValues[0] +' '+ splitValues[1] + ' ' + splitValues[2];
                theAddress.line1= String.isBlank(line1Val) ? 'NA':stripString(line1Val,40);
                theAddress.line4 = getNeighbourhood(ocaData.Account__r.ShippingStreet); //Neighbourhood Value
            }
            }else{
            theAddress.city = String.isBlank(ocaData.Business_Contact__r.MailingCity) ? 'NA': ocaData.Business_Contact__r.MailingCity;
            theAddress.countryCode = String.isBlank(ocaData.Business_Contact__r.MailingCountry) ? 'NA': ocaData.Business_Contact__r.MailingCountry;// OCA (Primary Applicant) Home Address Country
            theAddress.postalCode = String.isBlank(ocaData.Business_Contact__r.MailingPostalCode) ? 'NA': ocaData.Business_Contact__r.MailingPostalCode;// OCA (Primary Applicant) Home Address Postal Code
           theAddress.line1 = String.isBlank(ocaData.Business_Contact__r.MailingStreet) ? 'NA':stripString(ocaData.Business_Contact__r.MailingStreet,40);       
           theAddress.stateProvince = String.isBlank(ocaData.Business_Contact__r.MailingState) ? 'NA':ocaData.Business_Contact__r.MailingState;
          
           }
          System.debug('STate 1131'+theAddress.stateProvince);
          System.debug('line1 1131'+theAddress.line1);
      //  theAddress.line1 = ocaData.Business_Contact__r.MailingStreet; // OCA (Primary Applicant) Home Address Street Address        
        theAddress.addressId = '01'; 
        
        // for(Online_Credit_Application_Owner__c ocao : owners){
        //     if(ocao.Is_Primary__c == true){
        //         theAddress.yearsAtAddress = String.valueOf(ocao.Years_as_Owner_of_the_Business__c); // oca related party (owner) Years_as_Owner_of_the_Business__c
        //     }
        // }    
        return theAddress;
    }
    
    private GC_CA_Web_SC_OCA_ReqWrapper.Address getBusinessAddress(Online_Credit_Application_Owner__c owner, Boolean AddYearAtAdd){
        
        logData('getBusinessAddress','Parameters->owner',owner);
        
        GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.Address();
        theAddress.city= ocaData.Account__r.BillingCity;
        theAddress.countryCode =  ocaData.Account__r.Billing_Country_OCA__c;
        theAddress.postalcode= ocaData.Account__r.BillingPostalCode;
     
        if(islocales_MX()){
            theAddress.stateProvince =String.isBlank(ocaData.Account__r.BillingState) ? 'NA':stripStringStateForMX(ocaData.Account__r.BillingState,3); 
            if(ocaData.Account__r.BillingStreet != null && ocaData.Account__r.BillingStreet !=''){
            List<String> splitValues = ocaData.Account__r.BillingStreet.split(';');
            //Added by AK US:49243 - Passing external add, internal add along with street add.
            String line1Val =   getLine1Values(ocaData.Account__r.BillingStreet); //splitValues[0] +' '+ splitValues[1] + ' ' + splitValues[2];
            theAddress.line1= String.isBlank(line1Val) ? 'NA':stripString(line1Val,40);
            // System.debug('Second Value: ' + theAddress.line1);
            theAddress.line4 = getNeighbourhood(ocaData.Account__r.BillingStreet);
        }
        }  else{
            theAddress.stateProvince = ocaData.Account__r.BillingState;
            //theAddress.line1= ocaData.Account__r.BillingStreet;
             String line1Val =   ocaData.Account__r.BillingStreet;
             theAddress.line1= String.isBlank(line1Val) ? 'NA':stripString(line1Val,40);
        }
        theAddress.addressId='01'; 
        theAddress.contactName = ocaData.Business_Contact__r.firstName + ' ' + ocaData.Business_Contact__r.lastName;
        if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID) ){
            theAddress.yearsAtAddress = ocaData.Years_as_Owner_of_the_Business__c == null ? '99' : String.valueOf(ocaData.Years_as_Owner_of_the_Business__c);
        //   system.debug( 'at 1600'+ theAddress.yearsAtAddress);
        }
       else if(ocaData.Mexico_Business_type__c == true){
            theAddress.yearsAtAddress =  ocaData.Years_of_Experience__c == null ? '99' : String.valueOf(ocaData.Years_of_Experience__c); //static value 
            }else{
            theAddress.yearsAtAddress = '99'; 
            }
        theAddress.type = 'PRIMARY'; 
        theAddress.overrideAddressValidation = 'true';
        theAddress.description = 'Billing';
        
        logData('getBusinessAddress','theAddress',theAddress);
        
        return theAddress ;
    }
    
    
    private GC_CA_Web_SC_OCA_ReqWrapper.Address getApplicantAddress(Online_Credit_Application_Owner__c owner){
        
      //  System.debug('<-><-><-><-><-> inside getApplicantAddress: Parameters->owner' + owner);
        
        GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.address();
        theAddress.city= String.isBlank(owner.Contact__r.MailingCity) ? 'NA': owner.Contact__r.MailingCity;
        theAddress.countryCode= String.isBlank(owner.Contact__r.MailingCountry) ? 'NA': owner.Contact__r.MailingCountry;
        theAddress.postalcode= String.isBlank(owner.Contact__r.MailingPostalCode) ? 'NA': owner.Contact__r.MailingPostalCode;
        theAddress.stateProvince= String.isBlank(owner.Contact__r.MailingState) ? 'NA': owner.Contact__r.MailingState;       
        theAddress.line1= String.isBlank(owner.Contact__r.MailingStreet) ? 'NA':stripString(owner.Contact__r.MailingStreet,40);

        if(islocales_MX())
        {
        theAddress.stateProvince= String.isBlank(owner.Contact__r.MailingState) ? 'NA': stripStringStateForMX(owner.Contact__r.MailingState,3);       
       if(owner.Contact__r.MailingStreet != '' && owner.Contact__r.MailingStreet != null){
        List<String> splitValues = owner.Contact__r.MailingStreet.split(';');
         //System.debug('splitValues 3' + splitValues);
        //Added by AK US:49243 - Passing external add, internal add along with street add.
        String line1Val =   getLine1Values(owner.Contact__r.MailingStreet); //splitValues[0] +' '+ splitValues[1] + ' ' + splitValues[2];
        theAddress.line1= String.isBlank(line1Val) ? 'NA':stripString(line1Val,40);
        theAddress.line4 = getNeighbourhood(owner.Contact__r.MailingStreet); //Neighbourhood Value
       // theAddress.yearsAtAddress = ocaData.Years_of_Experience__c;
         }
        }

        theAddress.addressId= '01';        
        theAddress.description = 'PHYSCL';
        theAddress.type = 'PRIMARY';  // static
        theAddress.overrideAddressValidation = 'true'; // static
        logData('getApplicantAddress','theAddress',theAddress);
        
        return theAddress;
    }

    
    private GC_CA_Web_SC_OCA_ReqWrapper.Address getShippingAddress(Online_Credit_Application_Owner__c owner){
        
      //  System.debug('<-><-><-><-><-> inside getShippingAddress: Parameters->owner' + owner);
        
        GC_CA_Web_SC_OCA_ReqWrapper.Address theAddress = new GC_CA_Web_SC_OCA_ReqWrapper.address();
        theAddress.city= ocaData.Account__r.ShippingCity;
        theAddress.countryCode= ocaData.Account__r.ShippingCountry;
        theAddress.postalcode= ocaData.Account__r.ShippingPostalCode;
        // Added for MX to pass the state with 3 Initials
    if(ocaData.Mexico_Business_type__c == true){
        theAddress.stateProvince= String.isBlank(ocaData.Account__r.ShippingState) ? 'NA': stripStringStateForMX(ocaData.Account__r.ShippingState,3);       
        if(ocaData.Account__r.ShippingStreet != '' && ocaData.Account__r.ShippingStreet != null){
        List<String> splitValues = ocaData.Account__r.ShippingStreet.split(';');
        System.debug('splitValues --'+splitValues);
        //Added by AK US:49243 - Passing external add, internal add along with street add.
        String line1Val =   getLine1Values(ocaData.Account__r.ShippingStreet);//splitValues[0] +' '+ splitValues[1] + ' ' + splitValues[2];
        theAddress.line1 = String.isBlank(line1Val) ? 'NA':stripString(line1Val,40);
        theAddress.line4 = getNeighbourhood(ocaData.Account__r.ShippingStreet); //Neighbourhood Value
        }
        theAddress.yearsAtAddress = null;
        }else{      
    theAddress.line1= stripString(ocaData.Account__r.ShippingStreet,40);
    theAddress.stateProvince= ocaData.Account__r.ShippingState;  
    theAddress.yearsAtAddress = ocaData.Years_of_Experience__c;
    }
       
        theAddress.addressId= '02';        
        theAddress.description = 'PHYSCL';
        theAddress.type = 'SECONDARY';  // static
        theAddress.overrideAddressValidation = 'true'; // static
        logData('getShippingAddress','theAddress',theAddress);
        
        return theAddress;
    }

    public static String getNeighbourhood(String shippingStreet){
        List<String> shippingStreetVal = shippingStreet.split(';');
        String neighbourhoodVal = shippingStreetVal[shippingStreetVal.size() - 1].trim();
        // System.debug('neighbourhoodVal::: ' + neighbourhoodVal);
        return neighbourhoodVal;
    }

    public static String getLine1Values(String shippingStreet){
        List<String> shippingStreetVal = shippingStreet.split(';');
        shippingStreetVal.remove(shippingStreetVal.size() - 1);
        List<String> trimmedValues = new List<String>();
        for (String val : shippingStreetVal) {
            String trimmedVal = val.trim();
            if (trimmedVal != NA) {  // Exclude values with '#NA'
                trimmedValues.add(trimmedVal);
            }       
        }
        String line1Values = String.join(trimmedValues, ' ');
        return line1Values;
    }

    private void fillProviderInformationId1AndBranchCode(GC_CA_Web_SC_OCA_ReqWrapper.account theAccount){
        
        logData('fillProviderInformationId1AndBranchCode','ocaData.Dealer_Name__r.name',ocaData.Dealer_Name__r.name);     
        
        Account[] dealerInfo = [select Id, Name, Provider_ID__c, Dealer_Code_del__c 
                                from Account 
                                where Id =:ocaData.Dealer_Name__c WITH SYSTEM_MODE LIMIT 1]; //60642:Cannot add USER_MODE- RW[2/27/25] 
                                 // It is also used for myCatFinacialSite Guest user, so can not provide profile permissions to guest user
                                // Limit 1];
        if( dealerInfo != null && !dealerInfo.isEmpty()){
            theAccount.branch = '00'+dealerInfo[0].Dealer_Code_del__c;
            theAccount.providerInformation.id1 = dealerInfo[0].Provider_ID__c;
        }
        
        /*  Provider_Branch__c theProviderBranch = [select Provider_ID__c, Branch_Code__c  
from Provider_Branch__c 
where dealer_name__c =:ocaData.Dealer_Name__r.name 
Limit 1];

if( theProviderBranch != null){
theAccount.branch = theProviderBranch.Branch_Code__c;
theAccount.providerInformation.id1 = theProviderBranch.Provider_ID__c;
}*/
    }
    
    public static void logData(String methodName, string vairableName, object variable){
       System.debug('<-><-><-><-><-> inside ==>' + methodName + ' : ' + vairableName + '==>' + variable);
    }
    
    private string getOCACountry(){
        return GC_Utility.getCountry();
    }
    
    //    private string getDateAsYYYYMMDDString(Date theDate){
    //        return theDate.year() + '/' + theDate.month() + '/' + theDate.day();
    //    }
    
    private string getApplicantLanguage(){
        String country = getOCACountry();
        // if(country == COUNTRY_US){
        //     return 'ENGLISH';
        // }
        
        if(islocalen_CA() && islocalen_FR() || ocaData.OCA_Locale__c == FR_CA){
            return 'CANADIANFRENCH';
        }
        
        
        else if(islocalen_CA() && islocalen_EN()){
            return 'ENGLISH';
        }else if(islocales_MX() && islocales_MX())
        {
            return SPANISH;
        }
        // return 'ENGLISH';
        return null;
        
    }
    private string getApplicantLanguage(String locale){
        if(String.isNotBlank(locale) && locale ==FR_CA){
            return CANADIANFRENCH;
        } else  if(String.isNotBlank(locale) && locale == 'es_MX'){
            return SPANISH;
        }
        return null;
    }
    
    public static string stripString(String value, Integer strCount){
        if(String.isNotBlank(value) && value.length() > strCount){
            return value.substring(0,strCount);
        }
        return value;
    }

    // Added the changes for MX to get the State with 3 initials US: 27143.
    public static string stripStringStateForMX(String value, Integer strCount){
        if(String.isNotBlank(value) && value.length() > strCount){
            return value.substring(Math.max(0, value.length() - 3));
        }
        return value;
    }
    //add where condition for tsys integration / return type map of string of list of mdt, order by sequence no asce
    public static Map<String,List<GC_CA_OCA_Callout_Dynamic_Value__mdt>> callDynamicValue(){
        
        Map<String,List<GC_CA_OCA_Callout_Dynamic_Value__mdt>> mapSeqDynamicValues = new Map<String,List<GC_CA_OCA_Callout_Dynamic_Value__mdt>>();
        
        //we can't provide access of metadata fields to the Uers
        for(GC_CA_OCA_Callout_Dynamic_Value__mdt dv : [select Id,Code__c,Object_API__c,Record_Type__c,Salesforce_Field__c,Sequence_Number__c,
                                                       User_Attributes__c,Value__c,Business_References__c,Is_Primary__c,Is_MX__c 
                                                       from GC_CA_OCA_Callout_Dynamic_Value__mdt where GC_OCA_Callout_Mapping__r.developerName = 'TSYS_Callout' WITH SYSTEM_MODE])//60642:Cannot add USER_MODE- RW[2/27/25] 
                                                       {
                                                        //WITH SECURITY_ENFORCED]){ // It is also used for myCatFinacialSite Guest user, so can not provide mdt permissions to guest user
                                                           if(!mapSeqDynamicValues.containsKey(dv.Sequence_Number__c)){
                                                               List<GC_CA_OCA_Callout_Dynamic_Value__mdt> dvList = new List<GC_CA_OCA_Callout_Dynamic_Value__mdt>();
                                                               dvList.add(dv);
                                                               mapSeqDynamicValues.put(dv.Sequence_Number__c, dvList);
                                                              // system.debug('mapSeqDynamicValues 1'+mapSeqDynamicValues);
                                                           }
                                                           else{
                                                               List<GC_CA_OCA_Callout_Dynamic_Value__mdt> dvList = mapSeqDynamicValues.get(dv.Sequence_Number__c);
                                                               dvList.add(dv);
                                                               mapSeqDynamicValues.put(dv.Sequence_Number__c, dvList);
                                                             //  system.debug('mapSeqDynamicValues 2'+mapSeqDynamicValues);
                                                               
                                                           }
                                                       }
        system.debug('mapSeqDynamicValues == '+mapSeqDynamicValues);
        
        
        return mapSeqDynamicValues;        
       
    }
    public static Map<String,Online_Credit_Application_Bank_Reference__c> constructMapBankReftype(List<Online_Credit_Application_Bank_Reference__c> bankReferences){
        Map<String,Online_Credit_Application_Bank_Reference__c> mapBankRefType = new Map<String,Online_Credit_Application_Bank_Reference__c>();
        for(Online_Credit_Application_Bank_Reference__c br : bankReferences){
            mapBankRefType.put(br.Reference_Type__c, br);
        }
        return mapBankRefType;
    }
    
    public static string convertIntToNumber(string sffieldvalue)
    {
        String sfnumber;
        // String sffieldvalue = string.valueOf(ocaData.get(sfField));
        system.debug('sfnumber value 1216==' + sffieldvalue);
        if(!string.isBlank(sffieldvalue) && sffieldvalue.startsWith('-') && Integer.valueOf(sffieldvalue) < 0 ){
            sfnumber = sffieldvalue.replace(sffieldvalue,'0');
        }
       else  if(!string.isBlank(sffieldvalue) && !sffieldvalue.startsWith('-') && sffieldvalue.contains('.')){
        system.debug('1233 line');
      //  string num = string.valueOf(ocaData.get(sffieldvalue));
        sfnumber = string.valueOf(sffieldvalue.split('\\.')[0]);
       } else{
        system.debug('1272 line');
            sfnumber = sffieldvalue;
        }
        system.debug('sfnumber value ==' + sfnumber);
        return sfnumber;
    }   
    
    // added by ashwini to covert currency to number
    public static string convertCurrencyToNumber(string currencyString)
{
    // String currencyString;
    string convertedNumber = string.valueOf(currencyString.replace('$', '').replace(',', '').split('\\.')[0]);
    //System.debug('convertedNumber' + convertedNumber);

    return convertedNumber;

}

// Added method to get the Initial Value US: 27143
public static string getInitial(string value){
   // System.debug('value 1709' + value);
    if(value != '' && value != null){
    String getValue = value;
    String initial = getValue.subString(0,1);
  //  System.debug('initial 1712' + initial);
    return initial;
    }else{
      return '';
     }
 }
 public static String getStreetAddress(List<String> splitValues){
    List<String> subList = new List<String>();
           if(splitValues.size()>= 1 ){
         // Add elements from the second element onwards
           for (Integer i = 1; i < splitValues.size(); i++) {
            if(splitValues[i] != NA)
             subList.add(splitValues[i]);
             }
            }
            String result = String.join(subList, ' ');

   
           System.debug('result = ' + result);
    return result;
 }
 
    // Map of characters to be replaced
  /*  private static final Map<String, String> translationMap = new Map<String, String>{
        'á' => 'a',
        'é' => 'e',
        'í' => 'i',
        'ó' => 'o',
        'ú' => 'u',
        'ü' => 'u',
        'ñ' => 'n'
    };

    // Method to translate a given string
    public static String translate(String input) {
        if (input == null) {
            return null;
        }

        String translatedString = ''; 

        for (Integer i = 0; i < input.length(); i++) {
            String currentChar = input.substring(i, i + 1);
            if (translationMap.containsKey(currentChar)) {
                translatedString += translationMap.get(currentChar);
            } else {
                translatedString += currentChar;
            }
        }

        return translatedString;
    }*/
    public static String formatDate(String inputDate) {
     //   Date dateObj = Date.valueOf(inputDate);
        String formattedDate = inputDate.replace('-', '');
        return formattedDate;
    }

}