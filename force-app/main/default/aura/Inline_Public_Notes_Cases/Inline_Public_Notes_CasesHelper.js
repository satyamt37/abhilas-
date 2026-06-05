/**
 * @author  ahabit, salesforce.com
 * @date    6/26/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 6/21/18     ahabit			Initial Creation (US352)
 */
({
	//function to get Public Notes from Apex Controller
	getPublicNotes : function(component, event, helper) {
        //queue up apex function and set parameters
        var action = component.get('c.getPNSSforCase');
        action.setParams({
            caseId: component.get("v.recordId")
        });
        // Set up the callback
        var self = this;
        action.setCallback(this, function(actionResult) {
         component.set('v.PublicNotes', actionResult.getReturnValue());
        });
        $A.enqueueAction(action);
	},
    //function to handle the deletion of public note
    deleteRecord : function(component, Id) {
        //queue up delete function and set parameters
        var action = component.get('c.deletePNforCase');
        action.setParams({
            pnId: Id,
            caseId: component.get("v.recordId")
        });
        // Set up the callback
        var self = this;
        action.setCallback(this, function(actionResult) {
         component.set('v.PublicNotes', actionResult.getReturnValue());
        });
        $A.enqueueAction(action);
    },
    //function to handle the general navigation to new SObject
    navigateToObject: function(component, event) {
    	//using data- feature to get the Public Note ID
        var targetRow  = event.target;
        //fire the Force:NavigateToSobject function
    	var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            //pass the record id
            "recordId": targetRow.getAttribute("data-row-id")
        });
        navEvt.fire();
	},
    //function to handle the edit navigation 
    navigateToEdit : function(component, event) {
		//using data- feature to get the Public Note ID
        var targetRow  = event.target;
        //fire the Force:navigateToComponent function
    	var navEvt = $A.get("e.force:navigateToComponent");
        navEvt.setParams({
            //pass the record id
            componentDef : "c:LEX_NewPublicNote",
        	componentAttributes: {
            	"recordId": targetRow.getAttribute("data-row-id")
            }
        });
        navEvt.fire();        
    },
    //function to handle the new record navigation 
    navigateToNewNote : function(component, event, helper) {
        //initiate the new record event and set parameters
        var createRecordEvent = $A.get("e.force:navigateToComponent");
        //set the parameters and fire the event
        createRecordEvent.setParams({
            componentDef : "c:LEX_NewPublicNote",
        	componentAttributes: {
            	"parentRecordObject": 'Case',
                "parentRecordId": component.get("v.recordId")
            }
        });
        createRecordEvent.fire();
    },
    //function to get and set AccountId
    setAccountId : function(component) {
        //queue up apex function and set parameters
        var action = component.get('c.getAccountId');
        action.setParams({
            caseId: component.get("v.recordId")
        });
        // Set up the callback
        var self = this;
        action.setCallback(this, function(actionResult) {
         	component.set('v.AccountId', actionResult.getReturnValue());
        });
        $A.enqueueAction(action);
    }
})