({
 
  init: function (component, event, helper) {
    helper.loadPicklistValues(component, event, helper);
    if (component.get("v.isEdit")) {
      component.set("v.disableModelInput", true);
    } else {
      helper.clearEquipment(component, event, helper);

    }
      var quoteInputs = component.get("v.quoteInputSettings");
      if (quoteInputs != undefined && quoteInputs["QuoteType1"]) {
          //load Quote type dynamically
          var eqip =quoteInputs["QuoteType1"].choices;
		  var quoteType = [];
          for(var i=0; i<eqip.length;i++)
          {
              if(eqip[i].label !=null && eqip[i].value !=null ){
                  quoteType.push({
                      label: eqip[i].label,
                      value: eqip[i].value,
                  });  
              }
          }
          component.set("v.QuoteTypeOption", quoteType);
          if(quoteType.length == 0)
          {
              component.set("v.equipment.Quote_Type__c", "Equipment Purchase");
          }
          else
          {
          	component.set("v.equipment.Quote_Type__c", quoteInputs["QuoteType1"].value);  
          }
          component.set("v.QuoteTypeVisibleToUser", quoteInputs["QuoteType1"].visibleToUser);
      }
  },

  searchEquipment: function (component, event, helper) {
    if (!$A.util.isEmpty(component.get("v.searchValue"))) {
      var searchtext = component.get("v.searchValue");
      if (searchtext.length < 2) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
          title: $A.get("$Label.c.GP_Error"),
          message: $A.get("$Label.c.MQA_QApp_Search_Minimum_Message"),
          type: "error"
        });
        toastEvent.fire();
      } else {
        //fetch the products to be displayed
        var productListAction = component.get("c.searchProductList");
        productListAction.setParams({
          inputSearch: component.get("v.searchValue")
        });
        productListAction.setCallback(this, function (response) {
          component.set("v.savingForm", false);
          var state = response.getState();
          if (state === "SUCCESS") {
            var result = response.getReturnValue();
            if (result.success) {
              component.set("v.equipmentProductsList", result.prdcts);
              component.set("v.showSearchModal", true);
            } else {
              var toastEvent = $A.get("e.force:showToast");
              toastEvent.setParams({
                title: "Error!",
                message: response.getReturnValue().message,
                type: "error"
              });
              toastEvent.fire();
            }
          }
        });
        component.set("v.savingForm", true);
        $A.enqueueAction(productListAction);
        helper.setColumns(component, event, helper);
      }
    } else {
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: $A.get("$Label.c.GP_Error"),
        message: $A.get("$Label.c.MQA_QApp_Search_Minimum_Message"),
        type: "error"
      });
      toastEvent.fire();
    }
  },

  closeModal: function (component, event, helper) {
    component.set("v.showSearchModal", false);
    component.set("v.disableModelInput", true);
  },

  createOtherProduct: function (component, event, helper) {
    component.set("v.showSearchModal", false);
    component.set("v.equipment.family__c", "NCE");
    component.set("v.equipment.quantity__c",1);
    component.set("v.disableModelInput", false);
      
      control = helper.getControlByName(component, "equipmentQuantity");
      if (control) {
        control.reportValidity();
        control.set("v.variant", "");
      }

  },

  addEquipmentToList: function (component, event, helper) {
    helper.addEquipment(component, event, helper);
  },

  handleRowAction: function (component, event, helper) {
    var action = event.getParam("action").name;
    var row = event.getParam("row");
    if (action == "Select") {
      component.set("v.equipment.productId__c", row.productId__c);
      component.set("v.equipment.model__c", row.model__c);
      component.set("v.equipment.manufacturer__c", row.manufacturer__c); //ALM 2337
       component.set("v.equipment.family__c", row.family__c);
      component.set("v.equipment.quantity__c", 1); //Michael B, 7804
      component.set("v.showSearchModal", false);
      var control = helper.getControlByName(component, "equipmentPrice");
      if (control) {
        control.focus();
      }
      
      //Michael B, 7804
      control = helper.getControlByName(component, "equipmentQuantity");
      if (control) {
        control.reportValidity();
        control.set("v.variant", "");
      }

      control = helper.getControlByName(component, "equipmentModel");
      if (control) {
        control.reportValidity();
        control.set("v.variant", "");
      }

      control = helper.getControlByName(component, "equipmentManufacturer");
      if (control) {
        control.reportValidity();
        control.set("v.variant", "");
      }
    }
    component.set("v.disableModelInput", true);
  },

  handleFormValidation: function (component, event, helper) {
    var allValid =
      helper.allFieldsValid(component, event, helper) &&
      component.get("v.equipment.model__c") != null;
    return allValid;
  },

  getEquipmentItem: function (component, event, helper) {
    return component.get("v.equipment");
  },

  clearForm: function (component, event, helper) {
    helper.clearEquipment(component, event, helper);
  },
  removeCurrencyCodeFromEquipPrice: function (component, event, helper) {
    var qCurrency = component.get("v.quoteWrapper.quoteCurrency");
    var eqpPrice = component.get("v.equipment.salePrice__c");
    //let equip_value = event.target.value;
    //component.set("v.equipPrice", equip_value.replace(qCurrency, ""));
  },
  addCurrencyCodeToEquipPrice: function (component, event) {
      var qCurrency = component.get("v.quoteWrapper.quoteCurrency");
      var eqpPrice = event.getSource().get("v.value");
      var inpValue = eqpPrice.replace(",", "");
      var floatVal = parseFloat(inpValue, 10); // changed from parseInt to parseFloat
    
    if (isNaN(floatVal) && inpValue !== "") {
      floatVal = 0.0;
      
      var toastEvent = $A.get("e.force:showToast");
      toastEvent.setParams({
        title: $A.get("$Label.c.GP_Error"),
        message: $A.get("$Label.c.MQA_QApp_Please_Enter_Amount"),
        type: "error"
      });
      toastEvent.fire();
    }

    //if (equip_value > 0) {
    if (!isNaN(floatVal) && floatVal > 0) {
      component.set("v.equipPrice", qCurrency + " " + floatVal);
      component.set("v.equipment.salePrice__c", floatVal);
    } else {
      component.set("v.equipPrice", "");
      event.target.showHelpMessageIfInvalid();
    }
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
//US 11062 - Add new Field Quote Type
   handleQuoteTypeChange : function(component, event, helper) {
    var radioGrpValue = component.get("v.equipment.Quote_Type__c");
    
   component.set("v.equipment.model__c","");
   component.set("v.equipment.manufacturer__c","");
     
    if(radioGrpValue  ==  'Equipment Purchase')
    {
      //component.set("v.hideEqInput",true); 
      //component.set("v.disableModelInput",true); 		        
        component.set("v.equipment.status__c","New");
        
    }
    else
    { 
        //component.set("v.hideEqInput",false); 
        //component.set("v.disableModelInput",false); 
        component.set("v.equipment.status__c","Used");
        
    }
}, 
    
});