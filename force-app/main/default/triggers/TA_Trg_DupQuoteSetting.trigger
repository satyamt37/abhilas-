/*****************************************************************
  * Created Date : Nov 20, 2014 
  * Created By : Infosys Limited
  * Trigger Name : TA_Trg_DupQuoteSetting 
  * Version    : v1.0
  * Description : Trigger to prevent creation of duplicate quote settings 
  *               record for a country in the system.    
  ******************************************************************/
  
  trigger TA_Trg_DupQuoteSetting on TA_QuoteSetting__c (before insert){ 
   SET<String> newUniqueRefs = new SET<String>(); 
   SET<String> exstngUniqueRefs = new SET<String>();
    
  for(TA_QuoteSetting__c qts: trigger.new){
   newUniqueRefs.add(qts.Quote_Settings_Unique__c);    
  }
  
  for(TA_QuoteSetting__c qts:[SELECT Id,Quote_Settings_Unique__c from TA_QuoteSetting__c WHERE Quote_Settings_Unique__c = :newUniqueRefs]){
   exstngUniqueRefs.add(qts.Quote_Settings_Unique__c);
  }
  
  if(!exstngUniqueRefs.isEmpty()){
   for(TA_QuoteSetting__c qts: trigger.new){
    if(exstngUniqueRefs.contains(qts.Quote_Settings_Unique__c)) 
     qts.addError('There is a similar quote settings record present for the country.'); 
    }  
  }
  }