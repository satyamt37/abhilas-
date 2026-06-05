public with sharing class TA_Cls_Web_getTemplates {  
   
  public static List<Response> getTemplatesDetails(List<Request> req) { 
    List<Response> r = new List<Response>();   
    Id dealerAccountId;
    List<TA_QuoteTemplate__c> quoteTemplateList = new List<TA_QuoteTemplate__c>();
    Set<Id> quoteTemplateIdList = new Set<Id>();       
    TA_QuoteTemplate__c quoteTemplateDetail;
    //List<IST__SuperTRUMP_Pricing_Quote__c>quoteTemplatePricingList   = new List<IST__SuperTRUMP_Pricing_Quote__c>();        
    List<TA_QuoteTemplate__c> qtemplateList = new List<TA_QuoteTemplate__c>();        
    Response resp =  new Response();
    try{ 
    If(CP_Utility.isDealerPortalUser()){                                  
        dealerAccountId  = TA_Cls_GenericUtility.getDealerParentAccount();     
        quoteTemplateList = [SELECT Id,Name,Description__c,Expiration_Date__c,(SELECT Id,Model__c,Product__c,Product__r.Name,Quantity__c,
                            Sale_Price__c,Description__c from TemplateProducts__r) from TA_QuoteTemplate__c 
                            WHERE Dealer_Account__c =: dealerAccountId and Expiration_Date__c > TODAY];
      }else{  
           quoteTemplateList = null;
      }

      if(quoteTemplateList != null){
      resp.templateList = new List<TA_Quotes__c>();
       for(TA_QuoteTemplate__c qt :quoteTemplateList) {
         TA_Quotes__c qtl = new TA_Quotes__c(); 
         qtl.templateId__c = qt.Id;
         qtl.QuoteName__c = qt.Name;
         qtl.Description__c = qt.Description__c;
         qtl.Products__c = '';
         for(TA_TemplateProduct__c tp : qt.TemplateProducts__r){              
           if(tp.Product__r.Name == 'Other Product')
             qtl.Products__c += tp.Description__c+ ',' ;
           else            
             qtl.Products__c += tp.Product__r.Name+ ',' ;  
         }
         qtl.Products__c = qtl.Products__c.substring(0,qtl.Products__c.lastIndexOf(',')-1); 
         resp.templateList.add(qtl);
       }     
        resp.success = true;
        resp.message = 'Template retreived successfully';
      }
      else{
        resp.success = true;
        resp.message = 'No Templates for the dealer';
      }   
    }
    catch(Exception e){
      resp.success = false;
      resp.message = e.getMessage();
    } 
    r.add(resp);  
    return r;     
    }
  
  //WRAPPER CLASS TO HANDLE RESPONSE
  public class Response{
    public boolean success;
    public String message;
    public List<TA_Quotes__c> templateList;
  } 
  
   //WRAPPER CLASS TO HANDLE REQUEST
   public class Request{
     public String description;
  }         
}