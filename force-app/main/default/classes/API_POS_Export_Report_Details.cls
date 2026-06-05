/*
- @author  Clay Phillips 
- @description
- This makes the callout to middleware to grab the POS report details
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 24 June 2025     CAT FI (Clay Phillips)          Initial Creation 
*/

public with sharing class API_POS_Export_Report_Details {
    public static ReportDetailsWrapper getReportDetails(User currentUser, List<POS_Dealer_Locations__c> dealerLocations, String startDate, String endDate, Boolean hasDiscount){
        ReportDetailsWrapper reportDetailsWrapper = new ReportDetailsWrapper();

        // Grabs the country record associated with the logged in user
        TA_Country__c userCountry = GC_Utility.getCountrySettings();
        reportDetailsWrapper.transactionFeePercentage = userCountry.Dealer_Transaction_Fee__c;
        reportDetailsWrapper.currencyCode = userCountry.GP_Currency_Code__c;

        GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(currentUser.Portal_Country__c);
        if(countryConfig != null && String.isNotBlank(countryConfig.API_Service_Name__c)){
            HttpRequest request = new HttpRequest();
            HttpResponse response = new HttpResponse();
            Http http= new Http();
            String namedCredEndpoint;
            String requestBody = createRequestBody(countryConfig?.API_Service_Name__c, dealerLocations, startDate, endDate, hasDiscount);

            if(countryConfig?.API_Service_Name__c == API_POS_Constants.TSYS_SERVICE){
                namedCredEndpoint  = 'callout:GISDataPower_FPDMiddleware_DWAPI_DailyFunding_TSYS';
            }

            if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE){
                namedCredEndpoint  = 'callout:GISDataPower_FPDMiddleware_DWAPI_DailyFunding_FISERV';
            }

            request.setEndpoint(namedCredEndpoint);
            request.setmethod('POST');
            request.setTimeout(120000);
            request.setBody(requestBody);

            System.debug('getReportDetails request: '+ request.getBody());

            // Make the callout to get report details based on the association Ids (TSYS) or Merchant Ids (FISERV), timeframe for the transactions, and whether the transactions have a discount (TSYS)
            try {
                response = http.send(request);
                System.debug('response: ' + response.toString());
                String responseBody = response.getBody();
                System.debug('response body: ' + responseBody);
                reportDetailsWrapper.responseBody = responseBody;
            } catch(System.CalloutException e) {
                //Need actual error on the system side for debugging but we don't want to expose the specifc error to the client side for security reasons
                System.debug('Callout error: '+ e.getMessage());
                System.debug(response.toString());
                reportDetailsWrapper.errorMessage = 'Generic error';
                return reportDetailsWrapper;
            }
        } else{
            System.debug('Cannot find country config metadata record or the API Service Name value is missing for it');
            reportDetailsWrapper.errorMessage = 'Generic error';
        }

        return reportDetailsWrapper;
    }

    private static String createRequestBody(String apiServiceName, List<POS_Dealer_Locations__c> dealerLocations, String startDate, String endDate, Boolean hasDiscount){
        RequestBody requestBody = new RequestBody(); 
        String transactionId = System.today().format() + ' ' + Integer.valueof((Math.random() * 10000));
        requestBody.transactionId = transactionId;

        //Using a set here to ensure we don't have any duplicate association Ids
        Set<String> dealerIds = new Set<String>();
        for(POS_Dealer_Locations__c dealerLocation : dealerLocations){
            if(apiServiceName == API_POS_Constants.TSYS_SERVICE && String.isNotBlank(dealerLocation.Dealer_Association_Id__c)){
                dealerIds.add(dealerLocation.Dealer_Association_Id__c);
            }

            if(apiServiceName == API_POS_Constants.FISV_SERVICE && String.isNotBlank(dealerLocation.Merchant_ID__c)){
                dealerIds.add(dealerLocation.Merchant_ID__c);
            }
        }

        List<String> dealerIdList = new List<String>(dealerIds);
        requestBody.dealerIds = dealerIdList;
        requestBody.startDate = startDate;
        requestBody.endDate = endDate;

        if(apiServiceName == API_POS_Constants.TSYS_SERVICE){
            //isDiscountApplied is only needed for TSYS callouts
            requestBody.isDiscountApplied = hasDiscount;
            GP_Properties__c property = GP_Properties__c.getInstance('GC_CA_Daily_Funding_Detail');
            String instance = property.value__c;
            requestBody.dwhInstance = instance;
        }

        if(apiServiceName == API_POS_Constants.FISV_SERVICE){
            GP_Properties__c property = GP_Properties__c.getInstance('GC_CA_Daily_Funding_Detail_FISERV');
            String instance = property.value__c;
            requestBody.dwhInstance = instance;
        }

        //Passing true as the 2nd parameter so it doesn't include the null value for isDiscountApplied for FISERV callouts 
        String requestBodyString = JSON.serialize(requestBody, true);

        //TYSY and FISERV use different values to match dealers but didn't think we should use two separate request body wrappers since the requests are 90% identical
        if(apiServiceName == API_POS_Constants.TSYS_SERVICE){
            requestBodyString = requestBodyString.replace('dealerIds', 'associationIds');
        }
        if(apiServiceName == API_POS_Constants.FISV_SERVICE){
            requestBodyString = requestBodyString.replace('dealerIds', 'merchantNumbers');
        }

        return requestBodyString;
    }

    private class RequestBody{
        private String transactionId {get; set;}
        private List<String> dealerIds {get; set;}
        private String startDate {get; set;}
        private String endDate {get; set;}
        private Boolean isDiscountApplied {get; set;}
        private String dwhInstance {get; set;}
    }

    public class ReportDetailsWrapper {
        @AuraEnabled
        public String responseBody {get; set;}

        @AuraEnabled
        public String errorMessage {get; set;}

        @AuraEnabled
        public String currencyCode {get; set;}

        @AuraEnabled
        public Decimal transactionFeePercentage {get; set;}
    }
}