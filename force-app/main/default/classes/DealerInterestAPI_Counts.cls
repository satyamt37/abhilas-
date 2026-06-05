@RestResource(urlMapping ='/DealerInterests/Counts')
global with sharing class DealerInterestAPI_Counts {
private static final Blob NOASSETSPECIFIEDERROR = Blob.valueOf(
 '{' + '\n' +
        '\t' + '"status": "error",' + '\n' +
        '\t' + '"message": "Invalid request: \'assetStockNumbers\' must have at least one item"' + '\n' +
        '}'
);

@HttpPost
global static void run() {
    RestContext.response.headers.put('Content-Type', 'application/json');
    DealerInterestAPI_Counts.Request request = (DealerInterestAPI_Counts.Request)JSON.deserialize(
        RestContext.request.requestBody.toString(), DealerInterestAPI_Counts.Request.class
    );
 
    if(request.AssetStockNumbers == null || request.AssetStockNumbers.isEmpty())
    {
        RestContext.response.StatusCode = 400;
        RestContext.response.ResponseBody = NOASSETSPECIFIEDERROR;
        return;
    }
    DealerInterestAPI_Counts.Response response = getInterestsByAsset(request.assetStockNumbers);    

    RestContext.response.StatusCode = 200;
    RestContext.response.ResponseBody = Blob.valueOf(JSON.serializePretty(response));
    }
   
    private static DealerInterestAPI_Counts.Response getInterestsByAsset(List<String> assetStockNumbers)
    {
        Map<String, Integer> interestCountsMap = new Map<String, Integer>();
        for (String asset : assetStockNumbers) {
            interestCountsMap.put(asset, 0);
        }

        List<AggregateResult> interestCounts = [
            SELECT Asset__r.Name, COUNT(ID) InterestCount
            FROM Dealer_Interest__c
            WHERE Asset__r.Name IN :assetStockNumbers
            GROUP BY Asset__r.Name
        ];
        System.debug(interestCounts);
        for (AggregateResult ar : InterestCounts) {
            interestCountsMap.put(
                (String)ar.get('Name'),
                (Integer)ar.get('InterestCount')
            );
        }

        List<InterestCount> interestCountsByAsset = new List<InterestCount>();
        for (String asset : interestCountsMap.keySet()) {
            Integer count = interestCountsMap.get(asset);
            interestCountsByAsset.add(new InterestCount(asset, count));
        }

        return new DealerInterestApi_Counts.Response(interestCountsByAsset);
    }

    global class Request {
        public List<String> assetStockNumbers;

        public request() {
            this.assetStockNumbers = new List<String>();
        }

        public request(List<String> assetStockNumbers) {
            this.assetStockNumbers = assetStockNumbers;
        }

    } 

    global class Response {
        public List<InterestCount> counts {get; set;}

        public Response(List<InterestCount> interestCounts) {
            this.counts = interestCounts;
        }
    }
    public class InterestCount {
        public string assetStockNumbers {get; set;}
        public Integer count {get; set;}

        public InterestCount(String assetStockNumbers, Integer count)
        {
            this.assetStockNumbers = assetStockNumbers;
            this.count = count;
        }
    }
}