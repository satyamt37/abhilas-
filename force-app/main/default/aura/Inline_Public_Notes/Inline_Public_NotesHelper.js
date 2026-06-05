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
    //function to get Public Notes from Apex Controller
	getPublicNotes : function(component, event, helper) {
        //queue up apex function and set parameters
        component.set('v.mycolumns', [
            //{label: 'Public Note Number', fieldName: 'Name', type: 'text', sortable:'true'},
            //Added By Avinash for INC1890543
            {label: 'Public Note Number', fieldName: 'linkName', type: 'url',typeAttributes: {label: { fieldName: 'Name' }}, sortable:'true'},
            {label: 'Created Date', fieldName: 'Created_Date__c', type: 'Date', sortable:'true'},
            {label: 'Created By Name', fieldName: 'Created_By_Name__c', type: 'Text'},
            {label: 'Note Type', fieldName: 'Note_Type__c', type: 'Picklist', sortable:'true'},
            {label: 'Subject', fieldName: 'Subject__c', type: 'text', sortable:'true'},
            {label: 'Comments', fieldName: 'Comments__c', type: 'text', sortable:'true', wrapText:'true'},// added WrapText is true for INC1890543
            {label: 'Opportunity', fieldName: 'OpportunityLinkName', type: 'url',typeAttributes: {label: { fieldName: 'Opportunity__c' }}},
            {label: 'Case', fieldName: 'CaseLinkName', type: 'url',typeAttributes: {label: { fieldName: 'Case__c' }}},
            {label: 'Contract', fieldName: 'ContractLinkName', type: 'url',typeAttributes: {label: { fieldName: 'Contract__c' }}},
            {label: 'Asset', fieldName: 'AssetLinkName', type: 'url',typeAttributes: {label: { fieldName: 'FPD_Asset__c' }}}
        ]);
        var action = component.get('c.getpnss');
        action.setParams({
            accid: component.get("v.recordId")
        });
        // Set up the callback
        var self = this;
        action.setCallback(this, function(actionResult) {
            //Added By Avinash starts
            var state = actionResult.getState();
            if (state === "SUCCESS") { 	
                var records =actionResult.getReturnValue();
                records.forEach(function(record){
                    if(record.Case__c != undefined ){
                        record.CaseLinkName = '/'+record.Case__c;
                        record.Case__c = record.Case__r.CaseNumber;
                    }
                    if(record.Comments__c != '' && record.Comments__c !=undefined ) {
                        record.Comments__c = record.Comments__c.replace(/(<([^>]+)>)/ig,""); 
                        record.Comments__c = record.Comments__c.replace(/&quot;/g, '"' ).replace(/&#39;/g,"'").replace(/&lt;/g, "<").replace(/&excl;/g, "!").replace(/&quest;/g, "?").replace(/&commat;/g, "@").replace(/&apos;/g, "'").replace(/&amp;/g,"&" );
                    }
                    
                    if(record.Contract__c != '' && record.Contract__c !=undefined) {
                        record.ContractLinkName = '/'+record.Contract__c;
                        record.Contract__c = record.Contract__r.Name;
                    }
                    if(record.FPD_Asset__c != '' && record.FPD_Asset__c !=undefined) {
                        record.AssetLinkName = '/'+record.FPD_Asset__c;
                        record.FPD_Asset__c = record.FPD_Asset__r.Name;
                    }
                    if(record.Opportunity__c != '' && record.Opportunity__c !=undefined) {
                        record.OpportunityLinkName = '/'+record.Opportunity__c;
                        record.Opportunity__c = record.Opportunity__r.Name;
                    }
                    
                    const months = ["JAN", "FEB", "MAR","APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
                    if(record.Created_Date__c != undefined) {
                        var current_datetime = new Date(record.Created_Date__c);
                        record.Created_Date__c = months[current_datetime.getMonth()] + " " + current_datetime.getDate() + ", " + current_datetime.getFullYear();
                    }
                    record.linkName = '/'+record.Id;
                    
                });
                component.set('v.PublicNotes', records);
            }
            //Added By Avinash ends
        });
        $A.enqueueAction(action);
    },
    //function to handle the deletion of public note
    deleteRecord : function(component, Id) {
        //queue up delete function and set parameters
        var action = component.get('c.deletePN');
        action.setParams({
            pnId: Id,
            accId: component.get("v.recordId")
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
        //using data- feature to get the SObject ID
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
        //fire the force:navigateToComponent function
        var navEvt = $A.get("e.force:navigateToComponent");
        navEvt.setParams({
            //pass the record id
            componentDef : "c:LEX_NewPublicNote",
            componentAttributes: {
                "recordId": targetRow.getAttribute("data-row-id")
            },
            isredirect:true
        });
        navEvt.fire();        
    },
    //function to handle the new navigation
    navigateToNewNote : function(component, event, helper) {
        //console.log('navigateToNewNote >>> pagereference ',JSON.stringify(component.get("v.pagereference")));
        var navService = component.find("navService");
        var pagereference = component.get("v.pagereference");
        //event.preventDefault();
        //navService.navigate(pagereference); 
        //initiate the new record event and set parameters
        
        //Setting Parent Record details and loading LEX_NewPublicNote Component - Bollit(Alm-2532)   
        var createRecordEvent = $A.get("e.force:navigateToComponent");
        //set the parameters and fire the event
        createRecordEvent.setParams({
            componentDef : "c:LEX_NewPublicNote",
            componentAttributes: {
                "parentRecordObject": 'Account',
                "parentRecordId": component.get("v.recordId")
            }
        });
        createRecordEvent.fire();
    },
    // ALM 2736 Added By Avinash Starts
    sortData: function (cmp, fieldName, sortDirection) {
        var data = cmp.get("v.PublicNotes");
        var reverse = sortDirection !== 'asc';
        data.sort(this.sortBy(fieldName, reverse))
        cmp.set("v.PublicNotes", data);
    },
    sortBy: function (field, reverse, primer) {
        var key = primer ?
            function(x) {return primer(x[field])} :
        function(x) {return x[field]};
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
            return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    }
    // ALM 2736 Added By Avinash Ends
})