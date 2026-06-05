public with sharing class GC_CPC_TransactionsController {
    
    @AuraEnabled
    // 52350   
    public static List<CPC_Prepaid_Credit_Transaction__c> getTransactionsRecord(String token) {
        try{
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            Map<String, Object> payloadMap;
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            
            
            // Extract and cast the values
            String orderNumber = (String) payloadMap.get('orderNumber');
            String transactingAccountNumber = (String) payloadMap.get('transactingAccountNumber');
            String dealerCustomerNumber = (String) payloadMap.get('dealerCustomerNumber');
            String dealerInvoiceNumber = (String) payloadMap.get('dealerInvoiceNumber');
            String myLocation = (String) payloadMap.get('myLocation');
            String allLocation = (String) payloadMap.get('allLocation');
            //System.debug('***startDate: ' + payloadMap.get('startDate'));
            Date startDate = Date.valueOf(payloadMap.get('startDate')+'T00:00:00.000Z');
            Date endDate = Date.valueOf(payloadMap.get('endDate')+'T00:00:00.000Z');
            //Date endDate = (Date) payloadMap.get('endDate');
            
            //System.debug('[#] startDate: ' + startDate);
            //System.debug('[#] endtDate: ' + endDate);
            
            String query;
            Date filterStartDate = startDate;
            Date filterEndDate = endDate;
            Date currentStartDate;
            Date currentEndDate;
            
            List<String> fieldsToQuery = new List<String>{
                'Id',
                    'Name',
                    'CurrencyIsoCode',
                    'CPC_Prepaid_Credit__r.Name',
                    'CPC_Transacting_Account_Name__c',
                    'CPC_Transacting_Account_Number__c',
                    'CPC_Transaction_Date__c',
                    'CPC_Transaction_Type__c',
                    'CPC_Transaction_Amount__c',
                    'CPC_Prepaid_Credit_POS_Order__c',
                    'CPC_Prepaid_Credit_POS_Order__r.Name',
                    'CPC_Prepaid_Credit__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Customer_Number__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Code__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Location_Code__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Amount__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Type__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Work_Order_Number__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Origination_System__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_POS_Order_Spent_Amount__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Transacting_Account_Name__c',
                    'CPC_Prepaid_Credit_POS_Order__r.CPC_Transacting_Contact_Name__c',
                    'CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c',
                    'CPC_Prepaid_Credit_POS_Order__r.Creator_Name__c'
                    };
                        
                        List<String> conditionsDate = new List<String>{};
                            if(startDate!=null){
                                currentStartDate = filterStartDate;
                                //System.debug('[#] StartDate: '+currentStartDate);
                                conditionsDate.add('CPC_Transaction_Date__c >=: currentStartDate');
                            }
            if(endDate!=null){
                currentEndDate = filterEndDate;
                conditionsDate.add('CPC_Transaction_Date__c <=: currentEndDate');
            }
            
            List<String> conditions = new List<String>{};
                if(orderNumber!=null){
                    conditions.add('CPC_Prepaid_Credit_POS_Order__r.Name = :orderNumber');
                }
            if(transactingAccountNumber!=null){
                conditions.add('CPC_Transacting_Account_Number__c = :transactingAccountNumber');
            }
            if(dealerCustomerNumber!=null){
                conditions.add('CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Customer_Number__c = :dealerCustomerNumber');
            }
            if(dealerInvoiceNumber!=null){
                conditions.add('CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c = :dealerInvoiceNumber');
            }
            if(myLocation!=null){
                conditions.add('CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Location_Code__c = :myLocation');
            }
            if(allLocation!=null){
                conditions.add('CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Code__c = :allLocation');
            }
            if(currentStartDate!=null && currentEndDate!=null){
                conditions.add('(CPC_Transaction_Date__c >=: currentStartDate AND CPC_Transaction_Date__c <=: currentEndDate)');
            }
            
            String filterConditions;
            if(conditions.size() > 0 || conditionsDate.size() > 0){
                filterConditions = 'String.join(conditionsDate, \' AND \') + OR + String.join(conditions, \' OR \')';
            }
            
            //System.debug('[#] myLocation/allLocation: '+ myLocation+'/'+allLocation);
            //System.debug('[#] StartDate/EndDate: '+ currentStartDate+'/'+currentEndDate);
            //System.debug('[#] conditions: '+conditions.size());
            if(filterConditions != null){
                query = 'SELECT ' + String.join(fieldsToQuery, ', ') + ' FROM CPC_Prepaid_Credit_Transaction__c WHERE ' + String.join(conditions, ' AND ')+ ' ORDER BY CPC_Transaction_Date__c DESC';
            }else{
                query = 'SELECT ' + String.join(fieldsToQuery, ', ') + ' FROM CPC_Prepaid_Credit_Transaction__c';
            }
            
            System.debug('[#] query:' + query);
            List<CPC_Prepaid_Credit_Transaction__c> records = Database.query(String.escapeSingleQuotes(query));
            return records;
        }
        catch(exception e){
            system.debug('**excep**'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    // 52350   
    public static List<Contact> getLocation(Id contactId){
        try{
            contactId = String.escapeSingleQuotes(contactId);
            if(String.isNotBlank(contactId)){
                List<sObject> accCheck = AccessControllUtil.AccessCheck(contactId);
                if(accCheck.size() == 0){
                    throw new AuraHandledException('Insufficient Permission.');
                }
            }
            
            String query;
            //String idContact = '\''+contactId+'\'';
            List<String> fieldsTOQuery= new List<String>{
                'Id',
                    // 'contact.Account.name',
                    // 'Dealer_Location__c',
                    'contact.Dealer_Location__r.name',
                    'contact.Account.Dealer_Code_del__c'
                    };
                        query = 'SELECT ' + String.join(fieldsToQuery, ', ') + ' FROM Contact WHERE Id = :contactId';
            // System.debug('Query: '+ query);
            List<Contact> records = Database.query(String.escapeSingleQuotes(query));
            return records;
            
        }
        catch(exception ex){
            system.debug('**excep**'+ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
        
    }
    
    @AuraEnabled
    public static String getSupportPhoneNumber(String countryCode) {
        try{
            String userCountryCode;
            if (String.isNotBlank(countryCode)) {
                userCountryCode = countryCode;
            } else {
                // Get the settings for the current country
                String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
                userCountryCode = GC_Utility.getCountryCode(locale);
            }
            return new SupportPhoneUtil().getSupportPhoneNumberShare(userCountryCode);
        }
        catch(exception ex){
            system.debug('**excep**'+ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
        
    }
    
    @AuraEnabled
    // 52350
    public static void returnTransactions(Id orderId) {
        try{
            orderId = String.escapeSingleQuotes(orderId);
            if(String.isNotBlank(orderId)){
                List<sObject> accCheck = AccessControllUtil.AccessCheck(orderId);
                if(accCheck.size() == 0){
                    throw new AuraHandledException('Insufficient Permission.');
                }
            }
            
            
            // Create a new Cat Credit Transaction on the same POS Order
            // for the inverse amount of each item within the POS Order
            for (
                CPC_Prepaid_Credit_Transaction__c purchasedXaction : [
                    SELECT Source__c,
                    CurrencyIsoCode,
                    CPC_Prepaid_Credit__c,
                    CPC_Prepaid_Credit_POS_Order__c,
                    CPC_Transacting_Account_Name__c,
                    CPC_Transacting_Account_Number__c,
                    CPC_Transaction_Amount__c,
                    CPC_Prepaid_Credit_Balance_Remaining__c
                    FROM CPC_Prepaid_Credit_Transaction__c
                    WHERE CPC_Prepaid_Credit_POS_Order__c = :orderId
                    AND CPC_Transaction_Type__c = 'PURCHASE'
                ]
            ) {
                Decimal transactionAmount = purchasedXaction.CPC_Transaction_Amount__c;
                Decimal remainingCreditBalance = purchasedXaction.CPC_Prepaid_Credit_Balance_Remaining__c - transactionAmount;
                
                CPC_Prepaid_Credit_Transaction__c xaction = new CPC_Prepaid_Credit_Transaction__c(
                    CurrencyIsoCode = purchasedXaction.CurrencyIsoCode,
                    Source__c = purchasedXaction.Source__c,
                    CPC_Prepaid_Credit__c = purchasedXaction.CPC_Prepaid_Credit__c,
                    CPC_Prepaid_Credit_POS_Order__c = purchasedXaction.CPC_Prepaid_Credit_POS_Order__c,
                    CPC_Transacting_Account_Name__c = purchasedXaction.CPC_Transacting_Account_Name__c,
                    CPC_Transacting_Account_Number__c = purchasedXaction.CPC_Transacting_Account_Number__c,
                    CPC_Transaction_Amount__c = -1 * transactionAmount.setScale(2, RoundingMode.HALF_UP),  // Insert as inverse // US 47156;
                    CPC_Prepaid_Credit_Balance_Remaining__c = remainingCreditBalance,
                    CPC_Transaction_Date__c = Date.today(),
                    CPC_Transaction_Type__c = 'RETURN'
                    // TODO: Populate other fields later if needed
                );
                
                // Insert Cat Credit Transaction
                new TransactionUtil().createTransactionShare(xaction);
            }
        }catch(exception ex){
            system.debug('**excep**'+ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
        
    }
    
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class SupportPhoneUtil {
        private String getSupportPhoneNumberShare(String countryCode) {
            try {
                TA_Country__c userCountry = [
                    SELECT Name, Country_Code__c, GC_CA_Commercial_Account_Phone__c
                    FROM TA_Country__c
                    WHERE Name = :String.escapeSingleQuotes(countryCode) OR Country_Code__c = :String.escapeSingleQuotes(countryCode)
                    LIMIT 1
                ];
                return userCountry.GC_CA_Commercial_Account_Phone__c;
            } catch(Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            } 
        }
    }
    
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class TransactionUtil {
        private void createTransactionShare(CPC_Prepaid_Credit_Transaction__c xaction) {
            Database.SaveResult result = Database.insert(xaction, false);
            if (!result.isSuccess()) {
                String errorMessage = '';
                for(Database.Error err : result.getErrors()) {
                    errorMessage += 'Fields: ' + err.getFields() + ', ';
                    errorMessage += 'Message: ' + err.getMessage() + ', ';
                    errorMessage += 'Status: ' + err.getStatusCode() + ', ';
                }
                errorMessage += 'END';
                throw new AuraHandledException(errorMessage);
            }
        }
    }
    
}