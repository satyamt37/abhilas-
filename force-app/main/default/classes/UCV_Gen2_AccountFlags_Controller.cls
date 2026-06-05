global with sharing class UCV_Gen2_AccountFlags_Controller implements System.Callable {
    
    // Entry point for OmniStudio invocation
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> inputMap = args != null ? (Map<String, Object>) args.get('input') : new Map<String, Object>();
        Map<String, Object> output = args != null ? (Map<String, Object>) args.get('output') : new Map<String, Object>();
        Map<String, Object> options = args != null ? (Map<String, Object>) args.get('options') : new Map<String, Object>();
        
        if (inputMap == null) inputMap = new Map<String, Object>();
        
        Map<String, Object> result = new Map<String, Object>();
        
        try {
            if (action == 'getAccountFlags') {
                result = getAccountFlags(inputMap);
            } else {
                result.put('Success', false);
                result.put('Error', 'Unknown action: ' + action);
            }
            
            if (output != null) {
                output.putAll(result);
            }
            
            return result;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in call(): ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack Trace: ' + e.getStackTraceString());
            
            result.put('Success', false);
            result.put('Error', e.getMessage());
            result.put('StackTrace', e.getStackTraceString());
            
            if (output != null) {
                output.putAll(result);
            }
            
            return result;
        }
    }
    
    private static Map<String, Object> getAccountFlags(Map<String, Object> inputMap) {
        Map<String, Object> response = new Map<String, Object>();
        
        try {
            String accountId = (String) inputMap.get('accountId');
            
            if (String.isBlank(accountId)) {
                response.put('Success', false);
                response.put('Error', 'AccountId is required');
                return response;
            }
            
            // Verify account exists and user has access
            List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accountId WITH SYSTEM_MODE LIMIT 1];
            
            if (accounts.isEmpty()) {
                response.put('Success', false);
                response.put('Error', 'Account not found or you do not have access to this account');
                return response;
            }
            
            // Audit logging
            System.debug(LoggingLevel.INFO, 
                'User ' + UserInfo.getUserId() + ' (' + UserInfo.getName() + ') ' +
                'accessed CCID account flags for account: ' + accountId);
            
            // Call the helper class
            UCV_Gen2_AccountFlags_Helper.AccountFlagsResult result = 
                UCV_Gen2_AccountFlags_Helper.calculateFlagsForAccount(accountId);
            
            response.put('Success', true);
            response.put('AccountId', accountId);
            response.put('AccountClosed', result.AccountClosed);
            response.put('BankruptcyCatCard', result.BankruptcyCatCard);
            response.put('BankruptcyRetail', result.BankruptcyRetail);
            response.put('Chargeoff', result.Chargeoff);
            response.put('CollectionWatch', result.CollectionWatch);
            response.put('CreditRevoked', result.CreditRevoked);
            response.put('CreditWatch', result.CreditWatch);
            response.put('CustomerServiceWatch', result.CustomerServiceWatch);
            response.put('CVAOther', result.CVAOther);
            response.put('DefaultCatCard', result.DefaultCatCard);
            response.put('DefaultRetail', result.DefaultRetail);
            response.put('DirectDebitCatCard', result.DirectDebitCatCard);
            response.put('DirectDebitRetail', result.DirectDebitRetail);
            response.put('DisputeOpen', result.DisputeOpen);
            response.put('EPPOther', result.EPPOther);
            response.put('FraudCatCard', result.FraudCatCard);
            response.put('FraudRetail', result.FraudRetail);
            response.put('LegalCatCard', result.LegalCatCard);
            response.put('LegalRetail', result.LegalRetail);
            response.put('MCFCatCard', result.MCFCatCard);
            response.put('MCFRetail', result.MCFRetail);
            response.put('ModificationCatCard', result.ModificationCatCard);
            response.put('ModificationRetail', result.ModificationRetail);
            response.put('NonCompliance', result.NonCompliance);
            response.put('OpenCasesCatCard', result.OpenCasesCatCard);
            response.put('OpenCasesRetail', result.OpenCasesRetail);
            response.put('OpenCommAcctOfferOther', result.OpenCommAcctOfferOther);
            response.put('OtherWatch', result.OtherWatch);
            response.put('OutsideAgency', result.OutsideAgency);
            response.put('PastDueCatCard', result.PastDueCatCard);
            response.put('PastDueRetail', result.PastDueRetail);
            response.put('PCCRetail', result.PCCRetail);
            response.put('CatCentralRetail', result.CatCentralRetail);
            response.put('ProductLinkDisabled', result.ProductLinkDisabled);
            response.put('Repo', result.Repo);
            response.put('UnappliedSuspense', result.UnappliedSuspense);
            response.put('Visionlink', result.Visionlink);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Unexpected error in getAccountFlags: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack Trace: ' + e.getStackTraceString());
            response.put('Success', false);
            response.put('Error', 'An unexpected error occurred: ' + e.getMessage());
            response.put('StackTrace', e.getStackTraceString());
        }
        
        return response;
    }
}