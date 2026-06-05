/*<!--
- @author  CAT FI Perficient
- @date    13 JAN 2021
- @group 
-
- @description
- This Component is used in Make a Payment page  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 13 JAN 2021     CAT FI Perficient (Amit Behere)          Initial Creation 
- 7 Oct 2024      CAT FI Perficient (Clay Phillips)        Added access checks on both methods for Account Id

-->*/
public with sharing class GC_CA_TransactionsController extends GC_CA_DomainLayer {
    
    @AuraEnabled
    public static WebApiRespWrapper getTransactionsData(String accId, String filterDates, String dateFilterString){
        try{   
            accId = String.escapeSingleQuotes(accId); //added for US 51646 10/07/24 Clay Phillips
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(filterDates);
            GC_CA_Web_GetTransactions.WebResponse transRespData;
            //System.debug(paramMap.get('startDate'));
           // String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
           
            //lines 29-32 were added for US 51646 10/07/24 Clay Phillips
            List<Account> lstAccount = new List<Account>();
            if(accId!=null){ 
                /*36989 RM Commented out as this is breaking Apply Credits Request Functionality on Cat Card Invoice Bill Account Transactions Page.
                Issue: Some of the required account fields that are needed in transactions page are removed from this Query as part of 51646 changes.
                lstAccount = [Select Name, Id, CCAN__c From Account Where Id =: accId WITH USER_MODE]; */
                //36989 RM added required fields to account query back as they are removed by 51646 changes.
                lstAccount = [SELECT Name,
                                     Id,
                                     Minimum_Payment_Date__c,
                                     Past_Due_Total__c,
                                     Minimum_Payment_Due__c,
                                     Previous_Balance__c,
                                     Outstanding_Balance__c,
                                     SIC_Code__c,
                                     CurrencyIsoCode,
                                     Comm_Acct_Num__c,
                                     CCAN__c
                From Account Where Id =: accId WITH USER_MODE];
            }
            if(lstAccount.isEmpty()){
                return null;
            }
            TA_Country__c countrySettings = GC_CA_CCA_PostedTransactionsHandler.isAPIRequest ? GC_CA_CCA_PostedTransactionsHandler.userContextCountryConfigs : GC_Utility.getCountrySettings();

            Boolean pullFromSalesforce = false; //US 65263
            if(!lstAccount.isEmpty()){
                //US 65263 Start
                if(String.isNotBlank(countrySettings.Country_Code__c)){
                    GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(countrySettings.Country_Code__c);
                    if(countryConfig != null && countryConfig.API_Service_Name__c == 'FISV'){
                        pullFromSalesforce = true;
                    }
                }

                //System.debug('pullFromSalesforce: ' + pullFromSalesforce);
                if(pullFromSalesforce){
                    transRespData = getLocalTransactionData(lstAccount[0].Id, paramMap, dateFilterString);
                } else{ //US 65263 End
                    Map<String, Object> paramMapTransReq=new Map<String, Object>{
                        'cardNumber'=>lstAccount[0].CCAN__c,
                        'sourceDatabase' => countrySettings.TSYS_Transaction_SourceDB__c,
                            'startPostDate'=>Date.valueOf(String.valueOf(paramMap.get('startDate'))),
                            'endPostDate'=>Date.valueOf(String.valueOf(paramMap.get('endDate')))};
                                System.debug('paramMapTransReq');
                    System.debug(paramMapTransReq);
                    transRespData = GC_CA_Web_GetTransactions.getTransactionsByCardRange(paramMapTransReq);
                    /*36989 - RJ Mock Data Begins - Keep it commented always. ONLY Uncomment it for Dev Work on Apply Credits Request Page or Unit testing./ 
                    //Please dont delete this as it is helpful for dev work and unit test without having to depend on DWH GetTransactionsByRange API response.
                    transRespData = new GC_CA_Web_GetTransactions.WebResponse();
                    transRespData.isSuccess = true;
                    transRespData.resp = new GC_CA_Web_GetTransactions.GetTransactionsResp();
                    transRespData.resp.TransactionsByRangeList = new GC_CA_Web_GetTransactions.TrxList();
                    transRespData.resp.TransactionsByRangeList.results = new List<GC_CA_Web_GetTransactions.TrxItem> ();
                    List<String> invoiceRefNumbers = new List<String> {'', 'P2408070674AA', 'C2408070673AA', 'P2408070674AD'};
                    //Creates 3 Credits and 17 Debits
                    for(integer i=1; i<=20; i++){
                        GC_CA_Web_GetTransactions.TrxItem item = new GC_CA_Web_GetTransactions.TrxItem();
                        item.corporateNumber = '5614550021534822';
                        item.accountNumber = '5614550022648811';
                        item.accountName = 'JAMES HERBST';
                        item.payments = 'D12P FABICK PROD PARTSTOR';
                        item.transactionDate = '2024-08-06';
                        item.postDate = '2024-08-06';
                        item.amount = 872.95 + i;
                        item.debitCreditIndicator = i <= 3 ? 'C' : 'D';
                        item.invoiceStatus = 'O';
                        item.currencyv = 'USD';
                        item.transactionRefNumber = '3010953';
                        item.catCode = '5072';
                        item.dealerCode = 'D12P';
                        item.creditTransTypeDesc = 'Parts';
                        item.invoiceNumber = 'FEC000366' + String.valueOf(i);
                        item.invoiceRefNumber = i <= 3 ? invoiceRefNumbers[i] : 'D240807067' + i + 'AD';
                        transRespData.resp.TransactionsByRangeList.results.add(item);
                    }
                    //36989 - RJ Mock Data Ends for unit testing. Ends*/
                    // System.debug('transRespData calling');
                    // System.debug(transRespData);
                }
            }
            if(Test.isRunningTest() && lstAccount.isEmpty() && pullFromSalesforce == false){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            return new WebApiRespWrapper(lstAccount,transRespData);
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getTransactionsData','');
            if(GC_CA_CCA_PostedTransactionsHandler.isAPIRequest){
                GC_CA_Web_GetTransactions.WebResponse errorResp = new GC_CA_Web_GetTransactions.WebResponse();
                errorResp.isSuccess = false;
                errorResp.statusCode = 500;
                errorResp.message = e.getMessage();
                return new WebApiRespWrapper(new List<Account>(), errorResp);
            } else {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
   
    //Used to get level 3 transaction Data.
    @AuraEnabled 
    public static GC_CA_Web_GetFastIronL3.WebResponse getLevel3TransactionsData(String params){
        GC_CA_Web_GetFastIronL3.WebResponse level3TransactionsData;
        try{ 
            // system.debug('check value params'+params);
            Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
            // system.debug('check value paramMap'+paramMap);

            //lines 96-101 were added for US 51646 10/07/24 Clay Phillips
            String accNumber = (String)paramMap.get('accountnumber');
            //Bug Fix for Cat Card Transactions Page - Transaction Details Modal not opening. In accountnumber we are getting Account Number from Transactions UI.
            //So updated following security check to use AccountNumber or CCAN__c
            List<Account> lstAccount = new List<Account>();
            if(accNumber != null){
                lstAccount = [Select Name, Id From Account Where CCAN__c = :accNumber OR AccountNumber =: accNumber WITH USER_MODE];
            }
            if(!lstAccount.isEmpty()){
                Map<String, Object> paramMapTransReq=new Map<String, Object>{
                    'accountNumber' => paramMap.get('accountnumber'), 
                    'invoicenumber' => paramMap.get('invoicenumber'), 
                    'dealercode' => paramMap.get('dealercode'),
                    'invoicedate' => Date.valueOf(String.valueOf(paramMap.get('invoicedate'))),
                    'invoicetype' => paramMap.get('invoicetype'),
                    'invoiceamount' => paramMap.get('invoiceamount')
                };
                // System.debug('paramMapTransReq');
                // System.debug(paramMapTransReq);
                //GC_CA_Web_GetL3Transactions.webResponse level3TransactionsData = GC_CA_Web_GetL3Transactions.getL3Transactions(paramMapTransReq);
                level3TransactionsData = GC_CA_Web_GetFastIronL3.getL3ItemInfo(paramMapTransReq);

                // System.debug('level3TransactionsData Resp\n');
                // System.debug(level3TransactionsData);            
            }
            return level3TransactionsData;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getLevel3TransactionsData','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    //US 65263 added to get transaction data from Salesforce if the DB for the country is FISV
    private static GC_CA_Web_GetTransactions.WebResponse getLocalTransactionData(String accountId, Map<String, Object> filterDates, String dateFilterString){
        GC_CA_Web_GetTransactions.WebResponse transactionsData = new GC_CA_Web_GetTransactions.WebResponse();
        dateFilterString = String.escapeSingleQuotes(dateFilterString);

        String transactionsQuery = 'SELECT Id, Transacting_Account_Name_TSYS__c, Transacting_Account_Number_TSYS__c, Transaction_Description_TSYS__c, Transaction_Date__c, ';
        transactionsQuery += 'Transaction_Type_TSYS__c, Original_Amount_TSYS__c, Dealer_Inv_Number_TSYS__c FROM Transaction_History__c WHERE Account__c = :accountId';
        transactionsQuery += ' AND Transaction_Date__c';
        Map<String, Object> bindMap = new Map<String, Object>();
        bindMap.put('accountId', accountId);

        //Can't use the bind map for date literals since it's expecting a date value, not a string
        if(dateFilterString != 'custom'){
            transactionsQuery += ' = ' + dateFilterString;
        } else{
            String startDateString = String.valueOf(filterDates.get('startDate'));
            String endDateString = String.valueOf(filterDates.get('endDate'));
            Date startDate = date.valueOf(startDateString);
            Date endDate = date.valueOf(endDateString);
            bindMap.put('startDate', startDate);
            bindMap.put('endDate', endDate);
            transactionsQuery += ' >= :startDate AND Transaction_Date__c <= :endDate';
        }
	System.debug('transactionsQuery '+transactionsQuery);
        try{
            List<Transaction_History__c> transactions = Database.queryWithBinds(transactionsQuery, bindMap, AccessLevel.USER_MODE);

            if(transactions.isEmpty()){
                transactionsData.isSuccess = false;
                GC_CA_Web_GetTransactions.DWHErrItem dWHErrItem = new GC_CA_Web_GetTransactions.DWHErrItem();
                dWHErrItem.errorMessage = 'no matching records';
                GC_CA_Web_GetTransactions.GetTransactionsErr getTransactionsErr = new GC_CA_Web_GetTransactions.GetTransactionsErr();
                getTransactionsErr.DWHResponse = dWHErrItem;
                transactionsData.error = getTransactionsErr;
            } else{
                List<GC_CA_Web_GetTransactions.TrxItem> trxItemList = new List<GC_CA_Web_GetTransactions.TrxItem>();
                for(Transaction_History__c trnsaction : transactions){
                    GC_CA_Web_GetTransactions.TrxItem trxItem = new GC_CA_Web_GetTransactions.TrxItem();
                    trxItem.accountName = trnsaction.Transacting_Account_Name_TSYS__c;
                    trxItem.accountNumber = trnsaction.Transacting_Account_Number_TSYS__c;
                    trxItem.creditTransTypeDesc = trnsaction.Transaction_Type_TSYS__c;
                    trxItem.invoiceNumber = trnsaction.Dealer_Inv_Number_TSYS__c;
                    trxItem.payments = trnsaction.Transaction_Description_TSYS__c;
                    trxItem.transactionDate = String.valueOf(trnsaction.Transaction_Date__c);
                    trxItem.amount = trnsaction.Original_Amount_TSYS__c;
                    trxItemList.add(trxItem);
                }
                
                GC_CA_Web_GetTransactions.TrxList trxList = new GC_CA_Web_GetTransactions.TrxList();
                trxList.results = trxItemList;
                GC_CA_Web_GetTransactions.GetTransactionsResp getTransactionsResp = new GC_CA_Web_GetTransactions.GetTransactionsResp();
                getTransactionsResp.TransactionsByRangeList = trxList;
                transactionsData.resp = getTransactionsResp;
                transactionsData.isSuccess = true;
            }
            return transactionsData;
        } catch (System.QueryException e) {
            GC_CA_DomainLayer.logError(e, 'GC_CA_TransactionsController.getLocalTransactionData', null);
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Kevin 61614
    @AuraEnabled
    public static string getAccountNumber(Id accId){
        try {
            String accNumber= [Select Id,AccountNumber from Account Where Id=:accId WITH USER_MODE].AccountNumber;
            return accNumber;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Kevin 61614
    @AuraEnabled
    public static string getUserCountry(){
        try {
            string userCountry = [select Portal_Country__c from user where id=:userInfo.getUserId() WITH USER_MODE].Portal_Country__c;
            GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(userCountry);
			return countryConfig.API_Service_Name__c;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    public class WebApiRespWrapper{
        @AuraEnabled
        public List<Account> accList;
        @AuraEnabled
        public GC_CA_Web_GetTransactions.WebResponse transactionRespData;
        public WebApiRespWrapper(List<Account> accList,GC_CA_Web_GetTransactions.WebResponse transactionRespData){
            this.accList=accList;
            this.transactionRespData=transactionRespData;
        }
    }
}