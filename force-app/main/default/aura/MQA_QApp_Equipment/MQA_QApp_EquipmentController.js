({
  init: function (component, event, helper) {
       // console.log('on init equinenr start --> '+ JSON.stringify(component.get("v.merchandiseProgramList")));
      
      
  
     // console.log("vmtFunction: ", component.get("v.vmtFunction"));
    helper.setQuoteColumns(component, event, helper);
      //SP ALM3215
      helper.getMaxEquipmentCount(component, event, helper);
      //SP ALM3215 End
    helper.processOnLoadInput(component, event, helper);
      //debugger;
    helper.keyEquipmentRows(
      component,
      event,
      helper,
      component.get("v.equipmentList")
    );
    //console.log("In equipment page:");
    //console.log(component.get("v.quoteWrapper"));
    //debugger;
    let control = component.find("equimentAddButton");
        //console.log('on init equinenr end --> '+ JSON.stringify(component.get("v.merchandiseProgramList")));
  
  },

  nextSection: function (component, event, helper) {
    //debugger;
    var isError = false;
      
   // console.log(' 266  ###### --> '+ JSON.stringify(component.get("v.equipmentList")));
    var equipmentList = component.get("v.equipmentList");
    if (equipmentList.length == 0) {
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: $A.get("$Label.c.GP_Error"),
        message: $A.get("$Label.c.MQA_ErrorSelectEquipment"),
        type: "error"
      });
        isError = true;
      toastEvent.fire();
    }
    else if (equipmentList.length > 0) {
        //US 11062 
      let eqCount =0 ;
        let isRebuild = 0;
        let isRepair = 0;
      let isEqPurchase = 0;
      //console.log(equipmentList);
      
      equipmentList.forEach(equipment => {
             eqCount = eqCount +1; 
          //console.log("Val: "+equipment.Quote_Type__c + " , "+$A.get("$Label.c.MQA_Rebuild"));
          //handle repair and rebuild logic
              if(equipment.Quote_Type__c == "Rebuild")//Value change 12721 
                {
                    isRebuild += 1;
                } else if(equipment.Quote_Type__c == "Repair") {
                    isRepair += 1;
                } else  if(equipment.Quote_Type__c == "Equipment Purchase") {
                      isEqPurchase += 1;
                }
          });
          //console.log(isEqPurchase);
          //console.log(isRebuild);
          //console.log(isRepair);
      	  if((isEqPurchase >= 1 && isRebuild >= 1) ||
               (isRebuild >= 1 && isRepair >= 1) ||
               (isRepair >= 1 && isEqPurchase >= 1)
               ) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
            title: $A.get("$Label.c.GP_Error"),
            message: $A.get("$Label.c.MQA_RepairRebuild_Error"),
            type: "error"
            });
            isError = true;
            toastEvent.fire();      
          }
      }
      
      
      if(!isError) {
      helper.processFinalOutput(component, event, equipmentList);
      var nextSection = component.getEvent("nextSection");
      nextSection.fire();
    }
   // console.log(' 83 ####### --> '+ JSON.stringify(component.get("v.equipmentList")));
  },

  previousSection: function (component, event, helper) {
    var previousSection = component.getEvent("previousSection");
    previousSection.fire();
  },

  cancelSection: function (component, event, helper) {
    var cancelSection = component.getEvent("cancelSection");
    cancelSection.fire();
  },

  addEquipmentToList: function (component, event, helper) {
    var addEquipCmp = component.find("equimentAdd");
    var isValid = addEquipCmp.runValidation();

    if (isValid) {
      var equipment = addEquipCmp.runGetEquipment();
        //SP ALM3215
        var maxCount = component.get("v.maxEquipmentCount");
      if (equipment && component.get("v.equipmentList").length < maxCount) {
          //SP ALM3215 End
        helper.addEquipment(component, event, helper, equipment);
        addEquipCmp.runClearForm();
      } else {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
          title: $A.get("$Label.c.GP_Error"),
          message: $A.get("$Label.c.MQA_ErrorMaxEquipPerQuote"),
          type: "error"
        });
        toastEvent.fire();
      }
    }
  },
  handleEvent: function (component, event, helper) {
    var response = event.getParam("eventResponse");
    //console.log("FMP0" + response); //Set the value recieved from the event
    component.set("v.eventValue", JSON.parse(response));
    component.set("v.isMerchandiseEquipmentScreen", true);
  },

  handleRowActionEvent: function (component, event, helper) {
    var action = event.getParam("action").name;
    var row = event.getParam("row");
    component.set("v.rowProduct", row);
    if (action == "edit") {
      helper.editActionHandler(component, event, row);
    } else if (action == "delete") {
      helper.deleteActionHandler(component, event, row);
    } else if (action == "merchandise") {
      component.set("v.isMerchandiseEquipmentScreen", true);
    } else if (action == "residuals") {
      component.set("v.isResidualsEquipmentScreen", true);
    }
  },

  // SKJAN 5830
  handleGetResidualEvent: function (component, event, helper) {
    //console.log("in handleGetResidualEvent: " + event.getParam("equipment"));
    let equipment = JSON.parse(event.getParam("equipment"));
    component.set("v.rowProduct", equipment);
    component.set("v.isResidualsEquipmentScreen", true);
  },

  saveEquipmentEdit: function (component, event, helper) {
    var editEquipCmp = component.find("equipmentEdit");

    if (editEquipCmp.runValidation) {
      var equipment = editEquipCmp.runGetEquipment();
      helper.editEquipment(component, event, helper, equipment);
      helper.closeEditModal(component, event, helper);
    }
  },

  closeEquipEditModal: function (component, event, helper) {
    helper.closeEditModal(component, event, helper);
  },

  processDelete: function (component, event, helper) {
    var equipmentList = component.get("v.equipmentList");
    var equipment = component.get("v.rowProduct");
    var index;
    for (var i in equipmentList) {
      if (equipmentList[i].key == equipment.key) {
        index = i;
        break;
      }
    }
    equipmentList.splice(index, 1);
    helper.keyEquipmentRows(component, event, helper, equipmentList);
    component.set("v.isDeleteEquipmentScreen", false);
    //MNB 12/16/2020
    //$A.get('e.force:refreshView').fire();
    var hostComponent = component.find("equipmentProductTable");
    hostComponent.reInit();
  },
  closeDeleteModal: function (component, event, helper) {
    component.set("v.isDeleteEquipmentScreen", false);
  },

  selectedFMPProgram: function (component, event, helper) {
    var equipmentList = component.get("v.equipmentList");
    var childCmp = component.find("equipmentMerchandise");
    var returnedEquipment = childCmp.getSelectedMerchandise();

    // add the selected FMPs
    var selectedMerchandiseName = "";
    returnedEquipment.selectedFMPs.forEach(function (item) {
      selectedMerchandiseName +=
        selectedMerchandiseName == ""
          ? item.merchandisename__c
          : ", " + item.merchandisename__c;
    });

    /* Removed by Michael B per 7706
    if (selectedMerchandiseName.length == 0) {
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: $A.get("$Label.c.GP_Error"),
        message: $A.get("$Label.c.MQA_ErrorSelectFMP"),
        type: "error"
      });
        toastEvent.fire();
    }
 	*/
      
    // updated the equipment list w/ the returned data
    for (var i in equipmentList) {
      if (equipmentList[i].key == returnedEquipment.key) {
        equipmentList[i] = returnedEquipment;
        break;
      }
    }

    helper.setSelectedMerchandisePrograms(component, event, equipmentList);
    component.set("v.equipmentList", equipmentList);
    component.set("v.rowProduct", returnedEquipment);
    component.set("v.isMerchandiseEquipmentScreen", false);
  },

  closeMerchandiseModal: function (component, event, helper) {
    component.set("v.isMerchandiseEquipmentScreen", false);
  },

  saveResidual: function (component, event, helper) {
    var childCmp = component.find("residualComponent");
    childCmp.saveForm(
      component.get("v.quoteWrapper.quoteCurrency"),
      function (equipmentProduct) {
        var equipmentList = component.get("v.equipmentList");
        for (var i in equipmentList) {
          if (equipmentList[i].key == equipmentProduct.key) {
            equipmentList[i] = equipmentProduct;
            break;
          }
        }
        component.set("v.equipmentList", equipmentList);
        component.set("v.rowProduct", equipmentProduct);
        //childCmp.resetForm();
        component.set("v.isResidualsEquipmentScreen", false);
      }
    );
  },

  resetResidual: function (component, event, helper) {
    var childCmp = component.find("residualComponent");
    var resp = childCmp.resetForm();
  },

  closeResidualModal: function (component, event, helper) {
    component.set("v.isResidualsEquipmentScreen", false);
  },

  /* MCF UI: princmr - Check if input field has changed, if so then remove label */
  itemsChange: function (component, event) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    var auraID = target.get("v.id");

    // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
    if (auraID != "enter-search") {
      if (inputVal == null || inputVal == "" || inputVal == "undefined") {
        target.set("v.variant", "label-hidden");
      } else {
        target.set("v.variant", "");
      }
    } else {
      return;
    }
  },

  invokeAddEquipmentButtonClick: function (component, event, helper) {
   //debugger;
    let control = component.find("addEquipmentButton");
    //control.elements[0].click();
  }
});