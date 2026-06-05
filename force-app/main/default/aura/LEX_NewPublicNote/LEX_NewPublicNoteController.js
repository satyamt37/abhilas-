/**
 * @author  dbacher, salesforce.com
 * @date    9/4/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 9/4/18     dbacher
 */
({
	doInit : function(component, event, helper) {
        //console.log('parentRecordId >>'+'Init called'+component.get("v.parentRecordId"));
        //console.log('parentRecordObject >>'+'Init called'+component.get("v.parentRecordObject"));
        //console.log('myPageRef>>>>'+JSON.stringify(component.get("v.pageReference")));
		var recId = component.get("v.recordId");
        //console.log('recId>>>'+recId);
        
		if (recId) {
			component.set("v.modalContext", "Edit");
            //console.log('recId>>>1'+recId);
		}

		if (!recId && component.get("v.parentRecordId") == null) {
            var myPageRef = component.get("v.pageReference");
        	var parentRecordId = myPageRef.state.parentRecordId;
            var parentRecordObject = myPageRef.state.parentRecordObject;            
        	component.set("v.parentRecordId", parentRecordId);
            component.set("v.parentRecordObject", parentRecordObject);
			//component.find('accountRecord').reloadRecord(true);
        }
        
        if(!recId) {
			component.find("forceRecord").getNewRecord(
				"Public_Note__c",
				null,
				false,
				$A.getCallback(function () {
					var rec = component.get("v.noteRecord");
					var error = component.get("v.recordError");
					if (error || (rec === null)) {
						//console.log("Error initializing record template: " + error);
						return;
					}
                    if(component.get("v.parentRecordObject") != undefined && component.get("v.parentRecordObject") != "Account"){
						//console.log('calling getNoteLookupValues >>>'+recId);
                        helper.getNoteLookupValues(component, event, helper);                    	
                    }else {
                        var publicNote = component.get("v.noteRecord");
                        
                        //When  Notes obect doesnt have Account
                        if(publicNote.Account__c ==null){ 
                            var myPageRef = component.get("v.pageReference");
                            
							//Fetch Parent Record Id from PageReference attributes and set it to  parentRecordId attribute - Bollit(Alm-2532)                          
                            var parentRecordIdLoc = myPageRef.attributes.attributes.parentRecordId;
                            if(!$A.util.isUndefined(parentRecordIdLoc)){ 
                                publicNote.Account__c = parentRecordIdLoc;
                                component.set("v.parentRecordId",parentRecordIdLoc);
                                
                            }
                            
                            //Set ParentRecord Id to Public note Object - Bollit(Alm-2532)   
                            if(!$A.util.isUndefined(component.get("v.parentRecordId"))){
                                publicNote.Account__c = component.get("v.parentRecordId");
                                
                            }
                            //console.log('parentRecordId2>>>>'+component.get("v.parentRecordId"));
                        }else{
                            publicNote.Account__c = component.get("v.parentRecordId");
                            //component.find('accountRecord').reloadRecord(true);
                            //console.log(' tttt > publicNote ',JSON.stringify(publicNote));
                            component.set("v.noteRecord", publicNote);
                        }
                        component.set("v.disableButton", false);
                    }
                        
				})
			);
		}
        
	},

	saveRecord : function(component, event, helper) {
		var tempRec = component.find("forceRecord");
		tempRec.saveRecord($A.getCallback(function(result) {
            //console.log('result is:'+result.state);
			if (result.state === "SUCCESS") {

				helper.postToast(component, "The record was saved.", "success", "dismissable");

				var navEvt = $A.get("e.force:navigateToSObject");
				navEvt.setParams({
					"recordId": result.recordId
				});
				navEvt.fire();
                
                // fusteeb attempt to fix INC0992795
        		$A.get('e.force:refreshView').fire();
			}
			else if (result.state === "ERROR") {
				helper.postToast(component, "There was an error saving the record: " + result.error, "error", "dismissable");
			}
			else {
				//console.log('Unknown problem, state: ' + result.state + ', error: ' + result.error);
			}
		}));

	},

	cancelDialog : function(component, helper) {
        
		if(component.get("v.parentRecordId")){
			var navEvt = $A.get("e.force:navigateToSObject");
			navEvt.setParams({
				"recordId": component.get("v.parentRecordId")
			});
			navEvt.fire();
		}
		else{
			var homeEvt = $A.get("e.force:navigateToObjectHome");
			homeEvt.setParams({
				"scope": "Public_Note__c"
			});
			homeEvt.fire();
		}
        
	},

	showSpinner: function(component, event, helper) {
		component.set("v.isSpinner",true);
	},

	hideSpinner: function(component, event, helper) {
		component.set("v.isSpinner",false);
	},
    
})