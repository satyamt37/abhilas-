({
    afterScriptsLoaded: function (component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');
        
        if(contractId){
            component.set("v.contractId", contractId);
        }
        helper.getCountry(component, event, helper);
        helper.getCountrySettings(component, event, helper);
        let nlpdf = component.get("v.AmortizationPDF");
        console.log("NL Link"+ nlpdf);
        // call getAmortizationData Apex method to get the amortization data
        var actionAmort = component.get("c.getAmortizationData");
        actionAmort.setParams({
            'contractId':component.get('v.contractId')
        });
        actionAmort.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                component.set("v.pdfURL", returnValue);
                component.set("v.generatedAmortizationLink", returnValue);
                console.log("PDF URL " + component.get("v.generatedAmortizationLink"));
            }
             else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    console.log("Error message: " , errors);
                    //
                    // if (errors[0] && errors[0].message) {
                    //    // helper.postErrorToast(component, errors[0].message);
                    // }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        
        $A.enqueueAction(actionAmort);
        
        var device = $A.get("$Browser.formFactor");
        if (device == "PHONE"){ 
            component.set("v.target", "_parent");
            component.set("v.isMobile", true); 
        }
		else {
            component.set("v.isMobile", false);
        }

        if (contractId != null) {
            component.set("v.recordId", contractId);
        }
        
        var action = component.get('c.getAccountInfo');
        action.setParams({
            'contractId': component.get('v.recordId')
        });
        action.setCallback(this, function(actionResult) {
            component.set('v.serverAction', false);
            component.set('v.loaded', true);
            
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_Amortization_Dealer', 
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
                                                templateName: 'MCF_Amortization', 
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
        
    },
    openAttachment: function (component, event, helper) {
        console.log('openAttachment');
        var attachmentId = event.currentTarget;
        var id_str = attachmentId.dataset.value;

        //var pathPrefix = component.get('v.pathPrefix');
        var encodedUrl = encodeURI("/sfc/servlet.shepherd/document/download/" + id_str + "?operationContext=S1");
        window.open(encodedUrl, "_self");	
    },
    //US 10693 Begins
    amortizationScheduleLink: function (component, event, helper) {
        // show spinner
        component.set('v.loaded', false);
        var contract = component.get("v.contract");
        var amortizationErrorPage = component.get("v.amortizationErrorPage");
        var isMobile = component.get("v.isMobile");
        var generatedLink = component.get("v.generatedAmortizationLink");

        if (contract != null && amortizationErrorPage == true
            && (contract.Mod_Flag__c == true || contract.Last_Financial_Modification_Date__c != null)) {
            helper.redirectToExceptionPage($A.get('$Label.c.GP_Unable_to_process'), "Amortization schedule", component);
        }
        else {
            var pdfUrl = event.currentTarget;
            var encodedUrl = pdfUrl.dataset.value;

            if (isMobile) {
                var base64StringMobile; 
                if(generatedLink){
                    base64StringMobile = generatedLink.trim().replace(/\s/g, '');
                }

                if (!base64StringMobile || base64StringMobile === '' || base64StringMobile === 'null' || base64StringMobile === 'undefined' || base64StringMobile === 'Somethingwentwrong!') { 
                    helper.redirectToExceptionPage($A.get('$Label.c.GP_Unable_to_process'), "Amortization schedule", component);
                    return;
                }
                
                
                if (generatedLink) {
                    //window.open("data:application/pdf;base64," + generatedLink, '_self');
                    // Fix Locker Service issue for mobile download
                    var dataUrl =  generatedLink;
                    dataUrl = "data:application/pdf;base64," + dataUrl; 
                    dataUrl =  dataUrl;
                    var link = document.createElement('a');
                    link.href = dataUrl;
                    link.target = '_blank'; 
                    link.rel = 'noopener noreferrer';

                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);

                } else {
                    alert('An error occurred while generating the link. Please try again later.');
                    console.error("Generated link is not available.");
                }

            } else {
              
                if (generatedLink) {
                    var pdfName = 'Amortization.pdf';
                    var base64String = generatedLink;
                    base64String = base64String.trim().replace(/\s/g, '');
                    //get v.NLpdf attribute
                    let nlpdf = component.get("v.NLpdf");
                    if(nlpdf){
                        base64String = component.get("v.AmortizationPDF");
                        base64String = base64String.trim().replace(/\s/g, '');
                    }

                    if (!base64String || base64String === '' || base64String === 'null' || base64String === 'undefined' || base64String === 'Somethingwentwrong!') { 
                        helper.redirectToExceptionPage($A.get('$Label.c.GP_Unable_to_process'), "Amortization schedule", component);
                        return;
                    }

                    var byteCharacters = atob(base64String);
                    var byteNumbers = new Array(byteCharacters.length);
                    for (var i = 0; i < byteCharacters.length; i++) {
                        byteNumbers[i] = byteCharacters.charCodeAt(i);
                    }
                    var byteArray = new Uint8Array(byteNumbers);
                    var blob = new Blob([byteArray], {type: 'application/pdf'});                   
                    var fileURL = window.URL.createObjectURL(blob);
                    //window.open(fileURL, '_blank');
                    var link = document.createElement('a');
                    link.href = fileURL;
                    link.target = '_blank'; 
                
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);

                } else {
                    alert('An error occurred while generating the link. Please try again later.');
                    console.error("Generated link is not available.");
                }
            }
            // hide spinner
            component.set('v.loaded', true);
        }
    },
    amortizationScheduleNLLink: function (component, event, helper) {
        let ampdf = component.get("v.AmortizationPDF");
        if (!ampdf) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title: 'Error',
                message: $A.get("$Label.c.GC_AmortizationErrorMsg"),
                duration: ' 2000',
                key: 'info_alt',
                type: 'error',
                mode: 'pester'
            });
            toastEvent.fire();
        }
    },
    // US 10693 Ends
})