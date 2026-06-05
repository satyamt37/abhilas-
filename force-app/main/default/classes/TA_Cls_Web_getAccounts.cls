public with sharing class TA_Cls_Web_getAccounts{  
    
    /* Call the new URL
/services/data/v33.0/actions/custom/apex/TA_Cls_Web_getAccounts
*/
    
    public static List<TA_Cls_Web_getAccounts.Response> getAccountDetails(List<Request> req) {
        Request usrRequest = req[0];          
        List<Response> r = new List<Response>();   
        Response resp= new Response();     
        SET<String> dlrIds = new SET<String>();
        Boolean internalUsr = TA_Cls_GenericUtility.IsCATInternalUser();
        TA_Cls_Web_getAccounts.searchUtility su = new TA_Cls_Web_getAccounts.searchUtility();
        
        if(internalUsr == false){
            String prntId = TA_Cls_GenericUtility.getDealerParentAccount();
            dlrIds = TA_Cls_GenericUtility.getAllDealersIds(prntId);
        }
        String objType;
        try {
            if(usrRequest.AccountId!= null && usrRequest.AccountId !=''){        
                String keyprefix = usrRequest.AccountId.substring(0,3);        
                if(keyprefix == '001'){ //reserved in SFDC for Accounts : 001
                    objType ='Account';
                } 
                else if(keyprefix == '00Q'){ //reserved in SFDC for Lead : 00Q
                    objType = 'Lead';
                }
                else{
                    resp.success= false;
                    resp.message = 'Invalid selected Id'; 
                    return r;    
                }
            }   
            if(objType == 'Account'){  
                List<TA_Quotes__c> closedOpportunitiesList = new List<TA_Quotes__c>();
                List<TA_actQuotes__c> activeOpportunitiesList = new List<TA_actQuotes__c>();  
                //List of Opportunites associated with the accountId passed in the request.   
                //SP ALM3288 added Quote_Number__c
                list<Opportunity> oppor = [SELECT id,Name,Quote_Number__c,AccountId,Account.Name,Account.Customer_Contact_Name__c,Account.Business_Type__c,Account.Doing_Business_As_if_any__c,CreatedById,OwnerId,Shared_With_Dealers__c,Term_in_Months__c,Amount,CS_Transaction_ID__c,Transaction_Status__c,
                                           Account.phone,Account.BillingStreet,Account.BillingState,Account.BillingCity,Account.BillingCountry,Account.BillingPostalCode,
                                           Account.Account_Plan_Last_modified__c, account.Customer_Contact_Phone__c,Dealer__c,Account.Account_Country__c,CloseDate,Account.LastModifiedDate,
                                           Account.Contact_Email__c,Description, StageName,Account.RecordType.Name,CreatedDate,CreatedBy.Name,Account.CreatedById,Account.OwnerId,
                                           (SELECT Id,PricebookEntryId,Product2.Family,ProductCode,Product2.Name,Model__c FROM OpportunityLineItems),(SELECT Quote_Type__c FROM SuperTRUMP_Pricing_Quotes__r where Quote_Type__c = 'Final')  
                                           FROM opportunity WHERE AccountId =: String.escapeSingleQuotes(usrRequest.AccountId) WITH USER_MODE ORDER BY LastModifiedDate DESC];                                
                
                if(!oppor.isEmpty()){ 
                    
                    Set<Id> oppIdset = new Set<id>();
                    
                    for(Opportunity o:  oppor){
                        oppIdset.add(o.id);
                    } 
                    
                    List<IST__SuperTRUMP_Pricing_Quote__c>  pricingquotelist = su.retrievePriceQuotes(oppIdset);
                    
                    Map<String,string> financetypemap = new Map<String,String>();
                    
                    for(IST__SuperTRUMP_Pricing_Quote__c vsupQuote: pricingquotelist){
                        financetypemap.put(vsupQuote.Opportunity__c,vsupQuote.IST__FinanceType__c);
                    }
                    
                    String accCountry  = oppor[0].Account.Account_Country__c;
                    if(accCountry  == null || (accCountry!=null && accCountry.trim() == ''))
                    {
                        Account acc = [SELECT id,Account_Country__c,Business_Type__c,Doing_Business_As_if_any__c FROM account WHERE id = :oppor[0].Account.id WITH USER_MODE];
                        acc.Account_Country__c =  TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry);
                        Database.Update(acc, AccessLevel.USER_MODE);
                        
                    }
                    
                    for(Opportunity o:  oppor){
                        if((internalUsr == false && o.Shared_With_Dealers__c == true && dlrIds.contains(o.Dealer__c)) || internalUsr == true || o.CreatedById == UserInfo.getUserId() || o.OwnerId == UserInfo.getUserId()){  
                            if(o.stageName =='Closed Won' || o.stageName=='Closed Lost' || o.stageName =='Closed - No Sale of Cat Equipment' || 
                               o.stageName=='Dealer Closed' || (o.CloseDate <> null && o.CloseDate <= system.Today())){         
                                   TA_Quotes__c closedoppt = new TA_Quotes__c();       
                                   closedoppt.id__c = o.Id;
                                   closedoppt.QuoteName__c = o.Name;
                                   closedoppt.description__c = o.Description;
                                   closedoppt.Quotestage__c = o.StageName;
                                   closedoppt.Quote_Number__c = o.Quote_Number__c; //ALM3288 SP
                                   closedoppt.createdBy__c = o.createdBy.Name;
                                   closedoppt.createdDate__c = Date.valueof(o.createdDate); 
                                   closedoppt.products__c  = '';
                                   closedoppt.Term_in_Months__c = o.Term_in_Months__c;
                                   closedoppt.Amount__c = o.Amount;
                                   //closedoppt.Competitor_Financial_Product__c = o.Competitor_Financial_Product__c;
                                   closedoppt.Transaction_ID__c = o.CS_Transaction_ID__c;
                                   closedoppt.Transaction_Status__c = o.Transaction_Status__c;
                                   
                                   for(OpportunityLineItem olt : o.OpportunityLineItems){
                                       if(olt.Product2.Name == 'Other Product')
                                           closedoppt.products__c += olt.Model__c+ ',' ;
                                       else            
                                           closedoppt.products__c += olt.Product2.Name+ ',' ;
                                   } 
                                   if(closedoppt.products__c != ''){
                                       closedoppt.products__c = closedoppt.products__c.substring(0,closedoppt.products__c.length()-1);  
                                       
                                       closedoppt.Financial_Product__c = financetypemap.get(o.id);  
                                   }
                                   closedOpportunitiesList.add(closedoppt);
                               }      
                            else {      
                                TA_actQuotes__c activeoppt = new TA_actQuotes__c();
                                system.debug('@@@@@@'+o.Id);
                                activeoppt.actid__c = o.Id ;
                                activeoppt.actQuoteName__c = o.Name;
                                activeoppt.actDescription__c = o.Description;
                                activeoppt.actQuoteStage__c= o.StageName;
                                activeoppt.Quote_Number__c = o.Quote_Number__c; //ALM3288 SP
                                activeoppt.CreatedBy__c = o.createdBy.Name;
                                activeoppt.CreatedDate__c = Date.valueof(o.createdDate);       
                                activeoppt.products__c = '';
                                activeoppt.Term_in_Months__c = o.Term_in_Months__c;
                                activeoppt.Amount__c = o.Amount;
                                activeoppt.Business_Type__c = o.Account.Business_Type__c;
                                activeoppt.Doing_Business_As_if_any__c = o.Account.Doing_Business_As_if_any__c;  
                                
                                string qtType = '';  
                                for(IST__SuperTRUMP_Pricing_Quote__c at : o.SuperTRUMP_Pricing_Quotes__r) {
                                    qtType = at.quote_type__c;       
                                } 
                                activeoppt.Quote_Type__c = qtType ;
                                
                                
                                //activeoppt.Competitor_Financial_Product__c = o.Competitor_Financial_Product__c;
                                activeoppt.Transaction_ID__c = o.CS_Transaction_ID__c;
                                activeoppt.Transaction_Status__c = o.Transaction_Status__c;
                                
                                for(OpportunityLineItem olt : o.OpportunityLineItems){
                                    if(olt.Product2.Name == 'Other Product')
                                        activeoppt.products__c += olt.Model__c+ ',' ;
                                    else            
                                        activeoppt.products__c += olt.Product2.Name+ ',' ;
                                } 
                                if(activeoppt.products__c !=''){
                                    activeoppt.products__c = activeoppt.products__c.substring(0,activeoppt.products__c.length()-1); 
                                    activeoppt.Financial_Product__c = financetypemap.get(o.id);
                                    
                                }
                                activeOpportunitiesList.add(activeoppt);                                   
                            } 
                        }                                            
                    } 
                    //resp object to be sent
                    resp.success = true;      
                    resp.message = 'Retreived account details with quote details';
                    if(oppor[0].Account.CreatedById  == UserInfo.getuserId() || oppor[0].Account.OwnerId == UserInfo.getuserId())
                        resp.isEditable = true;
                    else
                        resp.isEditable = false;
                    resp.Id = oppor[0].AccountId;
                    resp.Company = oppor[0].Account.Name;
                    resp.Phone = oppor[0].Account.Phone;
                    if(oppor[0].account.Customer_Contact_Name__c <> null && oppor[0].account.Customer_Contact_Name__c.containsWhitespace()){
                        resp.firstName = oppor[0].account.Customer_Contact_Name__c.split(' ')[0];
                        resp.lastName = oppor[0].account.Customer_Contact_Name__c.split(' ')[1];
                    }
                    else{
                        resp.firstName = oppor[0].account.Customer_Contact_Name__c;
                        resp.lastName = '';
                    }
                    resp.billingAddress= oppor[0].Account.BillingStreet; 
                    resp.billingState= oppor[0].Account.BillingState; 
                    resp.billingCity = oppor[0].account.BillingCity;
                    resp.Country = oppor[0].Account.BillingCountry;
                    resp.PostalCode = oppor[0].Account.BillingPostalCode;
                    resp.mobilePhone = oppor[0].Account.Customer_Contact_Phone__c;
                    resp.email = oppor[0].Account.Contact_Email__c;
                    resp.AccountType = oppor[0].Account.RecordType.Name;
                    resp.LastActivityDate = oppor[0].Account.LastModifiedDate;
                    resp.closedQuoteList = closedOpportunitiesList;
                    resp.activeQuoteList = activeOpportunitiesList;
                }
                else if(oppor.isEmpty()){            //NO OPPORTUNITIES FOUND FOR THE ACCOUNT
                    List<Account> acc = [SELECT name,Customer_Contact_Name__c,phone, BillingStreet, BillingState, BillingCity, Account_Country__c,
                                         BillingCountry,BillingPostalCode, Contact_Email__c, Customer_Contact_Phone__c, 
                                         Account_Plan_Last_modified__c,RecordType.Name,OwnerId,CreatedById FROM Account 
                                         WHERE Id =: String.escapeSingleQuotes(usrRequest.AccountId) WITH USER_MODE];
                    if(!acc.IsEmpty()){
                        String accCountry  = acc[0].Account_Country__c ;
                        if(accCountry  == null || (accCountry!=null && accCountry.trim() == ''))
                        {
                            acc[0].Account_Country__c =  TA_Cls_GenericUtility.getCountryCode(GC_Utility.currentUserCountry);
                            update acc[0];
                        }                 
                        
                        resp.success = true;
                        resp.message = 'Records retrieved successfully';
                        if(acc[0].CreatedById  == UserInfo.getuserId() || acc[0].OwnerId == UserInfo.getuserId())
                            resp.isEditable = true;
                        else
                            resp.isEditable = false;
                        resp.Company = acc[0].Name;
                        resp.Id = acc[0].id;
                        resp.Phone = acc[0].Phone;
                        resp.AccountType = acc[0].RecordType.Name;
                        if(acc[0].Customer_Contact_Name__c <>null && acc[0].Customer_Contact_Name__c.containsWhitespace()){
                            resp.firstName = acc[0].Customer_Contact_Name__c.split(' ')[0];
                            resp.lastName = acc[0].Customer_Contact_Name__c.split(' ')[1];
                        }
                        else{
                            resp.firstName = acc[0].Customer_Contact_Name__c;
                            resp.lastName = '';
                        }
                        resp.billingAddress= acc[0].BillingStreet;
                        resp.billingState= acc[0].BillingState; 
                        resp.billingCity = acc[0].BillingCity;
                        resp.Country = acc[0].BillingCountry;
                        resp.PostalCode = acc[0].BillingPostalCode;
                        resp.mobilePhone = acc[0].Customer_Contact_Phone__c;
                        resp.email = acc[0].Contact_Email__c;        
                    }else{
                        resp.success = false;
                        resp.message = 'Invalid account Id';        
                    }  
                }
            }
            else if(objType == 'Lead'){
                
                List<Lead> l = [SELECT Id,FirstName,LastName,Email,Company,City,Street,State,Country,MobilePhone,Phone,
                                LastModifiedDate,PostalCode FROM Lead WHERE Id =:String.escapeSingleQuotes(usrRequest.AccountId) WITH USER_MODE];
                if(!l.isEmpty()){   
                    resp.success = true;
                    resp.message = 'Records retrieved successfully';
                    resp.Company = l[0].Company;
                    resp.id = l[0].id;
                    resp.firstName = l[0].firstName;
                    resp.lastName = l[0].lastName;
                    resp.AccountType = 'Lead';
                    resp.billingAddress= l[0].Street; 
                    resp.billingState= l[0].state; 
                    resp.billingCity = l[0].City;
                    resp.Country = l[0].Country;
                    resp.PostalCode = l[0].PostalCode;
                    resp.mobilePhone = l[0].MobilePhone;
                    resp.email = l[0].Email;           
                }
                else{
                    resp.success = false;
                    resp.message = 'Invalid lead Id';   
                }                    
            }
        }
        catch(Exception e){
            resp.success = false;
            resp.message = 'No matching records found.Error: '+e.getMessage();
        }       
        r.add(resp);  
        return r;         
    }
    
    public inherited sharing class Response{
        public boolean success;
        public String message;
        public string id;
        public String Company;
        public String firstName;
        public String lastName;
        public String address;
        public String BillingAddress;
        public String billingCity;
        public String billingState;
        public String Country;
        public String PostalCode;  
        public String AccountType;
        public String phone;
        public String mobilePhone;
        public String email;   
        public Boolean isEditable;
        public DateTime LastActivityDate;
        public List<TA_Quotes__c> closedQuoteList;
        public List<TA_actQuotes__c> activeQuoteList;
    }       
    
    public inherited sharing class Request{
        public String AccountId;              
    }  
    
    /************************************************************
    * @description Private utility class for searching without sharing because SuperTRUMP requires it
    ************************************************************/ 
    private without sharing class searchUtility {
        private List<IST__SuperTRUMP_Pricing_Quote__c> retrievePriceQuotes(Set<Id> oppIdset) {
            List<IST__SuperTRUMP_Pricing_Quote__c> quoteList = [SELECT id,Opportunity__c ,Quote_Type__c,IST__FinanceType__c FROM IST__SuperTRUMP_Pricing_Quote__c WHERE Opportunity__c IN :oppIdset WITH USER_MODE];
            return quoteList;
        }
    }
}