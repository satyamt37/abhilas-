({
	afterScriptsLoaded : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
		if (device == "PHONE"){ 
            var isAndroid = $A.get("$Browser.isAndroid");
            component.set("v.isAndroid", isAndroid);
            component.set("v.isMobile", true);
        }
		else {
            component.set("v.isMobile", false);
        }
        
        var contractId = _GCUtility.getURLParamValue('contractId');
		if(contractId != null){
			component.set("v.contractId", contractId);
		}
		helper.checkNRLA(component, event, helper);
		helper.loadAccount(component, event, helper);
		var action = component.get('c.getAccountInfo');
        action.setParams({
            'contractId': component.get('v.contractId')
        });
		action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_TaxLetter_Dealer', 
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
                                                templateName: 'MCF_TaxLetter', 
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

	handleDateChange: function (component, event, helper) {
		component.set("v.selectedYear", event.getParam("year"));
		component.set("v.selectedMonth", event.getParam("month"));
		var disableGenerateButton = (event.getParam("year") == '' || event.getParam("month") == '');
		component.set("v.disableGenerateButton", disableGenerateButton);
	},
	
	generateLetter: function (component, event, helper) {
		helper.generateLetter(component, event, helper);
	},
	
	openLetter: function (component, event, helper) {
		// fixing android 12/18/25 
        // 
        if(component.get("v.isMobile")){ 
            var dataUrl =  component.get('v.pdfURL'); 
            dataUrl = "data:application/pdf;base64," + dataUrl; 
            dataUrl =  dataUrl;
            console.log('dataUrl --> ', dataUrl);
            const a = document.createElement('a');
            a.href = dataUrl;
            a.target = '_blank';
            a.rel = 'noopener noreferrer';
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
        }else{
            var url = component.get("v.pdfURL");
            
            var base64String = url; 
            var byteCharacters = atob(base64String);
            var byteNumbers = new Array(byteCharacters.length);
            for (var i = 0; i < byteCharacters.length; i++) {
                byteNumbers[i] = byteCharacters.charCodeAt(i);
            }
            var byteArray = new Uint8Array(byteNumbers);
            var blob = new Blob([byteArray], {type: 'application/pdf'});                   
            var fileURL = window.URL.createObjectURL(blob);
          
            // Create a link element, and then 'click' it to trigger the download and avoid
            // locker serivices issues
            var link = document.createElement('a');
            link.href = fileURL;
            link.target = '_blank'; 
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
       
       
	}
})