({
  loadPicklistValues: function(component, event, helper) {
    var self = this;
    var i;

    //Logic to add year picklist values:
    var yearList = [];
    var todayDate = new Date();
    var endYear = todayDate.getFullYear();
      // INC3514264
      if(todayDate.getMonth() >= 7){
          endYear += 1;
      }
    for (i = endYear; i >= 1970; i--) {
      yearList.push({ label: i.toString(), value: i.toString() });
    }
    component.set("v.yearOptions", yearList);

    //Logic to add status picklist values:
    var status = [];
    status.push({ label: $A.get("$Label.c.MQA_New"), value: "New" });
    status.push({ label: $A.get("$Label.c.MQA_Used"), value: "Used" });
    component.set("v.statusOptions", status);
      
    
      
  },

  setColumns: function(component, event, helper) {
    component.set("v.columns", [
      {
        sortable: false,
        label: $A.get("$Label.c.TA_Model"),
        fieldName: "model__c",
        type: "string"
      },
      {
        // ALM 2337
        sortable: false,
        label: $A.get("$Label.c.TA_Manufacturer"),
        fieldName: "manufacturer__c",
        type: "string"
      },
      {
        type: "button",
        sortable: false,
        typeAttributes: {
          label: $A.get("$Label.c.MQA_QApp_Select"),
          name: "Select",
          disabled: false,
          title: $A.get("$Label.c.MQA_QApp_Select"),
          value: "Select",
          iconPosition: "right",
          class: "slds-align_absolute-center"
        }
      }
    ]);
  },

  clearEquipment: function(component, event, helper) {
    component.set("v.equipment", {
      sobjectType: "TA_Products__c",
      status__c: "New",
      //INC3514264
      year__c: (new Date().getMonth() >= 7)?(new Date().getFullYear()+1).toString():new Date().getFullYear().toString()
      //			'quantity__c' : 1
    });
    component.set("v.searchValue", null);
    component.set("v.disableModelInput", true);
    component.set("v.equipPrice", "");
      	var quoteInputs = component.get("v.quoteInputSettings"); //Bug 19696
      component.set("v.equipment.Quote_Type__c", quoteInputs["QuoteType1"].value);  
      
    let control = helper.getControlByName(component, "equipmentModel");
    if (control) {
       control.set("v.variant", "label-hidden");
    }
    control = helper.getControlByName(component, "equipmentManufacturer");
    if (control) {
       control.set("v.variant", "label-hidden");
    }
  },

  allFieldsValid: function(component, event, helper) {
    // reset value of equipment to blank if it does not contain numeric field
    var eqpPrice = component.get("v.equipment.salePrice__c");

    if (eqpPrice === undefined) {
      component.set("v.equipPrice", "");
    }

    var formInputs = [];
    var allFormInputs = component.find("fieldId");
    if (Array.isArray(allFormInputs)) {
      formInputs = allFormInputs;
    } else {
      formInputs.push(allFormInputs);
    }
    var currentState = component.get("v.disableModelInput");
    var disableModel = true;
    if (currentState) {
      component.set("v.disableModelInput", false);
    } else {
      disableModel = false;
    }

    var allValid = formInputs.reduce(function(validSoFar, inputCmp) {
      inputCmp.showHelpMessageIfInvalid();
      return validSoFar && inputCmp.get("v.validity").valid;
    }, true);
    if (disableModel) {
      component.set("v.disableModelInput", true);
    }

    return allValid;
  },

  getControlByName: function(component, controlName) {
    var formInputs = [];
    var allFormInputs = component.find("fieldId");

    if (Array.isArray(allFormInputs)) {
      formInputs = allFormInputs;
    } else {
      formInputs.push(allFormInputs);
    }

    for (var i = 0; i < formInputs.length; i++) {
      var control = formInputs[i];
      if (control.get("v.name") === controlName) {
        return control;
      }
    }
    return null;
  },

  setTestValues: function(component, event, helper) {
    control = helper.getControlByName(component, "equipmentModel");
    if (control) control.value = "AS2";

    control = helper.getControlByName(component, "equipmentManufacturer");
    if (control) control.value = "HGT";

    control = helper.getControlByName(component, "equipmentPrice");
    if (control) control.value = 3421;

    control = helper.getControlByName(component, "equipmentQuantity");
    if (control) control.value = 2;
    component.set("v.equipment.productId__c", "01t1Y0000090ZVpQAM");
    component.set("v.equipment.family__c", "Attachment");

    let quoteWrapper = component.get("v.equipment");

    quoteWrapper.quantity__c = 1;
    quoteWrapper.productId__c = "01t1Y0000090ZVpQAM";
    quoteWrapper.model__c = "AS2";
    quoteWrapper.manufacturer__c = "HGT";
    quoteWrapper.family__c = "Attachment";
    component.set("v.equipment", quoteWrapper);
    component.set("v.equipPrice", 1432);

    component.set("v.equipPrice", 1432);

    control = helper.getControlByName(component, "equipmentPrice");
    if (control) {
      control.value = 3421;
      control.reportValidity();
      control.focus();
      control.render();
      control.reportValidity();
      control.checkValidity();
      control.showHelpMessageIfInvalid();
    }

     
    control = helper.getControlByName(component, "equipmentQuantity");
    if (control) {
      control.focus();
    }

    let parent = component.getComponentValueProvider();
    parent.invokeAddEquipmentButtonClick();
  },

    MoveLabelUpIfHasValue: function(component, event, helper) {
    var controls = component.find("fieldId");
    if (Array.isArray(controls)) {
      for (var i = 0; i < controls.length; i++) {
        var control = controls[i];
        if (control.get("v.placeholder") !== undefined) {
          if (control.get("v.value")) {
            control.set("v.variant", "");
          }
        }
      }
    } else {
      if (control.get("v.placeholder") !== undefined) {
        if (control.get("v.value")) {
          control.set("v.variant", "");
        }
      }
    }
  },
    
    
    
    
    
});