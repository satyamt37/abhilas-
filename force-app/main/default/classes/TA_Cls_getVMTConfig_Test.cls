@isTest (seeAllData = false)
private class TA_Cls_getVMTConfig_Test{
  
    static testMethod void RESTtestgetQuoteTemplate(){ 
    
        Product2 prod= new Product2();
        prod.Name = '320E';
        prod.ProductCode='320E';
        prod.Family='BACKHOE LOADERS';
        prod.VMT_Asset_Id__c ='VMT001';
        prod.isActive = true;
        insert prod;       
    
    VMT_Configuration__c  vc = new VMT_Configuration__c();
    vc.name='Test';
    vc.Product_Family__c ='BACKHOE LOADERS';
    vc.isWorkTool__c = true;
    insert vc;
    
    VMT_Configuration__c  vc1 = new VMT_Configuration__c();
    vc1.name='Test';
    vc1.Product_Family__c ='BACKHOE LOADERS';
    vc1.isWorkTool__c = false;
    insert vc1;
    
    
    
     TA_Cls_getVMTConfig.Request tempRequestid1 = new TA_Cls_getVMTConfig.Request();
            tempRequestid1.model='320E';
            List<TA_Cls_getVMTConfig.Request> tempRequestidlist = new List<TA_Cls_getVMTConfig.Request>();
            tempRequestidlist.add(tempRequestid1);
            
            RestRequest request = new RestRequest();
            RestResponse response = new RestResponse();
            request.requestURI = '/services/apexrest/getVMTConfig/';  //Request URL
            request.httpMethod = 'GET'; //HTTP Request Type
            RestContext.request = request;
            RestContext.response = response ;
            
            
            
            list<TA_Cls_getVMTConfig.Response> quoteTemplateResponse1 = TA_Cls_getVMTConfig.getVMTConfig(tempRequestidlist);
            
         
}
 
 }