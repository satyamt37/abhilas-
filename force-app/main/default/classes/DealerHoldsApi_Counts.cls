@RestResource(urlMapping='/DealerHolds/Counts')
global with sharing class DealerHoldsApi_Counts {
    private static final Blob noAssetsSpecifiedError = Blob.valueOf(
        '{' + '\n' +
        '\t' + '"status": "error",' + '\n' +
        '\t' + '"message": "Invalid request: \'assetStockNumbers\' must have at least one item"' + '\n' +
        '}'
    );

    @HttpPost
    global static void run() {
        RestContext.response.headers.put('Content-Type', 'application/json');

        DealerHoldsApi_Counts.Request request = (DealerHoldsApi_Counts.Request)JSON.deserialize(
            RestContext.request.requestBody.toString(),
            DealerHoldsApi_Counts.Request.class
        );

        if (
            request.assetStockNumbers == null ||
            request.assetStockNumbers.isEmpty()
        ) {
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = noAssetsSpecifiedError;
            return;
        }

        DealerHoldsApi_Counts.Response response = getHoldCountsByAsset(request.assetStockNumbers);

        RestContext.response.statusCode = 200;
        RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(response));
    }

    private static DealerHoldsApi_Counts.Response getHoldCountsByAsset(List<String> assetStockNumbers) {
        Map<String, Integer> holdCountsMap = new Map<String, Integer>();
        for (String asset : assetStockNumbers) {
            holdCountsMap.put(asset, 0);
        }

        List<AggregateResult> holdCounts = [
            SELECT Asset__r.Name, COUNT(ID) HoldCount
            FROM Dealer_Hold__c
            WHERE Asset__r.Name IN :assetStockNumbers
            AND Send_Sold_Email__c <> true
            AND (
                Hold_Ends__c > :Datetime.now()
                OR Hold_Expires_Date__c > TODAY
            )
            GROUP BY Asset__r.Name
        ];
        for (AggregateResult ar : holdCounts) {
            holdCountsMap.put(
                (String)ar.get('Name'),
                (Integer)ar.get('HoldCount')
            );
        }

        List<HoldCount> holdCountsByAsset = new List<HoldCount>();
        for (String asset : holdCountsMap.keySet()) {
            Integer count = holdCountsMap.get(asset);
            holdCountsByAsset.add(new HoldCount(asset, count));
        }

        return new DealerHoldsApi_Counts.Response(holdCountsByAsset);
    }

    global class Request {
        public List<String> assetStockNumbers;

        public Request() {
            this.assetStockNumbers = new List<String>();
        }

        public Request(List<String> assetStockNumbers) {
            this.assetStockNumbers = assetStockNumbers;
        }
    }

    global class Response {
        public List<HoldCount> counts { get; set; }

        public Response(List<HoldCount> holdCounts) {
            this.counts = holdCounts;
        }
    }

    global class HoldCount {
        public String assetStockNumber { get; set; }
        public Integer count { get; set; }
        
        public HoldCount(String assetStockNumber, Integer count) {
            this.assetStockNumber = assetStockNumber;
            this.count = count;
        }
    }
}