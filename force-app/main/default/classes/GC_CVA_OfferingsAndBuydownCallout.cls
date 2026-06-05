public with sharing class GC_CVA_OfferingsAndBuydownCallout {
    @AuraEnabled 
    public static ResponseWrapper getOffersAndBuydowns(RequestWrapper req) {
        try{
            System.debug(JSON.serializePretty(req));
            OfferingRequest request = new OfferingRequest(req);
            OfferingResponse response = sendRequest(request);
            return new ResponseWrapper(response);
        } catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static OfferingResponse sendRequest(OfferingRequest req) {
        OfferingResponse result = new OfferingResponse();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'offers_and_buydowns_timeout', 'GC_CVA_OfferingsAndBuydownCallout');
		Integer timeoutValue = (timeoutString!=null) ? Integer.valueOf(timeoutString) : 30000;
        String endpoint = GC_CVA_Utilities.getSetting('Setting', 'offers_and_buydowns_callout_url', 'GC_CVA_OfferingsAndBuydownCallout');
        request.setMethod('POST');
        request.setBody(JSON.serialize(req));
        request.setTimeout(timeoutValue);
        request.setEndpoint(endpoint);
        System.debug('Request body: ' + JSON.serializePretty(req));
        System.debug('Request: ' + request);
        try{
            HttpResponse response = http.send(request);
            System.debug('got response? ' + JSON.serializePretty(JSON.deserializeUntyped(response.getBody())));
            Integer resStatusCode = response.getStatusCode();
            if (String.isNotBlank(response.getBody())){
                String jsonStr = response.getBody();  
                result = (OfferingResponse)JSON.deserialize(jsonStr, OfferingResponse.class);
            }
            result.statusCode = resStatusCode;
            if (resStatusCode != 200){
                result.message = response.getStatus();
                // result.code = String.valueOf(response.getStatusCode());
            }
        }catch (Exception e){
            throw new AuraHandledException(e.getMessage());
        }
        return result;
    }
    private inherited sharing class OfferingRequest{
        private String model;
        private String machineStatus;
        private String dealerCode;
        private Boolean dealerDefaultOffers;
        private Boolean internalCvaOverride;
        private String transactionId;
        private String financeEligible;
		private String filterDiscountCode;
        private String laborRateCode;
        private String dwhInstance;

        public OfferingRequest(RequestWrapper req) {
            this.dwhInstance = GC_CVA_Utilities.getSetting('Setting', 'offers_and_buydowns_callout_instance', 'GC_CVA_OfferingsAndBuydownCallout');
            this.filterDiscountCode = req.filterDiscountCode;
            this.laborRateCode =req.laborRateCode;
            this.model = req.model;
            this.machineStatus = /*req.machineStatus == 'Used' ? 'Not New' : */req.machineStatus;
            this.dealerDefaultOffers = (req.dealerDefaultOffers==null) ? true : req.dealerDefaultOffers;
            this.internalCvaOverride = (req.internalCvaOverride==null) ? false : req.internalCvaOverride;
            this.financeEligible = null;
            if(req.dealerId != null && req.dealerId.getSobjectType().getDescribe().getName() == 'Account'){
                try{
                    this.dealerCode = [SELECT Id, Name, Dealer_Code_del__c FROM Account WHERE Id = :req.dealerId WITH USER_MODE].Dealer_Code_del__c;
                } catch(Exception e){
                    this.dealerCode = null;
                }
            }
            if(req.oppId != null){

            }
        }
    }

    private inherited sharing class OfferingResponse{
        private List<Offering> offerings {get;set;}
        private Integer numOfofferingRecords {get;set;}
        private List<BuydownProgram> buyDownPrograms {get;set;}
        private Integer numOfbuyDownRecords {get;set;}
        private Integer statusCode {get;set;}
        private String code {get;set;}
        private String severity {get;set;}
        private String message {get;set;}
    }

    public inherited sharing class Offering{
        @AuraEnabled public String priceId;
        @AuraEnabled public String priceDescription;
        @AuraEnabled public String machineStatus;
        @AuraEnabled public String productCategory;
        @AuraEnabled public String country;
        @AuraEnabled public String model;
        @AuraEnabled public String term;
        @AuraEnabled public String hours;
        @AuraEnabled public String serviceInterval;
        @AuraEnabled public String preventativeMaintenance;
        @AuraEnabled public String protectionCoverage;
        @AuraEnabled public String digitalService;
        @AuraEnabled public Decimal totalPrice;
        @AuraEnabled public String currencyCode;
        @AuraEnabled public String effectiveStartDate;
        @AuraEnabled public String effectiveEndDate;
        @AuraEnabled public Boolean isDefault;
        @AuraEnabled public String productGroup;
        @AuraEnabled public String productFamily;
        @AuraEnabled public String filterDiscount;
    }

    public inherited sharing class BuydownProgram{
        @AuraEnabled public String model;
        @AuraEnabled public String programCode;
        @AuraEnabled public Decimal buydownAmount;
        @AuraEnabled public String countryCode;
        @AuraEnabled public String currencyCode;
        @AuraEnabled public String startDate;
        @AuraEnabled public String endDate;
        @AuraEnabled public String machineStatus;
        @AuraEnabled public String businessUnitCode;
        @AuraEnabled public String financeEligible;
    }
    
    public inherited sharing class RequestWrapper{
        @AuraEnabled public String model {get;set;}
        @AuraEnabled public String laborRateCode {get;set;}
        @AuraEnabled public String filterDiscountCode {get;set;}
        @AuraEnabled public String machineStatus {get;set;}
        @AuraEnabled public Id dealerId {get;set;}
        @AuraEnabled public String oppId {get;set;}
        @AuraEnabled public Boolean dealerDefaultOffers {get;set;}
        @AuraEnabled public Boolean internalCvaOverride {get;set;}
    }

    public inherited sharing class ResponseWrapper{
        @AuraEnabled public List<Offering> offers;
        @AuraEnabled public List<BuydownProgram> programs;
        @AuraEnabled public ResponseStatus responseStatus;
        public ResponseWrapper(OfferingResponse response){
            this.offers = new List<Offering>();
            this.programs = new List<BuydownProgram>();
            this.responseStatus = new ResponseStatus();
            this.responseStatus.message = response.message;
            this.responseStatus.severity = response.severity;
            this.responseStatus.statusCode = response.statusCode;
            this.responseStatus.code = response.code;
            if(response.buyDownPrograms != null && ! response.buyDownPrograms.isEmpty()){
                for(BuydownProgram prog :response.buyDownPrograms){
                    if(prog.startDate!=null && prog.endDate!=null && Date.valueof(prog.startDate) <= Date.today() && Date.valueof(prog.endDate) >= Date.today()){
                        this.programs.add(prog);
                    }
                }
            }
            if(response.offerings != null && ! response.offerings.isEmpty()){
                for(Offering offer : response.offerings){
                    if(offer.effectiveStartDate!=null && offer.effectiveEndDate!=null && Date.valueOf(offer.effectiveStartDate) <= Date.today() && Date.valueOf(offer.effectiveEndDate) >= Date.today()){
                        this.offers.add(offer);
                    }
                }
            }
        }
    }

    public inherited sharing class ResponseStatus {
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String code;
        @AuraEnabled public String severity;
        @AuraEnabled public String message;
    }
}