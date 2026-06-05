({
	init: function (component, event, helper) {
        //console.log('CVA Wrapper'+JSON.stringify(component.get('v.CVAWrapper')));
        if(component.get('v.equipmentList') != null)
        {
        	 helper.setQuoteColumns(component, event, helper);
        }
         var model =  component.get('v.CVAWrapper.ModelName');
         if($A.util.isUndefinedOrNull(model) || $A.util.isEmpty(model))
         {
            var objCompB = component.find('equimentAdd');
        	objCompB.sampleMethod("N");
         }
         else
         {
            var objCompB = component.find('equimentAdd');
        	objCompB.sampleMethod("Y");
         }   
 	},
     quoteRowSelected: function(component, event, handler){
        var addEquipCmp = component.find('equimentAdd');
      	var countryName = addEquipCmp.get('v.CVAWrapper.statelist');
        
        var stateCVAEpp = addEquipCmp.get('v.stateObject');
        var blockEpp = stateCVAEpp[countryName];
        
        var selectedRows = event.getParam('selectedRows'); 
        var setRows = [];
        for ( var i = 0; i < selectedRows.length; i++ ) {
			setRows.push(selectedRows[i].Id);
            /*if((selectedRows[i].epp == null || selectedRows[i].epp == '' || selectedRows[i].epp == undefined)&& blockEpp)
            {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": $A.get("$Label.c.GP_Error"),
                    "message": 'The customer state selected does not allow for Customer Value Agreements w/ EPP. Please select a CVA option that does not include EPP',//$A.get("$Label.c.CVA_Error_Add_Model") ,
                    "type": "error"
                });
                toastEvent.fire();
		
            }
            else
            {
            	setRows.push(selectedRows[i].Id);
            }*/
 		}	
           var allSelectedQuoteRows = [];
           //console.log('Total'+component.get('v.equipmentList') );
           var table = component.get('v.equipmentList');
           
           for(var j = 0; j < table.length; j++){
               var row = table[j];
               row.isSelected = setRows.includes(row.Id);
               //console.log(setRows+'--->'+(row.Id));
               if(row.isSelected){
                        allSelectedQuoteRows.push(row);
           }
        }
         
         component.set('v.CVAWrapper.ModelOffers',allSelectedQuoteRows);
         component.set('v.SelectedQuoteRows',setRows);
         //console.log(JSON.stringify(component.get('v.CVAWrapper')));
         
    },

	nextSection: function (component, event, helper) {
        var selectedRows = component.get("v.CVAWrapper.ModelOffers");
        var modelSelected = component.get("v.SelectedQuoteRows");
		var equipmentList = component.get("v.equipmentList");
        var serialNoValid = component.get("v.CVAWrapper.SerialNo");
        var addEquipCmp = component.find('equimentAdd');
      	var countryName = addEquipCmp.get('v.CVAWrapper.statelist');
        var stateCVAEpp = addEquipCmp.get('v.stateObject');
        var blockEpp = stateCVAEpp[countryName];
        var otherValid = true;
        var isValid =helper.checkValidation(component, event, helper);
        //if(isValid){
           if(equipmentList.length == 0){
               otherValid = false;
			var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": $A.get("$Label.c.GP_Error"),
				"message": $A.get("$Label.c.CVA_Error_Add_Model") ,
				"type": "error"
			});
			toastEvent.fire();
		}
        else if($A.util.isUndefinedOrNull(modelSelected) || modelSelected.length == 0){
            otherValid = false;
			var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": $A.get("$Label.c.GP_Error"),
				"message": 	 $A.get("$Label.c.CVA_Error_Add_Offer"),
				"type": "error"
			});
			toastEvent.fire();
		}
            else if ($A.util.isUndefinedOrNull(serialNoValid) || serialNoValid.length < 8) {
                otherValid = false;
				var toastEvent = $A.get("e.force:showToast");
				toastEvent.setParams({
					"title": $A.get("$Label.c.GP_Error"),
					"message": $A.get("$Label.c.CVA_Serial_No_Error"),
					"type": "error"
				});
				toastEvent.fire();
           }
            for ( var i = 0; i < selectedRows.length; i++ ) {
			if(!($A.util.isUndefinedOrNull(selectedRows[i].epp) ) && blockEpp)
            {
                	otherValid = false;
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": $A.get("$Label.c.GP_Error"),
                    "message": 'The customer state selected does not allow for Customer Value Agreements w/ EPP. Please select a CVA option that does not include EPP',//$A.get("$Label.c.CVA_Error_Add_Model") ,
                    "type": "error"
                });
                toastEvent.fire();
	       }
        }            
       
            if(isValid && otherValid){
			//helper.processFinalOutput(component, event, equipmentList);
			var nextSection = component.getEvent("nextSection");
			nextSection.fire();
		}
        //}
  	},

	cancelSection: function (component, event, helper) {
		var cancelSection = component.getEvent("cancelSection");
		cancelSection.fire();
	},
  
    delEquipmentToList: function (component, event, helper) {
	    var emptyobj = [];
        var emptyVal = '';
        component.set("v.equipmentList", emptyobj);
        component.set("v.CVAWrapper.SerialNo", emptyVal);
        //component.set("v.CVAWrapper", emptyobj);
        var objCompB = component.find('equimentAdd');
        objCompB.sampleMethod("N");
    },
  	
    addEquipmentToList: function (component, event, helper) {
		var addEquipCmp = component.find('equimentAdd');
        var model =  addEquipCmp.get('v.CVAWrapper.ModelName');
        var isValid =helper.checkValidation(component, event, helper);
        if(isValid){
          if( component.get("v.equipmentList").length < 1){
			 helper.getOffer(component, event, helper, model);
             helper.setQuoteColumns(component, event, helper);
             var objCompB = component.find('equimentAdd');
             objCompB.sampleMethod("Y");
			}
			else{
				var toastEvent = $A.get("e.force:showToast");
				toastEvent.setParams({
					"title": $A.get("$Label.c.GP_Error"),
					"message": $A.get("$Label.c.CVA_One_Model_Error"),
					"type": "error"
				});
				toastEvent.fire();
			}
        }
	},
    
     handleComponentEvent : function(component, event) {
        var selectedStateOptionValue = event.getParam("selectedStateOptionValue");
         component.set("v.selectedOptionValue",selectedStateOptionValue);
        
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