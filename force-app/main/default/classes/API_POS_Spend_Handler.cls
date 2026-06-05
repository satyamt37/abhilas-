public virtual class API_POS_Spend_Handler {
  /*  public static void handle(RestRequest req, RestResponse rsp, Boolean dealerRequest) {
        rsp.headers.put('Content-Type', 'application/json');
        
        API_CPC_POST_SpendCredit_Handler.Request request = (API_CPC_POST_SpendCredit_Handler.Request)JSON.deserialize(
            req.requestBody.toString(),
            API_CPC_POST_SpendCredit_Handler.Request.class
        );
        
        /*
            required: 
            - accountRowId
            - invoiceCurrency
            - accountCountry
            - invoiceNumber
            - spendAmount
            - invoiceType
            - dealerCustomerNumber
            - dealerCode
            - originApplicationName
            - userEmail
            optional:
            - dealerInvoiceNumber
            -spendAmountConverted
            -invoiceTotalAmount
            -invoiceTotalConverted
            -invoiceCurrencyConverted
            - originApplicationUsername
            */
        
        // Request validation stage
        
        // Populate detailed error message if the request doesn't have the required fields
    /*    Map<String, String> requiredFieldNameMap = new Map<String, String>{
            'accountRowId' => request.accountRowId,
                'accountCountry' => request.accountCountry,
                'spendAmount' => request.spendAmount,
                'invoiceType' => request.invoiceType,
                'dealerCustomerNumber' => request.dealerCustomerNumber,
                'dealerCode' => request.dealerCode,
                'originApplicationName' => request.originApplicationName,
                'invoiceCurrency' => request.invoiceCurrency
                };
                    
                    if (!dealerRequest) {
                        requiredFieldNameMap.put('userEmail', request.userEmail);
                        requiredFieldNameMap.put('invoiceNumber', request.invoiceNumber);
                    }
        
        List<String> missingFieldNameList = API_CPC_Utility.populateMissingFieldNames(requiredFieldNameMap);
        if (missingFieldNameList.size() > 0) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDetails(missingFieldNameList);
            return;
        }
        
        String userEmail = '';
        if (!dealerRequest) {
            // Email address is not formatted correctly
            userEmail = request.userEmail;
            if (!userEmail.contains('@')) {
                rsp.statusCode = 400;
                rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                    '400',
                    'Bad Request: Email address \'' + userEmail + '\' is not formatted correctly'
                );
                return;
            }
        }
        
        /*
        Upon receipt of the above information, Salesforce should then once again VALIDATE the following:
        1. Dealer Location exists
        2. Cat Credit Account number
        a) IS VALID
        b) exists
        c) Account Country is valid
        3. Cat Credit Account Balance is available and IS GREATER THAN OR EQUAL TO the Invoice Amount sent. 
        4. PCC Customer user's Email Address IS MATCHED to a Contact Email Address on the Cat Credit Account
        5. Above matched Contact IS ACTIVE
        */
        
        // 1. Dealer Location exists
  /*      List<Dealer_Location__c> dealerLocationList = [
            SELECT Name, Dealer_Name__c, Dealer_Location_Name__c, Dealer_Code__c
            FROM Dealer_Location__c
            WHERE Name = :request.dealerCode WITH USER_MODE 
            LIMIT 1
        ];
        if (dealerLocationList.isEmpty()) {
            rsp.statusCode = 404;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Not Found: Dealer Code \'' + request.dealerCode + '\' not found'
            );
            return;
        }
        
        // 2. a) Cat Credit Account number IS VALID
        ID accID = null;
        try {
            // NOTE: Invalid casting from String to ID should throw
            accID = request.accountRowId;
        } catch(Exception e) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Bad Request: Cat Credit Account \'' + request.accountRowId + '\' is not valid'
            );
            return;
        }
        
        // 2. b) Cat Credit Account number exists
        List<Account> catCreditAccountList = [
            SELECT ID, Name, AccountNumber, Account_Country__c, CurrencyIsoCode, SOURCE__c, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
            FROM Account
            WHERE ID = :accID WITH USER_MODE 
            LIMIT 1
        ];
        if (catCreditAccountList.isEmpty()) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Not Found: Cat Credit Account \'' + accID + '\' does not exist'
            );
            return;
        }
        
        Account catCreditAccount = catCreditAccountList[0];
        if (String.isBlank(catCreditAccount.AccountNumber)) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Bad Request: Cat Credit Account number is blank'
            );
            return;
        }
        
        /* if (catCreditAccount.AccountNumber.length() != 16) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
            '400',
            'Bad Request: Cat Credit Account number is not 16 digits'
            );
            return;
            } */
        
     /*   if (catCreditAccount.RecordType.Name != 'Cat Credit Account Type') {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Bad Request: Cat Credit Account number is not \'Cat Credit Account Type\''
            );
            return;
        }
        
        // 2. c) Account Country is valid
        if (catCreditAccount.Account_Country__c != request.accountCountry) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Bad Request: Account Country \'' + request.accountCountry + '\' does not match to the country on Cat Credit Account'
            );
            return;
        }
        
        // 3. Cat Credit Account Balance is available and IS GREATER THAN OR EQUAL TO the Invoice Amount sent.
        Decimal catCreditAccountBalance = catCreditAccount.CPC_Prepaid_Credit_Account_Balance__c;
        Decimal requestedInvoiceAmount = Decimal.valueOf(request.spendAmount);
        if (catCreditAccountBalance < requestedInvoiceAmount) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Bad Request: Insufficient Cat Credit Account balance: ' + catCreditAccountBalance
            );
            return;
        }
        String customerContactName = '';
        if (!dealerRequest && String.isNotBlank(userEmail)) {
            // 4. PCC Customer user's Email Address IS MATCHED to a Contact Email Address on the Cat Credit Account
            List<Contact> contactList = API_CPC_Utility.populateContactList(accID, userEmail);
            if (contactList.isEmpty()) {
                rsp.statusCode = 400;
                rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                    '400',
                    'Unauthorized: User email \'' + userEmail + '\' does not match to any contact on Cat Credit Account'
                );
                return;
            }
            
            // 5. Above matched Contact IS ACTIVE
            List<Contact> activeContactList = new List<Contact>();
            for (Contact con : contactList) {
                if (con.Inactive__c == false) {
                    activeContactList.add(con);
                }
            }
            
            if (activeContactList.isEmpty()) {
                rsp.statusCode = 400;
                rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                    '400',
                    'Unauthorized: Contact with requested user email \'' + userEmail + '\' is inactive'
                );
                return;
            }
            
            customerContactName = activeContactList[0].Name;
        }
        // 6  Dealer Account Currency to Request Currency
        if (dealerRequest && catCreditAccount.CurrencyIsoCode != request.invoiceCurrency) {
            rsp.statusCode = 400;
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '400',
                'Bad Request: ' + request.invoiceCurrency + '\' does not match account currency'
            );
            return;
        }
        // Validation is done
        // Now, let's get down to business
        
        // 1. QUERY all Cat Credits issued for the customer's Cat Credit Account,
        // and SORT them by Expiration Date (soonest expiring will be charged first)
        List<CPC_Prepaid_Credit__c> catCreditList = [
            SELECT ID, CPC_Status__c, CPC_Expiration_Date__c, CPC_Amount_Remaining__c, Source__c, CurrencyIsoCode
            FROM CPC_Prepaid_Credit__c
            WHERE Account__r.ID = :catCreditAccount.ID
            AND CPC_Status__c = 'Active'
            AND CPC_Amount_Remaining__c > 0 WITH USER_MODE  
            ORDER BY CPC_Expiration_Date__c ASC  
        ];
        
        /*
            required: 
            - accountRowId
            - accountCountry
            - invoiceNumber
            - spendAmount
            - invoiceType
            - dealerCustomerNumber
            - dealerCode
            - originApplicationName
            - userEmail
            - invoiceCurrency
            optional:
            - dealerInvoiceNumber
            - originApplicationUsername
            */
     /*   list<CPC_Prepaid_Credit_POS_Order__c> lstposOrder = new list<CPC_Prepaid_Credit_POS_Order__c>();
        
        // 2. CREATE a Cat Credit POS Order with the Request Body criteria mapped to corresponding fields in Salesforce
        CPC_Prepaid_Credit_POS_Order__c posOrder = new CPC_Prepaid_Credit_POS_Order__c(
            Account__c = catCreditAccount.ID,
            CPC_Transacting_Account_Name__c = catCreditAccount.Name,
            CPC_Transacting_Account_Number__c = catCreditAccount.AccountNumber,
            CurrencyIsoCode = catCreditAccount.CurrencyIsoCode,
            Source__c = catCreditAccount.SOURCE__c,
            Dealer_Name__c = dealerLocationList[0].Dealer_Name__c,
            CPC_Dealer_Code__c = dealerLocationList[0].Dealer_Code__c,
            CPC_Dealer_Location_Name__c = dealerLocationList[0].Dealer_Location_Name__c,
            CPC_Dealer_Location_Code__c = dealerLocationList[0].Name,
            CPC_Dealer_Customer_Number__c = request.dealerCustomerNumber,
            CPC_Dealer_Invoice_Type__c = request.invoiceType,
            CPC_Dealer_Invoice_Amount__c = String.isBlank(request.invoiceTotalAmount) ? 0 : Decimal.valueOf(request.invoiceTotalAmount),
            POS_Order_Spent_Amount_Converted__c = String.isBlank(request.spendAmountConverted) ? 0 : Decimal.valueOf(request.spendAmountConverted),
            Dealer_Invoice_Amount_Converted__c = String.isBlank(request.invoiceTotalConverted) ? 0 : Decimal.valueOf(request.invoiceTotalConverted), 
            Currency_Converted__c = request.invoiceCurrencyConverted,
            CPC_Origination_Invoice_Number__c = request.invoiceNumber,
            CPC_Origination_System__c = request.originApplicationName
        );
        
        if (!dealerRequest && String.isNotBlank(customerContactName)) {
            posOrder.CPC_Transacting_Contact_Name__c = customerContactName;
        }
        
        if (String.isNotBlank(request.dealerInvoiceNumber)) {
            posOrder.CPC_Dealer_Invoice_Number__c = request.dealerInvoiceNumber;
        }
        lstposOrder.add(posOrder);
        // Create Cat Credit POS Order
        API_CPC_Utility.Response response = createOrder(lstposOrder);
        if (response == null) {
            rsp.statusCode = 500;  // Should this be another code???
            rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                '500', 'Could not create POS order'
            );
            return;
        }
        
        // 3. CREATE a corresponding Cat Credit Transaction on each of the applicable Cat Credits on the Account
        // in the order of Expiration Date (soonest expiring first) until the balance to be deducted (Dealer Invoice Amount)
        // has been satisfied.
        Decimal remainingInvoiceAmount = requestedInvoiceAmount;
        for (CPC_Prepaid_Credit__c ppc : catCreditList) {
            Decimal transactionAmount = Math.min(remainingInvoiceAmount, ppc.CPC_Amount_Remaining__c);
            Decimal remainingCreditBalance = ppc.CPC_Amount_Remaining__c - transactionAmount;
            
            list<CPC_Prepaid_Credit_Transaction__c> lstxaction = new list<CPC_Prepaid_Credit_Transaction__c>();
            CPC_Prepaid_Credit_Transaction__c xaction = new CPC_Prepaid_Credit_Transaction__c(
                CurrencyIsoCode = ppc.CurrencyIsoCode,
                Source__c = ppc.Source__c,
                CPC_Prepaid_Credit__c = ppc.ID,
                CPC_Prepaid_Credit_POS_Order__c = response.orderId,
                CPC_Transacting_Account_Name__c = catCreditAccount.Name,
                CPC_Transacting_Account_Number__c = catCreditAccount.AccountNumber,
                CPC_Transaction_Amount__c = -1 * transactionAmount,  // Insert as negative
                CPC_Prepaid_Credit_Balance_Remaining__c = remainingCreditBalance,
                CPC_Transaction_Date__c = Date.today(),
                CPC_Transaction_Type__c = 'PURCHASE'
                // TODO: Populate other fields later if needed
            );
            lstxaction.add(xaction);
            // Insert Cat Credit Transaction
            try {
                SObjectAccessDecision newCreatexaction = Security.stripInaccessible(AccessType.CREATABLE, lstxaction);
                insert newCreatexaction.getRecords();
                //insert xaction;
            } catch(Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                rsp.statusCode = 500;  // Should this be another code???
                rsp.responseBody = API_CPC_Utility.generateErrorDescription(
                    '500', 'Could not create Cat Credit Transaction'
                );
                return;
            }
            
            // Check the remaining Invoice Amount
            remainingInvoiceAmount -= transactionAmount;
            if (remainingInvoiceAmount > 0) {
                System.debug('Remaining Invoice Amount: ' + remainingInvoiceAmount);
            } else {
                break;  // exit early
            }
        }
        
        // Success
        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serializePretty(response));
    }
    private static API_CPC_Utility.Response createOrder(list<CPC_Prepaid_Credit_POS_Order__c> posOrder) {
        
        try {
            SObjectAccessDecision newCreatexaction = Security.stripInaccessible(AccessType.CREATABLE, posOrder);
            insert newCreatexaction.getRecords();
            posOrder = newCreatexaction.getRecords();
            System.debug('**After accessible****'+newCreatexaction.getRecords());
            //insert posOrder;
        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.INFO, e.getStackTraceString());
            return null;
        }
        // Get POS Order Name (i.e. AutoNumber generated after insert)
        System.debug('Inserted POS Order ID: ' + posOrder[0].ID);
        System.debug('Inserted POS Order Name: ' + posOrder[0].Name);
        CPC_Prepaid_Credit_POS_Order__c recordedOrder = [
            SELECT ID, Name FROM CPC_Prepaid_Credit_POS_Order__c WHERE ID = :posOrder[0].ID WITH USER_MODE 
        ];
        return new API_CPC_Utility.Response(recordedOrder.ID, recordedOrder.Name, 'created');
    }
    public class Request {
        // required
        public String accountRowId;
        public String accountCountry;
        public String invoiceNumber;
        public String spendAmount;
        public String invoiceType;
        public String dealerCustomerNumber;
        public String dealerCode;
        public String originApplicationName;
        public String userEmail;
        public String invoiceCurrency;
        // optional
        public String dealerInvoiceNumber;
        public String originApplicationUsername;
        public String spendAmountConverted;
        public String invoiceTotalAmount;
        public String invoiceTotalConverted;
        public String invoiceCurrencyConverted;
        
        public Request() {}
        
        public Request(
            String accountRowId,
            String accountCountry,
            String invoiceNumber,
            String spendAmount,
            String invoiceType,
            String dealerCustomerNumber,
            String dealerCode,
            String originApplicationName,
            String userEmail,
            String dealerInvoiceNumber,
            String originApplicationUsername,
            String spendAmountConverted,
            String invoiceTotalAmount,
            String invoiceTotalConverted,
            String invoiceCurrency,
            String invoiceCurrencyConverted
        ) {
            this.accountRowId = accountRowId;
            this.accountCountry = accountCountry;
            this.invoiceNumber = invoiceNumber;
            this.spendAmount = spendAmount;
            this.invoiceType = invoiceType;
            this.dealerCustomerNumber = dealerCustomerNumber;
            this.dealerCode = dealerCode;
            this.originApplicationName = originApplicationName;
            this.userEmail = userEmail;
            this.dealerInvoiceNumber = dealerInvoiceNumber;
            this.originApplicationUsername = originApplicationUsername;
            this.spendAmountConverted = spendAmountConverted;
            this.invoiceTotalAmount = invoiceTotalAmount;
            this.invoiceTotalConverted = invoiceTotalConverted;
            this.invoiceCurrency = invoiceCurrency;
            this.invoiceCurrencyConverted = invoiceCurrencyConverted;
        }
    } */
    
}