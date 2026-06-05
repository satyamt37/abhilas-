({
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.GC_LoggedOut_Tile4_Button"),
            "message": message
        });
        resultsToast.fire();    
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": $A.get("$Label.c.GC_LoggedOut_Tile4_Button"),
            "duration": "5000",
            "message": message
        });
        resultsToast.fire();    
    },
    validateInputs: function(component, event) {
        var isDealerUser = component.get('v.isDealerUser');
        var inputs = [].concat(
            component.find('supportrequesdata') || [],
            component.find('inqTypeSelect') || [],
            isDealerUser ? [] : (component.find('accountSelect') || [])
        );
		
		var allValid = (Array.isArray(inputs) ? inputs : [inputs]).reduce(function (validSoFar, inputCmp) {
			//inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, true);
		component.set("v.submiBtntDisabled", !allValid);
    },
    fireGAEvent: function(component, state) {
        var selectedInqType = component.get('v.selectedInqType');
        document.dispatchEvent(new CustomEvent
            ("updateFormSubmitted", 
                { "detail" : 
                    { event: "formSubmitted", 
                        pagePath: '/contactsupport', 
                        formName: 'Contact Us',
                        formContent: selectedInqType, 
                        formStatus: state,
                        formLocation: 'MCFContactUs_ContactUS'
                    },
                bubbles: true, 
                composed: true
                }
            )
        );
    }
})