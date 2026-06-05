@RestResource(urlMapping='/DealerHolds')
global with sharing class DealerHoldsApi_List {
    private static final Blob invalidRequestError = Blob.valueOf(
        '{' + '\n' +
        '\t' + '"status": "error",' + '\n' +
        '\t' + '"message": "Invalid request: must provide EITHER ' +
        'a list of \'assetStockNumbers\' OR ' +
        'a list of \'dealerCodes\'"' + '\n' +
        '}'
    );
    
    private enum RequestType {
        INVALID,
            BY_ASSET,
            BY_DEALER
            }
    
    @HttpPost
    global static void run() {
        RestContext.response.headers.put('Content-Type', 'application/json');
        
        DealerHoldsApi_List.Request request = (DealerHoldsApi_List.Request)JSON.deserialize(
            RestContext.request.requestBody.toString(),
            DealerHoldsApi_List.Request.class
        );
        
        DealerHoldsApi_List.Response response;
        switch on request.requestType() {
            when BY_ASSET {
                response = getByAssets(request.assetStockNumbers);
            }
            when BY_DEALER {
                response = getByDealers(request.dealerCodes);
            }
            when else {
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = invalidRequestError;
                return;
            }
        }
        
        RestContext.response.statusCode = 200;
        RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(response));
    }
    
    private static DealerHoldsApi_List.Response getByAssets(List<String> assetStockNumbers) {
        
        //Added OnBehalf Name for Cat used to store full name - SM - 2970
        //ALM 3267 - Added a filter to only send the list from last 60 days
        List<Dealer_Hold__c> matchingHolds = [
            SELECT
            Asset__r.Name,
            Dealer_Code__c,
            Submitted_By_Username__c,
            Submitted_By_Email__c,
            Submitted_By_First_Name__c,
            Submitted_By_Last_Name__c,
            Requested_By__c,
            Email_Address__c,
            Hold_Starts__c,
            Start_Hold_Date__c,
            On_Behalf_Of_Name__c,
            Hold_Ends__c,
            Hold_Expires_Date__c,
            Send_Sold_Email__c,
            Comments__c
            FROM Dealer_Hold__c
            WHERE Asset__r.Name IN :assetStockNumbers AND (Hold_Ends__c = NEXT_N_DAYS:60 OR Hold_Ends__c = LAST_N_DAYS:60)
        ];
        
        List<HoldsByAsset> holdsByAsset = getHoldsByAsset(matchingHolds);
        return new DealerHoldsApi_List.Response(holdsByAsset);
    }
    
    private static List<HoldsByAsset> getHoldsByAsset(List<Dealer_Hold__c> holds) {
        Map<String, List<Dealer_Hold__c>> holdsMap = new Map<String, List<Dealer_Hold__c>>();
        for (Dealer_Hold__c hold : holds) {
            if (!holdsMap.containsKey(hold.Asset__r.Name)) {
                holdsMap.put(hold.Asset__r.Name, new List<Dealer_Hold__c>());
            }
            
            holdsMap.get(hold.Asset__r.Name).add(hold);
        }
        
        List<HoldsByAsset> holdsByAsset = new List<HoldsByAsset>();
        for (String assetName : holdsMap.keySet()) {
            List<Dealer_Hold__c> currentAssetHolds = holdsMap.get(assetName);
            
            DealerHoldsApi_NextValidHoldObj nextValidHold = DealerHoldsApi_NextValidHoldObj.getNextValidHold(
                currentAssetHolds
            );
            
            List<DealerHoldsApi_HoldObj> apiHolds = new List<DealerHoldsApi_HoldObj>();
            for (Dealer_Hold__c hold : currentAssetHolds) {
                apiHolds.add(new DealerHoldsApi_HoldObj(hold));
            }
            
            holdsByAsset.add(new HoldsByAsset(
                assetName,
                nextValidHold,
                apiHolds
            ));
        }
        
        return holdsByAsset;
    }
    
    private static DealerHoldsApi_List.Response getByDealers(List<String> dealerCodes) {
        //ALM 3267 - Added a filter to only send the list from last 60 days
        List<Dealer_Hold__c> matchingHolds = [
            SELECT
            Asset__r.Name,
            Dealer_Code__c,
            Submitted_By_Username__c,
            Submitted_By_Email__c,
            Submitted_By_First_Name__c,
            Submitted_By_Last_Name__c,
            Requested_By__c,
            Email_Address__c,
            Hold_Starts__c,
            Start_Hold_Date__c,
            On_Behalf_Of_Name__c,
            Hold_Ends__c,
            Hold_Expires_Date__c,
            Send_Sold_Email__c,
            Comments__c
            FROM Dealer_Hold__c
            WHERE Dealer_Code__c IN :dealerCodes AND (Hold_Ends__c = NEXT_N_DAYS:60 OR Hold_Ends__c = LAST_N_DAYS:60)
        ];
        
        List<HoldsByDealer> holdsByDealer = getHoldsByDealer(matchingHolds);
        return new DealerHoldsApi_List.Response(holdsByDealer);
    }
    
    private static List<HoldsByDealer> getHoldsByDealer(List<Dealer_Hold__c> holds) {
        Map<String, List<Dealer_Hold__c>> holdsMap = new Map<String, List<Dealer_Hold__c>>();
        for (Dealer_Hold__c hold : holds) {
            if (!holdsMap.containsKey(hold.Dealer_Code__c)) {
                holdsMap.put(hold.Dealer_Code__c, new List<Dealer_Hold__c>());
            }
            
            holdsMap.get(hold.Dealer_Code__c).add(hold);
        }
        
        List<HoldsByDealer> holdsByDealer = new List<HoldsByDealer>();
        for (String dealerCode : holdsMap.keySet()) {
            List<Dealer_Hold__c> dealerHolds = holdsMap.get(dealerCode);
            List<HoldsByAsset> holdsByAsset = getHoldsByAsset(dealerHolds);
            holdsByDealer.add(
                new HoldsByDealer(dealerCode, holdsByAsset)
            );
        }
        
        return holdsByDealer;
    }
    
    global class Request {
        public List<String> assetStockNumbers { get; set; }
        public List<String> dealerCodes { get; set; }
        
        public Request() {
            this.assetStockNumbers = new List<String>();
            this.dealerCodes = new List<String>();
        }
        
        public RequestType requestType() {
            Boolean hasAssets =
                this.assetStockNumbers != null &&
                !this.assetStockNumbers.isEmpty();
            Boolean hasDealers =
                this.dealerCodes != null &&
                !this.dealerCodes.isEmpty();
            
            // Requests must have only one form of search criteria
            if (hasAssets && hasDealers) {
                return RequestType.INVALID;
            }
            
            if (hasAssets) {
                return RequestType.BY_ASSET;
            }
            
            if (hasDealers) {
                return RequestType.BY_DEALER;
            }
            
            return RequestType.INVALID;
        }
    }
    
    global class Response {
        public List<HoldsByAsset> holdsByAsset { get; set; }
        public List<HoldsByDealer> holdsByDealer { get; set; }
        
        public Response(List<HoldsByAsset> holds) {
            this.holdsByAsset = holds;
        }
        
        public Response(List<HoldsByDealer> holds) {
            this.holdsByDealer = holds;
        }
    }
    
    global class HoldsByAsset {
        public String assetStockNumber { get; set; }
        public DealerHoldsApi_NextValidHoldObj nextValidHold { get; set; }
        public List<DealerHoldsApi_HoldObj> existingHolds { get; set; }
        
        public HoldsByAsset(
            String assetStockNumber,
            DealerHoldsApi_NextValidHoldObj nextValidHold,
            List<DealerHoldsApi_HoldObj> existingHolds
        ) {
            this.assetStockNumber = assetStockNumber;
            this.nextValidHold = nextValidHold;
            this.existingHolds = existingHolds;
        }
    }
    
    global class HoldsByDealer {
        public String dealerCode { get; set; }
        public List<HoldsByAsset> heldAssets { get; set; }
        
        public HoldsByDealer(
            String dealerCode,
            List<HoldsByAsset> heldAssets
        ) {
            this.dealerCode = dealerCode;
            this.heldAssets = heldAssets;
        }
    }
}