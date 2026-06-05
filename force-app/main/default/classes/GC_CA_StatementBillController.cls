/*<!--
- @author  CAT FI Perficient
- @date    23 Feb 2021
- @group 
-
- @description
- This is used for Statements bill date
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 23 Feb 2021     CAT FI Perficient(Amol)                Initial Creation 
- 7 Oct 2024      CAT FI Perficient (Clay Phillips)      Security updates
-->*/
public with sharing class GC_CA_StatementBillController extends GC_CA_DomainLayer {

    @AuraEnabled
    public static TA_Country__c getCountryDetails(String countryName){
        try{
            //Boolean showPDF = false;
            list<TA_Country__c> lstCountry;
            if(countryName!=null){
                lstCountry= [Select Id,Name,Country_Code__c,Show_Statement_PDF__c, Show_Paperless_Billing_Enrollment__c From TA_Country__c Where Country_Code__c=:countryName WITH USER_MODE];
                
                //showPDF = !lstCountry.isEmpty() && lstCountry[0].Show_Statement_PDF__c ? true : false;
            }
            if(lstCountry != null && lstCountry.size() > 0){
                return lstCountry[0];
            } else{
                return null;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Get Statements Bill data from web service and account data
    @AuraEnabled
    public static StatementWebApiRespWrapper getAccountAndStatementsBillData(String accId, String filterDates){
        accId = String.escapeSingleQuotes(accId); //added for US 51644 10/07/24 Clay Phillips
        List<Account> lstAccount = new List<Account>();
        Boolean isInvoice=false;
        StatementWebApiRespWrapper response;
        try{  
            //to get account details
            if(accId != null){ //lines 25-32 were added for US 51644 10/07/24 Clay Phillips
                lstAccount = [Select Id, Name, CCAN__c, SIC_Code__c From Account Where Id = :accId WITH USER_MODE];
                if(!lstAccount.isEmpty()){
                    isInvoice =lstAccount[0].SIC_Code__c == 'IBU' ||lstAccount[0].SIC_Code__c == 'IBC'  ? true  : false;
                } else{
                    return null;
                }
            }
            
            response = getStatementsBillData(lstAccount,isInvoice,filterDates);
            return response;
        }
        catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAccountAndStatementsBillData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //used to call Statement bill Data from web service
    @AuraEnabled
    public static StatementWebApiRespWrapper getStatementsBillData(List<Account> lstAccount, Boolean isInvoice, String filterDates){
        try{  
            if(lstAccount[0].Id != null){ //lines 48-53 were added for US 51644 10/07/24 Clay Phillips
                List<Account> queriedAccounts = [Select Id, Name, CCAN__c, SIC_Code__c From Account Where Id = :lstAccount[0].Id WITH USER_MODE];
                if(queriedAccounts.isEmpty()){
                    return null;
                } 
            }

            Map<String, Object> paramFiltersDatesMap=(Map<String, Object>) JSON.deserializeUntyped(filterDates);
            
            Map<String, Object> paramMap=new Map<String, Object>{
                'cardNumber'=>lstAccount[0].CCAN__c,
                    'fromDate'=>Date.valueOf(String.valueOf(paramFiltersDatesMap.get('startDate'))),
                    'dateTo'=>Date.valueOf(String.valueOf(paramFiltersDatesMap.get('endDate')))};
                        
                        GC_CA_Web_GetStmtDocIds.WebResponse statementsData = GC_CA_Web_GetStmtDocIds.getStmtDocIdsByCard(paramMap);
            //System.debug('statementsData');
            //System.debug(statementsData);
            return new StatementWebApiRespWrapper(statementsData,lstAccount,isInvoice);
        }
        catch(Exception e){
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getStatementsBillData','');
            throw new AuraHandledException(e.getMessage());
            ///throw e;
        }
    }

    //Wrapper class
    public class StatementWebApiRespWrapper{
        @AuraEnabled
        public GC_CA_Web_GetStmtDocIds.WebResponse statementsResp;
        @AuraEnabled
        public List<Account> accList;
        @AuraEnabled
        public Boolean isInvoice;
        
        public StatementWebApiRespWrapper( GC_CA_Web_GetStmtDocIds.WebResponse statementsResp, List<Account> accList , Boolean isInvoice){
            this.statementsResp=statementsResp;
            this.accList=accList;
            this.isInvoice=isInvoice;
        }
        
    }
}