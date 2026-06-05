/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   02-17-2026
 *  @description    :   This class grabs the open invoice items and returns them for use in the mobile app.
 *                      Used in GC_CA_CCA_TransactionsHandler
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * FEB 17 2026      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

public with sharing class GC_CA_CCA_InvoiceOpenItemDataHandler {
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context){
        //Get card number for the Account in the context (i.e. the account Id sent in the api callout)
        List<Account> accounts = [SELECT Id, CCAN__c FROM Account WHERE Id = :context.accountId WITH USER_MODE];

        //Create the param map with cardNumber needed for GC_CA_Web_GetInvoicesIB
        Map<String, Object> paramMapForOpenInvoices = new Map<String, Object>{
            'cardNumber' => accounts[0].CCAN__c
        };

        //Call GC_CA_Web_GetInvoicesIB.getInvoicesDWH to get the open invoices
        GC_CA_Web_GetInvoicesIB.WebResponse openInvoicesResponse = GC_CA_Web_GetInvoicesIB.getInvoicesDWH(paramMapForOpenInvoices);

        //If the open invoices are successfully retrieved, call processOpenInvoices to process them
        if(openInvoicesResponse?.isSuccess == true){
            GC_CA_CCA_AccountManagementApiModels.OpenItemsResponse openItemsResponse = processOpenInvoices(openInvoicesResponse);
            System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'InvoiceOpenItemDataHandler','GC_CA_CCA_InvoiceOpenItemDataHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(openInvoicesResponse),null,true,null
                    ));
            return new GC_MCF_API_Utility.ApiResponse(openItemsResponse);
        } else {
            System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'InvoiceOpenItemDataHandler','GC_CA_CCA_InvoiceOpenItemDataHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(openInvoicesResponse),null,false,null
                    ));
            //If the open invoices can't be retrieved or there are none, pass back a status code of 400 and the message from the response
            return new GC_MCF_API_Utility.ApiResponse(openInvoicesResponse.statusCode, String.valueOf(openInvoicesResponse.statusCode), openInvoicesResponse.message);
        }
    }

    private static GC_CA_CCA_AccountManagementApiModels.OpenItemsResponse processOpenInvoices(GC_CA_Web_GetInvoicesIB.WebResponse openInvoicesResponse){
        //Instantiate GC_CA_CCA_AccountManagementApiModels.OpenItemsResponse so it can be returned later
        GC_CA_CCA_AccountManagementApiModels.OpenItemsResponse openItemsResponse = new GC_CA_CCA_AccountManagementApiModels.OpenItemsResponse();

        //Create the List of OpenItems to set in openItemsResponse
        List<GC_CA_CCA_AccountManagementApiModels.OpenItem> openItems = new List<GC_CA_CCA_AccountManagementApiModels.OpenItem>();

        //Loop through the list of open invoices and create the OpenItems to pass back using the Dealer_Inv_Number_TSYS__c as the invoice number if populated
        //and CFCA_Invoice_Number_TSYS__c if not
        List<Invoice_Bill_Charges_Detail__c> invoices = openInvoicesResponse.resp.invoices;
        for(Invoice_Bill_Charges_Detail__c invoice : invoices){
            GC_CA_CCA_AccountManagementApiModels.OpenItem openItem = new GC_CA_CCA_AccountManagementApiModels.OpenItem();
            if(String.isBlank(invoice.Dealer_Inv_Number_TSYS__c)){
                openItem.invoiceNumber = invoice.CFCA_Invoice_Number_TSYS__c;
            } else {
                openItem.invoiceNumber = invoice.Dealer_Inv_Number_TSYS__c;
            }
            
            openItem.amount = invoice.Open_Amount_TSYS__c;
            openItem.postDate = invoice.Invoice_Date_TSYS__c;
            openItems.add(openItem);
        }

        //Set openItems using the list populated in the loop above and then return openItemsResponse
        openItemsResponse.openItems = openItems;
        return openItemsResponse;
    }
}