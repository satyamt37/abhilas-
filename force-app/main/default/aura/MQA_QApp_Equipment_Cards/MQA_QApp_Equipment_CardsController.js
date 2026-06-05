({
  myAction: function(component, event, helper) {},
  showFMP: function(component, event, helper) {
    //console.log("client event");
    /*
         var msg = event.getSource().get('v.value');
   	 	console.log('msg evert'+   JSON.parse(JSON.stringify(msg)));
       */
    let idx = parseInt(event.getSource().get("v.value"));
    //console.log("ídx:" + idx);
    let equipmentList = component.get("v.equipmentList");
    let msg = JSON.stringify(equipmentList[idx]);
    //console.log("showFMP equipmentList[ídx]:" + msg);

    var event = component.getEvent("fmpcardEvent");
    //console.log("client evert 1");

    event.setParams({
      eventResponse: msg
    });
    //console.log("client evert1");

    //fire the event
    //console.log("client evert fire");
    event.fire();

    //component.set("v.showSearchModal", true);
  },
  closeMerchandiseModal: function(component, event, helper) {
    component.set("v.showSearchModal", false);
  },

  // SKHAN 5830
  showResiduals: function(component, event, helper) {
      //console.log(' 35  --> '+ JSON.stringify(component.get("v.equipmentList")));

    //console.log("vmtFunction: ", component.get("v.vmtFunction"));
    let idx = parseInt(event.getSource().get("v.value"));
    //console.log("ídx:" + idx);
    let equipmentList = component.get("v.equipmentList");
    //console.log("equipmentList[ídx]:" + JSON.stringify(equipmentList[idx]));
    let getResidualEvent = component.getEvent("getResidualEvent");
    getResidualEvent.setParams({
      equipment: JSON.stringify(equipmentList[idx])
    });
    getResidualEvent.fire();
       //console.log(' 47  --> '+ JSON.stringify(component.get("v.equipmentList")));

  },

  selectedFMPProgram: function(component, event, helper) {
    var equipmentList = component.get("v.equipmentList");
    var childCmp = component.find("equipmentMerchandise");
    var returnedEquipment = childCmp.getSelectedMerchandise();
    //console.log(' 51  --> '+ JSON.stringify(component.get("v.equipmentList")));

    // add the selected FMPs
    var selectedMerchandiseName = "";
    returnedEquipment.selectedFMPs.forEach(function(item) {
      selectedMerchandiseName +=
        selectedMerchandiseName == ""
          ? item.merchandisename__c
          : ", " + item.merchandisename__c;
    });

    returnedEquipment.selectedMerchandiseName = selectedMerchandiseName;

    // updated the equipment list w/ the returned data
    for (var i in equipmentList) {
      if (equipmentList[i].key == returnedEquipment.key) {
        equipmentList[i] = returnedEquipment;
        break;
      }
    }

    //helper.setSelectedMerchandisePrograms(component, event, equipmentList);
    //console.log(' 71  --> '+ JSON.stringify(equipmentList));

    component.set("v.equipmentList", equipmentList);
    component.set("v.rowProduct", returnedEquipment);
    component.set("v.isMerchandiseEquipmentScreen", false);
  },

  deleteCard: function(component, event, helper) {
    //console.log("deleteCard event");
    var equipment = event.getSource().get("v.value");
    var equipList = component.get("v.equipmentList");
    var index = equipList.indexOf(equipment);
    equipList.splice(index, 1);
    component.set("v.equipmentList", equipList);
  },

  handleClick: function(component, event, helper) {
    //debugger;  
    let index = parseInt(event.view.document.activeElement.getAttribute('data-index'));
    helper.switchToEditMode(component, event, helper,index);
  },

  handleBlur: function(component, event, helper) {
    helper.handleUpdateEquipmentPrice(component, event, helper);
  },

  handleKeyUp: function(component, event, helper) {
    var isEnterKey = event.keyCode === 13;
    if (isEnterKey) {
      helper.handleUpdateEquipmentPrice(component, event, helper);
    }
  }
});