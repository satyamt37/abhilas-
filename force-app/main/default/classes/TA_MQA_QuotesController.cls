public with sharing class TA_MQA_QuotesController {
    
    @AuraEnabled
    public static Response getAccounts(String requestType) {
        TA_Cls_Web_searchAccounts.Request requestObject = new TA_Cls_Web_searchAccounts.Request();
        List<TA_Cls_Web_searchAccounts.Response> responses = new List<TA_Cls_Web_searchAccounts.Response>();
        try{
            requestObject.searchType = (String.isEmpty(requestType) || requestType == 'User') ? 'All' : requestType;
            
            List<TA_Cls_Web_searchAccounts.Request> request = new List<TA_Cls_Web_searchAccounts.Request>();
            request.add(requestObject);
            
            responses = TA_Cls_Web_searchAccounts.searchAccounts(request);
            System.debug('Searched TA Account List Results = ' + JSON.serialize(responses[0]));
            
            
        } catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        return new Response(responses);
    }
    
    @AuraEnabled
    public static Account updateAccountRecord(Account acc){
        if(acc != null){
            try{
                system.debug('acc==>'+acc);
                TA_MQA_QuotesController.UtilClassRecord privateObj = new TA_MQA_QuotesController.UtilClassRecord();
                privateObj.updateAccount(acc);
            }
            catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
            
        }
        return null;
    }
    
    //Userstory12277 SP
    @AuraEnabled
    public static Boolean getCSFunction(String country){
        String countryName = GC_Utility.currentUserCountry;
        TA_MQA_QuotesController.UtilClassRecord privateObj = new TA_MQA_QuotesController.UtilClassRecord();
        List<TA_QuoteSetting__c> countrySettings  = privateObj.getQS(countryName,'CS Function');
        try{
            if(countrySettings !=null && countrySettings.size()==1){
                
                String userType = userinfo.getUserType(); 
                if(userType == 'Standard' && countrySettings[0].Visible_To_Employee__c == true  ){
                    return true;
                }
                else if(userType != 'Standard' && countrySettings[0].Visible_To_Dealer__c == true){
                    return true;
                }
            }
        }
        catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        return false;
    }
    
    @AuraEnabled
    public static Response sendQuoteLetterEmail(string oppId, String language,String primaryEmail, String additonalEmail1, String additonalEmail2, String additonalEmail3, String additonalEmail4){
        //Access check for oppId is done in the SOQL of getOpportunityById method 
        Opportunity opp = getOpportunityById(oppId);
        try{
            opp.Contact_Primary_Email__c=primaryEmail;
            opp.Dealer_Email__c =additonalEmail1;
            opp.Additional_Email1__c=additonalEmail2;
            opp.Additional_Email2__c=additonalEmail3;
            opp.Additional_Email3__c=additonalEmail4;
            
            System.debug('<<<<< This is called - ' + opp);
        }
        catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        
        
        return updateOpportunity(opp, language);
    }
    
    @AuraEnabled
    public static Response searchQuotes(String accountId) {
        String countryName = GC_Utility.currentUserCountry;
        TA_MQA_QuotesController.UtilClassRecord privateObj = new TA_MQA_QuotesController.UtilClassRecord();
        List<TA_QuoteSetting__c> countrySettings  = privateObj.getQS(countryName,'CSHideState');
        
        if(countrySettings !=null && countrySettings.size()==1){
            
        }
        try{
            if(String.isNotEmpty(accountId)) {
                
                list<sobject> accRec = AccessControllUtil.AccessCheck(accountId);
                if (accRec.size() == 0){
                    throw new AuraHandledException('Access denied'); 
                }
                system.debug('not empoty accountId###################'+accRec[0].Id);
                TA_Cls_Web_getAccounts.Request requestObject = new TA_Cls_Web_getAccounts.Request();
                requestObject.AccountId = accRec[0].Id;
                
                List<TA_Cls_Web_getAccounts.Request> request = new List<TA_Cls_Web_getAccounts.Request>();
                request.add(requestObject);
                Response res =  new Response(TA_Cls_Web_getAccounts.getAccountDetails(request));
                res.show_state = !(countrySettings.size() > 0 );
                return res;
            }
            else {
                system.debug('search accountId###################'+accountId);
                
                TA_Cls_Web_searchQuotes.Request requestObject = new TA_Cls_Web_searchQuotes.Request();
                requestObject.searchType = 'All';
                
                List<TA_Cls_Web_searchQuotes.Request> request = new List<TA_Cls_Web_searchQuotes.Request>();
                request.add(requestObject);
                
                Response res =  new Response(TA_Cls_Web_searchQuotes.searchQuotes(request));
                res.show_state = !(countrySettings.size() > 0) ;
                return res;
            }
        }catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static LanguageResponse getPicklistOptions() {
        String countryCode = GC_Utility.currentUserCountry;
        LanguageResponse response = new LanguageResponse();
        List<GC_Utility.PicklistOption> optionsList = new List<GC_Utility.PicklistOption>();
        
        // map language codes to full readable names
        Map<String, TA_LanguageCode__c> lc = TA_LanguageCode__c.getAll();
        Map<String,String> languageByCode = new Map<String,String>();
        for(String key : lc.keySet()){
            languageByCode.put(key, lc.get(key).Language__c);
        }
        
        TA_MQA_QuotesController.UtilClassRecord privateObj = new TA_MQA_QuotesController.UtilClassRecord();
        try{
            List<TA_QuoteSetting__c> qs = privateObj.getQS(countryCode,'AllowableLanguage');
            system.debug('qs------------->'+qs);
            
            // get the default language, and the allowed languages from the quote setting
            if(!qs.isEmpty() && qs.size() > 0){
                response.defaultLangauge = qs[0].Default_Value__c;
                
                List<String> languages = new List<String>();
                if (String.isNotBlank(qs[0].TA_Allowed_Languages__c)) {
                    languages = qs[0].TA_Allowed_Languages__c.split(';');
                }
                
                for (String lang : languages) {
                    if (languageByCode.containsKey(lang)) {
                        optionsList.add(new GC_Utility.PicklistOption(lang, languageByCode.get(lang)));
                    }
                }
            }
            else{
                // if no quote setting found, set the default language to en_US and set all languages found in TA_LanguageCode__c
                // in the language picklist
                response.defaultLangauge = 'en_US';
                
                for(String key : lc.keySet()){
                    if(lc.get(key).Language__c.length()>2){
                        optionsList.add(new GC_Utility.PicklistOption(lc.get(key).Language__c ,key));
                    }
                }
            }
        }catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        
        response.langOptions = optionsList;
        
        return response;
    }
    
    @AuraEnabled
    public static Opportunity getOpportunityById(String theId){
        if(String.isNotBlank(theId)){
            try{
                List<Opportunity> opportunities = [
                    SELECT Id, Contact_Primary_Email__c, Dealer_Email__c,
                    Additional_Email1__c, Additional_Email2__c, Additional_Email3__c,
                    Send_Email__c, Send_Final_Quote_Email__c,
                    AccountId, Account.Name, Account.Customer_Contact_Name__c
                    FROM Opportunity
                    WHERE Id =:String.escapeSingleQuotes(theId)
                    WITH USER_MODE
                ];
                if(!opportunities.isEmpty()){
                    return opportunities[0];
                }
            }catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        return null;
    }
    
    //US12852 by SP
    @AuraEnabled
    public static string viewQuoteLetter(Id oppId, String language){
        
        list<sobject> oppRec = AccessControllUtil.AccessCheck(oppId);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        string pdfurl = '';
        Language = Userinfo.getLocale();
        MQA_QApp_QuoteLetter qlObj = new MQA_QApp_QuoteLetter();
        TA_MQA_SendQuoteEmailHandler.EmailSendResponse finalStr = qlObj.generatePDF(oppId+'', language ,'test@gmail.com');//UserInfo.getUserEmail());
        system.debug('finalStr --> ' + finalStr);
        //notes & attachment 
        if(finalStr.success)
        {
            try{
                Attachment attachment ;
                Blob data = EncodingUtil.base64Decode(finalstr.message);
                string fileName = 'QuoteLetter.pdf'; 
                List<Attachment> acc= [select id from Attachment where ParentId =: oppRec[0].Id and Name =: fileName WITH USER_MODE];
                if(!acc.isEmpty())
                {
                    attachment = acc[0];
                    attachment.Body = data;
                    attachment.ContentType = 'application/pdf';
                    attachment.IsPrivate = false;
                    if(Schema.sObjectType.Attachment.isUpdateable()) 
                        Database.upsert(attachment, AccessLevel.User_mode);
                }
                else
                {
                    attachment = new Attachment();
                    attachment.Body = data;
                    attachment.Name = fileName; 
                    attachment.ContentType = 'application/pdf';
                    attachment.IsPrivate = false;
                    attachment.ParentId = oppId;
                    if(Schema.sObjectType.Attachment.isCreateable()) 
                        Database.insert(attachment, AccessLevel.User_mode);
                    
                }
                //string base =   Network.getLoginUrl(Network.getNetworkId());
                //base = base.replace('/GC_Login', '');
                string base =   site.getPathPrefix();
                base = base.replace('/s', '');
                pdfurl =  base + '/servlet/servlet.FileDownload?file='+ attachment.id + '&type=pdf';
                //pdfurl =  attachment.id ;
                return pdfurl;
            }
            catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
        }
        return null;
    }
    
    @AuraEnabled
    public static Response updateOpportunity(Opportunity opp, String language){
        //Access check for opp is done in the calling/parent method sendQuoteLetterEmail in the same class
        TA_Cls_Web_EmailQuote.WebMailRequest req = new TA_Cls_Web_EmailQuote.WebMailRequest();
        Response resp;
        try{
            list<sobject> oppRec = AccessControllUtil.AccessCheck(opp.Id);
            if (oppRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
            req.oppId = oppRec[0].Id;
            req.customerEmail = opp.Contact_Primary_Email__c;
            req.dealerEmail = opp.Dealer_Email__c;
            req.email1 = opp.Additional_Email1__c; 
            req.email2 = opp.Additional_Email2__c;
            req.email3 = opp.Additional_Email3__c;
            req.sendEmail = false;// This will allow classic to send email
            req.quoteLanguage = language;
            List<TA_Cls_Web_EmailQuote.Response> responses = TA_Cls_Web_EmailQuote.sendMailEDocs(new List<TA_Cls_Web_EmailQuote.WebMailRequest>{req});
            //To avoid to add @AuraEnabled in a CAT TA class
            resp = new Response();
            resp.success = responses[0].success;
            resp.message = responses[0].message;
        }catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        return resp;
    }
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse sendEmailPricingQuote(Opportunity opp, List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotes){
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        
        list<sobject> oppRec = AccessControllUtil.AccessCheck(opp.Id);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        TA_Cls_Web_SelectedQuoteEmail.WebMailRequest sendRequest = new TA_Cls_Web_SelectedQuoteEmail.WebMailRequest();
        try{
            sendRequest.oppId = opp.Id;
            sendRequest.customerEmail = opp.Contact_Primary_Email__c;
            sendRequest.sendEmail= true;
            sendRequest.supertrmpIds = new List<String>();
            
            /*TA_Cls_Web_ClearSelectedQuoteEmail.WebMailRequest clearRequest = new TA_Cls_Web_ClearSelectedQuoteEmail.WebMailRequest();
clearRequest.supertrmpIds = new List<String>();

for(IST__SuperTRUMP_Pricing_Quote__c pq : pricingQuotes){
sendRequest.supertrmpIds.add(pq.id);
clearRequest.supertrmpIds.add(pq.id);
} */
            
            // send the stuff
            List<TA_Cls_Web_SelectedQuoteEmail.Response> sendResponses = TA_Cls_Web_SelectedQuoteEmail.sendMail(new List<TA_Cls_Web_SelectedQuoteEmail.WebMailRequest>{sendRequest});
            if(sendResponses != null && sendResponses.size() > 0){
                response.isSuccess = sendResponses[0].success;
                response.message = sendResponses[0].message;
            }
            
            // clear the stuff
            if(response.isSuccess) {
                /* List<TA_Cls_Web_ClearSelectedQuoteEmail.Response> clearResponses = TA_Cls_Web_ClearSelectedQuoteEmail.clearSendEmail(new List<TA_Cls_Web_ClearSelectedQuoteEmail.WebMailRequest>{
clearRequest
});
if (clearResponses != null && clearResponses.size() > 0) {
response.isSuccess = clearResponses[0].success;
response.message = clearResponses[0].message;
} */
            }
        }catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        
        return response;
    }
    
    @AuraEnabled
    public static TA_Cls_Web_QuoteViewdetails.Response getPricingQuotes(String oppId){
        list<sobject> oppRec = AccessControllUtil.AccessCheck(oppId);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        TA_Cls_Web_QuoteViewdetails.Response response;
        TA_Cls_Web_QuoteViewdetails.Request request = new TA_Cls_Web_QuoteViewdetails.Request();
        try{
            request.oppId = oppRec[0].Id;
            
            List<TA_Cls_Web_QuoteViewdetails.Response> responses = TA_Cls_Web_QuoteViewdetails.updateTransactionId(new List<TA_Cls_Web_QuoteViewdetails.Request>{request});
            if(responses.size() > 0){
                response = responses[0];
            }
        }catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }  
        
        return response;
    }
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse finalizeQuote(Id pricingQuoteId){
        
        list<sobject> pricingQuoteRec = AccessControllUtil.AccessCheck(pricingQuoteId);
        if (pricingQuoteRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        System.debug('In finalizeQuote');
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        TA_Cls_Web_QuoteTransactionUpdate.Request request = new TA_Cls_Web_QuoteTransactionUpdate.Request();
        try{
            request.suptrumpId = pricingQuoteRec[0].Id;
            
            List<TA_Cls_Web_QuoteTransactionUpdate.Response> responses = TA_Cls_Web_QuoteTransactionUpdate.updateTransactionId(new List<TA_Cls_Web_QuoteTransactionUpdate.Request>{request});
            
            if(responses.size() > 0){
                response.isSuccess = responses[0].success;
                response.message = responses[0].message;
            }
        }catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }  
        
        return response;
    }
    
    public class Response {
        @AuraEnabled public Boolean success { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public List<TA_MQA_AccountQuoteWrapper> activeQuoteList { get; set; }
        @AuraEnabled public List<TA_MQA_AccountQuoteWrapper> closedQuoteList { get; set; }
        @AuraEnabled public List<AccountResponse> accounts;
        @AuraEnabled public Boolean show_state;
        
        public Response(){
            
        }
        
        public Response(List<TA_Cls_Web_getAccounts.Response> responses) {
            TA_Cls_Web_getAccounts.Response response = responses[0];
            this.message = response.message;
            this.success = response.success;
            
            this.activeQuoteList = new List<TA_MQA_AccountQuoteWrapper>();
            if(response.activeQuoteList != null) {
                for (TA_actQuotes__c qt : response.activeQuoteList) {
                    activeQuoteList.add(new TA_MQA_AccountQuoteWrapper(qt));
                }
            }
            
            this.closedQuoteList =  new List<TA_MQA_AccountQuoteWrapper>();
            if(response.closedQuoteList != null) {
                for (TA_Quotes__c qt : response.closedQuoteList) {
                    closedQuoteList.add(new TA_MQA_AccountQuoteWrapper(qt));
                }
            }
            
            this.accounts = new List<AccountResponse>{new AccountResponse(response)};
                }
        
        public Response(List<TA_Cls_Web_searchAccounts.Response> responses) {
            TA_Cls_Web_searchAccounts.Response response = responses[0];
            this.message = response.message;
            this.success = response.success;
            
            List<AccountResponse> accountResponses = new List<AccountResponse>();
            for (TA_Accounts__c account : response.accounts) {
                accountResponses.add(new AccountResponse(account));
            }
            this.accounts = accountResponses;
        }
        
        public Response(List<TA_Cls_Web_searchQuotes.Response> responses) {
            TA_Cls_Web_searchQuotes.Response response = responses[0];
            this.message = response.message;
            this.success = response.success;
            
            this.activeQuoteList = new List<TA_MQA_AccountQuoteWrapper>();
            if(response.activeQuoteList != null ){
                for(TA_actQuotes__c qt : response.activeQuoteList){
                    activeQuoteList.add(new TA_MQA_AccountQuoteWrapper(qt));
                }
            }
            
            this.closedQuoteList =  new List<TA_MQA_AccountQuoteWrapper>();
            if(response.closedQuoteList != null){
                for(TA_Quotes__c qt : response.closedQuoteList){
                    closedQuoteList.add(new TA_MQA_AccountQuoteWrapper(qt));
                }
            }
        }
    }
    
    public class AccountResponse {
        @AuraEnabled public String id { get; set; }
        @AuraEnabled public String company { get; set; }
        @AuraEnabled public String accountType { get; set; }
        @AuraEnabled public String address { get; set; }
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String firstName { get; set; }
        @AuraEnabled public String lastName { get; set; }
        @AuraEnabled public String lastActivityDate { get; set; }
        @AuraEnabled public String phone { get; set; }
        @AuraEnabled public String financialProduct { get; set; }
        @AuraEnabled public String billingAddress { get; set; }
        @AuraEnabled public String billingCity { get; set; }
        @AuraEnabled public String billingState { get; set; }
        @AuraEnabled public String country { get; set; }
        @AuraEnabled public String postalCode { get; set; }
        @AuraEnabled public String mobilePhone { get; set; }
        
        // for future
        @AuraEnabled public Integer numberOfActiveQuotes { get; set; }
        @AuraEnabled public Integer numberOfClosedQuotes { get; set; }
        
        public AccountResponse(TA_Cls_Web_getAccounts.Response account) {
            System.debug('Input Account Object = ' + JSON.serialize(account));
            this.id = account.id;
            this.company = account.Company;
            this.firstName = account.firstName;
            this.lastName = account.lastName;
            String fullAddress = account.BillingAddress+  ' ' + account.BillingCity + ' ' + account.BillingState + ' ' + account.PostalCode + ' '+account.Country;
            this.address = fullAddress.replace('null','');
            this.billingAddress = account.BillingAddress;
            this.billingCity = account.billingCity;
            this.billingState = account.billingState;
            this.country = account.Country;
            this.postalCode = account.PostalCode;
            this.accountType = account.AccountType;
            this.phone = account.phone;
            this.mobilePhone = account.mobilePhone;
            this.email = account.email;
            this.numberOfActiveQuotes = account.activeQuoteList == null ? 0 : account.activeQuoteList.size();
            this.numberOfClosedQuotes = account.closedQuoteList == null ? 0 : account.closedQuoteList.size();
            this.lastActivityDate = String.valueOf(account.LastActivityDate);
            System.debug('Output Account Object = ' + JSON.serialize(this));
        }
        
        public AccountResponse(TA_Accounts__c account) {
            System.debug('Input TAAccount Object = ' + JSON.serialize(account));
            this.id = account.id__c;
            this.accountType = account.accountType__c;
            this.company = account.companyName__c;
            this.firstName = account.firstName__c;
            this.lastName = account.lastName__c;
            this.address = account.Address__c;
            this.email = account.emailAddr__c;
            this.phone = account.phoneNum__c;
            this.financialProduct = account.Financial_Product__c;
            this.lastActivityDate = account.lastActivityDate__c;
            System.debug('Output TAAccount Object = ' + JSON.serialize(this));
        }
    }
    
    public class LanguageResponse {
        @AuraEnabled public String defaultLangauge;
        @AuraEnabled public List<GC_Utility.PicklistOption> langOptions;
        
        public LanguageResponse() {
            this.langOptions = new List<GC_Utility.PicklistOption>();
        }
    }
    
    //Added by Michael Bradshaw for 7105
    @AuraEnabled
    public static AccountInfoWrapper getAccountInfo(Id accId) {
        System.debug('In getAccountInfo: ' + accId);
        
        AccountInfoWrapper accountInfo = new AccountInfoWrapper(accId);
        return accountInfo;
    }
    
    public with sharing class AccountInfoWrapper {
        @AuraEnabled public Account acc { get; set; }
        
        public AccountInfoWrapper(Id accId) {
            if (accId == null) {
                acc = new Account();
                acc.Business_Type__c = 'Business';
            }
            else {
                acc = [SELECT Id
                       ,Name
                       ,BillingAddress
                       ,BillingStreet
                       ,BillingCity
                       ,BillingState
                       ,BillingCountry
                       ,BillingPostalCode
                       ,Business_Type__c
                       FROM Account
                       WHERE Id =: accId WITH USER_MODE];
            }
            
        }
    }
    
    private without sharing class UtilClassRecord
    {
        private UtilClassRecord(){}
        private  List<TA_QuoteSetting__c> getQS(String cntry,String db)
        {
            //QuoteSetting is private for external users, we will need to run this query in system mode.
            List<TA_QuoteSetting__c> qs =[SELECT Name, Visible_To_Employee__c,Visible_To_Dealer__c,Country_Field__r.Name,Default_Value__c , TA_Allowed_Languages__c 
                                          FROM TA_QuoteSetting__c 
                                          WHERE (Country_Field__r.country_code__c = :cntry  AND Database_Field__c = :db)  WITH SYSTEM_MODE LIMIT 1];
            return qs;
        }
        
        private  void updateAccount(Account acc)
        {
            try{
                Account updateAcc = new Account();
                updateAcc.id= acc.id;
                updateAcc.BillingCity= acc.BillingCity!=null?acc.BillingCity:'';
                updateAcc.BillingCountry= acc.BillingCountry!=null?acc.BillingCountry:'';
                updateAcc.BillingPostalCode= acc.BillingPostalCode!=null?acc.BillingPostalCode:'';
                updateAcc.BillingStreet= acc.BillingStreet!=null? acc.BillingStreet:'';
                updateAcc.BillingState = acc.BillingState!=null?acc.BillingState:'';
                Database.update(updateAcc, AccessLevel.System_mode); //Using system mode as the external user might not have access to this set of account.
            }
            catch(Exception e){
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
}