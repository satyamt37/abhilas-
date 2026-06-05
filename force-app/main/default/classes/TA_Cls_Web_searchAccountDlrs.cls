/*****************************************************************
* Description : This class is used to handle the rest API Requests from
*               Transactional Mobile App to search for the Prospect Account/Lead
owned by the dealer users.        
******************************************************************/
public with sharing class TA_Cls_Web_searchAccountDlrs {
    
    public static TA_Cls_Web_searchAccounts.Response getDealerUserAccounts(TA_Cls_Web_searchAccounts.Request req) {
        TA_Cls_Web_searchAccounts.Response accResp = new TA_Cls_Web_searchAccounts.Response();
        TA_Cls_Web_searchAccountDlrs.UtilClassRecord privateObj = new TA_Cls_Web_searchAccountDlrs.UtilClassRecord();
        accResp.accounts = new List <TA_Accounts__c> ();
        Id parentDlrAccId = TA_Cls_GenericUtility.getDealerParentAccount();
        
        system.debug(req+'Parent Dealer ID' + parentDlrAccId);
        SET <String> dlrsList = privateObj.getLinkedDealer(parentDlrAccId);
        system.debug('Linked Dealer ID' + dlrsList);
        Boolean isDealerAdmin = false;
        User currentUser = [Select Id, LanguageLocaleKey, Portal_Language__c, contactid from user where Id =: UserInfo.getUserId() limit 1];
        Map <String, String> accountTypeTranslateMap = new Map <String, String> ();
        String userLanguage = currentUser.LanguageLocaleKey;
        if (currentUser.LanguageLocaleKey == 'ja')
            userLanguage = 'ja_JP';
        List <TA_QuoteSetting__c> TA_QuoteSettingList = privateObj.getQS(userLanguage);
        if (TA_QuoteSettingList.size()> 0) {
            TA_QuoteSetting__c TA_QuoteSetting = TA_QuoteSettingList[0];
            List <String> engValueArr = TA_QuoteSetting.Choices__c.split(',');
            for (TA_QuoteTranslation__c accountTypeTranslate: TA_QuoteSetting.QuoteTranslations__r) {
                List <String> translatedList = accountTypeTranslate.Translated_Choices__c.split(',');
                for (Integer ind = 0; ind <translatedList.size(); ind++) {
                    accountTypeTranslateMap.put(engValueArr.get(ind), translatedList.get(ind));
                }
            }
        }
        List <PermissionSetAssignment> ps = [SELECT Id, Assignee.Name, PermissionSet.name FROM PermissionSetAssignment 
                                             where Assignee.id =: userinfo.getuserid() and PermissionSet.name = 'Dealer_Financial_Admin_Permissions' limit 1];
        if (ps != null && ps.size() == 1) {
            isDealerAdmin = true;
        }
        
        Map <String, String> mpAccRtypes = TA_Cls_GenericUtility.getRTypeIdAccounts();
        List <Account> listAccnts = new List <Account> ();
        String masterQuery, subQuery1, subQuery2;
        accResp.size = 0;
        accResp.success = false;
        accResp.message = 'Record retreival failed';
        
        
        
        if( req.searchType.equalsIgnoreCase('Quick') && !String.isBlank(req.searchString)){  
            
            listAccnts = privateObj.searchExistingAccount(req.searchString, parentDlrAccId,dlrsList);
            Map<String,Boolean> mpTm = privateObj.getSearchAccountmap();
            accResp.size = 0;
            if(!listAccnts.isEmpty()){
                accResp.success = true;
                accResp.message = 'Record retreived';
                for(Account ac : listAccnts){
                    TA_Accounts__c acWrpr = new TA_Accounts__c();
                    acWrpr.id__c = ac.id;
                    acWrpr.AccountName__c = ac.Name; 
                    acWrpr.FederationID__c = ac.Federation_Id__c;   
                    string fullAddress = ac.BillingCity+' ' +ac.BillingCountry+' '+ac.BillingPostalCode+' '+ac.BillingState+' '+ac.BillingStreet;
                    acWrpr.Address__c= fullAddress.replace('null','');
                    acWrpr.companyName__c = ac.Name;
                    acWrpr.lastActivityDate__c = String.valueof(ac.lastmodifiedDate);
                    acWrpr.accountType__c = accountTypeTranslateMap.containsKey(ac.recordType.Name) ? accountTypeTranslateMap.get(ac.recordType.Name) : ac.recordType.Name ;//US11446
                    if(ac.CreatedById == UserInfo.getUserid() || mpTm.get(ac.Id)== true)
                        acWrpr.isMyAccount__c = true;
                    else
                        acWrpr.isMyAccount__c = false;
                    accResp.accounts.add(acWrpr);
                }  
                accResp.size = accResp.accounts.size();
                return accResp;
            } 
            else{
                accResp.success = true;
                accResp.message = 'No matching records found'; 
                return accResp;         
            }              
        }
        else if (req.searchType.equalsIgnoreCase('All')) {
            listAccnts = privateObj.fetchAccount(isDealerAdmin,dlrsList);
            system.debug('Size:'+listAccnts.size()+'listAcc:'+listAccnts);
            if (!listAccnts.isEmpty()) {
                for (Account ac: listAccnts) {
                    TA_Accounts__c acWrpr = new TA_Accounts__c();
                    acWrpr.id__c = ac.id;
                    acWrpr.AccountName__c = ac.Name;
                    acWrpr.FederationID__c = ac.Federation_Id__c;
                    acWrpr.accountType__c = accountTypeTranslateMap.containsKey(ac.recordType.Name) ? accountTypeTranslateMap.get(ac.recordType.Name) : ac.recordType.Name; //US11446
                    acWrpr.Address__c = ac.BillingCity + ' ' + ac.BillingCountry + ' ' + ac.BillingPostalCode + ' ' + ac.BillingState + ' ' + ac.BillingStreet;
                    acWrpr.companyName__c = ac.Name;
                    acWrpr.lastActivityDate__c = String.valueof(ac.lastmodifiedDate);
                    acWrpr.isMyAccount__c = true;
                    accResp.accounts.add(acWrpr);
                }
                accResp.success = true;
                accResp.message = 'Record retreived';
                accResp.size = accResp.accounts.size();   
            } else if (listAccnts.isEmpty()) {
                accResp.success = false;
                accResp.message = 'No records found';
                accResp.size = 0;
            }
            
        } 
        else if (req <> null && req.searchType <> null && req.searchType.equalsIgnoreCase('Prospects')) {
            List <Opportunity> listOpporPrspct = new List <Opportunity> ();
            if (!isDealerAdmin) {
                masterQuery = 'SELECT Id from Account WHERE (Ownerid =: uid OR CreatedBYId =: uid) AND recordTypeId =:prospectRT AND id IN:dlrsList WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 50';
                subQuery1 = 'SELECT AccountId FROM opportunity WHERE OwnerId =: uid AND Account.recordTypeId =: prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) AND AccountId NOT IN :accntIdsSet  WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE DESC LIMIT 50';
                subQuery2 = 'SELECT AccountId FROM opportunity WHERE OwnerId =: uid AND Account.recordTypeId =: prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList)  WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE DESC LIMIT 50';
            } else {
                masterQuery = 'SELECT Id from Account WHERE recordTypeId =: prospectRT AND id IN:dlrsList ORDER BY LASTMODIFIEDDATE DESC LIMIT 50';
                subQuery1 = 'SELECT AccountId FROM opportunity WHERE Account.recordTypeId =:prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) AND AccountId NOT IN :accntIdsSet  WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 50';
                subQuery2 = 'SELECT AccountId FROM opportunity WHERE Account.recordTypeId =: prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 50';
            }
            listAccnts = privateObj.fetchProsAccount(isDealerAdmin,dlrsList);
            if (!listAccnts.isEmpty()) {
                for (Account ac: listAccnts) {
                    TA_Accounts__c acWrpr = new TA_Accounts__c();
                    acWrpr.id__c = ac.id;
                    acWrpr.AccountName__c = ac.Name;
                    acWrpr.FederationID__c = ac.Federation_Id__c;
                    acWrpr.Address__c = ac.BillingCity + ' ' + ac.BillingCountry + ' ' + ac.BillingPostalCode + ' ' + ac.BillingState + ' ' + ac.BillingStreet;
                    acWrpr.companyName__c = ac.Name;
                    acWrpr.lastActivityDate__c = String.valueof(ac.lastmodifiedDate);
                    acWrpr.accountType__c = accountTypeTranslateMap.containsKey(ac.recordType.Name) ? accountTypeTranslateMap.get(ac.recordType.Name) : ac.recordType.Name; //US11446
                    acWrpr.isMyAccount__c = false;
                    accResp.accounts.add(acWrpr);
                    accResp.size++;
                }
                accResp.success = true;
                accResp.message = 'Record retreived';
                accResp.size = accResp.accounts.size();   
            } else if (listAccnts.isEmpty()) {
                accResp.success = false;
                accResp.message = 'No records found';
                accResp.size = 0;
            } 
        }
        else if (req <> null && req.searchType <> null && req.searchType.equalsIgnoreCase('Customers')) {
            listAccnts = privateObj.fetchCustomerAccount(isDealerAdmin,dlrsList);
            if (!listAccnts.isEmpty()) {
                accResp.message = 'Record retreived';
                for (Account ac: listAccnts) {
                    TA_Accounts__c acWrpr = new TA_Accounts__c();
                    acWrpr.id__c = ac.id;
                    acWrpr.AccountName__c = ac.Name;
                    acWrpr.companyName__c = ac.Name;
                    acWrpr.lastActivityDate__c = String.valueof(ac.lastmodifiedDate);
                    acWrpr.accountType__c = accountTypeTranslateMap.containsKey(ac.recordType.Name) ? accountTypeTranslateMap.get(ac.recordType.Name) : ac.recordType.Name;
                    acWrpr.isMyAccount__c = false;
                    accResp.accounts.add(acWrpr);
                }
                accResp.success = true;
                accResp.message = 'Record retreived';
                accResp.size = accResp.accounts.size();   
            } else if (listAccnts.isEmpty()) {
                accResp.success = false;
                accResp.message = 'No records found';
                accResp.size = 0;
            } 
            
        }
        return accResp;
    }
    private without sharing class UtilClassRecord {
        Map <String, String> mpAccRtypes = TA_Cls_GenericUtility.getRTypeIdAccounts();
        List <Account> listAccnts = new List <Account> ();
        List <String> recordTypesList = new List <String> { 'Customer_Account_Type','Prospect_Account_Type', 'Unison_Customer_Account_Type'};
            String prospectRT = mpAccRtypes.get('Prospect Account Type');
        String customerRT = mpAccRtypes.get('Customer Account Type');
        String unicustomerRT = mpAccRtypes.get('Unison Customer Account Type');
        String uid = UserInfo.getUserId();
        Map<String,Boolean> mpTm = new Map<String,Boolean>();
        private UtilClassRecord() {}
        
        private List <TA_QuoteSetting__c> getQS(String userLanguage) {
            List <TA_QuoteSetting__c> qs = [SELECT id, Choices__c,(SELECT id, QuoteSetting__c, Translated_Choices__c FROM QuoteTranslations__r)
                                            FROM TA_QuoteSetting__c WHERE Country_Field__r.TA_Locale__c =: userLanguage AND English_Field_Name__c = 'Account Type' LIMIT 1];
            return qs;
        }
        
        private SET <String> getLinkedDealer(Id parentDlrAccId){
            return TA_Cls_GenericUtility.getAllDealerLinkwithMaster(parentDlrAccId);
        }
        
        private List <Account> fetchProsAccount(boolean isDealerAdmin, Set<String> dlrsList){
            SET <String> accntIdsSet = new SET <String> ();
            List <Account> listAcc;
            if (!isDealerAdmin) {
                listAcc = [SELECT Id from Account WHERE (Ownerid =: uid OR CreatedBYId =: uid) AND recordTypeId =:prospectRT AND id IN:dlrsList WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
            }
            else{
                listAcc =[SELECT Id from Account WHERE recordTypeId =: prospectRT AND id IN:dlrsList ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
            }
            
            system.debug('Size:'+listAcc.size()+'listAcc:'+listAcc);
            for (Account acc: listAcc) {
                accntIdsSet.add(acc.id);
            }
            List <Opportunity> listOppor;
            if (!accntIdsSet.isEmpty()) {
                
                if (!isDealerAdmin) {
                    listOppor = [SELECT AccountId FROM opportunity WHERE OwnerId =: uid AND Account.recordTypeId =: prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) AND AccountId NOT IN :accntIdsSet  WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
                }
                else{
                    listOppor =[SELECT AccountId FROM opportunity WHERE Account.recordTypeId =:prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) AND AccountId NOT IN :accntIdsSet  WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
                }
                system.debug('Size:'+listOppor.size()+'listOppor:'+listOppor);
                for (Opportunity opp: listOppor) {
                    accntIdsSet.add(opp.AccountId);
                }
            } else {
                if (!isDealerAdmin) {
                    listOppor = [SELECT AccountId FROM opportunity WHERE OwnerId =: uid AND Account.recordTypeId =: prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList)  WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
                }
                else{
                    listOppor =[SELECT AccountId FROM opportunity WHERE Account.recordTypeId =: prospectRT AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
                }
                system.debug('Size:'+listOppor.size()+'listOppor:'+listOppor);
                for (Opportunity opp: listOppor) {
                    accntIdsSet.add(opp.AccountId);
                }
            }
            system.debug('Size:'+accntIdsSet.size()+'accntIdsSet:'+accntIdsSet);
            return [SELECT Id, Name, Federation_Id__c, BillingAddress, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet, lastmodifiedDate, recordType.Name from Account
                    WHERE ID =:accntIdsSet  WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC
                   ];
        }
        
        
        private List <Account> fetchAccount(boolean isDealerAdmin, Set<String> dlrsList){
            SET <String> accntIdsSet = new SET <String> ();
            List <Account> listAcc;
            if (!isDealerAdmin) {
                listAcc = [SELECT Id from Account WHERE (recordTypeId =:prospectRT OR recordTypeId =:unicustomerRT  OR recordTypeId =: customerRT) AND (Ownerid =: uid OR CreatedBYId =: uid ) AND Dealer_Account__c IN: dlrsList WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
            }
            else{
                listAcc =[SELECT Id from Account WHERE (recordTypeId =:prospectRT OR recordTypeId =:unicustomerRT  OR recordTypeId =: customerRT) AND Dealer_Account__c IN: dlrsList  WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
            }
            system.debug('Size:'+listAcc.size()+'listAcc:'+listAcc);
            for (Account acc: listAcc) {
                accntIdsSet.add(acc.id);
            }
            List <Opportunity> listOppor;
            if (!accntIdsSet.isEmpty()) {
                if (!isDealerAdmin) {
                    listOppor = [SELECT AccountId FROM opportunity WHERE OwnerId =: uid AND Account.recordType.DeveloperName IN:recordTypesList AND  AccountId NOT IN: accntIdsSet AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC limit 200];
                }
                else{
                    listOppor =[SELECT AccountId FROM opportunity WHERE  Account.recordType.DeveloperName IN:recordTypesList AND  AccountId NOT IN: accntIdsSet AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
                }
                system.debug('Size:'+listOppor.size()+'listOppor:'+listOppor);
                for (Opportunity opp: listOppor) {
                    accntIdsSet.add(opp.AccountId);
                }
            } else {
                if (!isDealerAdmin) {
                    listOppor = [SELECT AccountId FROM opportunity WHERE OwnerId =: uid AND Account.recordType.DeveloperName IN:recordTypesList AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList) WITH SECURITY_ENFORCED   ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
                }
                else{
                    listOppor =[SELECT AccountId FROM opportunity WHERE  Account.recordType.DeveloperName IN:recordTypesList AND (Account.Dealer_Account__c IN:dlrsList OR Dealer__c IN :dlrsList)  WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
                }
                system.debug('Size:'+listOppor.size()+'listOppor:'+listOppor);
                for (Opportunity opp: listOppor) {
                    accntIdsSet.add(opp.AccountId);
                }
            }
            system.debug('Size:'+accntIdsSet.size()+'accntIdsSet:'+accntIdsSet);
            return [SELECT Id, Name, Federation_Id__c, BillingAddress, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet, lastmodifiedDate, recordType.Name from Account
                    WHERE ID =:accntIdsSet  WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC];
        }
        
        private List <Account> fetchCustomerAccount(Boolean isDealerAdmin, Set<String> dlrsList){
            SET <String> accntIdsSet = new SET <String> ();
            List <Contract_c__c> listCntrctCust;
            
            if (!isDealerAdmin) {
                listCntrctCust =[SELECT Account__c FROM Contract_c__c WHERE Dealer_Name__c =: uid  AND (Account__r.RecordTypeId =: customerRT OR Account__r.RecordTypeId =: unicustomerRT) WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
                for (Contract_c__c cc: listCntrctCust) {
                    accntIdsSet.add(cc.Account__c);
                }
                listAccnts = [SELECT Id,Name,lastmodifiedDate,recordType.Name from Account WHERE (recordTypeId =: customerRT OR recordTypeId =: unicustomerRT)  AND ID IN: accntIdsSet WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE limit 200];
            } else {
                listCntrctCust = [SELECT Account__c FROM Contract_c__c WHERE Dealer_Name__c IN:dlrsList  AND (Account__r.RecordTypeId =: customerRT OR Account__r.RecordTypeId =: unicustomerRT)  WITH SECURITY_ENFORCED  ORDER BY LASTMODIFIEDDATE DESC LIMIT 200];
                for (Contract_c__c cc: listCntrctCust) {
                    accntIdsSet.add(cc.Account__c);
                }
                listAccnts = [SELECT Id,Name,lastmodifiedDate,recordType.Name from Account WHERE (recordTypeId =: customerRT OR recordTypeId =: unicustomerRT) AND ID IN: accntIdsSet  WITH SECURITY_ENFORCED ORDER BY LASTMODIFIEDDATE limit 200];
            }
             
            system.debug('Size:'+listAccnts.size()+'listAccnts:'+listAccnts);
            return listAccnts;              
        }
        
        
        private List <Account> searchExistingAccount(String searchString, Id parentDlrAccId,Set<String> dlrsList){
            SET<String> tmpSt = new SET<String>();
            Integer LimitCount = Limits.getLimitQueryRows() - Limits.getQueryRows() - 25000;
            list<Contract_c__c> listCntTemp = [SELECT Account__c FROM Contract_c__c WHERE Account__c <> null AND
                                               (Account__r.RecordType.DeveloperName ='Customer_Account_Type' OR Account__r.RecordType.DeveloperName ='Unison_Customer_Account_Type')
                                               AND (Dealer_Name__c <> null AND Dealer_Name__c IN: dlrsList) WITH SECURITY_ENFORCED LIMIT :LimitCount];
            System.debug('listCntTemp:###################'+listCntTemp);
            for(Contract_c__c c : listCntTemp){
                tmpSt.add(c.Account__c); 
            }     
            
            LimitCount = Limits.getLimitQueryRows() - Limits.getQueryRows() - 1000;
            list<Opportunity> listOppTemp = [SELECT Id,AccountId,CreatedById from Opportunity WHERE 
                                             (Account.recordType.DeveloperName ='Prospect_Account_Type' OR Account.recordType.DeveloperName ='Unison_Customer_Account_Type' OR 
                                              Account.recordType.DeveloperName = 'Customer_Account_Type') AND AccountId NOT IN : tmpSt 
                                             AND (Account.Dealer_Account__c = :parentDlrAccId OR Dealer__c = :parentDlrAccId) WITH SECURITY_ENFORCED LIMIT :LimitCount]; //ALM3110 SP
            if(!listOppTemp.isEmpty()){
                for(Opportunity op:listOppTemp){                  
                    tmpSt.add(op.AccountId);
                    if(op.CreatedById == UserInfo.getUserId())
                        mpTm.put(op.AccountId,true);
                    else
                        mpTm.put(op.AccountId,false); 
                }
            }                                             
            listAccnts = [FIND :searchString IN ALL FIELDS RETURNING Account (Id, Name,Federation_Id__c,Customer_Contact_Name__c,
                                                                              Customer_Contact_Phone__c, RecordType.Name,lastmodifiedDate,CreatedById,BillingAddress,BillingCity,BillingCountry,BillingPostalCode,BillingState,BillingStreet WHERE ID IN: tmpSt AND
                                                                              (recordType.DeveloperName = 'Prospect_Account_Type' OR recordType.DeveloperName = 'Customer_Account_Type' OR recordType.DeveloperName = 'Unison_Customer_Account_Type'
                                                                               OR id IN: dlrsList))][0];
            return listAccnts;
        }
        private  Map<String,Boolean> getSearchAccountmap()
        {
            return mpTm;
        }
    }
}