/**
 * @author  dbacher, salesforce.com
 * @date    8/23/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/23/18     dbacher
 */
({
	init : function(component, event, helper) {
		var contractId = _GCUtility.getURLParamValue('contractId');
		var recordId = component.get("v.recordId");
		if(contractId){
			component.set("v.contractId", contractId);
			component.set("v.recordId", contractId);
		}
		else{
			component.set("v.contractId", recordId);
		}

		helper.loadContract(component, event, helper);
	},

	submitRequest : function(component, event, helper) {
		helper.resetAttributes(component);
		var allValid = (component.find('requiredInput') || []).reduce(function (validSoFar, inputCmp) {
			inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, true);

		if (allValid) {
			var action = component.get("c.sendRequest");
			action.setParams({
				throughDateString: component.get("v.throughDate"),
				payoffReason: component.get("v.payoffReason"),
				contract: component.get("v.contractSimpleRecord"),
			});
            //rmeda ALM 2592 setting serveraction to show spinner symbol while the page is loading.        
			component.set("v.serverAction",true);
			action.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    if (result.isSuccess) {
                        console.log("The Response2: "+JSON.stringify(result));
                        
                        //Prepare a string with response details - //Teja#OOct15 - START
                        var detailsInString = "";                        
                        detailsInString = 'lateChrgs,'+result.detailedResult.contractLateCharges;
                        detailsInString = detailsInString + ';' + 'openItems,'+result.detailedResult.contractOpenItems;                    
                        detailsInString = detailsInString + ';' + 'payoffPerDiem,'+result.detailedResult.contractPayoffPerDiem;
                        detailsInString = detailsInString + ';' + 'procsFee,'+result.detailedResult.contractProcessingFee;
                        detailsInString = detailsInString + ';' + 'ppf,'+result.detailedResult.contractPPF;
                        detailsInString = detailsInString + ';' + 'salesTx,'+result.detailedResult.contractSalesTax;
                        detailsInString = detailsInString + ';' + 'tmr,'+result.detailedResult.contractTMR;                    
                        detailsInString = detailsInString + ';' + 'hstTax,'+result.detailedResult.hstTax;
                        detailsInString = detailsInString + ';' + 'gstTax,'+result.detailedResult.gstTax;
                        detailsInString = detailsInString + ';' + 'pstTax,'+result.detailedResult.pstTax;
                        detailsInString = detailsInString + ';' + 'payOffDate,'+result.detailedResult.contractPayoffDateInStr;
                        detailsInString = detailsInString + ';' + 'payOff,'+result.detailedResult.contractPayoff;
                        //Setting LockBoxAddressDetails
                        detailsInString = detailsInString + ';' + 'lckBxAdrsL1,'+result.detailedResult.lockBoxAddressLineOne;
                        detailsInString = detailsInString + ';' + 'lckBxAdrsL2,'+result.detailedResult.lockBoxAddressLineTwo;
                        detailsInString = detailsInString + ';' + 'lckBxCty,'+result.detailedResult.lockBoxCity;
                        detailsInString = detailsInString + ';' + 'lckBxSP,'+result.detailedResult.lockBoxStateProvince;
                        detailsInString = detailsInString + ';' + 'lckBxPC,'+result.detailedResult.lockBoxPostalCode;                        
                        detailsInString = detailsInString + ';' + 'currencyCode,'+result.detailedResult.currency_x; 
                        //Mailing Address Details 
                        detailsInString = detailsInString + ';' + 'ma_Details,'+'MA';
                        detailsInString = detailsInString + ';' + 'ma_cusName,'+result.detailedResult.customerName;
                        detailsInString = detailsInString + ';' + 'ma_adrsLine1,'+result.detailedResult.mailingAddressLineOne;
                        detailsInString = detailsInString + ';' + 'ma_city,'+result.detailedResult.mailingCity;
                        detailsInString = detailsInString + ';' + 'ma_stProv,'+result.detailedResult.mailingStateProvince;
                        detailsInString = detailsInString + ';' + 'ma_PC,'+result.detailedResult.mailingPostalCode;
                        
                        if(result.detailedResult != null || result.detailedResult != Undefined){
                            detailsInString = detailsInString + ';' + 'details,'+'NOTNULL';
                        }else{
                            detailsInString = detailsInString + ';' + 'details,'+'NULL';
                        }
                        /* S P
                        if(detailsInString.includes('&')){
                        	detailsInString = detailsInString.replace('&','%26');
                        }
                        if(detailsInString.includes('#')){
                        	detailsInString = detailsInString.replace('#','%23');
                        }
                         */
                    	var errors = result.ErrorReturn; //Object Form  //string.valueOf(storedErrors)
                         try{
                           var encodedDetails = encodeURIComponent(detailsInString);
                       }catch(e){
                           console.log('e.message'+e.message);
                       }
                        console.log("detailsInString*** "+ detailsInString);
                        
                       // Redirecting to the correct url depending on the environment used as PROD URL needs /north-america/ appended to it - ALM 2769 - SM
                          if(window.location.pathname.split('/')[1] == 'mycatfinancial'){ 
                              console.log('Test code executed');
                        component.set("v.pdfUrlEnglish", "/CP_Buyout?renderAs=PDF&pdf_default=true"
							+ "&contractId=" + component.get("v.contractId")
							+ "&reason=" + component.get("v.payoffReason")
							+ "&validThrough=" + component.get("v.throughDate")
                            + "&isFirstTime=" + "false"
                            + "&detailsInString=" + encodedDetails
							+ "&errors=" + errors
                            + "&type=pdf"
                                      
                                     ); //Teja#Oct15

						component.set("v.pdfUrlSpanish", "/CP_Buyout?renderAs=PDF&localeFromScreen=true"
							+ "&contractId=" + component.get("v.contractId")
							+ "&reason=" + component.get("v.payoffReason")
							+ "&validThrough=" + component.get("v.throughDate")
							+ "&isFirstTime=" + "false"
                            + "&detailsInString=" + encodedDetails
							+ "&errors=" + errors  
                            + "&type=pdf"
                                     ); //Teja#Oct15 - END
                          }
                        else
                        {
                            console.log('Prod code executed');
                            component.set("v.pdfUrlEnglish", "/north-america/CP_Buyout?renderAs=PDF&pdf_default=true"
							+ "&contractId=" + component.get("v.contractId")
							+ "&reason=" + component.get("v.payoffReason")
							+ "&validThrough=" + component.get("v.throughDate")
                            + "&isFirstTime=" + "false"
                            + "&detailsInString=" + encodedDetails
							+ "&errors=" + errors
                            + "&type=pdf"
                                      
                                     ); //Teja#Oct15

						component.set("v.pdfUrlSpanish", "/north-america/CP_Buyout?renderAs=PDF&localeFromScreen=true"
							+ "&contractId=" + component.get("v.contractId")
							+ "&reason=" + component.get("v.payoffReason")
							+ "&validThrough=" + component.get("v.throughDate")
							+ "&isFirstTime=" + "false"
                            + "&detailsInString=" + encodedDetails
							+ "&errors=" + errors  
                            + "&type=pdf"
                                     ); //Teja#Oct15 - END
                        }
						component.set("v.dataWrapper", result);
                    }
                    else {
                        if (result.message) {
                            helper.postErrorToast(component, result.message);
                        }
                    }
				}
				else if (state === "ERROR") {
                    console.log("Error Occurred**");
					var errors = response.getError();
					var errorMessage = '';
					if (errors) {
						for(var i = 0; i < errors.length; i++){
							if (errors[i] && errors[i].message) {
								errorMessage += errors[i].message;
							}
						}
					}
					else {
						console.log("Unknown error");
					}

					helper.redirectToExceptionPage(component, errorMessage, "Payoff or Disposed Contract");
				}
				else{
					helper.redirectToExceptionPage(component, null, "Payoff or Disposed Contract");
				}
                //rmeda ALM 2592 setting serveraction to hide spinner symbol after the page is loaded completely.
            	component.set("v.serverAction",false);
			});
			$A.enqueueAction(action);
		}
	},

	showSpinner: function(component, event, helper) {
		component.set("v.isSpinner",true);
	},

	hideSpinner: function(component, event, helper) {
		component.set("v.isSpinner",false);
	},
})