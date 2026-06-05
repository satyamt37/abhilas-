public with sharing class GC_CA_PrepaidAccCButtonController {
    
    @AuraEnabled
    public static string validatePrepaidAccount(string accountId){
        // added with user_mode SV: 51643
        try{
            accountId = string.escapeSingleQuotes(accountId);
            List<Account> lstAccounts = [select id,Name,Effective_Start_Date__c,CurrencyIsoCode,Prepaid_Credit_Amount__c,Prepaid_Currency__c,Program_Name__c,Cat_Prepaid_Credit_Number__c,Email_to_send_Certificate__c,Dealer_Name__c,VAN__c,PAN__c,Account_AR_Country__c,TYSYS_Callout__c,Account_Status__c,Credit_Expiration_Date__c 
            from Account where id =:accountId WITH USER_MODE];
            string responseString = '';

            if(!lstAccounts.isEmpty()){
                if(lstAccounts[0].VAN__c != null){
                    responseString = Label.GC_CA_VAN_Exist;    
                } 
                else{
                    responseString =  Label.GC_CA_PrepaidButton; 
                }
            }
            return responseString;

        }catch(exception ex){
            throw new AuraHandledException('error occured');
        }
		
    }
    
	@AuraEnabled
    public static string callPrepaidAccount(string accountId){
        try{
            accountId = string.escapeSingleQuotes(accountId);
            string responseString = '';
            // added with user_mode SV: 51643
            List<Account> lstAccounts = [select id,Name,Effective_Start_Date__c,CurrencyIsoCode,Prepaid_Credit_Amount__c,Prepaid_Currency__c,Program_Name__c,Cat_Prepaid_Credit_Number__c,Email_to_send_Certificate__c,Dealer_Name__c,VAN__c,PAN__c,Account_AR_Country__c,TYSYS_Callout__c,Account_Status__c,Credit_Expiration_Date__c,Phone_Number__c  
                                                 from Account where id =:accountId WITH USER_MODE];
            
            if(!lstAccounts.isEmpty()){
                if(lstAccounts[0].VAN__c != null){
                    responseString = Label.GC_CA_VAN_Exist;    
                } 
                else{
             
                      if(lstAccounts[0].TYSYS_Callout__c == false){
                          //system.debug('Line Nuo.43-->'+lstAccounts);
                        String payload =  GC_CA_Web_PrepaidAccountcontroller.getAccounts(lstAccounts);
                          //system.debug('Line Nuo.46-->'+payload);
                        HttpRequest request = new HttpRequest();
                        HttpResponse response = new HttpResponse();
                        Http http= new Http();              
                        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
                        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
                        String addUri = GP_Properties__c.getInstance('GC_CA_Web_Requestvirtualacctnbrbycard').long_value__c;
                        String endpoint = namedCred + addEnv + addUri;
                        request.setEndpoint(endpoint);
                        request.setmethod('POST');
                        request.setTimeout(120000);
                        
                        request.setBody(payload);
                        try {
                            if(!Test.isRunningTest()){
                                response = http.send(request);
                            }
                           // responseString = response.toString();
                              
                            if(response.getStatusCode() == 200 ){
                                List<Account> updateAccList = new List<Account>();
                                Account accUpdate = new Account();
                                accUpdate.TYSYS_Callout__c = true;
                                accUpdate.id = lstAccounts[0].id;
                                updateAccList.add(accUpdate);
                                SObjectAccessDecision updateAccDetail = Security.stripInaccessible(
                                AccessType.UPDATABLE,
                                updateAccList
                                );
                                update updateAccDetail.getRecords();
                                // update accUpdate;    
                            } 
                            responseString = Label.GC_CA_PrepaidButton; 
                            
                        } catch(System.CalloutException e) {
                            responseString = response.toString();
                        }
                    }
                    else{
                        responseString =  Label.GC_CA_PrepaidButton; 
                    }
                }
            }
        
            return responseString;
        }
        catch(exception ex){
            throw new AuraHandledException('error occured');
        }
       
    }
}