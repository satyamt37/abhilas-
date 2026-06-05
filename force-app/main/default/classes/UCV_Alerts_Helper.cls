/**
 * @description Helper class for UCV Alerts component. Runs in system context (without sharing)
 *              to query data across CCID-linked accounts regardless of user permissions.
 */
public without sharing class UCV_Alerts_Helper {
    
    // Record type constants
    private static final String RETAIL_RECORD_TYPE = 'Unison Customer Account Type';
    private static final String COMMERCIAL_RECORD_TYPE = 'Commercial Account Type';
    
    // Alert configuration constants
    private static final Integer NEARING_TERM_THRESHOLD_DAYS = 30;
    private static final Integer UPCOMING_DUE_THRESHOLD_DAYS = 15;
    
    // Wrapper class for record links displayed in the Record column
    public class RecordLink {
        @AuraEnabled public Id recordId;
        @AuraEnabled public String recordName;
        @AuraEnabled public String recordUrl;
        @AuraEnabled public String groupLabel;
        
        public RecordLink(Id recId, String recName, String groupLbl) {
            this.recordId = recId;
            this.recordName = recName;
            this.recordUrl = '/' + recId;
            this.groupLabel = groupLbl;
        }
    }
    
    // Wrapper class for a single alert row
    public class AlertWrapper implements Comparable {
        @AuraEnabled public String alertType;
        @AuraEnabled public String alertLabel;
        @AuraEnabled public String message;
        @AuraEnabled public List<RecordLink> records;
        @AuraEnabled public Integer sortOrder;
        
        public AlertWrapper(String alertType, String alertLabel, String message, Integer sortOrder) {
            this.alertType = alertType;
            this.alertLabel = alertLabel;
            this.message = message;
            this.sortOrder = sortOrder;
            this.records = new List<RecordLink>();
        }
        
        public Integer compareTo(Object compareTo) {
            AlertWrapper other = (AlertWrapper) compareTo;
            Integer thisSortOrder = this.sortOrder != null ? this.sortOrder : 999;
            Integer otherSortOrder = other.sortOrder != null ? other.sortOrder : 999;
            return thisSortOrder - otherSortOrder;
        }
    }
    
    // Gets all Account Ids linked by CCID with valid record types
    public static Set<Id> getLinkedAccountIds(String ccid) {
        Set<Id> accountIds = new Set<Id>();
        if (String.isBlank(ccid)) {
            return accountIds;
        }
        
        for (Account acc : [
            SELECT Id 
            FROM Account 
            WHERE RR_CCID__c = :ccid 
            AND RecordType.Name IN (:RETAIL_RECORD_TYPE, :COMMERCIAL_RECORD_TYPE)
            WITH SYSTEM_MODE
        ]) {
            accountIds.add(acc.Id);
        }
        return accountIds;
    }
    
    // Gets Retail Account IDs for the given CCID
    private static Set<Id> getRetailAccountIds(String ccid) {
        Set<Id> retailAccountIds = new Set<Id>();
        for (Account acc : [
            SELECT Id 
            FROM Account 
            WHERE RR_CCID__c = :ccid 
            AND RecordType.Name = :RETAIL_RECORD_TYPE
            WITH SYSTEM_MODE
        ]) {
            retailAccountIds.add(acc.Id);
        }
        return retailAccountIds;
    }
    
    /**
     * @description Gets Asset Service alert based on open Service Interval cases
     */
    public static AlertWrapper getAssetServiceAlert(String ccid) {
        if (String.isBlank(ccid)) {
            return null;
        }
        
        Set<Id> accountIds = getLinkedAccountIds(ccid);
        if (accountIds.isEmpty()) {
            return null;
        }
        
        List<Case> serviceCases = [
            SELECT Id, CaseNumber
            FROM Case
            WHERE AccountId IN :accountIds
            AND Type = 'Service Interval'
            AND Status IN ('Open', 'Pending')
            WITH SYSTEM_MODE
            ORDER BY CreatedDate ASC
        ];
        
        if (serviceCases.isEmpty()) {
            return null;
        }
        
        AlertWrapper alert = new AlertWrapper(
            'Asset_Service',
            'Asset Service',
            Label.UCV_Alert_AssetService_Message,
            1
        );
        
        for (Case c : serviceCases) {
            alert.records.add(new RecordLink(c.Id, c.CaseNumber, null));
        }
        
        return alert;
    }
    
    /**
     * @description Gets Nearing Term alert for Retail contracts approaching termination
     *              If total contracts > 10, shows unique account names instead of contract numbers
     */
    public static AlertWrapper getNearingTermAlert(String ccid) {
        if (String.isBlank(ccid)) {
            return null;
        }
        
        Date thresholdDate = Date.today().addDays(NEARING_TERM_THRESHOLD_DAYS);
        
        // Query Retail accounts with their nearing term contracts
        List<Account> retailAccounts = [
            SELECT Id, Name,
                (SELECT Id, Name, Book_Classification__c FROM Contracts__r 
                 WHERE Contract_Status__c = 'BOOKED' 
                 AND Termination_Date__c != null
                 AND Termination_Date__c <= :thresholdDate
                 AND Termination_Date__c >= :Date.today()
                 ORDER BY Termination_Date__c ASC)
            FROM Account
            WHERE RR_CCID__c = :ccid
            AND RecordType.Name = :RETAIL_RECORD_TYPE
            AND Is_Aftermarket_Account__c = false
            WITH SYSTEM_MODE
        ];
        
        // Count total contracts and collect book types per account
        Integer totalContracts = 0;
        Set<String> bookTypes = new Set<String>();
        Map<Id, Set<String>> accountToBookTypes = new Map<Id, Set<String>>();
        
        for (Account acc : retailAccounts) {
            if (acc.Contracts__r != null) {
                totalContracts += acc.Contracts__r.size();
                Set<String> accBookTypes = new Set<String>();
                for (Contract_c__c contract : acc.Contracts__r) {
                    String bookClass = contract.Book_Classification__c;
                    if (String.isNotBlank(bookClass)) {
                        if (bookClass.containsIgnoreCase('Loan')) {
                            bookTypes.add('Loan');
                            accBookTypes.add('Loan');
                        } else if (bookClass.containsIgnoreCase('Lease')) {
                            bookTypes.add('Lease');
                            accBookTypes.add('Lease');
                        }
                    }
                }
                accountToBookTypes.put(acc.Id, accBookTypes);
            }
        }
        
        if (totalContracts == 0) {
            return null;
        }
        
        // Build message with book classification
        String bookClassLabel = getBookClassificationLabel(bookTypes);
        String message = 'A ' + bookClassLabel + ' ' + Label.UCV_Alert_NearingTerm_Message;
        
        AlertWrapper alert = new AlertWrapper(
            'Nearing_Term',
            'Nearing Term',
            message,
            2
        );
        
        // Build records based on threshold
        if (totalContracts > PAST_DUE_CONTRACT_THRESHOLD) {
            // Show unique account names with Loan/Lease group labels
            for (Account acc : retailAccounts) {
                if (acc.Contracts__r != null && !acc.Contracts__r.isEmpty()) {
                    Set<String> accBookTypes = accountToBookTypes.get(acc.Id);
                    String groupLabel = getBookClassificationLabel(accBookTypes);
                    alert.records.add(new RecordLink(acc.Id, acc.Name, groupLabel));
                }
            }
        } else {
            // Show individual contracts grouped by Loan/Lease
            List<RecordLink> loanRecords = new List<RecordLink>();
            List<RecordLink> leaseRecords = new List<RecordLink>();
            List<RecordLink> otherRecords = new List<RecordLink>();
            
            for (Account acc : retailAccounts) {
                if (acc.Contracts__r != null) {
                    for (Contract_c__c contract : acc.Contracts__r) {
                        String bookClass = contract.Book_Classification__c;
                        if (String.isBlank(bookClass)) {
                            otherRecords.add(new RecordLink(contract.Id, contract.Name, null));
                        } else if (bookClass.containsIgnoreCase('Loan')) {
                            loanRecords.add(new RecordLink(contract.Id, contract.Name, 'Loans'));
                        } else if (bookClass.containsIgnoreCase('Lease')) {
                            leaseRecords.add(new RecordLink(contract.Id, contract.Name, 'Leases'));
                        } else {
                            otherRecords.add(new RecordLink(contract.Id, contract.Name, null));
                        }
                    }
                }
            }
            alert.records.addAll(loanRecords);
            alert.records.addAll(leaseRecords);
            alert.records.addAll(otherRecords);
        }
        
        return alert;
    }
    
    // Threshold for collapsing contract links into account links
    private static final Integer PAST_DUE_CONTRACT_THRESHOLD = 10;
    
    /**
     * @description Gets Past Due alert for Retail and Commercial accounts
     *              If total contracts > 10, shows unique account names instead of contract numbers
     */
    public static AlertWrapper getPastDueAlert(String ccid) {
        if (String.isBlank(ccid)) {
            return null;
        }
        
        List<RecordLink> retailRecords = new List<RecordLink>();
        List<RecordLink> commercialRecords = new List<RecordLink>();
        
        // Query Retail accounts and their past due contracts
        List<Account> retailAccounts = [
            SELECT Id, Name,
                (SELECT Id, Name FROM Contracts__r 
                 WHERE Contract_Status__c = 'BOOKED' 
                 AND Days__c > 0 
                 ORDER BY Days__c DESC)
            FROM Account
            WHERE RR_CCID__c = :ccid
            AND RecordType.Name = :RETAIL_RECORD_TYPE
            AND Is_Aftermarket_Account__c = false
            WITH SYSTEM_MODE
        ];
        
        // Count total Retail contracts across all accounts
        Integer totalRetailContracts = 0;
        for (Account acc : retailAccounts) {
            if (acc.Contracts__r != null) {
                totalRetailContracts += acc.Contracts__r.size();
            }
        }
        
        // Build Retail records based on threshold
        if (totalRetailContracts > PAST_DUE_CONTRACT_THRESHOLD) {
            // Show unique account names instead of contracts
            for (Account acc : retailAccounts) {
                if (acc.Contracts__r != null && !acc.Contracts__r.isEmpty()) {
                    retailRecords.add(new RecordLink(acc.Id, acc.Name, 'Retail'));
                }
            }
        } else {
            // Show individual contract links
            for (Account acc : retailAccounts) {
                if (acc.Contracts__r != null) {
                    for (Contract_c__c contract : acc.Contracts__r) {
                        retailRecords.add(new RecordLink(contract.Id, contract.Name, 'Retail'));
                    }
                }
            }
        }
        
        // Query Commercial accounts with past due amounts
        List<Account> commercialAccounts = [
            SELECT Id, Name, AccountNumber, Total_Past_Due__c
            FROM Account 
            WHERE RR_CCID__c = :ccid 
            AND RecordType.Name = :COMMERCIAL_RECORD_TYPE
            AND Total_Past_Due__c > 0
            WITH SYSTEM_MODE
            ORDER BY Total_Past_Due__c DESC
        ];
        
        // Commercial accounts are already unique, show account names
        for (Account acc : commercialAccounts) {
            commercialRecords.add(new RecordLink(acc.Id, acc.Name, 'Commercial'));
        }
        
        if (retailRecords.isEmpty() && commercialRecords.isEmpty()) {
            return null;
        }
        
        AlertWrapper alert = new AlertWrapper(
            'Past_Due',
            'Past Due',
            Label.UCV_Alert_PastDue_Message,
            3
        );
        
        alert.records.addAll(retailRecords);
        alert.records.addAll(commercialRecords);
        
        return alert;
    }
    
    /**
     * @description Gets Upcoming Due alert for Retail and Commercial accounts
     *              If total records > 10, shows unique account names instead of contract numbers
     */
    public static AlertWrapper getUpcomingDueAlert(String ccid) {
        if (String.isBlank(ccid)) {
            return null;
        }
        
        Date thresholdDate = Date.today().addDays(UPCOMING_DUE_THRESHOLD_DAYS);
        List<RecordLink> retailRecords = new List<RecordLink>();
        List<RecordLink> commercialRecords = new List<RecordLink>();
        
        // Query Retail accounts with their upcoming due contracts
        List<Account> retailAccounts = [
            SELECT Id, Name,
                (SELECT Id, Name FROM Contracts__r 
                 WHERE Contract_Status__c = 'BOOKED' 
                 AND Next_Invoice_Date__c != null
                 AND Next_Invoice_Date__c <= :thresholdDate
                 AND Next_Invoice_Date__c >= :Date.today()
                 ORDER BY Next_Invoice_Date__c ASC)
            FROM Account
            WHERE RR_CCID__c = :ccid
            AND RecordType.Name = :RETAIL_RECORD_TYPE
            AND Is_Aftermarket_Account__c = false
            WITH SYSTEM_MODE
        ];
        
        // Count total Retail contracts
        Integer totalRetailContracts = 0;
        for (Account acc : retailAccounts) {
            if (acc.Contracts__r != null) {
                totalRetailContracts += acc.Contracts__r.size();
            }
        }
        
        // Build Retail records based on threshold
        if (totalRetailContracts > PAST_DUE_CONTRACT_THRESHOLD) {
            // Show unique account names
            for (Account acc : retailAccounts) {
                if (acc.Contracts__r != null && !acc.Contracts__r.isEmpty()) {
                    retailRecords.add(new RecordLink(acc.Id, acc.Name, 'Retail'));
                }
            }
        } else {
            // Show individual contract links
            for (Account acc : retailAccounts) {
                if (acc.Contracts__r != null) {
                    for (Contract_c__c contract : acc.Contracts__r) {
                        retailRecords.add(new RecordLink(contract.Id, contract.Name, 'Retail'));
                    }
                }
            }
        }
        
        // Query Commercial accounts with upcoming due dates
        List<Account> commercialAccounts = [
            SELECT Id, Name, AccountNumber
            FROM Account 
            WHERE RR_CCID__c = :ccid 
            AND RecordType.Name = :COMMERCIAL_RECORD_TYPE
            AND Minimum_Payment_Due__c > 0
            AND Due_Date__c != null
            AND Due_Date__c <= :thresholdDate
            AND Due_Date__c >= :Date.today()
            WITH SYSTEM_MODE
            ORDER BY Due_Date__c ASC
        ];
        
        // Commercial accounts - show account names
        for (Account acc : commercialAccounts) {
            commercialRecords.add(new RecordLink(acc.Id, acc.Name, 'Commercial'));
        }
        
        if (retailRecords.isEmpty() && commercialRecords.isEmpty()) {
            return null;
        }
        
        AlertWrapper alert = new AlertWrapper(
            'Upcoming_Due',
            'Upcoming Due',
            Label.UCV_Alert_UpcomingDue_Message,
            4
        );
        
        alert.records.addAll(retailRecords);
        alert.records.addAll(commercialRecords);
        
        return alert;
    }
    
    // Returns book classification label based on types found
    private static String getBookClassificationLabel(Set<String> bookTypes) {
        if (bookTypes.contains('Loan') && bookTypes.contains('Lease')) {
            return 'Loan/Lease';
        } else if (bookTypes.contains('Loan')) {
            return 'Loan';
        } else if (bookTypes.contains('Lease')) {
            return 'Lease';
        }
        return '';
    }
}