/**
 * @author  dbacher, salesforce.com
 * @date    9/11/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 9/11/18     dbacher          US544
 */
({
	init: function (component, event, helper) {
		var userId = $A.get("$SObjectType.CurrentUser.Id");
		component.set("v.userId", userId);
		component.find('userRecordLoader').reloadRecord(true);
	},

	onSetStartMode: function (component, event, helper) {
		component.set("v.openStartModeModal", true);
	},

	onCancelSetStartMode: function (component, event, helper) {
		component.set("v.openStartModeModal", false);
	},

	onSetTamperLevel: function (component, event, helper) {
		component.set("v.openTamperLevelModal", true);
	},

	onCancelSetTamperLevel: function (component, event, helper) {
		component.set("v.openTamperLevelModal", false);
	},

	onUpdateStatus: function (component, event, helper) {
		var currentAssetValue = component.get("v.assetRecord");

		var action = component.get("c.updateStatus");
		action.setParams({
			asset: currentAssetValue
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				helper.refresh(component);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		helper.showSpinner(component, "v.isSpinner");
		$A.enqueueAction(action);
	},

	onCancelSched: function (component, event, helper) {
		var currentAssetValue = component.get("v.assetRecord");

		var action = component.get("c.cancelSchedule");
		action.setParams({
			asset: currentAssetValue
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				helper.refresh(component);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		helper.showSpinner(component, "v.isSpinner");
		$A.enqueueAction(action);
	},

	onUpdateSetStartMode: function (component, event, helper) {
		var currentAssetValue = component.get("v.assetRecord");
		var startMode = component.find("smStartMode").get("v.value");

		var action = component.get("c.setStartMode");
		action.setParams({
			asset: currentAssetValue,
			startMode: startMode
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSMSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				helper.refresh(component);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		helper.showSpinner(component, "v.isSMSpinner");
		$A.enqueueAction(action);
	},

	onScheduleSetStartMode: function (component, event, helper) {
		var currentAssetValue = component.get("v.assetRecord");
		var startMode = component.find("smStartMode").get("v.value");
		var scheduleCommand = Date.parse(component.find("smScheduleCommand").get("v.value")).toString();

		var action = component.get("c.setSchedule");
		action.setParams({
			asset: currentAssetValue,
			startMode: startMode,
			scheduleCommand: scheduleCommand
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSMSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				helper.refresh(component);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		helper.showSpinner(component, "v.isSMSpinner");
		$A.enqueueAction(action);
	},

	onUpdateSetTamperLevel: function (component, event, helper) {
		var currentAssetValue = component.get("v.assetRecord");
		var tamperLevel = component.find("tlTamperLevel").get("v.value");

		var action = component.get("c.setTamperLevel");
		action.setParams({
			asset: currentAssetValue,
			tamperLevel: tamperLevel
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isTLSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				helper.refresh(component);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		helper.showSpinner(component, "v.isTLSpinner");
		$A.enqueueAction(action);
	},

	enableBtnSMUpdate: function (component, event, helper) {
		var updateBtn = component.find("btnSMUpdate");
		var scheduleBtn = component.find("btnSchedule");

		var currentAssetValue = component.get("v.assetRecord");
		var startMode = component.find("smStartMode").get("v.value");
		var scheduleCommand = component.find("smScheduleCommand").get("v.value");

		// value on the asset will be null not empty string
		startMode = startMode === "" ? null : startMode;

		if(startMode != currentAssetValue.Start_Mode__c){
			if(!scheduleCommand){
				$A.util.removeClass(updateBtn, "toggle");
				$A.util.addClass(scheduleBtn, "toggle");
			}
			else{
				$A.util.addClass(updateBtn, "toggle");
				$A.util.removeClass(scheduleBtn, "toggle");
			}
		}
		else{
			$A.util.addClass(updateBtn, "toggle");
			$A.util.addClass(scheduleBtn, "toggle");
		}
	},

	enableBtnTMUpdate: function (component, event, helper) {
		var updateBtn = component.find("btnTLUpdate");

		var currentAssetValue = component.get("v.assetRecord");
		var tamperLevel = component.find("tlTamperLevel").get("v.value");

		// value on the asset will be null not empty string
		tamperLevel = tamperLevel === "" ? null : tamperLevel;

		if(tamperLevel != currentAssetValue.Tamper_Level__c){
			$A.util.removeClass(updateBtn, "toggle");
		}
		else{
			$A.util.addClass(updateBtn, "toggle");
		}
	},
})