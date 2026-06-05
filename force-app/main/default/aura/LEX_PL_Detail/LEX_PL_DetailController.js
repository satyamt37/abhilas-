/**
 * @author  dbacher, salesforce.com
 * @date    9/7/18
 * @group
 *
 * @description Conversion of PL_Detail.page
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date     Developer       Description
 * -----------------------------------------------------------------------------
 * 9/7/18   dbacher         US541
 * 5/24/19	fusteeb			ALM2519
 * 8/14/19  fusteeb         ALM2563
 */
//$Label.c.PL_issueShoulderTap
({
    
    onInit : function(component, event, helper) {
        
        var action = component.get("c.getUserVLAccess");
        action.setCallback(this, function(response) {
            helper.hideSpinner(component, "v.isSpinner");
            var state = response.getState();
            if (state === "SUCCESS") {
                // Disable the button if the user shouldn't be able to click it.
                var userVLAccess = response.getReturnValue();
                //alert('UserVLAccess'  + userVLAccess); 
                if(userVLAccess > 0 ){
                    component.set("v.userVLAccess", true);
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        helper.postToast(component, errors[i].message, "error", "dismissable");
                    }
                }
                else {
                    console .log("Unknown error");
                }
            }
        });
        helper.showSpinner(component, "v.isSpinner");
        $A.enqueueAction(action);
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
                helper.successToast();
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        helper.postToast(component, errors[i].message, "error", "dismissable");
                    }
                }
                else {
                    console .log("Unknown error");
                }
            }
        });
        
        helper.showSpinner(component, "v.isSpinner");
        $A.enqueueAction(action);
        
    },
    
    onRetrievePasscode: function (component, event, helper) {
        var currentAssetValue = component.get("v.assetRecord");
        var action = component.get("c.retrievePasscode");
        action.setParams({
            asst: currentAssetValue,
        });
        action.setCallback(this, function(response) {
            helper.hideSpinner(component, "v.isSpinner");
            var state = response.getState();
            if (state === "SUCCESS") {
                helper.refresh(component);
                helper.successToast();
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        helper.postToast(component, errors[i].message, "error", "dismissable");
                    }
                }
                else {
                    console .log("Unknown error");
                }
            }
        });
        helper.showSpinner(component, "v.isSpinner");
        $A.enqueueAction(action);
    },    
    
    onIssueShoulderTap: function (component, event, helper) {
        var currentAssetValue = component.get("v.assetRecord");
        var action = component.get("c.issueShoulderTap");        
        action.setParams({
            asst: currentAssetValue
        });
        
        action.setCallback(this, function(response) {
            helper.hideSpinner(component, "v.isSpinner");
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                //var msg = helper.trimMsg(result.message);
                var msg = result.message;
                helper.postToast(component, msg, result.isSuccess ? "success" : "error", "dismissable");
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
                    console .log("Unknown error");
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
            originalAsset: currentAssetValue
        });
        action.setCallback(this, function(response) {
            helper.hideSpinner(component, "v.isSpinner");
            var state = response.getState();
            if (state === "SUCCESS") {
                //TODO -- something?? this as the schedule command currently DOES NOT WORK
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
    
    
    // open modal
    onSetTamper: function (component, event, helper) {
        component.set("v.openTamperModal", true);
        helper.toggleBtnText(component);
    },
    
    // close modal
    onCancelSetTamper: function (component, event, helper) {
        component.set("v.openTamperModal", false);
    },
    
    // modal update button
    onUpdateSetTamper: function (component, event, helper) {
        var currentAssetValue = component.get("v.assetRecord");
        var tamperLevel = component.find("tlTamperLevel").get("v.value");
        var scheduleDate = component.find("tlScheduleDate").get("v.value");
        
        if(tamperLevel === '' || tamperLevel === null){
            helper.postToast(component, $A.get("$Label.c.PL_PleaseChooseOption"), "error");
        } else if(helper.isPastDate(scheduleDate)){
            helper.postToast(component, $A.get("$Label.c.PL_ProhibitPastDate"), "error", "dismissable");
        } else {
            var action = component.get("c.issueTamperCmd");
            action.setParams({
                asst: currentAssetValue,
                plTamperLevel: tamperLevel,
                scheduleDate: scheduleDate
            });
            action.setCallback(this, function(response) {
                helper.hideSpinner(component, "v.isSMSpinner");
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    var msg = helper.trimMsg(result.message);
                    helper.postToast(component, msg, result.isSuccess ? "success" : "error", "dismissable");
                    helper.refresh(component);
                    component.set("v.openTamperModal", false);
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
        }
    },
    
    
    // open modal
    onSetStart: function (component, event, helper) {
        component.set("v.openStartModal", true);
        helper.toggleBtnText(component);
    },
    
    // close modal
    onCancelSetStart: function (component, event, helper) {
        component.set("v.openStartModal", false);
    },
    
    
    onPickSchedule: function (component, event, helper) {
        helper.toggleBtnText(component);        
    },
    
    
    // modal update button
    onUpdateSetStart : function (component, event, helper) {
        var currentAssetValue = component.get("v.assetRecord");
        var startMode = component.find("smStartMode").get("v.value");
        var scheduleDate = component.find("smScheduleDate").get("v.value");
        
        if(startMode === '' || startMode === null){
            helper.postToast(component, $A.get("$Label.c.PL_PleaseChooseOption"), "error");
        } else if(helper.isPastDate(scheduleDate)){
            helper.postToast(component, $A.get("$Label.c.PL_ProhibitPastDate"), "error", "dismissable");
        } else {
            var action = component.get("c.issueStartCmd");
            action.setParams({
                asst: currentAssetValue,
                plStartMode:   startMode,
                scheduleDate: scheduleDate
            });
            action.setCallback(this, function(response) {
                helper.hideSpinner(component, "v.isSMSpinner");
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    var msg = helper.trimMsg(result.message);
                    helper.postToast(component, msg, result.isSuccess ? "success" : "error", "dismissable");
                    helper.refresh(component);
                    component.set("v.openStartModal", false);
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
        }
    },
    
})