/*
 * Handler for Credit Dealer AccountBalance Hanlder
 * 
 */ 
public with sharing class API_POS_AccountBalanceHandler extends API_POS_AbstractHandler {
     public static List<Account> catCreditAccountList;
     public static void handle(RestRequest req, RestResponse rsp) {
        try{
        //system.debug('***req***'+req+'**method**'+req.httpMethod+'**params**'+req.params);
           API_POS_AbstractHandler.handleGetReq(req,rsp);
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
            Request reqst = API_POS_AbstractHandler.requestTyped;
         /**Validation of account id:
             1. Account country should not be blank
             2. Record type should be cat credit Account type**/
          
             catCreditAccountList = [
                SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name
                FROM Account
                WHERE ID = :reqst.accountId and RecordType.Name = 'Cat Credit Account Type' and Account_Country__c != '' WITH USER_MODE
            ];
            if(catCreditAccountList.isEmpty()){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountId not found'));
                return;
            }
             /**Validation of dealerLocationId:
             1. record should exists in Sf
             2. dealerLocationId's country should not be blank**/
         
         List<Dealer_Location__c> DealerLocCountryValidation= [
                SELECT ID, Name,Country__c
                FROM Dealer_Location__c
                WHERE ID =: reqst.dealerLocationId  WITH USER_MODE];
             if ((DealerLocCountryValidation.isEmpty()) || (DealerLocCountryValidation[0].Country__c =='')) {
                    rsp.statusCode = 400;
                    rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
                    System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found'));
                    return;
                }
            //3. AccountId country should match to the DealerLocationID's country
         if(catCreditAccountList[0].Account_Country__c!=DealerLocCountryValidation[0].Country__c)
         {
              rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry mismatch'));
                return;
             
         }
              //After completion of validaitons generate the response
            try{
                rsp.statusCode = 200;
                rsp.responseBody = API_POS_Utility.serializeJson(generateDealerAccountBalanceResponse());
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                
            }catch(exception e){
                system.debug('**Exception while sending response**'+e.getMessage());
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
                return;
            }
           }catch(Exception ex){
            system.debug('**Exception **'+ex.getMessage());
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,ex,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return;
        }
            
            
        }
    //Below method is used to send the response which should contains below mentioned field details
     public static Response generateDealerAccountBalanceResponse(){
            Response rspCls = new Response();
			rspCls.accountId = catCreditAccountList[0].Id;
            rspCls.accountBalance = string.valueof(catCreditAccountList[0].CPC_Prepaid_Credit_Account_Balance__c);
            rspCls.accountCurrencyCode = catCreditAccountList[0].CurrencyIsoCode;
            rspCls.accountName = catCreditAccountList[0].Name;
            rspCls.accountLast4 = catCreditAccountList[0].AccountNumber.right(4);
            rspCls.country = catCreditAccountList[0].Account_Country__c;   
            rspCls.accountStatus = 'Active';
            return rspCls;
    }
    
}