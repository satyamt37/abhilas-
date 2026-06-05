public with sharing class UCV_Alerts_Controller {
    
    /**
     * @description Gets all alerts for the given account, querying across CCID-linked accounts
     * @param accountId The Account Id to get alerts for
     * @return List of AlertWrapper objects containing alert data
     */
    @AuraEnabled(cacheable=true)
    public static List<UCV_Alerts_Helper.AlertWrapper> getAlerts(Id accountId) {
        List<UCV_Alerts_Helper.AlertWrapper> alerts = new List<UCV_Alerts_Helper.AlertWrapper>();
        
        // Validate input
        if (accountId == null) {
            return alerts;
        }
        
        // Validate that the Id is an Account
        if (accountId.getSObjectType() != Account.SObjectType) {
            throw new AuraHandledException('Invalid Account ID provided.');
        }
        
        // Verify user has access to this account and get CCID
        String ccid;
        try {
            List<Account> accessCheck = [
                SELECT Id, RR_CCID__c 
                FROM Account 
                WHERE Id = :accountId 
                WITH USER_MODE 
                LIMIT 1
            ];
            
            if (accessCheck.isEmpty()) {
                throw new AuraHandledException('You do not have access to this account.');
            }
            
            ccid = accessCheck[0].RR_CCID__c;

        } catch (QueryException e) {
            throw new AuraHandledException('You do not have access to this account.');
        }
        
        if (String.isBlank(ccid)) {
            return alerts;
        }
        
        // Get all alerts (each method returns null if no matching records)
        UCV_Alerts_Helper.AlertWrapper assetServiceAlert = UCV_Alerts_Helper.getAssetServiceAlert(ccid);
        UCV_Alerts_Helper.AlertWrapper nearingTermAlert = UCV_Alerts_Helper.getNearingTermAlert(ccid);
        UCV_Alerts_Helper.AlertWrapper pastDueAlert = UCV_Alerts_Helper.getPastDueAlert(ccid);
        UCV_Alerts_Helper.AlertWrapper upcomingDueAlert = UCV_Alerts_Helper.getUpcomingDueAlert(ccid);
        
        // Add non-null alerts to the list
        if (assetServiceAlert != null) {
            alerts.add(assetServiceAlert);
        }
        if (nearingTermAlert != null) {
            alerts.add(nearingTermAlert);
        }
        if (pastDueAlert != null) {
            alerts.add(pastDueAlert);
        }
        if (upcomingDueAlert != null) {
            alerts.add(upcomingDueAlert);
        }
        
        // Sort by sortOrder
        alerts.sort();
        
        return alerts;
    }

    /**
     * @description Logs usage of the UCV page. Called separately by LWC for accurate tracking.
     * @param accountId The Account Id being viewed
     */
    @AuraEnabled
    public static void logUCVAccess(Id accountId) {
        if (accountId == null || accountId.getSObjectType() != Account.SObjectType) {
            return;
        }
        
        try {
            List<Account> accounts = [
                SELECT Id, Name, RR_CCID__c 
                FROM Account 
                WHERE Id = :accountId 
                WITH USER_MODE 
                LIMIT 1
            ];
            
            if (accounts.isEmpty()) {
                return;
            }
            
            // Check if user has create permission on Admin_Activity__c
            if (!Schema.sObjectType.Admin_Activity__c.isCreateable()) {
                return;
            }
            
            List<RecordType> rtList = [
                SELECT Id 
                FROM RecordType 
                WHERE SObjectType = 'Admin_Activity__c' 
                AND Name = 'UCV Usage' 
                WITH USER_MODE
                LIMIT 1
            ];
            
            if (!rtList.isEmpty()) {
                Admin_Activity__c activity = new Admin_Activity__c(
                    RecordTypeId = rtList[0].Id,
                    Ticket_Number__c = 'UCV',
                    Deployed_to_Prod_Date__c = Date.today(),
                    AutoRabit_Branch__c = accounts[0].Name + ' (' + accountId + ')',
                    AutoRabit_Commit_Label__c = accounts[0].RR_CCID__c
                );
                insert as user activity;
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'Failed to log UCV usage: ' + e.getMessage());
        }
    }
}