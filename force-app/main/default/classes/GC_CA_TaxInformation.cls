/*
- @author  CAT FI 
- @date    12 DEC 2023
- @group 
-
- @description
- This class is used for GC_CA_TaxInformation component  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 12 DEC 2023     CAT FI (Shankar)          Initial Creation 
*/
public with sharing class GC_CA_TaxInformation extends GC_CA_DomainLayer {
    public static final string ACCOUNT_LETTER = 'MCF_AccountTaxLetter_';//US:74476- this value should be static hence hardcoded.
    
    // Fetch the account details 
    @AuraEnabled
    public static List<Account> getAccountData(String accId){
        accId = String.escapeSingleQuotes(accId);
        try{  
            
            List<Account> accountData=new List<Account>();
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            List<Account> lstAccount=new List<Account>();
            if(accId!=null){
                accId = String.escapeSingleQuotes(accId);
                lstAccount = [select Name, Id, Minimum_Payment_Date__c, Past_Due_Total__c, Minimum_Payment_Due__c, Previous_Balance__c, Outstanding_Balance__c,SIC_Code__c, CurrencyIsoCode, Comm_Acct_Num__c,CCAN__c, AccountNumber, SOURCE__c, Direct_Debit__c
                FROM Account where Id =: accId WITH USER_MODE ];

                if(lstAccount.isEmpty()){
                    throw new AuraHandledException('No data');
                }  
            }
            if(Test.isRunningTest() && accId==null){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            return lstAccount;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAccountData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // Based on the logged in user and from the letter name from metadata, fetch the document from edocs
    @AuraEnabled
    public static String getTaxLetter(String accId){
        accId = String.escapeSingleQuotes(accId);
        try{
            String letterName= '';
            String docIdResponse = '';
            Id UserId = UserInfo.getUserId();
            String usercountry = GC_CVA_Utilities.getUserCountry(UserId);
            User user = [SELECT Id,LanguageLocaleKey FROM User WHERE Id = :UserId WITH USER_MODE];
            String letterType= usercountry + '_'+ ACCOUNT_LETTER + user.LanguageLocaleKey;
            system.debug('***letterType**'+letterType);
            List<Account> lstAccount=new List<Account>();
            if(accId!=null){

                accId = String.escapeSingleQuotes(accId);
                lstAccount = [SELECT Name,
                                     Id,
                                     BillingStreet,
                                     BillingCity,
                                     BillingState,
                                     BillingPostalCode,
                                     BillingCountry,
                                     AccountNumber,
                                     CurrencyIsoCode,
                                     CCAN__c,
                                     SOURCE__c,
                                     Direct_Debit__c,
                                     Prior_Interest_Charged_YTD__c, //US 71724: Clay Phillips
                                     Prior_Interest_Charges_Paid_YTD__c //US 71724: Clay Phillips
                                FROM Account WHERE Id = :accId WITH USER_MODE]; 

                if(lstAccount.isEmpty()){
                    throw new AuraHandledException('No data');
                }  
            }
            GC_CA_AccountTaxInformation accLetter = new GC_CA_AccountTaxInformation();
            docIdResponse = accLetter.getTaxInfoLetter(letterType,lstAccount[0]);
            //GC_CA_AccountTaxInformation.getTaxInfoLetter();
            return docIdResponse;
        }catch(exception e){
            return e.getMessage();
        }
    }
    
    
}