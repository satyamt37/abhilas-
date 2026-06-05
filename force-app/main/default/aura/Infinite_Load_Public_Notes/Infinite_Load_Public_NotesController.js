({
    doInit: function(component, event, helper) {
        component.set("v.NotLoaded", true);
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
        component.set('v.mycolumns', [
            //{label: 'Public Note Number', fieldName: 'Name', type: 'text', sortable:'true'},
            //Added By Avinash for INC1890543
            {label: 'Public Note Number', fieldName: 'linkName', type: 'url',typeAttributes: {label: { fieldName: 'Name' }}, sortable:'true', initialWidth: 170},
            {label: 'Created By', fieldName: 'Created_By_Name__c', type: 'Text', initialWidth: 115},
            {label: 'Note Type', fieldName: 'Note_Type__c', type: 'Picklist', sortable:'true', initialWidth: 120},
            {label: 'Subject', fieldName: 'Subject__c', type: 'text', sortable:'true', initialWidth: 90},
            {label: 'Comments', fieldName: 'Comments__c', type: 'text', sortable:'true', wrapText:'true', initialWidth: 10000}, // added WrapText is true for INC1890543
            {label: 'Created Date', fieldName: 'Created_Date__c', type: 'Date', sortable:'true', initialWidth: 120},
            {label: 'Case', fieldName: 'CaseLinkName', type: 'url',typeAttributes: {label: { fieldName: 'Case__c' }}, initialWidth: 80},
            {label: 'Contract', fieldName: 'ContractLinkName', type: 'url',typeAttributes: {label: { fieldName: 'Contract__c' }}, initialWidth: 100},
            {label: 'Asset', fieldName: 'AssetLinkName', type: 'url',typeAttributes: {label: { fieldName: 'FPD_Asset__c' }}, initialWidth: 80},
            {label: 'Opportunity', fieldName: 'OpportunityLinkName', type: 'url',typeAttributes: {label: { fieldName: 'Opportunity__c' }}, initialWidth: 120}
        ]);
        var recID = component.get("v.recordId");
        //Retrieve number of related Public Notes
        var numRowsPN = component.get('c.countPN');
        numRowsPN.setParams({
            accid: recID            
        });
        numRowsPN.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.totalNumberOfRows", response.getReturnValue());
                console.log('row count: '+response.getReturnValue());
            }
        });
        $A.enqueueAction(numRowsPN);
        
        helper.getPublicNotes(component, event, helper, 0);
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
    },
    // ALM 2736 Added By Avinash Ends
    
    
    //Load More Data Function : function to load more data via scrolling then stop when all history has been loaded
    loadMoreData : function(component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        var recordCount = component.get('v.PublicNotes').length; 
        //console.log('rec count: '+recordCount);
		helper.getPublicNotes(component, event, helper, recordCount);
    },
    
    // JTM: this function automatic call by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
        component.set("v.Spinner", true); 
    },
        
        // JTM: this function automatic call by aura:doneWaiting event 
        hideSpinner : function(component,event,helper){
            // make Spinner attribute to false for hide loading spinner    
            component.set("v.Spinner", false);
        }
}

)