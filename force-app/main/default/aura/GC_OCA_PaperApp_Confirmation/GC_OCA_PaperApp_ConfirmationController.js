({
  doInit: function(component, event, helper) {
    //  helper.pollApex(component,event,helper);
      //execute method() again after 3 sec each
      
        var pollId = window.setInterval(
          $A.getCallback(function() { 
              // Calling Apex Method
              helper.pollApex(component,event,helper, pollId);
          }), 3000
      );  

  },
   
})