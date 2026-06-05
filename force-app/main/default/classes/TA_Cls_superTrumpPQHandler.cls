/*****************************************************************
* Created Date : Feb 24, 2015 
* Created By   : Infosys Limited
* Class Name   : TA_Cls_superTrumpPQHandler
* Version      : v1.0
* Description  : Utility class to handle super trump related webservice methods
*******************************************************************/
    public with sharing class TA_Cls_superTrumpPQHandler{
  
    /************************************************************
    * Name             : insertPrmAtchmnt
    * Description      : Method to save transaction state as an 
                        attachment for each pricing quote record
                        being saved into the system.
    * Input Parameters : List<TA_Cls_REST_QuoteManage.QuoteResults>,
                         Map<Id,IST__SuperTRUMP_Pricing_Quote__c>
    * Return           : NA
    ************************************************************/
     /*public static void insertPrmAtchmnt(List<TA_Cls_REST_QuoteManage.QuoteResults> rslts,List<Id> quotesList){  
      List<Attachment> listAtt = new List<Attachment>();  
      Integer j=0;
      for(TA_Cls_REST_QuoteManage.QuoteResults r: rslts){        
       for(Integer i=0;i<quotesList.size();i++){
       if(j<=i){
       Attachment a = new Attachment();
       a.Name = 'Quote.prm';
       a.Body = Encodingutil.Base64Decode(r.NewTransactionState);
       system.debug(a+'@@@@@@@@@@@@@@@@@@@'+quotesList[j]);       
       a.ParentId = quotesList[j];
       system.debug('came 1');       
       
       a.ContentType = 'prm';
       system.debug(a+'@@@@@@@@@@@@@@@@@@@'+quotesList[j]);       
       listAtt.add(a);
       System.debug('==='+r.QuoteType);
       j++; 
       break;
       }
       }
      }
              system.debug('came 2');       
       insert listAtt;
     }*/
     
     
     /************************************************************
    * Name             : insertPrmAtchmnt
    * Description      : Method to save transaction state as an 
                        attachment for each pricing quote record
                        being saved into the system.
    * Input Parameters : List<TA_Cls_REST_QuoteManage.QuoteResults>,
                         Map<Id,IST__SuperTRUMP_Pricing_Quote__c>
    * Return           : NA
    ************************************************************/
     public static void insertPrmAtchmntWeb(List<TA_QuoteDetails__c> rslts,List<Id> quotesList){  
      List<Attachment> listAtt = new List<Attachment>();  
      Integer j=0;
      for(TA_QuoteDetails__c r: rslts){        
       for(Integer i=0;i<quotesList.size();i++){
       if(j<=i){
       system.debug('################$$$$$$$$$$$$$$$$'+r.NewTransactionState__c);
       Attachment a = new Attachment();
       a.Name = 'Quote.prm';
       a.Body = Encodingutil.Base64Decode(r.NewTransactionState__c);
       a.ParentId = quotesList[j];
       a.ContentType = 'prm';
       listAtt.add(a);
       System.debug('==='+r.QuoteType__c);
       j++; 
       break;
       }
       }
      }
       
       //insert listAtt;
       Database.insert(listAtt, false, System.AccessLevel.USER_MODE);
     }
    /************************************************************
    * Name             : updateQuotes
    * Description      : Method to call out the superTrump updateQuotes
    *                    webservice method.         
    * Input Parameters : String
    * Return           : String
    ************************************************************/  
    @Future(Callout = true)
     public static void updateQuotes(String oppId){
         Map<Id,IST__SuperTRUMP_Pricing_Quote__c>  pqTemp = new Map<Id,IST__SuperTRUMP_Pricing_Quote__c>
                                                   ([SELECT Id,Name,LastModifiedDate,IST__Template__c from IST__SuperTRUMP_Pricing_Quote__c 
                                                    WHERE Opportunity__c =:oppId WITH SECURITY_ENFORCED]);                                           
        //GENERATE UPDATE QUOTES XML FOR PRICING QUOTE DATA                                             
        String xmlTmp =  TA_Cls_superTrumpPQHandler.updateQuotesXML(pqTemp);        
        //CALL SUPERTRUMP TO UPDATE PRICING QUOTES IN SALESFORCE
        system.debug('################'+xmlTmp );
        String xmlResp = IST.SuperTRUMPWebServices.updateQuotes(xmlTmp,true);  
        system.debug('##############'+xmlResp);      
        //return xmlResp;
     }     
     
    /************************************************************
    * Name             : updateQuotesXML
    * Description      : Utility method to generate updateQuotes XML.         
    * Input Parameters : Map<Id,IST__SuperTRUMP_Pricing_Quote__c> 
    * Return           : String
    ************************************************************/         
      public static String updateQuotesXML(Map<Id,IST__SuperTRUMP_Pricing_Quote__c> mpPQData){
     Map<String,Attachment> mapAtchmnts = new Map<String,Attachment>();
     for(Attachment a : [SELECT Id,Name,Body,ParentId from Attachment where ParentId IN : mpPQData.keyset() WITH SECURITY_ENFORCED]){
       if(a <> null)
          mapAtchmnts.put(a.ParentId,a); 
     }
       Xmlstreamwriter xmlW = new Xmlstreamwriter();
         xmlW.writeStartDocument('utf-8','1.0'); 
         xmlW.writeStartElement(null,'Quotes', null);
         for(Id pqId: mapAtchmnts.keyset()){
             xmlW.writeStartElement(null,'Quote', null);    //QUOTE STARTS
               xmlW.writeStartElement(null,'RecordID', null);
               xmlW.writeCharacters(pqId);
               xmlW.writeEndElement();
               xmlW.writeStartElement(null,'QuoteBlob', null);
               xmlW.writeCharacters(EncodingUtil.base64Encode(mapAtchmnts.get(pqId).Body));
               xmlW.writeEndElement();
               xmlW.writeStartElement(null,'LastModified', null);
               xmlW.writeCharacters(String.valueof(mpPQData.get(pqId).get('LastModifiedDate')));
               xmlW.writeEndElement();
             xmlW.writeEndElement();                        //QUOTE ENDS 
         } 
         xmlW.writeEndElement();                         //QUOTES ENDS         
         xmlW.writeEndDocument();                     //DOCUMENT ENDS
         String xmlStringxmlRes = xmlW.getXmlString();     
         xmlW.close();     
      return xmlStringxmlRes;  
    }
  }