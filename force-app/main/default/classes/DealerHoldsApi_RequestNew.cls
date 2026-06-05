@RestResource(urlMapping='/DealerHolds/RequestNew')
global with sharing class DealerHoldsApi_RequestNew {
    @HttpPost
    global static void run() {
        
        RestContext.response.headers.put('Content-Type', 'application/json');

        DealerHoldsApi_HoldObj request = (DealerHoldsApi_HoldObj)JSON.deserialize(
            RestContext.request.requestBody.toString(),
            DealerHoldsApi_HoldObj.class
        );

        if (!validateRequest(request)) {
            return;
        }

        DealerHoldsApi_NextValidHoldObj nextValidHold = DealerHoldsApi_NextValidHoldObj.getNextValidHold(request.assetStockNumber);
        if (request.startDate < nextValidHold.startDate) {
            setHoldConflictErrorResponse(nextValidHold);
            return;
        }

        ID assetId = getAssetIdFromStockNumber(request.assetStockNumber);
        ID dealerId = getDealerIdFromCode(request.dealerCode);
        // Change the onBehalfName to Full Name sent by Cat Used - SM - ALM 2970
        String onBehalfOfName = request.onBehalfOf == null
            ? null
            : request.onBehalfOf.name;
        String onBehalfOfEmail = request.onBehalfOf == null
            ? null
            : request.onBehalfOf.emailAddress;
        // Added new field to store the userName of the onbehalfOfUserName - SM - ALM 2970
        String onBehalfOfUserName = request.onBehalfOf == null
            ? null
            : request.onBehalfOf.username;
       
        try {
            insert new Dealer_Hold__c(
                Asset__c = assetId,
                Dealer_Name__c = dealerId,
                CreatedById = UserInfo.getUserId(),
                Submitted_By_Username__c = request.submittedBy.username,
                Submitted_By_Email__c = request.submittedBy.emailAddress,
                Submitted_By_First_Name__c = request.submittedBy.firstName,
                Submitted_By_Last_Name__c = request.submittedBy.lastName,
                Requested_By__c = onBehalfOfName,
                Email_Address__c = onBehalfOfEmail,
                On_Behalf_Of_Name__c = onBehalfOfUserName,
                Hold_Starts__c = request.startDate,
                Hold_Ends__c = request.endDate,
                Send_Sold_Email__c = false,
                Comments__c = request.comments
            );

            setSuccessResponse();
        } catch (Exception e) {
            setGenericErrorResponse(e.getMessage());
        }
    }

    private static Boolean validateRequest(DealerHoldsApi_HoldObj request) {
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

        // Must contain start/end dates,
        // and end must come after start
        if (
            request.startDate == null ||
            request.endDate == null ||
            request.endDate <= request.startDate
        ) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }

        // Must contain an existing asset stock number
        ID assetId = getAssetIdFromStockNumber(request.assetStockNumber);
        if (assetId == null) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }

        // Must contain an existing dealer code
        ID dealerId = getDealerIdFromCode(request.dealerCode);
        if (dealerId == null) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }

        if (request.submittedBy == null) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }

        if (String.isBlank(request.submittedBy.username)) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }
        
        if (
            String.isBlank(request.submittedBy.emailAddress) ||
            !request.submittedBy.emailAddress.contains('@')
        ) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }

        if (String.isBlank(request.submittedBy.firstName)) {
            setGenericErrorResponse(invalidRequestMessage);
            return false;
        }

        if (String.isBlank(request.submittedBy.lastName)) {
            setGenericErrorResponse(invalidRequestMessage);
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
            DealerHoldsApi_RequestNew.successResponse()
        ));
    }

    private static void setHoldConflictErrorResponse(
        DealerHoldsApi_NextValidHoldObj nextValidHold
    ) {
        RestContext.response.statusCode = 409;
        RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(
            DealerHoldsApi_RequestNew.holdConflictErrorResponse(nextValidHold)
        ));
    }

    private static void setGenericErrorResponse(String message) {
        RestContext.response.statusCode = 400;
        RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(
            DealerHoldsApi_RequestNew.genericErrorResponse(message)
        ));
    }

    global class RequestNew_LocalNextValidHold {
        public String startDate { get; set; }
        public String endDate { get; set; }

        public RequestNew_LocalNextValidHold(DealerHoldsApi_NextValidHoldObj obj) {
            this.startDate = obj.startDate.format('yyyy-MM-dd\'T\'HH:mm:ss.SSSZ');
            this.endDate = obj.endDate.format('yyyy-MM-dd\'T\'HH:mm:ss.SSSZ');
        }
    }

    global class Response {
        public String status { get; set; }
        public String message { get; set; }
        public RequestNew_LocalNextValidHold nextValidHold { get; set; }

        public Response(
            String status,
            String message,
            DealerHoldsApi_NextValidHoldObj nextValidHold
        ) {
            this.status = status;
            this.message = message;
            
            if (nextValidHold != null) {
                this.nextValidHold = new RequestNew_LocalNextValidHold(nextValidHold);
            }
        }
    }
    
    private static Response successResponse() {
        return new Response('success', null, null);
    }
    
    private static Response holdConflictErrorResponse(
        DealerHoldsApi_NextValidHoldObj nextValidHold
    ) {
        return new Response(
            'error',
            'A hold already exists for part or all of ' +
            'the date range requested.',
            nextValidHold
        );
    }
    
    private static Response genericErrorResponse(String message) {
        return new Response('error', message, null);
    }
}