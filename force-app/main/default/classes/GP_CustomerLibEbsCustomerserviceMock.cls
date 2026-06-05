@isTest
global with sharing class GP_CustomerLibEbsCustomerserviceMock implements WebServiceMock {
    
    
        public GP_CustomerLibEbsCustomerservice.getRelatedReceiptsResponse_element getRelatedReceiptsTest(){
            GP_CustomerLibEbsCustomerservice.getRelatedReceiptsResponse_element relement = new GP_CustomerLibEbsCustomerservice.getRelatedReceiptsResponse_element();
            
            relement.RelatedReceiptsResponse = new GP_CustomerLibRelatedreceipts.RelatedReceiptsResponse();
            
            list<GP_CustomerLibRelatedreceipts.RelatedReceiptsList> testlist = new List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>();
            
            GP_CustomerLibRelatedreceipts.RelatedReceiptsList titem = new GP_CustomerLibRelatedreceipts.RelatedReceiptsList();
            
            titem.contractNumber = 'test'; 
            titem.operatingUnit = 'test';
            titem.dueDate = String.valueOf(Date.today());
            titem.appliedAmount = '10.50';
            titem.receiptDate = String.valueOf(Date.today());
            titem.receiptStatus = 'test';
            titem.paymentMethod = '10.50';
            titem.paymentMethodLocal= '10.50';
            titem.currency_x = 'test';
            titem.streamGroupNameEnglish = 'test';
            titem.streamGroupNameLocal = 'test';
            testlist.add(titem);
            relement.RelatedReceiptsResponse.RelatedReceiptsList = testlist;
            return relement;
        }
    
    
    private GP_CustomerLibEbsCustomerservice.getOpenBillablesResponse_element getOpenBillablesTest(){
        
            GP_CustomerLibEbsCustomerservice.getOpenBillablesResponse_element oelement = new GP_CustomerLibEbsCustomerservice.getOpenBillablesResponse_element();
            oelement.OpenBillablesResponse = new GP_CustomerLibOpenbillables.OpenBillablesResponse();
            list <GP_CustomerLibOpenbillables.OpenBillablesList> rtest = new List<GP_CustomerLibOpenbillables.OpenBillablesList>();
            
            GP_CustomerLibOpenbillables.OpenBillablesList item = new GP_CustomerLibOpenbillables.OpenBillablesList();
            
            item.contractNumber = 'test';
            item.operatingUnit ='test';
            item.streamGroupNameEnglish = 'test';
            item.streamGroupNameLocal = 'test';
            item.dueDate = String.valueOf(Date.today());
            item.lineAmount = 10.50;
            item.lineTaxAmount = 10.50;
            item.totalDueAmount = '10.50';
            item.lineAmountApplied ='10.50';
            item.remainingAmount ='10.50';
            item.currency_x ='USD';
            item.invoicenumber = '12345';
            item.pastduebucket = 'P123';
            item.streamTypeName= 'P123';
            rtest.add(item);
            oelement.OpenBillablesResponse.OpenBillablesList = rtest;
            
            return oelement;
        }
    
    global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
            system.debug('stub: ' + stub);
            system.debug('request: ' + request);
            system.debug('request name: ' + requestName);

    
            if(requestName == 'getOpenBillables'){
                System.debug('t1');
                GP_CustomerLibEbsCustomerservice.getOpenBillables_element req = (GP_CustomerLibEbsCustomerservice.getOpenBillables_element) request;    
                System.debug('req:'+req);
                response.put('response_x', getOpenBillablesTest());
            
            }else if(requestName == 'getRelatedReceipts'){
                System.debug('t1');
                GP_CustomerLibEbsCustomerservice.getRelatedReceipts_element req = (GP_CustomerLibEbsCustomerservice.getRelatedReceipts_element) request;    
                System.debug('req:'+req);
                response.put('response_x', getRelatedReceiptsTest());
            
            }
    }
    
}