({
    handleEditEmail: function (component, event, helper) {
        console.log('handle edit email');
        var selectedOwnerId = event.currentTarget.dataset.ownerid;
        var coOwners = [];
        var ocaOwners = component.get("v.coOwners");
        for(var i = 0; i < ocaOwners.length; i++){
            if(ocaOwners[i].Id == selectedOwnerId){
                ocaOwners[i].iseditemailmode = true;
            }
        }
        component.set("v.coOwners", ocaOwners);
        
    },
    handleCancelEmail: function (component, event, helper) {
        var selectedOwnerId = event.currentTarget.dataset.ownerid;
        var coOwners = [];
        var ocaOwners = component.get("v.coOwners");
        for(var i = 0; i < ocaOwners.length; i++){
            if(ocaOwners[i].Id == selectedOwnerId){
                ocaOwners[i].iseditemailmode = false;
                ocaOwners[i].Business_Email__c = ocaOwners[i].actualBusinessEmail;
            }
        }
        component.set("v.coOwners", ocaOwners);
    },
    handleSaveEmail: function (component, event, helper) {
        // var selectedOwnerId = event.currentTarget.dataset.ownerid;
        var selectedOwnerId = event.getSource().get("v.title");
        var selectedOwnerEmail = '';
        var coOwners = [];
        var OCAId ='';
        var ocaOwners = component.get("v.coOwners");
       // console.log('ocaOwners 34'+ JSON.stringify(ocaOwners ));
        for(var i = 0; i < ocaOwners.length; i++){
            if(ocaOwners[i].Id == selectedOwnerId){
                selectedOwnerEmail = ocaOwners[i].Business_Email__c;
                OCAId = component.get("v.onlineCreditApp.Id");
            }
        }
        var validUnique = true;
        
       
        if(selectedOwnerEmail == '' || selectedOwnerEmail == null || selectedOwnerEmail == undefined){
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                    title : $A.get("$Label.c.GC_OCA_Errormessage"),
                    message:'Please enter value.',
                    type: 'error',
                    mode: 'pester'
                });
            toastEvent.fire();
            validUnique = false;            
        }else{
             var regExpEmailformat = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;                  	
            if(selectedOwnerEmail.match(regExpEmailformat)){
            	// Do nothing
            }else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                        title : $A.get("$Label.c.GC_OCA_Errormessage"),
                        message:'Please enter valid email.',
                        type: 'error',
                        mode: 'pester'
                    });
                toastEvent.fire();
                validUnique = false; 
            }
        }
       // var primaryApplicatEmail = component.get("v.onlineCreditApp.Business_Contact__r.Email");
        var primaryApplicatEmail = component.get("v.onlineCreditApp.Primary_Applicant_Email__c");
        for(var i = 0; i < ocaOwners.length; i++){
            if((selectedOwnerEmail == ocaOwners[i].Business_Email__c && 
                selectedOwnerId != ocaOwners[i].Id) ||
               (primaryApplicatEmail == ocaOwners[i].Business_Email__c)
              ){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : $A.get("$Label.c.GC_OCA_Errormessage"),
                    message: $A.get("$Label.c.GC_OCA_CoApplicantEmail_Diff"),
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
                validUnique = false;
            }
        }
        if(validUnique){
            var row = '{"Id":"' + selectedOwnerId + '", "Business_Email__c": "' + selectedOwnerEmail + '" , "Online_Credit_Application__c": "' + OCAId + '"}';
            var owner = JSON.parse(row);
            //console.log('owner 91:'+ JSON.stringify(owner));
            var saveEmailAction = component.get("c.saveCoApEmail");
            saveEmailAction.setParams({
                owner: owner
            });
            saveEmailAction.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    for(var i = 0; i < ocaOwners.length; i++){
                        if(ocaOwners[i].Id == selectedOwnerId){
                            ocaOwners[i].iseditemailmode = false;
                            ocaOwners[i].actualBusinessEmail = row.Business_Email__c;
                        }
                    }
                    component.set("v.coOwners", ocaOwners);
                    //console.log('updated' + JSON.stringify(ocaOwners));
                }
            });
            $A.enqueueAction(saveEmailAction);
            
        }
    },
    openEmailModalNew: function (component, event, helper) {
       // console.log('openEmailModalNew');
        var rowActionEvent = component.getEvent("tableRowAction");
		 var selectedOwnerId = event.currentTarget.dataset.ownerid;
            var selectedOwnerName = event.currentTarget.dataset.ownername;
            var selectedOwnerEmail = event.currentTarget.dataset.owneremail;
            var row = '{"Id":"' + selectedOwnerId + '", "name": "' + selectedOwnerName + '", "Business_Email__c": "' + selectedOwnerEmail + '"}';
            row = JSON.parse(row);
        
        
		rowActionEvent.setParams({
			"row": row
		});
		rowActionEvent.fire();
    }
    
    
})