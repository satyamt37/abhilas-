/*****************************************************************
* Created Date : Sep 20, 2018 
* Created By :  
* Class Name : TA_Cls_Web_SelectedQuoteEmail
 
* Version : v1.0
* Description :   
******************************************************************/
 
public with sharing class TA_Cls_Web_SelectedQuoteEmail{
   
    //WRAPPER CLASS TO HANDLE INCOMING REQUEST FROM Web APP
    public class WebMailRequest{
        public String oppId; 
        public String[] supertrmpIds;  
        public String customerEmail;
        public Boolean sendEmail;
    }
        
    /************************************************************
    * Name             : sendMail
    * Description      : Http Post rest method.
    *                    Updates the opportunity with the email address 
    *                    and sendEmail checkbox which triggers a worklofw
    *                    to send email to the users.         
    * Input Parameters : MailRequest  
    * Return           : Response
    ************************************************************/
  
    public static List<Response> sendMail(List<WebMailRequest> req){
                 
                 
        Response resp = new Response();
        List<Response> res = new List<Response>();
        WebMailRequest usrRequest = req[0];
        System.debug('==input from web app=='+usrRequest);      
        Opportunity opp = new Opportunity(Id = usrRequest.oppId);
        opp.Contact_Primary_Email__c = usrRequest.customerEmail;        
        opp.Send_Final_Quote_Email__c = usrRequest.sendEmail;
              
        
              
        if(usrRequest.supertrmpIds != null){
            List<IST__SuperTRUMP_Pricing_Quote__c> qplist = new List<IST__SuperTRUMP_Pricing_Quote__c>();    
            qplist  = [SELECT Id, Opportunity__r.Name, Send_Email__c FROM IST__SuperTRUMP_Pricing_Quote__c WHERE ID IN :usrRequest.supertrmpIds WITH SECURITY_ENFORCED ORDER BY IST__Term__c DESC];
            if(!qplist.isEmpty()){
                for(IST__SuperTRUMP_Pricing_Quote__c suptrmp: qplist){
                    suptrmp.Selected_Email_Quote__c = true;
                } 
                Database.update(qplist, false, System.AccessLevel.USER_MODE);
            }
        }
        
        Database.UpsertResult svr = Database.upsert(opp,false);
       
       //Database.saveresult svr = Database.update(opp,true );
       if(svr.isSuccess()){    //updation of opportunity is a success
         resp.success = true;
         resp.message = 'Email sent successfully';
      
         //return resp;  
       }
       else{                   //unable to update opportunity 
          resp.success = false;
          String msg;
          for(Database.error err : svr.getErrors()){
          msg += err.getMessage(); 
          System.debug('****error msg:'+msg);
          }
          resp.message = 'Unable to send email.Error :'+msg; 
          //return resp;
       }
           res.add(resp);
           return res;
   }
   
   //WRAPPER CLASS TO HANDLE THE RESPONSE TO MOBILE APPLICATION
    public class Response{
        public Boolean success;
        public String message;    
    }
}