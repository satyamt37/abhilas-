({
	getApplicationsData: function (component, event, helper, datePeriod,dealerCode) {
		// Moving Date Filter to train - 4/10
		var action = component.get("c.getAndFilterApplicationsByDealerAccountId");
		// Set up the callback
		component.set('v.IsLoading', true);
		// Added as part of UserStory#88191
		action.setParams({dealerCode: dealerCode, datePeriod : datePeriod});
		//action.setParams({ datePeriod : datePeriod });
		action.setCallback(this, function (actionResult) {
			component.set('v.IsLoading', false);

			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
                console.log("~~~ results ~: "+JSON.stringify(results));
				//added to set view oca link disable that is control through record.disable
				results.forEach(function (record) {
				//	record.disabled = !record.isJoint; 
                record.disabled = !(record.DealertermsAccepted === "Yes"); // Disable if false  //Adding this as part of story #56454 changes
                record.disable = (record.status === "Primary Application" || record.status === "In Process" || record.disabled === true); 
                record.disableLicense = (record.disable === true || record.hasLicenseFile === false);  // Adding these changes as part of story #62492 Krishna Sanka 
				record.disableCoapp = (record.coowners.length === 0 || (record.status === "In Process")); // US#41536 - Disable if no co-apps
				//US#41536 - Transform the co-applicant data into needed format
				helper.transformCoAppData(component, record);
				});
				component.set("v.tableData", results);
				
			} else {
				component.set("v.tableData", []);
				component.set("v.unfilteredItems", []);
				helper.showExceptionToast(component);
			}
		});
		$A.enqueueAction(action);
		//console.log("table data: " + component.get("v.tableData"));
	},

	showExceptionToast: function (component) {
		component.find('notifLib').showToast({
			"message": $A.get("$Label.c.Error_occured_processing_request"),
			"variant": "error",
			"mode": "dismissable"
		});
	},

	navigate: function (component, event, row) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": '/account/' + row.id
		});
		urlEvent.fire();
	},
   
       
	setOtherDataTableColumns: function (component) {
	component.set('v.Columns', [
			{
				label: $A.get("$Label.c.GP_Name"),
				fieldName: 'customerName',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
			{
				label: $A.get("$Label.c.GC_OCA_Business_Type"),
				fieldName: 'businessType',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
			{
				label: $A.get("$Label.c.GC_OCA_CA_OCA_Name"),
				fieldName: 'ocaName',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},{
					label: $A.get("$Label.c.GC_OCA_OCAType"),
					fieldName: 'recordType',
					type: 'string',
					sortable: true,
                	initialWidth: 112
				},
			{
				label: $A.get("$Label.c.GC_CA_Status"),
				fieldName: 'status',
				type: 'string',
				sortable: true,
                initialWidth: 112,
				cellAttributes: {
					class: {
						fieldName: 'cssClassName'
					}
				}
			},
			{
				label: $A.get("$Label.c.GC_OCAStatus_Submitted"),
				fieldName: 'submittedOn',
				type: 'date',
                initialWidth: 112,
				typeAttributes: {
					timeZone: "GMT"
				},
				sortable: true
			},
            
            //Adding this as part of story #56454 changes
            	{
				label: $A.get("$Label.c.GC_OCA_Dealer_Terms_Accepted"),
				fieldName: 'DealertermsAccepted',
				type: 'string',
                initialWidth: 112,
				sortable: true
			},
           //End of #56454 changes
			{
				label: $A.get("$Label.c.GC_OCA_PDF"),            
				type: 'button',
				sortable: true,
				fieldName: "view_oca",
                initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_CA_View_OCA"),
					fieldName: 'view_oca',
					name: 'viewRecord',
					title: {
						fieldName: 'view_oca'
					},
					disabled: {
						fieldName:'disable' 
					},
					value: {
						fieldName: 'view_oca'
					},
					variant: 'base',
					class:'underline',
                    value:"view-oca",
                    
				}
			},
            //Adding this as part of story #56454 changes
            {
				label: $A.get("$Label.c.GC_OCA_Dealer_tcs"),            
				type: 'button',
				sortable: true,
                initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_View_Acceptance"),
					name: 'viewAcceptance',
					 disabled: {
						fieldName:'disabled' 
					 },
					variant: 'base',
					class:'underline',
                    //value:"view-oca",
                    
				}
			},
             //End of #56454 changes
 			{
				label: $A.get("$Label.c.GC_Customer_Name"),
				fieldName: 'primaryName',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
             // Adding these changes as part of story #62492 Krishna Sanka
            {
				label: $A.get("$Label.c.GC_OCA_Dealertable_License"),             
				type: 'button',
				sortable: true,
                initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_Dealertable_View_License"),
					name: 'viewLicense',
					  disabled: {
					 	fieldName:'disableLicense' 
					  },
					variant: 'base',
					class:'underline',
                    //value:"view-oca",
                    
				}
			},   //// 4/10/2025 this is part of may release - we will uncomment and create before may release - Krishna Sanka
            //End of Changes #62492
            
            {
				label:  $A.get("$Label.c.GC_OCA_Previous_Street"),
				fieldName: 'address',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
            {
				label: $A.get("$Label.c.GC_OCA_Field_Label_Phone"),
				fieldName: 'phoneNumber',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
            {
				label: $A.get("$Label.c.GC_OCA_Field_Label_Email"),
				fieldName: 'email',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
			// US#41536 start - new column for co-applicant data
			{
				label: $A.get("$Label.c.GC_OCA_Coapps"),
				type: 'button',
				sortable: true,
                initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_View_Coapps"),
					name: 'viewCoapps',
					disabled: {
						fieldName:'disableCoapp' 
					},
					variant: 'base',
					class:'underline'
				}
			} // 4/14/2025 - uncommenting for May - Sophie Wardick. 4/10/2025 this is part of may release - we will uncomment and create before may release - Krishna Sanka
			// US#41536 end
		]);
	},
	setUSDataTableColumns: function (component) {
	component.set('v.Columns', [
			{
				label: $A.get("$Label.c.GP_Name"),
				fieldName: 'customerName',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},
			{
				label: $A.get("$Label.c.GC_OCA_Business_Type"),
				fieldName: 'businessType',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},
			{
				label: $A.get("$Label.c.GC_OCA_CA_OCA_Name"),
				fieldName: 'ocaName',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},{
					label: $A.get("$Label.c.GC_OCA_OCAType"),
					fieldName: 'ocaType',
					type: 'string',
					sortable: true,
					initialWidth: 150,
					wrapText: true
				},
			{
				label: $A.get("$Label.c.GC_CA_Status"),
				fieldName: 'status',
				type: 'string',
				sortable: true,
				initialWidth: 112,
				cellAttributes: {
					class: {
						fieldName: 'cssClassName'
					}
				}
			},
			{
				label: $A.get("$Label.c.GC_OCAStatus_Submitted"),
				fieldName: 'submittedOn',
				type: 'date',
				initialWidth: 112,
				typeAttributes: {
					timeZone: "GMT"
				},
				sortable: true
			},
			//Adding this as part of story #56454 changes
			{
				label: $A.get("$Label.c.GC_OCA_Dealer_Terms_Accepted"),
				fieldName: 'DealertermsAccepted',
				type: 'string',
				initialWidth: 112,
				sortable: true
			},
			//End of #56454 changes
			{
				label: $A.get("$Label.c.GC_OCA_PDF"),
				type: 'button',
				sortable: true,
				fieldName: "view_oca",
				initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_CA_View_OCA"),
					fieldName: 'view_oca',
					name: 'viewRecord',
					title: {
						fieldName: 'view_oca'
					},
					disabled: {
						fieldName:'disable'
					},
					value: {
						fieldName: 'view_oca'
					},
					variant: 'base',
					class:'underline',
					value:"view-oca"
				}
			},
			//Adding this as part of story #56454 changes
			{
				label: $A.get("$Label.c.GC_OCA_Dealer_tcs"),
				type: 'button',
				sortable: true,
				initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_View_Acceptance"),
					name: 'viewAcceptance',
					disabled: {
						fieldName:'disabled'
					},
					variant: 'base',
					class:'underline'
				}
			},
			//End of #56454 changes
			{
				label: $A.get("$Label.c.GC_Customer_Name"),
				fieldName: 'primaryName',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},
			// Adding these changes as part of story #62492 Krishna Sanka
			{
				label: $A.get("$Label.c.GC_OCA_Dealertable_License"),
				type: 'button',
				sortable: true,
				initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_Dealertable_View_License"),
					name: 'viewLicense',
					disabled: {
						fieldName:'disableLicense'
					},
					variant: 'base',
					class:'underline'
				}
			},
			//End of Changes #62492
			{
				label: $A.get("$Label.c.GC_OCA_Previous_Street"),
				fieldName: 'address',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},
			{
				label: $A.get("$Label.c.GC_OCA_Field_Label_Phone"),
				fieldName: 'phoneNumber',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},
			{
				label: $A.get("$Label.c.GC_OCA_Field_Label_Email"),
				fieldName: 'email',
				type: 'string',
				sortable: true,
				initialWidth: 112
			},
			// US#41536 start - new column for co-applicant data
			{
				label: $A.get("$Label.c.GC_OCA_Coapps"),
				type: 'button',
				sortable: true,
				initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_View_Coapps"),
					name: 'viewCoapps',
					disabled: {
						fieldName:'disableCoapp'
					},
					variant: 'base',
					class:'underline'
				}
			}
			// US#41536 end
		]);
	},
    setAUDataTableCloumns: function (component) {
        component.set('v.Columns', [
			{
				label: $A.get("$Label.c.GP_Name"),
				fieldName: 'customerName',
				type: 'string',
				sortable: true,
                initialWidth: 112
				
			},
			{
				label: $A.get("$Label.c.GC_OCA_CA_OCA_Name"),
				fieldName: 'ocaName',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
			{
				label: 'OCA Type',
				fieldName: 'ocaType',
				type: 'string',
				sortable: true,
				initialWidth: 150,
				wrapText: true
			},
			{
				label: $A.get("$Label.c.GC_CA_Status"),
				fieldName: 'status',
				type: 'string',
				sortable: true,
                initialWidth: 112,
				cellAttributes: {
					class: {
						fieldName: 'cssClassName'
					}
				}
			},
			{
				label: $A.get("$Label.c.GC_OCAStatus_Submitted"),
				fieldName: 'submittedOn',
				type: 'date',
                initialWidth: 112,
				typeAttributes: {
					timeZone: "GMT"
				},
				sortable: true
			},
            
           //End of #56454 changes
			{
				label: $A.get("$Label.c.GC_OCA_PDF"),            
				type: 'button',
				sortable: true,
				fieldName: "view_oca",
                initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_CA_View_OCA"),
					fieldName: 'view_oca',
					name: 'viewRecord',
					title: {
						fieldName: 'view_oca'
					},
					
					value: {
						fieldName: 'view_oca'
					},
					variant: 'base',
					class:'underline',
                    value:"view-oca",
                    
				}
			},
 			{
				label: $A.get("$Label.c.GC_Customer_Name"),
				fieldName: 'primaryName',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
            
            {
				label:  $A.get("$Label.c.GC_OCA_Previous_Street"),
				fieldName: 'address',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
            {
				label: $A.get("$Label.c.GC_OCA_Field_Label_Phone"),
				fieldName: 'phoneNumber',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
            {
				label: $A.get("$Label.c.GC_OCA_Field_Label_Email"),
				fieldName: 'email',
				type: 'string',
				sortable: true,
                initialWidth: 112
			},
			// US#41536 start - new column for co-applicant data
			{
				label: $A.get("$Label.c.GC_OCA_Coapps"),
				type: 'button',
				sortable: true,
                initialWidth: 112,
				typeAttributes: {
					label: $A.get("$Label.c.GC_OCA_View_Coapps"),
					name: 'viewCoapps',
					disabled: {
						fieldName:'disableCoapp' 
					},
					variant: 'base',
					class:'underline'
				}
			} // 4/14/2025 - uncommenting for May - Sophie Wardick. 4/10/2025 this is part of may release - we will uncomment and create before may release - Krishna Sanka
			// US#41536 end
		]);
    },
	// Added as part of UserStory#88191
	SetDealer: function (component, event, helper) {
	var action = component.get("c.getDealerLocation");
        action.setCallback(this, function (actionResult) {
            var state = actionResult.getState();
            if (state === "SUCCESS") {
                var results = actionResult.getReturnValue();
                //console.log(`~~~ Dealer Location ${JSON.stringify(results)}`);
	var options = [];
       if (results) {
			options.push({
        		label: 'All',
        		value: 'All'
    			});
           results.forEach(function(acc) {
               options.push({
                   label: acc.Name,
                   //value: acc.Id
				   value: acc.Name
               });
           });
       }
//console.log('~~~ Dealer options '+JSON.stringify(options));
           	component.set("v.listOfDealerCode", options);
        	}
        });
        $A.enqueueAction(action);
	},
	
    SetDataTableColumns: function (component, event, helper) {
        var joinApp = component.get("v.isJointApp");
        
        var action = component.get("c.getUserInfo");
        action.setCallback(this, function (actionResult) {
            var state = actionResult.getState();
            if (state === "SUCCESS") {
                var results = actionResult.getReturnValue();
                console.log(`~~~ user info is ${JSON.stringify(results)}`);
            if(results.Portal_Country__c == 'AU'){
                helper.setAUDataTableCloumns(component);
            }
            else if(results.Portal_Country__c == 'US'){
                helper.setUSDataTableColumns(component);
            }
            else{
                helper.setOtherDataTableColumns(component);
            	}
        	}
        });
        $A.enqueueAction(action);
        
        
    },

	SetDataTableSearchColumns: function (component, event, helper) {
		component.set('v.additionalSearchColumns', [{
				fieldName: 'customerName',
				type: 'string'
			},
			{
				fieldName: 'ocaName',
				type: 'string'
			},
			{
				fieldName: 'status',
				type: 'string'
			},
			{
				fieldName: 'submittedOn',
				type: 'date'
			}
		]);
	},
	//added by ankita
	PrintDealerPDF: function (component, event, row, helper) {
		// have a callback here same as Print Application
		//console.log("I am here");
		component.set('v.IsLoading', true);

		var printAppAction = component.get("c.generateDealerPdf");
		//console.log("printAppAction" + printAppAction);
		var currentUser = component.get('v.user');
		var currentOca = component.get('v.onlineCreditApp');
		//console.log("countryLocale=" + currentUser.Portal_Language__c);
		//console.log("oca=" + currentOca);
		var primaryLetterType = '';
		printAppAction.setParams({
			ocaID: row.ID,
			locale: currentUser.Portal_Language__c

		});

		printAppAction.setCallback(this, function (response) {
			component.set('v.IsLoading', false);
			//console.log("I am printAppApplication");
			var state = response.getState();
			if (state === "SUCCESS") {
				//console.log("state =" + state);

				//console.log(state);

				//window.open("", "myUniqueWindow");
				var document = response.getReturnValue();
				//console.log("document =" + document);
				if (document.docPublicUrl != null)

					window.open(document.docPublicUrl, "myUniqueWindow");
				//window.open(document.docPublicUrl, "_blank");
				else {
					//console.log('PDF generation error');

					var toastEvent = $A.get("e.force:showToast");
					toastEvent.setParams({
						title: 'Error Message',
						message: 'Failed to Generate PDF, please try after sometime',
						type: 'error',
						mode: 'pester'
					});
					toastEvent.fire();
				}

			} else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " +
						//	 errors[0].message);
					}
				} else {
					//console.log("Unknown Error");
				}
			}
		});
		$A.enqueueAction(printAppAction);
	},

	setRunningUserValue: function (component, event, helper) {
		var isGuestUserAction = component.get("c.getRunningUser");
		//console.log('in parent init');
		isGuestUserAction.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
                //console.log('state=='+state);
				var user = response.getReturnValue();
				component.set("v.user", user.returnedUser);
			}
		});
		$A.enqueueAction(isGuestUserAction);
	},
	// fetch the active OCA for the running user
	setOCAInstanceValue: function (component, event, helper, row) {

		if (typeof row == undefined || row == null) {
			return;
		}
		var getApplicationAction = component.get("c.getApplicationByID");
		//console.log('check row id-- ' + row.ID);
		getApplicationAction.setParams({
			ocaID: row.ID
		});
		getApplicationAction.setCallback(this, function (response) {
           
			var state = response.getState();
			//console.log('state-- ' + state);
			if (state === "SUCCESS") {
				var returnVal = response.getReturnValue();
				//console.log(' is credit application value--' + JSON.stringify(returnVal));
				component.set("v.onlineCreditApp", returnVal.oca);
				//console.log('row' + row);
				//console.log('onlineCreditApp' + component.get("v.onlineCreditApp"));
                
				helper.PrintDealerPDF(component, event, row, helper);
			}

		});
		$A.enqueueAction(getApplicationAction);
	},
    // Modal popup Code start  by Rohit
    openModel: function(component, event, helper) {
        // Set isModalOpen attribute to true
        component.set("v.isModalOpen", true);
    },

	// US#41536 start - new modal for co-applicant data
	openCoAppModal: function(component, event, helper) {
        // Set isModalOpen attribute to true
        component.set("v.isCoAppModalOpen", true);
    },
    // US#41536 end

  //Adding this as part of story #56454 changes  
   openVFPage: function (component, row) {
    console.log('row id', row.ID);
    var ocaId = row.ID;
    
   if (ocaId == '' || ocaId == undefined) {
        console.error("OCA ID is missing!");
        return;
    }

    var action = component.get("c.getPathPrefix");
    action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var prefix = response.getReturnValue();
            console.log("Site Prefix:", prefix);

            var vfPageUrl = prefix + '/apex/GC_OCA_Dealer_Model_Append?Id=' + ocaId;
            window.open(vfPageUrl, '_blank');
        } else {
            console.error("Failed to get path prefix.");
        }
    });
    $A.enqueueAction(action);
},
   //End of #56454 changes

