({
    updateState: function (component, steps, index, total) {
        component.set('v.currentStep', steps[index].component);
        component.set('v.currentIndex', index);
        component.set('v.progressStepper', steps);
        component.set('v.totalSteps', total);
        component.set('v.progressPercentage', (index / total) * 100);

        //console.log('previous step complete? ' + steps[1].completed);
        //console.log('current step in main component = ' + component.get('v.currentStep'));
    },
    OCABusiTypeSettings: function (component, helper, results) {
        
        return new Promise($A.getCallback(function (resolve, reject) {
          
            var getOCABusiTypeSettings = component.get('c.getOCABusinessTypeSettings');
          
            var isCatCardFlag = helper.isCatCardApplication(component);
          
            //console.log('check catcard value later--'+ isCatCardFlag);

            getOCABusiTypeSettings.setParams({
                isCatCard: component.get('v.isCatCard')
            });

            getOCABusiTypeSettings.setCallback(this, function (ocaBusinessTypeResponse) {
                var state = ocaBusinessTypeResponse.getState();
             //   console.log('check state=='+state);
                if (state == "SUCCESS") {
                    component.set('v.ocaBusinessTypeList', ocaBusinessTypeResponse.getReturnValue());
                    //console.log("response value ============ "+ JSON.stringify(component.get('v.ocaBusinessTypeList')));
                    resolve(component.get('v.ocaBusinessTypeList'));
                } else {
                    reject('Rejected');
                }
            });
            $A.enqueueAction(getOCABusiTypeSettings);
        }));

    },
    getsignedEncryption: function(component, event, helper, searchString){
        return new Promise($A.getCallback(function(resolve, reject){
            var getsignedEncryption = component.get('c.getsignedEncryption');
            getsignedEncryption.setParams({
                "token": searchString
            });
            getsignedEncryption.setCallback(this, function(actionResult){
                var state = actionResult.getState();
                if(state == 'SUCCESS'){
                    var token = actionResult.getReturnValue();
                    resolve(token);
                }else{
                    reject('Rejected');
                }
            });
            $A.enqueueAction(getsignedEncryption);
        }));
    },

    jumpToSavedState: function (component, event, helper) {
        var jumpToIndex = component.get('v.savedStateIndex') * 1;
        //console.log('jump to index = ' + component.get('v.ocaRegistration.OCA_Saved_State_Index_Number__c'));
        var totalSteps = component.get('v.totalSteps');
        var steps = component.get('v.progressStepper');
        var updatedSteps = [];
        try {
            steps.forEach(function (item, index) {
                //console.log(item, index);
                if (isNaN(jumpToIndex)) {
                    jumpToIndex = 0;
                }
                //console.log('index number is:' + index + ' jump To index is:' + jumpToIndex);
                if (index < jumpToIndex) {
                    item.completed = true;
                    //steps.splice(index, 0, item); will insert item into steps array at the specified index (deleting 0 items first, that is, it's just an insert)
                    //steps.splice(index, 0, item);
                    updatedSteps.push(item);
                    //console.log('updated array of progress stepper is:' + JSON.stringify(item));
                } else {
                    updatedSteps.push(item);
                }
            })

            window.scroll({
                top: 0,
                left: 0,
                behavior: "smooth"
            });
            component.set('v.currentIndex', jumpToIndex);
           
            
            helper.updateState(component, updatedSteps, jumpToIndex, totalSteps);
        } catch (e) {
            //console.log(e.message);
        }
    },
    ocaData: function (component, event, ocaData) {
       

        var ocaRegistration = ocaData.oca;
        var ocaOwners = ocaData.ocaOwners;
        var ocaBankReferences = ocaData.ocaBankReferences;
        //console.log('oca data = ' + JSON.stringify(ocaData.oca));
        //console.log('last save state index in ocaData = ' + ocaRegistration.OCA_Saved_State_Index_Number__c);
        component.set("v.ocaRegistration", ocaRegistration);
        component.set("v.ocaOwners", ocaOwners);
        component.set("v.savedStateIndex", ocaRegistration.OCA_Saved_State_Index_Number__c);
       // Added by Santoshi
        //console.log('oca rec type  = ' + JSON.stringify(ocaData.oca.Account__r.RecordType.Name));

        // check the record type of the related account, and if it contains "Customer", set the disable variable
        if (ocaRegistration && ocaRegistration.Account__r &&
            ocaRegistration.Account__r.RecordType &&
            ocaRegistration.Account__r.RecordType.Name.indexOf('Customer') !== -1) {
            component.set('v.DisableCustomerFields', true);
        }

        // store the initial owners, this is used when copying info from the last oca to a new oca
        if (ocaRegistration && ocaRegistration.Id == undefined && component.get("v.ocaInitialOwners").length <= 0) {
            component.set("v.ocaInitialOwners", ocaOwners);
        }
    },
    goToHome: function () {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": '/gc-oca-tab'
        });
        urlEvent.fire();
    },
    
    saveApplication: function (component, event, helper, callback) {

        component.set("v.savingForm", true);
        var ocaRegistration = component.get('v.ocaRegistration');
        var calledFromSaveButton = component.get('v.fromSave'); // Added by Santoshi to track buttton click to control the callout logic on next.;
        var ocaOwners = component.get('v.ocaOwners');
        var currentIndex = component.get("v.currentIndex");
        var currentComponent = component.get("v.progressStepper")[currentIndex].component;
        var ocaBankReferences = [];
        var ocaBankRef1 = component.get('v.ocaBankRef1');
        var ocaBankRef2 = component.get('v.ocaBankRef2');
        if (helper.bankReferenceIsValid(ocaBankRef1)) {
            ocaBankReferences.push(ocaBankRef1);
        }
        if (helper.bankReferenceIsValid(ocaBankRef2)) {
            ocaBankReferences.push(ocaBankRef2);
        }

        var saveApplication = component.get("c.saveApplication");
        if(component.get('v.ocaRegistration.isJointApp__c')){
            //console.log('is joint app inside if:'+component.get('v.ocaRegistration.isJointApp__c'));
            component.set('v.ocaRegistration.isJointApp__c' , true);
        }else{
            component.set('v.ocaRegistration.isJointApp__c' , false);
        }
        var isCatCardFlag = helper.isCatCardApplication(component);
        //console.log('before save currentComponent--' + currentComponent);
        //console.log('~~~before save currentComponent--' + JSON.stringify(ocaOwners));
        //console.log('~~~before save OCA Data--' + JSON.stringify(ocaRegistration));
        saveApplication.setParams({
            ocaDataJSONString: JSON.stringify(ocaRegistration),
            currentComponent: currentComponent,
            ocaOwnersJSONString: JSON.stringify(ocaOwners),
            ocaBankRefsJSONString: JSON.stringify(ocaBankReferences),
            isCatCard: isCatCardFlag,
            calledFromSave:calledFromSaveButton
        });
        saveApplication.setCallback(this, function (response) {
            var resultsToast = $A.get("e.force:showToast");
            component.set("v.savingForm", false);
            if (resultsToast != null) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var results = response.getReturnValue();
                    this.ocaData(component, event, results);
                    if (typeof callback === 'function') {
                        callback.call()
                    }
                    resultsToast.setParams({
                        "type": "success",
                        "mode": "dismissible",
                        "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                        "message": $A.get("$Label.c.GC_OCA_Application_Updated_Success_Message"),
                        "duration": "5000"
                    });
                } else if (state === "ERROR") {
                   // console.log('error '+JSON.stringify(response.getError()));
                    resultsToast.setParams({
                        "type": "error",
                        "mode": "sticky",
                        "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                        "message": $A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Message")
                    });
                } else {
                    resultsToast.setParams({
                        "type": "error",
                        "mode": "sticky",
                        "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                        "message": $A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Unknown_Message")
                    });
                }
                component.set('v.fromSave',false); // Added by SM to reset.
                resultsToast.fire();
            }

            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        });
        // Send the request to create the new contact
        $A.enqueueAction(saveApplication);
    },
    submitApplication: function (component, event, helper, callback) {
        component.set("v.savingForm", true);
        var ocaRegistration = component.get('v.ocaRegistration');
        //console.log('submit application :' + ocaRegistration);
        var ocaOwners = component.get('v.ocaOwners');
        var submitApplication = component.get("c.submitApplication");
        if(component.get('v.ocaRegistration.isJointApp__c')){
            //console.log('is joint app inside if:'+component.get('v.ocaRegistration.isJointApp__c'));
            component.set('v.ocaRegistration.isJointApp__c' , true);
        }else{
            component.set('v.ocaRegistration.isJointApp__c' , false);
        }
        submitApplication.setParams({
            ocaData: ocaRegistration,
            ocaOwners: ocaOwners
        });
        submitApplication.setCallback(this, function (response) {
            component.set("v.savingForm", false);
            var resultsToast = $A.get("e.force:showToast");
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                this.ocaData(component, event, results);
                if (typeof callback === 'function') {
                    callback.call()
                }
                resultsToast.setParams({
                    "type": "success",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Application_Updated_Success_Message")
                });
                
            } else if (state === "ERROR") {
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Message")
                });
            } else {
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Unknown_Message")
                });
            }
            resultsToast.fire();
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        });
        // Send the request to create the new contact
        $A.enqueueAction(submitApplication);
    },
    errors: function (errorList) {
        var list = []
        var errors = JSON.parse(JSON.stringify(errorList)) || [];
        for (var i = 0; i <= errors.length - 1; i++) {
            var error = errors[i];
            if (error && error.pageErrors) {
                for (var j = 0; j <= error.pageErrors.length - 1; j++) {
                    var err = error.pageErrors[j];
                    list.push(err.statusCode + ': ' + err.message);
                }
            }
        }

        return list.join('\n');
    },
    showWarning: function () {
        var resultsToast = $A.get("e.force:showToast");
        if (resultsToast != null) {
            resultsToast.setParams({
                "type": "warning",
                "mode": "sticky",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_ExistingOCAError")
            });
            resultsToast.fire();
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        }
    },
    bankReferenceIsValid: function (bankReference) {
        return JSON.stringify(bankReference) != JSON.stringify({
            "sobjectType": "Online_Credit_Application_Bank_Reference__c"
        });
    },
    fetchDealerLocatorLink: function (component, event) {
        var action = component.get('c.getDealerLocatorLink');
        action.setCallback(this, function (response) {
            component.set("v.dealerLocatorLink", response.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    createCase: function (component, event) {
        var ocaRegistration = component.get('v.ocaRegistration');
        var action = component.get('c.createNewCase');
        action.setParams({

            ocaDataJSONString: JSON.stringify(ocaRegistration),
          
        });

        action.setCallback(this, function (response) {

        });
        $A.enqueueAction(action);
    },

    isCatCardApplication: function (component) {
        if (window.location.search.includes('catcard=true')) {
        // if (window.location.search.includes('catcard')) {
            return true;
        }
        var ocaInstance = component.get('v.ocaRegistration');
        if (ocaInstance !== null && ocaInstance.RecordType !== undefined && ocaInstance.RecordType.Name === 'Cat Card Record Type') {
            return true;
        }
        return false;
    },
    isDualApplication: function (component) {
        if (window.location.search.includes('dual')) {
            return true;
        }
        var ocaInstance = component.get('v.ocaRegistration');
 
        if (ocaInstance !== null && ocaInstance.RecordType !== undefined && ocaInstance.RecordType.Name === 'OCA Dual Record Type') {
            return true;
        }
        // console.log('return val');
        return false;
    }, 
    isDynaicMenuHelper:function(component, event, helper){
        //console.log('is isDynamic');
        var isCatCard = helper.isCatCardApplication(component);
		
		if(isCatCard == true ){
			//console.log('is true');

			var bType = component.get("v.businessType");

			//console.log('btype in dynamic'+JSON.stringify(bType));
            if(bType != undefined){
                component.set("v.ocaRegistration.Business_Type__c",bType);
                //console.log('is true 327'+component.get("v.ocaRegistration.Business_Type__c"));

            }
		}else{
		var bType = event.getParam("businessType");
		}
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
           // console.log("##### 356");
			var state = actionResult.getState();
            //console.log("##### 356" +state );
			if (state === "SUCCESS") {
                //console.log("##### 359");
				var results = actionResult.getReturnValue();
				allSettings = Object.assign(allSettings, results);
				component.set("v.formSettings", allSettings);
				var currentOCA = component.get("v.ocaRegistration");

				//console.log('current step = ' + component.get("v.formSettings"));
				//added by ankita for sequencing afte clicking on next button 
				if(typeof results.Available_Functionality__c != undefined && results.Available_Functionality__c != null && results.Available_Functionality__c != ''){
					//console.log('current step in if ');
					helper.getSettingsForAvailableFunctionality(component, event,helper,results,steps,allSettings,currentOCA);
				 }
			
				total = steps.length - 1;
				//console.log("final steps = " + JSON.stringify(steps));
				//helper.updateState(component, steps, index, total);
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
		//	helper.jumpToSavedState(component, event, helper);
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
    getSettingsForAvailableFunctionality:function (component, event,helper,results,steps,allSettings,currentOCA){
        if(typeof results.Available_Functionality__c != undefined && results.Available_Functionality__c != null && results.Available_Functionality__c != ''){
           
            var split_string = results.Available_Functionality__c.split(';');
            for (let i = 0; i < split_string.length; i++) {
              //  console.log('check value'+ split_string[i]);
               var newLogic = true; //adding comment as this is overwritten in Train
                
                switch(split_string[i]){
                    case "GC_OCA_Preliminary_Questions":
                    case "Preliminary Questions":
                     
                        if (results.Display_Preliminary_Questions__c) {
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Preliminary_Questions_Title"),
                                component: "GC_OCA_Preliminary_Questions",
                                completed: false
                            });
                        }
                        helper.OCABusiTypeSettings(component, helper, results).then(
                            function (resolveHandler) {
                                var getPrelimQuestionsSetting = component.get(
                                    "c.getPrelimQuestionsSetting"
                                );
        
                                //console.log('response from promise'+resolveHandler);
                                getPrelimQuestionsSetting.setParams({
                                    creditAppSettingId: results.Id
                                });
        
                                getPrelimQuestionsSetting.setCallback(this, function (response) {
                                    var state = response.getState();
                                   // console.log("first state "+ state);
                                    if (state == "SUCCESS") {
                                        //console.log('preliminary questions response:'+JSON.stringify(response.getReturnValue()));
                                        var settingResults = response.getReturnValue();
                                       
                                        allSettings = Object.assign(allSettings, settingResults);
                                     
                                        component.set(
                                            "v.formSettings_PreliminaryQuestions",
                                            settingResults
                                        );
                                       // console.log('preliminary settings get:' + component.get("v.formSettings_PreliminaryQuestions"));

                                        let preliminaryCmp = component.find("GC_OCA_Preliminary");//GC_OCA_Preliminary_Questions");
                                       // console.log('preliminaryCmp :');
                                        preliminaryCmp.localeMethod();
                                    }
                                });
        
                                $A.enqueueAction(getPrelimQuestionsSetting);
                               // console.log('form settings for business type = ' + JSON.stringify(component.get('v.ocaBusinessTypeList')));
                            },
                            function (rejectHandler) {
                             //   console.log("rejecteddddddd:  " + rejectHandler);
                            }
                        );
        
                        
                        
                        break;
                        
                    case "GC_OCA_Business_Background":
                    case "Business Information":
                       
                        var getBusinessBackgroundSetting = component.get(
                            "c.getBusinessBackgroundSetting"
                        );
                        getBusinessBackgroundSetting.setParams({
                            creditAppSettingId: results.Id
                        });
                        getBusinessBackgroundSetting.setCallback(this, function (response) {
                            var settingResults = response.getReturnValue();
                            allSettings = Object.assign(allSettings, settingResults);
                            component.set(
                                "v.formSettings_BusinessBackground",
                                settingResults
                            );
                        });
                        $A.enqueueAction(getBusinessBackgroundSetting);
        
                        if (results.Display_Business_Background__c) {
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Business_Information_Title"),
                                component: "GC_OCA_Business_Background",
                                completed: false
                            });
        
                        }
                        break;
                        case "GC_OCA_Business_Contact":
                            case 'Business Contact' :
                
                                var getBusinessContactSetting = component.get(
                                    "c.getBusinessContactSetting"
                                );
                                getBusinessContactSetting.setParams({
                                    creditAppSettingId: results.Id
                                });
                                getBusinessContactSetting.setCallback(this, function (response) {
                                    var settingResults = response.getReturnValue();
                                    allSettings = Object.assign(allSettings, settingResults);
                                    component.set("v.formSettings_BusinessContact", settingResults);
                                    // console.log('settingResults'+JSON.stringify(settingResults));
                                });
                                $A.enqueueAction(getBusinessContactSetting);
                                if (results.Display_Business_Contact__c){
                                    steps.push({
                                        name: $A.get("$Label.c.GC_OCA_Business_Contact_Title"),
                                        component: "GC_OCA_Business_Contact",
                                        completed: false
                                    });
                                }
                                break;
                  
                    case "GC_OCA_Primary_Applicant":
                    case "Applicant Information":
                        var getPrimaryApplicantSettings = component.get(
                            "c.getPrimaryApplicantSettings"
                        );
                        getPrimaryApplicantSettings.setParams({
                            creditAppSettingId: results.Id
                        });
                        getPrimaryApplicantSettings.setCallback(this, function (response) {
                            var settingResults = response.getReturnValue();
                            allSettings = Object.assign(allSettings, settingResults);
                            component.set("v.formSettings_PrimaryApplicant", settingResults);
                            component.set("v.PrimeAppLoaded", true);
                           // console.log('prime app loaded ' +JSON.Stringify(settingResults));
                        });
                        $A.enqueueAction(getPrimaryApplicantSettings);
                        if (results.Display_Primary_Applicant__c) {
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Primary_Applicant_Summary_Title"),
                                component: "GC_OCA_Primary_Applicant",
                                completed: false
                            });
                        }
                        break;
                    case "GC_OCA_CoApplicants" :
                    case "Co-Applicant Information" :
                        var getCoApplicantSettings = component.get(
                            "c.getCoApplicantSetting"
                        );
                        getCoApplicantSettings.setParams({
                            creditAppSettingId: results.Id
                        });
                        getCoApplicantSettings.setCallback(this, function (response) {
                            var settingResults = response.getReturnValue();
                            allSettings = Object.assign(allSettings, settingResults);
                            component.set("v.formSettings_CoApplicants", settingResults);
                        });
                        $A.enqueueAction(getCoApplicantSettings);
                        if (results.Display_Co_Applicants__c) {
                                steps.push({
                                    name: $A.get("$Label.c.GC_OCA_CoApplicants"),
                                    component: "GC_OCA_CoApplicants",
                                    completed: false
                                });
                        }
                        break;
                    case "GC_OCA_Model":
                    case "Financing" :
                        
                        try {
                            // console.log("display models?" + results.Display_Models__c);
                              
                                
                                var getModelSettings = component.get("c.getModelSettings");
                                getModelSettings.setParams({
                                    creditAppSettingId: results.Id
                                });
                                getModelSettings.setCallback(this, function (response) {
                                    var settingResults = response.getReturnValue();
                                    //console.log("model family results:" + JSON.stringify(settingResults));
                                    // Added for CA financial disclosure Note	

                                    
                                   // component.set("v.finalClosure", settingResults.familyList[0].Financial_Disclosure_Checkbox__c);
                                //	console.log(" family results:" + component.get("v.finalClosure"));
                                    component.set("v.ModelFamily", settingResults.familyList);
                                    allSettings = Object.assign(
                                        allSettings,
                                        settingResults.priceSetting
                                    );
                                    component.set(
                                        "v.formSettings_OCAModels",
                                        settingResults.priceSetting
                                    );
                                    var priceList = [];
                                    var priceFloor = settingResults.priceSetting.Price_Floor__c;
                                    var priceCeiling = settingResults.priceSetting.Price_Ceiling__c;
                                    var increment = settingResults.priceSetting.Increments__c;
                                    component.set(
                                        "v.modelDefaultPrice",
                                        settingResults.priceSetting.Default__c
                                    );
                                    while (priceFloor <= priceCeiling) {
                                        priceList.push(priceFloor);
                                        priceFloor = priceFloor + increment;
                                    }
                                    component.set("v.modelPriceRange", priceList);
                                    // console.log('price list is = ' + priceList);
                                    component.set("v.modelLoaded", true);
                                    
                                });
                                $A.enqueueAction(getModelSettings);
                            if(component.get('v.isCatCard')){
                            var getPrelimQuestionsSetting = component.get(
                                    "c.getPrelimQuestionsSetting"
                                );
        
                                //console.log('response from promise'+resolveHandler);
                                getPrelimQuestionsSetting.setParams({
                                    creditAppSettingId: results.Id
                                });
        
                                getPrelimQuestionsSetting.setCallback(this, function (response) {
                                    var state = response.getState();
                                   // console.log("first state "+ state);
                                    if (state == "SUCCESS") {
                                        //console.log('preliminary questions response:'+JSON.stringify(response.getReturnValue()));
                                        var settingResults = response.getReturnValue();
                                       
                                        allSettings = Object.assign(allSettings, settingResults);
                                     
                                        component.set(
                                            "v.formSettings_PreliminaryQuestions",
                                            settingResults
                                        );
                                       // console.log('preliminary settings get:' + component.get("v.formSettings_PreliminaryQuestions"));

                                       
                                    }
                                });
        
                                $A.enqueueAction(getPrelimQuestionsSetting);
                            }
                                let title = helper.isCatCardApplication(component) ? $A.get("$Label.c.GC_OCA_FINANCING_TITLE") : $A.get("$Label.c.GC_OCA_Equipment_Title");
                                if (results.Display_Models__c) {
                                    steps.push({
                                        name: title,
                                        component: "GC_OCA_Model",
                                        completed: false
                                    });
                                }
                            
                        } catch (e) {
                            //console.log("model error is:" + e.message);
                        }
                        break;
                    case "GC_OCA_Review" :
                    case 'Review' :
                       
                        var getReviewSetting = component.get("c.getReviewSetting");
                        var catCard = component.get('v.isCatCard');
                        getReviewSetting.setParams({
                            creditAppSettingId: results.Id,
                            businessType: currentOCA.Business_Type__c,
                            isCatCard: catCard
                        });
                        getReviewSetting.setCallback(this, function (response) {
                            var settingResults = response.getReturnValue();
                            //console.log('settingResults 11--' + component.get('v.isCatCard'));
                            //console.log('creditAppSettingId 11--' + results.Id);
                            //console.log('businessType 11--' + currentOCA.Business_Type__c);
                            allSettings = Object.assign(allSettings, settingResults);
                            component.set("v.formSettings_OCAReview", settingResults);
                        });
                        $A.enqueueAction(getReviewSetting);
                        if (results.Display_Review__c) {
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Review"),
                                component: "GC_OCA_Review",
                                completed: false
                            });
                        }
                        break;
                    case "GC_OCA_Sign_and_Submit":
                    case 'Submit' :
                        var getSignSubmitSetting = component.get("c.getSignSubmitSetting");
        
                        getSignSubmitSetting.setCallback(this, function (response) {
                            var settingResults = response.getReturnValue();
                            allSettings = Object.assign(allSettings, settingResults);
                            component.set("v.formSettings_SignandSubmit", settingResults);
                        });
                        $A.enqueueAction(getSignSubmitSetting);
                        if (results.Display_Sign_and_Submit__c) {
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Sign_and_Submit_Title"),
                                component: "GC_OCA_Sign_and_Submit",
                                completed: false
                            });
                        }
                        break;
        
                }
            }
            // switch case end 
            if (results.Display_Ownership__c) {
                var getOwnershipSetting = component.get("c.getOwnershipSetting");
                getOwnershipSetting.setParams({
                    creditAppSettingId: results.Id
                });
                getOwnershipSetting.setCallback(this, function (response) {
                    var settingResults = response.getReturnValue();
                    allSettings = Object.assign(allSettings, settingResults);
                    component.set("v.formSettings", allSettings);
                });
                $A.enqueueAction(getOwnershipSetting);
                steps.push({
                    name: $A.get("$Label.c.GC_OCA_Ownership_Title"),
                    component: "GC_OCA_Ownership",
                    completed: false
                });
            }
            if (results.Display_References__c) {
                var getReferencesSetting = component.get("c.getReferencesSetting");
                getReferencesSetting.setParams({
                    creditAppSettingId: results.Id
                });
                getReferencesSetting.setCallback(this, function (response) {
                    var settingResults = response.getReturnValue();
                    allSettings = Object.assign(allSettings, settingResults);
                    component.set("v.formSettings", allSettings);
                });
                $A.enqueueAction(getReferencesSetting);
                steps.push({
                    name: $A.get("$Label.c.GC_OCA_References_Title"),
                    component: "GC_OCA_References",
                    completed: false
                });
            }
            
         }
    }

})