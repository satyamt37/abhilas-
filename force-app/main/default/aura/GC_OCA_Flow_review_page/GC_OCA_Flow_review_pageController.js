({
    cancel : function(component, event, helper) {
      //  var navService = component.find("navService");
        // Uses the pageReference definition in the init handler
       // var pageReference = {    
     //       "type": "standard__objectPage",
          //  "attributes": {
              //  "objectApiName": "Online_Credit_Application__c",
           //     "actionName": "home"
          //  }
      //  }
       // window.location.href = pageReference;
        // navService.navigate(pageReference);
      //  console.log(pageReference);
       // window.location.href = component.get('v.cancelUrl');
    },

   redirect : function(component, event, helper){
      // var navService = component.find("navService");
      var recordId = component.get('v.ocaId');
   
      //alert('id',record.id,'Id',record.Id);
      // navService.navigate(pageReference);
      var response = event.getSource().getLocalId();
      component.set("v.value", response);

      var navigate = component.get("v.navigateFlow");
      navigate("NEXT");
      console.log('in cmp');
   
      window.location.href = component.get('v.finishUrl');

   }  ,
   handleChange : function(component, event, helper) {
      // When an option is selected, navigate to the next screen
      var response = event.getSource().getLocalId();
      component.set("v.value", response);
      var navigate = component.get("v.navigateFlow");
      navigate("NEXT");
   } ,
   handlePrev : function(component, event, helper) {
   // When an option is selected, navigate to the next screen
   var response = event.getSource().getLocalId();
   component.set("v.value", response);
   var navigate = component.get("v.navigateFlow");
   navigate("BACK");
} ,
    invoke : function(component, event, helper) {
    var redirectToNewRecord = $A.get( "e.force:navigateToSObject" );

   redirectToNewRecord.setParams({
    "recordId": component.get('v.ocaId'),
   
   });
   redirectToNewRecord.fire();
   window.location.href = component.get('v.finishUrl');

   
   

   }
 })