/** viewLicense: function(component, row) {
    var action = component.get("c.getLicenseFileUrl");
    action.setParams({ ocaId: row.ID });

    action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var fileUrl = response.getReturnValue();
            if (fileUrl) {
                window.open(fileUrl, '_blank'); // Open file preview in new tab
            } else {
                this.showToast("No License File", "No license file found for this application.", "warning");
            }
        } else {
            var errors = response.getError();
            var errorMsg = "Error retrieving license file.";
            if (errors && errors[0] && errors[0].message) {
                errorMsg += " " + errors[0].message;
            }
            this.showToast("Error", errorMsg, "error");
        }
    });

    $A.enqueueAction(action);
}, **/
    
     // Adding these changes as part of story #62492 Krishna Sanka
        viewLicense: function(component, row) {
    var action = component.get("c.getLicenseImageUrls");
    action.setParams({ ocaId: row.ID });

    action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var result = response.getReturnValue();
			if (result.isHeapSizeError) {
                this.showToastError("Warning", result.errorMessage);
            } else if (result.isImageNotFound) {
                this.showToastError("Info", result.errorMessage);
            } else if (result.imageUrls && result.imageUrls.length > 0) {
                component.set("v.licenseUrls", result.imageUrls);
                component.set("v.isLicenseModalOpen", true);
            } else {
                this.showToastError("Info", "No license images found.");
            }
        } else {
            this.showToastError("Error", "Failed to retrieve license images.");
        }
    });

    $A.enqueueAction(action);
},
    showToastError: function(errorType,message){
    	var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
            title: 'Error Message',
            message: message,
            type: errorType,
            mode: 'dismissable'
        });
        toastEvent.fire();
	},
 	//End of Changes #62492
   
   // US#41536 start - Populate the co-applicant data 
   	setCoApplicantData: function (component, row) {
		//console.log('setCoApplicantData Row: ' + JSON.stringify(row.coowners));
		component.set("v.coAppTableData", row.coowners);
		//console.log("table data: " + component.get("v.coAppTableData"));
	},

	transformCoAppData: function (component, row) {
		//console.log('Row co-owners before: ' + JSON.stringify(row.coowners));
		row.coowners = row.coowners.map(owner => {
			const coOwnerName = owner.Co_Applicant_Type__c === 'Business' ? owner.Business_Name__c : `${owner.First_Name__c} ${owner.Last_Name__c}`;
	
			return {
				Id: owner.Id,
				name: coOwnerName,
				Business_Email__c: owner.Business_Email__c,
				//signed: owner.Signed__c ? $A.get("$Label.c.GC_Signed") : $A.get("$Label.c.GC_OCA_Pending"),
				signed: owner.Signed__c ? $A.get("$Label.c.GC_OCA_Submitted") : $A.get("$Label.c.GC_OCA_Pending"),
				isSigned: owner.Signed__c
			};
		});
		//console.log('Row co-owners after: ' + JSON.stringify(row.coowners));
		//component.set("v.coAppTableData", row.coowners);	
		//console.log("table data: " + component.get("v.coAppTableData"));
	},
	setCoAppDataTableColumns: function (component, event, helper) {	
		component.set('v.coAppColumns', [
			{
				label: $A.get("$Label.c.GC_OCA_CoApp_Name"),
				fieldName: 'name',
				type: 'string'
			},
            {
				label: $A.get("$Label.c.GC_OCA_CoApp_Email"),
				fieldName: 'Business_Email__c',
				type: 'string'
			},
			{
				label: $A.get("$Label.c.GC_OCA_CoApp_Status"),
				fieldName: 'signed',
				type: 'string'
			},
			{
				label: $A.get("$Label.c.GC_OCA_CoApp_Actions"),
				//label: Actions,
				type:'button',
			//	initialWidth: 120,
            typeAttributes: {
                label: $A.get("$Label.c.GC_OCA_CoApp_Resend_Email"), 
                name: 'resend_email',                         
                variant: 'base',
                class: 'underline',
                disabled: { fieldName: 'isSigned' }         
            }
			}]);
	},
  	//US#41536 end  
	// Aura Helper (resendCoApplicantEmail function)
	resendCoApplicantEmail: function(component, row) {
		// 1. RECONSTRUCT THE SOBJECT REQUIRED BY APEX
		const ownerToResend = {
			// Must match Apex parameter type exactly
		  //  sobjectType: 'Online_Credit_Application_Owner__c', 
			Id: row.Id,
			name:row.name,
			Business_Email__c: row.Business_Email__c, // Must include the email for the Apex method to use
		};
		//console.log('row is:' + JSON.stringify(ownerToResend));
		component.set('v.isResendEmailLoading', true); // Show spinner only in modal
		var action = component.get("c.dealerResendCoApEmail");
		
		// Parameter name must match the Apex method argument name exactly ('owner')
		action.setParams({
			owner: ownerToResend
		});
	
		action.setCallback(this, function(response) {
			component.set('v.isResendEmailLoading', false);
			var state = response.getState();
			var result = response.getReturnValue();
	
			if (state === "SUCCESS" && result === 'success') {
				// Show success toast
				component.find('notifLib').showToast({
					"message": 'Co-Applicant email resent successfully.',
					"variant": "success",
					"mode": "dismissable"
				});
			} else {
				// Handle error response from Apex
				var errors = response.getError && response.getError();
				var errMsg = result || (errors && errors[0] && errors[0].message) || "Unknown error.";
				component.find('notifLib').showToast({
					"message": "Failed to resend email: " + errMsg,
					"variant": "error",
					"mode": "dismissable"
				});
			}
		});
	
		$A.enqueueAction(action);
		} 
})