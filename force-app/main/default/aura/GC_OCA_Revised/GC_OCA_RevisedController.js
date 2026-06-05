({
	init: function (component, event, helper) {
		
		var device = $A.get("$Browser.formFactor");
		if (device == "PHONE") component.set("v.isMobile", true);
		else component.set("v.isMobile", false);
		var allSettings = {};
	
		var steps = [];
		var index = 0;
		var total = 0;
		// var getBaseURL = component.get("c.getOCATabURL");
		// getBaseURL.setCallback(this, function (actionResult) {
		// 	var results = actionResult.getReturnValue();
			
		// 	component.set("v.baseURL", results);
		// });
		// $A.enqueueAction(getBaseURL);
        var isCatCard = helper.isCatCardApplication(component);
		var isDual = helper.isDualApplication(component);
		var cartId = helper.cartIdRetrievel('cartId');
		var isTile = helper.isTileType(component); // US: 75729
		//  console.log('inside pp--'+isCatCard);
		//  console.log('inside pp isDual--'+isDual);
		//  console.log('inside pp isTile--'+isTile);
 		var getApplication = component.get("c.getApplication");
           getApplication.setParams({
 		 	isCatCard:isCatCard,
			  isDual:isDual,
			  cartId:cartId,
			  isTileType :isTile // US: 75729
		 });
		//  console.log('inside getapplication 30--'+getApplication);
		 getApplication.setCallback(this, function (actionResult) {
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
                //console.log(" results 35 "+JSON.stringify(results));
				if (!results) {
					helper.showWarning(component);
				}
				
				// console.log('check results4444--'+JSON.stringify(results));
				if(typeof results.ocaObj != 'undefined')
				component.set("v.ocaRegistration",results.ocaObj);
				if(typeof results.creditRec != 'undefined' ){
					helper.getSettingsForAvailableFunctionality(component, event,helper,results.creditRec,steps); 
				}
                //console.log('check steps--46 '+JSON.stringify(steps));
				total = steps.length - 1;
				helper.updateState(component, steps, index, total);
				helper.jumpToSavedState(component, event, helper);
				helper.deleteCookie('cartId');
			}
		});
		$A.enqueueAction(getApplication);
			// console.log('check catcard---'+isCatCard);
			component.set('v.isCatCard', isCatCard);
	},

	


	goToHome: function (component, event, helper) {
		helper.goToHome();
	},


	nextSection: function (component, event, helper) {
		var currentIndex = component.get("v.currentIndex");
		var totalSteps = component.get("v.totalSteps");
		var steps = component.get("v.progressStepper");
		component.set('v.fromSave', false); 
		var businessType = event.getParams("businessType");
		//console.log('BusinessType OCA' + JSON.stringify(businessType));
		var isOwnerOrPrincipal = event.getParams("isOwnerOrPrincipal");
		//console.log ('is principal or owner = ' + JSON.stringify(isOwnerOrPrincipal));
		component.set("v.businessType", businessType);
		var ocaData = event.getParams("detail");
		component.set("v.ocaRegistration",ocaData.oca);

		component.set("v.isOwnerOrPrincipal", isOwnerOrPrincipal);
		
		steps[currentIndex].completed = true;

		if (currentIndex < totalSteps) {
			 //console.log('in next section parent if');

			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
			currentIndex = currentIndex + 1;
			component.set("v.currentIndex", currentIndex);
			helper.updateState(component, steps, currentIndex, totalSteps);
		} else {
			 //console.log('in next section parent else');
			window.open("gc-oca-confirmation", "_self");

		//	helper.submitApplication(component, event, helper, function () {
				
		//	});
			// var ocaRegistration = component.get('v.ocaRegistration');
			// var isCatCard = component.get('v.isCatCard');
 
			
			//  if(isCatCard )
			//  {
			//  	window.open("gc-oca-confirmation", "_self");
	
		    //  }  
			//    else {
			//  	  window.open("gc-oca-tab", "_self");	
			//    }
			 
		} 

		
	},

	
	jumpToSection: function (component, event, helper) {
		var jumpToIndex = event.getParam("currentStep") * 1;
		var totalSteps = component.get("v.totalSteps");
		var steps = component.get("v.progressStepper");
		var currentIndex = component.get("v.currentIndex");
		var currentStepIsCompleted = steps[currentIndex].completed;
		component.set('v.jumpToIndex',jumpToIndex);

		window.scroll({
			top: 0,
			left: 0,
			behavior: "smooth"
		});
		//save ongoing work if the jump is from a completed step
		if (currentStepIsCompleted) {	
			//Calling save method to save the values after clicking on progress stepper
			helper.callSaveApplication(component, event,currentIndex);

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
			component.set("v.currentIndex", currentIndex);
				helper.updateState(component, steps, jumpToIndex, totalSteps);
		} else {
			component.set("v.currentIndex", jumpToIndex);
			helper.updateState(component, steps, jumpToIndex, totalSteps);
		}
	},

	prevSection: function (component, event, helper) {
		// console.log('in next section parent cmp');
		var currentIndex = component.get("v.currentIndex");
		var totalSteps = component.get("v.totalSteps");
		var steps = component.get("v.progressStepper");
		component.set('v.fromSave', false); 
		// Added to track next button click
        //console.log('nextSection fromSave2 :'+component.get('v.totalSteps'));
		//console.log('nextSection progressStepper :'+JSON.stringify(component.get('v.progressStepper')));
		//San change adding for owner business type
		//console.log('is submit button pressed'+component.get("v.isSubmitButtonPressed"));
		var ocaData = event.getParams("detail");
		component.set("v.ocaRegistration",ocaData.oca);

		// console.log('eventDetail1' + JSON.stringify(ocaData.oca));
		//component.set("v.isOwnerOrPrincipal", isOwnerOrPrincipal);
		
		steps[currentIndex].completed = true;

		if (currentIndex < totalSteps) {
			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
			currentIndex = currentIndex - 1;
			component.set("v.currentIndex", currentIndex);
			helper.updateState(component, steps, currentIndex, totalSteps);
		} else {
			// window.open("gc-oca-tab", "_self");	
		//	helper.submitApplication(component, event, helper, function () {
				
		//	});
			// var ocaRegistration = component.get('v.ocaRegistration');
			// var isCatCard = component.get('v.isCatCard');
 
			
			//  if(isCatCard )
			//  {
			//  	window.open("gc-oca-confirmation", "_self");
	
		    //  }  
			//    else {
			//  	  window.open("gc-oca-tab", "_self");	
			//    }
			 
		} 

		
	},
	

	logTheValues: function (component, event, helper) {
	},

	scriptsLoaded: function(component, event, helper) {
    },
	handlerCatCardEvts: function(component, event, helper) {
		// console.log('in main cmp evt');
		var bType = event.getParam("businessType");
		// console.log('bType = '+bType);
		component.set('v.businessTypeFromBusinessBackgrd',bType);
		component.set('v.ocaRegistration.Business_Type__c',bType);
		// console.log('bType  567= '+bType);
		helper.isDynaicMenuHelper(component, event, helper);
		// console.log('bType  600= '+bType);
    },
    getValueFromLwc : function(component, event, helper) {
		component.set("v.inputValue",event.getParam('value'));
	},
	handleClick : function (cmp, event, helper) {
        var name = event.getParam('Name');
        var city = event.getParam('City');
        cmp.set("v.name", name);
        cmp.set("v.city", city);
         
        //fire toast message
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "mode" : 'sticky',
            "title" : "Success",
            "message" : 'call from LWC component',
            "type" : "success"
        });
        toastEvent.fire();
    }
});