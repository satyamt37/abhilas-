public with sharing class TA_Cls_Web_searchAccounts {
    public class Request {
        public String searchType;
        public String searchString;
        public TA_Accounts__c accDetails;
    }

    public class Response {
        public Boolean success;
        public String message;
        public Integer size;
        public String salesRep;
        public TA_Accounts__c[] accounts;
    }

    /************************************************************
     * Description      : Http Post rest method.
     *                    Returns the relevant Account details
     *                    based on the search filters and searchTypes
     *                    from Transactional Mobile App for a CAT Dealer and
     *                    internal user.         
     ************************************************************/
    public static List <Response> searchAccounts(List <Request> req) {
        Request usrRequest = req[0];
        List <Response> res = new List <Response> ();
        Response resp = new Response();

        if (TA_Cls_GenericUtility.IsCATInternalUser()) {
            resp = getInternalUserAccounts(usrRequest);
        } else if (GC_Utility.isDealerPortalUser()) {
            resp = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(usrRequest);
        }
        res.add(resp);
        return res;
    }


    /************************************************************
     * Description      : Http Post rest method.
     *                    Returns the relevant Account details
     *                    based on the search filters and searchTypes
     *                    from Transactional Mobile App for a CAT Dealer and
     *                    internal user.         
     ************************************************************/
    public static Response getInternalUserAccounts(TA_Cls_Web_searchAccounts.Request req) {
        system.debug('Request ' + req);
        TA_Cls_Web_searchAccounts.UtilClassRecord privateObj = new TA_Cls_Web_searchAccounts.UtilClassRecord();
       
        Response accResp = new Response();
        accResp.accounts = new List <TA_Accounts__c> ();
        String cntry = TA_Cls_GenericUtility.getCountryCode(UserInfo.getLocale());
        Map <String, String> mpAccRtypes = TA_Cls_GenericUtility.getRTypeIdAccounts();
        List <Account> listAccnts = new List <Account> ();
        List <Lead> listLeads = new List <Lead> ();
        
        User currentUser = [Select Id, LanguageLocaleKey, Portal_Language__c, contactid from user where Id =: UserInfo.getUserId() WITH SECURITY_ENFORCED limit 1];
        Map <String, String> accountTypeTranslateMap = new Map <String, String> ();
        String userLanguage = currentUser.LanguageLocaleKey;
        if (currentUser.LanguageLocaleKey == 'ja') {
            userLanguage = 'ja_JP';
        }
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

        if (req.searchType <> null) {
          if(req.searchType.equalsIgnoreCase('Quick')){
              String newSearch ='%'+ String.escapeSingleQuotes(req.searchString)+'%'; 
              listAccnts = privateObj.searchExistingAccount(req.searchString,newSearch,  cntry);
        	  Map<String,Boolean> mpTm = privateObj.getSearchAccountmap();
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
                     acWrpr.accountType__c = accountTypeTranslateMap.containsKey(ac.recordType.Name) ? accountTypeTranslateMap.get(ac.recordType.Name) : ac.recordType.Name ;
                     acWrpr.emailAddr__c = ac.Contact_Email__c;
                     if(ac.OwnerId == UserInfo.getUserid() ||  ac.CreatedById == UserInfo.getUserid() || mpTm.get(ac.Id) == true)
                     acWrpr.isMyAccount__c = true;
                     else
                     acWrpr.isMyAccount__c = false;
                     accResp.accounts.add(acWrpr);
                   }  
                   accResp.size = accResp.accounts.size();
              } 
              else{
                  accResp.success = false;
                  accResp.size = 0;
                  accResp.message = 'No matching records found'; 
              } 
          }
       	  else if (req.searchType.equalsIgnoreCase('All')) {
                listAccnts = privateObj.fetchAllAccount(cntry);
                accResp.size = 0;
                if (!listAccnts.isEmpty()) {
                    Map<String,DateTime> accntIdsSet = privateObj.getAccountLastModifyDateMap();
                    accResp.success = true;
                    accResp.message = 'Record retreived';
                    for (Account ac: listAccnts) {
                        TA_Accounts__c acWrpr = new TA_Accounts__c();
                        acWrpr.id__c = ac.id;
                        if (ac.Customer_Contact_Name__c <> null && ac.Customer_Contact_Name__c.containsWhitespace()) {
                            acWrpr.firstName__c = ac.Customer_Contact_Name__c.split(' ')[0];
                            acWrpr.lastName__c = ac.Customer_Contact_Name__c.split(' ')[1];
                        } else {
                            acWrpr.firstName__c = ac.Customer_Contact_Name__c;
                            acWrpr.lastName__c = ' ';
                        }
                        acWrpr.companyName__c = ac.Name;
                        acWrpr.lastActivityDate__c = String.valueof(accntIdsSet.get(ac.id));
                        acWrpr.isMyAccount__c = true;
                        accResp.accounts.add(acWrpr);
                        accResp.size++;
                    }
                }
               	else if (listAccnts.isEmpty()) {
                    accResp.success = false;
                    accResp.message = 'No Records found';
                }
            }

            //PROSPECT SEARCH
            if (req.searchType.equalsIgnoreCase('Prospects')) {
                listAccnts = privateObj.fetchProspectAccount(cntry);
                accResp.size = 0;
                accResp.success = true;
                if (!listAccnts.isEmpty()) {
                    accResp.success = true;
                    accResp.message = 'Record retreived';
                    for (Account ac: listAccnts) {
                        TA_Accounts__c acWrpr = new TA_Accounts__c();
                        acWrpr.id__c = ac.id;
                        if (ac.Customer_Contact_Name__c <> null && ac.Customer_Contact_Name__c.containsWhitespace()) {
                            acWrpr.firstName__c = ac.Customer_Contact_Name__c.split(' ')[0];
                            acWrpr.lastName__c = ac.Customer_Contact_Name__c.split(' ')[1];
                        } else {
                            acWrpr.firstName__c = ac.Customer_Contact_Name__c;
                            acWrpr.lastName__c = ' ';
                        }
                        acWrpr.Address__c = ac.BillingCity + ' ' + ac.BillingCountry + ' ' + ac.BillingPostalCode + ' ' + ac.BillingState + ' ' + ac.BillingStreet;
                        acWrpr.companyName__c = ac.Name;
                        acWrpr.lastActivityDate__c = String.valueof(ac.lastmodifiedDate);
                        acWrpr.accountType__c = accountTypeTranslateMap.containsKey('Prospect Account Type') ? accountTypeTranslateMap.get('Prospect Account Type') : 'Prospect Account Type';
                        acWrpr.isMyAccount__c = false;
                        accResp.accounts.add(acWrpr);
                        acWrpr.emailAddr__c = ac.Contact_Email__c;
                        accResp.size++;
                    }
                } else if (listAccnts.isEmpty()) {
                    accResp.success = false;
                    accResp.message = 'No Records found';
                }
            }

            //CUSTOMER SEARCH
            if (req.searchType.equalsIgnoreCase('Customers')) {
                listAccnts = privateObj.fetchCustomerAccount(cntry);
                accResp.size = 0;
                if (!listAccnts.isEmpty()) {
                    accResp.success = true;
                    accResp.message = 'Record retreived';
                    for (Account ac: listAccnts) {
                        TA_Accounts__c acWrpr = new TA_Accounts__c();
                        acWrpr.id__c = ac.id;
                        if (ac.Customer_Contact_Name__c <> null && ac.Customer_Contact_Name__c.containsWhitespace()) {
                            acWrpr.firstName__c = ac.Customer_Contact_Name__c.split(' ')[0];
                            acWrpr.lastName__c = ac.Customer_Contact_Name__c.split(' ')[1];
                        } else {
                            acWrpr.firstName__c = ac.Customer_Contact_Name__c;
                            acWrpr.lastName__c = ' ';
                        }
                        acWrpr.Address__c = ac.BillingCity + ' ' + ac.BillingCountry + ' ' + ac.BillingPostalCode + ' ' + ac.BillingState + ' ' + ac.BillingStreet;
                        acWrpr.companyName__c = ac.Name;
                        acWrpr.lastActivityDate__c = String.valueof(ac.lastmodifiedDate);
                        acWrpr.accountType__c = accountTypeTranslateMap.containsKey('Customer Account Type') ? accountTypeTranslateMap.get('Customer Account Type') : 'Customer Account Type';
                        acWrpr.emailAddr__c = ac.Contact_Email__c;
                        acWrpr.isMyAccount__c = false;
                        accResp.accounts.add(acWrpr);
                        accResp.size++;
                    }
                } else if (listAccnts.isEmpty()) {
                    accResp.success = false;
                    accResp.message = 'No Records found';
                }
            } 
            else {
                accResp.success = false;
                accResp.message = 'No matching records found';
                accResp.size = 0;
                return accResp;
            }
        }
        return accResp;
    }
    
    
      private without sharing class UtilClassRecord {
        Map <String, String> mpAccRtypes = TA_Cls_GenericUtility.getRTypeIdAccounts();
        List <Account> listAccnts = new List <Account> ();
  		String uid = UserInfo.getUserId();
        Map<String,Boolean> mpTm = new Map<String,Boolean>();
        Map <String, DateTime> accntIdsSet = new Map <String, DateTime> ();
        private UtilClassRecord() {}
        
        private List <TA_QuoteSetting__c> getQS(String userLanguage) {
            List <TA_QuoteSetting__c> qs = [SELECT id, Choices__c,(SELECT id, QuoteSetting__c, Translated_Choices__c FROM QuoteTranslations__r)
                FROM TA_QuoteSetting__c WHERE Country_Field__r.TA_Locale__c =: userLanguage AND English_Field_Name__c = 'Account Type' LIMIT 1];
            return qs;
        }
        
        private List <Account> fetchAllAccount( String cntry){
                for (Opportunity opp: [SELECT AccountId, LastModifiedDate FROM opportunity WHERE(Account.recordTypeId =: mpAccRtypes.get('Prospect Account Type') 
						OR Account.recordTypeId =: mpAccRtypes.get('Customer Account Type') OR Account.recordTypeId =: mpAccRtypes.get('Unison Customer Account Type'))
                        AND(OwnerId =: UserInfo.getUserid() OR LastModifiedById =: UserInfo.getUserid()) AND
                        LastModifiedDate = LAST_N_DAYS: 60 AND Account.Account_Country__c =: cntry  
                        ORDER BY LASTMODIFIEDDATE DESC LIMIT 50
                    ]) {
                    if (opp <> null && opp.AccountId <> null && accntIdsSet.get(opp.AccountId) == null)
                        accntIdsSet.put(opp.AccountId, opp.LastModifiedDate);
                }
			listAccnts = [SELECT Id, Name, CreatedById, Customer_Contact_Name__c, Contact_Email__c from Account WHERE ID IN: accntIdsSet.keyset() WITH SECURITY_ENFORCED LIMIT 50];
            system.debug('Size:'+listAccnts.size()+'listAccnts:'+listAccnts);
            return listAccnts;
        }
        
         private List <Account> fetchCustomerAccount(String cntry){
			    listAccnts = [SELECT Id, Contact_Email__c, Name, lastmodifiedDate, Customer_Contact_Name__c, Customer_Contact_Phone__c, BillingAddress, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet
                    FROM Account WHERE(recordTypeId =: mpAccRtypes.get('Customer Account Type') OR recordTypeId =: mpAccRtypes.get('Unison Customer Account Type')) AND
                    Account_Country__c =: cntry AND SystemModStamp = LAST_N_DAYS: 30 AND ISDELETED = FALSE WITH SECURITY_ENFORCED
                    ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
              system.debug('Size:'+listAccnts.size()+'listAccnts:'+listAccnts);
			return listAccnts;              
        }
          
         private List <Account> fetchProspectAccount(String cntry){
             listAccnts = [SELECT Id, Name, lastmodifiedDate, Customer_Contact_Name__c, Customer_Contact_Phone__c, BillingAddress, BillingCity, BillingCountry, BillingPostalCode,
                    BillingState, BillingStreet, Contact_Email__c from Account WHERE(recordTypeId =: mpAccRtypes.get('Prospect Account Type')) AND
                    Account_Country__c =: cntry AND ISDELETED = FALSE AND SystemModStamp = LAST_N_DAYS: 30 WITH SECURITY_ENFORCED
                    ORDER BY LASTMODIFIEDDATE DESC LIMIT 50];
               system.debug('Size:'+listAccnts.size()+'listAccnts:'+listAccnts);
			return listAccnts;              
        }

          private List <Account> searchExistingAccount(String searchString, String newSearch,  String cntry){
            listAccnts = [FIND :searchString IN NAME FIELDS RETURNING Account (Id, Name,Federation_Id__c,Contact_Email__c,Customer_Contact_Name__c,Customer_Contact_Phone__c, 
                    RecordType.Name,lastmodifiedDate, OwnerId,CreatedById,BillingAddress,BillingCity,BillingCountry,BillingPostalCode,BillingState,BillingStreet WHERE 
					(recordTypeId =: mpAccRtypes.get('Prospect Account Type') OR recordTypeId =:  mpAccRtypes.get('Customer Account Type') OR 
                    recordTypeId =:  mpAccRtypes.get('Unison Customer Account Type')) AND (Name like :newSearch AND Account_Country__c =: cntry) ORDER By LastModifiedDate DESC)][0];
            system.debug('listaccDetails##############'+listAccnts);
            for(Opportunity op : [SELECT OwnerId,CreatedById,AccountId from Opportunity WHERE AccountId IN : listAccnts 
                                  ORDER BY LastModifiedDate ASC]){
              if(op.CreatedById == UserInfo.getUserid() || op.OwnerId == UserInfo.getUserid()){
               mpTm.put(op.AccountId,true);
              }
            }
            return listAccnts;
    	 }
         private  Map<String,Boolean> getSearchAccountmap()
         {
             return mpTm;
         }
         private  Map<String,DateTime> getAccountLastModifyDateMap()
         {
             return accntIdsSet;
         }
    }
}