@isTest
//kjhb Brazil Deployment 03/2018
global with sharing class GP_OpenBIllables_BrazilMock implements WebServiceMock {
//getNonEBSOpenBillables
	@isTest
    public static GP_OpenBIllables_Brazil.getNonEBSOpenBillablesResponseType getNonEBSOpenBillables_Test(){
        
        GP_OpenBIllables_Brazil.getNonEBSOpenBillablesResponseType respType = new GP_OpenBIllables_Brazil.getNonEBSOpenBillablesResponseType();
        GP_OpenBIllables_Brazil.OpenBillablesResponseType respType_t = new GP_OpenBIllables_Brazil.OpenBillablesResponseType();
        
        respType_t.OpenBillables = new GP_OpenBIllables_Brazil.OpenBillablesType();
        respType_t.ResponseStatus = new GP_OpenBIllables_Brazil.ResponseStatusType();
        
        respType.OpenBillablesResponse = new GP_OpenBIllables_Brazil.OpenBillablesResponseType();
        
        
        list <GP_OpenBIllables_Brazil.BillableType> billableList = new list<GP_OpenBIllables_Brazil.BillableType>();
        GP_OpenBIllables_Brazil.BillableType billableItem = new GP_OpenBIllables_Brazil.BillableType();
        
        billableItem.ContractNumber = '12345';
        billableItem.InvoiceNumber = '11111111111';
        billableItem.DueDate = String.valueOf(Date.today());
        billableItem.Description = 'type something';
        billableItem.InvoiceAmount = '1.00';
        billableItem.RemainingDueAmount = '2.00';
        
        billableList.add(billableItem);
        
        system.debug('kjhb billableItem: ' + billableItem);
        system.debug('kjhb billableList: ' + billableList);

    respType_t.OpenBillables.Billable = billableList; //kjhb loading the billable response element for respType       
               
        respType_t.ResponseStatus.ResponseMessage ='message';//kjhb loading the status message elment for respType
        respType_t.ResponseStatus.ResponseSeverity = 'serverity';//kjhb loading the status message elment for respType
                  
        respType.OpenBillablesResponse = respType_t;

       return respType;
    }
    
    
  /*  //medar
    public GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType RelatedReceiptsResponse(){
        GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsResponseType resp = new GP_RelatedReceipts_Brazil.getNonEBSRelatedReceiptsResponseType ();
        //GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType RelatedReceiptsResponse = new GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType ();
         
        resp.RelatedReceiptsResponse.ResponseStatus.ResponseMessage = 'test response';
        resp.RelatedReceiptsResponse.ResponseStatus.ResponseSeverity = 'success';
        
        GP_RelatedReceipts_Brazil.ReceiptType Receipt = new GP_RelatedReceipts_Brazil.ReceiptType (); 
        Receipt.ContractNumber ='123456';
        Receipt.InvoiceNumber ='12';
        Receipt.DueDate ='12-12-1234';
        Receipt.ReceiptDate ='12-12-1234';
        Receipt.AppliedAmount ='2.00';
        resp.RelatedReceiptsResponse.RelatedReceipts.Receipt[0].ContractNumber ='123456';
        resp.RelatedReceiptsResponse.RelatedReceipts.Receipt[0].InvoiceNumber ='12';
        resp.RelatedReceiptsResponse.RelatedReceipts.Receipt[0].DueDate ='12-12-1234';
        resp.RelatedReceiptsResponse.RelatedReceipts.Receipt[0].ReceiptDate ='12-12-1234';
        resp.RelatedReceiptsResponse.RelatedReceipts.Receipt[0].AppliedAmount ='2.00';
        
        //resp.RelatedReceiptsResponse.RelatedReceipts.Receipt.add(Receipt);
        
    return resp.RelatedReceiptsResponse;
    }
    
    //medar
    */
    
  
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
        system.debug('kjhb stub: ' + stub);
        system.debug('kjhb request: ' + request);
        system.debug('kjhb request name: ' + requestName);        
        
        if(requestName == 'getNonEBSOpenBillablesRequest'){
            System.debug('kjhb getNonEBSOpenBillablesRequest request recieved for mock');

            GP_OpenBIllables_Brazil.getNonEBSOpenBillablesRequestType req = (GP_OpenBIllables_Brazil.getNonEBSOpenBillablesRequestType) request;
            System.debug('kjhb req for mock getNonEBSOpenBillablesRequest:'+req);
      response.put('response_x', getNonEBSOpenBillables_Test());
            system.debug('kjhb :response ' + response);
        }
        
    }

}