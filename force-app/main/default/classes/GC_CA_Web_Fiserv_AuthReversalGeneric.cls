/**
    *  Created By      :   Clay Phillips
    *  Created Date    :   2025-02-14
    *  @description    :   This is a generic class to call Fiserv to either create an auth request or a reversal
    ******************************************************************************
    * Date             Developer                               Description       
    ******************************************************************************
    * 17 JAN 2025      CAT FI Perficient (Clay Phillips)       Initial Creation (US 60345)
    **/
    
    public with sharing class GC_CA_Web_Fiserv_AuthReversalGeneric implements Database.AllowsCallouts{
        public static GC_CA_Web_Fiserv_GenerateJSON.WebResponse makeCallout(String namedCredential, GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody requestJSON){ 
            GC_CA_Web_Fiserv_GenerateJSON.WebResponse response = new GC_CA_Web_Fiserv_GenerateJSON.WebResponse();
            try{
                //make sure user has access to the account
                String jsonString = JSON.serialize(requestJSON,true);
                //jsonString = jsonString.replace('"timeVal"', '"time"');
                jsonString = GC_CA_Web_Fiserv_GenerateJSON.replaceReservedWordsInJSONRequest(jsonString);
                system.debug('**requestJSON** '+requestJSON);
                system.debug('**requestJSON.cardNbr**'+requestJSON.cardNbr);
                string accNumber = requestJSON.cardNbr;
                if(accNumber != '' && accNumber.length() == 19){
                    accNumber = accNumber.right(16);
                }
                system.debug('**accNumber**'+accNumber);
                List<Account> lstAccount = [SELECT Id,
                                            AccountNumber,Account_Classification_TSYS__c
                                            FROM Account
                                            WHERE AccountNumber = :accNumber
                                            AND RecordType.DeveloperName = 'Commercial_Account_Type'
                                            WITH USER_MODE];
                system.debug('**lstAccount***'+lstAccount);
                if(lstAccount == null || lstAccount.isEmpty()){
                    return null;
                } else {
                    
                    //Time is a reserved word so it can't be used as a variable in the response wrapper with that name, so we have to set 'timeVal' and then replace it with 'time'
                    //requestString = requestString.replace('"timeVal"', '"time"');
                    // 1. Issue Call
                    String endpoint  = 'callout:' + namedCredential;
                    system.debug('**ReqBody jsonString***'+jsonString);
                    HttpRequest req = new HttpRequest();
                    req.setMethod('POST');
                    req.setEndpoint(endpoint);
                    req.setBody(jsonString);
                    req.setTimeout(120000);  //max time
                    
                    Http http1 = new Http();
                    HttpResponse res = new HttpResponse();
                    
                    try {
                        res = http1.send(req);
                        System.debug('++ call response ' + res.getBody());
                        String respBodyStr = res.getBody();
                        response = GC_CA_Web_Fiserv_GenerateJSON.processResponse(respBodyStr,response);
                        
                    } catch (System.CalloutException e) {
                        GC_CA_DomainLayer.logError(e, 'getAuthorizationsByCard', null);
                        //response.status = 500;
                        //response.title = 'GC_CA_Web_DefaultExceptionMsg';
                    }
                    system.debug('***FISV AUTH REV RESPONES***'+response);
                    return response;
                } 
            } catch(exception ex){
                System.debug('**Exception **' + ex.getMessage());
                return null;
            }
        }
        /* Method to create FISERV Request 
         * serviceFlag - Send it D for Auth and E for Reversal
         * countryCode - To fetch data from custom metadata
         */ 
        public static GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody prepareJSON(GC_CA_POS_APIGenericJSON.APIRequest jsonReq,string serviceFlag,string countryCode){
            try {
            GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody reqBody = new GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody();
            GC_CA_Web_Fiserv_GenerateJSON.RequestBodyCommon commonBody = new GC_CA_Web_Fiserv_GenerateJSON.RequestBodyCommon();
            GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(countryCode);
            
            List<Account> lstAccount = [SELECT Id,
                                        AccountNumber,Account_Classification_TSYS__c
                                        FROM Account
                                        WHERE AccountNumber = :jsonReq.accountNumber
                                        AND RecordType.DeveloperName = 'Commercial_Account_Type'
                                        WITH USER_MODE];

            
            if(lstAccount == null || lstAccount.isEmpty()){
                return null;
            }
            string fisvAcc;
            /*if(lstAccount[0].Account_Classification_TSYS__c == 'Individual'){
                fisvAcc = '000';
            }else{
                fisvAcc = '999';
            }*/
            fisvAcc = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(lstAccount[0]);
            system.debug('**Amount Before Conversion***'+jsonReq.amount);
            system.debug('**JSONREQ***'+jsonReq);
            /*Decimal authAmount = Decimal.ValueOf(jsonReq.amount);
            authAmount = authAmount*100;
            Integer intAuthamount = Integer.valueOf(authAmount);*/
            string fisvAuthAmount = GC_CA_Web_Fiserv_Utilty.convertSFAmountInDollarsToFiservAmountInCents(jsonReq.amount);
            jsonReq.amount = fisvAuthAmount; //string.valueOf(intAuthamount);
            system.debug('**Amount After Conversion***'+jsonReq.amount);
            commonBody.clientNumber = countryConfig?.Client_Number__c;
            commonBody.org = countryConfig?.Org__c;
            reqBody.common = commonBody;
            reqBody.cardNbr = fisvAcc+jsonReq.accountNumber;
            // reqBody.cardNbr = lstDealerLocation[0].Merchant_ID__c;
            reqBody.storeOrg = countryConfig?.Org__c;
            reqBody.storeNbr = jsonReq.storeNbr;
            system.debug('**reqBody.storeNbr***'+jsonReq.storeNbr);
            reqBody.amt = jsonReq.amount;
            reqBody.plan = '10002';
            reqBody.secCode = '000';
            reqBody.secPresInd = '0';
            reqBody.billPmtInd = 'N';
            reqBody.recrPmtInd = 'N';
            //reqBody.timeval = jsonReq.timeval;
            reqBody.foreignUse = '0';
            reqBody.serviceFlag = serviceFlag;
            reqBody.msgType = 'D'; // Dual MessageType
            reqBody.transactionId = jsonReq.accountNumber+system.now();
            if(serviceFlag == 'D'){
                reqBody.actionCode = 'ACAT'; // Needed this for AUth calls
            }if(serviceFlag == 'E'){ // Need to pass this params for Reversal
                reqBody.timeval = jsonReq.timeval;
                reqBody.effDate = jsonReq.effectiveDate;
                reqBody.authCode = jsonReq.authId;
                reqBody.authRefNbr = jsonReq.approvalCode;
            }
            
            system.debug('***FISV req body***'+reqBody);
            
            return reqBody;
        }
        catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        }
        public class WebResponse{
            @AuraEnabled public Boolean isSuccess {get;set;}
            @AuraEnabled public Integer statusCode {get;set;}
            @AuraEnabled public String message {get;set;}
            @AuraEnabled public String response {get;set;}
        }
    }