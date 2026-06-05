public with sharing class gc_CPC_OrderReportingController {

    @AuraEnabled
    public static List<Account> getDealerNames(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        //List<String> programsCountryCodes = (List<String>)paramMap.get('programsCountryCodes');
        List<String> programsCountryCodes = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('programsCountryCodes')),List<String>.Class);

        String searchTerm = String.valueOf(paramMap.get('searchTerm'));
        List<Account> dealers = new List<Account>();
        if(!programsCountryCodes.isEmpty() && !String.isBlank(searchTerm)) {
            dealers =  gc_CPC_GetDealers.getDealerNamesHelper(programsCountryCodes,searchTerm);
        }
        return dealers;
    }
    
    @AuraEnabled
    public static void saveSingleRecord(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(token);
        List<cpc_Order_Temp__c> recs = (List<cpc_Order_Temp__c>)JSON.deserialize(JSON.serialize(paramMap.get('record')),List<cpc_Order_Temp__c>.Class);
        String record = JSON.serialize(recs);
        String action = String.valueOf(paramMap.get('action'));
        
        String strTrype = 'List<cpc_Order_Temp__c>';
        List<cpc_Order_Temp__c> lstObjects = new List<cpc_Order_Temp__c>();
        lstObjects = (List<cpc_Order_Temp__c>) JSON.deserialize(record, Type.forName(strTrype));
        
        String progId = lstObjects[0].Cat_Credit_Program_ID__c!=null ? lstObjects[0].Cat_Credit_Program_ID__c: lstObjects[0].Program__c;

        if(String.isNotblank(progId)){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(progId);
            if(accCheck.size() == 0){
                throw new AuraHandledException('Insufficient Permission.');
            }
            else{
                if(record != null) {
                    gc_CPC_GetDealers.certificateHelper(record, action);
                }
            }
        }
        
    }

    @AuraEnabled(cacheable=true)
    public static List<Account> getProgramNames() {
        String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        String tempSource = '';
        String userId = UserInfo.getUserId();    
        List<CPC_Program_Access__c> programAccessList = [SELECT Id, Name, CurrencyIsoCode, Program__c, User__c FROM CPC_Program_Access__c WHERE User__c =: userId WITH USER_MODE];
        List<String> programListIDs = new List<String>();
        
        for(CPC_Program_Access__c programAccessRecord : programAccessList) {
            programListIDs.add(programAccessRecord.Program__c);
        }

        //List<Account> availablePrograms = [SELECT ID, Name, SOURCE__c, AccountNumber, CurrencyIsoCode, Language_Preference_TSYS__c, Product_Type_TSYS__c FROM Account WHERE recordtype.developername=:programType AND Product_Type_TSYS__c =: prodType WITH SECURITY_ENFORCED];
        List<Account> availablePrograms = [SELECT ID, Name, SOURCE__c, AccountNumber, CurrencyIsoCode, Language_Preference_TSYS__c, Product_Type_TSYS__c FROM Account WHERE recordtype.developername=:programType AND Product_Type_TSYS__c =: prodType AND Id IN: programListIDs WITH USER_MODE];
        
        if (availablePrograms.isEmpty()) {
            System.debug('The program list is empty');
        } else {
            for (Account a : availablePrograms) {
                tempSource = a.SOURCE__c;
                if ( tempSource != null && tempSource.startsWith('TSYS') ) {
                    List<String> parts = tempSource.split('_');
                    a.SOURCE__c = parts[parts.size()-1];
                }
            }
        }
        return availablePrograms;
    }

    @AuraEnabled
    public static List<cpc_Order_Temp__c> getOrderNumbers(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String searchTerm = String.valueOf(paramMap.get('searchTerm'));
        List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
        if(!String.isBlank(searchTerm)) {
            orders =  gc_CPC_GetDealers.getOrdersHelper(searchTerm);
        }
        return orders;
    }

    @AuraEnabled 
    public static List<gc_CPC_GetDealers.WrapOrderReport> getFilteredData( String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        
        List<String> programsList = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('programsList')),List<String>.Class);
		List<String> dealersList = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('dealersList')),List<String>.Class);
		List<String> statusList = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('statusList')),List<String>.Class);
		List<String> orderNumberList = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('orderNumberList')),List<String>.Class);
        
        String dateStrStartDate=paramMap.get('startDate') !=null ? String.valueOf(paramMap.get('startDate')):null; // yyyy-mm-dd;
        if(dateStrStartDate!=null){
            List<String> dateStrAttributes = dateStrStartDate?.split('-'); // split dateStr into attributes list => ['yyyy','mm','dd']
            if(dateStrAttributes.size()!=3){ // means invalid date 
                throw new AuraHandledException('Invalid Date Start Date');
            }
            dateStrStartDate = dateStrAttributes[1]+'/'+dateStrAttributes[2]+'/'+dateStrAttributes[0]; // mm/dd/yyyy
        }
        Date startDate = dateStrStartDate !=null ? Date.parse(dateStrStartDate):null; // parse dateSTr to Date Object 
        
        String dateStrEndDate=paramMap.get('endDate') !=null ? String.valueOf(paramMap.get('endDate')):null; // yyyy-mm-dd;
        if(dateStrEndDate!=null){
            List<String> dateStrAttributes = dateStrEndDate?.split('-'); // split dateStr into attributes list => ['yyyy','mm','dd']
            if(dateStrAttributes.size()!=3){ // means invalid date 
                throw new AuraHandledException('Invalid Date End Date');
            }
            dateStrEndDate = dateStrAttributes[1]+'/'+dateStrAttributes[2]+'/'+dateStrAttributes[0]; // mm/dd/yyyy
        }
        Date endDate = dateStrEndDate !=null ? Date.parse(dateStrEndDate):null; // parse dateSTr to Date Object 
        return gc_CPC_GetDealers.getFilteredData(programsList, dealersList, statusList, startDate, endDate, orderNumberList);

    } 

    @AuraEnabled(cacheable = true)
    public static String metaDealerRecordId(){
        try {
            String recordTypeName = [SELECT MasterLabel, DeveloperName FROM gc_CPC_OrderRecordType__mdt WHERE MasterLabel = 'Certificate' LIMIT 1][0].DeveloperName;
            // String dealerRecordId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName =: recordTypeName LIMIT 1][0].Id;
            Id dealerRecordId = Schema.SObjectType.cpc_Order_Temp__c.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
       
            return dealerRecordId;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}