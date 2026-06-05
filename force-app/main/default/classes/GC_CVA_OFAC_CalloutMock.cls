@isTest
global class GC_CVA_OFAC_CalloutMock implements WebServiceMock {
    
    public integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType  CARespEle;
    public integrationsFpdCatComGetpayhistory.getPayHistoryByTaxIdSFResponseType USRespEle;
    public bridgerinsightLexisnexisComWebservice.SearchResponse_element bridgerRespEle;
    public bridgerinsightLexisnexisComWebservice.BISearchResponse briderSearchResp;
    public static Boolean isCAPay;
    public static Boolean isUSPay;
    public static Boolean bridgerCall;
    
    public GC_CVA_OFAC_CalloutMock(integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType caresp){
        CARespEle = caresp;
        isCAPay = true;
    }
    public GC_CVA_OFAC_CalloutMock(integrationsFpdCatComGetpayhistory.getPayHistoryByTaxIdSFResponseType usresp){
        USRespEle = usresp;
        isUSPay = true;
    }
    public GC_CVA_OFAC_CalloutMock(bridgerinsightLexisnexisComWebservice.SearchResponse_element resp){
        bridgerRespEle = resp;
        bridgerCall = true;
    }

    public GC_CVA_OFAC_CalloutMock(bridgerinsightLexisnexisComWebservice.BISearchResponse resp) {
        briderSearchResp = resp;
        bridgerCall = true;
    }
    
    global void doInvoke(
        Object stub,
        Object request,
        Map<String, Object> response,
        String endpoint,
        String soapAction,
        String requestName,
        String responseNS,
        String responseName,
        String responseType) {    
            if(isCAPay != null && isCAPay){
                response.put('response_x', CARespEle); 
            }
            if(isUSPay!= null && isUSPay){
                response.put('response_x', USRespEle); 
            }
            
            if(bridgerCall!=null && bridgerCall)
            {
                response.put('response_x', bridgerRespEle); 
            }
        }
}