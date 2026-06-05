({
  /* ===================================  Your code starts from here ==================== */

  getCurrencyOptions: function(component, event) {
    var quoteInputs = component.get("v.quoteInputSettings");
	//console.log('quoteInputs --> ' + JSON.stringify(quoteInputs) );
    if (quoteInputs["Currency"]) {
      component.set("v.currencyOptions", quoteInputs["Currency"].choices);
    }
      //US11254 SP. 
      //console.log('quoteInputs["CustomerIntent"] --> ' + JSON.stringify(quoteInputs["CustomerIntent"]) );
      if (quoteInputs["CustomerIntent"]) {
          component.set("v.customerIntentOptions", quoteInputs["CustomerIntent"].choices);
          component.set("v.quoteWrapper.customerIntent", quoteInputs["CustomerIntent"].value); //US12863 by SP
      }
       //US11254 SP Changes end
  }, 
	
    validateTemplateForm: function(component, event, helper) {
    var allValid = true;
    allValid = helper.validateFields(
      component,
      event,
      helper,
      component.find("fieldId")
    );
	return allValid;
},
    
    validateForm: function(component, event, helper) {
    var isQuoteControlsValid = helper.validateQuotesControls(
      component,
      event,
      helper
    );
      
    var isAccountsControlsValid = helper.validateAccountControls(
      component,
      event,
      helper
    );
    return isQuoteControlsValid && isAccountsControlsValid;
  },

  validateQuotesControls: function(component, event, helper) {
    var allValid = true;
    allValid = helper.validateFields(
      component,
      event,
      helper,
      component.find("fieldId")
    );

    var custControl = component.find("customer");
    var fields = custControl.find("fieldId");
    if (custControl) {
      var valid = helper.validateFields(component, event, helper, fields);
      allValid = allValid && valid;
    }

    return allValid;
  },

  validateAccountControls: function(component, event, helper) {
    var allValid = true;
    var custControl = component.find("customer");
    var fields = custControl.find("fieldId");
    if (custControl) {
      allValid = helper.validateFields(component, event, helper, fields);
    }
    return allValid;
  },

  validateFields: function(component, event, helper, fields) {
    var allFields = [];
    if (Array.isArray(fields)) {
      allFields = fields;
    } else {
      allFields.push(fields);
    }

    var allValid = allFields.reduce(function(validSoFar, inputCmp) {
      inputCmp.showHelpMessageIfInvalid();
      return validSoFar && !inputCmp.get("v.validity").valueMissing;
    }, true);
    return allValid;
  },

  setDefaultValues: function(component, event, helper) {
      //debugger;
    let quoteWrapper = component.get("v.quoteWrapper");
    quoteWrapper.quoteName = "test";
    quoteWrapper.userType = "0012900000b8Zo3AAE";
    quoteWrapper.equipPrice = 3423;
    component.set("v.quoteWrapper", quoteWrapper);
  },

  /* ===================================  Your code ends here ==================== */
});