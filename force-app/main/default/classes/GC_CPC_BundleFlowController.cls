public with sharing class GC_CPC_BundleFlowController {
    @AuraEnabled
    public static List<wrapFlowTable> getSubmittedOrdersInfo() {
        String baseURL = Url.getOrgDomainUrl().toExternalForm();
        List<wrapFlowTable> wrapperLst = new List<wrapFlowTable>();
        List<cpc_Order_Temp__c> lstOrders = new List<cpc_Order_Temp__c>();
        lstOrders = [SELECT Id, Name, Program_Name_Formula__c, Listview_Company_Name__c,Program_Number__c, Company_Name__c, Email__c, FORMAT(AmountIssued__c) formatAmount__c, FORMAT(Certificate_Total__c) formatCertificate__c, Order_Status__c, SubmittedDate__c, Owner_FullName__c, CurrencyIsoCode, Branch__c, Master_Order_Number__c,Master_Order__c,Master_Order__r.Master_Order_Number__c, Mobile__c, Model__c, Manager_Approval_Requested__c, Reference__c, 
                     Mobile_Country_Code__c, FORMAT(Split_Party_1_Issued_Amts__c) formatsp1__c , FORMAT(Split_Party_2_Issued_Amts__c) formatsp2__c , Phone_Number__c, Dealer_Sales_Rep__c,Dealer_Eligible_Invoice_Date__c, Dealer_Eligible_Invoice_Number__c, RR_CCID__c 
                    FROM cpc_Order_Temp__c WHERE Manager_Approval_Requested__c = false AND Order_Status__c = 'Submitted' AND Bundled__c = false AND Bundled_Certificates__c = null WITH USER_MODE];
        for (cpc_Order_Temp__c o : lstOrders) {
            o.Branch__c = baseURL + '/lightning/r/cpc_Order_Temp__c/' + o.Id + '/view';
        }
        wrapperLst = splitCreateNumericColumns(lstOrders);
        return wrapperLst;
    }
    
    @AuraEnabled
    public static List<wrapFlowTable> getSubmittedOrdersInfoApprove() {
        String baseURL = Url.getOrgDomainUrl().toExternalForm();
        List<wrapFlowTable> wrapperLst = new List<wrapFlowTable>();
        List<cpc_Order_Temp__c> lstOrders = new List<cpc_Order_Temp__c>();
        lstOrders = [SELECT Id, Name, Program_Name_Formula__c, Listview_Company_Name__c,Program_Number__c, Company_Name__c, Email__c, FORMAT(AmountIssued__c) formatAmount__c, FORMAT(Certificate_Total__c) formatCertificate__c, Order_Status__c, SubmittedDate__c, Owner_FullName__c, CurrencyIsoCode , Manager_Approval_Requested__c, Branch__c, Master_Order_Number__c,Master_Order__c,Master_Order__r.Master_Order_Number__c, Mobile__c, Model__c, Reference__c, 
                    Mobile_Country_Code__c, FORMAT(Split_Party_1_Issued_Amts__c) formatsp1__c , FORMAT(Split_Party_2_Issued_Amts__c) formatsp2__c,
                     Phone_Number__c, Dealer_Sales_Rep__c, Dealer_Eligible_Invoice_Date__c, Dealer_Eligible_Invoice_Number__c, RR_CCID__c 
                     FROM cpc_Order_Temp__c WHERE (Order_Status__c = 'Submitted' AND Bundled__c = true AND Bundled_Certificates__c = null) OR (Order_Status__c = 'Submitted' AND Bundled__c = false) WITH USER_MODE];
        for (cpc_Order_Temp__c o : lstOrders) {
            o.Branch__c = baseURL + '/lightning/r/cpc_Order_Temp__c/' + o.Id + '/view';
        }
        wrapperLst = splitCreateNumericColumns(lstOrders);
        return wrapperLst;
    }
    @AuraEnabled
    public static void approveRejetOrders(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        boolean decision = Boolean.ValueOf(paramMap.get('decision'));
        List<Id> setOrderId = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('setOrderId')),List<Id>.Class);
        List<cpc_Order_Temp__c> lstCPCOrder = [SELECT Id, Name, Certificate_Total__c,Source__c, Company_Name__c, LastModifiedDate, Order_Status__c FROM cpc_Order_Temp__c WHERE Id IN:setOrderId WITH USER_MODE];
        list<cpc_Order_Temp__c> lstupdate = new list<cpc_Order_Temp__c>();
        List<cpc_Certificate_Approval_History__c> lstApprovHistory= new List<cpc_Certificate_Approval_History__c>();
        list<Id> lstOrdEmail = new list<Id>();
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE developerName = 'GC_CPC_ElevatedApprovalTemplate' WITH USER_MODE limit 1];
        list<string> setEmail = new list<string>();
        List<Id> setUsrId = new List<Id>();
        Set<String> sourceSet = new Set<String>();
        for(cpc_Order_Temp__c ord :lstCPCOrder){
            sourceSet.add(ord.Source__c.replace('_CPC','').replace('TSYS_',''));
        }
       Map<String,String> countryToPGMap = new Map<String,String>();
        Map<String,Set<String>> pgToCountryMap = new Map<String,Set<String>>();
        Set<String> groupDeveloperNameSet = new Set<String>();
        Map<String,GC_CPC_Parameter__mdt> countryToMetadata = new Map<String,GC_CPC_Parameter__mdt>();
        for( GC_CPC_Parameter__mdt paramMDT :[SELECT Public_Group__c, Country__c,Order_approval_threshold__c FROM GC_CPC_Parameter__mdt
                                                         WHERE Country__c IN :sourceSet WITH USER_MODE]){
            countryToPGMap.put(paramMDT.Country__c,paramMDT.Public_Group__c);
            if(!pgToCountryMap.containskey(paramMDT.Public_Group__c)){
                pgToCountryMap.put(paramMDT.Public_Group__c,new Set<String>());
            }
            pgToCountryMap.get(paramMDT.Public_Group__c).add(paramMDT.Country__c);
            groupDeveloperNameSet.add(paramMDT.Public_Group__c);
            countryToMetadata.put(paramMDT.Country__c,paramMDT);
        }
        Map<String,List<Id>> groupToUserIdsMap = new Map<String,List<Id>>();
        // for(groupMember gm: [SELECT Id, UserOrGroupId FROM GroupMember WHERE group.DeveloperName = 'GC_CPC_CertificateApprovalManagers' WITH USER_MODE]){
        //     setUsrId.add(gm.UserOrGroupId);
        // }
        for(groupMember gm: [SELECT Id, UserOrGroupId,Group.DeveloperName FROM GroupMember WHERE Group.DeveloperName IN :countryToPGMap.values() WITH USER_MODE]){
            setUsrId.add(gm.UserOrGroupId);
            if(!groupToUserIdsMap.containsKey(gm.Group.DeveloperName)){
                groupToUserIdsMap.put(gm.Group.DeveloperName,new List<String>());
            }
            groupToUserIdsMap.get(gm.Group.DeveloperName).add(gm.UserOrGroupId);
        }
        Map<String,list<string>> sourceToEmailMap = new Map<String,list<string>>();
        for(user usr : [SELECT Id, Email FROM user WHERE Id IN : setUsrId WITH USER_MODE]){
            for(String key :groupToUserIdsMap.keySet()){
                if(groupToUserIdsMap.get(key).contains(usr.Id)){

                    for(String src : pgToCountryMap.get(key)){
                        if(!sourceToEmailMap.containsKey(src)){
                            sourceToEmailMap.put(src, new List<String>());
                        }  
                        sourceToEmailMap.get(src).add(usr.Email);  
                    }
                    
                }
            }
            // setEmail.add(usr.Email);
        }
        // GC_CPC_Parameter__mdt cpcApprovalCMT = [SELECT Id, Manager_Email__c, Order_approval_threshold__c FROM GC_CPC_Parameter__mdt WHERE developerName = 'Approval_parameters' WITH USER_MODE];
        String selectedOption = 'Rejected';
        if(decision == true){
            selectedOption = 'Approved';
        }
        set<Id> managerGroupUsers = new set<Id>();
        managerGroupUsers.addAll(setUsrId);
        //if(userinfo.getUserEmail() == cpcApprovalCMT.Manager_Email__c){
            String loggedInUsrId =userinfo.getUserId();
        // if(managerGroupUsers.contains(userinfo.getUserId())){
        for(cpc_Order_Temp__c ord:lstCPCOrder){
            String src = ord.Source__c.replace('_CPC','').replace('TSYS_','');
            GC_CPC_Parameter__mdt cpcApprovalCMT = countryToMetadata.get(src);
            if(!Test.isRunningTest() && groupToUserIdsMap.get(countryToPGMap.get(src)).contains(loggedInUsrId)){
                cpc_Order_Temp__c CPCOrd = new cpc_Order_Temp__c();
                CPCOrd.Id = ord.Id;
                CPCOrd.Order_Status__c = selectedOption;
                lstupdate.add(CPCOrd);
            }else{
                cpc_Order_Temp__c CPCOrd = new cpc_Order_Temp__c();
                CPCOrd.Id = ord.Id; 
                if(selectedOption == 'Approved'){
                    if(ord.Certificate_Total__c < cpcApprovalCMT.Order_approval_threshold__c){
                        CPCOrd.Order_Status__c = selectedOption;
                    }else{
                        //lstOrdEmail.add(ord.Id);
                        CPCOrd.Manager_Approval_Requested__c = true;
                        Messaging.SingleEmailMessage approvalMail = new Messaging.SingleEmailMessage();
                        String baseURL = URL.getSalesforceBaseUrl().toExternalForm();
                        string certificateTotal = String.valueOf(ord.Certificate_Total__c);
                        string programName = ord.Company_Name__c;
                        String recordUrl = baseURL + '/lightning/r/cpc_Order_Temp__c/'+ord.Id+'/view';
                        String mailSubject =  String.format(System.Label.GC_CPC_OrderSubmitEmailSub, new List<String>{programName});
                        String mailBody = String.format(System.Label.GC_CPC_OrderSubmitEmail, new List<String>{certificateTotal, recordUrl});
                        // approvalMail.setToAddresses(setEmail);
                        approvalMail.setToAddresses(sourceToEmailMap.get(src));
                        approvalMail.setSubject(mailSubject);
                        approvalMail.setHtmlBody(mailBody);
                        mails.add(approvalMail);
                        cpc_Certificate_Approval_History__c approvalRequestHist = new cpc_Certificate_Approval_History__c();
                        approvalRequestHist.Certificate_Approver__c = UserInfo.getUserId();
                        approvalRequestHist.DateTime__c = System.Now();
                        approvalRequestHist.Status__c = ord.Order_Status__c;
                        approvalRequestHist.Certificate_Approval_History__c = ord.Id;
                        approvalRequestHist.Name = 'Manager Approval Request Submitted';
                        approvalRequestHist.Step_Name__c = 'Manager Approval Request Submitted';
                        lstApprovHistory.add(approvalRequestHist);
                    }
                }else{
                    CPCOrd.Order_Status__c = selectedOption;
                }
                lstupdate.add(CPCOrd);
            }
        }

        if(!lstupdate.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, lstupdate);
            update as user  securityDecision.getRecords();
        }
        if(!lstApprovHistory.isEmpty() && Schema.SObjectType.cpc_Certificate_Approval_History__c.isCreateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, lstApprovHistory);
            insert  as user securityDecision.getRecords();
        }
        if(!mails.isEmpty()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(mails);
            if(results[0].success){
            } else {
            }
        }
        
    }
    @AuraEnabled
    public static string getListViewId(){
       String listViewId = [SELECT Id, DeveloperName, SobjectType FROM ListView WHERE SobjectType = 'cpc_Order_Temp__c' AND DeveloperName = 'GC_CPC_Submitted_Orders' WITH USER_MODE][0].Id;
        return listViewId;
    }

    public static List<wrapFlowTable> splitCreateNumericColumns(List<cpc_Order_Temp__c> rawOrderList) {
        List<wrapFlowTable> processedData = new List<wrapFlowTable>();
        String[] holderArrayAmount;
        String[] holderArrayCert;
        String holderAmount = '';
        String holderCert = '';
        String replacement = '';
        String regExp = '[^\\d.-]';
        for (cpc_Order_Temp__c rawOrder : rawOrderList) {
            holderAmount = String.valueOf(rawOrder.get('formatAmount__c'));
            if (!String.isBlank(holderAmount)) {
                holderArrayAmount = holderAmount.split('\\(');
                holderAmount = holderArrayAmount[0];
                holderAmount = holderAmount.replaceAll(regExp, replacement);
                rawOrder.Mobile__c = holderAmount;   
            } else {
                rawOrder.Mobile__c = '0.00';
            }
            holderCert = String.valueOf(rawOrder.get('formatCertificate__c'));
            if (!String.isBlank(holderCert)) {
                holderArrayCert = holderCert.split('\\(');
                holderCert = holderArrayCert[0];
                holderCert = holderCert.replaceAll(regExp, replacement);
                rawOrder.Model__c = holderCert;   
            } else {
              rawOrder.Model__c = '0.00';  
            }
            wrapFlowTable newWrap = new wrapFlowTable(rawOrder);
            processedData.add(newWrap);
        }
        return processedData;
    }

    public class wrapFlowTable {

        @AuraEnabled
        public String id {get; set;}
        @AuraEnabled
        public String orderNumber {get; set;}
        @AuraEnabled
        public String orderName {get; set;}
        @AuraEnabled
        public String orderUrl {get; set;}
        @AuraEnabled
        public String programName {get; set;}
        @AuraEnabled
        public String programNumber {get; set;}
        @AuraEnabled
        public String companyName {get; set;}
        @AuraEnabled
        public String mail {get; set;}
        @AuraEnabled
        public String orderAmount {get; set;}
        @AuraEnabled
        public String certificateTotal {get; set;}
        @AuraEnabled
        public String orderStatus {get; set;}
        @AuraEnabled
        public String submitDate {get; set;}
        @AuraEnabled
        public String submittedBy {get; set;}
        @AuraEnabled
        public Boolean managerApproval {get; set;}
        @AuraEnabled
        public String numericOrderAmount {get; set;}
        @AuraEnabled
        public String numericCertTotal {get; set;}
       
        @AuraEnabled
        public  String sp1IssuedAmt{get;set;} 
        @AuraEnabled
        public  String sp2IssuedAmt{get;set;} 
        @AuraEnabled
        public  String dealerInvoiceDate{get;set;} 
        @AuraEnabled
        public  String dealerInvoiceNumber{get;set;}
        @AuraEnabled
        public  String ccid{get;set;}
        @AuraEnabled
        public  String cellPhone{get;set;}
        
        @AuraEnabled
        public  String dealerSalesRep{get;set;}
       
        public wrapFlowTable(cpc_Order_Temp__c orderRecord) {
            id = (orderRecord.Id != null) ? orderRecord.Id : '';
            orderNumber = (orderRecord.Master_Order_Number__c != null) ? orderRecord.Master_Order_Number__c : '';
            orderName = (orderRecord.Name != null) ? orderRecord.Name : '';
            orderUrl = (orderRecord.Branch__c != null) ? orderRecord.Branch__c : '';
            programName = (orderRecord.Program_Name_Formula__c != null) ? orderRecord.Program_Name_Formula__c : '';
            programNumber = (orderRecord.Program_Number__c != null) ? orderRecord.Program_Number__c : '';
            companyName = (orderRecord.Company_Name__c != null) ? orderRecord.Company_Name__c : '';
            mail = (orderRecord.Email__c != null) ? orderRecord.Email__c : '';
            orderAmount = (String.valueOf(orderRecord.get('formatAmount__c')) != null) ? String.valueOf(orderRecord.get('formatAmount__c')) : '';
            certificateTotal = (String.valueOf(orderRecord.get('formatCertificate__c')) != null) ? String.valueOf(orderRecord.get('formatCertificate__c')) : '';
            orderStatus = (orderRecord.Order_Status__c != null) ? orderRecord.Order_Status__c : '';
            submitDate = (String.valueOf(orderRecord.SubmittedDate__c) != null) ? String.valueOf(orderRecord.SubmittedDate__c) : '';
            submittedBy = (orderRecord.Owner_FullName__c != null) ? orderRecord.Owner_FullName__c : '';
            managerApproval = (orderRecord.Manager_Approval_Requested__c != null) ? orderRecord.Manager_Approval_Requested__c : false;
            numericOrderAmount = (orderRecord.Mobile__c != null) ? orderRecord.Mobile__c : '';
            numericCertTotal = (orderRecord.Model__c != null) ? orderRecord.Model__c : '';

            // sp1IssuedAmt= orderRecord.Split_Party_1_Issued_Amts__c!=null ? String.valueOf(orderRecord.Split_Party_1_Issued_Amts__c): null;
            // sp2IssuedAmt= orderRecord.Split_Party_2_Issued_Amts__c!=null ? String.valueOf(orderRecord.Split_Party_2_Issued_Amts__c): null;
            sp1IssuedAmt = (String.valueOf(orderRecord.get('formatsp1__c')) != null) ? String.valueOf(orderRecord.get('formatsp1__c')) : '';
            sp2IssuedAmt = (String.valueOf(orderRecord.get('formatsp2__c')) != null) ? String.valueOf(orderRecord.get('formatsp2__c')) : '';


            dealerInvoiceDate= orderRecord.Dealer_Eligible_Invoice_Date__c!=null ? String.valueOf(orderRecord.Dealer_Eligible_Invoice_Date__c): null;
            dealerInvoiceNumber= orderRecord.Dealer_Eligible_Invoice_Number__c!=null ? String.valueOf(orderRecord.Dealer_Eligible_Invoice_Number__c): null;
            ccid= orderRecord.RR_CCID__c!=null ? String.valueOf(orderRecord.RR_CCID__c): null;
            cellPhone= orderRecord.Phone_Number__c!=null ? String.valueOf(orderRecord.Phone_Number__c): null;
            dealerSalesRep = (orderRecord.Dealer_Sales_Rep__c != null) ? orderRecord.Dealer_Sales_Rep__c : '';
            if(orderRecord.Mobile_Country_Code__c!=null &&  orderRecord.Phone_Number__c!= null ){
                cellPhone =  orderRecord.Mobile_Country_Code__c+' '+orderRecord.Phone_Number__c;
            }
        }
    }
}