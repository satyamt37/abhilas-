({
	getOffer: function (component, event, helper, model) {
         var action = component.get("c.fetchData");
   
        action.setParams({ modelParam : model,selectedOptionValue: component.get('v.selectedOptionValue')});
        action.setCallback(this, function(response) {
		   var state = response.getState();

            if (state === "SUCCESS") {
                component.set("v.equipmentList", response.getReturnValue());
               }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                       // console.log("Error message: " + 
                                   // errors[0].message);
                    }
                } 
                else {
                    //console.log("Unknown Error");
                }
            }
        });
        $A.enqueueAction(action);
    },
	checkValidation:function (component, event, helper) {
        var addEquipCmp = component.find('equimentAdd');
        var quoteName =  addEquipCmp.get('v.CVAWrapper.QuoteName');
        var model =  addEquipCmp.get('v.CVAWrapper.ModelName');
        // Removing validation of serNo when clicking Add Equipment - MPV
        //var serNo =  addEquipCmp.get('v.CVAWrapper.SerialNo');
        var countryName =  addEquipCmp.get('v.CVAWrapper.statelist');
        var stateCVAEpp = addEquipCmp.get('v.stateObject');
        var blockEpp = stateCVAEpp[countryName];
        var selectedOffers = component.get('v.CVAWrapper.ModelOffers');
       
        //console.log(blockEpp);
    	//console.log(quoteName +'|'+model +'|'+countryName+'|'+stateCVAEpp);
        
        if(($A.util.isUndefinedOrNull(quoteName) || $A.util.isEmpty(quoteName)  || $A.util.isEmpty(model) 
            || $A.util.isUndefinedOrNull(model)  || $A.util.isUndefinedOrNull(countryName)))
        {
            var toastEvent = $A.get("e.force:showToast");
				toastEvent.setParams({
					"title": $A.get("$Label.c.GP_Error"),
					"message": $A.get("$Label.c.cva_mandatory"),
					"type": "error"
				});
				toastEvent.fire();
            	return false;
        }
     /*   if(selectedOffers.length > 0)
        {
             for(var j = 0; j < selectedOffers.length; j++){
               var row = selectedOffers[j];
               if(row.epp == )
          
        }*/
        else 
        {
             return true;
    	 }
	},
    
	setQuoteColumns: function (component, event, helper) {
		component.set("v.columns", [
            {label: 'ProductType', fieldName: 'classification', type: 'text', sortable: true,"initialWidth":80},
            {label: 'Terms', fieldName: 'Term', type: 'text', sortable: true,"initialWidth":70},
            {label: 'Hours', fieldName: 'Hours', type: 'text', sortable: true,"initialWidth":70},
            {label: 'PrevMainParts', fieldName: 'prevMainParts', type: 'text', sortable: true, "initialWidth": 90},
            {label: 'EPP', fieldName: 'epp', type: 'text', sortable: true,"initialWidth":60},
		    {label: 'Digital', fieldName: 'digital', type: 'text', sortable: true,"initialWidth":78},
            {label: 'Amount', fieldName: 'totalPrice', type: 'currency', sortable: true,"initialWidth":80}
		]);
	},

	processFinalOutput: function(component, event, equipmentList){
        var modelSelected = component.get("v.selectedQuoteRows");
	},
})