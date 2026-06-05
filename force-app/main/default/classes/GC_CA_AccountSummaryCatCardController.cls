/*
<!--
- @author  CAT FI Perficient
- @date    28 JAN 2021
- @group 
-
- @description
- This Component is used in Account summary Dashborad page  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 28 JAN 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->
*/
public with sharing class GC_CA_AccountSummaryCatCardController extends GC_CA_DomainLayer{
    
    
    @AuraEnabled
    public static AccountSummaryCatCarWrapper getCatCardAccounts(){
        AccountSummaryCatCarWrapper accountSummaryCatCarWrapperObj;
        try{  
            List<Account> accountData=GC_CA_List_CatCardController.executeAccountQuery();
            String todayDate = ' ';
            Datetime dateVar = System.now();
            todayDate = dateVar.format('EEEE, MMMM d, yyyy');
            system.debug(todayDate);
            //System.debug('accountData '+accountData);
            accountSummaryCatCarWrapperObj = new AccountSummaryCatCarWrapper(accountData,todayDate);
            return accountSummaryCatCarWrapperObj;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getCatCardAccounts','');
            throw new AuraHandledException(Label.GP_Unable_to_process);//51624
        }
    } 
    // created by amol for updating Nick Name date-8-feb-2021
    /*51624 - Noticed that this method is being referenced in Gc_CA_AccountSummaryCatCardDashboard.js, GC_CA_AccountSummaryCatCardTest.cls.
//But in LWC Gc_CA_AccountSummaryCatCardDashboard.html this method (saveNickName) calling component is commented. So we no longer needed this method. We can comment out in test class as well.
@AuraEnabled
public static void updateNickName(String accId,String nickName){
try{  
GC_CA_Utility.updateNickName( accId, nickName);
}
catch(Exception e){
System.debug('In  catch');
System.debug(Logginglevel.ERROR, e.getMessage());
logError(e,'updateNickName','');
throw new AuraHandledException(e.getMessage());
}
}*/
    // created by amol for getting account Card Number last Four Digit
    @AuraEnabled
    public static String getAccountCardNumberLastFourDigit(String accId){
        String lastFourDigit='';
        try{  
            if(accId!=null){
                //51624
                accId = String.escapeSingleQuotes(accId);
                lastFourDigit= GC_CA_Utility.accountCardNumberFourDigit(accId);
            }
            return lastFourDigit;
        }
        catch(Exception e){
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAccountCardNumberLastFourDigit','');
            throw new AuraHandledException(Label.GP_Unable_to_process);//51624
        }
    }
    // For Account Hierarchy 
    @AuraEnabled
    public static List<GC_CA_TreeStructureWrapper> getAccountHierarchy(String accId){
        List<GC_CA_TreeStructureWrapper> result;  
        try{
            //51624 - Added not null sfatey check and sanitized accId
            if(accId!=null){
                accId = String.escapeSingleQuotes(accId);
                result =GC_CA_Utility.getAccountsHierarchy(accId);
            }
            return result;
        } catch (Exception e) {
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getAccountHierarchy', '');
            throw new AuraHandledException(Label.GP_Unable_to_process);//51624
        }
    }
    public with sharing class AccountSummaryCatCarWrapper {
        @AuraEnabled public List<Account> accountData;
        @AuraEnabled public string todayDate;
        @AuraEnabled public boolean isNewView;   
        @AuraEnabled public boolean autoIndicatorView;
        @AuraEnabled public boolean enableMakeAPayment;
        @AuraEnabled public boolean enablePaymentOptions;
        @AuraEnabled public boolean catCardPromoPageNewView;//71180
        
        public AccountSummaryCatCarWrapper(List<Account> accountData, string todayDate){
            this.accountData = accountData;
            this.todayDate = todayDate;
            User currentUser = [select Id, Contact.AccountId, contactId, Portal_Country__c from user where id=: userInfo.getUserId() WITH USER_MODE];//51624
            /*     TA_Country__c countrySettings = GC_Utility.getCountrySettings(currentUser.Portal_Country__c);
this.isNewView = countrySettings.New_Cat_Card_Summary_View__c;
this.autoIndicatorView = countrySettings.Auto_Pay_Indicator_View__c;*/
            
            List<TA_Country__c> countrySettings = [SELECT Id, New_Cat_Card_Summary_View__c, Auto_Pay_Indicator_View__c, CatCard_Enable_MakeAPayment__c, CatCard_Enable_PaymentOptions__c, CatCardPromoPageNewView__c FROM TA_Country__c WHERE Country_Code__c =: currentUser.Portal_Country__c WITH USER_MODE LIMIT 1];
            this.isNewView = countrySettings[0].New_Cat_Card_Summary_View__c;
            this.autoIndicatorView = countrySettings[0].Auto_Pay_Indicator_View__c;
            this.enableMakeAPayment = countrySettings[0].CatCard_Enable_MakeAPayment__c;
            this.enablePaymentOptions = countrySettings[0].CatCard_Enable_PaymentOptions__c;
            this.catCardPromoPageNewView = countrySettings[0].CatCardPromoPageNewView__c;//71180
            
        }
    }
    /**Start us:63071*/
    @AuraEnabled
    public static Boolean showToolTip(){
        Boolean catCardSummaryTooltip = false;
        User loggedInUser = GC_Utility.currentUser;
        //string country = loggedInUser.Portal_Country__c;
        List<TA_Country__c> countries = [SELECT Id, ShowCatCardToolTip__c, Country_Code__c FROM TA_Country__c WHERE Country_Code__c = :loggedInUser.Portal_Country__c WITH USER_MODE];
        try{
            if(countries != null && countries.size() > 0){
                catCardSummaryTooltip=countries[0].ShowCatCardToolTip__c;
            }
            return catCardSummaryTooltip;
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static Boolean showMakePaymentToolTip(){
        Boolean MakePaymentToolTip = false;
        User loggedInUser = GC_Utility.currentUser;
        //string country = loggedInUser.Portal_Country__c;
        List<TA_Country__c> countries = [SELECT Id, ShowMakePaymentToolTip__c, Country_Code__c FROM TA_Country__c WHERE Country_Code__c = :loggedInUser.Portal_Country__c WITH USER_MODE];
        try{
            if(countries != null && countries.size() > 0){
                MakePaymentToolTip=countries[0].ShowMakePaymentToolTip__c;
            }
            return MakePaymentToolTip;
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**End us:63071*/
    
     @AuraEnabled
    public static Boolean enableNewAccViewHierarchy(){
        Boolean newAccViewHierarchy = false;
        User loggedInUser = GC_Utility.currentUser;
        //string country = loggedInUser.Portal_Country__c;
        List<TA_Country__c> countries = [SELECT Id, New_Cat_Card_Account_Hierarchy__c, Country_Code__c FROM TA_Country__c WHERE Country_Code__c = :loggedInUser.Portal_Country__c WITH USER_MODE];
        try{
            if(countries != null && countries.size() > 0){
                newAccViewHierarchy=countries[0].New_Cat_Card_Account_Hierarchy__c	;
            }
            return newAccViewHierarchy;
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }

     @AuraEnabled
    public static Boolean enableCopyButtonFunctionality(){
        Boolean showCopyBUtton = false;
        User loggedInUser = GC_Utility.currentUser;
        List<TA_Country__c> countries = [SELECT Id, Enable_Copy_Button__c, Country_Code__c FROM TA_Country__c WHERE Country_Code__c = :loggedInUser.Portal_Country__c WITH USER_MODE];
        try{
            if(countries != null && countries.size() > 0){
                showCopyBUtton=countries[0].Enable_Copy_Button__c;
            }
            return showCopyBUtton;
        }
        catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
}