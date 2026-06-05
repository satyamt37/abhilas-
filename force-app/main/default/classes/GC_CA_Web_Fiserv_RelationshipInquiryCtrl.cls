/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2025-05-27
 *  @description    :   This is the controller for LWC(s) to Get Related Accounts Info from Fiserv using GC_CA_Web_Fiserv_RelationshipInquiry
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * May 27 2025      Rajesh Meda                             Initial Creation
**/
public with sharing class GC_CA_Web_Fiserv_RelationshipInquiryCtrl {
    @AuraEnabled
    public static GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse getRelatedAccountsDetails(String accountNumber){
        GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse response = new GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse();
        try{  
            //to get account details
            List<Account> lstAccount = new List<Account>();
            if(accountNumber != null){
                lstAccount = [SELECT Id, Company_Number_TSYS__c FROM Account WHERE AccountNumber = :String.escapeSingleQuotes(accountNumber) WITH USER_MODE ORDER BY Id ASC];
            } 
            if(lstAccount != null && lstAccount.size() > 0){
                Map<String, String> paramMap = new Map<String, String>();
                //accountCountry value (current user - Portal_Country__c or LocalSideKey) for API and LWC.
                paramMap.put('accountCountry', GC_Utility.currentUserCountry);
                paramMap.put('companyNumber', lstAccount[0].Company_Number_TSYS__c);
                response = GC_CA_Web_Fiserv_RelationshipInquiry.getRelatedAccountsInfo(paramMap);
            } 
        } catch(Exception e){
            GC_CA_DomainLayer.logError(e,'getRelatedAccountsInfo','');
            throw e;
        }
        return response;
    }
}