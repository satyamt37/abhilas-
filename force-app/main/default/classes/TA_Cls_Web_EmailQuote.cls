/*****************************************************************
* Created Date : Sep 4, 2015 
* Created By : Infosys Limited
* Class Name : TA_Cls_Web_EmailQuote
 
* Version : v1.0
* Description : This class is used to handle the rest API Requests from
*               Financial Web App to send email to the users via 
*               workflow. 
******************************************************************/
 
public with sharing class TA_Cls_Web_EmailQuote{
   
   //WRAPPER CLASS TO HANDLE INCOMING REQUEST FROM Web APP
    public class WebMailRequest{
       public String oppId;
       public String customerEmail;
       public String dealerEmail;
       public String email1;
       public String email2;
       public String email3;
       public String notes;
       public Boolean sendEmail;  
       public String quoteLanguage;  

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
    //@InvocableMethod
    public static List<Response> sendMail(List<WebMailRequest> req){
        
        Map<String,String> languagesMap = new Map<String,String>();
        languagesMap.put('RU','ru');
        languagesMap.put('US','en_US');
        languagesMap.put('AU','en_US');
        languagesMap.put('PE','es');
        languagesMap.put('CA','en_US');
        languagesMap.put('JP','ja');
        languagesMap.put('AE','en_US');
        languagesMap.put('OM','en_US');
        languagesMap.put('IE','en_US');
        languagesMap.put('GB','en_US');
                 
        Response resp = new Response();
        List<Response> res = new List<Response>();
        WebMailRequest usrRequest = req[0];
        System.debug('==input from web app=='+usrRequest); 
        // Removing line below as it doesn't pull records on the Opportunity
        // Opportunity opp = new Opportunity(Id = usrRequest.oppId);
        Opportunity opp = [select id, name, Account.Account_Country__c from Opportunity where id = : usrRequest.oppId];
        system.debug('Opp Name ' + opp.Name);
        system.debug('Opp Acc ' + opp.Account);
        opp.Contact_Primary_Email__c = usrRequest.customerEmail;
        opp.Dealer_Email__c = usrRequest.dealerEmail;
        opp.Additional_Email1__c = usrRequest.email1;
        opp.Additional_Email2__c = usrRequest.email2;
        opp.Additional_Email3__c = usrRequest.email3;
        opp.Send_Email__c = usrRequest.sendEmail;
        languagesMap.get(opp.Account.Account_Country__c);
       
       if(usrRequest.quoteLanguage == null)
       {
           String lang = languagesMap.get(opp.Account.Account_Country__c);
           system.debug('lang value' + lang);
           if(lang == null) 
               opp.Quote_Letter_Language__c= 'en_US';
           else
               opp.Quote_Letter_Language__c=lang ;
       }
       else
       {
           // India quoteLanguage will come into app as en_US from quote setting
           // India needs to be set to null to format INR currency correctly
           String lang = languagesMap.get(opp.Account.Account_Country__c);
           if (opp.Account.Account_Country__c == 'IN') {
               opp.Quote_Letter_Language__c = '';
           }
           else {
            opp.Quote_Letter_Language__c= usrRequest.quoteLanguage;
           }
       }
       
       Database.UpsertResult svr = Database.upsert(opp,false);
       
       //Database.saveresult svr = Database.update(opp,true );
       if(svr.isSuccess()){    //updation of opportunity is a success
         resp.success = true;
         resp.message = System.Label.MQA_Email_Success;
      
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
    
    
    public static List<Response> sendMailEDocs(List<WebMailRequest> req){
        
        Map<String,String> languagesMap = new Map<String,String>();
        languagesMap.put('RU','ru');
        languagesMap.put('US','en_US');
        languagesMap.put('AU','en_US');
        languagesMap.put('PE','es');
        languagesMap.put('CA','en_US');
        languagesMap.put('JP','ja');
        languagesMap.put('AE','en_US');
        languagesMap.put('OM','en_US');
        languagesMap.put('IE','en_US');
        languagesMap.put('GB','en_US');
                 
        Response resp = new Response();
        List<Response> res = new List<Response>();
        WebMailRequest usrRequest = req[0];
        System.debug('==input from web app=='+usrRequest); 
        // Removing line below as it doesn't pull records on the Opportunity
        Opportunity opp = [select id, name, Account.Account_Country__c from Opportunity where id = : usrRequest.oppId ];
        system.debug('Opp Acc ' + opp.Account);
        languagesMap.get(opp.Account.Account_Country__c);
        sendemailWrapper w = new sendemailWrapper();
       if(usrRequest.quoteLanguage == null)
       {
           String lang = languagesMap.get(opp.Account.Account_Country__c);
           system.debug('lang value' + lang);
           if(lang == null) 
               opp.Quote_Letter_Language__c= 'en_US';
           else
               opp.Quote_Letter_Language__c=lang ;
       }
       else
       {
            opp.Quote_Letter_Language__c= usrRequest.quoteLanguage;
       }
        w.PrimaryEmail =  usrRequest.customerEmail;
        w.DealerEmail= usrRequest.dealerEmail;
        w.AdditionalEmail1= usrRequest.email1;
        w.AdditionalEmail2= usrRequest.email2;
        w.AdditionalEmail3= usrRequest.email3;
        w.quoteLanguage= opp.Quote_Letter_Language__c;
        
        opp.Contact_Primary_Email__c = usrRequest.customerEmail;
        opp.Dealer_Email__c = usrRequest.dealerEmail;
        opp.Additional_Email1__c = usrRequest.email1;
        opp.Additional_Email2__c = usrRequest.email2;
        opp.Additional_Email3__c = usrRequest.email3;
        opp.Send_Email__c = usrRequest.sendEmail;

        TA_MQA_SendQuoteEmailHandler.EmailSendResponse emailResponse = TA_MQA_SendQuoteEmailHandler.SendEmail(opp,w);   
         resp.success = emailResponse.success;
         resp.message = emailResponse.message;
        
       Database.UpsertResult svr = Database.upsert(opp,false);
       if(svr.isSuccess()){    //updation of opportunity is a success
         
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
    
    public class sendemailWrapper
    {
        public String PrimaryEmail;
        public String DealerEmail;
        public String AdditionalEmail1;
        public String AdditionalEmail2;
        public String AdditionalEmail3;
        public String quoteLanguage;         
        
    }
}