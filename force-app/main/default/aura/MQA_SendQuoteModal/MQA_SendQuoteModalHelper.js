({
  redirectToExceptionPage: function() {
    var urlEvent = $A.get("e.force:navigateToURL");
    urlEvent.setParams({ url: "/error" });
    urlEvent.fire();
  },

  goToLink: function(component, event) {
      component.set('v.pills', []);
      component.set("v.errorMessage","");
    if (component.get("v.link")) {
      var urlEvent = $A.get("e.force:navigateToURL");
      urlEvent.setParams({ url: component.get("v.link") });
      urlEvent.fire();
    }
  },

  validateForm: function(component, event, helper) {
    var fields = component.find("emailField");
    var allFields = [];

    if (fields.length === undefined) {
      allFields.push(fields);
    } else allFields = fields;

    var validSoFar = true;
    for (var i = 0; i < allFields.length; i++) {
      var control = allFields[i];
      control.showHelpMessageIfInvalid();
      validSoFar = validSoFar && control.get("v.validity").valid;
    }

    return validSoFar;
  },
    
   /* 
    getURL: function (component, event, helper){
     // alert(component.get('v.opportunityId'));
            var action = component.get('c.viewQuoteLetter');
        action.setParams({
            oppId: component.get('v.opportunityId'),
            language : 'en_US'
        });
        action.setCallback(this, function (response) {
            var state = response.getState(); 
            console.log('state -->' +state)
            if (state === "SUCCESS") {
                var byteCharacters = atob(response.getReturnValue());
                var byteNumbers = new Array(byteCharacters.length);
                for (var i = 0; i < byteCharacters.length; i++) {
                    byteNumbers[i] = byteCharacters.charCodeAt(i);
                }
                var byteArray = new Uint8Array(byteNumbers);
                var file = new Blob([byteArray], { type: 'application/pdf;base64' });
                var fileURL = URL.createObjectURL(file);
                window.open(fileURL);
                
                var spinner = component.find("mySpinner");
                $A.util.addClass(spinner, "slds-hide");
                
            }
            else { 
                console.log('error -->' );
                console.log('state -->' +response.getError())
                
                component.find('notifLib').showToast({
                    "message": response.getError(),
                    "variant": "error",
                    "mode": "dismissable"
                });
            }
        });
        
        $A.enqueueAction(action);  
    },
*/
  getTheQuote: function(component, helper) {
    var action = component.get("c.getOpportunityById");
    action.setParams({ theId: component.get("v.opportunityId") });
    action.setCallback(this, function(response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        component.set("v.op", response.getReturnValue());
      } else if (state === "ERROR") {
        var errors = response.getError();
        if (errors) {
          if (errors[0] && errors[0].message) {
            component.find("notifLib").showToast({
              message: errors[0].message,
              variant: "error",
              mode: "dismissable"
            });
          }
        }
      }
    });
    $A.enqueueAction(action);
  },

  sendOpportunityEmail: function(component, helper, language) {
    var action = component.get("c.updateOpportunity");
    action.setParams({
      opp: component.get("v.op"),
      language: language
    });

    // Set up the callback
    action.setCallback(this, function(actionResult) {
      component.set("v.serverAction", false);

      var state = actionResult.getState();
      if (state === "SUCCESS") {
        var results = actionResult.getReturnValue();

        if (results.success) {
          component.set("v.showModal", false);
          component.find("notifLib").showToast({
            message: results.message,
            variant: "success",
            mode: "dismissable"
          });
          component.set("v.showModal", false);
          helper.resetValues(component, helper);  
          helper.goToLink(component);
        } else {
          component.find("notifLib").showToast({
            message: results.message,
            variant: "error",
            mode: "dismissable"
          });
        }
      } else {
        helper.redirectToExceptionPage();
      }
    });
    component.set("v.serverAction", true);
    $A.enqueueAction(action);
  },

  canShowNewEmailField: function(
    component,
    event,
    helper,
    control,
    messageToShow
  ) {
    if (!control) {
      component.find("notifLib").showToast({
        message: messageToShow,
        variant: "error",
        mode: "dismissable"
      });
      return false;
    }
    return true;
  },

  resetValues: function(component, helper) {
    component.set("v.additionalEmail1Flag", false);
    component.set("v.additionalEmail2Flag", false);
    component.set("v.additionalEmail3Flag", false);
    component.set("v.contactPrimaryEmail", "");
    component.set("v.additionalEmail1", "");
    component.set("v.additionalEmail2", "");
    component.set("v.additionalEmail3", "");
    component.set('v.pills', []);
  },
    
    addNewPills: function(cmp, helper, inputVal) {
     var uid = cmp.get('v.UID'); //Auto gen
     var newuid = uid +1 ;   
     var pills = cmp.get('v.pills');
        if(inputVal.length>1){
        pills.push({
          id: 'labelgen'+newuid,
          label: inputVal,
          isValid: true,
        });
            cmp.set('v.UID', newuid);
            cmp.set('v.pills', pills);
        }
  },
});