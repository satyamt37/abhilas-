({    
   /* ==================== Start of code ========================= */
    
    showErrorToast : function(component) {
     component.helper.showErrorToast(component);
    },
        
    showSuccessToast : function(component) {
     component.helper.showSuccessToast(component);
    },

    MoveLabelUpIfHasValue: function(component,event,helper) {
        //debugger;
    var args = event.getParam('arguments');
    if (!args) {
        return;
    }

    var controlArray = args.controlArray;

  
    if (Array.isArray(controlArray)) {
      for (var i = 0; i < controlArray.length; i++) {
        var control = controlArray[i];
        if (control.get("v.placeholder") !== undefined && control.get("v.readonly")===false) {
          if (control.get("v.value")) {
            control.set("v.variant", '');
          }
        }
      }
    } else {
      if (controlArray.get("v.placeholder") !== undefined) {
        if (controlArray.get("v.value")) {
          controlArray.set("v.variant", '');
        }
      }
    }
  },


    
    
    
    
   /* ==================== End of code ========================= */    
})