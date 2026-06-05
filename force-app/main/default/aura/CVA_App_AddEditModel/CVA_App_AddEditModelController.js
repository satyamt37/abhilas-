({
	init: function (component, event, helper) {
    //console.log('CVA Wrapper='+JSON.stringify(component.get('v.CVAWrapper')));
   		var options1 = [];var options2 = [];
        /*var action1 = component.get("c.getStateList");
		action1.setCallback(this, function(response1) {
            var state1 = response1.getState();
            if (state1 === "SUCCESS") {
                 var arr1 = response1.getReturnValue() ;
                arr1.forEach(function(element) {
                    options1.push({ value: element, label: element });
                });
                component.set("v.stateOptions", options1);
            }
        });
        $A.enqueueAction(action1);
*/
        var action2 = component.get("c.getStateMap");
		action2.setCallback(this, function(response2) {
            var state2 = response2.getState();
            if (state2 === "SUCCESS") {
                	var arr2 = response2.getReturnValue() ;
                //console.log(arr2);
                component.set("v.stateObject", arr2);
                 var custs = [];
                //for(var arr2 in conts){
                for(var  conts in arr2){
                   // console.log(conts);
                    options1.push({value:conts, label:conts});
                    //console.log(conts[key]);
                }
                component.set("v.stateOptions", options1);
            }
        });
        $A.enqueueAction(action2);

        /* // model in a picklist
        var options = [];
        var action = component.get("c.searchProductList");
		//action.setParams({ str : 'CVA' });
		action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                 var arr = response.getReturnValue() ;
                arr.forEach(function(element) {
                    options.push({ value: element, label: element });
                });
                component.set("v.statusOptions", options);
            }
        });
        
        $A.enqueueAction(action);
		
        */
	},
    
    
    
    handleChange: function (component, event) {
        // This will contain the string of the "value" attribute of the selected option
        var selectedOptionValue = event.getParam("value");
        component.set("v.selectedOptionValue",selectedOptionValue);
        
         var cmpEvent = component.getEvent("selectedStateOptionValue");
        // Get the value from Component and set in Event
        cmpEvent.setParams( { "selectedStateOptionValue" : component.get("v.selectedOptionValue") } );
        cmpEvent.fire();
         
    },  
    
	  doAction: function (component, event) {
        var params = event.getParam('arguments');
        if (params) {
            if(params.isEdit == 'Y')
            	component.set("v.isDisabled",true);
            else
                component.set("v.isDisabled",false);
        }
      },
    
	searchEquipment: function (component, event, helper) {
		if (!$A.util.isEmpty(component.get("v.CVAWrapper.ModelName"))) {
			var searchtext = component.get("v.CVAWrapper.ModelName");
			if (searchtext.length < 2) {
				var toastEvent = $A.get("e.force:showToast");
				toastEvent.setParams({
					"title": $A.get("$Label.c.GP_Error"),
					"message": $A.get("$Label.c.MQA_QApp_Search_Minimum_Message"),
					"type": "error"
				});
				toastEvent.fire();
			}
			else {
				//fetch the products to be displayed
				var productListAction = component.get("c.searchProductList");
				productListAction.setParams({
					"inputSearch": component.get("v.CVAWrapper.ModelName"),
                    "validate":"N"
				});
				productListAction.setCallback(this, function (response) {
					component.set("v.savingForm", false);
					var state = response.getState();
					if (state === "SUCCESS") {
						var result = response.getReturnValue();
							component.set("v.showSearchModal", true);
							component.set("v.equipmentProductsList", result.prdcts);
						}
                    else {
							var toastEvent = $A.get("e.force:showToast");
							toastEvent.setParams({
					            "title": $A.get("$Label.c.GP_Error"),
								"message": $A.get("$Label.c.CVA_Nomachine"),
								"type": "error"
							});
							toastEvent.fire();
					}
				});
				component.set("v.savingForm", true);
				$A.enqueueAction(productListAction);
				helper.setColumns(component, event, helper);
			}
		}
		else {
			var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": $A.get("$Label.c.GP_Error"),
				"message": $A.get("$Label.c.MQA_QApp_Search_Minimum_Message"),
				"type": "error"
			});
			toastEvent.fire();
		}
	},

	closeModal: function (component, event, helper) {
		component.set("v.showSearchModal", false);
		component.set("v.disableModelInput", true);
	},

	handleRowAction: function (component, event, helper) {
		var action = event.getParam("action").name;
		var row = event.getParam("row");
		if (action == "Select") {
			component.set("v.CVAWrapper.ModelName", row.model__c);
            component.set("v.showSearchModal", false);
			component.set("v.disableModelInput", true);
		}
	},

	handleFormValidation: function (component, event, helper) {
		//var allValid = helper.allFieldsValid(component, event, helper) && (component.get("v.equipment.model__c") != null);
		var allValid = helper.allFieldsValid(component, event, helper); // Add model ???
		return allValid;
	},
    
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
        	}
        }
        else {
             return;
        }

	}

})