/*
<!--
- @author  CAT FI Perficient
- @date    5 JULY 2024
- @area    Customer Portal View
- @group 
-
- @description
- This is class used for Link Cat Credits  
- @log
- =======================================================================================
- Date            Developer                             Description       
- =======================================================================================
- 5 JULY 2024     CAT FI Perficient(Sakshi Sayre)       Initial Creation
- 8 JULY 2024     CAT FI Perficient(Daniel Berrio)      Added checkExistingCatCreditAccount
-->
*/
public with sharing class GC_CP_LinkCatCreditsController {
    @AuraEnabled 
    public static string checkExistingCatCreditAccount(){
        List<User> usrlst = New List<User>();
        List<AccountContactRelation> AccountContactList = New List<AccountContactRelation>();
        List<Account> AccountList = New List<Account>();
        String portalcountry='';
        Id contactId;
        String response;

      Id usrid=UserInfo.getUserId() ;
        usrlst=[SELECT Id, Name,CCID__c,Portal_Country__c, Cat_Affiliation_Org_Code__c,ContactId FROM User WHERE id =:usrid WITH USER_MODE];
        if(usrlst!=null)
        {
              portalcountry=usrlst[0].Portal_Country__c;
              contactId=usrlst[0].ContactId;
        }

        TA_Country__c settings = GC_CA_Utility.getCountrySettings(portalcountry);

        Id CatCreditAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();

        AccountContactList=[select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId =:contactId and (Account.recordtypeid =:CatCreditAccountRecordTypeId) WITH USER_MODE Order By Account.recordtype.developername desc];
        
        if(AccountContactList.size() > 0){
            AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c, recordtypeid from Account where Id=:AccountContactList[0].AccountId AND recordtypeid =:CatCreditAccountRecordTypeId with USER_MODE Order by recordtype.developername desc];
            if(AccountList.size() > 0){
                response = 'CPC linked';
            }
            else{
                response = 'CPC not linked';
            }
        }
        system.debug('CPC Linked Response: '+response);
        return response;
    }

    //@method: Cat Credits Tab visibility for sideMenuBar And MCF Header
    public static boolean getCatCreditIntlVisibility(){
        try {
            //Checking for existing linked CVR Account
            String isExistingCVRLinked = GC_RR_LinkVantageController.checkExistingLoyaltyAccount();
            if(isExistingCVRLinked == 'Active' || isExistingCVRLinked == 'Inactive'){
                return false;
            }
            
            //Checking for existing linked CPC Account
            String isCPCLinked = checkExistingCatCreditAccount();
            if(isCPCLinked == 'CPC linked'){
                return true;
            }
            return false;
        }
        catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static boolean getRewardsTabVisibility() {
        List<User> usrlst = New List<User>();
        List<AccountContactRelation> AccountContactList = New List<AccountContactRelation>();
        List<Account> AccountList = New List<Account>();
        String portalcountry='';
        Id contactId;
        String StatusResult;

        Id usrid=UserInfo.getUserId() ;
        usrlst=[SELECT Id, Name,CCID__c,Portal_Country__c, Cat_Affiliation_Org_Code__c,ContactId FROM User WHERE id =:usrid WITH USER_MODE];
        if(usrlst!=null)
        {
              portalcountry=usrlst[0].Portal_Country__c;
              contactId=usrlst[0].ContactId;
        }

        TA_Country__c settings = GC_CA_Utility.getCountrySettings(portalcountry);

        Id LoyaltyAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        Id CommercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
        Id PrepaidCreditAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();

        AccountContactList=[select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId =:contactId and (Account.recordtypeid =:LoyaltyAccountRecordTypeId OR Account.recordtypeid =:CommercialAccountRecordTypeId OR Account.recordtypeid =:PrepaidCreditAccountRecordTypeId) WITH USER_MODE Order By Account.recordtype.developername desc];

        if(AccountContactList.size() > 0)
        {
            AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c, recordtypeid from Account where Id=:AccountContactList[0].AccountId AND ((recordtypeid =:LoyaltyAccountRecordTypeId AND SOURCE__c=: settings.GC_RR_Source_DB__c) OR (recordtypeid =:CommercialAccountRecordTypeId) OR (recordtypeid =:PrepaidCreditAccountRecordTypeId)) with USER_MODE Order by recordtype.developername desc];
        }
        else{
            List<GC_RR_Countries_Config__mdt> countryConfig = new List<GC_RR_Countries_Config__mdt>();
            countryConfig = [SELECT Id, IsIntlCountry__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: portalcountry WITH USER_MODE LIMIT 1];
            if(!countryConfig.isEmpty()){
                if(countryConfig[0].IsIntlCountry__c){
                	return false;
                }else{
                    return true;
                }                
            } else{
                return false;
            }
        }
        
        //boolean isIntlCountry;
        string accCountry;
        if(AccountList[0].recordtypeid == LoyaltyAccountRecordTypeId || AccountList[0].recordtypeid == PrepaidCreditAccountRecordTypeId ){
            accCountry = AccountList[0].SOURCE__c.left(2);
        }
        else if(AccountList[0].recordtypeid == CommercialAccountRecordTypeId){
            accCountry = AccountList[0].SOURCE__c.right(2);
        }
        List<GC_RR_Countries_Config__mdt> countryConfig = new List<GC_RR_Countries_Config__mdt>();
        countryConfig = [SELECT Id, IsIntlCountry__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: accCountry WITH USER_MODE LIMIT 1];
        if(!countryConfig.isEmpty()){
            try {
                //Checking for existing linked CVR Account
                String isExistingCVRLinked = GC_RR_LinkVantageController.checkExistingLoyaltyAccount();
                if(isExistingCVRLinked != null){
                    if(isExistingCVRLinked == 'Active' || isExistingCVRLinked == 'Inactive'){
                        return true;
                    }
                    if(countryConfig[0].IsIntlCountry__c){
                        if(isExistingCVRLinked == 'CatCard'){
                            if(AccountList[0].RR_Loyalty_Account_ID__c == null){
                                return false;
                            }
                            else{
                                return true;
                            }
                        }
                    }
                    else{
                        return true;
                    }
                }
                if(countryConfig[0].IsIntlCountry__c){
                    //Checking for existing linked CPC Account
                    String isCPCLinked = checkExistingCatCreditAccount();
                    if(isCPCLinked != null){
                        if(isCPCLinked == 'CPC linked'){
                            if(AccountList[0].RR_Loyalty_Account_ID__c == null){
                                return false;
                            }
                            else{
                                return true;
                            }
                        }
                    }
                }
                
                return false;
            }
            catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }            
        } else {
            return false;
        }
    }
    
    public static boolean getCatCreditVisibility() {
        List<User> usrlst = New List<User>();
        List<AccountContactRelation> AccountContactList = New List<AccountContactRelation>();
        List<Account> AccountList = New List<Account>();
        String portalcountry='';
        Id contactId;
        String StatusResult;

        Id usrid=UserInfo.getUserId() ;
        usrlst=[SELECT Id, Name,CCID__c,Portal_Country__c, Cat_Affiliation_Org_Code__c,ContactId FROM User WHERE id =:usrid WITH USER_MODE];
        if(usrlst!=null)
        {
              portalcountry=usrlst[0].Portal_Country__c;
              contactId=usrlst[0].ContactId;
        }

        TA_Country__c settings = GC_CA_Utility.getCountrySettings(portalcountry);

        Id LoyaltyAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        Id CommercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
        Id PrepaidCreditAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();

        AccountContactList=[select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId =:contactId and (Account.recordtypeid =:LoyaltyAccountRecordTypeId OR Account.recordtypeid =:CommercialAccountRecordTypeId OR Account.recordtypeid =:PrepaidCreditAccountRecordTypeId) WITH USER_MODE Order By Account.recordtype.developername desc];

          if(AccountContactList.size() > 0)
          {
              AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c, recordtypeid from Account where Id=:AccountContactList[0].AccountId AND ((recordtypeid =:LoyaltyAccountRecordTypeId AND SOURCE__c=: settings.GC_RR_Source_DB__c) OR (recordtypeid =:CommercialAccountRecordTypeId) OR (recordtypeid =:PrepaidCreditAccountRecordTypeId)) with USER_MODE Order by recordtype.developername desc];
              //boolean isIntlCountry = true;
              //Checking for existing linked CPC Account
              String isCPCLinked = checkExistingCatCreditAccount();
              if(isCPCLinked != null){
                  if(isCPCLinked == 'CPC linked'){
                      String accCountry = AccountList[0].SOURCE__c.left(2);
                      List<GC_RR_Countries_Config__mdt> countryConfig = [SELECT Id, IsIntlCountry__c FROM GC_RR_Countries_Config__mdt WHERE Country__c =: accCountry WITH USER_MODE LIMIT 1];
                      if(!countryConfig.isEmpty()){
                          if(countryConfig[0].IsIntlCountry__c){
                              if(AccountList[0].RR_Loyalty_Account_ID__c == null){
                                  return true;
                              }
                              else{
                                  return false;
                              }
                          }
                          else{
                              return true;
                          }
                      }
                      else{
                          return true;
                      }
                  }
              }
          }
        
        return false;
    } 
    
    //Logic for sharing removed due to Production Incidents and insecure CCID data. shareAccountWithUser() method deleted.
    
}