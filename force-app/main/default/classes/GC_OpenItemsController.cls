public with sharing class GC_OpenItemsController {

    public GC_OpenItemsController() {
    }

    public Class OpenItemsDataWrapper {
        @AuraEnabled public GC_WesternUnion.PayHistoryItemsWrapper payHistoryItemsWrapper {get;set;}
        @AuraEnabled public OpenItemResponse openItemResponse {get;set;}
    }

    public Class OpenItemResponse {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public String message { get; set; }

        @AuraEnabled public CP_IL_PaymentResp.CustomerData customerData {get;set;}
        @AuraEnabled public CP_IL_PaymentResp.PaymentRequest paymentRequest {get;set;}
        @AuraEnabled public LockboxAddress lockboxAddress {get;set;}
        @AuraEnabled public GC_NA_BuyoutController paymentInfo {get;set;}
        @AuraEnabled public Decimal lastPaymentAmount {get; set;}
        @AuraEnabled public Date lastPaymentDateReceived {get; set;}
        @AuraEnabled public Integer openItemCount {get; set;}
        @AuraEnabled public String currencyCode {get; set;}
        @AuraEnabled public String QuickpayTotal {get;set;}
        @AuraEnabled public String overnightAddress {get;set;}
        @AuraEnabled public String wireAddress {get;set;}

        @AuraEnabled public List<OpenItem> openItemData {get;set;}
    }

    public class LockboxAddress {
        @AuraEnabled public String addressLine1 { get; set; }
        @AuraEnabled public String addressLine2 { get; set; }
        @AuraEnabled public String city { get; set; }
        @AuraEnabled public String state { get; set; }
        @AuraEnabled public String postalCode { get; set; }

        public LockboxAddress(CP_IL_PaymentResp.LockboxAddress lockboxAddress) {
            addressLine1 = lockboxAddress.addressLine1;
            addressLine2 = lockboxAddress.addressLine2;
            city = lockboxAddress.city;
            state = lockboxAddress.state;
            postalCode = lockboxAddress.postalCode;
        }
    }

    public class OpenItem {
        @AuraEnabled public Decimal invoiceAmount {get;set;}
        @AuraEnabled public Date chargeDueDate {get;set;}
        @AuraEnabled public String chargeDescription {get;set;}
        @AuraEnabled public integer openItemNumber {get;set;}
    }

    @AuraEnabled
    public static OpenItemsDataWrapper getInitialData(Id contractId, Boolean speedPay, String browserLanguage, String localeCookie) {
        OpenItemsDataWrapper openItemsDataWrapper = new OpenItemsDataWrapper();
        openItemsDataWrapper.payHistoryItemsWrapper = GC_WesternUnion.getPaymentHistory(contractId);
        openItemsDataWrapper.openItemResponse = setupOpenItems(contractId, speedPay, browserLanguage, localeCookie);
        return openItemsDataWrapper;
    }

    @AuraEnabled
    public static GC_Utility.DetailedResponse deletePayment(String paymentId_del, Id contractId) {
        return GC_WesternUnion.deletePayment(paymentId_del, contractId);
    }
    @AuraEnabled
     public static Contract_c__c getContract(String contractId) {
        contractId = string.escapeSingleQuotes(contractId);
         Contract_c__c contract;
    try {
        list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
        if(contractAccess.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
         contract = [
                SELECT Id, Name, Account__r.Name, Source__c, Branch__c, Oldest_Reportable_Open_Billable_Date__c, Branch_Code__c, Country_Code__c, CurrencyIsoCode, Active_Assets__c, Next_Due_Date__c
                FROM Contract_c__c
                WHERE Id = :contractId WITH USER_MODE
                LIMIT 1
        ];
        } catch (Exception e) {
        System.debug('Error fetching contract: ' + e.getMessage());
    }
        return contract;
    }

    @AuraEnabled
    public static OpenItemResponse setupOpenItems(Id contractId, Boolean speedPay, String browserLanguage, String localeCookie) {
        OpenItemResponse openItemResponse = new OpenItemResponse();
        try{
            Contract_c__c contract = getContract(contractId);
            String user_locale = GC_Utility.getLocale(browserLanguage, localeCookie);

            if (contract != null && contract.source__c != 'CN_CCFL_OU'){
                CP_IL_Service.ContractServiceExport_ContractServiceHttpPort service = new CP_IL_Service.ContractServiceExport_ContractServiceHttpPort();
                CP_IL_PaymentReq.ContractPaymentRequest request = new CP_IL_PaymentReq.ContractPaymentRequest();
                request.contractNumber = contract.name;
                service.timeout_x = 60000;

                String source ='AE';
                String currency_x ='US';
                String contractCtry = contract.Source__c;

                CP_IL_PaymentResp.ContractPaymentResponse response = service.getContractPaymentObject(request, source, contract.SOURCE__c, currency_x);
                System.debug('#@Response is: ' + response);

                if (response.ErrorReturn != null &&
                        response.ErrorReturn[0].ErrorMessage != 'error: ERROR: Remit-To address not found' &&
                        response.ErrorReturn[0].ErrorMessage != 'error: ERROR: No payment information found for contract.'){
                    if (response.ErrorReturn != null){
                        openItemResponse.isSuccess = false;
                        system.debug('Error calling infoLease: ' + response.ErrorReturn);
                        openItemResponse.message = system.Label.Temporary_system_issue;
                    }
                }
                if (response != null && response.PaymentRequest != null){
                    CP_IL_PaymentResp.PaymentRequest PaymentRequest = response.PaymentRequest;

                    openItemResponse.lockboxAddress = new LockboxAddress(paymentRequest.LockboxAddress);
                    openItemResponse.wireAddress = getWireAddress(contract);
                    openItemResponse.overnightAddress = getOvernightAddress(contract);

                    openItemResponse.customerData = paymentRequest.CustomerData;
                    if (paymentRequest.lastPaymentAmount != null){
                        openItemResponse.lastPaymentAmount = Decimal.valueOf(paymentRequest.lastPaymentAmount);
                    }
                    if (paymentRequest.lastPaymentDate != null && paymentRequest.lastPaymentDate != ''){

                        if(user_locale.equalsIgnoreCase('en_ca') || user_locale.equalsIgnoreCase('fr_ca') ||
                                user_locale.equalsIgnoreCase('es_mx')){
                            String sDate = CP_Utility.getDateFormat(paymentRequest.lastPaymentDate, user_locale);
                            openItemResponse.lastPaymentDateReceived = Date.parse(sDate);
                        }
                        else {openItemResponse.lastPaymentDateReceived = Date.parse(paymentRequest.lastPaymentDate);}

                    }

                    CP_IL_PaymentResp.OpenPayments OpenPayments = PaymentRequest.OpenPayments;
                    openItemResponse.currencyCode = PaymentRequest.currency_x;
                    if (PaymentRequest.currency_x == null){
                        openItemResponse.currencyCode = contract.CurrencyIsoCode;
                    }


                    openItemResponse.openItemData = new List<OpenItem>();
                    if (OpenPayments != null && OpenPayments.openPayment != null){
                        system.debug('Populating open items');
                        openItemResponse.openItemCount = OpenPayments.openPayment.size();

                        decimal totalopenPmntsAmount = 0.00;//rmeda wu this is initialization of open items invoice total

                        integer openItemNumber = 0;//rmeda ALM 2178. in vf page id for open item check box is constructed by using data of that open item record in table.

                        for (CP_IL_PaymentResp.openPayment wsItem: OpenPayments.openPayment){
                            OpenItem item = new OpenItem();

                            item.openItemNumber = openItemNumber ++;//rmeda ALM 2178. this will help to create different ids for each open item check box in table. so java script can select correct open item when multiple open item records exists with same data.

                            if(user_locale.equalsIgnoreCase('en_ca') || user_locale.equalsIgnoreCase('fr_ca') ||
                                    user_locale.equalsIgnoreCase('es_mx')){

                                String sDate = CP_Utility.getDateFormat(wsItem.openPaymentDate, user_locale);
                                item.chargeDueDate = Date.parse(sDate);

                            }
                            else {
                                item.chargeDueDate = Date.parse(wsItem.openPaymentDate);

                            }

                            item.chargeDescription = wsItem.openPaymentDescription;
                            item.invoiceAmount = Decimal.valueOf(wsItem.openPaymentAmount);

                            if(contract.Active_Assets__c == 0)
                            {
                                if(!(item.chargeDescription.equalsIgnoreCase('RENTAL')) && !(item.chargeDescription.equalsIgnoreCase('PAYMENT'))){
                                    openItemResponse.openItemData.add(item);

                                }
                            }
                            else{
                                openItemResponse.openItemData.add(item);

                            }

                            //This will not run any code related to WU API Speed apy services if speed pay is turned off in custom settings.
                            if(speedpay){
                                string openPaymentAmount= wsItem.openPaymentAmount;
                                decimal openpayAmt_dec = decimal.valueOf(openPaymentAmount);
                                totalopenPmntsAmount =totalopenPmntsAmount + openpayAmt_dec;
                                totalopenPmntsAmount.setScale(2);

                                List<String> args = new String[]{'0','number','###,###,##0.00'};
                                openItemResponse.QuickpayTotal = String.format(totalopenPmntsAmount.format(), args);
                                System.debug('formatted total open items invoice amount::'+openItemResponse.QuickpayTotal);
                                //rmeda WU changes ends. this will add total amount of all invoices.
                            }
                            //code related to WU API Speed apy services ends.
                        }
                        openItemResponse.openItemCount = openItemResponse.openItemData.size();
                        if(openItemResponse.openItemCount == 0){openItemResponse.openItemCount = null;}

                    }
                }
            }

        }
        catch (Exception e){
            openItemResponse.isSuccess = false;
            openItemResponse.message = e.getMessage();
            system.debug('exception is: ' + e.getMessage() +' stack trace is:'+e.getStackTraceString()+' line number is:'+e.getLineNumber());
        }
        return openItemResponse;
    }

    private static String getOvernightAddress(Contract_c__c contract){
        string country = GC_Utility.getPortalCountry(contract.source__c , contract.Branch__c);
        return CP_CountrySettings__c.getInstance(country).Overnight_Address__c;
    }

    private static String getWireAddress(Contract_c__c contract){
        string country = GC_Utility.getPortalCountry(contract.source__c , contract.Branch__c);
        return CP_CountrySettings__c.getInstance(country).WireAddress__c;
    }
}