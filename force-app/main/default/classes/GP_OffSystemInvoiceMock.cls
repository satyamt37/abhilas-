@isTest
//DP Brazil Deployment 03/2018
global with sharing class GP_OffSystemInvoiceMock implements WebServiceMock {
//getNonEBSRelatedReceipts
    public GP_AccountexpressCatCom.getInvoiceImageResponse  InvoiceImageRequestType_Test(){
        
        GP_AccountexpressCatCom.getInvoiceImageResponse  respType = new GP_AccountexpressCatCom.getInvoiceImageResponse();
        GP_AccountexpressCatCom.getInvoiceImageResponse  respType_t = new GP_AccountexpressCatCom.getInvoiceImageResponse();
              
        respType.return_x = 'Test response';

        return respType;
    }
    
  
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
        system.debug('DP stub: ' + stub);
        system.debug('DP request: ' + request);
        system.debug('DP request name: ' + requestName);        
        
        if(requestName == 'getInvoiceImage'){
            System.debug('DP InvoiceImageRequestType request recieved for mock');

            GP_AccountexpressCatCom.InvoiceImageRequestType  req = (GP_AccountexpressCatCom.InvoiceImageRequestType) request;
            System.debug('DP req for mock InvoiceImageRequestType :'+req);
            response.put('response_x', InvoiceImageRequestType_Test());
            system.debug('DP :response ' + response);
        }
        
    }

}