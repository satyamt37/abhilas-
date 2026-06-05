public with sharing class GC_CA_Web_GetInvoicesIB extends GC_CA_DomainLayer{
    public static WebResponse getInvoicesDWH(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        try{
            if(paramMap.get('cardNumber') != null){
                System.debug(paramMap.get('cardNumber'));
                List <Invoice_Bill_Charges_Detail__c> invoices = new List <Invoice_Bill_Charges_Detail__c>();
                String cardNum = '';
                List<Account> accessCheck = new List<Account>();
                accessCheck = [SELECT Id, CCAN__c FROM Account WHERE CCAN__c = :String.valueOf(paramMap.get('cardNumber')) WITH USER_MODE];
                if(accessCheck.size() <= 0){
                    response.isSuccess = false;
                    response.statusCode = 400;
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetInvNoDataMsg', locale);
                    return response;
                } else {
                    cardNum = accessCheck[0].CCAN__c;
                }
				//98506 - changed query from a dynamic to a static one. Query is run in System Mode since users do not have access to the Invoive Bill Charges
                //object. However, we run a User Mode access check above against the provided card number.
                invoices = [SELECT Id, Account__r.CCAN__c, Open_Amount_TSYS__c, Invoice_Status_TSYS__c,
                            CFCA_Invoice_Number_TSYS__c, Dealer_Inv_Number_TSYS__c, Invoice_Date_TSYS__c
                        FROM Invoice_Bill_Charges_Detail__c
                        WHERE Account__r.CCAN__c = :cardNum AND Open_Amount_TSYS__c > 0 AND Invoice_Status_TSYS__c != 'Closed' WITH SYSTEM_MODE];
                if(invoices.size() <= 0){
                    // no data returned
                    response.isSuccess = false;
                    response.statusCode = 400;
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetInvNoDataMsg', locale);
                } else {
                    // we must have data
                    response.isSuccess = true;
                    response.statusCode = 200;
                    response.resp = new GetInvoiceResp();
                    response.resp.invoices = invoices;
                }
            } else{
                System.debug('paramMap cardNumber was null: ' +  paramMap);
                response.isSuccess = false;
                response.statusCode = 404;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            }

            return response;
        } catch (Exception e) {
            GC_CA_DomainLayer.logError(e, 'GetInvoicesIB other error', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
        } // end trycatch

        return response; // 3. Return inner object
    }

	// start wrapper classes here
	public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public GetInvoiceResp resp;
        @AuraEnabled public GetInvoiceErr error;
        public WebResponse(){}
    }

    public class GetInvoiceResp {
        @AuraEnabled public List <Invoice_Bill_Charges_Detail__c > invoices;
        public GetInvoiceResp(){}
    }

    public class GetInvoiceErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetInvoiceErr(){}
    }

    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
}