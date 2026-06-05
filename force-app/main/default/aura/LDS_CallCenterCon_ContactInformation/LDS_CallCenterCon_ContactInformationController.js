({
    doInit: function(component, event, helper) {
        var getRecordTypeID = component.get('c.getRecTypeName');
        getRecordTypeID.setParams({
            accountId: component.get('v.recordId')
        });
        getRecordTypeID.setCallback(this, function(response){
            var status = response.getState();
            if(status === "SUCCESS"){
                var recTypeName = response.getReturnValue();
                //console.log('Rec Type Name: '+recTypeName);
                if(recTypeName=="Customer Account Type"){
                    component.set("v.RecTypeIL",true);
                }
				if(recTypeName=="Unison Customer Account Type"){
                    component.set("v.RecTypeOEBS",true);
                }                
            }
        });
        $A.enqueueAction(getRecordTypeID);
    
        var getRelatedContactsList = component.get('c.getRelatedContacts'); //Getting the "getRelatedContacts" method from the Apex Controller.
        getRelatedContactsList.setParams({
            accountId: component.get('v.recordId')
        });
        getRelatedContactsList.setCallback(this, function(response) {
            var state = response.getState();
            if (state === 'SUCCESS') {

                //console.log('contacts data is:' + JSON.stringify(response.getReturnValue()));
			// Setting the fields to be displayed in the column.
                var columns = [{
                        fieldName: 'Edit',
                        label: '',
                        type: 'button',
                    	fixedWidth: 40,
                        typeAttributes: {
                            variant: 'base',
                            label:'Edit',
                            name:'Edit'
                        }
                    },
                    {
                        label: 'Contact Name', 
                        fieldName: 'contactName', 
                        type: 'url', 
                        sortable: true,
                        typeAttributes: {
                            label: { 
                                fieldName: 'Name' 
                            }, 
                            target:'_blank'
                        }
                    },
                    {
                        fieldName: 'Email',
                        label: 'Email',
                        type: 'email',
                        initialWidth: 170
                    },
                    {
                        fieldName: 'MobilePhone',
                        label: 'Mobile',
                        type: 'phone'
                    },
                    {
                        fieldName: 'Role__c',
                        label: 'Role',
                        type: 'text'
                    },
                ];

                component.set('v.columns', columns);

                var contacts = response.getReturnValue();
                contacts.forEach(function(record){ 
                    record.contactName = '/'+record.Id;  // To open the record when the 'Contact Name' hyperlink is clicked.
                });
                component.set('v.Contacts', contacts);
				var title = 'Contacts ';
                if(contacts.length <=5){
                	component.set('v.Title', title+'(' + contacts.length + ')');               
                }else{
                	component.set('v.Title', title+'(' + '5+' + ')')
                }
            
            } else if (state === 'INCOMPLETE') {
                //console.log('Failed to Communicate with  Server.');
            } else {
                var errors = response.getError();
                for (let key in errors) {
                    //console.log('Error:' + errors[key]);
                }
            }
        });
        $A.enqueueAction(getRelatedContactsList);

    },
    showModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var contactRecord;
        var header;
        if(actionType === 'New'){
            header = 'Create Contact'; // To display the header when the 'New' button is clicked.
        }else{
            contactRecord = event.getParam('row'); 
            header = 'Edit Contact'; // To display the header when editing a Contact.
        }
        $A.createComponent(
            'c:LDS_CallCenterCon_CreateContact', // To open up the pop-up component when the 'New' button is clicked.
            {
                contactRecord:contactRecord,
                accountId:component.get('v.recordId'),
                actionName:actionType
            },
            function(createdComponent,status,errorMessage){
                if(status === 'SUCCESS'){
                    createdComponent.find('overlayLib').showCustomModal({
                        header:header,
                        body:createdComponent,
                        showCloseButton:true // To display the 'X' button to close the pop-up component.
                    });
                }else if(status === 'INCOMPLETE'){
                    //console.log('No response from server or client is offline.');
                }else{
                    //console.log('Component Create Error: ' + errorMessage);
                }
            }
        ); 
    },
    navigateToRelatedList: function(component,event,helper){
        var rlEvent = $A.get("e.force:navigateToRelatedList"); // This event is used to display all the records upon clicking 'View All'
        rlEvent.setParams({
            "relatedListId": "Contacts",
            "parentRecordId": component.get("v.recordId") // To get all the contacts within the Account ID.
        });
        rlEvent.fire();
    }
})