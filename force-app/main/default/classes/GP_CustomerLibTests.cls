@isTest
private class GP_CustomerLibTests{
    static testMethod void TestCustomerLibOpenbillables() {
        GP_CustomerLibOpenbillables.OpenBillablesRequest oelement = new GP_CustomerLibOpenbillables.OpenBillablesRequest();
        GP_CustomerLibOpenbillables.OpenBillablesResponse oelem= new GP_CustomerLibOpenbillables.OpenBillablesResponse();
        GP_CustomerLibOpenbillables.OpenBillablesList titem  = new GP_CustomerLibOpenbillables.OpenBillablesList();
    }
    static testMethod void TestRelatedReceipt(){
        GP_CustomerLibRelatedreceipts.RelatedReceiptsList related = new GP_CustomerLibRelatedreceipts.RelatedReceiptsList();
        GP_CustomerLibRelatedreceipts.RelatedReceiptsResponse  response = new GP_CustomerLibRelatedreceipts.RelatedReceiptsResponse();
        GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest  request= new GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest();
    }
}