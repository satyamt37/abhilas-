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
	doInit: function(component, event, helper) {
    	// Fetch the public notes list from the Apex controller
        helper.getPublicNotes(component);
        helper.setAccountId(component);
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
        helper.navigateToNewNote(component, event, helper);
    }
})