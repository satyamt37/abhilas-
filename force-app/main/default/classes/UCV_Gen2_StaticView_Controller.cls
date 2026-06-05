global with sharing class UCV_Gen2_StaticView_Controller implements System.Callable {
    
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> inputMap = args != null ? (Map<String, Object>) args.get('input') : new Map<String, Object>();
        Map<String, Object> output = args != null ? (Map<String, Object>) args.get('output') : new Map<String, Object>();
        Map<String, Object> options = args != null ? (Map<String, Object>) args.get('options') : new Map<String, Object>();
        
        if (inputMap == null) inputMap = new Map<String, Object>();
        
        Map<String, Object> result = new Map<String, Object>();
        
        try {
            if (action == 'getAccountDataCloudInfo') {
                result = getAccountDataCloudInfo(inputMap);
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
            
            result.put('Success', false);
            result.put('Error', e.getMessage());
            
            if (output != null) {
                output.putAll(result);
            }
            
            return result;
        }
    }
    
    private static Map<String, Object> getAccountDataCloudInfo(Map<String, Object> inputMap) {
        Map<String, Object> response = new Map<String, Object>();
        
        try {
            String accountId = (String) inputMap.get('Id');
            
            if (String.isBlank(accountId)) {
                response.put('Success', false);
                response.put('Error', 'Id is required');
                return response;
            }
            
            // Verify account exists and user has access
            List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accountId WITH USER_MODE LIMIT 1];
            
            if (accounts.isEmpty()) {
                response.put('Success', false);
                response.put('Error', 'Account not found or you do not have access to this account');
                return response;
            }
            
            // Call helper to get data
            UCV_Gen2_StaticView_Helper.DataResult result = 
                UCV_Gen2_StaticView_Helper.getAccountAndDataCloudData(accountId);
            
            // Build response
            response.put('Success', true);
            response.put('ownerName', result.ownerName);
            response.put('email', result.email);
            response.put('phone', result.phone);
            response.put('mobile', result.mobile);
            response.put('ccid', result.ccid);
            response.put('nabcCollector', result.nabcCollector);
            response.put('catCardCollector', result.catCardCollector);
            response.put('activeFlagsUrl', result.activeFlagsUrl);
            response.put('accountName', result.accountName);
            response.put('dealerName', result.dealerName);
            response.put('accountManager', result.accountManager);
            response.put('billingAddress', result.billingAddress);
            response.put('ssnFedTaxId', result.ssnFedTaxId);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Unexpected error: ' + e.getMessage());
            response.put('Success', false);
            response.put('Error', 'An unexpected error occurred: ' + e.getMessage());
        }
        
        return response;
    }
}