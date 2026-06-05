public without sharing class UCV_Gen2_StaticView_Helper {
    
    public class DataResult {
        public String ownerName;
        public String email;
        public String phone;
        public String mobile;
        public String ccid;
        public String nabcCollector;
        public String catCardCollector;
        public String activeFlagsUrl;
        public String accountName;
        public String dealerName;
        public String accountManager;
        public String billingAddress;
        public String ssnFedTaxId;
        
        public DataResult() {
            this.ownerName = null;
            this.email = null;
            this.phone = null;
            this.mobile = null;
            this.ccid = null;
            this.nabcCollector = null;
            this.catCardCollector = null;
            this.activeFlagsUrl = null;
            this.accountName = null;
            this.dealerName = null;
            this.accountManager = null;
            this.billingAddress = null;
            this.ssnFedTaxId = null;
        }
    }
    
    public static DataResult getAccountAndDataCloudData(String accountId) {
        DataResult result = new DataResult();
        
        try {
            // Query Account for basic fields
            Account acc = [
                SELECT RR_CCID__c
                FROM Account 
                WHERE Id = :accountId
                WITH SYSTEM_MODE
                LIMIT 1
            ];
            
            // Populate direct Account fields
            result.ccid = acc.RR_CCID__c;

            // Determine catCardCollector from all Commercial Account Type accounts with matching CCID
            result.catCardCollector = determineCatCardCollector(acc.RR_CCID__c);
            
            // Determine activeFlagsUrl from all accounts with matching CCID
            result.activeFlagsUrl = determineActiveFlagsUrl(acc.RR_CCID__c);
            
            // Get Contact with 'Owner' role for ownerName, email, phone, mobile
            List<Contact> ownerContacts = [
                SELECT Name, Email, Phone, MobilePhone
                FROM Contact
                WHERE AccountId = :accountId
                AND Role__c LIKE '%Owner%'
                WITH SYSTEM_MODE
                LIMIT 1
            ];
            
            if (!ownerContacts.isEmpty()) {
                result.ownerName = ownerContacts[0].Name;
                result.email = ownerContacts[0].Email;
                result.phone = ownerContacts[0].Phone;
                result.mobile = ownerContacts[0].MobilePhone;
            }
            
            // Get AccountTeamMember for nabcCollector
            List<AccountTeamMember> teamMembers = [
                SELECT User.Name
                FROM AccountTeamMember
                WHERE AccountId = :accountId
                WITH SYSTEM_MODE
                LIMIT 1
            ];
            
            if (!teamMembers.isEmpty()) {
                result.nabcCollector = teamMembers[0].User.Name;
            }
            
            // Get newest Contract for dealerName and accountManager
            List<contract_c__c> contracts = [
                SELECT Account_Manager__c
                FROM contract_c__c
                WHERE Account__c = :accountId
                WITH SYSTEM_MODE
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            
            if (!contracts.isEmpty()) {
                result.accountManager = contracts[0].Account_Manager__c;
            }
            
            // Query Data Cloud if CCID exists
            if (String.isNotBlank(acc.RR_CCID__c)) {
                Decimal ccidDecimal = Decimal.valueOf(acc.RR_CCID__c);
                
                List<UCV_Gen2_Static_View_Snowflake__dlm> dcRecords = [
                    SELECT account_name__c,
                    	   dealer_name__c,
                           primary_billing_address__c,
                           ssn_fed_tax_id__c
                    FROM UCV_Gen2_Static_View_Snowflake__dlm
                    WHERE recommended_ccid__c = :ccidDecimal
                    WITH SYSTEM_MODE
                    LIMIT 1
                ];
                
                if (!dcRecords.isEmpty()) {
                    result.dealerName = dcRecords[0].dealer_name__c;
                    result.accountName = dcRecords[0].account_name__c;
                    result.billingAddress = dcRecords[0].primary_billing_address__c;
                    result.ssnFedTaxId = dcRecords[0].ssn_fed_tax_id__c;
                }
            }
            
        } catch (Exception e) {
            System.debug('ERROR: ' + e.getMessage());
        }
        
        return result;
    }
    
    private static String determineActiveFlagsUrl(String ccid) {
        if (String.isBlank(ccid)) {
            return null;
        }
        
        // Query all accounts with matching CCID
        List<Account> accounts = [
            SELECT Active_Flags__c
            FROM Account
            WHERE RR_CCID__c = :ccid
            WITH SYSTEM_MODE
        ];
        
        String redHtml = null;
        String blueHtml = null;
        String yellowHtml = null;
        String otherHtml = null;
        
        // Loop through all accounts and find highest priority color
        for (Account acc : accounts) {
            if (String.isBlank(acc.Active_Flags__c)) {
                continue;
            }
            
            String htmlLower = acc.Active_Flags__c.toLowerCase();
            
            // Check for red (highest priority) - if found, we can stop immediately
            if (htmlLower.contains('red')) {
                return extractImageUrl(acc.Active_Flags__c);
            }
            
            // Check for blue (second priority)
            if (blueHtml == null && htmlLower.contains('blue')) {
                blueHtml = acc.Active_Flags__c;
            }
            
            // Check for yellow (third priority)
            if (yellowHtml == null && htmlLower.contains('yellow')) {
                yellowHtml = acc.Active_Flags__c;
            }
            
            // Keep first "other" as fallback
            if (otherHtml == null) {
                otherHtml = acc.Active_Flags__c;
            }
        }
        
        // Return based on priority
        if (blueHtml != null) {
            return extractImageUrl(blueHtml);
        }
        if (yellowHtml != null) {
            return extractImageUrl(yellowHtml);
        }
        if (otherHtml != null) {
            return extractImageUrl(otherHtml);
        }
        
        return null;
    }
    
    private static String determineCatCardCollector(String ccid) {
        if (String.isBlank(ccid)) {
            return null;
        }
        
        // Query all Commercial Account Type accounts with matching CCID
        List<Account> commercialAccounts = [
            SELECT VIP_Name_TSYS__c, 
                   Primary_Collector_TSYS__c
            FROM Account
            WHERE RR_CCID__c = :ccid
            AND RecordType.Name = 'Commercial Account Type'
            WITH SYSTEM_MODE
        ];
        
        if (commercialAccounts.isEmpty()) {
            return null;
        }
        
        // First priority: Find first account with non-null VIP_Name_TSYS__c
        for (Account acc : commercialAccounts) {
            if (acc.VIP_Name_TSYS__c != null) {
                return acc.VIP_Name_TSYS__c;
            }
        }
        
        // Second priority: Find first account with non-null Primary_Collector_TSYS__c
        for (Account acc : commercialAccounts) {
            if (acc.Primary_Collector_TSYS__c != null) {
                return acc.Primary_Collector_TSYS__c;
            }
        }
        
        // No populated fields found
        return null;
    }
    
    private static String extractImageUrl(String htmlString) {
        if (String.isBlank(htmlString)) {
            return null;
        }
        
        // Extract URL from src attribute
        // Example: <img src="/logos/Standard/task/logo.svg" ...
        Integer srcStart = htmlString.indexOf('src="');
        if (srcStart == -1) {
            return null;
        }
        
        srcStart += 5; // Move past 'src="'
        Integer srcEnd = htmlString.indexOf('"', srcStart);
        
        if (srcEnd == -1) {
            return null;
        }
        
        return htmlString.substring(srcStart, srcEnd);
    }
}