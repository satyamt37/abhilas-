public with sharing class TA_Cls_Web_searchQuotes{
    public class Request{
        public String searchType;
        public String searchString;
        public TA_Quotes__c quoteDetails;   
    }
    
    public class Response{
        public Boolean success;
        public String message;
        public Integer size;
        public String salesRep;
        public List<TA_Quotes__c> closedQuoteList;
        public List<TA_actQuotes__c> activeQuoteList;
    }

    /************************************************************
    * Name             : searchQuotes
    * Description      : Returns the relevant Account details
    *                    based on the search filters and searchTypes
    *                    from Transactional Mobile App for a CAT Dealer and
    *                    internal user.         
    * Input Parameters : Request
    * Return           : Response
    ************************************************************/    
    public static List<Response> searchQuotes(List<Request> req) {
        Request usrRequest = req[0];   
        //system.debug('New usrRequest@@'+usrRequest );
        List<Response> res = new List<Response>();
        Response resp = new Response();
        resp = getUserQuotes(usrRequest); 
        res.add(resp);
        return res; 
    }
        
    
    private static Response getUserQuotes(TA_Cls_Web_searchQuotes.Request req){
        Response quoteResp = new Response(); 
        List<Opportunity> listopportunities = new List<Opportunity>();
        List<Account> listAccnts  = new List<Account>();
        List<TA_Quotes__c> closedOpportunitiesList = new List<TA_Quotes__c>();
        List<TA_actQuotes__c> activeOpportunitiesList = new List<TA_actQuotes__c>(); 
        TA_Cls_Web_searchQuotes.SearchUtility su = new TA_Cls_Web_searchQuotes.SearchUtility();
        Set<Id> accountidset = new Set<Id>();
        String oppQry;
        String usertype = TA_Cls_GenericUtility.getUsertype();
        List<String> pickListValuesList = new List<String>();
        
        
        Id AccountID = [SELECT Contact.Name, Contact.AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1].Contact.AccountId;
        //system.debug('AccountID@@'+ AccountID);
        
        if(AccountID != null) {
            if(usertype == 'AdminUser') { 
				accountidset = su.getListOfAccount(AccountID);
            }
            else if(usertype == 'StandardUser') {
                accountidset.add(AccountID);
            }
        }
        
        Schema.DescribeFieldResult fieldResult = Account.Account_Country__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry pickListVal : ple) {
            pickListValuesList.add(pickListVal.getLabel());
        }
        
        if(req.searchType <> null) {
            if(req.searchType.equalsIgnoreCase('All')) {  
  				Id oppRecType = Schema.SObjectType.Opportunity.getrecordtypeinfosbydevelopername().get('Standard_Opportunity_Record_Type').getRecordTypeId();
                List<Opportunity>  listopportunitiestemp  = su.getListOfOpp(usertype,accountidset,oppRecType);
                //system.debug(accountidset+'usertype::'+ usertype+'oppRecType::'+oppRecType+'size::'+listopportunitiestemp.size());
                 for(Opportunity o:  listopportunitiestemp){
                    listopportunities.add(o);
                 }
                if(!listopportunities.isEmpty()) {
                    String accCountry  = listopportunities[0].Account.Account_Country__c;
                    if(accCountry  == null || (accCountry!=null && accCountry.trim() == ''))
                    {
                        Account acc = [SELECT id, Name, Account_Country__c, Business_Type__c, Doing_Business_As_if_any__c 
                                        FROM account WHERE id = :listopportunities[0].Account.id WITH USER_MODE];  //US_71339 Added User Mode
                        String accCountryChecked = TA_Cls_GenericUtility.getCountryCode(UserInfo.getLocale());
                        if(pickListValuesList.contains(accCountryChecked) && schema.SObjectType.Account.fields.Account_country__c.isUpdateable() &&
                    Schema.sObjectType.Account.isUpdateable()) { //US_71339
                            acc.Account_Country__c = accCountryChecked;
                            update acc;
                        }
                    }
                    
                    quoteResp.success = true;
                    quoteResp.message = 'Record retreived';
                    //system.debug('listopportunities:::'+listopportunities);
                    for(Opportunity o : listopportunities){  
                        if(o.stageName =='Closed Won' || o.stageName=='Closed Lost' || o.stageName =='Closed - No Sale of Cat Equipment' || 
                           o.stageName=='Dealer Closed' || (o.CloseDate <> null && o.CloseDate < system.Today())) {         
                            TA_Quotes__c closedoppt = new TA_Quotes__c();       
                            closedoppt.id__c = o.Id;
                            closedoppt.QuoteName__c = o.Name;
                            closedoppt.Quote_Number__c = o.Quote_Number__c;//ALM3288 SP
                            closedoppt.description__c = o.Description;
                            closedoppt.Quotestage__c = getMessage(o.StageName);
                            closedoppt.customername__c = o.Account.Name;
                            closedoppt.createdBy__c = o.createdBy.Name;
                            closedoppt.createdDate__c = Date.valueof(o.createdDate); 
                            closedoppt.lastActivityDate__c = String.valueof(o.lastModifieddate);
                            closedoppt.products__c  = '';
                            closedoppt.Transaction_ID__c = o.CS_Transaction_ID__c;
                            closedoppt.Transaction_Status__c = getMessage(o.Transaction_Status__c);
                            closedoppt.Amount__c = o.Total_Net_Financed__c;
                            for(OpportunityLineItem olt : o.OpportunityLineItems){
                                if(olt.Product2.Name == 'Other Product')
                                    closedoppt.products__c += olt.Model__c+ ',' ;
                                else            
                                    closedoppt.products__c += olt.Product2.Name+ ',' ;
                            } 
                            if(closedoppt.products__c != ''){
                                closedoppt.products__c = closedoppt.products__c.substring(0,closedoppt.products__c.lastIndexOf(',')-1);    
                            }
                            closedOpportunitiesList.add(closedoppt);
                        } else {      
                            TA_actQuotes__c activeoppt = new TA_actQuotes__c();
                            activeoppt.actQuoteName__c = o.Name;
                            activeoppt.Quote_Number__c = o.Quote_Number__c;//ALm3288 SP
                            activeoppt.actid__c = o.Id ;
                            activeoppt.Account_ID__c = o.AccountId;
                            activeoppt.Company_Name__c = o.Account.Name;
                            activeoppt.actDescription__c = o.Description;
                            activeoppt.actQuoteStage__c=  getMessage(o.StageName);
                            activeoppt.customername__c = o.Account.Name;
                            activeoppt.CreatedBy__c = o.createdBy.Name;
                            activeoppt.CreatedDate__c = Date.valueof(o.createdDate);
                            activeoppt.lastActivityDate__c = String.valueof(o.lastModifieddate);                              
                            activeoppt.products__c = '';
                            activeoppt.Transaction_ID__c = o.CS_Transaction_ID__c;
                            activeoppt.Transaction_Status__c = getMessage(o.Transaction_Status__c);
                            activeoppt.Business_Type__c = o.Account.Business_Type__c;
                            activeoppt.Doing_Business_As_if_any__c = o.Account.Doing_Business_As_if_any__c; 
                            activeoppt.Amount__c = o.Amount;
                            /*string qtType = '';  
                            for(IST__SuperTRUMP_Pricing_Quote__c at : o.SuperTRUMP_Pricing_Quotes__r) {
                                qtType = at.quote_type__c;       
                            } 
                            activeoppt.Quote_Type__c = qtType ;*/
                            for(OpportunityLineItem olt : o.OpportunityLineItems){
                                if(olt.Product2.Name == 'Other Product')
                                    activeoppt.products__c += olt.Model__c+ ',' ;
                                else            
                                    activeoppt.products__c += olt.Product2.Name+ ',' ;
                            } 
                            if(activeoppt.products__c !=''){
                                activeoppt.products__c = activeoppt.products__c.substring(0,activeoppt.products__c.lastIndexOf(',')-1);       
                            }
                            activeOpportunitiesList.add(activeoppt);                                   
                        } 
                    }  
                    quoteResp.closedQuoteList= closedOpportunitiesList;
                    quoteResp.activeQuoteList = activeOpportunitiesList;
                    quoteResp.size = closedOpportunitiesList.size() + activeOpportunitiesList.size();
                    return quoteResp;
                } else {
                    quoteResp.closedQuoteList= null;
                    quoteResp.activeQuoteList = null;
                    quoteResp.success = true;
                    quoteResp.size = 0;
                    quoteResp.message = 'No matching records found'; 
                    return quoteResp;         
                }
            }
        }
        else{
            quoteResp.closedQuoteList= null;
            quoteResp.activeQuoteList = null;
            quoteResp.success = true;
            quoteResp.size = 0;
            quoteResp.message = 'No matching records found'; 
            return quoteResp;         
        }
        return quoteResp;
    }
    
     public static String getMessage(String oppStatus){
        switch on oppStatus {
            when 'Pending' {		 
                return System.Label.MQA_Pending_Status;
            }
            when 'Credit App Initiated' {		 
                return System.Label.MQA_CAI_Status;
            }
            when 'Mobile Quote App'{
                 return System.Label.MQA_Mobile_Quote_App;
            }
            when null {
                return '';
            }
            when else {		   
                return oppStatus;
            }
        }
     }
    
    /************************************************************
    * Description: A private utility class to aid with saving items that are not shared. Otherwise the insert will fail due to lack of access to the dealer's account
    ************************************************************/ 
    private without sharing class SearchUtility {
 
        private  Set<Id>  getListOfAccount(Id AccountID) {
            Set<Id> accountidset = new Set<Id>();
            for(Account vacc: [SELECT Id, ParentId, Name FROM Account WHERE ParentId =:AccountID OR Id =:AccountID WITH SYSTEM_MODE]) { //US_71339 Added SYSTEM Mode
                accountidset.add(vacc.id);
            }
            return accountidset;                                                                        	
        }
        
        private List<Opportunity> getListOfOpp( String usertype,  Set<Id>  accountidset,Id oppRecType) {
            List<Opportunity>  listopportunitiestemp;
            String leadsource = 'Mobile Quote App';
            String userId=  userinfo.getuserid();
            
            if(usertype == 'AdminUser') { 
                listopportunitiestemp = [SELECT id,Name,Amount,Quote_Number__c,Total_Net_Financed__c,AccountId,Account.Name,Account.Customer_Contact_Name__c,Account.Business_Type__c,Account.Doing_Business_As_if_any__c,CS_Transaction_ID__c,Transaction_Status__c,CreatedById,OwnerId,Shared_With_Dealers__c,Account.phone,Account.BillingStreet,Account.BillingState,Account.BillingCity,Account.BillingCountry,Account.BillingPostalCode,Account.Account_Plan_Last_modified__c, account.Customer_Contact_Phone__c,Dealer__c,Account.Account_Country__c,CloseDate, Owner.profile.name ,  Account.Contact_Email__c,Description, StageName,Account.RecordType.Name,lastModifieddate,CreatedDate,CreatedBy.Name,Account.CreatedById,Account.OwnerId,(SELECT Id,PricebookEntryId,Product2.Family,ProductCode,Product2.Name,Model__c FROM OpportunityLineItems),(SELECT Quote_Type__c FROM SuperTRUMP_Pricing_Quotes__r where Quote_Type__c='Final') FROM opportunity Where (  Dealer__c IN: accountidset OR ownerid =: userId or CreatedById =: userId ) and LeadSource=:leadsource and RecordTypeId = :oppRecType WITH SYSTEM_MODE ORDER BY LastModifiedDate DESC limit 5000];//US_71339 Added System Mode
            } else if(usertype == 'StandardUser') {
                listopportunitiestemp = [SELECT id,Name,Amount,Quote_Number__c,Total_Net_Financed__c,AccountId,Account.Name,Account.Customer_Contact_Name__c,Account.Business_Type__c,Account.Doing_Business_As_if_any__c,CS_Transaction_ID__c,Transaction_Status__c,CreatedById,OwnerId,Shared_With_Dealers__c,Account.phone,Account.BillingStreet,Account.BillingState,Account.BillingCity,Account.BillingCountry,Account.BillingPostalCode,Account.Account_Plan_Last_modified__c, account.Customer_Contact_Phone__c,Dealer__c,Account.Account_Country__c,CloseDate, Owner.profile.name ,  Account.Contact_Email__c,Description, StageName,Account.RecordType.Name,lastModifieddate,CreatedDate,CreatedBy.Name,Account.CreatedById,Account.OwnerId,(SELECT Id,PricebookEntryId,Product2.Family,ProductCode,Product2.Name,Model__c FROM OpportunityLineItems),(SELECT Quote_Type__c FROM SuperTRUMP_Pricing_Quotes__r where Quote_Type__c='Final') FROM opportunity Where ( Dealer__c IN: accountidset AND (ownerid =: userId or CreatedById =: userId)) and LeadSource=:leadsource and RecordTypeId = :oppRecType WITH SYSTEM_MODE ORDER BY LastModifiedDate DESC limit 5000];//US_71339 Added System Mode
            } else {
                listopportunitiestemp = [SELECT id,Name,Amount,Quote_Number__c,Total_Net_Financed__c,AccountId,Account.Name,Account.Customer_Contact_Name__c,Account.Business_Type__c,Account.Doing_Business_As_if_any__c,CS_Transaction_ID__c,Transaction_Status__c,CreatedById,OwnerId,Shared_With_Dealers__c,Account.phone,Account.BillingStreet,Account.BillingState,Account.BillingCity,Account.BillingCountry,Account.BillingPostalCode,Account.Account_Plan_Last_modified__c, account.Customer_Contact_Phone__c,Dealer__c,Account.Account_Country__c,CloseDate, Owner.profile.name ,  Account.Contact_Email__c,Description, StageName,Account.RecordType.Name,lastModifieddate,CreatedDate,CreatedBy.Name,Account.CreatedById,Account.OwnerId,(SELECT Id,PricebookEntryId,Product2.Family,ProductCode,Product2.Name,Model__c FROM OpportunityLineItems),(SELECT Quote_Type__c FROM SuperTRUMP_Pricing_Quotes__r where Quote_Type__c='Final') FROM opportunity Where (ownerid =: userId or CreatedById =: userId) and LeadSource=:leadsource and RecordTypeId = :oppRecType WITH SYSTEM_MODE ORDER BY LastModifiedDate DESC limit 5000];//US_71339 Added System Mode
            }
            return listopportunitiestemp;
        }
    }
}