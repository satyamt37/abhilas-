/**
 * @author  dbacher, salesforce.com
 * @date    9/10/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date     Developer       Description
 * -----------------------------------------------------------------------------
 * 9/10/18  dbacher
 * 5/24/19	fusteeb			ALM2519
 * 8/14/19  fusteeb         ALM2563
 * 1/20/20  fusteeb			ALM2548
 */
({    
    trimMsg : function(message){
        var trimmedMsgArr = message.split("\n");
        return trimmedMsgArr[0] ;
    },
    
	refresh: function(component){
		$A.get('e.force:refreshView').fire();
		component.find('forceRecord').reloadRecord(true);
	},

	postToast: function (component, message, variant, mode){
		component.find('notifLib').showToast({
			"message": message,
			"variant": variant,
			"mode": mode
		});
	},
    
    successToast: function() {
        var toastMessage = $A.get("$Label.c.PL_Successful_Command");
        var toastEvent = $A.get("e.force:showToast");       
        toastEvent.setParams({
            title: "Success!",
            message: toastMessage,
            type: "success"
        });
        toastEvent.fire();
    },

	showSpinner: function(component, spinner) {
		component.set(spinner,true);
	},

	hideSpinner: function(component, spinner) {
		component.set(spinner,false);
	},
    
    
    toggleBtnText : function (component) {
        if( component.get("v.openStartModal") ){
			var smScheduleDate = component.find("smScheduleDate").get("v.value");
        	if( !smScheduleDate) {
            	component.set("v.toggleBtnTextVal", $A.get("$Label.c.PL_SetStart")); 
        	} else {
            	component.set("v.toggleBtnTextVal", $A.get("$Label.c.PL_SetSchedule")); 
        	}
        } else if( component.get("v.openTamperModal") ){
            var tlScheduleDate = component.find("tlScheduleDate").get("v.value");
            if( !tlScheduleDate) {
                component.set("v.toggleBtnTextVal", $A.get("$Label.c.PL_SetTamper")); 
            } else {
                component.set("v.toggleBtnTextVal", $A.get("$Label.c.PL_SetSchedule"));
            }
        }
    },
    
    
    isPastDate : function(scheduleDate){
        // return true iff scheduleDate is less than now
    	// otherwise, false = we're good to keep going
        if( !scheduleDate ){
            return false; // this is ok
        }

        var today = new Date();
        var schDate = new Date(scheduleDate);

        if(today.getTime() > schDate.getTime()){        	
            return true; // cannot allow a past date
        } else{
            return false; // this date is ok
        }        
    }
})