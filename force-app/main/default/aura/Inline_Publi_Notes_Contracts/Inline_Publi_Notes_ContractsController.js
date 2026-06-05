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
    //function to handle the creation of new Public Note
    newPublicNote: function(component, event, helper) {
        helper.navigateToNewNote(component, event, helper);
    }
})