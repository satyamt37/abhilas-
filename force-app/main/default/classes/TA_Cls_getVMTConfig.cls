public with sharing class TA_Cls_getVMTConfig {
    public class Request {
        public String model;
    }

    //WRAPPER CLASS TO HANDLE THE RESPONSE TO MOBILE APPLICATION
    public class Response {
        @AuraEnabled
        public Boolean success;
        @AuraEnabled
        public String message;
        @AuraEnabled
        public List < String > config;
        @AuraEnabled
        public List < String > assetTool;
    }

    public static List<Response> getVMTConfig(List<Request> req) {
        Response resp = new Response();
        List<Response> res = new List<Response>();
        Request usrRequest = req[0];
        System.debug('==input from web app==' + usrRequest);
        String modelLst = usrRequest.model;
        try{
            String family = [SELECT id, family FROM product2 WHERE name = : modelLst AND IsActive = true AND VMT_Asset_Id__c <> null WITH USER_MODE].Family;
            List<String> ls = new List<String>();
            List<String> lsTool = new List<String>();
            List<VMT_Configuration__c> vmtList = [SELECT id, name FROM VMT_Configuration__c WHERE Product_Family__c = : family AND isWorkTool__c = false WITH USER_MODE ORDER BY name asc];
            List<VMT_Configuration__c> vmtAsstToolList = [SELECT id, name FROM VMT_Configuration__c WHERE Product_Family__c = : family AND isWorkTool__c = true WITH USER_MODE ORDER BY name asc];
            
            if(vmtList.size() != 0){
                for (VMT_Configuration__c vmt: vmtList) {
                    ls.add(vmt.name);
                }  
            }  
            if(vmtAsstToolList.size() !=0){
                for(VMT_Configuration__c vmt: vmtAsstToolList) {
                    lsTool.add(vmt.name);
                }
            }
            resp.config = ls;
            resp.assetTool = lsTool;
            resp.success = true;
            resp.message = 'VMT Config retrieved';
        } catch(Exception e){
            resp.success = false;
            resp.message = 'VMT Config not retrieved';
        }
        res.add(resp);
        return res;
    }
}