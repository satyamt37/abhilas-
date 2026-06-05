public class GC_CA_Web_VANAccountController {
    public static String getAccounts(List<Account> scopeList)
    {
        Map<Id, Account> accountsMap = new Map<Id, Account>();
        String accountName;
        String country;
        
        Map<String,string> accountcountryMap = new Map<String,String>();
        
        for(Account acc:scopeList)
        {
            if(!accountsMap.containsKey(acc.id)){
                accountsMap.put(acc.id, acc);
                accountcountryMap.put(acc.id,acc.Account_AR_Country__c);
            }
        }
        Map<String,TA_Country__c> countrycodeTAcountryMap = new Map<String,TA_Country__c>();
        
        for(TA_Country__c tc: [Select Country_Code__c,ProcessingModel__c,Processing_Id__c,FinanceId__c from TA_Country__c where Country_Code__c=:accountcountryMap.values()]){
            countrycodeTAcountryMap.put(tc.Country_Code__c,tc);   
        }
        System.debug('countrycodeTAcountryMap@@'+countrycodeTAcountryMap);
        
        String timVal = '' + DateTime.now().getTime();
        
        JSONGenerator gen = JSON.createGenerator(true);        
        gen.writeStartObject();        
        
        gen.writeObjectField('transactionId', timVal);
        gen.writeFieldName('Accounts');
        gen.writeStartArray();
        
        for(Account acc: accountsMap.values()){ 
            accountname = acc.name;
            country = acc.Account_AR_Country__c;
            gen.writeStartObject();       
            gen.writeObjectField('AccountId',acc.Id);
            if(acc.Credit_Expiration_Date__c == null){
                gen.writeNullField('settlementDate');
            }
            else{
                gen.writeObjectField('settlementDate',formatDate(System.today().addDays(2)));/* (Date should be formatted as YYYY-MM-DD) */
            }
            
            if (countrycodeTAcountryMap.containsKey(country)){
                if(countrycodeTAcountryMap.get(country).FinanceId__c == null){
                    gen.writeNullField('financeId');
                }
                else{
                    gen.writeObjectField('financeId', countrycodeTAcountryMap.get(country).FinanceId__c);
                }
            }
            if(acc.Account_Status__c == null){
                gen.writeNullField('statusType');
            }
            else{
                gen.writeObjectField('statusType','CANCELLED');
            }
            
            if(acc.Credit_Expiration_Date__c == null){
                gen.writeNullField('expirationDate');
            }
            else{
                gen.writeObjectField('expirationDate',formatDate(System.today().addDays(1)));/*acc.Credit_Expiration_Date__c (Date should be formatted as YYYY-MM-DD)*/
            }
            if(acc.VAN__c == null){
                gen.writeNullField('virtualAccountNumber');
            }
            else
            {
                gen.writeObjectField('virtualAccountNumber',acc.VAN__c);
            }
          gen.writeEndObject();  
        }      
        gen.writeEndArray();
        gen.writeEndObject();
        
        
        return gen.getAsString();
    }
    
    public static string formatDate(Date input){
        return DateTime.newInstance(input.year(), input.month(), input.day()).format('yyyy-MM-dd');
    }
}