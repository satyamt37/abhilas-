public with sharing class GC_INS_CustomerDetailsController {
   
    public static Boolean isDealerUser = GC_Utility.isDealerPortalUser();
    public static Boolean isInternalUser = GC_Utility.isInternalPortalUser();
    public static Boolean isCustomerUser = GC_Utility.isCustomerPortalUser();
    public static Boolean isProspectUser = GC_Utility.isProspectivePortalUser();
    public static Boolean throwException = false;
    
    @AuraEnabled(cacheable=true)
	public static List<Account> searchByDealerName(String searchString) {
        searchString = String.escapeSingleQuotes(searchString); 
		List<Account> dealerSearchResp = new List<Account> ();
        GC_INS_CustomerDetailsController.searchUtility su = new GC_INS_CustomerDetailsController.searchUtility();
        try {
            dealerSearchResp = su.customerSearchByDealerName(searchString);
        } catch(System.Exception e) {  
            System.debug('ERROR: ' + e);  
            throw new AuraHandledException(e.getMessage());  
        }
        return dealerSearchResp;
	}
    
    @AuraEnabled(cacheable=true)
	public static List<Account> getCustomerSearchResults(String searchString){
        GC_INS_CustomerDetailsController.searchUtility su = new GC_INS_CustomerDetailsController.searchUtility();
        List<Account> customerResults = new List<Account>();
        try {
            if(isDealerUser || isInternalUser){ 
                customerResults = su.searchByCustomerName(searchString);
            }
        } catch(System.Exception e){
            System.debug('ERROR: ' + e);  
            throw new AuraHandledException(e.getMessage());
        }
		return customerResults;
	}

    @AuraEnabled(cacheable=true)
	public static Account getCustomerDetails(Id custId){
        GC_INS_CustomerDetailsController.searchUtility su = new GC_INS_CustomerDetailsController.searchUtility();
        Account result = new Account();
        try{
            if(isDealerUser || isInternalUser){ 
                result = su.getCustomerById(custId);
            }
        } catch(System.Exception e){
            System.debug('ERROR: ' + e);  
            throw new AuraHandledException(e.getMessage());
        }
		return result;
	}

    //retreive Contacts related to an Account
    @AuraEnabled(cacheable=true)
	public static List<Contact> getContacts(String token){
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
		// system.debug(decryptedString + 'decryptedString');
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        system.debug(payloadMap + 'payloadMap');
		// Extract and cast the values
        Id accountId = (Id) payloadMap.get('accId');
        
        GC_INS_CustomerDetailsController.searchUtility su = new GC_INS_CustomerDetailsController.searchUtility();
        List<Contact> result = new List<Contact>();
        try{
            result = su.getAccountContacts(accountId);
        } catch(System.Exception e){
            System.debug('ERROR: ' + e);  
            throw new AuraHandledException(e.getMessage());
        }
		return result;
	}
    
    // without sharing utility class to handle accounts/contacts not being shared with certain users
    private without sharing class searchUtility {
        private List<Account> customerSearchByDealerName(String searchString){
            List<Account> dealerSearchResp;
            // default query to run in USER_MODE to override without sharing and enforce security
            System.AccessLevel searchLevel = System.AccessLevel.USER_MODE;
            if(isCustomerUser || isProspectUser){
                // use system mode for customers/prospects since they don't have access to dealer accounts
                searchLevel = System.AccessLevel.SYSTEM_MODE;
            }
            if(searchString!=null) {
                try {
                    if(Test.isRunningTest() && throwException){
                        throw new AuraHandledException('testing exception');
                    }
                    Map<String,Object> bindMap = new Map<String,Object>{
                        'searchString' => '%' + String.escapeSingleQuotes(searchString) + '%',
                        // our conditionals ensure we are only returning the kinds of accounts we want
                        'dealerSearchSourceDB' => GC_INS_Utility.dealerSearchSourceDB,
                        'unisonDealerRecordTypeId' => GC_INS_Utility.unisonDealerRecordTypeId
                    };
                    String queryString = 'SELECT Id,Name, Dealer_Code_Del__c, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone ' + 
                        ' FROM Account WHERE (Name LIKE :searchString AND SOURCE__c =:dealerSearchSourceDB AND RecordTypeId = :unisonDealerRecordTypeId)'
                    ;
                    dealerSearchResp = (List<Account>) Database.queryWithBinds(queryString, bindMap, searchLevel);
                } catch(System.Exception e) {  
                    System.debug('ERROR: '+ e);  
                    throw new AuraHandledException(e.getMessage()); 
                }
            }
            return dealerSearchResp;
        }

        private List<Account> searchByCustomerName(String searchString) {
            List<Account> customerList = new List<Account>();
            // default query to run in USER_MODE to override without sharing and enforce security
            System.AccessLevel searchLevel = System.AccessLevel.USER_MODE;
            try {
                if(Test.isRunningTest() && throwException){
                    throw new AuraHandledException('testing exception');
                }
                searchString = '%' + String.escapeSingleQuotes(searchString) + '%';
                String unisonCustomerRecordTypeId = String.escapeSingleQuotes(GC_INS_Utility.unisonCustomerRecordTypeId.toString());
                String customerSearchSourceDB = String.escapeSingleQuotes(GC_INS_Utility.customerSearchSourceDB);
                String insProspectRecTypeId = String.escapeSingleQuotes(GC_INS_Utility.insProspectRecTypeId.toString());
                String queryString = 'FIND \'' + searchString + '\' IN NAME FIELDS ' +
                    ' RETURNING Account(Name, Id, RecordTypeID, RecordType.DeveloperName, Phone, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, ' +
                        ' Account_Ship_To_City__c, Account_Ship_To_State_Province__c, SOURCE__c, Account_Ship_To_Zip_Postal_Code__c' + 
                    ' WHERE ( RecordTypeID = \'' + unisonCustomerRecordTypeId + '\' AND SOURCE__c = \'' + customerSearchSourceDB + '\' ) ' +
                        ' OR ( RecordTypeID = \'' + insProspectRecTypeId + '\' AND Account_Ship_To_Country__c = \'US\' ) ' +
                    ' ORDER BY Name, RecordType.DeveloperName ASC NULLS LAST) '
                ;
                List<List<SObject>> searchList = Search.query(queryString, searchLevel);
                customerList = ((List<Account>)searchList[0]);
            } catch( System.Exception e) {  
                System.debug('ERROR: '+ e);  
                throw new AuraHandledException(e.getMessage());
            } 
    
            return customerList;
        }

        private Account getCustomerById(Id custId) {
            Account results = new Account();
            // default query to run in USER_MODE to override without sharing and enforce security
            System.AccessLevel searchLevel = System.AccessLevel.USER_MODE;

            try {
                if(Test.isRunningTest() && throwException){
                    throw new AuraHandledException('testing exception');
                }
                if(custId != null){
                    Map<String,Object> bindMap = new Map<String,Object>{
                        'custId' => String.escapeSingleQuotes(custId),
                        // our conditionals ensure we are only returning the kinds of accounts we want
                        'customerSearchSourceDB' => GC_INS_Utility.customerSearchSourceDB,
                        'unisonCustomerRecordTypeId' => GC_INS_Utility.unisonCustomerRecordTypeId,
                        'insProspectRecTypeId' => GC_INS_Utility.insProspectRecTypeId,
                        'acctShipToCountry' => 'US'
                    };
                    
                    String queryString = 'SELECT Id, RecordType.Name, SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c, Account_Ship_To_State_Province__c, ' + 
                        ' Account_Ship_To_Zip_Postal_Code__c, Account_Ship_To_Country__c, Account_AR_Address__c, Account_AR_City__c, Account_AR_State__c, Account_AR_Zip__c, Account_AR_Country__c, ' + 
                        ' Business_Type__c, Cust_DBA__c FROM Account WHERE Id = :custId AND ( ' + 
                        '   ( RecordTypeID = :unisonCustomerRecordTypeId  AND SOURCE__c = :customerSearchSourceDB ) ' +
                        '    OR ( RecordTypeID = :insProspectRecTypeId AND Account_Ship_To_Country__c = :acctShipToCountry ) ' +
                        ' )'
                    ;
                    results = Database.queryWithBinds(queryString, bindMap, searchLevel);
                }
            } catch(System.Exception e) {
                System.debug('ERROR: '+ e);  
                throw new AuraHandledException(e.getMessage()); 
            }
            return results;
        }

        private List<Contact> getAccountContacts(Id accId) {
            List<Contact> results = new List<Contact>();
            try {
                if(Test.isRunningTest() && throwException){
                    throw new AuraHandledException('testing exception');
                }
                if(accId!=null){
                    // our conditionals ensure we are only returning the kinds of accounts we want
                    String customerSearchSourceDB = GC_INS_Utility.customerSearchSourceDB;
                    String unisonCustomerRecordTypeId = GC_INS_Utility.unisonCustomerRecordTypeId;
                    String insProspectRecTypeId = GC_INS_Utility.insProspectRecTypeId;
                    String acctShipToCountry = 'US';
                    
                    List<Account> acc = [
                        SELECT Id FROM Account WHERE Id = :String.escapeSingleQuotes(accId) AND (
                            ( RecordTypeID = :unisonCustomerRecordTypeId AND SOURCE__c = :customerSearchSourceDB )
                         OR ( RecordTypeID = :insProspectRecTypeId )
                        )
                        WITH USER_MODE // validate access to the passed in account
                    ];
                    if(acc.isEmpty()){
                        throw new AuraHandledException(System.Label.GC_INS_Validation_Error);
                    }
                    // we run the contact query in system mode because customer users don't have access to related account contact records
                    // this is a Salesforce limitation meant for enhanced security
                    // we're using SECURITY_ENFORCED to enforce FLS
                    results = [
                        SELECT Id, FirstName, LastName, Email, Phone, MobilePhone, AccountId 
                        FROM Contact WHERE AccountId = :acc[0].Id WITH SECURITY_ENFORCED
                    ];
                }
            } catch(System.Exception e) {
                System.debug('ERROR: '+ e);
                System.debug(e.getLineNumber());
                throw new AuraHandledException(e.getMessage()); 
            }
            return results;
        }
    }
}