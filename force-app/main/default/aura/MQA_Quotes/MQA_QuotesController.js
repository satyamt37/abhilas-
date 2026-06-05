({
	init: function(component, event, helper) {
		helper.setColumns(component, event, helper);
		helper.getDataContent(component, event, helper);
		component.set('v.Data', component.get('v.activeTableData'));
         var action = component.get('c.getCSFunction');
        action.setCallback(this, function (response) {
            var state = response.getState();            
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                component.set("v.showcsFunc",results);
            }
             });

        $A.enqueueAction(action);   
        
	},

	loadData: function(component, event, helper) {
		var section = event.currentTarget.dataset.section;

		component.set("v.isActive", section == 'active');
		component.set("v.activeLink", section);
		helper.setSection(component, event, helper)
	},

	setSection: function(component, event, helper) {
		helper.setSection(component, event, helper);
	},

	handleRowAction : function(component, event, helper) {
        //console.log("handleRowAction called ");
        
		var action = event.getParam("action").name;
        
        //console.log("handleRowAction called " +action);
		var row = event.getParam("row");
		var tableId = event.getParam("tableIdentifier");
		if(tableId == 'quotesTable') {
			switch (action) {
				case 'viewRecord':
					helper.gotoURL('/account/' + row.accountId);
					break;
				case 'send_quote_letter':
					component.set("v.oppId", row.quoteId);
					component.set('v.showSendQuoteModal', true);
                    
                    var findcomp = component.find('sendquotecmp');
        			findcomp.formURL();
                    
					break;
                   //US12852 Changes begin
                case 'ViewQuoteSummary':
                    var spinner = component.find("mySpinner");
                    $A.util.removeClass(spinner, "slds-hide");
                    var action = component.get('c.viewQuoteLetter');
                    action.setParams({
                        oppId: row.quoteId,
                        language : 'en_US'
                    });
                    action.setCallback(this, function (response) {
                        var state = response.getState(); 
                        //console.log('state -->' +state)
                        if (state === "SUCCESS") {
                            // alert('67') 
                            //var newWindow = window.open();
                            //newWindow.location = response.getReturnValue();
                           // window.open(window.location.origin + '/mycatfinancial/servlet/servlet.FileDownload?file='+response.getReturnValue()+'&amp;type=pdf' );
                           
                            //document.getElementById("btnClick").click()
                            //
                             var device = $A.get("$Browser.formFactor");
                             // alert('device-' +device); 
                            if(device == 'DESKTOP' ) {
                                setTimeout(() => {
                                    window.open(response.getReturnValue(), '_blank');
                                }) 
                                }else{
                                    setTimeout(() => {
                                    window.open(response.getReturnValue(), '_top');
                                })
                                }
     /*if (typeof (window.open) == "function") {
        window.open("http://www.stackoverflow.com");
    }
    else {
        window.location.href = "http://www.stackoverflow.com";
    }*/
                       // window.open(   response.getReturnValue());
                           
                            /* var byteCharacters = atob(response.getReturnValue());
                            var byteNumbers = new Array(byteCharacters.length);
                            for (var i = 0; i < byteCharacters.length; i++) {
                                byteNumbers[i] = byteCharacters.charCodeAt(i);
                            }
                            var byteArray = new Uint8Array(byteNumbers);
                            var file = new Blob([byteArray], { type: 'application/pdf;base64' });
                            var fileURL = URL.createObjectURL(file);
                            window.open(fileURL);*/
                            
                            var spinner = component.find("mySpinner");
                            $A.util.addClass(spinner, "slds-hide");
                            
                        }
                        else { 
                            //console.log('error -->' );
                            //console.log('state -->' +response.getError())
                            
                            component.find('notifLib').showToast({
                                "message": response.getError(),
                                "variant": "error",
                                "mode": "dismissable"
                            });
            }
                    });
                    
        $A.enqueueAction(action);  
                    
                    
                    break; 		//US12852 Changes ends

                case 'edit':
					helper.gotoURL('/mqa-create-quote?id=' + row.quoteId);
					break;
				case 'final_quote':
                    //Check if recordId exists, use that if it does, otherwise set accountId from row
                    if(component.get('v.recordId')) {
						component.set("v.accountId", component.get('v.recordId'));
                    } else {
                        component.set("v.accountId", row.accountId);
                    }
                    component.set("v.oppId", row.quoteId);
                    helper.validateAddress(component, component.get("v.accountId"));
					break;
			}
		}
	},

	newQuote : function(component, event, helper) {
		helper.gotoURL('/mqa-create-quote?accountId='+component.get('v.recordId'));
	},

	openEditAccountModal : function(component, event, helper) {
		component.set('v.showEditAccountModal', true);
	},

	refreshAccount : function(component, event, helper) {
		if(!component.get('v.showEditAccountModal')){
			component.find('forceRecord').reloadRecord(true);
		}
	},
    
    handleAddressModalClose : function(component, event, helper) {
		var opportunityId = event.getParam("opportunityId");
        helper.gotoURL('/mqa-final-quote?id=' + opportunityId);

    }
})