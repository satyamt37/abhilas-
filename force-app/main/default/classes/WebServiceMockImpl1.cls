@isTest
global class WebServiceMockImpl1 implements WebServiceMock {
    
    public integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType  CARespEle;
    public integrationsFpdCatComGetpayhistory.getPayHistoryByTaxIdSFResponseType USRespEle;
    public integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType USCusRespEle;
    public bridgerinsightLexisnexisComWebservice.SearchResponse_element bridgerRespEle;
    public static Boolean isCAPay;
    public static Boolean isUSPay;
    public static Boolean bridgerCall;
    public static Boolean isUSCusPay;
    
    public WebServiceMockImpl1(integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType caresp){
        CARespEle = caresp;
        isCAPay = true;
    }
    public WebServiceMockImpl1(integrationsFpdCatComGetpayhistory.getPayHistoryByTaxIdSFResponseType usresp){
        USRespEle = usresp;
        isUSPay = true;
    }
    public WebServiceMockImpl1(integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType uscustomerresp){
        USCusRespEle = uscustomerresp;
        isUSCusPay = true;
    }
    public WebServiceMockImpl1(bridgerinsightLexisnexisComWebservice.SearchResponse_element resp){
        bridgerRespEle = resp;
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
            /*SFWSSFrequestOppletter.OpportunityLetterResponse respElement = 
			new SFWSSFrequestOppletter.OpportunityLetterResponse();
			respElement.DocumentResponse = '<test>test</test>';*/       
            
            if(isCAPay != null && isCAPay){
                response.put('response_x', CARespEle); 
            }
            if(isUSPay!= null && isUSPay){
                response.put('response_x', USRespEle); 
            }
            if(isUSCusPay!= null && isUSCusPay){
                response.put('response_x', USCusRespEle); 
            }
            if(bridgerCall!=null && bridgerCall)
            {
                response.put('response_x', bridgerRespEle); 
            }
            //    respEle.SearchResult=x_respo;
            //   System.debug('respEle '+respEle);
            
            
        }
}