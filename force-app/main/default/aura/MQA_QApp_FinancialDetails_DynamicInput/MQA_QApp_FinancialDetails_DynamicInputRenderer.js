({
  afterRender : function(component, helper){
  this.superAfterRender();
  // console.log(component.get("v.quoteWrapper"));
  // var fieldType = component.get("v.inputSettings.fieldType");

  // if(fieldType){
  //     if (fieldType.includes("Amount") ||fieldType.includes("Percent")){
  //         var inpValue=component.get("v.inputValue");
  //         var name=component.get("v.name");
  //         if (!parseFloat(inpValue)>0){
  //           component.set("v.inputValue","");
  //         }
  //     }
  //   }    
}
})