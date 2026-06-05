/**
 * @description       :
 * @author            : 
 * @group             :
 * @last modified on  : 
 * @last modified by  : 
 **/
({
  doInit: function(component, event, helper) {
    //  helper.pollApex(component,event,helper);
      //execute method() again after 3 sec each
  
        var pollId = window.setInterval(
          $A.getCallback(function() { 
              // Calling Apex Method
               helper.getDualData(component, event, helper);
               helper.pollApex(component,event,helper, pollId);
              

          }), 3000
      );  
  },
   

  goToDashboard: function (component, event, helper) {
      
      var currentOCA = component.get("v.oca"); 
      window.open("gc-oca-tab", "_self");
      
  },
  
  acceptLimit:function (component, event, helper) {
    helper.conditionalApprovalHelper(component,event,helper, false);
  },

  // handleApprove:function (component, event, helper) {

  //   let oca = component.get("v.oca");
  //   oca.Conditional_Approval_Accepted__c = 'Yes';
  //   component.set('v.oca', oca);
  // }

  // handleWait: function(component, event, helper) {

  //   let oca = component.get("v.oca");
  //   oca.Conditional_Approval_Accepted__c = 'No';
  //   component.set('v.oca', oca);
  // }
  
})