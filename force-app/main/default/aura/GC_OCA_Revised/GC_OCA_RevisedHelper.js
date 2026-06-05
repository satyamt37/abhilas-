({
    
    updateState: function (component, steps, index, total) {
        component.set('v.currentStep', steps[index].component);
        component.set('v.currentIndex', index);
        component.set('v.progressStepper', steps);
        component.set('v.totalSteps', total);
        component.set('v.progressPercentage', (index / total) * 100);

    },

    //Added by Ashwini K - US : 37154 - This method will call all child's updateText method based on current index which will save the data after clicking from Progress stepper.
    callSaveApplication: function(component, event, currentIndex) {
        // Find the child LWC using aura:id
        var currentIndex = currentIndex;
        var jumpToIndex =  component.get('v.jumpToIndex');

        var indexNumber = jumpToIndex;
        var steps =  component.get('v.progressStepper');
        var jumpToStep = steps[jumpToIndex].name;

        //current index - updateText
        //jump index - updateState

        try{ 
        if(currentIndex == 0){
            var businessInfo = component.find("BusinessInformation");
            if (businessInfo) {
                let allValid = component.find("BusinessInformation")[0].updateText(event, true, indexNumber);
                if(allValid == true){
                    component.set('v.currentStep',jumpToStep);
                    component.set("v.currentIndex", indexNumber);
                }
            }
        }

        if(currentIndex == 1){
            var applicantInfo = component.find("ApplicantInformation");
            if (applicantInfo) {
                let allValid = component.find("ApplicantInformation")[1].updateText(event, true, indexNumber);
                if(allValid == true){
                    component.set('v.currentStep',jumpToStep);
                    component.set("v.currentIndex", indexNumber);
                }
            }
        }

        if(currentIndex == 2){  
            var financeReq = component.find("Financing");
            if (financeReq) {
                let allValid = component.find("Financing")[2].updateText(event, true, indexNumber);
                if(allValid == true){
                    component.set('v.currentStep',jumpToStep);
                    component.set("v.currentIndex", indexNumber);
                }
            }
        }

        }catch(e){
            // console.log('Error while saving=='+ e.message);
            // console.error('Error while saving=='+ e);
        }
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

    goToHome: function () {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": '/gc-oca-tab'
        });
        urlEvent.fire();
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

    isCatCardApplication: function (component) {
        const searchParams = new URLSearchParams(window.location.search);
        var returnVal = false;
        if ( typeof searchParams!== 'undefined' && typeof (searchParams.get('catcard')) !== 'undefined' && searchParams.get('catcard') !== null && searchParams.get('catcard') === 'true') {
            //console.log('999'+searchParams.get('catcard'));
           returnVal = true;
           return returnVal;
       }
       var ocaInstance = component.get('v.ocaRegistration' +'-chkrec-');//ocaInstance.RecordType
        //console.log('check ocaInstance223' + JSON.stringify(ocaInstance));
       //&& typeof ocaInstance.RecordType !== undefined && ocaInstance.RecordType.Name === 'Cat Card Record Type'

        if (typeof ocaInstance !== 'undefined' && typeof (ocaInstance.RecordType) !== 'undefined' && ocaInstance.RecordType.Name === 'Cat Card Record Type') {
            return true;
      
        }
        // console,log('return val');
        return false;
    },

    isDualApplication: function (component) {
        const searchParams = new URLSearchParams(window.location.search);
        //console.log('searchParams'+searchParams);
        if ( typeof searchParams!== 'undefined' && typeof (searchParams.get('dual')) !== 'undefined' && searchParams.get('dual') !== null && searchParams.get('dual') === 'true') {
           return true;
       }
        var ocaInstance = component.get('v.ocaRegistration');
         //console.log('check ocaInstance11' + JSON.stringify(ocaInstance));

       if (typeof ocaInstance !== 'undefined' && ocaInstance !== null && typeof ocaInstance.RecordType !== 'undefined' && ocaInstance.RecordType.Name === 'OCA Dual Record Type') {
           return true;
      }
         //console.log('return val');
        return false;
    }, 
    // Added by harshdeep to send the product of interest tiles value for AU US: 75729
    isTileType: function (component) {
         const searchParams = new URLSearchParams(window.location.search);
          //console.log('searchParams tile'+searchParams);
         const tileType = searchParams.get('tile');
          //console.log('tileType'+tileType);
         return tileType || null;
        },
    // Added as part of ATOM
    cartIdRetrievel: function (name) {
        var value = "; " + document.cookie;
        var parts = value.split("; " + name + "=");
        if (parts.length == 2) return parts.pop().split(";").shift();
    },
    deleteCookie: function(name) {
        document.cookie = name + '=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;';
    },   
    getSettingsForAvailableFunctionality:function (component, event,helper,results,steps){
        //console.log('in available functionality helper' +results.Screen_Sequence__c);
        if(typeof results.Screen_Sequence__c !== 'undefined' && results.Screen_Sequence__c != null && results.Screen_Sequence__c != ''){
           
            var split_string = results.Screen_Sequence__c.split(';');
            for (let i = 0; i < split_string.length; i++) {
                // console.log('check value'+ split_string[i]);
                //newLogic = true;
                
                switch(split_string[i]){
                    case "Business Information":
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Business_Information_Title"),
                                component: "Business Information",
                                completed: false
                            });
                            // console.log('in first');
        
                        break;
                    case "Applicant Information":          
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Primary_Applicant_Summary_Title_New"),
                                component: "Applicant Information",
                                completed: false
                            });
                        break;
                    case "Financing" :                      
                        try {
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_FINANCING_TITLE"),
                                component: "Financing",
                                completed: false
                            });
                            
                        } catch (e) {
                            //console.log("model error is:" + e.message);
                        }
                        break;
                    case "ReviewSubmit" :
                            steps.push({
                                name: $A.get("$Label.c.GC_OCA_Sign_and_Submit_Title"),
                                component: $A.get("$Label.c.GC_OCA_Sign_and_Submit_Title"),
                                completed: false
                            });
                        break;
        
                }
            }
             //console.log('check steps--'+JSON.stringify(steps));
            
         }
    }, 
    isDynaicMenuHelper:function(component, event, helper){
        // console.log('is isDynamic');
        var isCatCard = helper.isCatCardApplication(component);
			// console.log('is true');
			var bType = component.get('v.businessTypeFromBusinessBackgrd');
			// console.log('btype in dynamic'+bType);
                component.set("v.ocaRegistration.Business_Type__c",bType);
                // console.log('is true 327'+component.get("v.ocaRegistration.Business_Type__c"));
		
		component.set("v.businessTypeFromEvent", bType);
		// console.log("#####" + helper.isCatCardApplication(component));
		var allSettings = {};
		//var requiredFields = {};
		var steps = [];
		var index = 0;
		var total = 0;
		component.set("v.modelLoaded", false);
		component.set("v.primeAppLoaded", false);
        // console.log("##### 646");
        var isCatCard = helper.isCatCardApplication(component);
		getCreditApplicationSetting.setCallback(this, function (actionResult) {
            var state = actionResult.getState();
        //    console.log("state = " + state);
           if (state === "SUCCESS") {
               var results = actionResult.getReturnValue();
            //    console.log("results = " + JSON.stringify(results));
               allSettings = Object.assign(allSettings, results);

              //  component.set("v.formSettings", JSON.stringify(allSettings));
               //console.log('Form Settings 45' + component.get("v.formSettings") );
                //console.log('current step = ' + event.getParam("currentStep"));
         var newLogic = false;
    // Added a new code to sequence by Santoshi for CatCard Screens
 if(typeof results.Screen_Sequence__c != undefined && results.Screen_Sequence__c != null && results.Screen_Sequence__c != ''){
    newLogic = true;
//    console.log('in available11--');
    helper.getSettingsForAvailableFunctionality(component, event,helper,results,steps); 
     }	
                total = steps.length - 1;
                helper.updateState(component, steps, index, total);
                helper.jumpToSavedState(component, event, helper);
           }
        });

		component.set(
			"v.progressTitle",
			$A.get("$Label.c.GC_NewCreditApplication")
		);
    },

})