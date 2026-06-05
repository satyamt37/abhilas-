public with sharing class GC_CVA_ExistingQuotesController {
    private static String AFTERMARKET_OPPORTUNITY_RECORD_TYPE = 'Aftermarket_Opportunity_Record_Type';
    private static String UNISON_DEALER_RECORD_TYPE = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE;

    @AuraEnabled
    public static List<Opportunity> getOpportunities(String customerId, String dealerId, String referenceNo, String createdById, String serialNumber, String status, String startDate, String endDate, String envelopeStatus){
        Map<string,Object> mapValues = new Map<string,Object>();
        List<String> fieldsToQuery = new List<String>{
            'Id',
            'Name',
            'CVA_Reference_Number_Auto__c',
            'Account.Name',
            'CreatedDate',
            'Quote_Expiration_Date__c',
            'Quote_Status__c',
            'Docusign_Envelope_Status__c',
            'StageName',
            '(SELECT ContentDocumentId, LinkedEntityId, ContentDocument.ContentModifiedDate, ' + 
            ' ContentDocument.LatestPublishedVersionId ' + 
            ' FROM ContentDocumentLinks WHERE ContentDocument.Title = \'CVA Non-Financed Contract Letter\'' +
            ' ORDER BY ContentDocument.ContentModifiedDate DESC)'
        };
        GC_CVA_Utilities.GC_CVA_UserInfo uInfo = GC_CVA_Utilities.getUserInfo();
        Date todayMinus180Days = xDaysFromNow(-180);
        if(!uInfo.isDealer){
            fieldsToQuery.add('Dealer__r.Name');
        }
        List<String> conditions = new List<String>{
            'RecordType.DeveloperName = :AFTERMARKET_OPPORTUNITY_RECORD_TYPE',
            'CreatedDate > :todayMinus180Days'
        };
            mapValues.put('AFTERMARKET_OPPORTUNITY_RECORD_TYPE' , AFTERMARKET_OPPORTUNITY_RECORD_TYPE);
        mapValues.put('todayMinus180Days' , todayMinus180Days);
      
        if(customerId!=null){
            customerId = String.escapeSingleQuotes(customerId);
            conditions.add('AccountId = :customerId');
             mapValues.put('customerId' , customerId);
      
        }
        if(dealerId!=null && !uInfo.isDealer){
            try{
               
                dealerId = String.escapeSingleQuotes(dealerId);
                Set<String> dealerCodes;
                Account dealer = [SELECT Id, Dealer_Code_del__c FROM Account WHERE Id = :dealerId WITH USER_MODE];
                if(dealer.Dealer_Code_del__c!=null){
                    Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
                    dealerCodes = dealerCodeMap.get(dealer.Dealer_Code_del__c);
                }
                if(dealerCodes!=null && !dealerCodes.isEmpty()){
                    conditions.add('CVA_Dealer_Code__c IN :dealerCodes');
                    mapValues.put('dealerCodes' , dealerCodes);
                } else {
                    conditions.add('Dealer__c = :dealerId');
                    mapValues.put('dealerId' , dealerId);
                }
            } catch(Exception e){
                System.debug(e.getMessage());
                  throw new AuraHandledException(e.getMessage());
            }
        }
        if(uInfo.isDealer){
            System.debug('IsDealer==>' + uInfo.isDealer);
            conditions.add('Renewal__c = FALSE');
            //query fields to filter by Dealer_Code__c = Quotes.Labor_Rate_Code__c
            fieldsToQuery.add('Dealer_Code__c');
            fieldsToQuery.add('(Select Id, OpportunityId, Labor_Rate_Code__c From Quotes)');
            conditions.add('Aftermarket_Oppty_Sub_Source__c != :EPP_Renewal');
            mapValues.put('EPP_Renewal' , 'EPP Renewal');
        }
        if(referenceNo!=null){
            referenceNo = String.escapeSingleQuotes(referenceNo);
            conditions.add('CVA_Reference_Number_Auto__c = :referenceNo');
              mapValues.put('referenceNo' , referenceNo);
        }
        if(createdById!=null){
            createdById = String.escapeSingleQuotes(createdById);
            conditions.add('CreatedById = :createdById');
            mapValues.put('createdById' , createdById);
        }
        if(serialNumber!=null){
            serialNumber = String.escapeSingleQuotes(serialNumber);
            conditions.add('Id IN (SELECT OpportunityId FROM Quote WHERE CVA_Serial_Number__c = :serialNumber)');
              mapValues.put('serialNumber' , serialNumber);
        }
        if(status!=null){
            status = String.escapeSingleQuotes(status);
            conditions.add('Quote_Status__c = :status');
            mapValues.put('status' , status);
        }
        if(startDate!=null){
            Datetime startDateTime = Datetime.valueOf(startDate + ' 00:00:00');
            conditions.add('CreatedDate >= :startDateTime');
             mapValues.put('startDateTime' , startDateTime);
        }
        if(endDate!=null){
            Datetime endDateTime = Datetime.valueOf(endDate + ' 23:59:59');
            conditions.add('CreatedDate <= :endDateTime');
             mapValues.put('endDateTime' , endDateTime);
        if(envelopeStatus!= null){
            envelopeStatus = String.escapeSingleQuotes(envelopeStatus);
                conditions.add('Docusign_Envelope_Status__c = :envelopeStatus');
             mapValues.put('envelopeStatus' , envelopeStatus);
            }
        }
        try{
            String query = 'SELECT ' + String.join(fieldsToQuery, ', ') + ' FROM Opportunity WHERE ' + String.join(conditions, ' AND ');
            query += ' ORDER BY CreatedDate DESC ';
            system.debug('Q==> ' + query);
            if (uInfo.isDealer) {
                System.debug('is dealer, filtering list from result');
                List<Opportunity> opptys = Database.queryWithBinds(query,mapValues, System.AccessLevel.USER_MODE);
                return dealerFilteredList(opptys);
            } else {
                return (List<Opportunity>) Database.queryWithBinds(query,mapValues, System.AccessLevel.USER_MODE);
            }
        } catch(Exception e){
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> searchByReferenceNumber(String searchString){
        GC_CVA_Utilities.GC_CVA_UserInfo uInfo = GC_CVA_Utilities.getUserInfo();
        List<Opportunity> oppList = new List<Opportunity>();
        Date todayMinus180Days = xDaysFromNow(-180);
        if(String.isNotBlank(searchString)){
            searchString += '%';
            try{
                if (uInfo.isDealer) {
                    oppList = [
                        SELECT Id, Name, CVA_Reference_Number_Auto__c, Dealer_Code__c, (Select Id, OpportunityId, Labor_Rate_Code__c From Quotes)
                        FROM Opportunity 
                        WHERE RecordType.DeveloperName = :AFTERMARKET_OPPORTUNITY_RECORD_TYPE
                        AND CVA_Reference_Number_Auto__c LIKE :String.escapeSingleQuotes(searchString)
                        AND CreatedDate > :todayMinus180Days
                        WITH USER_MODE
                    ];   
                } else {
                    oppList = [
                        SELECT Id, Name, CVA_Reference_Number_Auto__c
                        FROM Opportunity 
                        WHERE RecordType.DeveloperName = :AFTERMARKET_OPPORTUNITY_RECORD_TYPE
                        AND CVA_Reference_Number_Auto__c LIKE :String.escapeSingleQuotes(searchString)
                        AND CreatedDate > :todayMinus180Days
                        WITH USER_MODE
                    ];
                }
            } catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
        }
        if (uInfo.isDealer) {
            return dealerFilteredList(oppList);
        } else {
            return oppList;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> searchByCustomerName(String searchString){
        return GC_CVA_CreateQuoteController.getCustomerSearchResults(searchString);
    }

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> searchByCreator(String searchString){
        GC_CVA_Utilities.GC_CVA_UserInfo uInfo = GC_CVA_Utilities.getUserInfo();
        List<Opportunity> oppList = new List<Opportunity>();
        Date todayMinus180Days = xDaysFromNow(-180);
        if(String.isNotBlank(searchString)){
            searchString += '%';
            try{
                if (uInfo.isDealer) {
                    List<Opportunity> oppCheck = [
                        SELECT Id
                        FROM Opportunity
                        WHERE RecordType.DeveloperName = :AFTERMARKET_OPPORTUNITY_RECORD_TYPE
                        AND CreatedBy.Name LIKE :String.escapeSingleQuotes(searchString)
                        AND CreatedDate > :todayMinus180Days WITH USER_MODE
                    ];
                    if(! oppCheck.isEmpty()){
                        // using system mode to avoid giving dealers access to fields they don't need
                        oppList = [
                            SELECT Id, CreatedById, CreatedBy.Name, CreatedBy.Profile.Name, CreatedBy.Account.Dealer_Code_del__c, Dealer_Code__c, (Select Id, OpportunityId, Labor_Rate_Code__c From Quotes)
                            FROM Opportunity
                            WHERE Id IN :oppCheck WITH SYSTEM_MODE
                        ];
                    }
                } else {
                    List<Opportunity> oppCheck = [
                        SELECT Id
                        FROM Opportunity
                        WHERE RecordType.DeveloperName = :AFTERMARKET_OPPORTUNITY_RECORD_TYPE
                        AND CreatedBy.Name LIKE :String.escapeSingleQuotes(searchString)
                        AND CreatedDate > :todayMinus180Days WITH USER_MODE
                    ];
                    if(! oppCheck.isEmpty()){
                        // using system mode to avoid giving dealers access to fields they don't need
                        oppList = [
                            SELECT Id, CreatedById, CreatedBy.Name, CreatedBy.Profile.Name, CreatedBy.Account.Dealer_Code_del__c
                            FROM Opportunity
                            WHERE Id IN :oppCheck WITH SYSTEM_MODE
                        ];
                    }
                }
            } catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
        }
        if (uInfo.isDealer) {
            return dealerFilteredList(oppList);
        } else {
            return oppList;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> searchByDealerName(String searchString){
        //Id unisonDealerRecordTypeId = GC_CVA_OpenIntervalsController.unisonDealerRecordTypeId;
        //List<String> SOURCE = GC_CVA_Utilities.getSettingList('Source Database', null, 'GC_CVA_ExistingQuotesController');

        Map<String, List<String>> sourceMap = GC_CVA_Utilities.getSourceDBMap('QuoteForInternalUser');
        List<Account> dealerSearchResp = new List<Account> ();
        if(searchString!=null && ! sourceMap.isEmpty()){
            String searchQuery = 'SELECT Name, Id, Dealer_Code_Del__c, ' + 
                ' BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone FROM Account'
            ;
            Map<String, Schema.RecordTypeInfo> rt = Schema.Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName();
            List<String> conditions = new List<String>();
            for(String key : sourceMap.keySet()){
                Schema.RecordTypeInfo rti = rt.get(key);
                if(rti!=null || key=='__NONE__'){
                    List<String> sources = sourceMap.get(key);
                    if(!sources.isEmpty()){
                        String cond = 'Source__c IN ( \'' + String.join(sources, '\',\'') + '\')';
                        if(key!='__NONE__') {
                            String recTypeId = rti.getRecordTypeId();
                            cond = '(RecordTypeId = \'' + recTypeId + '\' AND ' + cond + ')';
                        }
                        conditions.add(cond);
                    }
                }
            }
             Map<string,Object> mapValues = new Map<string,Object>();
       
            if(! conditions.isEmpty()){
                searchQuery += ' WHERE ' + String.join(conditions, ' OR ');
                searchQuery += ' AND (Name LIKE \'%' + String.escapeSingleQuotes(searchString) + '%\' OR Dealer_Code_Del__c LIKE \'%' + String.escapeSingleQuotes(searchString) + '%\')';
            }
            try {
                system.debug('searchQuery ---> ' + searchQuery);
                dealerSearchResp = Database.queryWithBinds(searchQuery,mapValues, System.AccessLevel.USER_MODE);
            } catch(System.Exception e) {  
                System.debug('ERROR: '+ e);  
                throw new AuraHandledException(e.getMessage());
            }
        }
        return dealerSearchResp;
    }

    @AuraEnabled(cacheable=true)
    public static List<Quote> searchBySerialNumber(String searchString){
        List<Quote> oppList = new List<Quote>();
        Date todayMinus180Days = xDaysFromNow(-180);
        if(String.isNotBlank(searchString)){
            searchString += '%';
            try{
                oppList = [
                    SELECT Id, CVA_Serial_Number__c
                    FROM Quote 
                    WHERE Opportunity.RecordType.DeveloperName = :AFTERMARKET_OPPORTUNITY_RECORD_TYPE
                    AND Opportunity.CreatedDate > :todayMinus180Days
                    AND CVA_Serial_Number__c LIKE :String.escapeSingleQuotes(searchString)
                    WITH USER_MODE 
                ];
            } catch(Exception e){
                System.debug(e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
        }
        return oppList;
    }

    private static Date xDaysFromNow(Integer daysToAdd){
        return System.today().addDays(daysToAdd);
    }
    
    public static List<Opportunity> dealerFilteredList(List<Opportunity> oppsToFilter) {
        Set<Opportunity> filteredSet = new Set<Opportunity>(oppsToFilter);
        for (Opportunity opp : oppsToFilter) {
            for (Quote q : opp.Quotes) {
                if (opp.Dealer_Code__c !=  q.Labor_Rate_Code__c) {
                   filteredSet.remove(opp);
                }
            }
        }
        List<Opportunity> filteredList = New List<Opportunity>(filteredSet);
        return filteredList;
    }
}