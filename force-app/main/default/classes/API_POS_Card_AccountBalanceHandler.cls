/*
 * This classs is called from CatCard Dealer /catCard/dealer/accounts/ API
 * 
 */ 
public with sharing class API_POS_Card_AccountBalanceHandler  extends API_POS_AbstractHandler {
    public static List<Account> catCardAccountList;
    public static List<Account> catCardCorporateAccountList;
    public static String availableBalance = '';

    public static void handle(RestRequest req, RestResponse rsp) {
        try{
            API_POS_AbstractHandler.handleGetReq(req,rsp);
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
            Request reqst = API_POS_AbstractHandler.requestTyped;
            /**Validation of account id:
            1. Account country should not be blank
            2. Record type should be cat credit Account type**/
            
            catCardAccountList = [
                SELECT ID, Name, AccountNumber, Account_Country__c,CurrencyIsoCode, CPC_Prepaid_Credit_Account_Balance__c, RecordType.Name,Credit_Limit_CAFI_TSYS__c,Account_AR_Country__c,
                Aggregate_Available_Credit_TSYS__c,parent.Name,parent.AccountNumber,parent.Account_Classification_TSYS__c ,parent.Account_AR_Address__c,Product_Type_TSYS__c,SOURCE__c
                ,parent.Account_AR_City__c,parent.Account_AR_State__c,parent.Account_AR_Country__c,parent.Account_AR_Zip__c 
                FROM Account
                WHERE ID = :reqst.accountId and Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL and recordtype.Name = :API_POS_Constants.COMMERCIALACCOUNTTYPE 
                WITH USER_MODE
            ];
            if(catCardAccountList.isEmpty() && catCardAccountList[0].SOURCE__c.Contains(reqst.accountCountry)){
                System.debug('+++31+++');
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account not found'));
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
                System.debug('+++46+++');
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found'));
                return;
            }
            //3. AccountId country should match to the DealerLocationID's country
            System.debug('+++55+++ '+catCardAccountList[0].SOURCE__c?.right(2));
            System.debug('+++55+++ '+DealerLocCountryValidation[0].Country__c);
            if(catCardAccountList[0].SOURCE__c?.right(2) != DealerLocCountryValidation[0].Country__c) //US 75031 Account_AR_Country__c changed to SOURCE__c
            {
                System.debug('+++55+++');
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountId'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account country mismatch with dealer location'));
                return;
                
            }
            //After completion of validaitons generate the response 
            catCardCorporateAccountList = API_POS_Utility.FindParent(reqst.accountId);

            availableBalance = '';
            //57981 - New implementation for balance retrieval
            Map<String, Object> paramMap = new Map<String, Object>{
                'accountNumber' => catCardCorporateAccountList[0].accountNumber,
                'accountCountry' => catCardAccountList[0].SOURCE__c?.right(2), //US 75031
                'scheme' => '',
                'panEncryption' => ''
            };
            GC_CA_AccountBalanceHandler.AccountBalanceResponse accountBalanceResponse = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
            availableBalance = accountBalanceResponse.availableCredit;
            
            try{
                rsp.statusCode = 200;
                rsp.responseBody = API_POS_Utility.serializeJson(generateDealerAccountBalanceResponse());
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
                
            } catch(exception e){
                System.debug('+++82+++');
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
                return;
            }
        } catch(exception ex){
            System.debug('+++89+++');
            System.debug('+++89+++ '+ex.getLineNumber());
            System.debug('+++89+++ '+ex.getMessage());
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,ex,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return;
        }
    }
    
    public static Response generateDealerAccountBalanceResponse(){
        Response rspCls = new Response();
        rspCls.accountId = catCardAccountList[0].Id;
        rspCls.creditAvailable = availableBalance; 
        rspCls.creditLimit = string.valueOf(catCardAccountList[0].Credit_Limit_CAFI_TSYS__c);
        rspCls.accountCurrencyCode = catCardAccountList[0].CurrencyIsoCode;
        rspCls.accountName = catCardAccountList[0].Name;
        rspCls.accountType = catCardAccountList[0].Product_Type_TSYS__c;
        rspCls.accountStatus = catCardCorporateAccountList[0].Credit_Revoked_TSYS__c == true ? API_POS_Constants.REVOKED : API_POS_Constants.ACTIVE;
        rspCls.accountLast4 = catCardAccountList[0].AccountNumber.right(4);
        rspCls.companyName = catCardCorporateAccountList[0].Name;
        rspCls.corporateAccountNumberLast4 = catCardCorporateAccountList[0].AccountNumber.right(4);
        rspCls.financeOfficeAccountName = catCardAccountList[0].parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? catCardAccountList[0].Parent.Name : '';
        rspCls.financeOfficeAccountLast4 = catCardAccountList[0].parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT ? catCardAccountList[0].Parent.AccountNumber.right(4) : '';
        rspCls.addressLine1 = catCardAccountList[0].parent.Account_AR_Address__c;
        rspCls.city = catCardAccountList[0].parent.Account_AR_City__c;
        rspCls.state = catCardAccountList[0].parent.Account_AR_State__c;
        rspCls.postalZipCode = catCardAccountList[0].parent.Account_AR_Zip__c;
        rspCls.country = catCardAccountList[0].parent.Account_AR_Country__c;  
        return rspCls;
    }
    
   
}