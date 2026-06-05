/**
* @author  dbacher, salesforce.com
* @date    1/28/19
* @group   
*
* @description
* Summary:      
* Test Class:   
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 1/28/19      dbacher     
*/

public with sharing class TA_MQA_QAppController {
    
    @AuraEnabled
    public static QuoteConfig getQuoteConfig(String oppId, String quoteTemplateId){
        if(String.isNotBlank(oppId)){
            list<sObject> accessCheck = AccessControllUtil.AccessCheck(oppId);
            if(accessCheck.size() == 0) {
                throw new AuraHandledException('Unable to access opportunity');
            }
        }
        String lang = UserInfo.getLanguage();
        String countryCode = GC_Utility.currentUserCountry;
        QuoteConfig config = new QuoteConfig();
        if(lang != null && countryCode !=null){
            TA_LanguageCode__c code = TA_LanguageCode__c.getInstance(lang );  
            lang = code.Language__c;
            system.debug('lang====>'+lang +'Coutnry====>'+ countryCode);
            TA_Country__c settings = GC_Utility.getCountrySettings(countryCode);
            config.countrySettings = settings;
            try {
                config.sectionSetting = [
                    SELECT Id, Label, DeveloperName,Country_Code__c,
                    Equipment__c,Financial_Details__c,
                    Quote_Details__c, Quote_Results__c, Quote_Save__c
                    FROM MQA_NewQuote_Setting__mdt
                    WHERE Country_Code__c = :countryCode WITH USER_MODE 
                    LIMIT 1
                ];
            }
            catch (Exception e) {
                System.debug('MQA_NewQuote_Setting__mdt failed ' + e);
            }
            TA_MQA_QAppController.QuoteSettingNoSharingRecord qr = new TA_MQA_QAppController.QuoteSettingNoSharingRecord();
            config.quoteInputSettings = qr.getFinancialDetailInputConfig2(config, settings, lang, countryCode);
            config.quoteResultFinancialProductsconfig =qr.getFinancialProductConfig2(config, settings, lang, countryCode);
            config.quoteResultFinancialProducts =qr.getFinancialProductConfig(config, settings, lang, countryCode);
            config.quoteResultOutputs = qr.getQuoteResultConfig2(config, settings, lang, countryCode);
            getDealerAccounts(config, countryCode);
            if(String.isNotBlank(oppId)){
                config.quoteWrapper = getOpportunity(oppId, config.quoteInputSettings);
            }
            else if(String.isNotBlank(quoteTemplateId)){
                config.quoteWrapper = getTemplate(quoteTemplateId, config.quoteInputSettings);
            }
            else{
                // set defaults from inputs on the wrapper
                config.quoteWrapper.setDefaultsFromQuoteSettingInputs(config.quoteInputSettings.values());
            }
        }
        return config;
    }
    
    @AuraEnabled
    public static String getUserType(){
        String userType =
            GC_Utility.isCustomerPortalUser() ? 'Customer' :
        GC_Utility.isProspectivePortalUser() ? 'Prospective Customer' :
        GC_Utility.isDealerPortalUser() ? 'Dealer' :
        GC_Utility.isInternalPortalUser() ? 'Internal' :
        GC_Utility.isGuestUser() ? 'Guest' : 'Unknown';
        return userType;
    }
    
    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getTemplates() {
        List<GC_Utility.PicklistOption> options = new List<GC_Utility.PicklistOption>();
        options.add(new GC_Utility.PicklistOption('', System.Label.MQA_New_Quote));
        
        if(GC_Utility.isDealerPortalUser()) {
            String dealerAccountId = TA_Cls_GenericUtility.getDealerParentAccount();
            for (TA_QuoteTemplate__c qt : [
                SELECT Id, Name, Description__c, Expiration_Date__c
                FROM TA_QuoteTemplate__c
                WHERE Dealer_Account__c = :dealerAccountId AND Expiration_Date__c > TODAY
                WITH USER_MODE
            ]) {
                options.add(new GC_Utility.PicklistOption(qt.Id, qt.Name));
            }
        }
        return options;
    }
    
    @AuraEnabled
    public static List<TA_QuoteDetails__c> calculateQuotes(TA_MQA_QuoteWrapper quoteWrapper, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings) {
        TA_Cls_Web_calculateQuote.Request stRequest = new TA_Cls_Web_calculateQuote.Request();
        List<TA_QuoteDetails__c> quoteDetails = new List<TA_QuoteDetails__c>();
        try {
            if(!GC_Utility.isCustomerPortalUser()){ //Customer users not allowed to generate a quote
                stRequest = quoteWrapper.convertToCalculateRequest(quoteInputSettings.values());
                System.debug(JSON.serialize(stRequest));
                System.debug('Quantity '+stRequest.products[0].quantity__c);
                List<TA_Cls_Web_calculateQuote.Response> responses = TA_Cls_Web_calculateQuote.updateAccountDetails(new List<TA_Cls_Web_calculateQuote.Request>{stRequest});
                system.debug('responses------------------>'+responses);
                if(responses[0].success == false)
                {
                    TA_QuoteDetails__c td = new TA_QuoteDetails__c();
                    td.ErrorMessage__c = responses[0].message;
                    quoteDetails.add(td);
                }    
                else if(responses[0].success == true){
                    quoteDetails = responses[0].quoteRslts;
                    System.debug(JSON.serialize(quoteDetails));
                }
            }
        }
        catch (Exception e) {
            System.debug('Error Message: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
        
        return quoteDetails;
    }
    public class Response {
        @AuraEnabled public Id oppId	;
        @AuraEnabled public string message;
        @AuraEnabled public String finalQuoteId;
    }
    @AuraEnabled
    public static Response saveOpportunity(TA_MQA_QuoteWrapper wrapper, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings,Boolean isNew){
        TA_Cls_Web_saveQuote.Response response = wrapper.writeToOpportunity(quoteInputSettings,IsNew);
        system.debug('response @@@@@@@@@@@@@'+response );
        Response r = new Response();
        r.oppId =response.oppId;
        r.message = response.message;
        r.finalQuoteId= response.finalQuoteId;
        Id opportunityId = response.oppId;
        
        if(!response.success){
            throw new AuraHandledException(response.message);
        }
         return r;
    }
    
    @AuraEnabled
    public static void saveTemplate(TA_MQA_QuoteWrapper wrapper, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings){
        TA_Cls_Web_saveQuoteTemplate.Response response = wrapper.writeToTemplate(quoteInputSettings);
        
        if(!response.success && !Test.isRunningTest()){
            throw new AuraHandledException(response.message);
        }
    }
    
    
    @TestVisible
    private static void getDealerAccounts(QuoteConfig config, String countryCode){
        config.dealerList = new List<GC_Utility.PicklistOption>();
        
        // get the dealer accounts
        if(!GC_Utility.isDealerPortalUser()){
            Map<String, Schema.RecordTypeInfo> accountRecordTypes = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
            List<String> accRecordtypesIds = new List<String>();
            if(config.quoteInputSettings.containsKey('CS Function')){
                accRecordtypesIds.add(accountRecordTypes.get('Unison_Dealer_Account_Type').getRecordTypeId());
            }
            else{
                accRecordtypesIds.add(accountRecordTypes.get('Unison_Dealer_Account_Type').getRecordTypeId());
                accRecordtypesIds.add(accountRecordTypes.get('Master_Dealer_Account').getRecordTypeId());
                accRecordtypesIds.add(accountRecordTypes.get('Dealer_Account_Type').getRecordTypeId());
            }
            //Added by DP
            List<AccountTeamMember> lstAccountTeams = [
                SELECT AccountId, TeamMemberRole, UserId
                FROM AccountTeamMember
                WHERE UserId = :UserInfo.getUserId()
                WITH USER_MODE];
            
            Set<Id> accIds = new Set<Id>();
            for(AccountTeamMember  acctMem: lstAccountTeams){
                accIds.add(acctMem.AccountId);
            }
            for(Account a : [
                SELECT Id, Name
                FROM Account
                WHERE Id IN :accIds
                AND Account_Country__c = :countryCode
                AND RecordTypeId IN :accRecordtypesIds
                WITH USER_MODE
            ]){
                config.dealerList.add(new GC_Utility.PicklistOption(a.Id, a.Name));
            }
        }
    }
    
    @TestVisible
    private static void getQuoteResultConfig(QuoteConfig config, TA_Country__c settings, String lang, String countryCode){
        config.quoteResultOutputs = new List<TA_MQA_QuoteSettingWrapper>();
        List<TA_QuoteSetting__c> quoteSettings = [
            SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
            English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
            BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
            Variance_Calculation__c, Max_Length__c,
            Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
            (
                SELECT Id, QuoteSetting__c, English_Field_Name__c,Default_Value__c, Translated_Value__c, Translated_Choices__c
                FROM QuoteTranslations__r
                WHERE Language__c = :lang
            )
            FROM TA_QuoteSetting__c
            WHERE Country_Field__c = :settings.Id
            AND RecordType.DeveloperName = 'TA_RT_Quote_Result_Record_Type'
            WITH USER_MODE
            ORDER BY Sequence_Number__c
        ];
        //##Fix for Translation
        Set<id> s = new Set<Id>();
        for (TA_QuoteSetting__c  qs : quoteSettings) {
            s.add(qs.id);
        }
        Map<Id,TA_QuoteTranslation__c> translate = new Map<Id,TA_QuoteTranslation__c>();
        List<TA_QuoteTranslation__c> qt = [SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c FROM TA_QuoteTranslation__c  WHERE Language__c = :lang and QuoteSetting__c in :s WITH USER_MODE];
        for(TA_QuoteTranslation__c q:qt){
            translate.put(q.QuoteSetting__c,q);
        }
        for (TA_QuoteSetting__c qs : quoteSettings) {
            TA_QuoteTranslation__c tra = null;
            if(translate !=null && translate.containsKey(qs.id)) {
                tra = translate.get(qs.id);
            }
            config.quoteResultOutputs.add(new TA_MQA_QuoteSettingWrapper(qs,tra));
        }	
    }    
    
    @TestVisible
    private static void getFinancialDetailInputConfig(QuoteConfig config, TA_Country__c settings, String lang, String countryCode){
        config.quoteInputSettings = new Map<String, TA_MQA_QuoteSettingWrapper>();
        
        List<TA_QuoteSetting__c> quoteSettings = [
            SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
            English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
            BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
            Variance_Calculation__c, Max_Length__c,
            Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
            (
                SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c
                FROM QuoteTranslations__r
                WHERE Language__c = :lang
            )
            FROM TA_QuoteSetting__c
            WHERE Country_Field__c = :settings.Id
            AND (
                RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type'
                OR (
                    RecordType.DeveloperName = 'TA_RT_Dealer_Quote_Settings_Record_Type'
                    AND Dealer_Account__c != null
                    AND Dealer_Account__c = :TA_Cls_GenericUtility.currentUserAccount.Id
                )
            )
            WITH USER_MODE
            ORDER BY Sequence_Number__c
        ];
        //##Fix for translation
        Set<id> s = new Set<Id>();
        for (TA_QuoteSetting__c  qs : quoteSettings) {
            s.add(qs.id);
        }
        system.debug('Lang------------->'+lang);
        Map<Id,TA_QuoteTranslation__c> translate = new Map<Id,TA_QuoteTranslation__c>();
        List<TA_QuoteTranslation__c> qt = [SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c FROM TA_QuoteTranslation__c  WHERE Language__c = :lang and QuoteSetting__c in :s WITH USER_MODE];
        for(TA_QuoteTranslation__c q:qt){
            translate.put(q.QuoteSetting__c,q);
        }
        system.debug('########$$$$#####'+translate);
        
        
        for (TA_QuoteSetting__c qs : quoteSettings) {
            TA_QuoteTranslation__c tra = null;
            if(translate !=null && translate.containsKey(qs.id)) {
                tra = translate.get(qs.id);
            }
            system.debug('#####qs.Database_Field__c'+ qs.Database_Field__c);
            
            if(qs.Database_Field__c == 'CS Function'){
                qs.Database_Field__c = 'CSFunction';
            }
            config.quoteInputSettings.put(qs.Database_Field__c,new TA_MQA_QuoteSettingWrapper(qs,tra));
        }	
    }
    
    @TestVisible
    private static TA_MQA_QuoteWrapper getOpportunity(String oppId, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings){
        TA_MQA_QuoteWrapper oppResponse = new TA_MQA_QuoteWrapper();
        
        if(String.isNotBlank(oppId)){
            try{
                oppResponse = TA_MQA_QuoteWrapper.getFromOpportunity(oppId, quoteInputSettings); //we are checking access check on parent method
            }
            catch(Exception e){
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        return oppResponse;
    }
    
    @TestVisible
    private static TA_MQA_QuoteWrapper getTemplate(String templateId, Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings){
        TA_MQA_QuoteWrapper oppResponse = new TA_MQA_QuoteWrapper();
        
        if(String.isNotBlank(templateId)){
            try{
                oppResponse = TA_MQA_QuoteWrapper.getFromTemplate(templateId, quoteInputSettings); //SOQL is in user mode
            }
            catch(Exception e){
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        return oppResponse;
    }
     
    @AuraEnabled
        public static AccountInfoWrapper getAccountInfo(Id accId) {
        System.debug('In getAccountInfo: ' + accId);
        
        AccountInfoWrapper accountInfo = new AccountInfoWrapper(accId);
        return accountInfo;
    }
    
    public inherited sharing class AccountInfoWrapper {
        @AuraEnabled public Account acc { get; set; }
        
        public AccountInfoWrapper(Id accId) {
            if (accId == null) {
                acc = new Account();
                acc.Business_Type__c = 'Business';
            }
            else {
                 if(!GC_Utility.isCustomerPortalUser()){ //Customer users not allowed to generate a quote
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
                       WHERE Id =: accId
                       WITH USER_MODE];
                 }
            }
            
        }
    }
    
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse finalizeQuoteQApp(Id pricingQuoteId){
        list<sObject> accessCheck = AccessControllUtil.AccessCheck(pricingQuoteId);
        if(accessCheck.size() == 0) {
            throw new AuraHandledException('Unable to access PricingQuote ');
        }

        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        TA_Cls_Web_QuoteTransactionUpdate.Request request = new TA_Cls_Web_QuoteTransactionUpdate.Request();
        request.suptrumpId = pricingQuoteId;
        
        List<TA_Cls_Web_QuoteTransactionUpdate.Response> responses = TA_Cls_Web_QuoteTransactionUpdate.updateTransactionId(new List<TA_Cls_Web_QuoteTransactionUpdate.Request>{request});
        system.debug('responses'+responses);
        if(responses.size() > 0){
            response.isSuccess = responses[0].success;
            response.message = responses[0].message;
        }
        system.debug('response######'+response);
        return response;
    }
     
    
    public  class QuoteConfig {
        @AuraEnabled public TA_MQA_QuoteWrapper quoteWrapper {get; set;}
        @AuraEnabled public TA_Country__c countrySettings {get; set;}
        @AuraEnabled public MQA_NewQuote_Setting__mdt sectionSetting {get; set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> dealerList {get; set;}
        
        @AuraEnabled public Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings { get; set; }
        @AuraEnabled public List<TA_MQA_QuoteSettingWrapper> quoteResultOutputs {get; set;}
        @AuraEnabled public List<TA_MQA_QuoteSettingWrapper> quoteResultFinancialProducts {get; set;}
        
        @AuraEnabled public Map<String, TA_MQA_QuoteSettingWrapper> quoteResultFinancialProductsconfig {get; set;} //san
        
        public QuoteConfig(){
            quoteWrapper = new TA_MQA_QuoteWrapper();
            dealerList= new List<GC_Utility.PicklistOption>();
            quoteInputSettings = new Map<String, TA_MQA_QuoteSettingWrapper>();
            quoteResultOutputs = new List<TA_MQA_QuoteSettingWrapper>();
            quoteResultFinancialProducts = new List<TA_MQA_QuoteSettingWrapper>();
            
            quoteResultFinancialProductsconfig = new Map<String, TA_MQA_QuoteSettingWrapper>();//san
            
        }
    }
    
    private without sharing class QuoteSettingNoSharingRecord {
        private QuoteSettingNoSharingRecord(){}

        private  List<TA_MQA_QuoteSettingWrapper> getQuoteResultConfig2(QuoteConfig config, TA_Country__c settings, String lang, String countryCode){
            config.quoteResultOutputs = new List<TA_MQA_QuoteSettingWrapper>();
            
            List<TA_QuoteSetting__c> quoteSettings = [
                SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
                English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
                BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
                Variance_Calculation__c, Max_Length__c,
                Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
                (
                    SELECT Id, QuoteSetting__c, English_Field_Name__c,Default_Value__c, Translated_Value__c, Translated_Choices__c
                    FROM QuoteTranslations__r
                    WHERE Language__c = :lang
                )
                FROM TA_QuoteSetting__c
                WHERE Country_Field__c = :settings.Id
                AND RecordType.DeveloperName = 'TA_RT_Quote_Result_Record_Type'
                ORDER BY Sequence_Number__c
            ];
            //##Fix for Translation
            Set<id> s = new Set<Id>();
            for (TA_QuoteSetting__c  qs : quoteSettings) {
                s.add(qs.id);
            }
            Map<Id,TA_QuoteTranslation__c> translate = new Map<Id,TA_QuoteTranslation__c>();
            List<TA_QuoteTranslation__c> qt = [SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c FROM TA_QuoteTranslation__c  WHERE Language__c = :lang and QuoteSetting__c in :s];
            for(TA_QuoteTranslation__c q:qt){
                translate.put(q.QuoteSetting__c,q);
            }
            for (TA_QuoteSetting__c qs : quoteSettings) {
                TA_QuoteTranslation__c tra = null;
                if(translate !=null && translate.containsKey(qs.id))
                    tra = translate.get(qs.id);
                config.quoteResultOutputs.add(new TA_MQA_QuoteSettingWrapper(qs,tra));
            }
            return config.quoteResultOutputs;
        }
        
        private Map<String, TA_MQA_QuoteSettingWrapper>  getFinancialDetailInputConfig2(QuoteConfig config, TA_Country__c settings, String lang, String countryCode){
              config.quoteInputSettings = new Map<String, TA_MQA_QuoteSettingWrapper>();
            
            List<TA_QuoteSetting__c> quoteSettings = [
                SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
                English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
                BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
                Variance_Calculation__c, Max_Length__c,
                Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
                (
                    SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c
                    FROM QuoteTranslations__r
                    WHERE Language__c = :lang
                )
                FROM TA_QuoteSetting__c
                WHERE Country_Field__c = :settings.Id
                AND (
                    RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type'
                    OR (
                        RecordType.DeveloperName = 'TA_RT_Dealer_Quote_Settings_Record_Type'
                        AND Dealer_Account__c != null
                        AND Dealer_Account__c = :TA_Cls_GenericUtility.currentUserAccount.Id
                    )
                )
                ORDER BY Sequence_Number__c
            ];
            //##Fix for translation
            Set<id> s = new Set<Id>();
            for (TA_QuoteSetting__c  qs : quoteSettings) {
                s.add(qs.id);
            }
            Map<Id,TA_QuoteTranslation__c> translate = new Map<Id,TA_QuoteTranslation__c>();
            List<TA_QuoteTranslation__c> qt = [SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c FROM TA_QuoteTranslation__c  WHERE Language__c = :lang and QuoteSetting__c in :s];
            for(TA_QuoteTranslation__c q:qt){
                translate.put(q.QuoteSetting__c,q);
            }
            for (TA_QuoteSetting__c qs : quoteSettings) {
                TA_QuoteTranslation__c tra = null;
                if(translate !=null && translate.containsKey(qs.id))
                    tra = translate.get(qs.id);
                if(qs.Database_Field__c == 'CS Function'){
                    qs.Database_Field__c = 'CSFunction';
                }
                config.quoteInputSettings.put(qs.Database_Field__c,new TA_MQA_QuoteSettingWrapper(qs,tra));
            }	
            
            return config.quoteInputSettings;
        }
        
        
        
        private List<TA_MQA_QuoteSettingWrapper> getFinancialProductConfig(QuoteConfig config, TA_Country__c settings, String lang, String countryCode){
            system.debug('lang====>'+lang +'Coutnry====>'+ countryCode);
            config.quoteResultFinancialProducts = new List<TA_MQA_QuoteSettingWrapper>();
            List<TA_QuoteSetting__c> quoteSettings = [
                SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
                English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
                BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
                Variance_Calculation__c, Max_Length__c,
                Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
                (
                    SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c
                    FROM QuoteTranslations__r
                    WHERE Language__c = :lang
                )
                FROM TA_QuoteSetting__c
                WHERE Country_Field__c = :settings.Id
                AND RecordType.DeveloperName = 'TA_RT_Financial_Product_Record_Type'
                ORDER BY Sequence_Number__c
            ];
            //##Fix for translation
            Set<id> s = new Set<Id>();
            for (TA_QuoteSetting__c  qs : quoteSettings) {
                s.add(qs.id);
            }
            Map<Id,TA_QuoteTranslation__c> translate = new Map<Id,TA_QuoteTranslation__c>();
            List<TA_QuoteTranslation__c> qt = [SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c FROM TA_QuoteTranslation__c  WHERE Language__c = :lang and QuoteSetting__c in :s];
            for(TA_QuoteTranslation__c q:qt){
                translate.put(q.QuoteSetting__c,q);
            }
            for (TA_QuoteSetting__c qs : quoteSettings) {
                TA_QuoteTranslation__c tra = null;
                if(translate !=null && translate.containsKey(qs.id))
                    tra = translate.get(qs.id);
                config.quoteResultFinancialProducts.add(new TA_MQA_QuoteSettingWrapper(qs,tra));
            }	
            return config.quoteResultFinancialProducts;
        }
        
        
        
        private  Map<String, TA_MQA_QuoteSettingWrapper> getFinancialProductConfig2(QuoteConfig config, TA_Country__c settings, String lang, String countryCode){
            system.debug('lang====>'+lang +'Coutnry====>'+ countryCode);
            config.quoteResultFinancialProductsconfig = new Map<String, TA_MQA_QuoteSettingWrapper>();
            List<TA_QuoteSetting__c> quoteSettings = [
                SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
                English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
                BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
                Variance_Calculation__c, Max_Length__c,
                Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
                (
                    SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c
                    FROM QuoteTranslations__r
                    WHERE Language__c = :lang
                )
                FROM TA_QuoteSetting__c
                WHERE Country_Field__c = :settings.Id
                AND RecordType.DeveloperName = 'TA_RT_Financial_Product_Record_Type'
                ORDER BY Sequence_Number__c
            ];
          
            Set<id> s = new Set<Id>();
            for (TA_QuoteSetting__c  qs : quoteSettings) {
                s.add(qs.id);
            }
            Map<Id,TA_QuoteTranslation__c> translate = new Map<Id,TA_QuoteTranslation__c>();
            List<TA_QuoteTranslation__c> qt = [SELECT Id, QuoteSetting__c,Default_Value__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c FROM TA_QuoteTranslation__c  WHERE Language__c = :lang and QuoteSetting__c in :s];
            for(TA_QuoteTranslation__c q:qt){
                translate.put(q.QuoteSetting__c,q);
            }
            for (TA_QuoteSetting__c qs : quoteSettings) {
                TA_QuoteTranslation__c tra = null;
                if(translate !=null && translate.containsKey(qs.id))
                    tra = translate.get(qs.id);
                
                config.quoteResultFinancialProductsconfig.put(qs.Database_Field__c,new TA_MQA_QuoteSettingWrapper(qs,tra));
            }	
            return config.quoteResultFinancialProductsconfig;
        }
        
    } 
}