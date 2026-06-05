/*<!--
-
- 22 MAR 2026   Migration to Loyalty Cloud              Migrated from CPC to LoyaltyLedger/TransactionJournal
                                                         Removed CAT Card TSYS methods (getCreditAvailable, getCredit, block codes)
                                                         Updated getPrepaidCredits to getLoyaltyCredits
-->*/
public with sharing class GACCA_POS_SearchController {
    public static String availableBalance = '';

    public class ValueWrapper {
        public String type;
        public String value;
    }

    public class ConstraintWrapper {
        public String fieldPath;
        public String operator;
        public ValueWrapper value;
    }

    @AuraEnabled(cacheable=true)
    // New search method specifically for Loyalty Account Type accounts
    // Searches by Account Name or AccountNumber with GC_Record_Type__c filter
    public static List<Account> searchLoyaltyAccounts(String searchKey) {
        if (String.isBlank(searchKey)) {
            return new List<Account>();
        }

        String searchPattern = '%' + String.escapeSingleQuotes(searchKey) + '%';
        
        try {
            /* DEBUG CODE - COMMENTED OUT FOR PRODUCTION
            // DEBUG: First, check what accounts exist without GC_Record_Type__c filter
            List<Account> allAccounts = [
                SELECT Id, Name, AccountNumber, GC_Record_Type__c
                FROM Account
                WHERE (Name LIKE :searchPattern OR AccountNumber LIKE :searchPattern)
                WITH USER_MODE
                LIMIT 20
            ];
            System.debug('DEBUG searchLoyaltyAccounts - Search Pattern: ' + searchPattern);
            System.debug('DEBUG searchLoyaltyAccounts - All matching accounts (no filter): ' + allAccounts.size());
            for(Account acc : allAccounts) {
                System.debug('  - Account: ' + acc.Name + ' | AccountNumber: ' + acc.AccountNumber + ' | GC_Record_Type__c: ' + acc.GC_Record_Type__c);
            }
            END DEBUG CODE */
            
            // Query with GC_Record_Type__c filter
            List<Account> accounts = [
                SELECT Id, 
                       Name,
                       AccountNumber,
                       Corporate_Name__c,
                       RR_Loyalty_Account_Number__c,
                       Account_Addressee_Name__c,
                       BillingAddress,
                       GC_Record_Type__c
                FROM Account
                WHERE GC_Record_Type__c = 'Loyalty_Account_Type'
                  AND (Name LIKE :searchPattern 
                       OR AccountNumber LIKE :searchPattern)
                WITH USER_MODE
                ORDER BY Name
                LIMIT 10
            ];
            
            System.debug('searchLoyaltyAccounts - Accounts found: ' + accounts.size());
            
            return accounts;
        } catch (Exception e) {
            System.debug('Error searching Loyalty Accounts: ' + e.getMessage());
            throw new AuraHandledException('Error searching accounts: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<sObject> search(
        String base,
        String query,
        List<String> fieldArray,
        String serializedConstraintArray
    ) {       
        // System.debug('base: ' + base);
        // System.debug('query: ' + query);
        // System.debug('fields: ' + fieldArray);
        // System.debug('constraints (serialized): ' + serializedConstraintArray);

        // Early exit
        if (base == '' || fieldArray.size() == 0 || query == '') {
            return null;
        }

        List<ConstraintWrapper> constraintArray = new List<ConstraintWrapper>();
        if (String.isNotBlank(serializedConstraintArray)) {
            constraintArray = (List<ConstraintWrapper>)System.JSON.deserialize(serializedConstraintArray, List<ConstraintWrapper>.class);
        }

         System.debug('constraints: ' + constraintArray);

        // Start building query
        String key = '%' + query + '%';
        String cmd = base;

        // Build where clause, skip if invalid
        if (cmd.indexOf(' WHERE') == -1) {
            cmd += ' WHERE ';
        }

        // Populate constraints in the binding map
        Map<String, Object> constraintBindMap = new Map<String, Object>{'key' => key};
        if (constraintArray.size() > 0) {
            for (Integer i = 0; i < constraintArray.size(); i++) {
                String constraintBindKey = 'constraintBindKey' + String.ValueOf(i);
                ConstraintWrapper constraintWrap = constraintArray[i];
                cmd += constraintWrap.fieldPath + ' ' + constraintWrap.operator + ' ';
                if (constraintWrap.operator.trim().toLowerCase() == 'in') {
                    ValueWrapper valueWrap = constraintWrap.value;
                    if (valueWrap.type.trim().toLowerCase() == 'list<string>') {
                        List<String> valueList = valueWrap.value.removeStart('[').removeEnd(']').trim().split('\\s*,\\s*');
                        constraintBindMap.put(constraintBindKey, valueList);
                        cmd += ':' + constraintBindKey;
                    } else {
                        throw new AuraHandledException(
                            'Unsupported type of constraint value with \'' +
                            constraintWrap.operator + '\' operator: ' + valueWrap.type
                        );
                    }
                } else {
                    if (constraintWrap.value == null) {
                        cmd += 'null';
                    } else {
                        ValueWrapper valueWrap = constraintWrap.value;
                        if (valueWrap.type.trim().toLowerCase() == 'string') {
                            constraintBindMap.put(constraintBindKey, valueWrap.value);
                            cmd += ':' + constraintBindKey;
                        }else if(valueWrap.type.trim().toLowerCase() == 'boolean'){
                            constraintBindMap.put(constraintBindKey, valueWrap.value);
                            cmd += boolean.valueOf(constraintBindKey);
                        }
                        else {
                            throw new AuraHandledException(
                                'Unsupported type of constraint value with \'' +
                                constraintWrap.operator + '\' operator: ' + valueWrap.type
                            );
                        }
                    }
                }
                cmd += ' AND ';
            }
            cmd += '(';
        }

        // Now, add fields to query the given key
        List<String> searchArray = new List<String>();
        for (String field : fieldArray) {
            if ('ID' == field.trim().toUpperCase()) {
                continue;
            }
            searchArray.add(field + ' LIKE :key');
        }
        cmd += String.join(searchArray, ' OR ');
        
        if (constraintArray.size() > 0) {
            cmd += ')';
        }
        
        Integer lmt = 10; // -1 for no limit
        if (lmt > -1) {
            cmd += ' LIMIT ' + lmt;
        }

         //System.debug('constraintBindMap: ' + constraintBindMap);
         //System.debug('search: ' + cmd);
        string querySatized = String.escapeSingleQuotes(cmd);
         //system.debug('**querySatized**'+querySatized);
        List<Account> accountList =  Database.queryWithBinds(cmd, constraintBindMap, accesslevel.SYSTEM_MODE);
        // system.debug('**accountList**'+accountList);
        return accountList;
    }

    @AuraEnabled
    
    // Updated for Loyalty Cloud - returns member's total available balance
    // Simplified: Single member currency balance instead of multiple credits
    public static MemberBalanceWrapper getMemberBalance(Id accountID) {
        System.debug('===== getMemberBalance called with accountID: ' + accountID);
        accountID = String.escapeSingleQuotes(accountID);

        if(String.isNotBlank(accountID)){
            List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
            if(accCheck.size() == 0 && !Schema.sObjectType.Contact.isAccessible()){
                System.debug('ERROR: Insufficient Permission');
                throw new AuraHandledException('Insufficient Permission.');
            }
        }

        // Query LoyaltyProgramMember for this account
        // Returns single member with their currency balance
        System.debug('Querying LoyaltyProgramMember for AccountId: ' + accountID);
        List<LoyaltyProgramMember> members = [
            SELECT Id, 
                   MembershipNumber,
                   MemberStatus,
                   ContactId,
                   Contact.AccountId,
                   Contact.Account.Name
            FROM LoyaltyProgramMember
            WHERE AccountId = :accountID
              AND MemberStatus = 'Active'
            WITH USER_MODE
            LIMIT 1
        ];
        
        if(members.isEmpty()) {
            return null; // No active member found
        }
        
        LoyaltyProgramMember member = members[0];
        
        // Query member's currency balance for Points currency
        // Filter by Name = 'Points' to avoid querying LoyaltyProgramCurrency relationship
        // (which requires Read permission on LoyaltyProgramCurrency object)
        List<LoyaltyMemberCurrency> currencies = [
            SELECT Id, 
                   PointsBalance,
                   Name
            FROM LoyaltyMemberCurrency
            WHERE LoyaltyMemberId = :member.Id
              AND Name = 'Points'
            WITH USER_MODE
            LIMIT 1
        ];
        
        System.debug('Currencies found: ' + currencies.size());
        
        if(currencies.isEmpty()) {
            System.debug('No LoyaltyMemberCurrency found for memberId: ' + member.Id);
            return null; // No available balance
        }
        
        LoyaltyMemberCurrency memberCurrency = currencies[0];
        
        System.debug('Found LoyaltyMemberCurrency:');
        System.debug('  PointsBalance: ' + memberCurrency.PointsBalance);
        System.debug('  Currency Name: Points (hardcoded)');
        
        // Return wrapped balance data
        MemberBalanceWrapper wrapper = new MemberBalanceWrapper(
            member.Id,
            member.MembershipNumber,
            member.Contact.Account.Name,
            null, // programName - not displayed in UI
            null, // currencyId - not used by Loyalty API (determined from MemberId and JournalType)
            memberCurrency.PointsBalance,
            'Points' // Hardcoded - no need to query LoyaltyProgramCurrency relationship
        );
        
        System.debug('Returning wrapper with memberId: ' + wrapper.memberId);
        System.debug('===== getMemberBalance completed successfully =====');
        
        return wrapper;
    }

    @AuraEnabled
    // Standard method to get loyalty balance using simple query structure
    public static Decimal getMemberBalanceStandard(Id accountID) {
        accountID = String.escapeSingleQuotes(accountID);

        if(String.isNotBlank(accountID)){
            List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
            if(accCheck.size() == 0 && !Schema.sObjectType.Contact.isAccessible()){
                throw new AuraHandledException('Insufficient Permission.');
            }
        }

        try {
            // Query LoyaltyProgramMember with Points balance
            List<LoyaltyProgramMember> members = [
                SELECT Id, 
                    (SELECT Id, PointsBalance
                     FROM Loyalty_Member_Currency 
                     WHERE Name = 'Points') 
                FROM LoyaltyProgramMember 
                WHERE AccountId = :accountID
                  AND MemberStatus = 'Active'
                WITH USER_MODE
                LIMIT 1
            ];
            
            System.debug('Members found: ' + members.size());
            
            if (members.isEmpty()) {
                System.debug('No LoyaltyProgramMember found for AccountId: ' + accountID);
                return 0;
            }
            
            System.debug('Loyalty_Member_Currency size: ' + members[0].Loyalty_Member_Currency.size());
            
            if (members[0].Loyalty_Member_Currency.isEmpty()) {
                System.debug('No Loyalty_Member_Currency found with Name = Points');
                return 0;
            }
            
            Decimal balance = members[0].Loyalty_Member_Currency[0].PointsBalance;
            System.debug('PointsBalance retrieved: ' + balance);
            
            return balance != null ? balance : 0;
        } catch (Exception e) {
            System.debug('Error getting member balance: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            return 0;
        }
    }

    @AuraEnabled
    //52349
    public static List<sObject> getCustomerContacts(Id accountID) {

    accountID = String.escapeSingleQuotes(accountID);
        
    if(String.isNotBlank(accountID)){
        List<sObject> accCheck = AccessControllUtil.AccessCheck(accountID);
        if(accCheck.size() == 0 && !Schema.sObjectType.Contact.isAccessible()){
           throw new AuraHandledException('Insufficient Permission.');
        }
    }

        // NOTE: accountID passed here has already been filterred as 'Prepaid_Credit_Account_Type'
        List<Contact> customerContacts = [
            SELECT Name
            FROM Contact
            WHERE AccountId = :accountID AND Inactive__c = False
            
        ];
        // for (Contact con : customerContacts) {
        //     System.debug('Customer Name: ' + con.Name);
        // }
        return (List<sObject>)customerContacts;
    }

    @AuraEnabled
    public static List<Account> getSubAccounts(List<Id> subAccountIdList, String sourceDatabase ) {
        try {
            List<Account> subAccounts = [
                SELECT Id,
                Name,
                AccountNumber,
                Account_Classification_TSYS__c,
                BillingAddress,
                Credit_Limit_CAFI_TSYS__c,
                Aggregate_Available_Credit_TSYS__c,
                Product_Type_TSYS__c,
                SOURCE__c, 
                Parent.Name, Parent.AccountNumber, Parent.Account_Classification_TSYS__c, Parent.BillingAddress, Parent.Credit_Limit_CAFI_TSYS__c, Parent.Aggregate_Available_Credit_TSYS__c, Parent.Product_Type_TSYS__c, Parent.SOURCE__c, 
                (SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c, BillingAddress, Credit_Limit_CAFI_TSYS__c, Aggregate_Available_Credit_TSYS__c, Product_Type_TSYS__c, SOURCE__c FROM ChildAccounts)
                FROM Account
                WHERE Id IN :subAccountIdList
                AND SOURCE__c = :sourceDatabase
                AND RecordType.Name = 'Commercial Account Type'
                AND Account_Classification_TSYS__c =: API_POS_Constants.SUB_ACCOUNT
                AND Product_Type_TSYS__c IN ('Statement Bill', 'Invoice Bill')
                //52349
                WITH USER_MODE
            ];
            return subAccounts;
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /* *32625 */
    @AuraEnabled
    /**
     * This method fetches the POS actions for a Selected dealer location in MCF POS UI.
     * 
     * @param selectedDealerLocation The dealer location for which POS actions are to be fetched.
     * @return A list of POS actions for the Selected dealer location in MCF POS UI.
     */
    public static List<String> getPOSActions(String selectedDealerLocation) {
        List<String> posActions;
        try {
            // Create an instance of GC_CPC_POS_AuthInputController to access its methods.
            GC_CPC_POS_AuthInputController authInputController = new GC_CPC_POS_AuthInputController();
            POS_Dealer_Locations__c selectedLocation = authInputController.getDealerLocationsController().getDealerLocation(selectedDealerLocation);
            //Check if the selected location is not null and it has POS actions.
            if(selectedLocation != null && selectedLocation.POS_Actions__c != null) {
                posActions = new List<String>();
                if(selectedLocation.POS_Actions__c.containsIgnoreCase(';')){
                    posActions = selectedLocation.POS_Actions__c.split(';');
                } else {
                    posActions.add(selectedLocation.POS_Actions__c);
                }
            }
            //Return the list of POS actions.
            return posActions;
        } catch(Exception e) {
            //handle any unexpected errors and provide a user-friendly error message.
            System.debug('Fetch POS Actions exception: '+e.getMessage() + ' Cause: ' + e.getCause() + ' Stack Trace: '+ e.getStackTraceString());
            throw new AuraHandledException(Label.GP_Unable_to_Process);
        }
    }

    /* CAT Card Methods Removed - Not applicable for Loyalty Cloud implementation */
    
    @AuraEnabled(cacheable=true)
    public static GC_CA_Country_API_Configuration__mdt getCountryAPIConfig(String countryName) {
        GC_CA_Country_API_Configuration__mdt obj  = [SELECT Id, DeveloperName, API_Service_Name__c, Database_Source__c FROM GC_CA_Country_API_Configuration__mdt WHERE DeveloperName =:countryName WITH USER_MODE LIMIT 1]; 
        return obj != null ? obj : null;
    }

    /* CAT Card Inner Classes and Methods Removed - Not applicable for Loyalty Cloud implementation */

    // Wrapper class for member balance data
    public class MemberBalanceWrapper {
        @AuraEnabled public Id memberId { get; set; }
        @AuraEnabled public String membershipNumber { get; set; }
        @AuraEnabled public String accountName { get; set; }
        @AuraEnabled public String programName { get; set; }
        @AuraEnabled public Id currencyId { get; set; }
        @AuraEnabled public Decimal availablePoints { get; set; }
        @AuraEnabled public String currencyName { get; set; }
        
        public MemberBalanceWrapper(
            Id mId, 
            String mNum, 
            String accName,
            String pName,
            Id cId, 
            Decimal pts, 
            String cName
        ) {
            this.memberId = mId;
            this.membershipNumber = mNum;
            this.accountName = accName;
            this.programName = pName;
            this.currencyId = cId;
            this.availablePoints = pts;
            this.currencyName = cName;
        }
    }
}