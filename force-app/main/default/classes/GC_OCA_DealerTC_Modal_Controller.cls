public with sharing class GC_OCA_DealerTC_Modal_Controller{

    // public static ID contentDocumentID;
     
     @AuraEnabled
     public static ContentVersion getDealerTermsUrl(Online_Credit_Application__c ocaRec, Boolean dealerTCViewed){
         try {
             
             list<sObject> sObj = AccessControllUtil.AccessCheck(ocaRec.ID);
             if(sObj == null || sObj.isEmpty() ){
                 return null;
             }
             Online_Credit_Application__c ocaData =  GC_OnlineCreditAppController.getOCAById(ocaRec.ID);            
 
             list<Terms_and_Agreement__c> termsAgreement = new list<Terms_and_Agreement__c>();
             string query = '';
             String queryConVersion = '';
             Id dealerId = ocaData.dealer_name__c;      
             query = 'SELECT Id, Account__c';
             query = query + ' FROM Terms_and_Agreement__c WHERE Account__c =:dealerId and is_active__c =true';     
             termsAgreement = GC_OCA_ApplicantInformation_SytemContext.executeDealerPilotQuery(query, dealerId);   
             
             if (termsAgreement.size() > 0) {   
                 List<ContentDocumentLink> conDocLink = new List<ContentDocumentLink>();
                 query = '';
                 List<ContentVersion> conVers = new List<ContentVersion>();
                 ID termId = termsAgreement[0].Id;            
                // query = 'SELECT Id, ContentDocumentId, LatestPublishedVersionId ';
                 query = 'SELECT Id, ContentDocumentId';
                 query = query + ' FROM ContentDocumentLink WHERE LinkedEntityId =:termId LIMIT 1';    
                // system.debug('query = ' + query);
                 conDocLink = GC_OCA_ApplicantInformation_SytemContext.executeContentDocument(query,termId); 
 
 
                // system.debug('conDocLink = ' + conDocLink);
                 
                 if (conDocLink.size() > 0) { 
                     ID contentDocumentID = conDocLink[0].ContentDocumentID;
                     //system.debug('contentDocumentID getDealerTermsUrl = ' + contentDocumentID);
                     ID condocId = conDocLink[0].ContentDocumentID;   
                     queryConVersion = 'SELECT Id, VersionDataUrl, ContentDocumentID from ContentVersion where ContentDocumentID =:condocId LIMIT 1';      
                     //system.debug('query = ConVersion = ' + queryConVersion);
                     conVers = GC_OCA_ApplicantInformation_SytemContext.executeContentVersion(queryConVersion,condocId);  
                     if (conVers.size() > 0 ) { 
                         //system.debug('conVers[0] = ' + conVers[0]);
						
                         if(dealerTCViewed){
                             Signed_Agreement__c sag = new Signed_Agreement__c();
                             if(Schema.sObjectType.Signed_Agreement__c.fields.name.isAccessible()) sag.name = 'Dealer Terms Viewed' ;
                             if(Schema.sObjectType.Signed_Agreement__c.fields.Online_Credit_Application__c.isAccessible()) sag.Online_Credit_Application__c =ocaRec.ID;
                             
                             if(Schema.sObjectType.Signed_Agreement__c.isCreateable()) {
                                 insert sag;
                                 //system.debug('::sag = '+ sag);
                             }                           
                             
                             ContentDocumentLink cdl = new ContentDocumentLink();
                             cdl.ContentDocumentId = conVers[0].ContentDocumentId;
                             cdl.LinkedEntityId = sag.Id;
                             cdl.ShareType = 'V';
                             // insert cdl;
                             GC_OCA_ApplicantInformation_SytemContext.executeDML(cdl, false,true,false);
                         }
 
                         return conVers[0];
                     }
                     else{
                         return null;
                     }
                     
                 }else{
                     return null;
                 }
             }
             else{
                 return null;
             }
             
         } catch (Exception e) {
             System.debug('Error in query: ' + e.getMessage());
             return null;
         }
     }    
     
     @AuraEnabled
     public static void createPdfNAttach(String ocaId){
 
         list<sObject> sObj = AccessControllUtil.AccessCheck(ocaId);
         if(sObj == null || sObj.isEmpty() ){
             return ;
         }
 
         Online_Credit_Application__c ocaRec =  GC_OnlineCreditAppController.getOCAById(ocaId);
 
         Signed_Agreement__c sag = new Signed_Agreement__c();
 
         if(Schema.sObjectType.Signed_Agreement__c.fields.name.isAccessible()) sag.name = 'Dealer Terms Accepted' ;
         if(Schema.sObjectType.Signed_Agreement__c.fields.Authorize_Application_Sharing__c.isAccessible()) sag.Authorize_Application_Sharing__c = ocaRec.Authorize_Application_Sharing__c;
         if(Schema.sObjectType.Signed_Agreement__c.fields.Dealer_T_Cs_Agreement__c.isAccessible()) sag.Dealer_T_Cs_Agreement__c = ocaRec.Dealer_T_Cs_Agreement__c;
         if(Schema.sObjectType.Signed_Agreement__c.fields.Signed_Name__c.isAccessible()) sag.Signed_Name__c = ocaRec.Dealer_T_Cs_Signature__c;
         if(Schema.sObjectType.Signed_Agreement__c.fields.Online_Credit_Application__c.isAccessible()) sag.Online_Credit_Application__c = ocaId;
         if(Schema.sObjectType.Online_Credit_Application__c.fields.Dealer_Sharing_Form_Submitted__c.isUpdateable()) {
   				 ocaRec.Dealer_Sharing_Form_Submitted__c = System.Today();
			}

       
         list<Online_Credit_Application_Owner__c> primeOwner = new list<Online_Credit_Application_Owner__c>();
         primeOwner = [select id, Signed__c, Online_Credit_Application__c 
                         from Online_Credit_Application_Owner__c 
                         where Online_Credit_Application__c =: OcAId and is_Primary__c = true WITH USER_MODE];
 
         if(primeOwner.size() > 0) {  
             //system.debug('@@@ primeOwner = ' + primeOwner[0]);
             if(Schema.sObjectType.Signed_Agreement__c.fields.OCA_Related_Party__c.isAccessible()) sag.OCA_Related_Party__c = primeOwner[0].Id;
         }
        // else{
         //    system.debug('@@@ primeOwner do not have= ' );
       //      if(Schema.sObjectType.Signed_Agreement__c.fields.Online_Credit_Application__c.isAccessible()) sag.Online_Credit_Application__c = OcAId;
        // }
 
         if(Schema.sObjectType.Signed_Agreement__c.isCreateable()) {
             insert sag;
             //system.debug('::sag::'+ sag);
         }   
 
       //  system.debug('::conDocId::'+ conDocId);
 
         String dealerName = ocaRec.Dealer_Name__r.Name;
 
         PageReference pageRef = new PageReference('/apex/GC_OCA_DealerTC_Modal_Pdf?Id='+ocaRec.Id+'&dealerName='+DealerName);
         Blob pdfBlob;

         try {
             if (Test.isRunningTest()) {
                 pdfBlob = Blob.valueOf('Test PDF Content');
             }else{
             	pdfBlob = pageRef.getContentAsPDF();
             }
             //system.debug(':::pdfBlob::'+pdfBlob);
             ContentVersion cv = new ContentVersion();
             cv.Title = 'Dealer Terms Accepted';
             cv.PathOnClient = cv.Title+'.pdf';
             cv.VersionData = pdfBlob;
             cv.FirstPublishLocationId = sag.Id;
             insert cv;
 
           //  system.debug('contentDocumentID createPdfNAttach = ' + contentDocumentID);
             
             //ContentVersion conVer = getContentVersion(ocaRec);
             Boolean dealerTCClicked = false;
             ContentVersion conVer = getDealerTermsUrl(ocaRec, dealerTCClicked);
             
             if(conVer != null){
                 ContentDocumentLink cdl = new ContentDocumentLink();
                 cdl.ContentDocumentId = conVer.ContentDocumentId;
                 cdl.LinkedEntityId = sag.Id;
                 cdl.ShareType = 'V';
                 //insert cdl;
                 GC_OCA_ApplicantInformation_SytemContext.executeDML(cdl, false,true,false);
             }
             
         } catch (Exception e) {
             // Handle exception
             System.debug('Error generating PDF: ' + e.getMessage());
         }                
              
     }
 
 }