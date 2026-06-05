({
	/* ==================== start your code here =================== = */

	init: function (component, event, helper) {
        //Testing
        //console.log("showemail", component.get('v.showEmailForm') );
        //console.log("showAddressModal", component.get('v.showAddressModal') );
        helper.setupAccountInQuoteWrapper(component, event, helper);
		component.set('v.progressTitle', $A.get("$Label.c.MQA_CreateNewQuote"));
        var getUserTypeAction = component.get('c.getUserType');
		getUserTypeAction.setCallback(this, function(response){
			component.set("v.savingForm", false);
			var state = response.getState();
			if (state === "SUCCESS") {
				var results = response.getReturnValue();
				component.set("v.userType", results);
                var template = _GCUtility.getURLParamValue("template");
         		if(results == 'Dealer' && (template == 'create' || template == 'edit'))
                {
                     component.set("v.isTemplate", true);
                }
                else
                {
                     component.set("v.isTemplate", false);
                }
				helper.showTemplateModal(component, event, helper, results);
			}
			else{
				var errors = response.getError();
				if (errors) {
					component.find('notifLib').showToast({
						"message": errors[0].message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
		});
		component.set("v.savingForm", true);
		$A.enqueueAction(getUserTypeAction);
	},

	cancelSection: function (component, event, helper) {
		helper.goToHome();
	},

    sendQuoteEmail: function (component, event, helper) {
		alert('in send quote email');
	},

	nextSection: function (component, event, helper) {
		var currentIndex = component.get('v.currentIndex');
		var totalSteps = component.get('v.totalSteps');
		var steps = component.get('v.progressStepper');
		steps[currentIndex].completed = true;
		if (currentIndex < totalSteps) {
			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
			currentIndex = currentIndex + 1;
			helper.updateState(component, steps, currentIndex, totalSteps);
		}
		else {

		}
	},
    
    //Changes made by Michael Bradshaw for #5851
    previousSection: function (component, event, helper) {
		var currentIndex = component.get('v.currentIndex');
		var totalSteps = component.get('v.totalSteps');
		var steps = component.get('v.progressStepper');
		if (currentIndex > 0) {
			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
            steps[currentIndex].completed = false;
			currentIndex = currentIndex - 1;
			helper.updateState(component, steps, currentIndex, totalSteps);
		}
		else {

		}
	},

	jumpToSection: function (component, event, helper) {
		var jumpToIndex = event.getParam("currentStep") * 1;
		var totalSteps = component.get('v.totalSteps');
		var steps = component.get('v.progressStepper');
		var currentIndex = component.get('v.currentIndex');
		var currentStepIsCompleted = steps[currentIndex].completed;

		window.scroll({
			top: 0,
			left: 0,
			behavior: "smooth"
		});

		helper.updateState(component, steps, jumpToIndex, totalSteps);
	},

	calculateQuote: function (component, event, helper) {
		helper.calculate(component);
	},

	getQuoteSelections: function(component, event, helper){
		var quoteLines = event.getParam('selectedRows');
		component.set('v.quoteSelections', quoteLines);

		var wrapper = component.get('v.quoteWrapper');
		wrapper.quotes = quoteLines;
		component.set('v.quoteWrapper', wrapper);
	},

	accountSelectedCreated: function(component, event, helper){
        //console.log("in accountSelectedCreated");
		var accountId = event.getParam('accountId');
        var isNew = event.getParam('isNew');
      //  alert('isNew3'+isNew);
		var wrapper = component.get('v.quoteWrapper');
		wrapper.accountId = accountId;
		component.set('v.quoteWrapper', wrapper);
        //Open Address pop up
         if (wrapper.finalQuote) {
              component.set("v.accountId", wrapper.accountId);
              helper.validateAddress(component, component.get("v.accountId"),isNew);
             
			}
            else {
            //  alert('isNew4'+isNew);
          	  helper.saveOpportunity(component, event, helper,isNew);
            }
            
	},

	saveToTemplate: function(component, event, helper){
		var templateDetails = event.getParam('templateDetails');
		var wrapper = component.get('v.quoteWrapper');
        
        //console.log("quotewrapper: ", wrapper);
		wrapper.quoteTemplateName = wrapper.quoteName;//templateDetails.name;
        
        //???wrapper.contactName = wrapper.contactName;
		wrapper.quoteTemplateStartDate = wrapper.startDate;
		wrapper.quoteTemplateExpirationDate = wrapper.expirationDate;
		component.set('v.quoteWrapper', wrapper);
		helper.saveToTemplate(component, event, helper);
	},

	cancelModal: function(component, event, helper){
		component.set("v.showQuoteTemplateModal", false);
		 helper.doSetup(component, null, component.get("v.selectedTemplate"));
		//helper.loadTemplate(component, '');
	},

	startQuote: function(component, event, helper){
		component.set("v.showQuoteTemplateModal", false);
		helper.doSetup(component, null, component.get("v.selectedTemplate"));
	},

    //Added by Michael B for #7105
    handleAddressModalClose : function(component, event, helper) {
    	helper.saveOpportunity(component, event, helper,true);
    },
    
    handleregulatedValueChangeEvent: function(component, event, helper) {
        //console.log('handleregulatedValueChangeEvent evnt QAPP');
        var valueFromChild = event.getParam("message");
        component.set("v.regulatedValue", valueFromChild);
    }
		/* ==================== end your code here =================== = */

})