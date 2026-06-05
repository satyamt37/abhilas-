/**
* @description: REST Resource for Make A Payment.
* @author: Dimpy Rangari (Perficient)
* @date: Feb 2026
*/

public with sharing class GC_CA_CCA_MakePaymentHandler {
    public static Boolean isAPIRequest = false;
    public static String currentUser;
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        currentUser = context.currentUser.Id;
        
        GC_CA_CCA_AccountManagementApiModels.CreatePaymentRequest wrapper = (GC_CA_CCA_AccountManagementApiModels.CreatePaymentRequest) JSON.deserialize(req.requestBody.toString(), GC_CA_CCA_AccountManagementApiModels.CreatePaymentRequest.class);
        
        try{
            String accountId = context.accountId;
            Object responseObj;
            
            List<Account> accounts = [
                SELECT Id, CCAN__c, SOURCE__C, Product_Type_TSYS__c, CurrencyIsoCode, SIC_Code__c
                FROM Account 
                WHERE Id = :accountId 
                WITH USER_MODE
                LIMIT 1
            ];
            
            if(!GC_MCF_API_Utility.hasRecordAccess(currentUser, accountId)) {
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
            } else {
                isAPIRequest = true;
                
                //Check if all the required fields are entered 
                String missingFields = validateMapFields(wrapper,accounts);
                if(missingFields != 'Success'){      
                    return GC_MCF_API_Utility.buildMissingFieldError(missingFields);
                }  
                
                //Common PayorData for SB and IB              
                Map<String, Object> payorData = new Map<String, Object>{
                    'accountNumber' => wrapper.paymentAccountInfo.accountNumber,
                        'bankName' => wrapper.paymentAccountInfo.bankName,
                        'routingNumber' => wrapper.paymentAccountInfo.routingNumber,
                        'name' => wrapper.paymentAccountInfo.accountHolderName,
                        'accountType' => wrapper.paymentAccountInfo.accountType,
                        'isBusinessAccount' => wrapper.paymentAccountInfo.isBusinessAccount,
                        'accountTitle' => wrapper.paymentAccountInfo.accountTitle,
                        'address' => new Map<String, Object>{
                            'line1'   => wrapper.paymentAccountInfo.address.line1,
                            'line2'   => wrapper.paymentAccountInfo.address.line2,
                            'line3'   => wrapper.paymentAccountInfo.address.line3,
                            'city'    => wrapper.paymentAccountInfo.address.city,
                            'stateProvince'   => wrapper.paymentAccountInfo.address.state,
                            'postalCode' => wrapper.paymentAccountInfo.address.zipCode
                       }
                };
                 //   System.debug('payorData >>' + payorData);
                
                Decimal pmtAmt = (Decimal) wrapper.paymentAmount;
            	pmtAmt = pmtAmt.setScale(2, RoundingMode.HALF_UP);
                
                // For Invoice Bill
                if(accounts[0].Product_Type_TSYS__c == 'Invoice Bill' || accounts[0].SIC_Code__c == 'IBU' || accounts[0].SIC_Code__c == 'IBC'){
                 //   System.debug('Invoice Bill');
                    
                    List<Map<String, Object>> invoiceData = new List<Map<String, Object>>();
                    Map<String, Object> paymentData = new Map<String, Object>{
                        'cardNumber' => accounts[0].CCAN__c,
                        'paymentDate' => wrapper.paymentDate,
                        'totalPaidAmount' => pmtAmt
                    };
                    
                    for (GC_CA_CCA_AccountManagementApiModels.InvoicePaymentItem item : wrapper.openItems) {
                        Map<String, Object> invoiceEntry = new Map<String, Object>{
                            'SequenceNum'   => item.sequence,
                            'InvoiceNumber' => item.invoiceNumber,
                            'Amount'        => item.amount 
                            };
                        invoiceData.add(invoiceEntry);
                    }
               
                    GC_CA_Web_MakePaymentIB.WebResponse webRes = GC_CA_MakePayment.makePaymentIB(JSON.serialize(payorData), JSON.serialize(invoiceData), JSON.serialize(paymentData), accounts[0].SOURCE__c);
                    if(webRes?.isSuccess == true){
                        responseObj = processResponse(webRes?.resp?.confirmationNumber,context);
                    }else{
                        return new GC_MCF_API_Utility.ApiResponse(webRes.statusCode, String.valueOf(webRes.statusCode), webRes.message);     
                    }
                    
                } else { // For Statement Bill
                    System.debug('Statement Bill');
                    Map<String, Object> paymentData = new Map<String, Object>{
                        'cardNumber' => accounts[0].CCAN__c,
                        'date' => wrapper.paymentDate,
                        'currency' => accounts[0].CurrencyIsoCode,
                        'value' => pmtAmt
                     };
                 //   System.debug('paymentData >>' + paymentData);
                    
                    GC_CA_Web_MakePayment.WebResponse webRes = GC_CA_MakePayment.makePayment(JSON.serialize(paymentData), accounts[0].SOURCE__c, JSON.serialize(payorData));
                   // System.debug('webRes >>' + webRes);
                    if(webRes?.isSuccess == true){
                        responseObj = processResponse(webRes?.resp?.confirmationNumber,context);
                    }else{
                        System.enqueueJob(
                        new GC_CA_CatCentralIntegrationLogsQueueable(
                        'MakePaymentHandler','GC_CA_CCA_MakePaymentHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(responseObj),null,false,null
                    ));
                        return new GC_MCF_API_Utility.ApiResponse(webRes.statusCode, String.valueOf(webRes.statusCode), webRes.message);  
                    }
                }
                
            }
            System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'MakePaymentHandler','GC_CA_CCA_MakePaymentHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(responseObj),null,true,null
                    ));
            return new GC_MCF_API_Utility.ApiResponse(responseObj);
            
        } catch (Exception e) {
            System.enqueueJob(
                        new GC_CA_CatCentralIntegrationLogsQueueable(
                        'MakePaymentHandler','GC_CA_CCA_MakePaymentHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(e),null,false,e.getMessage()
                    ));
            return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
        }
        
    }
    
    //Response Body
    private static GC_CA_CCA_AccountManagementApiModels.CreatePaymentResponse processResponse(String paymentId, GC_MCF_API_Utility.UserContext context) {
        GC_CA_CCA_AccountManagementApiModels.CreatePaymentResponse paymentResponse = new GC_CA_CCA_AccountManagementApiModels.CreatePaymentResponse();
            paymentResponse.paymentId = paymentId; 
            paymentResponse.accountId = context.accountId;
            paymentResponse.cardLastFour = '';
        
        return paymentResponse;
    }
    
    //Method to validate all the required fields for SB and IB
    private static String validateMapFields(GC_CA_CCA_AccountManagementApiModels.CreatePaymentRequest wrapper, List<Account> accounts) {  
 
		if(wrapper.paymentAccountInfo == null) return 'paymentAccountInfo';
        if(String.isBlank(wrapper.paymentAccountInfo.accountNumber)) return 'paymentAccountInfo.accountNumber';
        if(String.isBlank(wrapper.paymentAccountInfo.bankName)) return 'paymentAccountInfo.bankName';
        if(String.isBlank(wrapper.paymentAccountInfo.routingNumber)) return 'paymentAccountInfo.routingNumber';
        if(String.isBlank(wrapper.paymentAccountInfo.accountType)) return 'paymentAccountInfo.accountType';
        if(wrapper.paymentAccountInfo.isBusinessAccount == null) return 'paymentAccountInfo.isBusinessAccount';
        if(String.isBlank(wrapper.paymentAccountInfo.accountTitle)) return 'paymentAccountInfo.accountTitle';
        if(String.isBlank(wrapper.paymentAccountInfo.accountHolderName)) return 'paymentAccountInfo.accountHolderName';
        if(wrapper.paymentAccountInfo.address == null) return 'paymentAccountInfo.address';
        if(String.isBlank(wrapper.paymentAccountInfo.address.line1)) return 'paymentAccountInfo.address.line1';
        if(String.isBlank(wrapper.paymentAccountInfo.address.city)) return 'paymentAccountInfo.address.city';
        if(String.isBlank(wrapper.paymentAccountInfo.address.state)) return 'paymentAccountInfo.address.state'; 
        if(String.isBlank(wrapper.paymentAccountInfo.address.zipCode)) return 'paymentAccountInfo.address.zipCode'; 
        if(wrapper.paymentDate == null) return 'paymentDate';
        if(wrapper.paymentAmount == null || wrapper.paymentAmount == 0) return 'paymentAmount';
        
        if(accounts[0].Product_Type_TSYS__c == 'Invoice Bill' || accounts[0].SIC_Code__c == 'IBU' || accounts[0].SIC_Code__c == 'IBC'){
            if(wrapper.openItems == null || wrapper.openItems.isEmpty()) return 'openItems';
            for (GC_CA_CCA_AccountManagementApiModels.InvoicePaymentItem item : wrapper.openItems) {
                if(String.isBlank(item.sequence)) return 'openItems.sequence';
                if(String.isBlank(item.invoiceNumber)) return 'openItems.invoiceNumber';
                if(item.amount == null || item.amount == 0) return 'openItems.amount';
            }
        }
        // If we reach here, all fields are valid
        return 'Success';
    } 
}