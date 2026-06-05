({
    getShutdownInfo: function(component, event, helper) {
        helper.isServerAction(component, true);
        var getShutdownHistories = component.get('c.getVisionLinkShutdownWrapper');
        getShutdownHistories.setCallback(this, function(result) {
            var value = result.getReturnValue();
            if (value != null) {
                if (value.shutdownHistories != null) {

                    var shutdownHistories = value.shutdownHistories.map(function(item) {
                        item['recordTypeName'] = item.RecordType.Name;
                        return item;
                    })
                    component.set('v.shutdownHistory',shutdownHistories);
                }
                if (value.visionLinkShutdown != null) {
                    component.set('v.vlShutdown', value.visionLinkShutdown);
                }
                component.set('v.existingSchedule',value.isExistingSchedule);
                component.set('v.schedulerRunning',value.isSchedulerRunning);
            }
            helper.isServerAction(component, false);
        });
        $A.enqueueAction(getShutdownHistories);
    },
    cancelSchedule: function (component, event, helper) {
        helper.isServerAction(component, true);
        var cancelSchedule = component.get('c.cancelSchedule');
        var vlShutdown = component.get('v.vlShutdown');
        cancelSchedule.setParams({vlShutdown: vlShutdown});
        cancelSchedule.setCallback(this, function(result) {
            var value = result.getReturnValue();
            // if (value != null) {
            //     if (value.shutdownHistories != null) {
            //
            //         var shutdownHistories = value.shutdownHistories.map(function(item) {
            //             item['recordTypeName'] = item.RecordType.Name;
            //             return item;
            //         })
            //         component.set('v.shutdownHistory',shutdownHistories);
            //     }
            //     if (value.visionLinkShutdown != null) {
            //         component.set('v.vlShutdown', value.visionLinkShutdown);
            //     }
            //     component.set('v.existingSchedule',value.isExistingSchedule);
            //     component.set('v.schedulerRunning',value.isSchedulerRunning);
            // }
            helper.isServerAction(component, false);
        });
        $A.enqueueAction(cancelSchedule);
    },
    postErrorToast: function (component, message){
        component.find('notifLib').showToast({
            "variant": "error",
            "message": message,
            "mode": "sticky"
        });
    },
    showSuccess: function(component, message){
        component.find('notifLib').showToast({
            "variant": "success",
            "message": message,
            "mode" : "dismissable",
            "duration" :"5000"
        });
    },
    isServerAction: function(component, isAction) {
        component.set("v.serverAction", isAction);
    },

//
//     public static Boolean isSchedulerRunning() {
//     return (AdminUtility.getHourlyScheduler().size() > 0);
// }
//
//     @AuraEnabled
// public static Boolean isExistingSchedule() {
//     VisionLink_Shutdown__c vlShutdown = getVisionLinkShutdown();
//     return (vlShutdown.shutdown_time__c != null);
// }
//
//     @AuraEnabled
// public static VisionLink_Shutdown__c getVisionLinkShutdown() {


})