({
    getContractDetails: function(component) {
        var contractId = component.get("v.recordId");
  
        var action = component.get("c.getContractDetails");
        var contractCountryCode;
        action.setParams({cId: contractId});
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            if (results != null) {
                component.set("v.contract", results);
                component.set("v.recordId", contractId);
                component.set("v.contractCountryCode", results.Country_Code__c);
                contractCountryCode = results.Country_Code__c;
                /*document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_Invoice', 
                                                customerID: results.Account__r.RR_CCID__c, 
                                                companyName: results.Account__r.Name
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );*/
                console.log('contractCountryCode1222: '+ contractCountryCode);

                var curCode = component.set("v.CurrencyCode",results.CurrencyIsoCode); // Setting value of currency code for contract invoices - ALM 2685 SM
                //Because of mycatfinancial URL branding Invoice PDF call is affected in Non prod this will solve the URL no longer exist error by appending mycatfinancial to URL in all non prod instances.
                
                var pathPrefix = component.get('v.pathPrefix');
                var urlInvoicePdf = encodeURI(pathPrefix + "/apex/GC_InvoicePDF?contractId=" + contractId + '&source=' + results.SOURCE__c + '&isOffSystem=true' + '&type=invoice_pdf');
				var pdfURL = component.set("v.pdfURL", urlInvoicePdf); //Added for US 11084
            }
        });
        $A.enqueueAction(action);
        
       //var contractCountryCode = component.get('v.contractCountryCode');
        var action1 = component.get("c.getCountrySettingForContract");
        action1.setParams({cId: contractId});
        action1.setCallback(this, function(actionResult) {
            var contractCountrySetting = actionResult.getReturnValue();
            if (contractCountrySetting != null) {
                var invoiceView = contractCountrySetting.GC_Invoice_View__c;
                console.log('Contract invoiceView controller: ',invoiceView);
                component.set("v.invoiceView", invoiceView);
            }
        });
        $A.enqueueAction(action1);         
  },
     
     getDataContent : function(component, helper) {
        var contractId = component.get("v.recordId");
        
        //var countrySettings = component.get('v.countrySettings');
        var invoiceView = component.get("v.invoiceView");
        console.log('invoiceView: ',invoiceView);
        var action;
         
		switch (invoiceView) {
        // FR callout
        case "getFrInvoices":
            action = component.get('c.getInvoicesData');
            action.setParams({
                cId: contractId,
                invoiceView:invoiceView,
                isMobile: component.get('v.isMobile')
            });
            break;
        //oracle callout
        case "getInvoicesData":
            action = component.get('c.getInvoicesData');
            action.setParams({
                cId: contractId,
                invoiceView:invoiceView,
                isMobile: component.get('v.isMobile')
            });
            break;
        //vendor callout        
        case "getInvoices":
            action = component.get('c.getInvoices');
            action.setParams({
                cId: contractId
            }); 
            break;
        //vendor callout
        default:
            action = component.get('c.getInvoices');
            action.setParams({
                cId: contractId
            }); 
            break;       
        }        
        
        // Set up the callback
         if(!component.get('v.frView')){
             component.set('v.IsLoading', true);
         }
         
        
        action.setCallback(this, function(actionResult) {
            component.set('v.IsLoading', false);
            var state = actionResult.getState();
            if (state === "SUCCESS") {
                var results = actionResult.getReturnValue();
                console.log('results 2: ',results);
                if( typeof(invoiceView) != undefined && invoiceView != 'getInvoicesData' && invoiceView != 'getFrInvoices'){
                     if(window.location.pathname.split('/')[1] !== 'mycatfinancial' && results){
                        results = results.map(result => result?Object.assign(result, {COMMUNITY_URL: result.COMMUNITY_URL.replace(/\.\./g, '')}):result);
                     }
                }
                console.log('results: ',results);
                console.log('results: ',JSON.stringify(results));
                 component.set('v.Data', results ? results : []); 
                component.set('v.tableData', results ? results : []); 
                component.set("v.unfilteredItems", results != null ? results : []);//Added For Date filter by Amol on 06 sep User Story 8621
                
                var unfilteredItems = component.get("v.unfilteredItems");
                if(typeof unfilteredItems != undefined){
                    component.set("v.tableData", unfilteredItems);
                    if(component.find("invoicesTable") != null && typeof component.find("invoicesTable") != undefined){
                        component.find("invoicesTable").resetSort(component.get('v.defaultSortbyColumn'), "DESC");
                    }
                }
            }
            else{
                helper.redirectToExceptionPage();
            }
        });
        $A.enqueueAction(action);
    },
    
    redirectToExceptionPage: function() {
        var action = component.get("c.getUrlToRedirect");
        action.setCallback(this, function(actionResult) {
            var url = actionResult.getReturnValue();
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                'url': url
            });
            urlEvent.fire();
        });
        $A.enqueueAction(action);
    },//SP 10_01 Begins
    
    getCustomerInvoiceDoc : function(component) {
        var action = component.get("c.getCustomerInvoice");
        action.setParams({});
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set("v.attachments", results);
        });
        $A.enqueueAction(action);
    },//SP 10_01 ends
    filterData: function (component, event, helper) {
        var startDate = component.get("v.dataStartDate");
        var endDate = component.get("v.dataEndDate");
        var openItems = component.get("v.tableData");
        var unfilteredItems = component.get("v.unfilteredItems");
        var invoiceView = component.get('v.invoiceView');
        var iDueDate;
        
        if (startDate != null && endDate != null) {
            var filtered = unfilteredItems.filter(function(item) {
                switch (invoiceView) {
                    case "getInvoicesData":
                    iDueDate = item.dueDate;    
                    break;
                    case "getInvoices":
                    iDueDate = item.CA_GDT;
                    break;
                    case "getFrInvoices":
                    iDueDate = item.dueDate;
                    break; 
                    default:
                    iDueDate = item.CA_GDT;
                    break;
                }
                return iDueDate >= startDate && iDueDate <= endDate;
            });
            component.set("v.tableData", filtered !== null ? filtered : []);
			component.find("invoicesTable").resetSort(component.get('v.defaultSortbyColumn'), "DESC");
        }
        else {
            component.set("v.tableData", unfilteredItems);
            component.find("invoicesTable").resetSort(component.get('v.defaultSortbyColumn'), "DESC");
        }
    },
    //to get country setting of login user
    getCountrySettings : function(component, event, helper) {
        var action = component.get('c.getCountrySettings'); 
		let countrySettionObject = {};
        let enabledInstructions = [];          
        action.setCallback(this, function(response){
            var state = response.getState(); // get the response state
            if(state == 'SUCCESS') {
                 
                component.set('v.countrySettings', response.getReturnValue());
                countrySettionObject = response.getReturnValue();
                if(countrySettionObject && countrySettionObject.GC_InvoiceLink__c){
                    component.set("v.medInvoiceLinkUrl", countrySettionObject.GC_InvoiceLink__c);
                }
                if(countrySettionObject && countrySettionObject.GC_Enabled_Wire_Instruction_s__c){
                    enabledInstructions = countrySettionObject.GC_Enabled_Wire_Instruction_s__c.split(';');
                }
                if(enabledInstructions.length){
                    for(let option of enabledInstructions){
                        if(option === 'Invoices'){
                            component.set('v.Show_Invoices_Wire_Instructions',true);
                        }
                    }
                }
            }
        });
        $A.enqueueAction(action);
    },
    getInvoicePDFMobile: function(component, pdfUrl) {
        return new Promise((resolve, reject) => {
            // get parameters from URL
            var urlParams = new URLSearchParams(pdfUrl.split('?')[1]);
            var recordId = urlParams.get('recordid');
            var invoiceNum = urlParams.get('invoiceNum');
            var source = urlParams.get('source');
            var isFCC = urlParams.get('isFCC');
            var profitCode = urlParams.get('ProfitCode');
            var sourceDatabase = urlParams.get('SourceDatabase');
    
            var action = component.get("c.getPDFMobileFromHovIntegration");
            action.setParams({
            invoiceNum: invoiceNum,
                country: source,
                isFCC: isFCC,
                ProfitCode: profitCode,
                Database: source,
                recordId: recordId
            });
    
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    resolve(result);
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    reject(errors);
                }
            });
    
            $A.enqueueAction(action);
        });
    },
    getGtmInfo : function (component){
        var action = component.get('c.getAccountInfo');
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_Forms_Dealer', 
                                                dealerCustomerId: result.dealerInfo.dealerCustomerId, 
                                                dealerCode: result.dealerInfo.dealerCode,
                                                dealerName: result.dealerInfo.dealerName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }else{
                document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_Forms', 
                                                customerID: result.customerID, 
                                                companyName: result.companyName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }
            
        });
        $A.enqueueAction(action);
    }

})