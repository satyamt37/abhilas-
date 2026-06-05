public with sharing class TA_Cls_VMTResidualService {

  public class VMTRequest {
    public String dealerName;
    public String dealerCode;
    public String reqCountry;
    public String reqCurrency;
    public String requestAssetModel;
    public String requestAssetSerialNumber;
    public String requestAssetVIN;
    public String requestAssetCurrentUsage;
    public String requestAssetYearMade;
    public String requestAssetStatus;
    public String requestAssetCost;
    public String requestAssetApplication;
    public String requestAssetQuantity;
    public List<String> requestVMTConfig;
    public String requestUsageAmt;
   }
   public class Response{   
    @AuraEnabled
    public String message;
    @AuraEnabled
    public boolean success;
    @AuraEnabled
    public TA_QuoteDetails__c[] quoteRslts;   
   }
  
  public static List<Response> getResidual(List<VMTRequest > vmtReq) 
  {
        VMTRequest usrRequest = vmtReq[0];
        vmtServices.RemarketingRequest req = new vmtServices.RemarketingRequest();
        vmtServices.RequestAssetDetails_element assetReq = new vmtServices.RequestAssetDetails_element();
        vmtServices.RequestAsset_element[] assetReqList = new List < vmtServices.RequestAsset_element > ();
        vmtServices.RequestAsset_element assetReqDtls = new vmtServices.RequestAsset_element();
      	TA_Cls_VMTResidualService.QueryProduct qryPrd = new TA_Cls_VMTResidualService.QueryProduct();
        Product2 lp = qryPrd.getQueryProduct(usrRequest.requestAssetModel);
        //product2 lp = [select id, name,VMT_Asset_Id__c,  Product_Type__c, Family from product2 where name = : usrRequest.requestAssetModel limit 1];
        assetReqDtls.RequestAssetId = lp.VMT_Asset_Id__c;
        assetReqDtls.RequestAssetManufacturer = 'Caterpillar';
        assetReqDtls.RequestAssetModel = usrRequest.requestAssetModel;
        assetReqDtls.RequestAssetSerialNumber = usrRequest.requestAssetSerialNumber;
        assetReqDtls.RequestAssetVIN = usrRequest.requestAssetVIN;
        assetReqDtls.RequestAssetCurrentUsage = usrRequest.RequestAssetCurrentUsage;
        assetReqDtls.RequestAssetYearMade = usrRequest.requestAssetYearMade;
        assetReqDtls.RequestAssetStatus = usrRequest.requestAssetStatus;
        assetReqDtls.RequestAssetCost = usrRequest.requestAssetCost;
        assetReqDtls.RequestAssetApplication = usrRequest.requestAssetApplication;//ALM3348 12/07/2021
        assetReqDtls.RequestAssetQuantity = usrRequest.requestAssetQuantity;
        assetReqDtls.RequestAssetEquipmentType = lp.Product_Type__c;
        vmtServices.RequestAssetConfigurationDetails_element reqAssetConfig = new vmtServices.RequestAssetConfigurationDetails_element();
        vmtServices.RequestAssetConfiguration_element[] reqAssetConfigLst = new List < vmtServices.RequestAssetConfiguration_element > ();
        
        for (String vmt: usrRequest.requestVMTConfig) {
          vmtServices.RequestAssetConfiguration_element reqAssetConfigDtls = new vmtServices.RequestAssetConfiguration_element();
          reqAssetConfigDtls.RequestAssetConfigurationName = vmt;
          reqAssetConfigLst.add(reqAssetConfigDtls);
        }
        system.debug('config====='+reqAssetConfigLst);
        reqAssetConfig.RequestAssetConfiguration = reqAssetConfigLst;
        assetReqDtls.RequestAssetConfigurationDetails = reqAssetConfig;
        vmtServices.RequestTermDetails_element requestTerm = new vmtServices.RequestTermDetails_element();
        vmtServices.RequestTerm_element[] reqTermLst = new List < vmtServices.RequestTerm_element > ();
        system.debug(usrRequest.reqCountry);
        id countryId = TA_Cls_GenericUtility.getCountryId(usrRequest.reqCountry);
        //Userstory16511
        string qs = Admin_Setting__c.getValues('MQA_term') != null? Admin_Setting__c.getValues('MQA_term').text_value__c : '' + '';// [select id, default_value__c from TA_QuoteSetting__c where Database_Field__c ='Term' and Country_Field__c =: countryId limit 1].default_value__c ; //[select id, default_value__c from TA_QuoteSetting__c where Database_Field__c ='Term' and Country_Field__c =: countryId limit 1].default_value__c ; // 
        if(qs != null)
        {
            String[] term= qs.split(',');//.requestTermAmt.split(',');
            // US 15411 by SP
            for(String t:term){
                if(t >= '24'){
                vmtServices.RequestTerm_element reqTerm = new vmtServices.RequestTerm_element();
                vmtServices.RequestUsageDetails_element reqUsageDtls = new vmtServices.RequestUsageDetails_element();
                vmtServices.RequestUsage_element[] RequestUsageLst = new List < vmtServices.RequestUsage_element > ();
                vmtServices.RequestUsage_element RequestUsage = new vmtServices.RequestUsage_element();
                RequestUsage.RequestUsageAmt = usrRequest.requestUsageAmt;
                RequestUsage.RequestUsageType = 'Hours';
                RequestUsageLst.add(RequestUsage);
                reqUsageDtls.RequestUsage = RequestUsageLst;
                reqTerm.RequestTermAmt = t;
                reqTerm.RequestUsageDetails = reqUsageDtls;
                reqTermLst.add(reqTerm);
            }
        }
              }
        requestTerm.RequestTerm = reqTermLst;
        assetReqDtls.RequestTermDetails = requestTerm;
        assetReqList.add(assetReqDtls);
        assetReq.RequestAsset = assetReqList;
        system.debug(assetReq.RequestAsset);
        Response resp = new Response();
        List<Response> res = new List<Response>();
         
        try {
          vmtServices.VMT service = new vmtServices.VMT();
          String reqID = String.valueof(DateTime.now().getTime());
          system.debug('reqID '+reqID );
          Map<String,String> result = new Map<String,String>();    
          vmtServices.RemarketingResponse rm = service.getVMTRequest(reqID, reqID, 'true', '', 'SFDC', 'SFDC',  'RESIDUAL EXCEPTION', userinfo.getusername(),
          usrRequest.dealerName, usrRequest.dealerCode, usrRequest.reqCountry, usrRequest.reqCountry,    usrRequest.reqCurrency,
          'Finance Lease', reqID, 'NA', 'NA', userinfo.getUserEmail(), 'https://login.salesforce.com', assetReq);
          system.debug('##################################'+rm.ResponseAssetDetails);
          vmtServices.ResponseAssetDetails_element respDtls = rm.ResponseAssetDetails;
          vmtServices.Response_Status_element respStat = rm.Response_Status;
          String code = respStat.Response_Code;
          String msg = respStat.Response_Message;
            system.debug(code+'##################################'+respStat);
        
          if('VMT200000'.equals(code)){
          vmtServices.ResponseAsset_element[] respAsst = respDtls.ResponseAsset ;
          for(vmtServices.ResponseAsset_element r:respAsst)
          {
           vmtServices.AssetResponse_element[] AsstResp = r.AssetResponse;
           for(vmtServices.AssetResponse_element respEle:AsstResp)
           {
              result.put(respEle.Term,respEle.Amount);
           }
          }
           resp.success = true;
           resp.message = System.Label.MQA_VMT_Success;//'VMT Value Retrieved';
           TA_QuoteDetails__c[] qtResults  = new List<TA_QuoteDetails__c>();
           for(String s:result.keyset())
           {
               TA_QuoteDetails__c ta = new TA_QuoteDetails__c();
               ta.quotePayment__c =s;
               ta.quoteResidualVal__c =result.get(s);
               qtResults.add(ta);
           }
           system.debug('VMT '+qtResults);
           resp.quoteRslts = qtResults;
          }
          else if('VMT200001'.equals(code) || 'VMT300000'.equals(code) )
          {
            resp.success = false;
            resp.message = System.Label.MQA_VMT_ManualReview;// 'Residual request requires manual review. Please contact your local sales representative for further assistance';
           }
           else
           {
           resp.success = false;
            resp.message = System.Label.MQA_VMT_Error;//'VMT Value Not Retrieved';
           }
          } catch (Exception e) {
            resp.success = false;
            resp.message = System.Label.MQA_VMT_Error;//'VMT Value Not Retrieved';
          }
           res.add(resp);
           return res;
  }
    
    //Private Class
    private without sharing class QueryProduct{
        private QueryProduct(){}
        private Product2 getQueryProduct(String searchStr)
        {
            product2 lp = [select id, name,VMT_Asset_Id__c,  Product_Type__c, Family from product2 where name = : String.escapeSingleQuotes(searchStr) limit 1];
        
            return lp;
        }
    }
}