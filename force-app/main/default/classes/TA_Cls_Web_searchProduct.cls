/*****************************************************************
* Created Date : June 29, 2015 
* Created By : Infosys Limited
* Class Name :        
******************************************************************/
public  with  sharing class TA_Cls_Web_searchProduct{
    //WRAPPER CLASS
     public class Request{    

     public String searchString;
    }
    
    public  static List<Response> searchProducts(List<Request> req){
        Request usrRequest = req[0];
        Response resp = new Response();
        List<Response> res = new List<Response>();
        resp.prdcts = new List<TA_Products__c>();
        List<Product2> listProducts ;
        if(usrRequest.searchString <> null){
            TA_Cls_Web_searchProduct.QueryProduct qryPrd = new TA_Cls_Web_searchProduct.QueryProduct();
            listProducts = qryPrd.getQueryProduct(usrRequest.searchString);
            system.debug('listProducts#########'+listProducts);
            for(Product2 prd :listProducts){                     
                TA_Products__c p = new TA_Products__c();
                system.debug(prd.Id +'###'+prd.Name);
                p.productid__c = prd.Id;
                p.Model__c = prd.Name;
                p.family__c = prd.family;
                p.manufacturer__c = prd.manufacturer__c; // ALM 2337 adding manufacturer resultset 
                resp.prdcts.add(p);       
            }      
            if(resp.prdcts.size()!=0){
                resp.success = true;
                resp.message = 'Records retrieved successfully';
                res.add(resp);
                return res;
            }
            else{
                resp.success = true;
                resp.message =System.Label.MQA_NoProducts; //'No products found for the family';
                res.add(resp);
                return res;       
            }
        }
        else{
            resp.success = false;
            resp.message = 'Invalid family';
            res.add(resp);
            return res; 
        }
    }
    //Added @Auraenabled
    public class Response{
     @AuraEnabled
     public Boolean success;
     @AuraEnabled
     public String message;
     @AuraEnabled
     public TA_Products__c[] prdcts;
   }
    //Private Class
    private without sharing class QueryProduct{
        private QueryProduct(){}
        private List<Product2> getQueryProduct(String searchStr)
        {
            List<Product2> listProducts = [FIND :searchStr IN NAME FIELDS RETURNING Product2 (Id, Name,Family,manufacturer__c  WHERE 
                                                                                              isActive = true AND VMT_Asset_Id__c <> null )][0]; 
            return listProducts;
        }
    }
}