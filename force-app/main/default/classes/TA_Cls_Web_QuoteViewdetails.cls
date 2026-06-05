public with sharing class TA_Cls_Web_QuoteViewdetails{
   
     // Call the new URL /services/data/v40.0/actions/custom/apex/TA_Cls_Web_QuoteViewdetails
    
    public class Request{
        public String oppId;       
    }
    
    public class Response{
        @AuraEnabled
        public List<IST__SuperTRUMP_Pricing_Quote__c> pricingQuotesdetails; 
        @AuraEnabled
        public boolean success;
		@AuraEnabled
        public String message;
    }
    
    /************************************************************
    * Name             : View Super Trump Pricing details
    * Description      : Http Post rest method.
    *                    Returns the status of the Capital Stream Service Response
    *                    based on Transaction Id updated in Quote or not.         
    * Input Parameters : Opportunity Id
    * Return           : Status
    ************************************************************/    
    
    public static List<Response> updateTransactionId(List<Request> req){
        Request usrRequest = req[0];   
        //system.debug('usrRequest@@'+usrRequest);
        List<Response> res = new List<Response>();
        Response resp = new Response();
        try{
            if(usrRequest.oppId != null){               
                    List<IST__SuperTRUMP_Pricing_Quote__c>  pricingquotelist = [select id,IST__Term__c,IST__Payment__c,IST__FinanceType__c,Quote_Type__c from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: usrRequest.oppId WITH USER_MODE]; //US_71339 Added User Mode
                    
                    if(pricingquotelist.size()>0){
                        resp.pricingQuotesdetails = pricingquotelist;
                        resp.message = 'Retrieved Successfully';
                        resp.Success = true;
                    }
                    else{   
                        resp.pricingQuotesdetails = null;
                        resp.message= 'There are no Pricing Quotes';                        
                        resp.Success = false;
                    }                   
            }
            else{
                resp.message = 'Input Parameter should not be blank';
                resp.Success = false;
            }
        }
        catch(Exception ex){
            resp.message = 'There is an error occured while processing your request';
            resp.Success = false;
        }
        res.add(resp);
        return res; 
    } 
    
}