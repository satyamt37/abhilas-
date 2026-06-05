public with sharing class GC_CVA_Parts_Callout implements database.AllowsCallouts{
    public class partsWrapper{
        @AuraEnabled public boolean isError;
        @AuraEnabled public string status;
        @AuraEnabled public partsResponseWrapper getPartsListResponse;
    }
    public class partsResponseWrapper{
        @AuraEnabled public list<partListItem> partsList;
    }
    public class partListItem{
        @AuraEnabled public string serialNumber;
        @AuraEnabled public double reimbursementAmount;
        @AuraEnabled public string partNumber;
        @AuraEnabled public string partName;
        @AuraEnabled public string contentId;
        @AuraEnabled public double quantity;
        @AuraEnabled public double price;
        @AuraEnabled public double partPrice;
        @AuraEnabled public double totalPrice;
        @AuraEnabled public double reimbursementTotal;
    }

    public class requestWrapper{
        public string serialNumber;
        public string interval;
        public string equipmentConfiguration;
        public string generation;
        public string preventativeMaintenance;
        public String laborRateCode;
        public String filterDiscountRate;
        public String dwhInstance;
    }

    @AuraEnabled
    public static partsWrapper partsCallout(string serialNumber, string interval, string equipmentConfiguration, string generation, string preventativeMaintenance, string laborRateCode, String filterDiscountRate){
        partsWrapper result = new partsWrapper();
        requestWrapper partsRequest = new requestWrapper();
        partsRequest.serialNumber = serialNumber.substring(0, 3);
        partsRequest.interval = interval;
        partsRequest.equipmentConfiguration = equipmentConfiguration;
        partsRequest.generation = generation;
        partsRequest.preventativeMaintenance = preventativeMaintenance;
        partsRequest.laborRateCode = laborRateCode;
        partsRequest.filterDiscountRate = filterDiscountRate != null ? String.valueOf(filterDiscountRate) : '0.0';
        partsRequest.dwhInstance = GC_CVA_Utilities.getSetting('Setting', 'Parts_Callout_Instance', null);
		String partsCalloutEndpoint = GC_CVA_Utilities.getSetting('Setting', 'Parts_Callout_Endpoint', null);
        String partsCalloutTimeout = GC_CVA_Utilities.getSetting('Setting', 'Parts_Callout_Timeout', null);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('GET');
        //request.setHeader('Content-Type', 'application/json');
        request.setBody(JSON.serialize(partsRequest));
        request.setEndpoint(partsCalloutEndpoint);
        request.setTimeout(integer.valueof(partsCalloutTimeout));
        system.debug('request = ' + request.getbody());
        try{
            HttpResponse partsResponse = http.send(request);
            system.debug('got response? ' + partsResponse.getbody());
            
            string jsonStr = partsResponse.getbody();  

            integer socStatusCode = partsResponse.getStatusCode();
            system.debug('jsonStr ===>'+jsonStr);
            if (socStatusCode != 200){
                result.isError = true;
                result.status = partsResponse.getStatus();
            }
            if (string.isnotblank(partsResponse.getbody())){
                result = (partsWrapper)JSON.deserialize(jsonStr,partsWrapper.class);
                result.isError = false;
                result.status = partsResponse.getStatus();
                for(partListItem pli : result.getPartsListResponse.partsList) {
                    pli.totalPrice = pli.reimbursementTotal;
                    pli.price = pli.partPrice;
                }
            }
        }catch (Exception e){
            system.debug(e.getMessage());
            result.status = e.getMessage();
        }
        System.debug('results '+result);
        return result;
    }
}