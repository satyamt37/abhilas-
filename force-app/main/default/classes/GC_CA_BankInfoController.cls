/*
<!--
- @author  CAT FI Perficient
- @date    6 JAN 2021
- @group 
-
- @description
- This Component is used in Manage Bank Info page  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 6 JAN 2021     CAT FI Perficient(Amit Behere, Amol Gawali)          Initial Creation 
- 7 Oct 2024     CAT FI Perficient (Clay Phillips)                    Security updates (US 53587)
-->
*/

public with sharing class GC_CA_BankInfoController extends GC_CA_DomainLayer {
    @AuraEnabled
    public static  GC_CA_Web_AddPayor.WebResponse submitAddBankInfoData(String params, String accid){

        system.debug(accid + 'accid bankinfo add payor');
        String accSourceDb;              
        accSourceDb = GC_CA_Utility.accountSource(accId);
        system.debug(accSourceDb + 'accSourceDb add payor');

        try{  
            List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accid WITH USER_MODE]; //Added for US 53587 11/01/24 Clay Phillips
            GC_CA_Web_AddPayor.WebResponse response;
            if(accounts != null && !accounts.isEmpty()){ //Added for US 53587 11/01/24 Clay Phillips
                
                system.debug('check value params'+params);
                Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
                
                system.debug('check value paramMap'+paramMap);
                system.debug('check value'+paramMap.get('routingNumber'));
                if(!String.isBlank(params)){
                    response = GC_CA_Web_AddPayor.submitAddPayor(paramMap, accSourceDb); 

                    //response.message;
                    return response;
                }
                system.debug('check value response'+response);
            }
            return response;
        }
        catch(Exception e){
            System.debug('in catch'+e);
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'submitAddBankInfoData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //to show manage bank accounts
    //Added By Amit Behere
  @AuraEnabled
    public static GC_CA_Web_GetPayors.WebResponse showBankAccounts(String accid){
       
        system.debug(accid + 'accid 47');
        String accSourceDb;   
        accSourceDb= GC_CA_Utility.accountSource(accId);     
        system.debug(accSourceDb + 'accSourceDb 53');

        try{ 
            List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accid WITH USER_MODE]; //Added for US 53587 11/01/24 Clay Phillips
            GC_CA_Web_GetPayors.WebResponse response;
            if(accounts != null && !accounts.isEmpty()){ //Added for US 53587 11/01/24 Clay Phillips
                //Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
                Map<String, Object> paramMap=new Map<String, Object>();
                system.debug(paramMap + 'paramMap');     
                System.debug('currentUser '+UserInfo.getUserId());
                response = GC_CA_Web_GetPayors.getPayorsByPmtSrc(paramMap, accSourceDb); 
            }
            return response;
        } catch(Exception e){
            System.debug('in catch'+e);
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'showBankAccounts','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //to delete bank accounts
    @AuraEnabled
    public static GC_CA_Web_DeletePayor.WebResponse deleteBankAccounts(String params, String accid){
        system.debug('params>>>'+params);
        system.debug(accid + 'accid 78');
        String accSourceDb;   
        accSourceDb= GC_CA_Utility.accountSource(accId);     
        system.debug(accSourceDb + 'accSourceDb 81');

        try{ 
            List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accid WITH USER_MODE]; //Added for US 53587 11/01/24 Clay Phillips
            GC_CA_Web_DeletePayor.WebResponse response;
            if(accounts != null && !accounts.isEmpty()){ //Added for US 53587 11/01/24 Clay Phillips
                Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
                if(!String.isBlank(params)){
                    response = GC_CA_Web_DeletePayor.submitDeletePayor(paramMap, accSourceDb); 
                    return response;
                }
            }
            return response;
        } catch(Exception e){
            System.debug('in catch'+e);
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'delete Bank Accounts','');
            throw new AuraHandledException(e.getMessage());
        }
    }
}