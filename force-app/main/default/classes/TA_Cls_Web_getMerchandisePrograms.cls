public with sharing class TA_Cls_Web_getMerchandisePrograms{
    public  class Request{
      public String language;
      public String country;
      public String startDate;        //received in dd-MM-YYYY
      public String enddate;          //received in dd-MM-YYYY  
      public List<TA_Products__c> equipmentDetails;
     }
     
    public class Response{
     @AuraEnabled
     public String message;
     @AuraEnabled
     public Boolean success; 
     @AuraEnabled
     public TA_MerchandisePrograms__c[] FMPDetails;   
    }      
     
    public  static List<Response> getMerchandisePrograms(List<Request> req){
        Request usrRequest = req[0];
        system.debug('***********'+usrRequest);
        Response resp = new Response();
        resp.FMPDetails  = new List<TA_merchandisePrograms__c>(); 
        List<Response> res = new List<Response>();   
        List<TA_merchandisePrograms__c > finalprogramList = new List<TA_merchandisePrograms__c>();
        try{
            TA_Cls_Web_getMerchandisePrograms.QueryFMP qryPrd = new TA_Cls_Web_getMerchandisePrograms.QueryFMP();
            finalprogramList = qryPrd.getQueryFMP(usrRequest.country,usrRequest.equipmentDetails);
            if(finalprogramList.size() != 0){
                resp.success = true;
                resp.message = 'Records retrieved successfully';
                resp.FMPDetails = finalprogramList;
            }
            else{
                resp.success = true;
                resp.message = 'No matching records Found';
            }
        }
        catch(Exception e){
            resp.success = false;
            resp.message = e.getMessage();
        }  
        res.add(resp);
        system.debug('&&resp.success&&'+resp.success+'^^reponse^^'+res);
        return res;
    }
    
    
    private without sharing class QueryFMP{
        private QueryFMP(){}
        private List<TA_merchandisePrograms__c> getQueryFMP(String country,List<TA_Products__c> equipmentDetails)
        {
            List<TA_merchandisePrograms__c> prgList = new List<TA_merchandisePrograms__c>();
            List<TA_merchandisePrograms__c > finalprogramList = new List<TA_merchandisePrograms__c>();
            SET<Id> mrchPrgmsIdsTemp = new SET<Id>();
            SET<Id> bcpFMP = new SET<Id>();
            
            if(CP_Utility.isDealerPortalUser()){             //PORTAL USER     
                
                Id parentDealerId=TA_Cls_GenericUtility.getDealerParentAccount();   
                system.debug('parentDealerId:'+parentDealerId);  
                for(TA_DealerMerchProgram__c tdmp : [SELECT Name, Dealer_Name__c, Offer__c FROM TA_DealerMerchProgram__c 
                                                     WHERE Dealer_Name__c=:parentDealerId]){
                                                         mrchPrgmsIdsTemp.add(tdmp.Offer__c);       
                                                     }   
                
               
            }
            else if(TA_Cls_GenericUtility.IsCATInternalUser()){         //CAT INTERNAL USER        
                Id countryId  = TA_Cls_GenericUtility.getCountryId(country);
                //GET ALL THE ASSOCIATED FMP BASED ON THE COUNTRY        
                for(TA_DealerCountryMerchProgram__c tdmp : [SELECT Name,Merchandise_Program__c FROM TA_DealerCountryMerchProgram__c 
                                                            WHERE country__c =: countryId]){
                                                                mrchPrgmsIdsTemp.add(tdmp.Merchandise_Program__c);       
                                                            }                                                                                               
            }  
            String quoteType = '';
            system.debug('***********'+mrchPrgmsIdsTemp);     
            //GET ALL THE FMPs WHERE PRODUCTS ARE IN THE LIST OF PRODUCT IDs & FMP is FMP WHICH WE GOT FROM TA_DEALERMERCHPROGRAM.
            SET<Id> mrchPrdctsIdsTemp = new SET<Id>();
            for(TA_ProductMerchProgram__c t : [SELECT Name, Offer__c, Product__c,Product__r.Name,Product__r.Family,
                                               Product_Description__c FROM TA_ProductMerchProgram__c WHERE Offer__c IN : mrchPrgmsIdsTemp]){
                                                   for(TA_Products__c pdtls : equipmentDetails){
                                                       if(t.Product__r.Family == pdtls.Family__c){
                                                           if(t.Product__r.Name == pdtls.Model__c){
                                                               mrchPrdctsIdsTemp.add(t.offer__c); 
                                                               quoteType = pdtls.Quote_Type__c;
                                                           }
                                                       }       
                                                   }
                                               }
            Map<Id, String> msMap = new Map<Id,String>();
            for(TA_Merchandise_Settings__c ms: [SELECT Id, Merchandise_Program__c,Risk_Rating__c FROM TA_Merchandise_Settings__c 
                                                 where Merchandise_Program__c IN : mrchPrdctsIdsTemp])
                {
                    msMap.put(ms.Merchandise_Program__c,ms.Risk_Rating__c);
                }
	//US 34940
            Date currentDate = system.Today();
            for(TA_MerchandiseProgram__c tm: [SELECT Id,Name, Description__c,Disclaimer__c,End_Date__c,VariancePercent__c,
                                              VarianceAmount__c,Used_New__c,GCSS_Program_Code__c,Stackable__c,Variance_Type__c,
                                              Start_Date__c,Equipment_Quote_Type__c,Apply_to_All_Dealers_Quote__c FROM TA_MerchandiseProgram__c WHERE Id IN : mrchPrdctsIdsTemp 
                                              AND End_Date__c >=: currentDate AND  Active__c = true AND RecordType.Name = 'Merchandise_Program']){
                                                  TA_merchandisePrograms__c prgrmDtl = new TA_merchandisePrograms__c();
                                                   system.debug('#########'+tm);
                                                   List<String> selections = new List<String>();
                                                   if(tm.Equipment_Quote_Type__c != null)
                                                   		selections = tm.Equipment_Quote_Type__c.split(';');
                                                  
                                                   if( (selections.contains('All') || selections.contains(quoteType))) {
                                               
                                                      prgrmDtl.description__c = tm.Description__c;
                                                      prgrmDtl.merchandisename__c = tm.Name;
                                                      prgrmDtl.interest_rate__c =msMap.get(tm.Id);
                                                      prgrmDtl.startDate__c=tm.Start_Date__c;
                                                      prgrmDtl.endDate__c =tm.End_Date__c;
                                                      
                                                      if(tm.Variance_Type__c == 'Amount')
                                                          prgrmDtl.variancePercent__c =String.valueof(tm.VarianceAmount__c);
                                                      else
                                                          prgrmDtl.variancePercent__c =String.valueof(tm.VariancePercent__c)+'%';
                                                      prgrmDtl.productType__c =tm.Used_New__c;
                                                      prgrmDtl.stackable__c =tm.Stackable__c;
                                                      prgrmDtl.GCSSProgramCode__c =tm.GCSS_Program_Code__c;
                                                      prgrmDtl.disclaimer__c =tm.Disclaimer__c;
                                                      prgrmDtl.id__c = tm.Id;
                                                      if(CP_Utility.isDealerPortalUser() && tm.Apply_to_All_Dealers_Quote__c)
                                                          	prgrmDtl.isDefault__c  ='Y';
                                                          else
                                                              prgrmDtl.isDefault__c  ='N';
                                                      String model;
                                                      for(TA_Products__c pdtls : equipmentDetails){
                                                          model = pdtls.Model__c;
                                                      }
                                                      prgrmDtl.productid__c = model;//tm.Id;
                                                  }
                                                  prgList.add(prgrmDtl);
                                              } 
            
            List<TA_ProgramTranslation__c> programTranslationList = [SELECT offer__c, Name,Description__c,Disclaimer__c 
                                                                     FROM TA_ProgramTranslation__c 
                                                                     WHERE  offer__c IN : mrchPrdctsIdsTemp AND
                                                                     offer__r.End_Date__c >=: currentDate];       
            
            for(TA_merchandisePrograms__c p:prgList){
                for(TA_ProgramTranslation__c prgTranslation : programTranslationList ){
                    if(prgTranslation.offer__c == p.id__c){
                        if(prgTranslation.Name != null)
                            p.merchandisename__c = prgTranslation.Name;
                        if(prgTranslation.Description__c != null)
                            p.description__c = prgTranslation.Description__c;
                        if(prgTranslation.Disclaimer__c != null)
                            p.disclaimer__c = prgTranslation.Disclaimer__c;
                    }  
                }
                finalprogramList.add(p); 
                System.debug('Final programlist size='+finalprogramList.size() );
            } 
            return finalprogramList;
        }
    }   
}