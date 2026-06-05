public class GC_CA_Web_PrepaidAccountcontroller {
    
   
    public static String getAccounts(List<Account> scopeList)
    {
        Map<Id, Account> accountsMap = new Map<Id, Account>();
        String accountName;
        String country;
        String dealername;
        String programname;
        String Email;
        Map<String,string> accountcountryMap = new Map<String,String>();
        
        for(Account acc:scopeList)
        {
            if(!accountsMap.containsKey(acc.id)){
                accountsMap.put(acc.id, acc);
                accountcountryMap.put(acc.id,acc.Account_AR_Country__c);
            }
        }
        Map<String,TA_Country__c> countrycodeTAcountryMap = new Map<String,TA_Country__c>();
        
        for(TA_Country__c tc: [Select Country_Code__c,ProcessingModel__c,Processing_Id__c,FinanceId__c from TA_Country__c where Country_Code__c=:accountcountryMap.values() WITH USER_MODE]){
        	countrycodeTAcountryMap.put(tc.Country_Code__c,tc);   
        }
        //System.debug('countrycodeTAcountryMap@@'+countrycodeTAcountryMap);
		         
        String timVal = '' + DateTime.now().getTime();
        
        JSONGenerator gen = JSON.createGenerator(true);        
        gen.writeStartObject();        
     
        gen.writeObjectField('transactionId', timVal);
        gen.writeFieldName('Accounts');
        gen.writeStartArray();
        
        for(Account acc: accountsMap.values()){
            accountname = acc.name;
            country = acc.Account_AR_Country__c;
            dealername = acc.Dealer_Name__c;
            programname= acc.Program_Name__c;
            Email=acc.Email_to_send_Certificate__c;                
            gen.writeStartObject();       
            gen.writeObjectField('AccountId',acc.Id);
            if(acc.Credit_Expiration_Date__c == null){
                gen.writeNullField('effectiveEndDate');
            }
            else{
                gen.writeObjectField('effectiveEndDate',acc.Credit_Expiration_Date__c); 
            }
            
            if(acc.Account_Status__c == null){
                gen.writeNullField('statusType');
            }
            else{
                gen.writeObjectField('statusType',acc.Account_Status__c);
               }
           
            gen.writeFieldName('allowedAuthorizationLimits');
            gen.writeStartObject();       
            gen.writeObjectField('authorizationAmountIndicator','false');
            gen.writeEndObject();
            
            if(acc.Credit_Expiration_Date__c == null){
                gen.writeNullField('settlementDate');
            }
            else{
                gen.writeObjectField('settlementDate',formatDate(acc.Credit_Expiration_Date__c.addDays(2)));/* (Date should be formatted as YYYY-MM-DD) */
            }
                                
            if (countrycodeTAcountryMap.containsKey(country)){
                if(countrycodeTAcountryMap.get(country).ProcessingModel__c == null){
                    gen.writeNullField('processingModel');
                }
                else{
                    gen.writeObjectField('processingModel', countrycodeTAcountryMap.get(country).ProcessingModel__c);
                }
            } 
            
            // system.debug('accountname@@@ ' + accountname);
            // system.debug('accountname length@@@ ' + accountname.length());
            
            // system.debug('Email@@@ ' + Email);
            // system.debug('Email length@@@ ' + Email.length());
            
            if(accountname != null && accountname.length() > 16){
                accountName = acc.Name.subString(0,16);
            }
          
            gen.writeObjectField('customerName',accountName);
            
            if (countrycodeTAcountryMap.containsKey(country)){
                if(countrycodeTAcountryMap.get(country).Processing_Id__c == null){
                    gen.writeNullField('processingId');
                }
                else{
                    gen.writeObjectField('processingId', countrycodeTAcountryMap.get(country).Processing_Id__c);
                }
            }
            
            
            if(acc.Effective_Start_Date__c == null){
                gen.writeNullField('effectiveStartDate');
            }
            else{
                gen.writeObjectField('effectiveStartDate',formatDate(acc.Effective_Start_Date__c)); /* (Date should be formatted as YYYY-MM-DD)*/
                 }
          
            gen.writeFieldName('creditLimit');
            gen.writeStartObject();       
            gen.writeObjectField('currency',acc.CurrencyIsoCode);
            
            if(acc.Prepaid_Credit_Amount__c == null){
                gen.writeNullField('value');
            }
            else{
                gen.writeObjectField('value',string.valueof(acc.Prepaid_Credit_Amount__c.setScale(2)));
            }
            
            gen.writeEndObject();
            
            if (countrycodeTAcountryMap.containsKey(country)){
                if(countrycodeTAcountryMap.get(country).FinanceId__c == null){
                    gen.writeNullField('financeId');
                }
                else{
                    gen.writeObjectField('financeId', countrycodeTAcountryMap.get(country).FinanceId__c);
                }
            }
            
            
            if(acc.PAN__c == null){
                gen.writeNullField('cardNumber');
            }
            else{
                gen.writeObjectField('cardNumber',acc.PAN__c);
            }          
            gen.writeFieldName('allowedAuthorizationMethods');
            gen.writeStartObject(); 
            gen.writeObjectField('creditAdjustment','true');
            gen.writeObjectField('eCommerce','true');
            gen.writeObjectField('returnAuthorization','true');
            gen.writeObjectField('mailPhoneOrder','true');
            gen.writeObjectField('purchase','true');
            gen.writeObjectField('cash','true');
            gen.writeObjectField('debitAdjustment','true');
            gen.writeEndObject();
            
            if(acc.Credit_Expiration_Date__c == null){
                gen.writeNullField('expirationDate');
            }
            else{
                gen.writeObjectField('expirationDate',formatDate(acc.Credit_Expiration_Date__c));/*acc.Credit_Expiration_Date__c (Date should be formatted as YYYY-MM-DD)*/
            }
            
            gen.writeFieldName('userAttributes');
            
            gen.writeStartObject(); 
            /*if(acc.Cat_Prepaid_Credit_Number__c == null){
                gen.writeObjectField('attribute1','');
            }
            else{
            	gen.writeObjectField('attribute1',acc.Cat_Prepaid_Credit_Number__c);
            }*/
            
            if(acc.Phone_Number__c == null){
                gen.writeObjectField('attribute1','');
            }
            else{
            	gen.writeObjectField('attribute1',acc.Phone_Number__c);
            }
            
            if(dealername == null){
               gen.writeObjectField('attribute2',''); 
            }
            else if(dealername != null && dealername.length() > 16){
                dealername = acc.Dealer_Name__c.subString(0,16);
                gen.writeObjectField('attribute2',dealername);
            }else{
                gen.writeObjectField('attribute2',dealername);
            }
            
            if (acc.Email_to_send_Certificate__c == null){
                gen.writeObjectField('attribute3','');
            }
            else if (Email.length() > 25) {
                Email = acc.Email_to_send_Certificate__c.subString(0,25);
                gen.writeObjectField('attribute3',Email);
            }else{
                gen.writeObjectField('attribute3',Email);
            }
            if(programname == null){
                gen.writeObjectField('attribute4','');
            }
            else if(programname != null && programname.length() > 16){
                programname = acc.Program_Name__c.subString(0,16);
                gen.writeObjectField('attribute4',programname);
            }
            else{
                gen.writeObjectField('attribute4',programname);
            }
            
            gen.writeEndObject();
            
           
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