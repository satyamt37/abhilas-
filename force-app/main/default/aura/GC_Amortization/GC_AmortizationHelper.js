({
        getContractData: function (component, event, helper) {
            var action = component.get("c.getContractDetails");
            var contractId = component.get("v.contractId");
            
            if (contractId != "") {
                action.setParams({ contractId: contractId });
                action.setCallback(this, function (response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var results = response.getReturnValue();
                        component.set("v.contract", results);
                    } else {
                        component.find('notifLib').showToast({
                            "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                      
                });
                $A.enqueueAction(action);
            }
        },
    	getCountry: function (component, event, helper) {
			var action = component.get("c.getCountry");
			action.setCallback(this, function(actionResult) {
				var results = actionResult.getReturnValue();
				console.log('Current User Country#########', results);
				component.set('v.userCountry', results);
			});
			$A.enqueueAction(action);
		},
        // },//SP 10_01 Begins
        getCustomerInvoiceDoc: function (component) {
            var action = component.get("c.getCustomerInvoice");
            action.setParams({});
            action.setCallback(this, function (actionResult) {
                var results = actionResult.getReturnValue();
                component.set("v.attachments", results);
            });
            $A.enqueueAction(action);
        },//SP 10_01 ends

        // Added for US 10693
        redirectToExceptionPage: function (errMsg, purpose, component) {
            var errMsgParam = "errMsg=" + errMsg;
            var purposeParam = "purpose=" + purpose;
            //var url = "/ammortisationscheduleerror?" + errMsgParam + "&" + purposeParam;

            var action = component.get("c.getUrlToRedirect");
            action.setCallback(this, function (actionResult) {
                var result = actionResult.getReturnValue();
                var url = result + errMsgParam + "&" + purposeParam;
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    'url': url
                });
                urlEvent.fire();
            });
            $A.enqueueAction(action);
        },
        //to get country setting of login user
        getCountrySettings: function (component, event, helper) {
            var action = component.get('c.getCountrySettings');
            let countrySettingObject = {};
            let enabledInstructions = [];
            action.setCallback(this, function (response) {
                var state = response.getState(); // get the response state
                if (state == 'SUCCESS') {

                    component.set('v.countrySettings', response.getReturnValue());
                    countrySettingObject = response.getReturnValue();
                    if (countrySettingObject && countrySettingObject.GC_Enable_Amortization_Error_Page__c == true) {
                        component.set('v.amortizationErrorPage', true);
                    }
                    else {
                        component.set('v.amortizationErrorPage', false);
                    }
                }
                let countryval = '';
                console.log('amortview--->' + countrySettingObject.Amort_View__c);
                
                if (countrySettingObject.Amort_View__c == 'NL_amort') {
                    countryval = 'NL';
                    component.set("v.NLpdf", true);
                } else {
                    countryval = '';
                }

                // Moved from getPathPrefix both methods (getcustomerInvoiceDoc and getContractData)
                helper.getCustomerInvoiceDoc(component);
                helper.getContractData(component, event, helper);
                
                if (countryval == 'NL') {
                    console.log('Nl Invoice');
                    helper.getNLCustomerInvoice(component);
                } 

                // TO-DO Remove the path prefix call
                //helper.getPathPrefix(component, event, helper, countryval);
            });
            $A.enqueueAction(action);
        },// US 10693 ends

        getNLCustomerInvoice: function (component, event, helper) {
            try {
                console.log("NL ");
                var action = component.get("c.getNLCustomerInvoice");
                var contractId = component.get("v.contractId");
                let errormsg;
                action.setParams({ contractId: contractId });
                action.setCallback(this, function (actionResult) {
                    var results = actionResult.getReturnValue();
                    console.log("NL Results "+results);
                    if (results == 'Something Went Wrong!') {
                        errormsg = 'PDF is not available for this contract';
                    } else if (results == 'Contract not found!') {
                        errormsg = 'Contract not found!';
                    } else {
                        console.log("NL 1 ");
                        component.set("v.NLpdf", true);
                        component.set("v.AmortizationPDF", results);
                        component.set("v.generatedAmortizationLink", results);
                        //console.log(" NL1 PDF URL: " + component.get("v.AmortizationPDF"));
                    }
                    component.set('v.loaded', !component.get('v.loaded'));
                        
                });
                $A.enqueueAction(action); 
            } catch (error) {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error',
                    message: error,
                    duration:' 2000',
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
            }
        }

    })