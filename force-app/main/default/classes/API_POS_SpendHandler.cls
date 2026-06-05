public with sharing class API_POS_SpendHandler  extends API_POS_AbstractHandler {
    public static Request reqst;
    public static RestRequest restreqst;
    public static RestResponse resp;
    public static List<Account> catCreditAccountList = new list<Account>();
    public static List<Dealer_Location__c> dealerLocationList;
    public static List<CPC_Prepaid_Credit__c> catCreditList;
    public static Decimal catCreditAccountBalance;
    public static Decimal requestedInvoiceAmount;
    public static Decimal requestedInvoiceTotalAmount;
    public static Decimal remainingInvoiceAmount;
    public static void handle(RestRequest req, RestResponse rsp) {
        try{
            API_POS_Utility.uri = req.requestURI;
            restreqst = req;
            resp = rsp;
            API_POS_Utility.getApiInfo(API_POS_Utility.uri);
            if(API_POS_Utility.IS_CREDIT_DEALER){
                API_POS_AbstractHandler.handle(req,rsp);
                reqst = API_POS_AbstractHandler.requestTyped;
                if(API_POS_AbstractHandler.err != null){
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                    return;
                }
                
                CommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                CreditDealerValidations();
                if(resp.responseBody != null){
                    return;
                }
            }else{
                API_POS_AbstractHandler.handle(req,rsp);
                reqst = API_POS_AbstractHandler.requestTyped;
                if(API_POS_AbstractHandler.err != null){
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                    return;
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
                dealerLocationList = API_POS_Utility.populateDealerList(reqst.dealerCode,reqst.accountCountry);
                CommonValidations();
                if(resp.responseBody != null){
                    return;
                }
            // system.debug('**catCreditAccountList**'+catCreditAccountList);
                CreditCommerceValidations();
                if(resp.responseBody != null){
                    return;
                }
            }
            // system.debug('[#] after else!' + rsp);
           
            catCreditAccountBalance = catCreditAccountList[0].CPC_Prepaid_Credit_Account_Balance__c;
            /**US - 84169 starts */
            if (catCreditAccountBalance <=0) { 
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Cat Credit Account Balance should be greater than 0'));
                return;
            }
            //
            if (requestedInvoiceAmount <=0) { 
             rsp.statusCode = 400;
              rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
              System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tender amount should be greater than 0'));
              return;
             }
            /**US - 84169 Ends */
            
            if (catCreditAccountBalance < requestedInvoiceAmount) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderAmount greater than total Amount'));
                return;
            }
            
            if (catCreditAccountList[0].CurrencyIsoCode != reqst.tenderCurrency) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderCurrency'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'CurrecyCode mismatch'));
                return;
            }
           catCreditList = [
                SELECT ID, CPC_Status__c, CPC_Expiration_Date__c, CPC_Amount_Remaining__c, Source__c, CurrencyIsoCode
                FROM CPC_Prepaid_Credit__c
                WHERE Account__r.ID = :catCreditAccountList[0].ID
                AND CPC_Status__c = 'Active'
                AND CPC_Amount_Remaining__c > 0 WITH USER_MODE  
                ORDER BY CPC_Expiration_Date__c ASC  
            ];
            
            list<CPC_Prepaid_Credit_POS_Order__c> lstposOrder = new list<CPC_Prepaid_Credit_POS_Order__c>();
            
            // 2. CREATE a Cat Credit POS Order with the Request Body criteria mapped to corresponding fields in Salesforce
            CPC_Prepaid_Credit_POS_Order__c posOrder = new CPC_Prepaid_Credit_POS_Order__c(
                Account__c = catCreditAccountList[0].ID,
                CPC_Transacting_Account_Name__c = catCreditAccountList[0].Name,
                CPC_Transacting_Account_Number__c = catCreditAccountList[0].AccountNumber,
                CurrencyIsoCode = catCreditAccountList[0].CurrencyIsoCode,
                Source__c = catCreditAccountList[0].SOURCE__c,
                CPC_Dealer_Location__c = dealerLocationList[0].Id, // US 66062 Clay Phillips
                Dealer_Name__c = dealerLocationList[0].Dealer_Name__c,
                CPC_Dealer_Code__c = dealerLocationList[0].Dealer_Code__c,
                CPC_Dealer_Location_Name__c = dealerLocationList[0].Dealer_Location_Name__c,
                CPC_Dealer_Location_Code__c = dealerLocationList[0].Name,
                CPC_Dealer_Customer_Number__c = reqst.dealerCustomerNumber,
                CPC_Dealer_Invoice_Type__c = reqst.invoiceType,
                CPC_Dealer_Invoice_Amount__c = String.isBlank(reqst.orderTotalAmount) ? 0 : Decimal.valueOf(reqst.orderTotalAmount.replace(',','')),
                POS_Order_Spent_Amount_Converted__c = String.isBlank(reqst.tenderAmountForeignCurrency) ? 0 : Decimal.valueOf(reqst.tenderAmountForeignCurrency),
                Dealer_Invoice_Amount_Converted__c = String.isBlank(reqst.orderTotalAmountForeignCurrency) ? 0 : Decimal.valueOf(reqst.orderTotalAmountForeignCurrency), 
                Currency_Converted__c = reqst.tenderForeignCurrency,
                //CPC_Origination_Invoice_Number__c = request.invoiceNumber,
                CPC_Origination_System__c = reqst.originApplicationName
            );
            
                // System.debug('[#] userType: ' + userType);
            if(API_POS_Utility.IS_CREDIT_DEALER){
                // START: Added for 35558 //
                posOrder.CPC_Dealer_Invoice_Number__c = reqst.dealerDocumentNumber == '' ? '' : reqst.dealerDocumentNumber;
                // START: Added for 35558 //
            }
            //onlineOrderId validation is not in use for dealer
            if(!API_POS_Utility.IS_CREDIT_DEALER){
                // START: Added for 34613 //
                posOrder.CPC_Origination_Invoice_Number__c = reqst.onlineOrderId == '' ? '' : reqst.onlineOrderId;
                // END: Added for 34613 //
            }
            lstposOrder.add(posOrder);
            Savepoint sp = Database.setSavepoint(); // US - 93774
            API_POS_Utility.Response response = createOrder(lstposOrder);
            
            if (response == null) {
                rsp.statusCode = 400; 
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('')); // update this to generic error message
                return;
            }
            // 3. CREATE a corresponding Cat Credit Transaction on each of the applicable Cat Credits on the Account
            // in the order of Expiration Date (soonest expiring first) until the balance to be deducted (Dealer Invoice Amount)
            // has been satisfied.
            remainingInvoiceAmount = requestedInvoiceAmount;
            for (CPC_Prepaid_Credit__c ppc : catCreditList) {
                Decimal transactionAmount = Math.min(remainingInvoiceAmount, ppc.CPC_Amount_Remaining__c);
                Decimal remainingCreditBalance = ppc.CPC_Amount_Remaining__c - transactionAmount;
                
                list<CPC_Prepaid_Credit_Transaction__c> lstxaction = new list<CPC_Prepaid_Credit_Transaction__c>();
                CPC_Prepaid_Credit_Transaction__c xaction = new CPC_Prepaid_Credit_Transaction__c(
                    CurrencyIsoCode = ppc.CurrencyIsoCode,
                    Source__c = ppc.Source__c,
                    CPC_Prepaid_Credit__c = ppc.ID,
                    CPC_Prepaid_Credit_POS_Order__c = response.posTransactionId,
                    CPC_Transacting_Account_Name__c = catCreditAccountList[0].Name,
                    CPC_Transacting_Account_Number__c = catCreditAccountList[0].AccountNumber,
                    CPC_Transaction_Amount__c = (-1 * transactionAmount).setScale(2, RoundingMode.HALF_UP),  // Insert as negative // US 47156
                    CPC_Prepaid_Credit_Balance_Remaining__c = remainingCreditBalance,
                    CPC_Transaction_Date__c = Date.today(),
                    CPC_Transaction_Type__c = 'PURCHASE' // US:73168- this value should be static hence hardcoded.
                    // TODO: Populate other fields later if needed
                );
                lstxaction.add(xaction);
                // Insert Cat Credit Transaction
                try {
                    SObjectAccessDecision newCreatexaction = Security.stripInaccessible(AccessType.CREATABLE, lstxaction);
                    insert as user newCreatexaction.getRecords();//74008
                    //insert xaction;
                } catch(Exception e) {
                    Database.rollback(sp); //US-93774
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    rsp.statusCode = 400; 
                    rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('')); // update this to generic error message
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
                    return;
                }
                
                // Check the remaining Invoice Amount
                remainingInvoiceAmount -= transactionAmount;
                if (remainingInvoiceAmount > 0) {
                    // System.debug('Remaining Invoice Amount: ' + remainingInvoiceAmount);
                } else {
                    break;  // exit early
                }
            }
            
            // Success
            rsp.statusCode = 200;
            rsp.responseBody = API_POS_Utility.serializeJson(response);
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
        }catch(exception ex){
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
            rsp.statusCode = 400; 
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('')); 
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,ex,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            // system.debug('**rsp**'+rsp);
            return;
        }
    }
    private static API_POS_Utility.Response createOrder(list<CPC_Prepaid_Credit_POS_Order__c> posOrder) {
        try {
            SObjectAccessDecision newCreatexaction = Security.stripInaccessible(AccessType.CREATABLE, posOrder);
            insert as user newCreatexaction.getRecords();//74008
            posOrder = newCreatexaction.getRecords();
            // System.debug('**After accessible****'+newCreatexaction.getRecords());
            //insert posOrder;
        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.INFO, e.getStackTraceString());
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return null;
        }
        // Get POS Order Name (i.e. AutoNumber generated after insert)
        // System.debug('Inserted POS Order ID: ' + posOrder[0].ID);
        // System.debug('Inserted POS Order Name: ' + posOrder[0].Name);
        CPC_Prepaid_Credit_POS_Order__c recordedOrder = [
            SELECT ID, Name FROM CPC_Prepaid_Credit_POS_Order__c WHERE ID = :posOrder[0].ID WITH USER_MODE 
        ];
        return new API_POS_Utility.Response(recordedOrder.ID, recordedOrder.Name, 'Captured');
    }

     // Common validations 
     private static void CommonValidations(){//74008
        // system.debug('[#] inside  CommonValidations' + reqst);
        requestedInvoiceAmount = Decimal.valueOf(reqst.tenderAmount.replace(',','')).setScale(2, RoundingMode.HALF_UP); // US 47156
        requestedInvoiceTotalAmount = String.isBlank(reqst.orderTotalAmount) ? 0  :Decimal.valueOf(reqst?.orderTotalAmount?.replace(',','')).setScale(2, RoundingMode.HALF_UP) ; // US 47156
              catCreditAccountList = [
                SELECT ID, Name, AccountNumber, Account_Country__c, CurrencyIsoCode, SOURCE__c, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                FROM Account
                WHERE ID = :reqst.accountId and RecordType.Name =:API_POS_Constants.CATCREDITACCOUNTTYPE WITH USER_MODE 
                LIMIT 1
            ];
            // system.debug('[#] Checking catCreditAccountList ' + catCreditAccountList);
        if(catCreditAccountList.isEmpty()){
            // system.debug('**IN Common val**');
            // system.debug('**IN Common val**'+ rsp);
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountId not found'));
            return;
        }
        if (catCreditAccountList[0].Account_Country__c != reqst.accountCountry) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry mismatch'));
            return;
        }
        
    }

    // Dealer related validations 
    private static void CreditDealerValidations(){//74008
        dealerLocationList = [SELECT Id, Name, Dealer_Name__c, Dealer_Code__c, Dealer_Location_Name__c FROM Dealer_Location__c WHERE Id =: reqst.dealerLocationId AND Country__c != '' AND Country__c =:reqst.accountCountry WITH USER_MODE];
            
        if (dealerLocationList.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found'));
            return;
        } 

            /* START: Added for  35558 */
        system.debug('**requestedInvoiceTotalAmount***'+requestedInvoiceTotalAmount);
        system.debug('**requestedInvoiceAmount***'+requestedInvoiceAmount);
        if (reqst.orderTotalAmount != '' && reqst.orderTotalAmount != null && requestedInvoiceTotalAmount < requestedInvoiceAmount) {
            system.debug('**rsp**'+resp);
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('tenderAmount'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'tenderAmount greater than totalAmount'));
            return;
        }
            /* END: Added for  35558 */
    }

    // Commerce realted validations
    private static void CreditCommerceValidations(){//74008
        list<Contact> lstCon = API_POS_Utility.populateContactList(reqst.accountId,reqst.userEmail);
            if(lstCon.isEmpty()){
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('userEmail'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'userEmail not found'));
                return;
            }
            
            if (dealerLocationList.isEmpty()) {
                resp.statusCode = 400;
                resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerCode'));
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerCode not found'));
                return;
            }
    }
}