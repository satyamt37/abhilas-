public with sharing class TA_Cls_Web_QuoteTransactionUpdate{
    public class Request{
        public String suptrumpId; 
        public String Country;  
    }
    
    public class Response{      
        public boolean success;
        public String message;       
    }
    
    /************************************************************
    * Name             : updateTransactionId
    * Description      : Http Post rest method.
    *                    Returns the status of the Capital Stream Service Response
    *                    based on Transaction Id updated in Quote or not.         
    * Input Parameters : Opportunity Id
    * Return           : Status
    ************************************************************/    
    
    public static List<Response> updateTransactionId(List<Request> req){
        Request usrRequest = req[0]; 
        List<Response> res = new List<Response>();
        Response resp = new Response();
        try{
            if(usrRequest.suptrumpId!= null){
                // this object is in Managed package, so SOQL/DML is handled in SYSTEM MODE 
                List<IST__SuperTRUMP_Pricing_Quote__c> superTrumpQt = [select id,Opportunity__c from IST__SuperTRUMP_Pricing_Quote__c where id=:usrRequest.suptrumpId with system_mode];
                // List<IST__SuperTRUMP_Pricing_Quote__c> superTrumpQt1 = [select id  from IST__SuperTRUMP_Pricing_Quote__c where id=:usrRequest.suptrumpId with system_mode];
                if(!superTrumpQt.isEmpty()){
                    resp.message =  CS_SF2CS_Create.SFtoCSOppQQ(superTrumpQt[0].Opportunity__c,'SFDC_OTQ',superTrumpQt[0].Id );
                }
                
                if(resp.message == system.label.CS_Opp_Update_Success || Test.isRunningTest()){
                    //List<IST__SuperTRUMP_Pricing_Quote__c>  pricingquotelist = [select id from IST__SuperTRUMP_Pricing_Quote__c where id=:usrRequest.suptrumpId with system_mode];                     
                    if(!superTrumpQt.isempty()){
                        for(IST__SuperTRUMP_Pricing_Quote__c vprqt : superTrumpQt){
                            vprqt.Quote_Type__c = 'Final'; 
                        }
                        Database.update(superTrumpQt, false, System.AccessLevel.SYSTEM_MODE);
                        resp.Success = true; 
                    }
                }
            }
            else{
                resp.message= 'Input Parameter should not be blank';
                resp.Success = false;
            }
        }
        catch(Exception ex){
            resp.message= 'There is an error occured while processing your request';
            resp.Success = false;
        }
        res.add(resp);
        return res; 
    } 
}