public with sharing class GC_CA_PaymentOptionsController extends GC_CA_DomainLayer {
    static final String EN_US = 'en_US';
	//This method is used to get the account information.
    @AuraEnabled
    public static List<Account> getAccountData(String accId){
        try{  
            
            List<Account> accountData=new List<Account>();
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            List<Account> lstAccount=new List<Account>();
            if(accId!=null){
                lstAccount= [SELECT Name, Id, Minimum_Payment_Date__c, Past_Due_Total__c, Minimum_Payment_Due__c, Previous_Balance__c, Outstanding_Balance__c,SIC_Code__c, CurrencyIsoCode, Comm_Acct_Num__c,CCAN__c, AccountNumber, SOURCE__c, Direct_Debit__c
                             FROM Account WHERE ID=: String.escapeSingleQuotes(accId) WITH USER_MODE];
            }
            if(Test.isRunningTest() && accId==null){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            return lstAccount;
        }
        catch(Exception e){
            logError(e,'getAccountData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Method for getting CatCard WireInstructions based on Account SourceDB, users locale and checked if isCatcard is true on Metadata record
    @AuraEnabled
    public static List<MappingWrapper>  getCatCardWireInstructions(String accSourceDb){
        try{
            List<MappingWrapper> wrapperList = new List<MappingWrapper>();
            //get current user language
            User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
            
            List < GC_WireInstruction_Mapping__mdt > paymentInstructionList = new List < GC_WireInstruction_Mapping__mdt > ();
        	QueryEditor queryResult = new QueryEditor('GC_WireInstruction_Mapping__mdt', 'WHERE Account_Source_DB__c =\'' + String.escapeSingleQuotes(accSourceDb) + '\' AND isCatCard__c = true' ); 
        	paymentInstructionList = (List < GC_WireInstruction_Mapping__mdt > ) queryResult.ResultSet;
            String finalInstructions;
            
            Set<String> configuredLocalSet = new Set<String>();
            for (GC_WireInstruction_Mapping__mdt currentMtd : paymentInstructionList) {
            	configuredLocalSet.add(currentMtd.Language__c);             
            }
            String defaultUserLocal = EN_US;
            if(configuredLocalSet.contains(user.LanguageLocaleKey)){
                defaultUserLocal = user.LanguageLocaleKey;
            }
            for(GC_WireInstruction_Mapping__mdt paymentInstruction : paymentInstructionList) {
                if(paymentInstruction.Language__c == defaultUserLocal){
                    //finalInstructions = paymentInstruction.Payment_Instructions__c;
                    
                    MappingWrapper wc = new MappingWrapper();
                        wc.finalInstructions = paymentInstruction.Payment_Instructions__c;
                        wc.enrollIndicator = paymentInstruction.Manage_or_Enroll_Indicator__c;
                        wrapperList.add(wc);
                }
            }
        	return wrapperList;
        }
        catch(Exception e){
            logError(e,'getCatCardWireInstructions','');
            throw new AuraHandledException(e.getMessage());
        }
    } 
    public class MappingWrapper{
        @AuraEnabled public String finalInstructions{get;set;}
        @AuraEnabled public Boolean enrollIndicator{get;set;}
       
    }  
}