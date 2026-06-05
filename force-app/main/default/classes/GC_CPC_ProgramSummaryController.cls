//CPC Project Sprint 1
public with sharing class GC_CPC_ProgramSummaryController {
        //Update

    /**
     * Get all the needed program's data from the database based on its record id
    */
    @AuraEnabled
    // 52346
    public static WrapProgram getData(Id accId){

        accId = String.escapeSingleQuotes(accId);
        if(String.isNotBlank(accId)){
            List<sObject> accCheck = AccessControllUtil.AccessCheck(accId);
            if(accCheck.size() == 0){
                throw new AuraHandledException('Insufficient Permission.');
            }
        }

        Account accountRecord = new Account();
        String userId = UserInfo.getUserId();  
        
        User userDetails = [SELECT Portal_Country__c from User Where Id =: userId WITH USER_MODE LIMIT 1];

        Boolean isInternational;
        //collect a metadata record with matching source with userportalcountry received from LWC
        GC_CPC_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Source__c, Is_International__c FROM GC_CPC_Countries_Config__mdt WHERE DeveloperName =: userDetails.Portal_Country__c WITH USER_MODE LIMIT 1];
        isInternational = userCountryRecord.Is_International__c;
        
        if(!isInternational){
        	//Not international user
            // 52346
            List<CPC_Program_Access__c> programAccessList = [SELECT Id, Name, CurrencyIsoCode, Program__c, User__c FROM CPC_Program_Access__c WHERE User__c =: userId AND Program__c =: accId WITH USER_MODE];
    
            if(!programAccessList.isEmpty()){
                List<String> programListIDs = new List<String>();
            
                for(CPC_Program_Access__c programAccessRecord : programAccessList) {
                    programListIDs.add(programAccessRecord.Program__c);
                }

                accountRecord = [
                    SELECT Id, Name, AccountNumber, Credit_Limit__c, CurrencyIsoCode, Lifetime_Rewards_Earned__c, Lifetime_Rewards_Spent__c
                    FROM Account
                    WHERE Id IN: programListIDs
                    //52346
                    WITH USER_MODE
                    LIMIT 1
                ];
        
                List<Account> virtualAccounts = new List<Account>();
                try{
                virtualAccounts = gc_CPC_GetDealers.getVirtualAccountsHelper(accId);
                }catch (Exception e) {
                    System.debug('Final Error Message: ');
                }
    
                WrapProgram programSummary = new WrapProgram(accountRecord, virtualAccounts);
    
                return programSummary;
            } else {
                return null;
            }
        }
        else{
            //International user
            CPC_Prepaid_Program__c cpcDetails = [SELECT Id, Name, CPC_Program_Short_Name_EXT_ID__c, CPC_Total_Issued_Program_Amount__c, CPC_Total_Remaining_Program_Amount__c, CPC_Expiring_Soon_Amount__c, CurrencyIsoCode From CPC_Prepaid_Program__c Where Id =: accId WITH USER_MODE LIMIT 1];
            WrapProgram programSummary = new WrapProgram(cpcDetails);
            return programSummary;
        }
         
    }
    
/**
 * Wrapped Class with all the fields displayed on the Program Summary Page
*/
public class WrapProgram{
    @AuraEnabled
    public String accId {get;set;}
    @AuraEnabled
    public String programName {get;set;}
    @AuraEnabled
    public String programNumber {get;set;}
    @AuraEnabled
    public String amountRemaining {get;set;}
    @AuraEnabled
    public String amountIssued {get;set;}
    @AuraEnabled
    public String amountSpent {get;set;}
    @AuraEnabled
    public String amountExpiring {get;set;}
    @AuraEnabled
    public String currencyIsoCode {get;set;}

    public WrapProgram(Account acc, List<Account> virtualAcc){
        accId = acc.Id;
        programName = (acc.Name != null) ? acc.Name : 'N/A';
        programNumber = (acc.AccountNumber != null) ? acc.AccountNumber : 'N/A';

        if (acc.Lifetime_Rewards_Earned__c == null) {
            amountRemaining = String.valueOf(acc.Lifetime_Rewards_Spent__c);
        }

        if (acc.Lifetime_Rewards_Spent__c == null) {
            amountRemaining = String.valueOf(acc.Lifetime_Rewards_Earned__c);
        }

        if (acc.Lifetime_Rewards_Earned__c != null && acc.Lifetime_Rewards_Spent__c != null) {
            amountRemaining = String.valueOf(acc.Lifetime_Rewards_Earned__c - acc.Lifetime_Rewards_Spent__c);
        }

        if (acc.Lifetime_Rewards_Earned__c == null && acc.Lifetime_Rewards_Spent__c == null) {
            amountRemaining = '0.00';
        }
        
        amountIssued = (acc.Lifetime_Rewards_Earned__c != null) ? String.valueOf(acc.Lifetime_Rewards_Earned__c) : '0.00';
        amountSpent = (acc.Lifetime_Rewards_Spent__c != null) ? String.valueOf(acc.Lifetime_Rewards_Spent__c) : '0.00';
        currencyIsoCode = (acc.CurrencyIsoCode != null) ? acc.CurrencyIsoCode : 'N/A';

        Decimal amountExpiringValue = 0.0;
        
        for(Account accRecord: virtualAcc) {

            if(accRecord.Available_Amount__c != null){
                amountExpiringValue += accRecord.Available_Amount__c;
            }
        }

        amountExpiring = String.valueOf(amountExpiringValue);
    }
    
     public WrapProgram(CPC_Prepaid_Program__c cpcData){
        programName = cpcData.Name;
        programNumber = cpcData.CPC_Program_Short_Name_EXT_ID__c;
        amountIssued = (cpcData.CPC_Total_Issued_Program_Amount__c != null) ? String.valueOf(cpcData.CPC_Total_Issued_Program_Amount__c) : '0.00';
        amountRemaining = (cpcData.CPC_Total_Remaining_Program_Amount__c != null) ? String.valueOf(cpcData.CPC_Total_Remaining_Program_Amount__c) : '0.00';
        amountSpent = String.valueOf(Decimal.valueOf(amountIssued) - Decimal.valueOf(amountRemaining));
        amountExpiring = (cpcData.CPC_Expiring_Soon_Amount__c != null) ? String.valueOf(cpcData.CPC_Expiring_Soon_Amount__c) : '0.00';
        currencyIsoCode = (cpcData.CurrencyIsoCode != null) ? cpcData.CurrencyIsoCode : 'N/A';
    }
}


}