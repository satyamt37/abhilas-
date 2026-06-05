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
 * 6/21/18     ahabit			Initial Creation (US219)
 */
({
	doInit: function(component, event, helper) {
        var rn = Math.floor(1000 + Math.random() * 9000);
        //console.log('rn ',rn);
    	// Fetch the public notes list from the Apex controller
    	var pagereference = {
            type: 'standard__component',
            attributes: {
                componentName: 'c__LEX_NewPublicNote',
                
            },
            state: {
                "parentRecordId": component.get("v.recordId"),
                "parentRecordObject": "Account",
                "nounce":rn
            }
        };        
        //console.log('TTTT >>> pagereference ',JSON.stringify(pagereference));
        component.set("v.pagereference", pagereference);
        helper.getPublicNotes(component);
      },
    //function to handle navigating to a new SObject (Case, Opportunity, Public Note, etc)
    handleViewClick: function(component, event, helper) {
        helper.navigateToObject(component, event);
    },
    //function to handle the edit popup for Public Notes
    handleEditClick: function(component, event, helper) {
        helper.navigateToEdit(component, event);
    },
    //function to handle the delete popup for Public Notes
    handleDelClick: function(component, event, helper) {
    	var targetRow = event.target;
        var id = targetRow.getAttribute("data-row-id");
        var ans = confirm("Are you sure you want to delete this record "+id);
        if(ans)
            helper.deleteRecord(component, id);
    },
    //function to handle the creation of new Public Note
    newPublicNote: function(component, event, helper) {
        //$A.get("e.force:refreshView").fire();    //fusteeb added INC0992795

        helper.navigateToNewNote(component, event, helper);
    },
    // ALM 2736 Added By Avinash Starts
    updateColumnSorting: function (cmp, event, helper) {
        var fieldName = event.getParam('fieldName');
        var sortDirection = event.getParam('sortDirection'); 
        cmp.set("v.sortedBy", fieldName);
        cmp.set("v.sortedDirection", sortDirection);
        helper.sortData(cmp, fieldName, sortDirection);
    }
    // ALM 2736 Added By Avinash Ends
})