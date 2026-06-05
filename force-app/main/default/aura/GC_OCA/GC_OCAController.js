({
	init: function (component, event, helper) {
		
		var device = $A.get("$Browser.formFactor");
		if (device == "PHONE") component.set("v.isMobile", true);
		else component.set("v.isMobile", false);
		var allSettings = {};
		//var requiredFields = {};
		var steps = [];
		var index = 0;
		var total = 0;
		var getBaseURL = component.get("c.getOCATabURL");
		getBaseURL.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			// console.log("url result = " + helper.isCatCardApplication(component));
			component.set("v.baseURL", results);
			// console.log("url result = " + JSON.stringify(results));

		});
		$A.enqueueAction(getBaseURL);
        var isCatCard = helper.isCatCardApplication(component);
		 var isDual = helper.isDualApplication(component);
		 
		var rectypeName = '';
		if(typeof isDual != undefined && isDual == true){
			rectypeName = 'dual';
		} else if(typeof isCatCard != undefined && isCatCard == true){
			rectypeName = 'catcard';
		} else {
			rectypeName = 'retail';
		}

		var getApplication = component.get("c.getApplications");
           getApplication.setParams({
			recTypeName:rectypeName
		 }); 

        //Existing Code for get - Cat Card
		//  var getApplication = component.get("c.getApplication");
        //  getApplication.setParams({
		// 	isCatCard:isCatCard
		//  });

		getApplication.setCallback(this, function (actionResult) {
			

			var results = actionResult.getReturnValue();
		
			if (!results) {
				helper.showWarning(component);
			}
			helper.ocaData(component, event, results || {});
			//helper.jumpToSavedState(component, event, helper);
			/*});
			  $A.enqueueAction(getApplication);*/
			component.set('v.isCatCard', helper.isCatCardApplication(component));
			var currentOCA = component.get("v.ocaRegistration");
			 //console.log("current oca =~~~" + JSON.stringify(currentOCA));
			var getCreditApplicationSetting = component.get(
				"c.getCreditApplicationSettingByBusinessType"
			);
			getCreditApplicationSetting.setParams({
				businessType: currentOCA.Business_Type__c,
				isCatCard: helper.isCatCardApplication(component)
			});
			getCreditApplicationSetting.setCallback(this, function (actionResult) {
				var state = actionResult.getState();
				//console.log("state = 49= " + state);
				if (state === "SUCCESS") {
					var results = actionResult.getReturnValue();
                  //  console.log("results = " + JSON.stringify(results));
					allSettings = Object.assign(allSettings, results);

					component.set("v.formSettings", JSON.stringify(allSettings));
					// console.log('Form Settings 45' + component.get("v.formSettings") );
					// console.log('Form Settings Min credit:' + results.Min_Credit_Limit_Value__c);
					component.set("v.minCreditLimitAmt", results.Min_Credit_Limit_Value__c);
					//console.log('current step = ' + event.getParam("currentStep"));
 var newLogic = false;
// Added a new code to sequence by Santoshi for CatCard Screens
	 if(typeof results.Available_Functionality__c != undefined && results.Available_Functionality__c != null && results.Available_Functionality__c != ''){
		newLogic = true;
		helper.getSettingsForAvailableFunctionality(component, event,helper,results,steps,allSettings,currentOCA); 
	 	}	
					total = steps.length - 1;
					helper.updateState(component, steps, index, total);
					helper.jumpToSavedState(component, event, helper);
				}
			});
			$A.enqueueAction(getCreditApplicationSetting);
		});
		$A.enqueueAction(getApplication);

		var getAccountIndustryList = component.get("c.getAccountIndustryList");
		getAccountIndustryList.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			component.set("v.getAccountIndustryList", results);
		});
		$A.enqueueAction(getAccountIndustryList);

		var getOCAIndustrycountry = component.get("c.getOCAIndustrycountry");
		getOCAIndustrycountry.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			//console.log(results);
			component.set("v.getOCAIndustrycountry", results);
		});
		$A.enqueueAction(getOCAIndustrycountry);

		//get list of countries
		var getCountryList = component.get("c.getCountryList");
		getCountryList.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			component.set("v.getCountryList", results);
		});
		$A.enqueueAction(getCountryList);
        //   console.log('getCountryList'+JSON.stringify(getCountryList));
		var resetMCFUser = component.get("c.resetUser");
		resetMCFUser.setCallback(this, function (actionResult) {
			var state = actionResult.getState();
			if (state === "SUCCESS") {
			}
		});
		$A.enqueueAction(resetMCFUser);
		var isCatCardFlag = helper.isCatCardApplication(component);
		if(isCatCardFlag == true){
		var getOCABusiTypeSettings = component.get('c.getOCABusinessTypeSettings');
	
		//console.log('check catcard value later--'+ isCatCardFlag);
		getOCABusiTypeSettings.setParams({
			isCatCard: isCatCardFlag
		});
		getOCABusiTypeSettings.setCallback(this, function (ocaBusinessTypeResponse) {
			var state = ocaBusinessTypeResponse.getState();
		 //   console.log('check state=='+state);
			if (state == "SUCCESS") {
				component.set('v.ocaBusinessTypeList', ocaBusinessTypeResponse.getReturnValue());
				// console.log("response value ============ "+ JSON.stringify(component.get('v.ocaBusinessTypeList')));
			}
		});
		$A.enqueueAction(getOCABusiTypeSettings);
	}
		helper.fetchDealerLocatorLink(component, event);

		component.set(
			"v.progressTitle",
			$A.get("$Label.c.GC_NewCreditApplication")
		);
       // helper.OCABusiTypeSettings(component, helper, results);
		//console.log('after method calling '+component.get('v.ocaBusinessTypeList'));
		// logTheValues();
	},

	businessContact_Update: function (component, event, helper) {
		var stateList = event.getParam("BusinessContact_StateList");
		var enableState = event.getParam("BusinessContact_enableState");
		component.set("v.BusinessContact_StateList", stateList);
		component.set("v.BusinessContact_enableState", enableState);
	},

	saveAndExit: function (component, event, helper) {
		component.set('v.fromSave', true); // Added to track button click
        //console.log('saveAndExit fromSave1 :'+component.get('v.fromSave'));
		component.set("v.closeModal", true);
		
	},

	goToHome: function (component, event, helper) {
		helper.goToHome();
	},

	saveModal: function (component, event, helper) {
		helper.saveApplication(component, event, helper, function () {
			helper.goToHome();
		});
	},

	closeModal: function (component, event, helper) {
		component.set("v.closeModal", false);
	},

	nextSection: function (component, event, helper) {
		//console.log('in next section parent cmp');
		var currentIndex = component.get("v.currentIndex");
		var totalSteps = component.get("v.totalSteps");
		var steps = component.get("v.progressStepper");
		component.set('v.fromSave', false); 
		// Added to track next button click
        //console.log('nextSection fromSave2 :'+component.get('v.totalSteps'));
		//console.log('nextSection progressStepper :'+JSON.stringify(component.get('v.progressStepper')));
		//San change adding for owner business type
		//console.log('is submit button pressed'+component.get("v.isSubmitButtonPressed"));
		var businessType = event.getParams("businessType");
		//console.log('BusinessType OCA' + JSON.stringify(businessType));
		var isOwnerOrPrincipal = event.getParams("isOwnerOrPrincipal");
		//console.log ('is principal or owner = ' + JSON.stringify(isOwnerOrPrincipal));
		component.set("v.businessType", businessType);
		//console.log('BusinessType176' +JSON.stringify(businessType));
		component.set("v.isOwnerOrPrincipal", isOwnerOrPrincipal);
		//helper.isDynaicMenuHelper(component, event, helper);
		
		steps[currentIndex].completed = true;

		if (currentIndex < totalSteps) {
			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
			helper.saveApplication(component, event, helper, function () {
				currentIndex = currentIndex + 1;
				component.set("v.currentIndex", currentIndex);
				//console.log("now the index is " + component.get("v.currentIndex"));
				helper.updateState(component, steps, currentIndex, totalSteps);
			});
			
		} else {
			
			helper.submitApplication(component, event, helper, function () {
				
			});
			var ocaRegistration = component.get('v.ocaRegistration');
			var isCatCard = component.get('v.isCatCard');
            //Commented by Ashwini
			// if(isCatCard && ocaRegistration.OCA_Locale__c == 'en_US')
			
			if(isCatCard )
			{
				window.open("gc-oca-confirmation", "_self");
	
		    }  
			  else {
				  window.open("gc-oca-tab", "_self");	
			  }
			 
		} 

		
	},

	jumpToSection: function (component, event, helper) {
		var jumpToIndex = event.getParam("currentStep") * 1;
		var totalSteps = component.get("v.totalSteps");
		var steps = component.get("v.progressStepper");
		var currentIndex = component.get("v.currentIndex");
		var currentStepIsCompleted = steps[currentIndex].completed;

		window.scroll({
			top: 0,
			left: 0,
			behavior: "smooth"
		});
		var ownerlist = component.get("v.ocaOwners");
		//console.log("owner list" + JSON.stringify(ownerlist));
		component.set('v.fromSave', true);  // Added by Santoshi to reset it.
		//save ongoing work if the jump is from a completed step
		if (currentStepIsCompleted) {
			helper.saveApplication(component, event, helper, function () {
				component.set("v.currentIndex", currentIndex);
				helper.updateState(component, steps, jumpToIndex, totalSteps);
			});
		} else {
			component.set("v.currentIndex", jumpToIndex);
			helper.updateState(component, steps, jumpToIndex, totalSteps);
		}
	},

	goBack: function (component, event, helper) {
		var jumpToIndex = event.getParam("currentStep") * 1;
		var totalSteps = component.get("v.totalSteps");
		var steps = component.get("v.progressStepper");
		var currentIndex = component.get("v.currentIndex");
		var currentStepIsCompleted = steps[currentIndex - 1].completed;

		window.scroll({
			top: 0,
			left: 0,
			behavior: "smooth"
		});
		//save ongoing work if the jump is from a completed step
		if (currentStepIsCompleted) {
			helper.saveApplication(component, event, helper, function () {
				component.set("v.currentIndex", currentIndex);
				helper.updateState(component, steps, jumpToIndex, totalSteps);
			});
		} else {
			component.set("v.currentIndex", jumpToIndex);
			helper.updateState(component, steps, jumpToIndex, totalSteps);
		}
	},

	getOCAModels: function (component, event, helper) {
		var params = event.getParam("arguments");
		if (params) {
			var modelFamily = params.family;
			var callback = params.callback;
			
		}
		var ocaModelList = component.get("c.getOCAModelList");
		ocaModelList.setParams({ family: modelFamily });
		ocaModelList.setCallback(this, function (modelResponse) {
			//console.log('return value = ' + JSON.stringify(modelResponse.getReturnValue()));
			var state = modelResponse.getState();
			//console.log('state = ' + state);
			if (state === "SUCCESS") {
				var modelFamilyResult = modelResponse.getReturnValue();
				//console.log('model family result From server in OCA Component: ' + JSON.stringify(modelFamilyResult));

				if (callback) callback(modelResponse.getReturnValue());
			} else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " + errors[0].message);
					}
				} else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(ocaModelList);
	},
    // GetApplicationdata Started
	getApplicantsData: function (component, event, helper) {
		var params = event.getParam("arguments");
		if (params) {
			var oca = params.oca;
			var isPrimary = params.isPrimary;
			var callback = params.callback;
		}
		var applicants = component.get("c.getApplicantList");
		applicants.setParams({ oca: oca, isPrimary: isPrimary });
		applicants.setCallback(this, function (applicantsData) {
			var state = applicantsData.getState();
			//console.log('state = ' + state);
			if (state === "SUCCESS") {
				if (callback) callback(applicantsData.getReturnValue());
			} else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " + errors[0].message);
					}
				} else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(applicants);
	},

	getUpdatedOCA: function (component, event, helper) {
		var params = event.getParam("arguments");
		if (params) {
			var ocaId = params.ocaId;
			var child = params.componentName;
			var callback = params.callback;
		}
		//console.log('in 334 parent method');
		var updatedOCA = component.get("c.getUpdatedOCAInfo");
		updatedOCA.setParams({ ocaId: ocaId, child: child });
		updatedOCA.setCallback(this, function (updateOCAResponse) {
			//console.log('return value = ' + JSON.stringify(updateOCAResponse.getReturnValue()));
			var state = updateOCAResponse.getState();
			//console.log('in 341 parent method'+state);
			if (state === "SUCCESS") {
				var UpdateOCAResult = updateOCAResponse.getReturnValue();
				//console.log('model family result From server in OCA Component: ' + JSON.stringify(modelFamilyResult));

				if (callback) callback(updateOCAResponse.getReturnValue());
			} else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " + errors[0].message);
					}
				} else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(updatedOCA);
	},

	locateDealerService: function (component, event) {
		var params = event.getParam("arguments");
		if (params) {
			var postalCode = params.postalCode;
			var callback = params.callback;
			//console.log("postal code = " + postalCode);
			//console.log("callback is = " + callback);
		}

		var dealerAccount = component.get("c.locateDealerAccount");
		dealerAccount.setParams({ postalCode: postalCode });
		dealerAccount.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var searchResult = response.getReturnValue();
				//console.log("dealer search result From server: " + JSON.stringify(searchResult));

				if (callback) callback(response.getReturnValue());
			} else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " + errors[0].message);
					}
				} else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(dealerAccount);
	},

	searchDealerAccount: function (component, event, helper) {
        var params = event.getParam("arguments");
		console.log('searchDealerAccount called, params:', params);
        if (params) {
            var searchString = params.searchString;
            var countryCode = params.countryCode;
            var callback = params.callback;
        }
 
        // Tokenize the search params
        var dealerSearchData = {
            SearchText: searchString,
            countryCode: countryCode
        };
        var encodedParams = btoa(JSON.stringify(dealerSearchData));
 
        helper.getsignedEncryption(component, event, helper, encodedParams).then(function(token) {
            console.log('searchDealerAccount: token received:', token);
            var dealerAccountSearch = component.get("c.dealerSearch");
            dealerAccountSearch.setParams({
                token: token
            });
            dealerAccountSearch.setCallback(this, function (response) {
                var state = response.getState();
                console.log('dealerSearch state:', state, 'result:', response.getReturnValue());
                if (state === "SUCCESS") {
                    if (callback) callback(response.getReturnValue());
                } else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        console.error('dealerSearch error:', JSON.stringify(errors));
                    } else {
                        console.error('dealerSearch: unknown error');
                    }
                }
            });
            $A.enqueueAction(dealerAccountSearch);
        }).catch(function(error) {
            console.error('getsignedEncryption failed:', error);
        });
    },

	manageApplicantData: function (component, event, helper) {
		//console.log('in parent appicant');
		var params = event.getParam("arguments");
		if (params) {
			var owner = params.owner;
			var ocaId = params.ocaId;
			var actionName = params.actionName;
			var callback = params.callback;
		}
		//console.log('in parent appicant 2');
		if (actionName == "delete") {
			var manageApplicant = component.get("c.deleteApplicant");
			//console.log('in parent appicant 3');
		}
		if (actionName == "edit") {
			var manageApplicant = component.get("c.upsertApplicant");
		}
		manageApplicant.setParams({ owner: owner, ocaId: ocaId });
		manageApplicant.setCallback(this, function (manageApplicantResponse) {
			// console.log('return value = ' + JSON.stringify(manageApplicantResponse.getReturnValue()));
			var state = manageApplicantResponse.getState();
			//console.log('state = ' + state);
			if (state === "SUCCESS") {
				if (callback) callback(manageApplicantResponse.getReturnValue());
			} else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						// console.log("Error message: " + errors[0].message);
					}
				} else {
					// console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(manageApplicant);
	},

	isDynamicMenu: function (component, event, helper) {
		//var isCatCard = helper.isCatCardApplication(component);
		//console.log('is isDynamic');
	
		var bType = event.getParam("businessType");
		
		component.set("v.businessTypeFromEvent", bType);
		//console.log("#####" + bType);
		var allSettings = {};
		//var requiredFields = {};
		var steps = [];
		var index = 0;
		var total = 0;
		component.set("v.modelLoaded", false);
		component.set("v.primeAppLoaded", false);
		var getCreditApplicationSetting = component.get(
			"c.getCreditApplicationSettingByBusinessType"
		);
		getCreditApplicationSetting.setParams({
			businessType: bType,
			isCatCard: helper.isCatCardApplication(component)
		});
		getCreditApplicationSetting.setCallback(this, function (actionResult) {
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				allSettings = Object.assign(allSettings, results);
				component.set("v.formSettings", allSettings);
				var currentOCA = component.get("v.ocaRegistration");

				//console.log('current step = ' + component.get("v.formSettings"));
				//added by ankita for sequencing afte clicking on next button 
				if(typeof results.Available_Functionality__c != undefined && results.Available_Functionality__c != null && results.Available_Functionality__c != ''){
				//	console.log('current step in if ');
					helper.getSettingsForAvailableFunctionality(component, event,helper,results,steps,allSettings,currentOCA);
				 }
			
				total = steps.length - 1;
				//console.log("final steps = " + JSON.stringify(steps));
				helper.updateState(component, steps, index, total);
			}
		});
		$A.enqueueAction(getCreditApplicationSetting);
		var isCatCard = helper.isCatCardApplication(component);
		
	   var getApplication = component.get("c.getApplication");
		  getApplication.setParams({
	 	   isCatCard:isCatCard
	    });
		//var getApplication = component.get("c.getApplication");
		
		getApplication.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			
			if (!results) {
				helper.showWarning(component);
			}
			helper.ocaData(component, event, results || {});
			helper.jumpToSavedState(component, event, helper);
		});
		$A.enqueueAction(getApplication);

		var getAccountIndustryList = component.get("c.getAccountIndustryList");
		getAccountIndustryList.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			component.set("v.getAccountIndustryList", results);
		});
		$A.enqueueAction(getAccountIndustryList);

		var getOCAIndustrycountry = component.get("c.getOCAIndustrycountry");
		getOCAIndustrycountry.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			//console.log(results);
			component.set("v.getOCAIndustrycountry", results);
		});
		$A.enqueueAction(getOCAIndustrycountry);

		//get list of countries
		var getCountryList = component.get("c.getCountryList");
		getCountryList.setCallback(this, function (actionResult) {
			var results = actionResult.getReturnValue();
			component.set("v.getCountryList", results);
		});
		$A.enqueueAction(getCountryList);

		var resetMCFUser = component.get("c.resetUser");
		resetMCFUser.setCallback(this, function (actionResult) {
			var state = actionResult.getState();
			if (state === "SUCCESS") {
			}
		});
		$A.enqueueAction(resetMCFUser);

		helper.fetchDealerLocatorLink(component, event);

		component.set(
			"v.progressTitle",
			$A.get("$Label.c.GC_NewCreditApplication")
		);
	},

	createCase: function (component, event, helper) {
		helper.createCase(component, event);
	},

	logTheValues: function (component, event, helper) {
	},

	scriptsLoaded: function(component, event, helper) {
    },
	// handlerCatCardEvts: function(component, event, helper) {
	// 	console.log('in main cmp evt');
	// 	var bType = event.getParam("businessType");
	// 	console.log('bType = '+bType);
	// 	component.set('v.businessTypeFromBusinessBackgrd',bType);
	// 	//component.set('v.ocaRegistration.Business_Type__c',bType);
	// 	console.log('bType  567= '+bType);
	// 	helper.isDynaicMenuHelper(component, event, helper);
	// 	console.log('bType  600= '+bType);
    // },
    
});