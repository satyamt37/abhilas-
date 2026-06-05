public with sharing class UCV_Gen2_AccountFlags_LWC_Controller {

    @AuraEnabled(cacheable=true)
    public static Map<String, Boolean> getAccountFlags(String accountId) {
        if (String.isBlank(accountId)) {
            throw new AuraHandledException('Account Id is required.');
        }

        // Validate that the input is a syntactically valid Salesforce Id
        try {
            Id validId = Id.valueOf(accountId);
            if (validId.getSObjectType() != Account.SObjectType) {
                throw new AuraHandledException('The provided Id is not an Account Id.');
            }
        } catch (StringException e) {
            throw new AuraHandledException('Invalid Account Id format.');
        }

        // Verify the account exists and the running user has access
        List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accountId WITH USER_MODE LIMIT 1];
        if (accounts.isEmpty()) {
            throw new AuraHandledException('Account not found or you do not have access to this account.');
        }

        try {
            UCV_Gen2_AccountFlags_Helper.AccountFlagsResult result =
                UCV_Gen2_AccountFlags_Helper.calculateFlagsForAccount(accountId);

            // Convert to Map because AccountFlagsResult properties lack @AuraEnabled
            // annotations (needed by the OmniStudio Callable pattern, not LWC).
            // This avoids modifying the shared helper class.
            Map<String, Boolean> flags = new Map<String, Boolean>();
            flags.put('AccountClosed', result.AccountClosed);
            flags.put('BankruptcyCatCard', result.BankruptcyCatCard);
            flags.put('BankruptcyRetail', result.BankruptcyRetail);
            flags.put('CatCentralRetail', result.CatCentralRetail);
            flags.put('Chargeoff', result.Chargeoff);
            flags.put('CollectionWatch', result.CollectionWatch);
            flags.put('CreditRevoked', result.CreditRevoked);
            flags.put('CreditWatch', result.CreditWatch);
            flags.put('CustomerServiceWatch', result.CustomerServiceWatch);
            flags.put('CVAOther', result.CVAOther);
            flags.put('DefaultCatCard', result.DefaultCatCard);
            flags.put('DefaultRetail', result.DefaultRetail);
            flags.put('DirectDebitCatCard', result.DirectDebitCatCard);
            flags.put('DirectDebitRetail', result.DirectDebitRetail);
            flags.put('DisputeOpen', result.DisputeOpen);
            flags.put('EPPOther', result.EPPOther);
            flags.put('FraudCatCard', result.FraudCatCard);
            flags.put('FraudRetail', result.FraudRetail);
            flags.put('LegalCatCard', result.LegalCatCard);
            flags.put('LegalRetail', result.LegalRetail);
            flags.put('MCFCatCard', result.MCFCatCard);
            flags.put('MCFRetail', result.MCFRetail);
            flags.put('ModificationCatCard', result.ModificationCatCard);
            flags.put('ModificationRetail', result.ModificationRetail);
            flags.put('NonCompliance', result.NonCompliance);
            flags.put('OpenCasesCatCard', result.OpenCasesCatCard);
            flags.put('OpenCasesRetail', result.OpenCasesRetail);
            flags.put('OpenCommAcctOfferOther', result.OpenCommAcctOfferOther);
            flags.put('OtherWatch', result.OtherWatch);
            flags.put('OutsideAgency', result.OutsideAgency);
            flags.put('PastDueCatCard', result.PastDueCatCard);
            flags.put('PastDueRetail', result.PastDueRetail);
            flags.put('PCCRetail', result.PCCRetail);
            flags.put('ProductLinkDisabled', result.ProductLinkDisabled);
            flags.put('Repo', result.Repo);
            flags.put('UnappliedSuspense', result.UnappliedSuspense);
            flags.put('Visionlink', result.Visionlink);

            return flags;

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in getAccountFlags: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack Trace: ' + e.getStackTraceString());
            throw new AuraHandledException('Unable to load account flags. ' + e.getMessage());
        }
    }

    /**
     * @description Returns flag display configuration from UCV_Gen1_Transformation__mdt records
     *              where Object_API_Name__c = 'UCV_AccountFlags'. Each record's DeveloperName
     *              maps to the key in the flag data Map returned by getAccountFlags().
     *              Cacheable — config rarely changes and has no per-account parameters.
     * @return List of maps with keys: key, label, helpText, sortOrder, section
     */
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getFlagConfig() {
        List<Map<String, Object>> config = new List<Map<String, Object>>();

        for (UCV_Gen1_Transformation__mdt rec : [
            SELECT DeveloperName, Display_Label__c, Help_Text__c, Sort_Order__c, Section__c
            FROM UCV_Gen1_Transformation__mdt
            WHERE Object_API_Name__c = 'UCV_AccountFlags'
            WITH SYSTEM_MODE
            ORDER BY Section__c, Sort_Order__c
        ]) {
            config.add(new Map<String, Object>{
                'key'       => rec.DeveloperName,
                'label'     => rec.Display_Label__c,
                'helpText'  => rec.Help_Text__c,
                'sortOrder' => rec.Sort_Order__c,
                'section'   => rec.Section__c
            });
        }

        return config;
    }
}