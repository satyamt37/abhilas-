/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2025-05-08
 *  @description    :   This is the controller for LWC(s) to grab Fiserv OutStanding Authorisations from GC_CA_Web_Fiserv_OutStandingAuthInq
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * May 08 2025      Rajesh Meda                             Initial Creation
**/
public with sharing class GC_CA_Fiserv_OutStandingAuthInqCtrl {
    @AuraEnabled
    public static GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse getOutStandingAuthDetails(String accountNumber){
        GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse response = new GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse();
        try{  
            //to get account details
            List<Account> lstAccount = new List<Account>();
            if(accountNumber != null){
                lstAccount = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = :String.escapeSingleQuotes(accountNumber) WITH USER_MODE];
            } 
            if(lstAccount != null && lstAccount.size() > 0){
                Map<String, String> paramMap = new Map<String, String>();
                //accountCountry value (current user - Portal_Country__c or LocalSideKey) for API and LWC.
                paramMap.put('accountCountry', GC_Utility.currentUserCountry);
                paramMap.put('accountNumber', accountNumber);
                response = GC_CA_Web_Fiserv_OutStandingAuthInq.getOutstandingAuthorisations(paramMap);
            } 
        } catch(Exception e){
            GC_CA_DomainLayer.logError(e,'getAccountDetails','');
            throw e;
        }
        return response;
    }
}