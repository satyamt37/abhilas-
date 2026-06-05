Public with sharing class GC_CVA_DiscountController {
    
    @AuraEnabled(cacheable=true)
	public static List<CVA_Quote_Catalog__c> getNewStatusCVADiscount(String model,string modelstatus){
        string searchmodel = model;
        string status = modelstatus; 
        Date currentDate=system.today();
        
        system.debug(currentDate);
		List<CVA_Quote_Catalog__c> newdiscountList = new List<CVA_Quote_Catalog__c> ();
   		 try {
             	if(status=='New')
                {
                    currentDate=date.today();
                    newdiscountList = [SELECT downloaded__C, Program_Code__C , Machine_Status__c, Model__C, Discount_Amount__c FROM CVA_Quote_Catalog__c 
                           				WHERE recordType.name = 'CVA Catalog Discounts Record Type' AND Model__C Like:searchmodel AND Effective_Date__c < TODAY AND Expiration_Date__c >=TODAY AND Machine_Status__c='New'];
                                      
        
                }
             	else
                {
                   newdiscountList = [SELECT downloaded__C, Program_Code__C ,Machine_Status__c, Discount_Amount__c FROM CVA_Quote_Catalog__c 
                                      WHERE recordType.name = 'CVA Catalog Discounts Record Type' AND Model__C Like:searchmodel AND Effective_Date__c < TODAY AND Expiration_Date__c >=TODAY AND Machine_Status__c='Not New'];
        
                }
         
         	} catch (Exception e) {
        		throw new AuraHandledException(e.getMessage());
    		}
    	return newdiscountList;
 	} 
}