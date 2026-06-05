@isTest
//DP Brazil Deployment 03/2018
global with sharing class GP_RelatedReceipts_BrazilMock implements WebServiceMock {
//getNonEBSRelatedReceipts
	@isTest
    public static GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsResponseType  getNonEBSRelatedReceipts_Test(){
        
        GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsResponseType  respType = new GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsResponseType();
        GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType  respType_t = new GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType();
        
        respType_t.RelatedReceipts = new GP_RelatedReceipts_Brazil.RelatedReceiptsType();
        respType_t.ResponseStatus = new GP_RelatedReceipts_Brazil.ResponseStatusType();
        
        respType.RelatedReceiptsResponse = new GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType();
        
        
        list <GP_RelatedReceipts_Brazil.ReceiptType> billableList = new list<GP_RelatedReceipts_Brazil.ReceiptType>();
        GP_RelatedReceipts_Brazil.ReceiptType billableItem = new GP_RelatedReceipts_Brazil.ReceiptType();
        
        billableItem.ContractNumber = '12345';
        billableItem.InvoiceNumber = '11111111111';
        billableItem.DueDate = String.valueOf(Date.today());
        billableItem.ReceiptDate = String.valueOf(Date.today());
        billableItem.ReceiptDate = String.valueOf(Date.today());
        billableItem.AppliedAmount = '2.00';
        
        billableList.add(billableItem);
        
        system.debug('DP billableItem: ' + billableItem);
        system.debug('DP billableList: ' + billableList);

        respType_t.RelatedReceipts.Receipt = billableList; //DP loading the Reciepts response element for respType       
               
        respType_t.ResponseStatus.ResponseMessage ='message';//DP loading the status message elment for respType
        respType_t.ResponseStatus.ResponseSeverity = 'serverity';//DP loading the status message elment for respType
                  
        respType.RelatedReceiptsResponse = respType_t;

       return respType;
    }
    
  
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
        system.debug('DP stub: ' + stub);
        system.debug('DP request: ' + request);
        system.debug('DP request name: ' + requestName);        
        
        if(requestName == 'getNonEBSRelatedReceiptsRequest'){
            System.debug('DP getNonEBSRelatedReceiptsRequest request recieved for mock');

            GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsRequestType req = (GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsRequestType) request;
            System.debug('DP req for mock getNonEBSRelatedReceiptsRequest:'+req);
            response.put('response_x', getNonEBSRelatedReceipts_Test());
            system.debug('DP :response ' + response);
        }
        
    }

}