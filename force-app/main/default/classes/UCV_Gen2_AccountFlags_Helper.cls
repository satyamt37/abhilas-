public without sharing class UCV_Gen2_AccountFlags_Helper {
    
    public class AccountFlagsResult {
        public Boolean AccountClosed;
        public Boolean BankruptcyCatCard;
        public Boolean BankruptcyRetail;
        public Boolean CatCentralRetail;
        public Boolean Chargeoff;
        public Boolean CollectionWatch;
        public Boolean CreditRevoked;
        public Boolean CreditWatch;
        public Boolean CustomerServiceWatch;
        public Boolean CVAOther;
        public Boolean DefaultCatCard;
        public Boolean DefaultRetail;
        public Boolean DirectDebitCatCard;
        public Boolean DirectDebitRetail;
        public Boolean DisputeOpen;
        public Boolean EPPOther;
        public Boolean FraudCatCard;
        public Boolean FraudRetail;
        public Boolean LegalCatCard;
        public Boolean LegalRetail;
        public Boolean MCFCatCard;
        public Boolean MCFRetail;
        public Boolean ModificationCatCard;
        public Boolean ModificationRetail;
        public Boolean NonCompliance;
        public Boolean OpenCasesCatCard;
        public Boolean OpenCasesRetail;
        public Boolean OpenCommAcctOfferOther;
        public Boolean OtherWatch;
        public Boolean OutsideAgency;
        public Boolean PastDueCatCard;
        public Boolean PastDueRetail;
        public Boolean PCCRetail;
        public Boolean ProductLinkDisabled;
        public Boolean Repo;
        public Boolean UnappliedSuspense;
        public Boolean Visionlink;
        
        public AccountFlagsResult() {
            this.AccountClosed = false;
            this.BankruptcyCatCard = false;
            this.BankruptcyRetail = false;
            this.CatCentralRetail = false;
            this.Chargeoff = false;
            this.CollectionWatch = false;
            this.CreditRevoked = false;
            this.CreditWatch = false;
            this.CustomerServiceWatch = false;
            this.CVAOther = false;
            this.DefaultCatCard = false;
            this.DefaultRetail = false;
            this.DirectDebitCatCard = false;
            this.DirectDebitRetail = false;
            this.DisputeOpen = false;
            this.EPPOther = false;
            this.FraudCatCard = false;
            this.FraudRetail = false;
            this.LegalCatCard = false;
            this.LegalRetail = false;
            this.MCFCatCard = false;
            this.MCFRetail = false;
            this.ModificationCatCard = false;
            this.ModificationRetail = false;
            this.NonCompliance = false;
            this.OpenCasesCatCard = false;
            this.OpenCasesRetail = false;
            this.OpenCommAcctOfferOther = false;
            this.OtherWatch = false;
            this.OutsideAgency = false;
            this.PastDueCatCard = false;
            this.PastDueRetail = false;
            this.PCCRetail = false;
            this.ProductLinkDisabled = false;
            this.Repo = false;
            this.UnappliedSuspense = false;
            this.Visionlink = false;
        }
    }
    
    public static AccountFlagsResult calculateFlagsForAccount(String accountId) {
        AccountFlagsResult result = new AccountFlagsResult();
        
        try {
            Account currentAccount = [SELECT Id, RR_CCID__c FROM Account WHERE Id = :accountId WITH SYSTEM_MODE LIMIT 1];
            
            if (currentAccount.RR_CCID__c == null) {
                return result;
            }
            
            Map<String, List<Account>> accountsByType = getAccountsByCCID(currentAccount.RR_CCID__c);
            Map<String, List<Case>> casesByAccountType = getCasesByAccounts(accountsByType);
            
            result = calculateFlags(accountsByType, casesByAccountType);
            getDataCloudData(currentAccount.RR_CCID__c, result);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'ERROR calculating account flags: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
        }
        
        return result;
    }
    
    private static Map<String, List<Account>> getAccountsByCCID(String ccid) {
        Map<String, List<Account>> accountsByType = new Map<String, List<Account>>{
            'CAT CARD' => new List<Account>(),
            'RETAIL ACCOUNT' => new List<Account>()
        };
        
        List<Account> allAccounts = [
            SELECT Id, Name, RR_CCID__c, RecordType.Name,
                   Charge_Off__c,
                   Closed_TSYS__c,
                   Collection_Watch__c,
                   Credit_Revoked_TSYS__c,
                   Credit_Watch__c,
                   Customer_Service_Watch__c,
                   Default_Flag__c,
                   Direct_Debit__c,
                   Dispute_Case_Open_TSYS__c,
                   FRAUD__c,
                   Legal_Flag__c,
                   Mod_Flag__c,
                   My_Account__c,
                   Non_Compliant__c,
                   Other_Watch__c,
                   Outside_Collection_Agency__c,
                   Past_Due_Total__c,
                   Past_Due_TSYS__c,
                   Repossession__c,
                   Unapplied_Suspense__c
            FROM Account 
            WHERE RR_CCID__c = :ccid
            AND RecordType.Name IN ('Commercial Account Type', 'Unison Customer Account Type')
            WITH SYSTEM_MODE
        ];
        
        for (Account acc : allAccounts) {
            String recordTypeName = acc.RecordType.Name;
            String mappedType = recordTypeName == 'Commercial Account Type' ? 'CAT CARD' : 
                               recordTypeName == 'Unison Customer Account Type' ? 'RETAIL ACCOUNT' : null;
            
            if (mappedType != null && accountsByType.containsKey(mappedType)) {
                accountsByType.get(mappedType).add(acc);
            }
        }
        
        return accountsByType;
    }
    
    private static Map<String, List<Case>> getCasesByAccounts(Map<String, List<Account>> accountsByType) {
        Map<String, List<Case>> casesByAccountType = new Map<String, List<Case>>{
            'CAT CARD' => new List<Case>(),
            'RETAIL ACCOUNT' => new List<Case>()
        };
        
        Set<Id> allAccountIds = new Set<Id>();
        for (String accountType : accountsByType.keySet()) {
            for (Account acc : accountsByType.get(accountType)) {
                allAccountIds.add(acc.Id);
            }
        }
        
        if (allAccountIds.isEmpty()) {
            return casesByAccountType;
        }
        
        List<Case> allCases = [
            SELECT Id, AccountId, Status, Sub_Type__c, Account.RecordType.Name
            FROM Case 
            WHERE AccountId IN :allAccountIds
            AND Status = 'Open'
            WITH SYSTEM_MODE
        ];
        
        for (Case c : allCases) {
            String recordTypeName = c.Account.RecordType.Name;
            String mappedType = recordTypeName == 'Commercial Account Type' ? 'CAT CARD' : 
                               recordTypeName == 'Unison Customer Account Type' ? 'RETAIL ACCOUNT' : null;
            
            if (mappedType != null && casesByAccountType.containsKey(mappedType)) {
                casesByAccountType.get(mappedType).add(c);
            }
        }
        
        return casesByAccountType;
    }
    
    private static AccountFlagsResult calculateFlags(Map<String, List<Account>> accountsByType, Map<String, List<Case>> casesByAccountType) {
        AccountFlagsResult result = new AccountFlagsResult();
        
        List<Account> catCardAccounts = accountsByType.get('CAT CARD');
        List<Account> retailAccounts = accountsByType.get('RETAIL ACCOUNT');
        List<Case> catCardCases = casesByAccountType.get('CAT CARD');
        List<Case> retailCases = casesByAccountType.get('RETAIL ACCOUNT');
        
        result.AccountClosed = hasFieldValue(catCardAccounts, 'Closed_TSYS__c');
        result.BankruptcyCatCard = hasBankruptcyCases(catCardCases);
        result.BankruptcyRetail = hasBankruptcyCases(retailCases);
        result.Chargeoff = hasFieldValue(catCardAccounts, 'Charge_Off__c');
        result.CollectionWatch = hasFieldValue(catCardAccounts, 'Collection_Watch__c');
        result.CreditRevoked = hasFieldValue(catCardAccounts, 'Credit_Revoked_TSYS__c');
        result.CreditWatch = hasFieldValue(catCardAccounts, 'Credit_Watch__c');
        result.CustomerServiceWatch = hasFieldValue(catCardAccounts, 'Customer_Service_Watch__c');
        result.CVAOther = checkCVAOther(retailAccounts);
        result.DefaultCatCard = hasFieldValue(catCardAccounts, 'Default_Flag__c');
        result.DefaultRetail = hasFieldValue(retailAccounts, 'Default_Flag__c');
        result.DirectDebitCatCard = hasFieldValue(catCardAccounts, 'Direct_Debit__c');
        result.DirectDebitRetail = hasFieldValue(retailAccounts, 'Direct_Debit__c');
        result.DisputeOpen = hasFieldValue(catCardAccounts, 'Dispute_Case_Open_TSYS__c');
        result.FraudCatCard = hasFieldValue(catCardAccounts, 'FRAUD__c');
        result.FraudRetail = hasFieldValue(retailAccounts, 'FRAUD__c');
        result.LegalRetail = hasFieldValue(retailAccounts, 'Legal_Flag__c');
        result.MCFCatCard = hasFieldValue(catCardAccounts, 'My_Account__c');
        result.MCFRetail = hasFieldValue(retailAccounts, 'My_Account__c');
        result.ModificationCatCard = hasFieldValue(catCardAccounts, 'Mod_Flag__c');
        result.ModificationRetail = hasFieldValue(retailAccounts, 'Mod_Flag__c');
        result.NonCompliance = hasFieldValue(retailAccounts, 'Non_Compliant__c');
        result.OpenCasesCatCard = !catCardCases.isEmpty();
        result.OpenCasesRetail = !retailCases.isEmpty();
        result.OpenCommAcctOfferOther = checkOpenCommercialAccountOffer(accountsByType);
        result.OtherWatch = hasFieldValue(catCardAccounts, 'Other_Watch__c');
        result.OutsideAgency = hasFieldValue(catCardAccounts, 'Outside_Collection_Agency__c');
        result.PastDueCatCard = hasFieldValue(catCardAccounts, 'Past_Due_TSYS__c');
        result.PastDueRetail = hasCurrencyValue(retailAccounts, 'Past_Due_Total__c');
        result.ProductLinkDisabled = checkProductLinkDisabled(retailAccounts);
        result.Repo = hasFieldValue(retailAccounts, 'Repossession__c');
        result.UnappliedSuspense = hasFieldValue(retailAccounts, 'Unapplied_Suspense__c');
        result.Visionlink = checkVisionlink(retailAccounts);
        
        return result;
    }
    
    private static Boolean hasBankruptcyCases(List<Case> cases) {
        if (cases == null || cases.isEmpty()) {
            return false;
        }
        
        for (Case c : cases) {
            if ('Bankruptcy'.equals(c.Sub_Type__c) && 'Open'.equals(c.Status)) {
                return true;
            }
        }
        
        return false;
    }
    
    private static Boolean hasFieldValue(List<Account> accounts, String fieldName) {
        if (accounts == null || accounts.isEmpty()) {
            return false;
        }
        
        for (Account acc : accounts) {
            Object fieldValue = acc.get(fieldName);
            if (fieldValue instanceof Boolean && (Boolean)fieldValue == true) {
                return true;
            }
        }
        
        return false;
    }

    private static Boolean hasCurrencyValue(List<Account> accounts, String fieldName) {
        if (accounts == null || accounts.isEmpty()) {
            return false;
        }
    
        for (Account acc : accounts) {
            Object fieldValue = acc.get(fieldName);
            if (fieldValue != null && fieldValue instanceof Decimal && (Decimal)fieldValue > 0) {
                return true;
            }
        }
    
    return false;
    }  
    
    private static Boolean checkProductLinkDisabled(List<Account> retailAccounts) {
        if (retailAccounts == null || retailAccounts.isEmpty()) {
            return false;
        }
        
        try {
            Set<Id> accountIds = new Set<Id>();
            for (Account acc : retailAccounts) {
                accountIds.add(acc.Id);
            }
            
            List<contract_c__c> contracts = [
                SELECT Id
                FROM contract_c__c 
                WHERE Account__c IN :accountIds
                AND contract_status__c IN ('BOOKED', 'EVERGREEN')
                WITH SYSTEM_MODE
            ];
            
            if (contracts.isEmpty()) {
                return false;
            }
            
            Set<Id> contractIds = new Set<Id>();
            for (contract_c__c con : contracts) {
                contractIds.add(con.Id);
            }
            
            List<Asset__c> assets = [
                SELECT Id, PL_Machine_Status_TimeStamp__c
                FROM Asset__c
                WHERE Contract_Number__c IN :contractIds
                AND asset_status__c IN ('BOOKED', 'EVERGREEN')
                AND RecordType.Name = 'Managed'
                WITH SYSTEM_MODE
            ];
            
            Datetime twoDaysAgo = Datetime.now().addDays(-2);
            
            for (Asset__c asset : assets) {
                if (asset.PL_Machine_Status_TimeStamp__c != null && 
                    asset.PL_Machine_Status_TimeStamp__c < twoDaysAgo) {
                    return true;
                }
            }
            
            return false;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'ERROR in checkProductLinkDisabled: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            return false;
        }
    }
    
    private static Boolean checkVisionlink(List<Account> retailAccounts) {
        if (retailAccounts == null || retailAccounts.isEmpty()) {
            return false;
        }
        
        try {
            Set<Id> accountIds = new Set<Id>();
            for (Account acc : retailAccounts) {
                accountIds.add(acc.Id);
            }
            
            List<contract_c__c> contracts = [
                SELECT Id
                FROM contract_c__c 
                WHERE Account__c IN :accountIds
                AND contract_status__c IN ('BOOKED', 'EVERGREEN')
                WITH SYSTEM_MODE
            ];
            
            if (contracts.isEmpty()) {
                return false;
            }
            
            Set<Id> contractIds = new Set<Id>();
            for (contract_c__c con : contracts) {
                contractIds.add(con.Id);
            }
            
            List<Asset__c> assets = [
                SELECT Id
                FROM Asset__c
                WHERE Contract_Number__c IN :contractIds
                AND asset_status__c IN ('BOOKED', 'EVERGREEN')
                AND RecordType.Name = 'Managed'
                WITH SYSTEM_MODE
            ];
            
            if (assets.isEmpty()) {
                return false;
            }
            
            Set<Id> assetIds = new Set<Id>();
            for (Asset__c asset : assets) {
                assetIds.add(asset.Id);
            }
            
            List<asset_location__c> assetLocations = [
                SELECT Id, Asset__c, Distance_from_Install_At__c
                FROM asset_location__c
                WHERE Asset__c IN :assetIds
                AND Distance_from_Install_At__c > 150
                WITH SYSTEM_MODE
            ];
            
            return !assetLocations.isEmpty();
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'ERROR in checkVisionlink: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            return false;
        }
    }
    
    private static Boolean checkCVAOther(List<Account> retailAccounts) {
        if (retailAccounts == null || retailAccounts.isEmpty()) {
            return false;
        }
        
        try {
            Set<Id> accountIds = new Set<Id>();
            for (Account acc : retailAccounts) {
                accountIds.add(acc.Id);
            }
            
            List<contract_c__c> contracts = [
                SELECT Id
                FROM contract_c__c 
                WHERE Account__c IN :accountIds
                AND contract_status__c IN ('BOOKED', 'EVERGREEN')
                WITH SYSTEM_MODE
            ];
            
            if (contracts.isEmpty()) {
                return false;
            }
            
            Set<Id> contractIds = new Set<Id>();
            for (contract_c__c con : contracts) {
                contractIds.add(con.Id);
            }
            
            List<Asset__c> assets = [
                SELECT Id, CVA__c
                FROM Asset__c
                WHERE Contract_Number__c IN :contractIds
                AND asset_status__c IN ('BOOKED', 'EVERGREEN')
                WITH SYSTEM_MODE
            ];
            
            for (Asset__c asset : assets) {
                if (asset.CVA__c == true) {
                    return true;
                }
            }
            
            return false;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'ERROR in checkCVAOther: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            return false;
        }
    }
    
    private static Boolean checkOpenCommercialAccountOffer(Map<String, List<Account>> accountsByType) {
        try {
            Set<Id> allAccountIds = new Set<Id>();
            for (String accountType : accountsByType.keySet()) {
                for (Account acc : accountsByType.get(accountType)) {
                    allAccountIds.add(acc.Id);
                }
            }
            
            if (allAccountIds.isEmpty()) {
                return false;
            }
            
            List<Case> cfcaCases = [
                SELECT Id
                FROM Case
                WHERE AccountId IN :allAccountIds
                AND Type = 'CFCA Retail Approval'
                AND (
                    (Status = 'Closed' AND Sub_Type__c = 'Customer Declined')
                    OR CreatedDate = LAST_N_DAYS:120
                )
                WITH SYSTEM_MODE
                LIMIT 1
            ];
            
            return !cfcaCases.isEmpty();
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'ERROR in checkOpenCommercialAccountOffer: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            return false;
        }
    }
    
    private static void getDataCloudData(String ccid, AccountFlagsResult result) {
        if (String.isBlank(ccid)) {
            return;
        }
        
        try {
            Decimal ccidNumber = Decimal.valueOf(ccid);
            
            List<UCV_Gen2_Static_View_Snowflake__dlm> snowflakeRecords = [
                SELECT INSURANCE_EPP_ACTIVE_FLAG__c, legal__c, PCC_ACTIVE_FLAG__c, CAT_CENTRAL_ACTIVE_FLAG__c
                FROM UCV_Gen2_Static_View_Snowflake__dlm
                WHERE recommended_ccid__c = :ccidNumber
                WITH SYSTEM_MODE
                LIMIT 1
            ];
            
            if (!snowflakeRecords.isEmpty()) {
                UCV_Gen2_Static_View_Snowflake__dlm record = snowflakeRecords[0];
                result.EPPOther = String.isNotBlank(record.INSURANCE_EPP_ACTIVE_FLAG__c) && record.INSURANCE_EPP_ACTIVE_FLAG__c.equalsIgnoreCase('y');
                result.LegalCatCard = String.isNotBlank(record.legal__c) && record.legal__c.equalsIgnoreCase('y');
                result.PCCRetail = String.isNotBlank(record.PCC_ACTIVE_FLAG__c) && record.PCC_ACTIVE_FLAG__c.equalsIgnoreCase('y');
                result.CatCentralRetail = String.isNotBlank(record.CAT_CENTRAL_ACTIVE_FLAG__c) && record.CAT_CENTRAL_ACTIVE_FLAG__c.equalsIgnoreCase('y');
            }
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'ERROR querying Data Cloud data: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
        }
    }
}