public with sharing class GC_CA_ApplyCreditsRequestController {
    public static final String APPLY_BELOW_CRDIT = 'Please apply the below credit:';
    public static final String TO_BELOW_INVOICE = 'to the below invoice:';
    
    @AuraEnabled
    public static String createCase(String caseData) {
        String response;
        try {
            //Parse JSON caseData to a Map<String, Object>
            Map<String, Object> caseDataMap = (Map<String, Object>)JSON.deserializeUntyped(caseData);
            System.debug('Case Data:'+ caseDataMap);
            String userId = getValue('userId', caseDataMap) != null ? String.valueOf(getValue('userId', caseDataMap)) : userInfo.getUserId();
            User usr = [Select Id, ContactId, Email FROM User WHERE Id =: userId WITH USER_MODE LIMIT 1];
            String contactId;
            String webEmail;
            
            if(usr != null){
                contactId = usr.ContactId;
                webEmail = usr.Email;
            }
            
            //Create Case
            List<Case> cases = new List<Case>();
            Case c = new Case();
            c.OwnerId = [Select Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'NABC_CFCA_Cash' LIMIT 1].Id;
            c.RecordTypeId = AdminUtility.getAccountRecordTypeId('Portfolio_Management');
            c.Type = 'Cash Apps Instructions';
            //Payment Posting Instructions
            c.Sub_Type__c = 'Check Posting Instructions';
            c.Status  = 'Open';
            c.Priority = 'Medium';
            c.Country__c = 'US';
            c.Subject = 'Apply Credits Request';
            c.Description = buildCaseDescription('items', caseDataMap);
            c.AccountId = getValue('accountId', caseDataMap) != null ? String.valueOf(getValue('accountId', caseDataMap)) : null;
            c.ContactId = contactId;
            c.SuppliedEmail = webEmail;
            c.Origin = 'Portal';
            Decimal total = getValue('total', caseDataMap) != null ? (Decimal)getValue('total', caseDataMap) : null;
            c.Amount_Due__c = total;
            System.debug('Case:'+c);
            cases.add(c);
            if(Schema.SObjectType.Case.isCreateable()){
                SObjectAccessDecision securityDecisionAccount = Security.stripInaccessible(AccessType.CREATABLE, cases);
                insert securityDecisionAccount.getRecords();
                System.debug(securityDecisionAccount.getRecords());
                response = 'Success: Case Created.';
            }
        } catch (Exception e) {
            String errorMsg = e.getMessage();
            System.debug('Exception:'+ e.getMessage() + ' Stack Trace:'+ e.getStackTraceString());
            throw new AuraHandledException(ErrorMsg);
        }
        return response;
    }
    public Static Object getValue(String key, Map<String, Object> caseDataMap){
        Object value = caseDataMap.containsKey(key) ? caseDataMap.get(key) : null;
        return value;
    }
    
    public Static String buildCaseDescription(String key, Map<String, Object> caseDataMap) {
        String description = '';
        List<Object> items = (List<Object>)getValue(key, caseDataMap);
        String lineBreak = '\n';
        if(items != null){
            for(Object item: items){
                Map<String, Object> itemMap = (Map<String, Object>)item;
                System.debug('itemMap: '+itemMap);
                String paymentFrom = getValue('PaymentOrCreditName', itemMap) != null ? String.valueOf(getValue('PaymentOrCreditName', itemMap)) : '';
                String postDate = getValue('PostDate', itemMap) != null ? String.valueOf(getValue('PostDate', itemMap)) : '';
                String invoiceNumber = getValue('InvoiceNumber', itemMap) != null ? String.valueOf(getValue('InvoiceNumber', itemMap)) : '';
                String amountApplied = getValue('AmountApplied', itemMap) != null ? String.valueOf(getValue('AmountApplied', itemMap)) : '';
                
                String pendingCreditDetails = APPLY_BELOW_CRDIT + lineBreak + paymentFrom + lineBreak + TO_BELOW_INVOICE + lineBreak + postDate + ' ' + invoiceNumber + ' ' + amountApplied;
                
                description = description + pendingCreditDetails + lineBreak + lineBreak;
            }
            description = description.removeEndIgnoreCase(lineBreak);
            description = description.removeEndIgnoreCase(lineBreak);
        }
        System.debug('Case Description:'+ description);
        return description;
    }
    
    @AuraEnabled
    public static List<Case> fetchApplyCreditsOpenCases(String accountId) {
        try {
            List<Case> applyCreditOpenCases = new List<Case>();
            String OwnerId = [Select Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'NABC_CFCA_Cash' LIMIT 1].Id;
            String RecordTypeId = AdminUtility.getAccountRecordTypeId('Portfolio_Management');
            
            applyCreditOpenCases = [Select Id FROM Case WHERE Status = 'Open' AND OwnerId =: OwnerId AND AccountId =: accountId AND Type = 'Cash Apps Instructions' AND Sub_Type__c = 'Check Posting Instructions' AND Origin = 'Portal' WITH USER_MODE];
            return applyCreditOpenCases;
        } catch (Exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    } 
}