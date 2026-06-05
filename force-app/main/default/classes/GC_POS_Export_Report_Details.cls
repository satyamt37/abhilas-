/*
- @author  Clay Phillips 
- @description
- This class is used for grabbing the POS report details
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 2 OCT 2024     CAT FI (Clay Phillips)          Initial Creation 
- 3 OCT 2024     CAT FI (Clay Phillips)          Changed Association Id to a formula on POS Access and escaped single quotes on start and end date parameters 
- 24 JUNE 2025   CAT FI (Clay Phillips)          Moved callout and response wrapper to a new class, API_POS_Export_Report_Details, to follow best practices and to handle callouts for FISERV
*/

public with sharing class GC_POS_Export_Report_Details {
    // Main class method. Returns a wrapper class from API_POS_Export_Report_Details with the response body of the report callout,
    // the transaction fee of the dealer, and the user's currency code
    @AuraEnabled
    public static API_POS_Export_Report_Details.ReportDetailsWrapper getReportDetails(String startDate, String endDate, Boolean hasDiscount){
        API_POS_Export_Report_Details.ReportDetailsWrapper reportDetailsWrapper = new API_POS_Export_Report_Details.ReportDetailsWrapper();
        try{
            if(startDate == null || endDate == null){
                throw new AuraHandledException('Start Date and End Date are required.');
            }

            List<POS_Dealer_Locations__c> dealerLocations;
            User loggedInUser = GC_Utility.currentUser;
            String contactId = loggedInUser.ContactId;
            
            // Grabs the dealer locations associated with the logged in user so their association Ids can be used in the callout
            try{
                dealerLocations = [SELECT Id,
                                        Dealer_Association_Id__c, 
                                        Merchant_ID__c
                                        FROM POS_Dealer_Locations__c
                                        WHERE Contact__c = :contactId
                                        WITH USER_MODE];
            } catch(QueryException e){
                //Need actual error on the system side for debugging but we don't want to expose the specifc error to the client side for security reasons
                System.debug('SOQL error: '+ e.getMessage());
                reportDetailsWrapper.errorMessage = 'Generic error';
            }

            if(dealerLocations == null || dealerLocations.size() == 0){
                //Need actual error on the system side for debugging but we don't want to expose the specifc error to the client side for security reasons
                System.debug('No dealer locations found');
                reportDetailsWrapper.errorMessage = 'Generic error';
            } else{
                reportDetailsWrapper = API_POS_Export_Report_Details.getReportDetails(loggedInUser, dealerLocations, startDate, endDate, hasDiscount);
            }
        } catch(AuraHandledException e){
            System.debug('AuraHandledException: ' + e.getMessage());
            reportDetailsWrapper.errorMessage = 'Generic error';
        }

        return reportDetailsWrapper;
    }
}