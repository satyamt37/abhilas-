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
	postToast: function (component, message, variant, mode){
        //console.log('notifLib>>>'+component.find('notifLib'));
        if(component.find('notifLib') != undefined){   //Teja###
            component.find('notifLib').showToast({
                "message": message,
                "variant": variant,
                "mode": mode
            });
        }
	},

	getParameterByName: function(component, event, name) {
		name = name.replace(/[\\[\]]/g, "\\$&");
		var url = window.location.href;
		var regex = new RegExp("[?&]" + name + "(=1\\.([^&#]*)|&|#|$)");
		var results = regex.exec(url);
		if (!results) return null;
		if (!results[2]) return '';
		return decodeURIComponent(results[2].replace(/\+/g, " "));
	},

	getNoteLookupValues :function(component, event, helper){
		var action = component.get("c.getLookupValues");
		action.setParams({
			objectType: component.get("v.parentRecordObject"),
			parentRecordId: component.get("v.parentRecordId")
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();

				var publicNote = component.get("v.noteRecord");
				publicNote.Account__c = returnValue.accountId;
				publicNote.CaseContract__c = returnValue.caseContractId;
				publicNote.Case__c = returnValue.caseId;
				publicNote.Contract__c = returnValue.contractId;
				publicNote.FPD_Asset__c = returnValue.assetId;
				publicNote.Opportunity__c = returnValue.opportunityId;
				publicNote.Customer_Survey__c = returnValue.vocId;
				if(returnValue.noteType){
					publicNote.Note_Type__c = returnValue.noteType;
				}

				component.set("v.noteRecord", publicNote);
                //console.log('accountRecord>>>>>'+component.find('accountRecord'));
                
                if(component.find('accountRecord') != undefined) {//Teja###
					component.find('accountRecord').reloadRecord(true);
                      }
				component.set("v.disableButton", false);
              			}
			else if (state === "ERROR") {
				component.set("v.disableButton", true);
				var errors = response.getError();
				if (errors) {
					var message;
					for(var i = 0; i < errors.length; i++){
						if(!message){
							message = errors[i].message;
						}
						else{
							message = message + '\n' + errors[i].message;
						}
					}

					this.postToast(component, message, "error", "sticky");
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(action);
	}
})