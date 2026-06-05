({
	init: function(component, event, helper) {
		helper.setColumns(component, event, helper);
		helper.getDataContent(component, event, helper);
		component.set('v.Data', component.get('v.activeTableData'));
	},
    
    quoteRowSelected: function(component, event, helper) {
    var selectedRows = event.getParam('selectedRows'); 
        var setRows = [];
        for ( var i = 0; i < selectedRows.length; i++ ) {
            setRows.push(selectedRows[i].Id);
            //console.log(selectedRows[i].Id);
 		}
    },

    handleRowAction: function (component, event, helper) {
		var action = event.getParam("action").name;
		var row = event.getParam("row");
       // console.log();
		if (action == "Quote Letter") {
        var action = component.get("c.generateCVALetter");
		component.set('v.openTCDialog', false);
                    
        action.setParams({ qid : row.quoteNo });
        action.setCallback(this, function(response) {
		   var state = response.getState();
            if (state === "SUCCESS") {
                //window.open("", "myUniqueWindow");
                  var document = response.getReturnValue();
              if(document.docPublicUrl !=null )
             	window.open(document.docPublicUrl, "myUniqueWindow");
                else
                    {
                    	//console.log('PDF generation error'); 
                        
                        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error Message',
            message:'Failed to Generate PDF, please try after sometime',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
                    }
                /*   var res = response.getReturnValue(); 
                   console.log(res);
                    component.set('v.pdfURL',res);
                    helper.goToLink(component);
                    //var url = 'https://quoteapp-catfinancialna.cs66.force.com/CVA_QuoteGenerate';
                    window.open(res);
                  */  
               }
            else if (state === "ERROR") {
                var errors = response.getError();
              /*  if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } 
                else {
                    console.log("Unknown Error");
                } */
            }
        });
        $A.enqueueAction(action);
        
        
		}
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