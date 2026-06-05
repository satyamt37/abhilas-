/**
 * @author  dbacher, salesforce.com
 * @date    7/13/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/13/18     dbacher
 */
// Added by DP for new registration flow for OCA 
({
	doInit : function(component, event, helper) {
 		var action = component.get("c.uservalue");
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('state###'+state);
            if (state === "SUCCESS") {
                if(response.getReturnValue() =='USCARDOCA'|| response.getReturnValue() =='AUCARDOCA'){
                    var url = encodeURI(window.location.origin + window.location.pathname + 'gc-oca-tab'); // + 'gc-oca-tab'
                    window.location = url;  
                }else if( response.getReturnValue() == 'NEWOCA' ){
                   	var url = encodeURI(window.location.origin + window.location.pathname + 'gc-online-credit-application');
                    window.location = url;    
                }  
                else if( response.getReturnValue() == 'CARDOCA' || response.getReturnValue() == 'MXCARDOCA' ){
                   	var url = encodeURI(window.location.origin + window.location.pathname + 'gc-online-credit-application?catcard=true');
                    window.location = url;    
                }   
                else{  
                    var userId = $A.get("$SObjectType.CurrentUser.Id");
                    component.set("v.userId", userId);                    
                    component.find('userRecordLoader').reloadRecord(true);
                } 
            }
            else {
                var userId = $A.get("$SObjectType.CurrentUser.Id");
                component.set("v.userId", userId);                    
                component.find('userRecordLoader').reloadRecord(true);
            }
        });
        $A.enqueueAction(action);    



        
        //get Reactivate User Info
         var getReactivateUser = component.get('c.getReactivateusrDate');
         getReactivateUser.setCallback(this, function (actionResult) {
             var results = actionResult.getReturnValue();
             var state = actionResult.getState();

             if (state === "SUCCESS") {
                if( results != null ){
                    component.set('v.ReactivateAccount', true);
             }  
             }else{
                component.set('v.ReactivateAccount', false);
             }

         });
         $A.enqueueAction(getReactivateUser);
        
	}
})