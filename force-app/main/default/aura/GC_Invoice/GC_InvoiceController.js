({
    init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
		if (device == "PHONE") component.set("v.isMobile", true);
		else component.set("v.isMobile", false);

        var contractId = _GCUtility.getURLParamValue('contractId');
        var recordId = component.get("v.recordId");
        if(contractId){
            component.set("v.recordId", contractId);
        }
        
        var action = component.get("c.getPathPrefix");
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == 'SUCCESS') {
                var pathPrefix = response.getReturnValue();
                pathPrefix = pathPrefix.replace('/s','');
                console.log('getPathPrefix: '+response.getReturnValue());
                component.set("v.pathPrefix", pathPrefix);
            }
        });
        $A.enqueueAction(action);
        
        helper.getContractDetails(component);
        helper.getCountrySettings(component, event, helper);
        var action = component.get('c.getCountrySettings');
        
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            
            if (results != null) {
               // var curCode = results.GP_Currency_Code__c;
               var curCode = component.get("v.CurrencyCode"); // Setting Value of currency code in contracts - ALM 2685 SM
               console.log('!!!!!!!!!',curCode);
               component.set("v.EnableInvoiceDateFilter", results.GC_Enable_Invoice_Date_Filter__c);// Added to make Date filter configurable by Amol on 22 sep User Story 9326 
               component.set("v.EnableDisclaimer",results.GC_Enable_Disclaimer__c);
                if (results.GP_ContractView5__c === true) {
                    component.set("v.SwitchView", true);
                    component.set("v.dataLoaded", true);
                }
                else {
                    component.set("v.dataLoaded", true);
                    //var countrySettings = component.get('v.countrySettings');
                    //var invoiceView = countrySettings.GC_Invoice_View__c;
                    var invoiceView = component.get("v.invoiceView");
                    console.log('invoiceView controller: ',invoiceView);
                    if (invoiceView && invoiceView === 'MEDInvoiceView') {
                    component.set("v.isMEDView", true);
                     }
                    component.set("v.SwitchView", false);
                    var isMobile = component.get("v.isMobile");
                    
                    switch (invoiceView) {
                    case "getFrInvoices":
                        component.set('v.frView', true);
                        component.set('v.defaultSortbyColumn', 'dueDate');
                        component.set('v.Columns', [
                            {
                                label: $A.get("$Label.c.Invoice_Number"),
                                fieldName: 'communityUrl',
                                type: isMobile ? 'button' : 'url',
                                typeAttributes: isMobile ?
                                    { label: { fieldName: 'invoiceNumber' }, name: 'openInvoice' } :
                                    { label: { fieldName: 'invoiceNumber' }, target: "_blank" },
                                sortable: true
                            },
                            {label: $A.get("$Label.c.CustomerName"), fieldName: 'customerName', type: 'string', sortable: true},
                            {label: $A.get("$Label.c.Invoice_Date"), fieldName: 'dueDate', type: 'date', typeAttributes: { timeZone: "GMT"},sortable: true},
                            {
                                label: $A.get("$Label.c.Invoice_Amount"),
                                fieldName: 'amount',
                                type: 'currency',
                                typeAttributes: {currencyCode: curCode, currencyDisplayAs: "code"},
                                sortable: true
                            }]
                        );
                        break;
                    case "getInvoicesData":
                        component.set('v.Columns', [
                        {
                            label: $A.get("$Label.c.Invoice_Number"),
                            fieldName: 'communityUrl',
                            type: isMobile ? 'button' : 'url',
                                typeAttributes: isMobile ?
                                    { label: { fieldName: 'invoiceNumber' }, name: 'openInvoice' } :
                                    { label: { fieldName: 'invoiceNumber' }, target: "_blank" },
                            sortable: true
                        },
                        {label: $A.get("$Label.c.CustomerName"), fieldName: 'customerName', type: 'string', sortable: true},
                        {label: $A.get("$Label.c.Invoice_Date"), fieldName: 'dueDate', type: 'date', typeAttributes: { timeZone: "GMT"},sortable: true},
                        {
                            label: $A.get("$Label.c.Invoice_Amount"),
                            fieldName: 'amount',
                            type: 'currency',
                            typeAttributes: {currencyCode: curCode, currencyDisplayAs: "code"},
                            sortable: true
                        }]
                                 );
                        break;
                    case "getInvoices":
                       	component.set('v.Columns', [
                        {
                            label: $A.get("$Label.c.Invoice_Number"),
                            fieldName: 'COMMUNITY_URL',
                            type:  isMobile ? 'button' : 'url',
                            typeAttributes: isMobile ?
                                { label: { fieldName: 'CA_GIN' }, name: 'openInvoice' } :
                                { label: { fieldName: 'CA_GIN' }, target: "_blank" },
                            sortable: true
                        },
                        {label: $A.get("$Label.c.CustomerName"), fieldName: 'CA_GNM', type: 'string', sortable: true},
                        {label: $A.get("$Label.c.Invoice_Date"), fieldName: 'CA_GDT', type: 'date', typeAttributes: { timeZone: "GMT"},sortable: true},
                        {
                            label: $A.get("$Label.c.Invoice_Amount"),
                            fieldName: 'CA_GAMT',
                            type: 'currency',
                            typeAttributes: {currencyCode: curCode, currencyDisplayAs: "code"},
                            sortable: true
                        }]);
                        break;
                    default:
                        component.set('v.Columns', [
                        {
                            label: $A.get("$Label.c.Invoice_Number"),
                            fieldName: 'COMMUNITY_URL',
                            type:  isMobile ? 'button' : 'url',
                            typeAttributes: isMobile ?
                                { label: { fieldName: 'CA_GIN' }, name: 'openInvoice' } :
                                { label: { fieldName: 'CA_GIN' }, target: "_blank" },
                            sortable: true
                        },
                        {label: $A.get("$Label.c.CustomerName"), fieldName: 'CA_GNM', type: 'string', sortable: true},
                        {label: $A.get("$Label.c.Invoice_Date"), fieldName: 'CA_GDT', type: 'date', typeAttributes: { timeZone: "GMT"},sortable: true},
                        {
                            label: $A.get("$Label.c.Invoice_Amount"),
                            fieldName: 'CA_GAMT',
                            type: 'currency',
                            typeAttributes: {currencyCode: curCode, currencyDisplayAs: "code"},
                            sortable: true
                        }]);
                        break;       
                    }  
                    
                    /*component.set('v.Columns', [
                        {
                            label: $A.get("$Label.c.Invoice_Number"),
                            fieldName: 'COMMUNITY_URL',
                            type: 'url',
                            typeAttributes: {label: {fieldName: 'CA_GIN'}, target: "_blank"},
                            sortable: true
                        },
                        {label: $A.get("$Label.c.CustomerName"), fieldName: 'CA_GNM', type: 'string', sortable: true},
                        {label: $A.get("$Label.c.Invoice_Date"), fieldName: 'CA_GDT', type: 'date', typeAttributes: { timeZone: "GMT"},sortable: true},
                        {
                            label: $A.get("$Label.c.Invoice_Amount"),
                            fieldName: 'CA_GAMT',
                            type: 'currency',
                            typeAttributes: {currencyCode: curCode, currencyDisplayAs: "code"},
                            sortable: true
                        }]
                                 );*/
                    helper.getDataContent(component, helper);
                    //SP 10_01 Begins
                    helper.getCustomerInvoiceDoc(component);
                }
            }
        })
        $A.enqueueAction(action);
        helper.getGtmInfo(component);	
        /*var action = component.get("c.getUserInfo");
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_Invoice_Dealer', 
                                                dealerCustomerId: result.dealerCustomerId, 
                                                dealerCode: result.dealerCode,
                                                dealerName: result.dealerName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }
        });
        $A.enqueueAction(action);	*/
    },
   setStartDate: function (component, event, helper) {
        var startDate = event.getParam("startDate");
        console.log('startDate: ',startDate);
        component.set("v.dataStartDate", startDate);
    },
    setEndDate: function (component, event, helper) {
        var endDate = event.getParam("endDate");
        console.log('endDate: ',endDate);
        component.set("v.dataEndDate", endDate);
    },
    filterData: function (component, event, helper) {
        helper.filterData(component, event, helper);
    },
    showAdditionalOptions: function(component, event, helper) {
        var showAdditionalPaymentOptions = component.get('v.showAdditionalPaymentOptions')
        component.set('v.showAdditionalPaymentOptions', !showAdditionalPaymentOptions);
    },
    openAttachment: function (component, event, helper) {
        var attachmentId = event.currentTarget;
    	var id_str = attachmentId.dataset.value;
        
        var pathPrefix = component.get('v.pathPrefix').replace('/s','');;
        var encodedUrl = encodeURI(pathPrefix + "/sfc/servlet.shepherd/document/download/" + id_str +  "?operationContext=S1");
        window.open(encodedUrl);
    },
    
    handleRowAction: function(component, event, helper) {
        // This function handles the row action when a MOBILE user clicks on an invoice link in the data table
        var action = event.getParam('action');
        var row = event.getParam('row');
        
        if (action.name === 'openInvoice') {
            var pathPrefix = component.get('v.pathPrefix');
            // helper.getInvoicePDFMobile should bring a URL in the following format :
            // 'https://catfinancial--sit.sandbox.my.site.com/mycatfinancial/servlet/servlet.FileDownload?file=015O1000008n8ELIAY&type=invoice_pdf';
           var pdfUrl = row.COMMUNITY_URL; 
          
           if (pdfUrl) {            
                pdfUrl = helper.getInvoicePDFMobile(component,pdfUrl).then(function(updatedPdfUrl) {
                window.open(pathPrefix+updatedPdfUrl, '_self');
            })
            .catch(function(error) {
                console.error('Error generating PDF:', error);
            });

           } else {
               console.error('PDF URL is not available');
           }
        }
    }
})