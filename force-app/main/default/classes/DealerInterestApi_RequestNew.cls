@RestResource(urlMapping='/DealerInterests/RequestNew')
global with sharing class DealerInterestApi_RequestNew {
    @HttpPost
    global static void run() {
        RestContext.response.headers.put('Content-Type', 'application/json');
        DealerInterestAPI_InterestObj request = (DealerInterestAPI_InterestObj)JSON.deserialize(
            RestContext.request.requestBody.toString(),
            DealerInterestAPI_InterestObj.class
        );
        
        if (!validateRequest(request)) {
            return;
        }
        
        ID assetId = getAssetIdFromStockNumber(request.assetStockNumber);
        ID dealerId = getDealerIdFromCode(request.dealerCode);
        
        try {
            insert new Dealer_Interest__c(
                Asset__c = assetId,
                Dealer_Name__c = dealerId,
                CreatedById = UserInfo.getUserId(),
                Submitted_By_Name__c = request.submittedBy.Name,
                Email_Address__c = request.submittedBy.emailAddress,
                Interest_Opened__c = request.startDate,
                Comments__c = request.comments
            );
            
            setSuccessResponse();
        } catch (Exception e) {
            setGenericErrorResponse(e.getMessage());
        }
    }
    
    private static Boolean validateRequest(DealerInterestAPI_InterestObj request) {
        String invalidRequestMessage = String.join(new List<String> {
            'Invalid request; requests must contain:',
                '(1) an existing "assetStockNumber";',
                '(2) an existing "dealerCode";',
                '(3) a valid "startDate" and "endDate";',
                '(4) an "endDate" that occurs after "startDate";',
                '(5) a "submittedBy.username" that corresponds to an existing CWS ID;',
                '(6) a valid "submittedBy.emailAddress"; and',
                '(7) non-empty "submittedBy.firstName" and "submittedBy.lastName"'
                }, '\n  ');
        
        String invalidDaterequestMessage = String.join(new List<String> {
            'Invalid request: Request must contain:',
                'A valid "Start Date"',
                'an "end Date" occurs after "Start Date"'
                }, '\n');
        
        String invalidAssetMessage = String.join(new List<String> {
            'Invalid request: Request must contain:',
                'A valid "Asset Stock Number"'
                }, '\n');
        
        String invalidDealerNameMessage = String.join(new List<String> {
            'Invalid request: Request must contain:',
                'A valid "DealerName"'
                }, '\n');
        
        String invalidSubmittedByNameMessage = String.join(new List<String> {
            'Invalid request: Request must contain:',
                'a "submittedBy.username" that corresponds to an existing CWS ID;',
                ' a valid "submittedBy.emailAddress"; and',
                ' non-empty "submittedBy.firstName" and "submittedBy.lastName"'
                }, '\n');
        
        // Must contain start/end dates,
        // and end must come after start
        if (request.startDate == null) {
            setGenericErrorResponse(invalidDaterequestMessage);
            return false;
        }
        
        // Must contain an existing asset stock number
        ID assetId = getAssetIdFromStockNumber(request.assetStockNumber);
        if (assetId == null) {
            setGenericErrorResponse(invalidAssetMessage);
            return false;
        }
        
        // Must contain an existing dealer code
        ID dealerId = getDealerIdFromCode(request.dealerCode);
        if (dealerId == null) {
            setGenericErrorResponse(invalidDealerNameMessage);
            return false;
        }
        
        if (request.submittedBy == null) {
            setGenericErrorResponse(invalidSubmittedByNameMessage);
            return false;
        }
        
        if (String.isBlank(request.submittedBy.Name)) {
            setGenericErrorResponse(invalidSubmittedByNameMessage);
            return false;
        }
        
        if (
            String.isBlank(request.submittedBy.emailAddress) ||
            !request.submittedBy.emailAddress.contains('@')
        ) {
            setGenericErrorResponse(invalidSubmittedByNameMessage);
            return false;
        }
        
        return true;
    }
    
    private static ID getAssetIdFromStockNumber(String stockNumber) {
        List<Asset__c> assets = [
            SELECT ID
            FROM Asset__c
            WHERE Name = :stockNumber
            LIMIT 1
        ];
        
        if (assets.isEmpty()) {
            return null;
        }
        
        return assets[0].ID;
    }
    
    private static ID getDealerIdFromCode(String dealerCode) {
        List<Account> dealers = [
            SELECT ID
            FROM Account
            WHERE Dealer_Code_Short__c = :dealerCode
            LIMIT 1
        ];
        
        if (dealers.isEmpty()) {
            return null;
        }
        
        return dealers[0].ID;
    }
    
    private static void setSuccessResponse() {
        RestContext.response.statusCode = 200;
        RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(
            DealerInterestApi_RequestNew.successResponse()
        ));
    }
    private static Response successResponse() {
        return new Response('success', null);
    }
    
    global class Response {
        public String status { get; set; }
        public String message { get; set; }
        
        public Response(
            String status,
            String message
        ) {
            this.status = status;
            this.message = message;
            
        }
    }
    private static Response genericErrorResponse(String message) {
        return new Response('error', message);
    }
    private static void setGenericErrorResponse(String message) {
        RestContext.response.statusCode = 400;
        RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(
            DealerInterestApi_RequestNew.genericErrorResponse(message)
        ));
    }
}