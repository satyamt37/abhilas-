/*<!--
- @author  CAT FI Perficient
- @date    17 DEC 2020
- @group 
-
- @description
- This is used for Payment History
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 17 DEC 2020     CAT FI Perficient(Amol)                 Initial Creation
- 12 DEC 2022     CAT FI Perficient(Sean)                 Added 'getDetailsPaymentData' method
- 8 Oct 2024      CAT FI Perficient (Clay Phillips)       Security updates
-->*/
public with sharing class GC_CA_PaymentHistoryController extends GC_CA_DomainLayer{
    
    //Get payment history from web service on the basis of Statment and Invoice -Added by Amol(Need to update this method)
    @AuraEnabled
    public static WebApiRespWrapper getAccountAndPayHistoryData(String filterDates){
        
        Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(filterDates);
        
        String accId = String.valueOf(paramMap.get('accId')); 
        System.debug('accId getAccountAndPayHistoryData'+accId);
        
        
        Boolean isInvoice=false;
        List<Account> lstAccount=new List<Account>();
        WebApiRespWrapper response;
        try{  
            //to get account details
            if(accId!=null){  
                //lines 35-40 were added for US 51642 10/08/24 by Clay Phillips
                lstAccount = [Select Id, Name, CCAN__c, SIC_Code__c, CurrencyIsoCode From Account Where Id = :accId WITH USER_MODE];
                if(!lstAccount.isEmpty()){
                    isInvoice =lstAccount[0].SIC_Code__c == 'IBU' ||lstAccount[0].SIC_Code__c == 'IBC'  ? true  : false;
                } else{
                    throw new AuraHandledException('No data');
                }
            }
            response= getStatementAndInvoicePaymentHistoryData(lstAccount, isInvoice, paramMap);
            return response;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAccountAndPayHistoryData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //used to call Statement and Invoice Payment History Data -Added by Amol
    @AuraEnabled
    public static WebApiRespWrapper getStatementAndInvoicePaymentHistoryData(List<Account> lstAccount, Boolean isInvoice, Map<String, Object> paramMap){
        try{  
            //lines 57-58 and 67-69 were added for US 51642 10/08/24 by Clay Phillips
            List<Account> accountAccessCheck = [Select Id From Account Where Id = :lstAccount[0].Id WITH USER_MODE];
            if(!accountAccessCheck.isEmpty()){
                GC_CA_Web_GetPaymentHistory.WebResponse paymentHistoryData=GC_CA_Web_GetPaymentHistory.getPaymentHistoryDataFromSF(paramMap);
                System.debug('paymentHistoryData');
                System.debug(paymentHistoryData);
                if(isInvoice){
                    return new WebApiRespWrapper(null,paymentHistoryData,lstAccount,isInvoice); 
                } else{
                    return new WebApiRespWrapper(paymentHistoryData,null,lstAccount,isInvoice);
                }
            } else{
                throw new AuraHandledException('No data');
            }            
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getStatementAndInvoicePaymentHistoryData','');
            //throw new AuraHandledException(e.getMessage());
            throw e;
        }
    }

    @AuraEnabled
    public static List<InvoiceDetailsWrapper> getDetailsPaymentData(String token) {

         String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

        system.debug(decryptedString + 'decryptedString');
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        
        system.debug(payloadMap + 'payloadMap');

        // Extract and cast the values
        
        String confirmationNumber = (String) payloadMap.get('confirmationNumber');
        String applicationName = (String) payloadMap.get('applicationName');

        System.debug('[SB] Confirmation number: ' + confirmationNumber);
        System.debug('[SB] Account Source DB: ' + applicationName);

        // TODO: Move to common utility

        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeStringField('transactionId', confirmationNumber);
        gen.writeStringField('applicationName', applicationName);
        gen.writeStringField('confirmationNumber', confirmationNumber);
        gen.writeEndObject();

        String endpoint = 'callout:GISDataPower_FPDMiddleware_MakePayment_GetInvoice';

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);
        req.setBody(gen.getAsString());
        System.debug('[SB] Request body: ' + req.getBody());

        Http call = new Http();
        HttpResponse rsp = new HttpResponse();

        try {
            rsp = call.send(req);
            String body = rsp.getBody();
            // System.debug('[SB] Response body: ' + body);
            
            // List<String> everything = body.split(':');
            // for (String str : everything) {
            //     System.debug(str);
            // }
            
            List<String> splitted = body.split('"invoiceDetails"', 2);
            // System.debug('[SB] Response body splitted 0: ' + splitted[0]);
            // System.debug('[SB] Response body splitted 1: ' + splitted[1]);

            if (splitted.size() == 2) {
                String trimmed = '[' + splitted[1].substringBetween('[', ']') + ']';
                //System.debug('[SB] Response body trimmed: ' + trimmed);
                List<InvoiceDetailsWrapper> invoiceDetails = (List<InvoiceDetailsWrapper>)JSON.deserialize(trimmed, List<InvoiceDetailsWrapper>.class);
                System.debug('[SB] Invoice Details: ' + JSON.serializePretty(invoiceDetails));
                return invoiceDetails;
            }
            return null;

        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getDetailsPaymentData', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    @AuraEnabled
    public static GC_CA_Web_GetPaymentHistory.WebResponse  getScheduledPaymentRecords(String paymentData, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb accSourceDb');
        try{  
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(paymentData);
            // SV: 51642 Fixed for security Scan
            String cCAN = string.ValueOf(paramMap.get('cardNumber'));
            list<Account> lstAcc = [select Id from Account where CCAN__c =:cCAN WITH USER_MODE ];
            if(lstAcc.isEmpty()){
                throw new AuraHandledException('No data');
            }
            GC_CA_Web_GetPaymentHistory.WebResponse webResp = GC_CA_Web_GetPaymentHistory.getFuturePaymentsByCard(paramMap, accSourceDb);
            
            return webResp;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getScheduledPaymentRecords','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //to cancle scheduled payment
    @AuraEnabled
    public static GC_CA_Web_CancelPayment.WebResponse  cancelScheduledPayment(String token){
        //system.debug(accSourceDb + 'accSourceDb accSourceDb');
        //51642-RM
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        // Parse the JSON string back to an object if necessary
        Map<String, Object> reqMap;
        reqMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);

        // Extract and cast the values
        String conformationData = (String) reqMap.get('conformationData');
        String accSourceDb = (String) reqMap.get('accSourceDb');//51642-RM

        try{  
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(conformationData);
            GC_CA_Web_CancelPayment.WebResponse webResp = GC_CA_Web_CancelPayment.submitCancelPayment(paramMap, accSourceDb);
            
            return webResp;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'cancelScheduledPayment','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //to update scheduled payment
    @AuraEnabled
    public static GC_CA_Web_UpdatePayment.WebResponse updateScheduledPayment(String token){
        //51642-RM
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

        //system.debug(decryptedString + 'decryptedString');
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> reqMap;
        reqMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        
        //system.debug('reqMap: ' +reqMap);

        // Extract and cast the values
        String cellData = (String) reqMap.get('cellData');
        String accSourceDb = (String) reqMap.get('accSourceDb');
        String payorData = (String) reqMap.get('payorData');
        //System.debug('cellData: ' + cellData);
        //System.debug('accSourceDb: ' + accSourceDb);
        //System.debug('payorData: ' + payorData);//51642-RM

        try{  
            Map<String, Object> payorMap=(Map<String, Object>) JSON.deserializeUntyped(payorData);
            Map<String, Object> selectedRecordMap=(Map<String, Object>) JSON.deserializeUntyped(cellData);
            GC_CA_Web_UpdatePayment.PayorItem payorDetails = (GC_CA_Web_UpdatePayment.PayorItem)JSON.deserialize(payorData,GC_CA_Web_UpdatePayment.PayorItem.class);
            System.debug('payorDetails');
            System.debug(payorDetails);
            
            Map<String, Object> requestMap=new  Map<String, Object>{
                'payor' => payorDetails,
                    'confirmationNumber' => String.valueOf(selectedRecordMap.get('confirmationNumber')) ,
                    'date' => Date.valueOf(String.valueOf(selectedRecordMap.get('paymentDate'))),
                    'currency' => String.valueOf(selectedRecordMap.get('currency')),
                    'value' => String.valueOf(selectedRecordMap.get('paymentAmount'))
                    };
                        GC_CA_Web_UpdatePayment.WebResponse webResp=GC_CA_Web_UpdatePayment.submitUpdatePayment(requestMap, accSourceDb);
            return webResp;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateScheduledPayment','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Wrapper class
    public class WebApiRespWrapper{
        @AuraEnabled
        public GC_CA_Web_GetPaymentHistory.WebResponse statementPaymentHistoryResp;
        @AuraEnabled
        //commented by Amit Behere, Invoice Payment History Web service will be same which is used for statement
        //public GC_CA_Web_GetPayHistoryIB.WebResponse invoicePaymentHistoryResp;
        public GC_CA_Web_GetPaymentHistory.WebResponse invoicePaymentHistoryResp;
        @AuraEnabled
        public List<Account> accList;
        @AuraEnabled
        public Boolean isInvoice;
        
        public WebApiRespWrapper( GC_CA_Web_GetPaymentHistory.WebResponse statementPaymentHistoryResp,GC_CA_Web_GetPaymentHistory.WebResponse invoicePaymentHistoryResp, List<Account> accList,Boolean isInvoice){
            this.statementPaymentHistoryResp=statementPaymentHistoryResp;
            this.invoicePaymentHistoryResp=invoicePaymentHistoryResp;
            this.accList=accList;
            this.isInvoice=isInvoice;
        }
        
    }

    public class InvoiceDetailsWrapper {
        @AuraEnabled public String sequenceNum;
        @AuraEnabled public String invoiceNumber;
        @AuraEnabled public String amount;
        public InvoiceDetailsWrapper() {}
    }
}